# engineering-flow-skills

一套给 **DeepSeek Harness（DSH）** 使用的工程五阶段 SOP（标准作业程序）skill：**需求 → 测试准备 → 实践 → 测试执行 → 复核**。

把“跟 Agent 聊需求 → 先定测试方法/工具 → 换新对话实践 → 换新对话执行测试 → 换新对话复核 → 沉淀进 docs”的过程，固化为 21 个可复用的 skill，并额外提供 1 个 skill 库同步维护 skill，可跨设备安装使用。

大需求使用**需求包（PKG）**持久化组织：`PROGRAM.md` + 各子需求 `S-xx-<slug>/SLICE.md`；切片按端到端可交付功能**竖切**（不是按代码层 / 模块原语横切），规模门先于深挖。

> 本仓库只包含 Markdown 指令与 PowerShell 安装脚本，不含任何密钥或隐私数据。

## 安装

### Windows（PowerShell）

```powershell
git clone https://github.com/SteveLE0N/engineering-flow-skills.git "$env:USERPROFILE\engineering-flow-skills"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\install-skills.ps1"
```

脚本会把 `skills\` 下的 skill 复制到用户级 `%USERPROFILE%\.dsh\skills\`，之后所有 DSH 工程都能用。

在 DSH 里输入 `/` 即可看到这些命令（已打开的会话若菜单没有立即刷新，刷新页面或新开会话即可）。

### 自动更新与多设备同步（Windows）

每台设备首次接入时做一次引导：克隆仓库、安装 skill、注册当前用户的计划任务。

```powershell
git clone https://github.com/SteveLE0N/engineering-flow-skills.git "$env:USERPROFILE\engineering-flow-skills"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\install-skills.ps1"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\tools\install-sync-task.ps1"
Start-ScheduledTask -TaskName EngineeringFlowSkillsSync
```

计划任务 `EngineeringFlowSkillsSync` 在**用户登录时及之后每 30 分钟**调用仓库里的 `tools\sync-skills.ps1`，只在当前用户登录期间运行。它只在工作区干净且本地落后 `origin/main` 时 fast-forward，再校验并安装：

- 不覆盖未提交／未跟踪改动，不自动合并分叉，不 `reset --hard`、不强推；遇到这些情况会跳过并以非零退出码记录。
- `git fetch` 临时失败时默认最多尝试 3 次；仍连不上远端时只用现有本地克隆做校验／修复，并以退出码 5 标明“远端新鲜度未确认”，下轮继续尝试。
- 安装后逐文件校验 SHA-256；受管安装缺失或被改动会自动修复，上游已删除／改名的受管 skill 会按状态清单清理，其他来源的 skill 不动。
- 日志：`%USERPROFILE%\.dsh\logs\engineering-flow-skills-sync.log`；状态清单：`%USERPROFILE%\.dsh\engineering-flow-skills.state.json`。
- 固定启动器在 `%USERPROFILE%\.dsh\bin\engineering-flow-skills-sync.ps1`，只调用仓库**最新版**同步脚本；以后同步逻辑本身的改进也会随 push 下发到各设备的下一轮检查。

要改检查频率：在上述 `install-sync-task.ps1` 命令加 `-IntervalMinutes 60`；已有同名任务时要更新它，再加 `-Force`。手动立即检查或同步：

```powershell
$sync = "$env:USERPROFILE\engineering-flow-skills\tools\sync-skills.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -File $sync -CheckOnly  # 只检查，不 pull、不安装
powershell -NoProfile -ExecutionPolicy Bypass -File $sync             # 立即同步并修复受管安装
Get-ScheduledTask -TaskName EngineeringFlowSkillsSync | Get-ScheduledTaskInfo
```

多设备编辑时**只在本地 Git 克隆里改 skill**，提交并 push 到 `origin/main`；其他设备会在各自下一次计划任务运行时收到。不要直接改 `%USERPROFILE%\.dsh\skills`，那是会被覆盖和校验修复的部署副本。macOS / Linux 目前没有随仓库提供的自动任务安装脚本，可先手动执行 `git pull --ff-only` 并按对应系统方式安装。完整维护约定、退出码见 [`skill-library-sync`](skills/skill-library-sync/SKILL.md)。

### 手动更新（Windows）

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\tools\sync-skills.ps1"
```

只想重新复制而不要自动同步逻辑时，仍可运行 `install-skills.ps1`；但该脚本不清理上游删除项，日常更新优先用 `tools\sync-skills.ps1`。

