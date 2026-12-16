# install-skills.ps1 — 把本仓库 skills\ 下的 DSH skill 安装/同步到用户级 %USERPROFILE%\.dsh\skills
#
# 用法（在仓库根目录运行）:
#   powershell -ExecutionPolicy Bypass -File .\install-skills.ps1
# 指定目标目录（可选）:
#   powershell -ExecutionPolicy Bypass -File .\install-skills.ps1 -Destination D:\somewhere\.dsh\skills
#
# 说明：会覆盖目标目录里同名的 skill；不会删除目标目录里多余的旧 skill。
param([string]$Destination)

$ErrorActionPreference = 'Stop'
$srcRoot = Join-Path $PSScriptRoot 'skills'
if (-not $Destination) { $Destination = Join-Path $env:USERPROFILE '.dsh\skills' }
$dstRoot = $Destination

if (-not (Test-Path -LiteralPath $srcRoot)) { throw "未找到 skills 目录：$srcRoot" }
New-Item -ItemType Directory -Path $dstRoot -Force | Out-Null

$names = Get-ChildItem -LiteralPath $srcRoot -Directory | Select-Object -ExpandProperty Name
$count = 0
foreach ($n in $names) {
    $src = Join-Path $srcRoot $n
    $dst = Join-Path $dstRoot $n
    if (-not (Test-Path -LiteralPath (Join-Path $src 'SKILL.md'))) {
        Write-Warning "跳过 $n（缺少 SKILL.md）"
        continue
    }
    if (Test-Path -LiteralPath $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
    Copy-Item -LiteralPath $src -Destination $dst -Recurse
    $count++
    Write-Output "已安装 $n"
}
Write-Output "完成：$count 个 skill → $dstRoot"
