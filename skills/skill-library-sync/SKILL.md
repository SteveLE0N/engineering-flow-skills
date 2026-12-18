---
name: skill-library-sync
description: "skill 库维护｜检查 engineering-flow-skills 的本地、远端与已安装版本，执行手动同步，或诊断 Windows 自动更新任务。用户询问 skill 库版本、是否要 pull、多设备同步、自动更新或安装状态时使用。"
whenToUse: "用户问本机/远端 skill 库版本，要求拉取、同步、重装 engineering-flow-skills，或排查自动同步任务和日志时。"
metadata:
  workflow: skill-library-maintenance
---

# skill-library-sync — skill 库版本检查与同步维护

> **2.0 本地实验分支警告**：当前仓库是未推送的 `sop-v2` 分支。旧 `EngineeringFlowSkillsSync` 只跟随 `main`（v1），试点期间必须保持暂停；不要在 `sop-v2` 上运行它会自动切回 v1 的更新流程。v2 试点稳定并合并远端后，再更新本 skill 的分支与安装策略。

本 skill 不属于工程五阶段流程。它维护的是 **`SteveLE0N/engineering-flow-skills` 这个 skill 库本身**：仓库版本、已安装副本、自动同步任务及故障诊断。

## 三个位置，各司其职

| 位置 | 作用 | 能否手改 |
|---|---|---|
| `%USERPROFILE%\engineering-flow-skills` | Git 克隆，是编辑、提交、推送的唯一真源 | 只在这里改 skill，然后 commit / push |
| `%USERPROFILE%\.dsh\skills` | DSH 使用的已安装副本，由安装脚本管理 | **不要直接改**；下次同步会覆盖，漂移也会被自动修复 |
| GitHub `origin/main` | 多设备共享的版本源 | 其他设备只跟随这个远端分支 |

默认只跟随官方仓库 `https://github.com/SteveLE0N/engineering-flow-skills.git` 的 `main`。不要把其他来源或 fork 随意填进自动任务。

## 只读检查版本

在 Windows PowerShell 中：

```powershell
$repo = "$env:USERPROFILE\engineering-flow-skills"
powershell -NoProfile -ExecutionPolicy Bypass -File "$repo\tools\sync-skills.ps1" -CheckOnly
```

`-CheckOnly` 会 `git fetch` 更新远端跟踪信息并报告 `relation=equal|behind|ahead|diverged`、本地/远端提交、落后提交数；**不会 pull、不会安装、不会删除文件**。也可直接运行：

```powershell
git -C $repo status --short --branch
git -C $repo rev-parse HEAD
git -C $repo rev-parse origin/main
git -C $repo log --oneline --decorate -5
```

判断：

- `HEAD == origin/main`，且已安装文件与仓库一致 → 全部同步。
- 本地落后 `origin/main → behind` → 可同步更新。
- 本地领先 → 先把本地提交 push 到远端，其他设备才能收到。
- `diverged` → 本地和远端各有独立提交，需人工 merge/rebase，不要 force reset。