### 手动 / 其他系统

把 `skills/` 下的 22 个目录复制到 `~/.dsh/skills/`（Windows 即 `%USERPROFILE%\.dsh\skills\`）。
只想让某个工程用：复制到 `<工程目录>/.dsh/skills/`。

## 包含的 skill（22 个：21 个工程流程 + 1 个维护）

| 阶段 | 命令 | 做什么 |
|---|---|---|
| SOP 总览 | `/sop-engineering-flow` | 五阶段 SOP 总览：阶段地图、术语、目录与产物契约（约定/索引，不是流程步骤） |
| 需求 | `/request-dig` | 分轮问答，把需求问到收敛（含可验证性 / 可测试性线索）；粗问后按「工作组轮次」估规模，超 1 轮则按端到端可交付功能竖切成多个小需求；用户确认拆法后落盘需求包 `PROGRAM.md` + 各片 `SLICE.md` |
| 需求 | `/request-explain` | 用自己的话复述理解，让用户校验 |
| 需求 | `/request-to-spec` | 写 `REQUEST.md`（含 §9 验证与可测试性初步）+ `PROGRESS.md` 到 `sandbox/<会话>/`；需求包内写到该 `S-xx` 目录 |
| 需求 | `/request-handoff` | 规模门最后校验；决定是否测试；写 `HANDOFF.md` + 给测试准备 Agent 或实践 Agent 的提示词 |
| 测试准备 | `/test-prepare` | 从 `REQUEST.md` 验收标准导出测试方法 / 用例 / 判据；准备工具台架；提可测试性需求 `TR-xx` → `TEST-PLAN.md`、`TEST-TOOLING.md` |
| 实践 | `/practice-start` | 接手、核对、复述计划、开工 |
| 实践 | `/practice-log` | 专家级实践日志：开发进度、隐藏风险、表层/根本问题、方案、验证思路、术语 → `PROBLEMS.md` |
| 实践 | `/practice-change-request` | 需求要细化/要拍板时：带选项的变更申请，用户批准后更新 `REQUEST.md`（记 §8） |
| 实践 | `/practice-verify` | 实践 Agent 自测：按验收标准验证、留证据、区分证据档位 |
| 实践 | `/practice-handoff` | 按测试准备情况交接测试执行 Agent 或复核 Agent |
| 测试执行 | `/test-start` | 测试执行接手：读 TEST-PLAN / TEST-TOOLING，核对构建与台架，初始化 `TEST-LOG.md` |
| 测试执行 | `/test-on-target` | 在板闭环：烧录 → 激励 → SWD/JTAG/RTT/UART 回读 → 对判据 → 留证（兼顾 `R-xx` 验收） |
| 测试执行 | `/test-regression` | 回归测试：对照基线确认原功能没有被改坏 |
| 测试执行 | `/test-robustness` | 鲁棒性 / 稳定性：异常输入、边界、故障注入、长稳 |
| 测试执行 | `/test-log` | 测试日志 + 缺陷单 `BUG-xx`（专家语言 + 术语） → `TEST-LOG.md` |
| 测试执行 | `/test-report` | 测试报告与判定：覆盖矩阵、通过/失败/阻塞/未测、遗留风险 → `TEST-REPORT.md` |
| 测试执行 | `/test-handoff` | 按结论分流：通过/有条件通过 → 复核；不通过 → 实践修复 |
| 复核 | `/review-brief` | 只读 docs 生成项目简报（复核前读懂 / 沉淀后验读） |
| 复核 | `/review-submit` | 需求完备性 + 覆盖复核 → `REVIEW.md` |
| 复核 | `/review-to-docs` | 把确认后的功能变化与经验合并进 `docs/` |
| 维护（非 SOP） | `/skill-library-sync` | 检查／同步 skill 库版本，诊断 Windows 自动更新任务；不参与五阶段流程 |

## 工作流

```
需求阶段（同一个对话，需求 Agent）
  /request-dig → /request-explain → /request-to-spec → /request-handoff
                                                         │ 需要测试 → 复制提示词到新对话
测试准备阶段（新对话，测试 Agent，实践前）               ▼
  /test-prepare  →  TEST-PLAN.md + TEST-TOOLING.md
                                                         │ 测试准备完成 → 复制提示词到新对话
实践阶段（新对话，实践 Agent）                            ▼
  /practice-start → 实践（/practice-log、/practice-change-request、/practice-verify）→ /practice-handoff
                                                         │ 已准备测试 → 复制提示词到新对话
