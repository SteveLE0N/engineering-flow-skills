#requires -Version 5.1
<#
.SYNOPSIS
Safely pull engineering-flow-skills and deploy its managed skills to DSH.

.DESCRIPTION
Intended to be versioned in this repository and invoked by a small per-device
launcher or scheduler. It only fast-forwards a clean main branch, deploys with
the repository's install-skills.ps1, verifies copied files, and records which
installed skills are managed by this repository. It never deletes unmanaged
skills and never force-resets local work.

Exit codes:
  0 success (updated, deployed, repaired, or already current)
  1 unexpected error
  2 skipped: worktree has uncommitted or untracked changes
  3 skipped: local branch is ahead of remote (push first)
  4 skipped: local and remote branches diverged
  5 git fetch/update failed
  6 deployment, verification, or state persistence failed
  7 wrong repository, branch, or remote
  8 another sync is already running
#>
[CmdletBinding()]
param(
    [string]$RepoPath = (Join-Path $env:USERPROFILE 'engineering-flow-skills'),
    [string]$Destination = (Join-Path $env:USERPROFILE '.dsh\skills'),
    [string]$StatePath = (Join-Path $env:USERPROFILE '.dsh\engineering-flow-skills.state.json'),
    [string]$LogPath = (Join-Path $env:USERPROFILE '.dsh\logs\engineering-flow-skills-sync.log'),
    [string]$Remote = 'origin',
    [string]$Branch = 'main',
    [string]$ExpectedRepositoryUrl = 'https://github.com/SteveLE0N/engineering-flow-skills.git',
    [ValidateRange(1, 10)]
    [int]$FetchAttempts = 3,
    [ValidateRange(0, 300)]
    [int]$FetchRetryDelaySeconds = 5,
    [switch]$CheckOnly,
    [switch]$ForceInstall
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$script:RepoPath = $RepoPath
$script:Destination = $Destination
$script:StatePath = $StatePath
$script:LogPath = [IO.Path]::GetFullPath($LogPath)

function Write-SyncLog {
    param(
        [Parameter(Mandatory = $true)][string]$Level,
        [Parameter(Mandatory = $true)][string]$Message
    )
    $stamp = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss zzz')
    $line = '[{0}] [{1}] {2}' -f $stamp, $Level, $Message
    [Console]::Out.WriteLine($line)
    try {
        Add-Content -LiteralPath $script:LogPath -Value $line -Encoding UTF8 -ErrorAction Stop
    } catch {
        [Console]::Error.WriteLine('Could not write sync log: ' + $_.Exception.Message)
    }
}

function Invoke-Git {
    param([Parameter(Mandatory = $true)][string[]]$Arguments)
    $oldPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $lines = @()
    $exitCode = 1
    try {
        $lines = @(& git -C $script:RepoPath @Arguments 2>&1 | ForEach-Object { $_.ToString() })
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $oldPreference
    }
    return [pscustomobject]@{
        ExitCode = [int]$exitCode
        Output = (($lines -join "`n").Trim())
    }
}

function Convert-ToComparableRemote {
    param([Parameter(Mandatory = $true)][string]$Url)
    $u = $Url.Trim()
    $u = $u -replace '^git@github\.com:', 'https://github.com/'
    $u = $u -replace '^ssh://git@github\.com/', 'https://github.com/'
    $u = $u.TrimEnd('/')
    $u = [regex]::Replace($u, '\.git$', '', [Text.RegularExpressions.RegexOptions]::IgnoreCase)
    return $u.ToLowerInvariant()
}

function Read-ManagedState {
    if (-not (Test-Path -LiteralPath $script:StatePath -PathType Leaf)) {
        return $null
    }
    $raw = Get-Content -LiteralPath $script:StatePath -Raw -Encoding UTF8
    if ([string]::IsNullOrWhiteSpace($raw)) {
        throw 'State file is empty.'
    }
    $obj = $raw | ConvertFrom-Json
    $properties = @($obj.PSObject.Properties | ForEach-Object { $_.Name })
    if (($properties -notcontains 'schemaVersion') -or ($obj.schemaVersion -ne 1)) {
        throw 'Unsupported or missing state schemaVersion.'
    }
    if (($properties -notcontains 'managedSkills') -or ($null -eq $obj.managedSkills)) {
        throw 'State file is missing managedSkills.'
    }
    $managed = @()
    foreach ($item in @($obj.managedSkills)) {
        $name = [string]$item
        if ($name -cnotmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
            throw "State file contains an invalid managed skill name: $name"
        }
        if ($managed -notcontains $name) {
            $managed += $name
        }
    }
    $deployedCommit = ''
    if ($properties -contains 'deployedCommit') {
        $deployedCommit = [string]$obj.deployedCommit
    }
    return [pscustomobject]@{
        ManagedSkills = [string[]]$managed
        DeployedCommit = $deployedCommit
    }
}

function Get-ExpectedSkills {
    $skillsRoot = Join-Path $script:RepoPath 'skills'
    if (-not (Test-Path -LiteralPath $skillsRoot -PathType Container)) {
        throw "Repository has no skills directory: $skillsRoot"
    }
    $result = New-Object 'System.Collections.Generic.List[string]'
    foreach ($dir in @(Get-ChildItem -LiteralPath $skillsRoot -Directory -Force | Sort-Object Name)) {
        if ($dir.Name -cnotmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
            throw "Invalid skill directory name: $($dir.Name)"
        }
        if ($dir.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Skill directory must not be a reparse point: $($dir.FullName)"
        }
        $skillFile = Join-Path $dir.FullName 'SKILL.md'
        if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
            throw "Skill directory is missing SKILL.md: $($dir.FullName)"
        }
        $result.Add($dir.Name)
    }
    if ($result.Count -eq 0) {
        throw 'Repository contains no skills.'
    }
    return [string[]]$result.ToArray()
}

