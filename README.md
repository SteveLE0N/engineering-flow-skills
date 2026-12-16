# engineering-flow-skills

一套给 **DeepSeek Harness（DSH）** 使用的工程四阶段 SOP（标准作业程序）skill：**需求 → 实践 → 测试 → 复核**。

把“跟 Agent 聊需求 → 换新对话实践 → 换新对话测试 → 换新对话复核 → 沉淀进 docs”的过程，固化为 20 个可复用的 skill，并可跨设备安装使用。

> 本仓库只包含 Markdown 指令与 PowerShell 安装脚本，不含任何密钥或隐私数据。

## 安装

### Windows（PowerShell）

```powershell
git clone https://github.com/SteveLE0N/engineering-flow-skills.git "$env:USERPROFILE\engineering-flow-skills"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\install-skills.ps1"
```

脚本会把 `skills\` 下的 skill 复制到用户级 `%USERPROFILE%\.dsh\skills\`，之后所有 DSH 工程都能用。

在 DSH 里输入 `/` 即可看到这些命令（已打开的会话若菜单没有立即刷新，刷新页面或新开会话即可）。

### 更新

```powershell
cd "$env:USERPROFILE\engineering-flow-skills"
git pull
powershell -ExecutionPolicy Bypass -File .\install-skills.ps1
```

### 手动 / 其他系统

把 `skills/` 下的 20 个目录复制到 `~/.dsh/skills/`（Windows 即 `%USERPROFILE%\.dsh\skills\`）。
只想让某个工程用：复制到 `<工程目录>/.dsh/skills/`。

## 包含的 skill（20 个）

| 阶段 | 命令 | 做什么 |
|---|---|---|
| SOP 总览 | `/sop-engineering-flow` | 四阶段 SOP 总览：阶段地图、术语、目录与产物契约（约定/索引，不是流程步骤） |
| 需求 | `/request-dig` | 分轮问答，把需求问到收敛 |
| 需求 | `/request-explain` | 用自己的话复述理解，让用户校验 |
| 需求 | `/request-to-spec` | 写 `REQUEST.md` + `PROGRESS.md` 到 `sandbox/<会话>/` |
| 需求 | `/request-handoff` | 写 `HANDOFF.md` + 可复制给实践 Agent 的提示词 |
| 实践 | `/practice-start` | 接手、核对、复述计划、开工 |
| 实践 | `/practice-log` | 专家级实践日志：开发进度、隐藏风险、表层/根本问题、方案、验证思路、术语 → `PROBLEMS.md` |
| 实践 | `/practice-change-request` | 需求要细化/要拍板时：带选项的变更申请，用户批准后更新 `REQUEST.md`（记 §8） |
| 实践 | `/practice-verify` | 实践 Agent 自测：按验收标准验证、留证据、区分证据档位 |
| 实践 | `/practice-handoff` | 决定是否测试；写 `HANDOFF.md` + 给测试 Agent 或复核 Agent 的提示词 |
| 测试 | `/test-start` | 测试接手 + 测试计划：从 `R-xx` 与改动导出测试用例 → `TEST-PLAN.md` |
| 测试 | `/test-on-target` | 在板闭环：烧录 → 激励 → SWD/JTAG/RTT/UART 回读 → 对判据 → 留证（兼顾 `R-xx` 验收） |
| 测试 | `/test-regression` | 回归测试：对照基线确认原功能没有被改坏 |
| 测试 | `/test-robustness` | 鲁棒性 / 稳定性：异常输入、边界、故障注入、长稳 |
| 测试 | `/test-log` | 测试日志 + 缺陷单 `BUG-xx`（专家语言 + 术语） → `TEST-LOG.md` |
| 测试 | `/test-report` | 测试报告与判定：覆盖矩阵、通过/失败/阻塞/未测、遗留风险 → `TEST-REPORT.md` |
| 测试 | `/test-handoff` | 按结论分流：通过/有条件通过 → 复核；不通过 → 实践修复 |
| 复核 | `/review-brief` | 只读 docs 生成项目简报（复核前读懂 / 沉淀后验读） |
| 复核 | `/review-submit` | 需求完备性 + 覆盖复核 → `REVIEW.md` |
| 复核 | `/review-to-docs` | 把确认后的功能变化与经验合并进 `docs/` |

## 工作流

```
需求阶段（同一个对话，需求 Agent）
  /request-dig → /request-explain → /request-to-spec → /request-handoff
                                                         │ 复制提示词到新对话