测试执行阶段（新对话，测试 Agent，只测不改）              ▼
  /test-start → /test-on-target / /test-regression / /test-robustness → /test-report → /test-handoff
                                                         │ 通过/有条件通过 → 复制提示词到新对话
复核阶段（新对话，复核 Agent）                            ▼
  /review-brief（可选）→ /review-submit → 用户确认 → /review-to-docs
```

**大需求拆分时**（`request-dig` 规模门判定超过 1 个工作组轮次）：

```
/request-dig（粗问 → 规模评估 → 按端到端可交付功能竖切）
  → 对话里的拆法提案 → 用户确认拆法
  → 落盘需求包 sandbox/<日期>-<program>/：
      PROGRAM.md（背景 / PG 目标 / PC 全局约束 / PD 跨片决策 / 切片索引）
      S-xx-<slug>/SLICE.md（每片一张小需求卡；未启动前只有这张卡）
  → 每片交独立 request agent（request 阶段可并行；读 PROGRAM.md + 本片 SLICE.md）
      /request-dig（小需求模式）→ /request-explain → /request-to-spec → /request-handoff
      → /test-prepare → /practice-start … /practice-handoff → /test-* → /review-submit → /review-to-docs
  → 实践 / 测试 / 复核按依赖串行；每片复核 + 沉淀 docs 后再下一片；整体验收单列一片