function Test-ExpectedInstalled {
    param([Parameter(Mandatory = $true)][string[]]$Expected)
    if (-not (Test-Path -LiteralPath $script:Destination -PathType Container)) {
        return $false
    }
    foreach ($name in $Expected) {
        $srcDir = Join-Path (Join-Path $script:RepoPath 'skills') $name
        $dstDir = Join-Path $script:Destination $name
        if (-not (Test-Path -LiteralPath $dstDir -PathType Container)) {
            return $false
        }
        $dstItem = Get-Item -LiteralPath $dstDir -Force
        if ($dstItem.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            return $false
        }
        $srcFiles = @(Get-ChildItem -LiteralPath $srcDir -Recurse -Force -File)
        $dstFiles = @(Get-ChildItem -LiteralPath $dstDir -Recurse -Force -File)
        if ($srcFiles.Count -ne $dstFiles.Count) {
            return $false
        }
        $dstByRelative = @{}
        foreach ($file in $dstFiles) {
            $relative = $file.FullName.Substring($dstDir.Length).TrimStart('\')
            $dstByRelative[$relative] = $file.FullName
        }
        foreach ($file in $srcFiles) {
            $relative = $file.FullName.Substring($srcDir.Length).TrimStart('\')
            if (-not $dstByRelative.ContainsKey($relative)) {
                return $false
            }
            $srcHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
            $dstHash = (Get-FileHash -LiteralPath $dstByRelative[$relative] -Algorithm SHA256).Hash
            if ($srcHash -ne $dstHash) {
                return $false
            }
        }
    }
    return $true
}

function Get-StaleManagedSkills {
    param(
        [string[]]$Previous = @(),
        [Parameter(Mandatory = $true)][string[]]$Expected
    )
    $expectedSet = @{}
    foreach ($name in $Expected) {
        $expectedSet[$name] = $true
    }
    $stale = @()
    foreach ($name in $Previous) {
        if (-not $expectedSet.ContainsKey($name)) {
            $stale += $name
        }
    }
    return [string[]]$stale
}

function Test-AnyStalePresent {
    param([string[]]$Stale = @())
    foreach ($name in $Stale) {
        if (Test-Path -LiteralPath (Join-Path $script:Destination $name)) {
            return $true
        }
    }
    return $false
}

function Remove-StaleManagedSkills {
    param([string[]]$Stale = @(), [switch]$WhatIf)
    foreach ($name in $Stale) {
        if ($name -cnotmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
            throw "Invalid stale skill name: $name"
        }
        $path = Join-Path $script:Destination $name
        if (-not (Test-Path -LiteralPath $path)) {
            continue
        }
        $item = Get-Item -LiteralPath $path -Force
        if ($WhatIf) {
            Write-SyncLog INFO "Would remove stale managed skill: $name"
            continue
        }
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            [IO.Directory]::Delete($item.FullName, $false)
        } elseif ($item.PSIsContainer) {
            Remove-Item -LiteralPath $item.FullName -Recurse -Force
        } else {
            Remove-Item -LiteralPath $item.FullName -Force
        }
        if (Test-Path -LiteralPath $path) {
            throw "Stale managed skill still exists: $path"
        }
        Write-SyncLog INFO "Removed stale managed skill: $name"
    }
}

function Invoke-Installer {
    $installer = Join-Path $script:RepoPath 'install-skills.ps1'
    if (-not (Test-Path -LiteralPath $installer -PathType Leaf)) {
        throw "Repository installer not found: $installer"
    }
    $windowsPowerShell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if (-not (Test-Path -LiteralPath $windowsPowerShell -PathType Leaf)) {
        throw "Windows PowerShell not found: $windowsPowerShell"
    }
    $oldPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $lines = @()
    $exitCode = 1
    try {
        $lines = @(& $windowsPowerShell -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $installer -Destination $script:Destination 2>&1 | ForEach-Object { $_.ToString() })
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $oldPreference
    }
    if ($exitCode -ne 0) {
        throw "install-skills.ps1 exited with code $exitCode : $($lines -join ' | ')"
    }
    $summary = $lines | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Last 1
    if ($summary) {
        Write-SyncLog INFO ([string]$summary)
    }
}

function Write-SyncState {
    param(
        [Parameter(Mandatory = $true)][string]$Commit,
        [Parameter(Mandatory = $true)][string]$RemoteUrl,
        [Parameter(Mandatory = $true)][string[]]$Expected
    )
    $stateDir = Split-Path -Parent $script:StatePath
    if ($stateDir) {
        [void][IO.Directory]::CreateDirectory($stateDir)
    }
    $state = [ordered]@{
        schemaVersion = 1
        repository = $RemoteUrl
        branch = $Branch
        deployedCommit = $Commit
        deployedAt = (Get-Date).ToString('o')
        managedSkills = @($Expected)
    }
    $json = $state | ConvertTo-Json -Depth 4
    $tempPath = $script:StatePath + '.tmp.' + $PID
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [IO.File]::WriteAllText($tempPath, $json + [Environment]::NewLine, $utf8NoBom)
    Move-Item -LiteralPath $tempPath -Destination $script:StatePath -Force
}

function Invoke-SyncMain {
    Write-SyncLog INFO ("Run started. repo={0} destination={1} checkOnly={2} forceInstall={3}" -f $script:RepoPath, $script:Destination, [bool]$CheckOnly, [bool]$ForceInstall)

    if (-not (Test-Path -LiteralPath $script:RepoPath -PathType Container)) {
        throw "Repository not found: $($script:RepoPath)"
    }
    $script:RepoPath = (Resolve-Path -LiteralPath $script:RepoPath).Path
    if (-not (Test-Path -LiteralPath (Join-Path $script:RepoPath '.git') -PathType Container)) {
        throw "Not a git clone: $($script:RepoPath)"
    }
    $script:Destination = [IO.Path]::GetFullPath($script:Destination)
    $script:StatePath = [IO.Path]::GetFullPath($script:StatePath)

    $currentBranchResult = Invoke-Git -Arguments @('symbolic-ref', '--quiet', '--short', 'HEAD')
    if (($currentBranchResult.ExitCode -ne 0) -or ($currentBranchResult.Output -ne $Branch)) {
        Write-SyncLog ERROR ("Wrong or detached branch. Expected '{0}', got '{1}'." -f $Branch, $currentBranchResult.Output)
        return 7
    }

    $remoteUrlResult = Invoke-Git -Arguments @('remote', 'get-url', $Remote)
    if ($remoteUrlResult.ExitCode -ne 0) {
        Write-SyncLog ERROR ("Remote '{0}' is not configured: {1}" -f $Remote, $remoteUrlResult.Output)
        return 7
    }
    $remoteUrl = $remoteUrlResult.Output.Trim()
    if ((Convert-ToComparableRemote $remoteUrl) -ne (Convert-ToComparableRemote $ExpectedRepositoryUrl)) {
        Write-SyncLog ERROR ("Unexpected repository URL for {0}: {1}" -f $Remote, $remoteUrl)
        return 7
    }

    $statusResult = Invoke-Git -Arguments @('status', '--porcelain=v1', '--untracked-files=all')
    if ($statusResult.ExitCode -ne 0) {
        throw "git status failed: $($statusResult.Output)"
    }
    if ($statusResult.Output) {
        Write-SyncLog WARN 'SKIPPED: worktree has uncommitted or untracked changes. Commit/stash them on the editing device and push first.'
        return 2
    }

    $headResult = Invoke-Git -Arguments @('rev-parse', '--verify', 'HEAD')
    if ($headResult.ExitCode -ne 0) {
        throw 'Could not resolve local HEAD commit.'
    }
    $head = $headResult.Output.Trim()
    if ($head -notmatch '^[0-9a-f]{40}$') {
        throw "Unexpected local commit id: $head"
    }

    $fetchSucceeded = $false
    for ($attempt = 1; $attempt -le $FetchAttempts; $attempt++) {
        $fetchResult = Invoke-Git -Arguments @('fetch', '--prune', $Remote, $Branch)
        if ($fetchResult.ExitCode -eq 0) {
            $fetchSucceeded = $true
            break
        }
        $shortOutput = ($fetchResult.Output -replace "`r?`n", ' | ')
        if ($attempt -lt $FetchAttempts) {
            $delaySeconds = $FetchRetryDelaySeconds * $attempt
            Write-SyncLog WARN ("git fetch failed (attempt {0}/{1}, exit {2}): {3}; retrying in {4}s." -f $attempt, $FetchAttempts, $fetchResult.ExitCode, $shortOutput, $delaySeconds)
            if ($delaySeconds -gt 0) {
                Start-Sleep -Seconds $delaySeconds
            }
        } else {
            Write-SyncLog ERROR ("git fetch failed after {0} attempt(s) (exit {1}): {2}" -f $FetchAttempts, $fetchResult.ExitCode, $shortOutput)
        }
    }

    $relation = 'offline'
    $behindCount = '0'
    $repoUpdated = $false
    if (-not $fetchSucceeded) {
        if ($CheckOnly) {
            Write-SyncLog ERROR 'CHECK_FAILED: remote cannot be reached; local and installed state were not changed.'
            return 5
        }
        Write-SyncLog WARN ("FETCH_UNAVAILABLE: continuing with existing local clone at {0} for local verification/repair only; remote freshness is not confirmed." -f $head)
    } else {
        $remoteResult = Invoke-Git -Arguments @('rev-parse', '--verify', ("{0}/{1}" -f $Remote, $Branch))
        if ($remoteResult.ExitCode -ne 0) {
            throw 'Could not resolve remote tracking commit after fetch.'
        }
        $remoteSha = $remoteResult.Output.Trim()
        if ($remoteSha -notmatch '^[0-9a-f]{40}$') {
            throw "Unexpected remote commit id: $remoteSha"
        }

        $relation = 'equal'
        if ($head -ne $remoteSha) {
            $ancestor = Invoke-Git -Arguments @('merge-base', '--is-ancestor', $head, $remoteSha)
            if ($ancestor.ExitCode -eq 0) {
                $relation = 'behind'
                $countResult = Invoke-Git -Arguments @('rev-list', '--count', ("{0}..{1}" -f $head, $remoteSha))
                if ($countResult.ExitCode -eq 0) {
                    $behindCount = $countResult.Output.Trim()
                }
            } elseif ($ancestor.ExitCode -eq 1) {
                $reverse = Invoke-Git -Arguments @('merge-base', '--is-ancestor', $remoteSha, $head)
                if ($reverse.ExitCode -eq 0) {
                    $relation = 'ahead'
                } elseif ($reverse.ExitCode -eq 1) {
                    $relation = 'diverged'
                } else {
                    throw "git merge-base failed: $($reverse.Output)"
                }
            } else {
                throw "git merge-base failed: $($ancestor.Output)"
            }
        }

        if ($relation -eq 'ahead') {
            Write-SyncLog WARN ("LOCAL_AHEAD local={0} remote={1}. Push local commits from the editing device first; nothing was changed." -f $head, $remoteSha)
            return 3
        }
        if ($relation -eq 'diverged') {
            Write-SyncLog ERROR ("DIVERGED local={0} remote={1}. Manual merge/rebase required; auto-sync will not overwrite either side." -f $head, $remoteSha)
            return 4
        }
        if ($relation -eq 'behind') {
            Write-SyncLog INFO ("Update available: local={0} remote={1} behind={2}" -f $head, $remoteSha, $behindCount)
        } else {
            Write-SyncLog INFO ("Repositories already at same commit: {0}" -f $head)
        }

        if ($CheckOnly) {
            Write-SyncLog INFO ("CHECK_OK relation={0} local={1} remote={2} behind={3}" -f $relation, $head, $remoteSha, $behindCount)
            return 0
        }

        if ($relation -eq 'behind') {
            $mergeResult = Invoke-Git -Arguments @('merge', '--ff-only', $remoteSha)
            if ($mergeResult.ExitCode -ne 0) {
                Write-SyncLog ERROR ("Fast-forward update failed (exit {0}): {1}" -f $mergeResult.ExitCode, $mergeResult.Output)
                return 5
            }
            $headAfter = (Invoke-Git -Arguments @('rev-parse', '--verify', 'HEAD')).Output.Trim()
            if ($headAfter -ne $remoteSha) {
                throw "Fast-forward ended at unexpected commit: $headAfter"
            }
            $head = $headAfter
            $repoUpdated = $true
            Write-SyncLog INFO "Repository fast-forwarded to $head"
        }
    }

    $expected = @(Get-ExpectedSkills)
    $state = $null
    try {
        $state = Read-ManagedState
    } catch {
        Write-SyncLog ERROR ("State file is invalid; refusing to guess which installed skills are managed: {0}" -f $_.Exception.Message)
        return 6
    }

    $previousManaged = @()
    $stateMatches = $false
    if ($null -ne $state) {
        $previousManaged = @($state.ManagedSkills)
        $stateMatches = (($previousManaged -join "`n") -ceq ($expected -join "`n"))
    }
    $installedOk = Test-ExpectedInstalled -Expected $expected
    $stale = @(Get-StaleManagedSkills -Previous $previousManaged -Expected $expected)
    $stalePresent = Test-AnyStalePresent -Stale $stale
    $needsDeploy = [bool]$ForceInstall -or ($null -eq $state) -or (-not $stateMatches) -or (-not $installedOk) -or $stalePresent

    $deployed = $false
    if ($needsDeploy) {
        $reasons = @()
        if ($ForceInstall) { $reasons += 'forced' }
        if ($null -eq $state) { $reasons += 'state-missing' }
        if (-not $installedOk) { $reasons += 'installed-files-differ' }
        if (-not $stateMatches -and $null -ne $state) { $reasons += 'managed-set-changed' }
        if ($stalePresent) { $reasons += 'stale-managed-skills-present' }
        Write-SyncLog INFO ("Deploying {0} managed skills at {1}. Reason: {2}" -f $expected.Count, $head, ($reasons -join ', '))
        try {
            [void](Invoke-Installer)
            if (-not (Test-ExpectedInstalled -Expected $expected)) {
                throw 'Installed files still differ from the repository after running installer.'
            }
            Remove-StaleManagedSkills -Stale $stale
            Write-SyncState -Commit $head -RemoteUrl $remoteUrl -Expected $expected
            $deployed = $true
        } catch {
            Write-SyncLog ERROR ("Deployment failed: {0}" -f $_.Exception.Message)
            return 6
        }
    } elseif ($state.DeployedCommit -ne $head) {
        try {
            Write-SyncState -Commit $head -RemoteUrl $remoteUrl -Expected $expected
            Write-SyncLog INFO 'Skill files already match; state recorded the newer commit.'
        } catch {
            Write-SyncLog ERROR ("Could not update state file: {0}" -f $_.Exception.Message)
            return 6
        }
    } else {
        Write-SyncLog INFO ("Installed skills already match HEAD ({0}); no deployment needed." -f $expected.Count)
    }

    if (-not $fetchSucceeded) {
        Write-SyncLog ERROR ("SYNC_OFFLINE deployed={0} commit={1} managed={2}; local clone is consistent but remote freshness is unconfirmed." -f $deployed, $head, $expected.Count)
        return 5
    }
    Write-SyncLog INFO ("SYNC_OK repoUpdated={0} deployed={1} commit={2} managed={3}" -f $repoUpdated, $deployed, $head, $expected.Count)
    return 0
}

# Prepare the log before taking the lock. Rotate a single old log at 1 MiB.
try {
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $script:LogPath))
    if (Test-Path -LiteralPath $script:LogPath -PathType Leaf) {
        if ((Get-Item -LiteralPath $script:LogPath).Length -gt 1MB) {
            Move-Item -LiteralPath $script:LogPath -Destination ($script:LogPath + '.1') -Force
        }
    }
} catch {
    [Console]::Error.WriteLine('Could not prepare sync log: ' + $_.Exception.Message)
    exit 1
}