实践阶段（新对话，实践 Agent）                            ▼
  /practice-start → 实践（/practice-log、/practice-change-request、/practice-verify）→ /practice-handoff
                                                         │ 需要测试 → 复制提示词到新对话
测试阶段（新对话，测试 Agent，只测不改）                  ▼
  /test-start → /test-on-target / /test-regression / /test-robustness → /test-report → /test-handoff
                                                         │ 通过/有条件通过 → 复制提示词到新对话
复核阶段（新对话，复核 Agent）                            ▼
  /review-brief（可选）→ /review-submit → 用户确认 → /review-to-docs
```

- 需求阶段：先**收敛**（问完开放问题），确认**完备**，落盘成 `REQUEST.md`。
- 实践阶段：把 `REQUEST.md` 当**活文档**直接维护；实质修改记入 §8 变更记录；需要用户拍板的需求细化/变更走 `/practice-change-request`（带选项的申请，批准后再改）。
- 测试阶段**可选**：`practice-handoff` 按默认规则判断——有可运行产物/硬件就测；纯文档/设计可跳过并写原因。测试 Agent **只测不改**；发现 `BUG-xx` → `/test-handoff` 给实践 Agent 修复 → 修复后 `/practice-handoff` 再交测试 → 复测。
- 复核阶段：验收**闭环**（需求 → 实现 → 验证可追溯），你同意结论后再由 `/review-to-docs` 合并进工程的 `docs/`。

## 产物契约

会话目录：`<工程目录>/sandbox/<YYYY-MM-DD>-<topic-slug>/`

| 文件 | 角色 |
|---|---|
| `REQUEST.md` | 需求文档（活文档，唯一需求来源） |
| `PROGRESS.md` | 进度与需求覆盖（唯一进度来源） |
| `PROBLEMS.md` | 实践日志：开发进度、隐藏风险、表层/根本问题、解决方案、验证思路、术语 |
| `TEST-PLAN.md` | 测试计划与用例（`TC-xx`）：范围、判据、环境、入口 / 退出条件 |
| `TEST-LOG.md` | 测试运行记录 + 缺陷单（`BUG-xx`），专家语言 + 术语 |
| `TEST-REPORT.md` | 测试报告：覆盖矩阵 + 测试结论（`通过` / `有条件通过` / `不通过` / `不适用`） |
| `HANDOFF.md` | 当前交接单（需求→实践、实践→测试/复核、测试→复核/实践修复） |
| `REVIEW.md` | 复核报告 |
| `evidence/` | 原始证据（命令输出、截图、日志、遥测等） |

- 编号：`G-` 目标、`R-` 需求、`C-` 约束、`D-` 决策、`Q-` 未决问题/假设、`P-` 实践问题、`TC-` 测试用例、`BUG-` 测试缺陷。编号给出后不复用、不改号。
- 复核结论三档：`通过` / `有条件通过` / `驳回`；测试结论四档：`通过` / `有条件通过` / `不通过` / `不适用`。
- 术语：过程用「收敛」；质量属性用「完备」；交付追溯用「闭环」；需求文档是「活文档（living document）」。
- 在板闭环测试 = 激励 → 板端运行 → 通过 SWD / UART 等回读观测 → 对判据 → 结论 / 复测；「冒烟检查」只指浅层健康检查，不是鲁棒性测试。

## 使用提示

- 第一次使用先输入 `/sop-engineering-flow` 看整体约定；之后按阶段用对应命令即可。
- 所有 skill 的名称必须是小写字母 + 数字 + 连字符（kebab-case）。
- 每次阶段交接：上一阶段输出一段可复制的提示词，你复制到新对话，新 Agent 会自动加载下一阶段的 skill。
- 没有单独的“更新进度”命令：`PROGRESS.md` 由 `practice-start` / `practice-log` / `practice-verify` / `practice-handoff`（以及测试阶段的 skill）随做随更新。
- `install-skills.ps1` 只安装 `skills/` 中已有的 skill，会覆盖同名项，不会删除目标目录里的旧项。