## 手动同步

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\tools\sync-skills.ps1"
```

[同步脚本](../../tools/sync-skills.ps1)会按顺序：

1. 确认是正确的仓库、`main` 分支、工作区干净；
2. `git fetch origin main`，临时失败默认最多重试 3 次；落后时只允许 `merge --ff-only`，不制造合并提交、不覆盖分叉；
3. 调用仓库的 [install-skills.ps1](../../install-skills.ps1)更新受管 skill；
4. 用 SHA-256 校验已安装副本与仓库一致；
5. 根据状态清单删除**上游已删除或改名、且原本由本库管理**的旧 skill；不碰其他来源的 skill；
6. 把受管清单与已部署提交写入 `%USERPROFILE%\.dsh\engineering-flow-skills.state.json`。

即使仓库提交没变，脚本也会发现已安装文件缺失/被改而自动修复；新增 skill 会自动安装，上游移除的受管 skill 会自动清理。

### 退出码

| 退出码 | 含义 | 处理 |
|---|---|---|
| `0` | 成功：已是最新、已更新或已修复安装 | 无需动作 |
| `1` | 意外错误 | 看日志；不要猜测成功 |
| `2` | 工作区有未提交/未跟踪改动，已跳过 | 在编辑设备提交并 push，或手动决定如何处置；不要自动 reset |
| `3` | 本地领先远端，已跳过 | 先 push；或确认是否本机未推送提交 |
| `4` | 本地与远端分叉 | 人工合并，不能自动解决 |
| `5` | `git fetch` 重试后仍失败，或 fast-forward 失败 | 检查网络、远端、Git 配置；fetch 全失败时仍会用现有本地克隆校验／修复受管安装，但不会假装远端已确认，下轮会重试 |
| `6` | 安装、校验或状态文件失败 | 看日志与状态文件；不要删除未受管 skill |
| `7` | 不是预期仓库、分支或远端 | 核对克隆路径与 `origin`，不要绕过 |
| `8` | 另一个同步正在运行 | 稍后重试；不要并发覆盖 |

日志：`%USERPROFILE%\.dsh\logs\engineering-flow-skills-sync.log`（超过 1 MiB 轮转为 `.log.1`）。

## Windows 自动同步任务

一次性配置脚本：[tools/install-sync-task.ps1](../../tools/install-sync-task.ps1)。

```powershell
# 新设备首次启用（默认登录时 + 每 30 分钟检查；只在用户登录期间运行）
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\tools\install-sync-task.ps1"

# 修改间隔或重建本库的任务；会替换同名任务与启动器
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\tools\install-sync-task.ps1" -IntervalMinutes 60 -Force
```

安装后：

- 计划任务名：`EngineeringFlowSkillsSync`，当前用户 Limited 权限、无需管理员常驻；错过触发时 `StartWhenAvailable`。
- 固定启动器：`%USERPROFILE%\.dsh\bin\engineering-flow-skills-sync.ps1`。它在克隆外，只负责调用仓库**最新版**的 `tools\sync-skills.ps1`；因此以后 push 对同步脚本本身的改进，也会在下次运行时被采用。
- 首次运行：`Start-ScheduledTask -TaskName EngineeringFlowSkillsSync`。
- 查看状态：`Get-ScheduledTask -TaskName EngineeringFlowSkillsSync | Get-ScheduledTaskInfo`，并看上述日志。
- 若任务被删除，重新运行安装脚本即可；不要手工编辑任务去运行其他脚本。

自动任务是**每设备一次性的引导设施**，不是靠 DSH 对话才运行：DSH 没开、Agent 没读这个 skill 时，计划任务仍会执行。skill 内容只能帮助 Agent 诊断和按约定操作，不能代替 OS 任务或其他外部触发器。

### 其他设备接入

每台新设备首次需要人工做一次“克隆 + 安装 + 配置任务”；之后该设备每次 push / fetch 都由计划任务处理。macOS / Linux 目前没有随仓库提供的自动任务安装脚本，不要声称已配置；可手动 `git pull --ff-only` 并按对应系统方式安装，或后续另写跨平台同步器。

## 编辑与多设备规则

1. 只在 Git 克隆的 `skills/<name>/SKILL.md` 编辑；不要直接编辑 `.dsh\skills`。
2. 编辑前先检查工作区干净并 `git pull --rebase origin main`；完成修改、自测后 commit，再 `git push origin main`。
3. 多设备同时改同一处可能冲突；冲突要人工解决，自动任务不会 `reset --hard`、不会强推、不会合并分叉。
4. `tools/sync-skills.ps1` 是同步脚本本身：修改它后要先在隔离测试中验证，再提交；自动任务会在下次运行时采用新版本。若改了其参数/退出码，必须同步更新本 skill 与 README。
5. 自动任务会执行 `main` 上的脚本与 skill 指令，等同信任仓库维护者。保护 GitHub 账号与 `main` 分支，不把未经审核的提交或 PR 分支设为自动更新来源。
6. 本机安装/更新后 DSH 会重新发现用户级 skill；正在进行的旧会话已经加载的旧指令不会自动变，新任务建议新开会话（若菜单未刷新可刷新页面）。

## 回复用户时

报告四项即可：本地提交、远端提交、本地相对远端 ahead/behind、已安装文件/自动任务是否同步；若有错误，给出日志中的具体失败原因与下一步。不要把“已 push”说成其他设备已经更新——它们要等各自的下一次计划任务运行。