$exitCode = 1
$mutex = $null
$hasLock = $false
$oldGitPrompt = [Environment]::GetEnvironmentVariable('GIT_TERMINAL_PROMPT', 'Process')
$oldGcmInteractive = [Environment]::GetEnvironmentVariable('GCM_INTERACTIVE', 'Process')
try {
    $mutex = New-Object System.Threading.Mutex($false, 'Local\EngineeringFlowSkillsSync')
    try {
        $hasLock = $mutex.WaitOne(0)
    } catch [System.Threading.AbandonedMutexException] {
        $hasLock = $true
    }
    if (-not $hasLock) {
        Write-SyncLog WARN 'SKIPPED: another skill sync is already running.'
        $exitCode = 8
    } else {
        $env:GIT_TERMINAL_PROMPT = '0'
        $env:GCM_INTERACTIVE = 'Never'
        try {
            $result = Invoke-SyncMain
            if ($result -is [int]) {
                $exitCode = $result
            } else {
                throw "Sync routine returned unexpected output: $result"
            }
        } catch {
            Write-SyncLog ERROR ("Unexpected sync error: {0}" -f $_.Exception.Message)
            $exitCode = 1
        } finally {
            [Environment]::SetEnvironmentVariable('GIT_TERMINAL_PROMPT', $oldGitPrompt, 'Process')
            [Environment]::SetEnvironmentVariable('GCM_INTERACTIVE', $oldGcmInteractive, 'Process')
        }
    }
} finally {
    if ($hasLock -and ($null -ne $mutex)) {
        try { $mutex.ReleaseMutex() } catch { }
    }
    if ($null -ne $mutex) {
        $mutex.Dispose()
    }
}
exit $exitCode