```

- **需求阶段**：先**收敛**（问完开放问题），确认**完备**，落盘成 `REQUEST.md`。
- **规模门（工作组轮次）**：`request-dig` 粗问后先按「1 个工作组轮次」估规模（**不是人日**）；粗估输出「约 N 轮 + 规模画像」。超 1 轮按端到端可交付功能**竖切**成小需求；高未知先尖峰；首片可超 1 轮但须用户明确接受。**横切**（按层 / 目录 / 模块原语拆）只配做片内实施步骤与分工，不是交付单位、不单独计验收。参考上限与细则见 `request-dig` / `sop-engineering-flow` §1.1。
- **需求包落盘**：拆法未确认前只在对话给提案；**用户确认拆法后**落盘需求包：`PROGRAM.md` + 每片 `S-xx-<slug>/SLICE.md`。确认后仍不设完整 ROADMAP / SPLIT、不预写各片正式 REQUEST；每片有自己的 `REQUEST.md` / `PROGRESS.md`，在其头部记需求包 / SLICE / 前置依赖。`PROGRAM.md` 是全局约束（PC）/ 跨片决策（PD）/ 切片索引，不是第二份需求；索引是带日期的快照，实时状态以各片 `PROGRESS.md` 为准。
- **需求包内流程**：每片独立走完整闭环；request 阶段可并行，实践 / 测试 / 复核按依赖串行；从原片再拆可用 `S-xxA/B` 后缀，已发布 `S-xx` 编号不改；跨片全局变更由用户拍板并更新 `PROGRAM.md` + 受影响片。
- **需求阶段包含可验证性 / 可测试性问答**：`request-dig` 会把「每条验收怎么验、需要哪些观测 / 控制接口、现有台架 / 工具」问出来，`request-to-spec` 写进 `REQUEST.md` §9；它是测试准备的原料，完整测试计划仍由独立测试 Agent 的 `/test-prepare` 完成。
- **测试准备（实践前）**：`test-prepare` 只依据 `REQUEST.md` 的验收标准（与 §9 线索）导出 `TEST-PLAN.md`（测试方法 / 用例 / 判据）与 `TEST-TOOLING.md`（测试台架 / 工具 / 自检）。**测试判据先于实现**，不按实现反推，避免削足适履（implementation-coupled tests）。发现需求缺少可观测性 / 测试接口 → 提**可测试性需求 `TR-xx`**，经用户批准写入 `REQUEST.md`，实践必须实现。
- **实践阶段**：把 `REQUEST.md` 当**活文档**直接维护；实质修改记入 §8 变更记录；需要用户拍板的需求细化/变更走 `/practice-change-request`。
- **是否测试在 `request-handoff` 决定**：有可运行产物/硬件就测（先测试准备 → 实践 → 测试执行）；纯文档/设计可跳过并写原因（实践 → 复核）。
- **测试执行（实践后）**：测试 Agent **只测不改**；发现 `BUG-xx` → `/test-handoff` 给实践 Agent 修复 → 修复后 `/practice-handoff` 再交测试 → 复测。
- **复核阶段**：验收**闭环**（需求 → 实现 → 验证可追溯），你同意结论后再由 `/review-to-docs` 合并进工程的 `docs/`。

## 产物契约

独立小需求会话目录：`<工程目录>/sandbox/<YYYY-MM-DD>-<topic-slug>/`

需求包目录：`<工程目录>/sandbox/<YYYY-MM-DD>-<program-slug>/`；需求包内子需求目录为 `<需求包>/S-xx-<slug>/`。每片独立走完整闭环；需求包号 `PKG-xx`，包级目标 / 约束 / 决策为 `PG-xx` / `PC-xx` / `PD-xx`，各片 `R-xx` 只在本片有效。

| 文件 | 角色 |
|---|---|
| `PROGRAM.md` | 需求包导航：背景、包目标 PG、全局约束 PC、跨片决策 PD、切片索引（带日期快照）、跨片变更记录；不是第二份需求 |
| `SLICE.md` | 子需求卡（启动前）：目标、范围、本片不做、前置依赖、继承约束、粗估、验收方向、待确认；不是正式 REQUEST；REQUEST 落盘后保留为立项快照 |
| `REQUEST.md` | 需求文档（活文档，唯一需求来源） |
| `PROGRESS.md` | 进度与需求覆盖（唯一进度来源） |
| `PROBLEMS.md` | 实践日志：开发进度、隐藏风险、表层/根本问题、解决方案、验证思路、术语 |
| `TEST-PLAN.md` | 测试计划与用例（`TC-xx`）、判据（oracle）、可测试性需求（`TR-xx`） |
| `TEST-TOOLING.md` | 测试工具 / 台架 / 就绪检查 |
| `testbed/` | 测试脚本 / 夹具 / 配置（可选目录） |
| `TEST-LOG.md` | 测试运行记录 + 缺陷单（`BUG-xx`），专家语言 + 术语 |
| `TEST-REPORT.md` | 测试报告：覆盖矩阵 + 测试结论（`通过` / `有条件通过` / `不通过` / `不适用`） |
| `HANDOFF.md` | 当前交接单（需求→测试准备/实践、测试准备→实践、实践→测试执行/复核、测试执行→复核/实践修复） |
| `REVIEW.md` | 复核报告 |
| `evidence/` | 原始证据（命令输出、截图、日志、遥测等） |

- 编号：`PKG-` 需求包、`PG-` 包目标、`PC-` 全局约束、`PD-` 跨片决策、`S-` 小需求 / 切片（可用 `S-xxA/B` 后缀）、`G-` 目标、`R-` 需求、`C-` 约束、`D-` 决策、`Q-` 未决问题/假设、`P-` 实践问题、`TR-` 可测试性需求、`TC-` 测试用例、`BUG-` 测试缺陷。`S-xx` 用于跨片引用；片内 `R-xx` 只在本片有效。编号给出后不复用、不改号。
- 复核结论三档：`通过` / `有条件通过` / `驳回`；测试结论四档：`通过` / `有条件通过` / `不通过` / `不适用`。
- 术语：过程用「收敛」；质量属性用「完备」；交付追溯用「闭环」；需求文档是「活文档（living document）」。
- 在板闭环测试 = 激励 → 板端运行 → 通过 SWD / UART 等回读观测 → 对判据 → 结论 / 复测；「冒烟检查」只指浅层健康检查，不是鲁棒性测试。
- 测试左移（shift-left）/ 测试先行（test-first）/ ATDD；测试判据（test oracle）来自 `REQUEST.md`；可测试性 = 可观测性 + 可控性；测试台架（test harness / test bench / DUT）。

## 使用提示

- 第一次使用先输入 `/sop-engineering-flow` 看整体约定；之后按阶段用对应命令即可。
- 所有 skill 的名称必须是小写字母 + 数字 + 连字符（kebab-case）。
- 每次阶段交接：上一阶段输出一段可复制的提示词，你复制到新对话，新 Agent 会自动加载下一阶段的 skill。
- 没有单独的“更新进度”命令：`PROGRESS.md` 由 `practice-start` / `practice-log` / `practice-verify` / `practice-handoff`（以及测试阶段的 skill）随做随更新。
- `install-skills.ps1` 只安装 `skills/` 中已有的 skill，会覆盖同名项，不会删除目标目录里的旧项；需要自动修复、校验与清理上游删除项时使用 `tools\sync-skills.ps1`。
