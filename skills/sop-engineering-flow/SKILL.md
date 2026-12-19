---
name: sop-engineering-flow
description: "工程五阶段 SOP 总览（需求→测试准备→实践→测试执行→复核）：阶段地图、术语、目录与产物契约。用户输入 /sop-engineering-flow，或首次使用这套 SOP、不确定下一步用哪个 skill 时加载。"
whenToUse: "用户调用 /sop-engineering-flow，或新接手项目、想确认这套流程如何衔接时。"
metadata:
  workflow: sop-engineering-flow
---

# 工程五阶段 SOP（sop-engineering-flow）

> 版本：v2 · 2026-12-19（新增**需求包 PKG 层**：大需求确认拆法后落盘 `PROGRAM.md` + 子需求 `S-xx/SLICE.md` + 子需求文件夹）

这是这套工程的**标准作业程序（SOP / Standard Operating Procedure）**：规定阶段、角色分工、入口 / 退出判据、产物与记录。
项目从想法走到可信交付的五段式流程：**需求 → 测试准备 → 实践 → 测试执行 → 复核**。
测试拆成实践前后的两段：**测试准备**（实践前，判据先于实现）与**测试执行**（实践后，按计划执行）。
中间产出先放进项目目录下的 `sandbox/`：有需求包时放在 `sandbox/<需求包>/S-xx-<slug>/`，无需求包的小需求放在 `sandbox/<YYYY-MM-DD>-<topic-slug>/`；复核确认后，才由 `/review-to-docs` 合并进 `docs/`。
测试可选：`request-handoff` 按默认规则决定是否进入测试（有可运行产物 / 硬件 → 需要；纯文档 / 设计 → 不适用，写原因）。

若需求大到一个工作组一轮做不完（见 §1.1 规模门），在需求阶段按端到端可交付功能**竖切**成多个**小需求**（`S-xx`）；用户确认拆法后建立**需求包**（`PKG-xx`，`sandbox/<需求包>/PROGRAM.md`）和每片 `S-xx/SLICE.md`；每片交独立工作组重新走完整流程。

本页是 SOP 总览与共享契约；具体动作由 `request-*` / `test-prepare` / `practice-*` / `test-*` / `review-*` 这些 skill 执行。

## 1. 流程地图

| 阶段 | 命令 | 做什么 | 主要产出 |
|---|---|---|---|
| 需求 | `/request-dig` | 分轮问答挖掘需求（含可验证性 / 可测试性线索）；粗问后按「工作组轮次」估规模，超 1 轮则按端到端可交付功能竖切成多个小需求；用户确认拆法后落盘需求包 `PROGRAM.md` + 各片 `SLICE.md`，否则问到收敛 | 单需求：对话结论；大需求：需求包 `PROGRAM.md` + 各 `S-xx/SLICE.md` |
| 需求 | `/request-explain` | 用自己的话复述理解，让用户校验 | 对话里的复述 |
| 需求 | `/request-to-spec` | 落盘本片需求文档（含 §9 验证与可测试性初步）与初始进度；需求包内写到该 `S-xx` 目录 | `REQUEST.md`、`PROGRESS.md` |
| 需求 | `/request-handoff` | 决定是否测试；交接测试准备 Agent 或实践 Agent | `HANDOFF.md` + 可复制提示词 |
| 测试准备 | `/test-prepare` | 从 `REQUEST.md` 验收标准导出测试方法、用例、判据；准备工具 / 台架；提可测试性需求 | `TEST-PLAN.md`、`TEST-TOOLING.md` |
| 实践 | `/practice-start` | 接手、核对、复述计划、开工 | 更新 `PROGRESS.md` |
| 实践 | `/practice-log` | 专家级实践日志：进度、隐藏风险、问题/根因、方案、验证、术语 | 追加 `PROBLEMS.md` |
| 实践 | `/practice-change-request` | 需求要细化/要拍板时：带选项的变更申请，批准后更新 `REQUEST.md` | `REQUEST.md` §8、`PROGRESS.md` |
| 实践 | `/practice-verify` | 实践 Agent 自测：按验收标准逐条验证并留证 | `evidence/`、`PROGRESS.md` |
| 实践 | `/practice-handoff` | 按测试准备情况交接给测试执行 Agent 或复核 Agent | `HANDOFF.md` + 可复制提示词 |
| 测试执行 | `/test-start` | 执行接手：读 TEST-PLAN / TOOLING，核对构建与台架，初始化 TEST-LOG | `TEST-LOG.md` 骨架 |
| 测试执行 | `/test-on-target` | 在板闭环：烧录 → 激励 → SWD/JTAG/RTT/UART 回读 → 对判据 → 留证（兼顾 R-xx 验收） | `TEST-LOG.md`、`evidence/` |
| 测试执行 | `/test-regression` | 回归测试：原功能是否被改坏 | `TEST-LOG.md` |
| 测试执行 | `/test-robustness` | 鲁棒性 / 稳定性：异常输入、边界、故障注入、长稳 | `TEST-LOG.md` |
| 测试执行 | `/test-log` | 测试日志 + 缺陷单 `BUG-xx`（专家语言 + 术语） | 追加 `TEST-LOG.md` |
| 测试执行 | `/test-report` | 测试报告与判定（覆盖矩阵、遗留风险） | `TEST-REPORT.md` |
| 测试执行 | `/test-handoff` | 按结论分流：通过 → 复核；不通过 → 实践修复 | `HANDOFF.md` + 可复制提示词 |
| 复核 | `/review-brief` | 只读 docs 生成项目简报（复核前读懂 / 沉淀后验读） | 对话里的简报 |
| 复核 | `/review-submit` | 独立复核：需求完备性 + 实现验证覆盖 | `REVIEW.md` |
| 复核 | `/review-to-docs` | 把确认后的成果与经验合并进 `docs/` | `docs/` 更新 + 索引 |

常规链路：

`/request-dig` → `/request-explain` → `/request-to-spec` → `/request-handoff`
→（需要测试时，新对话）`/test-prepare` →（新对话）`/practice-start` → 实践（`/practice-log`、`/practice-change-request`、`/practice-verify`）→ `/practice-handoff`
→（已准备测试时，新对话）`/test-start` → 测试执行（`/test-on-target`、`/test-regression`、`/test-robustness`、`/test-log`）→ `/test-report` → `/test-handoff`
→（新对话）`/review-submit` → `/review-to-docs`。

**大需求拆分时**（`request-dig` 规模门判定超过 1 个工作组轮次）：

```
/request-dig（粗问 → 规模评估 → 拆法提案）
  → 用户确认拆法（含首片超限接受）
  → 落盘需求包 sandbox/<需求包>/：
       PROGRAM.md（背景 / 全局约束 PC / 跨片决策 PD / 切片索引）
       S-xx-<slug>/SLICE.md（每片一张小需求卡；未启动前只有这张卡）
  → 每片交独立 request agent（读 PROGRAM.md + 本片 SLICE.md；request 阶段可并行）
      /request-dig（小需求模式）→ /request-explain → /request-to-spec → /request-handoff
      → /test-prepare → /practice-start … /practice-handoff → /test-* → /review-submit → /review-to-docs
  → 实践 / 测试 / 复核按依赖串行；每片复核 + 沉淀 docs 后再下一片；最后做整体验收片
```

- **需求阶段包含“可验证性 / 可测试性”问答**：`request-dig` 会把「每条验收怎么验、需要哪些观测 / 控制接口、现有台架 / 工具」问出来，`request-to-spec` 写进 `REQUEST.md` §9；它只是**测试准备的原料**，完整测试计划 / 工具设计仍由独立测试 Agent 的 `/test-prepare` 完成（不并进需求对话，避免需求与测试同一视角）。
- **是否测试在 `request-handoff` 决定**：有可运行产物 / 硬件 → 需要（先 `/test-prepare` → 实践 → 测试执行）；纯文档 / 设计 → 不适用（写原因，直接实践 → 复核）。
- **测试准备先于实现**：`test-prepare` 只依据 `REQUEST.md` 的验收标准与 §9 线索导出 `TEST-PLAN.md` 的方法 / 用例 / 判据（test oracle），并准备 `TEST-TOOLING.md` + 台架；**不得等代码写完再按实现反推判据**。若需求缺少可观测性 / 测试接口，提 `TR-xx` 可测试性需求，经用户批准写入 `REQUEST.md`，实践必须实现。
- **测试执行**：`practice-handoff` 看到 `TEST-PLAN.md` 已准备 → 交测试执行 Agent（`test-start`）；测试不通过 → `/test-handoff` 输出「实践 Agent 修复」提示词 → 修复（`practice-start`）→ `practice-handoff` 再交测试 → 复测（`test-start` 读已有 TEST-PLAN / REPORT，进入复测轮次）→ …
- **测试通过 / 有条件通过**：`/test-handoff` 输出「复核 Agent」提示词。
- 进度 `PROGRESS.md` 由实践 / 测试 Agent 随做随更新；没有单独的“更新进度”命令。

复核前想先熟悉项目时，可用 `/review-brief` 只读生成一篇项目简报；复核沉淀后也可以再用它检验 docs 是否够一个新人 / 新 Agent 读懂。

## 1.1 规模门与拆分（工作组轮次）

- **时机**：`request-dig` 粗问之后、深挖之前；明显过大可更早触发。不要等全问细了才拆。
- **单位**：`1 个工作组轮次` = 一个工作组（request + test + practice，+ 复核）把一个小需求从 request 到 review 完整收口的一轮（1 份 REQUEST、1 份 TEST-PLAN、practice 一次实现 + 自测、test 一轮执行、1 次 review + docs）。正常“测试不通过 → 修复 → 复测”算同一轮内。**不按人日 / 工期估算**。
- **粗估输出**：`约 N 个工作组轮次 + 规模画像`（功能主题、模块 / 子系统、验收条数、测试环境、高未知、预计轮次）；N > 1 → 拆。
- **参考上限**（默认，可由用户按项目覆盖；由 5 个真实闭环样本校准）：功能主题 1–2；验收条件 ≤6 条；模块 / 子系统 1–2；测试环境 ≤1–2 类；高未知 0（有先尖峰）；代码改动 ≲11 个文件 / ≲1000 行（仅事后参照，不单独判死）；TC 上限待第一片 TEST-PLAN 后校准。
- **切法（竖切，不是横切）**：按端到端可交付验收的功能**竖着切**——每片穿过它所需的适配 / 协议 / 应用 / 测试各层（含自己的测试 / 证据），交付一个用户 / 测试可观察、能独立判定的结果。**不是**按代码层 / 目录 / 单个模块原语切；超限继续按子功能 / 子场景竖拆。**首片 = 最小端到端闭环 + 公共底座**；后续复用。**每片验收含与已交付部分的集成 + 回归**；最后单列“整体验收”小需求。**高未知**先开限时尖峰（≤1 个工作组轮次、通常更短，产出证据 + 重估，不承诺完整功能）。
- **横切只配做片内步骤**：按层 / 目录 / 模块 / 原语拆解（如“先写驱动”“先做 ISDU 编解码”）可用于片内实施步骤、人员分工和并行，**不是交付单位，不单独计验收**；模块完成不等于 `R-xx` 已验证。**自检**：这片能否不依赖尚未完成的别片，单独演示并按判据判定？不能 → 它不是 `S-xx`。例：“完成 ISDU 编解码”是横切；应写成“主站经真实链路读写参考设备一个 ISDU 参数并回读一致”，编解码 / 驱动 / 调度只是该片内的步骤。
- **首片例外**：首片可超 1 轮 / 参考上限，但必须用户明确接受并写进卡。
- **拆分产物**：先在对话里给拆法提案（公共背景 / 约束 + 同批清单 + 每片 `S-xx` 小需求卡：目标、范围、本片不做、前置依赖、约束摘要、粗估 N 轮 + 规模画像、验收方向、待确认点）。**用户确认拆法后**，把它落成需求包：`sandbox/<需求包>/PROGRAM.md` + `S-xx-<slug>/SLICE.md`。拆法未确认前不落盘；确认后不设详细总盘 / ROADMAP、不提前写各片正式 REQUEST；同批清单是静态索引，每片仍是独立小需求。
- **拆分出口**：原范围全部有归属（某片或用户确认不做）；每片装得进 1 轮 / 用户接受首片超限；卡可独立交出去；有首片与整体验收；依赖清楚；用户确认拆法；**确认后需求包已落盘**（`PROGRAM.md` + 每个 `S-xx-<slug>/SLICE.md`，可独立定位）。**SLICE 不是正式 REQUEST**，每片由独立 request agent 重新 `request-dig`（小需求模式）。
- **每片独立闭环**：request 阶段可并行；**实践 / 测试 / 复核按依赖串行**；每片测试通过 / 有条件通过后都 `/review-submit` → `/review-to-docs` 沉淀，再做下一片。后片进入实践前必须先读前置片 `REQUEST.md` / `REVIEW.md` / 接口与现状并核对（不一致先对齐 / 变更申请）。每个 request agent 发现本片超 1 轮 → 停下来，再拆或用户接受。

## 1.2 需求包模式（大需求）

- **触发**：大需求按 §1.1 拆成 >1 个 `S-xx` 且用户确认拆法时建立需求包；需求包编号 `PKG-xx`（如 `PKG-01`）。单片小需求不建需求包。
- **目录**：

  ```text
  <工程>/sandbox/<YYYY-MM-DD>-<program-slug>/     ← 需求包目录（PKG-xx）
    PROGRAM.md                                    ← 背景 / 全局约束 PC / 跨片决策 PD / 切片索引
    S-01-<slug>/                                  ← 子需求：已启动
      REQUEST.md  PROGRESS.md  HANDOFF.md  ...
    S-06A-<slug>/                                 ← 子需求：未启动时只有 SLICE.md
      SLICE.md
    S-06B-<slug>/SLICE.md
    S-07-acceptance/SLICE.md
  ```

- **`PROGRAM.md`**：需求包的持久导航与全局依据，含背景、总目标（`PG-xx`）、总范围 / 非目标、全局约束（`PC-xx`）、跨片决策（`PD-xx`）、切片索引（ID / 名称 / 目标 / 依赖 / 粗估 / 状态快照 / 链接）、跨片变更记录。**不写各片 `R-xx` / 验收标准 / 测试计划**；不是第二份需求，也不是完整 ROADMAP。
- **`SLICE.md`**：每片的最小需求卡（目标、范围、本片不做、前置依赖、继承约束、粗估、验收方向、待本片 request-dig 确认项）。立项时创建，不替代正式 REQUEST；片内 `REQUEST.md` 落盘后，细节以 `REQUEST.md` 为准，`SLICE.md` 保留为立项快照（可标“已被 REQUEST vX 取代/只更新链接”）。
- **生命周期**：
  1. `/request-dig`（大需求）拆法提案 → 用户确认 → 落盘 `PROGRAM.md` + 各片 `SLICE.md`。
  2. 每片交独立 request agent，读 `PROGRAM.md` + 本片 `SLICE.md` 后做 request 阶段；`/request-to-spec` 在**本片目录**写 `REQUEST.md` / `PROGRESS.md`。
  3. 每片独立走 `test-prepare → practice → test → review → docs`；request 阶段可并行，实践 / 测试 / 复核按依赖串行。
  4. 状态：各片 `PROGRESS.md` 是唯一实时进度；`PROGRAM.md` 的切片状态只是带日期的快照，在阶段交接 / 收口时更新；冲突时以片 `PROGRESS.md` 为准。
  5. 跨片变更（新增 / 合并 / 重排 / 拆分切片、改全局约束或接口）：先用户拍板；更新 `PROGRAM.md`（PD + 变更记录）与受影响 `SLICE.md` / `REQUEST.md`。已发布 `S-xx` 编号不改；从原片再拆可加 A/B（如 `S-06A` / `S-06B`）。
  6. 整体验收仍单列一片（如 `S-07`），依赖全部功能片。
- **存量迁移**：需求包规则之前建立的会话（如 `sandbox/<date>-s01-cockpit/`）可继续保留原路径，并在 `PROGRAM.md` 标为 legacy；处于测试 / 复核 / 证据引用中的目录不要强行搬，待阶段稳定后迁移并同步更新链接。
- **禁止**：把 `PROGRAM.md` 写成各片需求汇总 / 总 ROADMAP；一口气预写所有片的正式 REQUEST；把索引状态当成实时状态。

## 2. 术语（建议统一这样用）

- **收敛**：描述**过程**。经过几轮问答，新的问题分支越来越少、不再冒出新方向、剩余待决项可以收尾 —— “需求已收敛”。
- **完备**：描述**结果属性**。需求覆盖目标、范围、非目标、约束与验收标准；每条可判定；无矛盾；无阻断性未决项 —— “需求已完备”。
- **闭环**：描述**交付属性**。每条需求都能追溯到实现与验证证据，没有悬空项 —— “需求—实现—验证闭环”。经验沉淀进 docs 是后续长期维护动作，不叫闭环。
- **需求包（requirement package / program，`PKG-xx`）**：大需求确认拆法后的持久容器，位于 `sandbox/<YYYY-MM-DD>-<program-slug>/`，含 `PROGRAM.md`（全局背景 / 约束 / 索引）与各子需求目录。需求包自身不是一份 REQUEST，不直接承载 `R-xx`；全局层用 `PG-xx`（包目标）、`PC-xx`（全局约束）、`PD-xx`（跨片决策）。
- **小需求 / 切片（small requirement / slice）**：拆分后的独立交付单位，编号 `S-xx`（从原片再拆可用 `S-xxA/B`）；需求包内的位于 `S-xx-<slug>/`，独立小需求位于 `sandbox/<date>-<slug>/`；每个小需求有自己独立的 `REQUEST.md`、`PROGRESS.md` 等，走完整 `request → test-prepare → practice → test → review → docs` 闭环。跨片引用写 `S-xx`（必要时 `S-xx/R-xx`）；片内 `R-xx` 只在本片有效。
- **竖切 / 横切（vertical / horizontal slice）**：竖切按可观察行为切、穿过所需各层，每片可独立交付验收——本 SOP 的 `S-xx` 只采用竖切；横切按层 / 目录 / 模块原语切，只适合片内实施分工与并行。“按功能模块拆”在本 SOP 里指端到端可交付的功能模块，不是代码功能模块。
- **工作组轮次（workgroup round）**：一个工作组（request + test + practice，+ 复核）把一个小需求从 request 到 review 完整收口的一轮；含正常的“测试不通过 → 修复 → 复测”。规模估算的单位，不是人日。
- **规模画像（size profile）**：功能主题、模块 / 子系统、验收条数、测试环境、高未知、预计轮次等粗估画像；用于判断一个需求是否装得进 1 个工作组轮次。
- **拆分包 → 需求包**：拆法先以对话里的“拆法提案”出现（公共背景 / 约束 + 同批清单 + 每片 `S-xx` 小需求卡）；用户确认后落为需求包：`PROGRAM.md` + 每片 `S-xx-<slug>/SLICE.md`。不设详细总盘 / ROADMAP；同批清单是静态索引，不是实时状态。
- **尖峰（spike）**：为消除高风险未知而开的限时小需求（≤1 个工作组轮次、通常更短）；只产出证据 + 决策 + 重估，不承诺完整功能。
- **首片 / 整体验收**：首片 = 最小端到端闭环 + 公共底座；可超 1 轮但须用户明确接受。整体验收 = 所有功能片之后单列的跨模块 / 官方套件 / 整机收口小需求。
- **测试左移 / 测试先行（shift-left / test-first；ATDD = 验收测试驱动开发）**：在实现之前，从需求 / 验收标准导出测试方法与判据，并准备测试台架。
- **可测试性（testability）**：可观测性（observability，能读到状态 / 日志 / 遥测）+ 可控性（controllability，能施加激励 / 注入故障）。缺它 → 需求里补「可测试性需求 `TR-xx`」。
- **测试判据（test oracle）**：判定通过 / 失败的依据，来自 `REQUEST.md` 的验收标准；不能由实现反推（否则是 implementation-coupled tests / 削足适履）。
- **测试台架（test harness / test bench / fixture / DUT）**：驱动被测设备（DUT）、施加激励并采集证据的硬件与脚本环境。
- **在板闭环测试**：烧录目标固件 → 施加激励 → 经 SWD / JTAG / RTT / UART 等调试接口回读观测 → 与验收判据比对 → 结论 / 复测。标准叫法 **on-target verification（在板验证）**。
- **回归测试（regression test）**：改动后确认**原有功能没有退化**。
- **鲁棒性 / 稳定性测试（robustness / stability, soak）**：异常输入、边界、故障注入、长时间运行下是否稳定可恢复。
- **冒烟检查（smoke check）**：只指浅层健康检查（启动、通信、最小应答），**不是**鲁棒性；可作为在板闭环的第一步。
- **需求文档（活文档 / living document）**：`REQUEST.md` 在需求阶段确认后落盘为 v1；**实践阶段由实践 Agent 直接维护、随做随改**。每次实质修改在 §8 变更记录追加一行（日期、改了什么、为什么/依据），并告知用户；它没有“冻结”这一说。

推荐说法：需求阶段先**收敛**，确认**完备**后落盘；实践前先**测试准备**（判据先于实现）；实践阶段把 `REQUEST.md` 当**活文档**持续维护；测试执行阶段用**在板闭环 + 回归 + 鲁棒性**取证；复核阶段验收**闭环**。
只谈“需求逐渐完善”时，用“**收敛**”最准确；不要用“闭环”指代内容变完整。

## 3. 目录与产物契约

- **项目目录**：用户正在做的工程文件夹（如 `D:\Projects\My Project`）。确定顺序：交接单 / `PROGRESS.md` / 用户指定 → 当前工作目录本身若就是一个工程文件夹则直接用它 → 若当前目录是多个工程的共同父目录（如 `D:\Projects`）或仍无法判断，先问用户，不要猜。**不要**向上找 `.git` 代替工程目录——上层可能是多个工程共用的仓库。
- **需求包目录 `<program>`**：`<项目目录>/sandbox/<YYYY-MM-DD>-<program-slug>/`（日期取建包当天，如 `sandbox/2026-12-19-be-a-boss/`）；含 `PROGRAM.md` 与各 `S-xx-<slug>/` 子需求目录；需求包 ID 为 `PKG-xx`。
- **会话目录 `<conv>`**：一律指**相对 `sandbox/` 的路径**。
  - 需求包内：`<program>/S-xx-<slug>/`。包初始化时为每个切片建目录与 `SLICE.md`；进入 request 后才写 `REQUEST.md` / `PROGRESS.md` 等。从原片再拆用 `S-xxA/B`（如 `S-06A` / `S-06B`），原编号不改。
  - 独立小需求（无需求包）：`<YYYY-MM-DD>-<topic-slug>/`，与原规则一致；用户指定名字用用户的，已有同主题目录就复用。
  - 需求包规则之前的旧会话可保留原路径，在 `PROGRAM.md` 标 legacy；迁移时同步更新所有链接，测试 / 复核进行中不要搬目录。
- **需求包文档**：`PROGRAM.md` 位于 `<program>/`，是需求包导航 + 全局约束 / 跨片决策 + 切片索引；不写成各片需求正文、不设完整 ROADMAP。`SLICE.md` 位于每个 `S-xx-<slug>/`，是启动前的小需求卡；正式 `REQUEST.md` 落盘后以 `REQUEST.md` 为准。
- 固定文件名（英文小写，内容用项目语言，默认中文）：

| 文件 | 角色 | 谁写 |
|---|---|---|
| `PROGRAM.md` | 需求包导航：背景、包目标 PG、全局约束 PC、跨片决策 PD、切片索引（静态快照）、跨片变更记录；不是第二份需求 | `request-dig`（大需求，用户确认拆法后）创建；阶段交接 / `review-to-docs` / lead 维护 |
| `SLICE.md` | 子需求卡（启动前）：目标、范围、本片不做、前置依赖、继承约束、粗估、验收方向、待确认；不是正式 REQUEST | `request-dig` 建包时创建；REQUEST 落盘后保留为立项快照 / 链接 |
| `REQUEST.md` | 需求文档（活文档，本片唯一需求来源；含 §9 验证与可测试性初步；来自需求包时头部记需求包路径 / PROGRAM.md、SLICE.md / 前置依赖） | request-to-spec 创建；实践阶段由实践 Agent 直接维护并记 §8；test-prepare 经用户批准可追加 `TR-xx` 可测试性需求 |
| `PROGRESS.md` | 进度与需求覆盖，唯一进度来源 | 需求阶段初始化；实践 / 测试阶段随做随更新 |
| `PROBLEMS.md` | 实践日志：进度、隐藏风险、问题/根因、方案、验证、术语；`P-01` 起追加 | practice-log |
| `TEST-PLAN.md` | 测试计划与用例（`TC-xx`）、判据（oracle）、可测试性需求（`TR-xx`） | test-prepare 产出；test-start 补执行信息并记变更 |
| `TEST-TOOLING.md` | 测试工具 / 台架 / 就绪检查 | test-prepare；test-start 补执行环境 |
| `testbed/` | 测试脚本 / 夹具 / 配置（可选目录） | test-prepare 建；长期资产由 review-to-docs 收录 |
| `TEST-LOG.md` | 测试运行记录 + 缺陷单（`BUG-xx`），专家语言 + 术语 | test-start 建骨架；test-on-target / regression / robustness 记运行；test-log 记缺陷 |
| `TEST-REPORT.md` | 测试报告：覆盖矩阵 + 测试结论（`通过` / `有条件通过` / `不通过` / `不适用`） | test-report |
| `HANDOFF.md` | 当前交接单（需求→测试准备 / 实践、测试准备→实践、实践→测试执行 / 复核、测试执行→复核 / 实践修复） | request-handoff、test-prepare、practice-handoff、test-handoff |
| `REVIEW.md` | 复核报告 | review-submit |
| `evidence/` | 原始证据（命令输出、截图、日志、遥测等） | 实践、测试按需；复核只追加 `review-*` 证据文件 |

- 编号：`PKG-` 需求包、`PG-` 需求包目标、`PC-` 全局约束、`PD-` 跨片决策、`S-` 小需求 / 切片（可用 `S-xxA/B` 后缀）、`G-` 目标（片内）、`R-` 需求、`C-` 约束（片内）、`D-` 决策（片内）、`Q-` 未决问题/假设、`P-` 实践问题、`TR-` 可测试性需求、`TC-` 测试用例、`BUG-` 测试缺陷。`S-xx` 用于跨片引用；片内 `R-xx` 只在本片有效（跨片引用写 `S-xx` 或 `S-xx/R-xx`）。跨文件引用需求包条目写 `PKG-xx/PROGRAM#PC-xx` / `PD-xx`。编号一旦给出不复用、不改号。
- 优先级：`Must`（必须）/ `Should`（应该）/ `Could`（可选）。
- 需求条目状态（`REQUEST.md` §4 的“状态”列）：`生效` / `不做（用户确认）`。假设、待定只放 §7 的 `Q-xx`，不写成 `R-xx` 需求。
- 阶段：`需求` / `测试准备` / `实践` / `测试执行` / `复核`；`PROGRESS.md` 的 `当前状态`：`未开始` / `进行中` / `阻塞` / `待测试` / `待复核` / `已完成`。
- 需求覆盖状态（`PROGRESS.md`）：`未开始` / `进行中` / `已实现（未验证）` / `已验证` / `阻塞` / `不做（用户确认）`。
- 测试结论四档：`通过` / `有条件通过` / `不通过` / `不适用`；缺陷严重度：`Blocker` / `Critical` / `Major` / `Minor`。
- 复核结论三档：`通过` / `有条件通过` / `驳回`。

## 4. 全局规则

1. **单一真源**：片内需求只认 `REQUEST.md`；进度只认 `PROGRESS.md`；实践问题只认 `PROBLEMS.md`；测试计划 / 判据只认 `TEST-PLAN.md`；测试工具 / 台架以 `TEST-TOOLING.md` 为准；测试运行 / 缺陷只认 `TEST-LOG.md`；测试结论只认 `TEST-REPORT.md`。需求包级全局约束 / 决策只认 `PROGRAM.md`（`PC-xx` / `PD-xx`）；`PROGRAM.md` 的切片索引与状态只是带日期的快照，冲突时以各片 `PROGRESS.md` 为准。其他文件引用它们（给路径/编号），不整段复制。
2. **证据诚实**：区分“设计/推断”与“已验证”。没实际跑过的验证就写“未验证”，不升档、不编造。项目若有 `设计/验证/量产` 之类的证据档位制度，沿用项目自己的。
3. **需求文档是活文档**：实践阶段可以直接修改 `REQUEST.md`（改条目、加条目、调整验收标准），但每次实质修改必须在 §8 变更记录追加一行（日期、改了什么、为什么/依据），并在回复里告知用户。涉及范围 / 验收口径的重大变化、或需要用户在多个方案里拍板的，先用 `/practice-change-request` 提带选项的申请，等批准后再改。不允许无记录地改需求。
4. **阶段门禁**：`docs/` 只在 `/review-to-docs` 阶段改；未确认的 `sandbox/` 内容不直接进长期文档。需要测试的项目：`test-prepare` → 实践 → 测试执行；测试结论为 `通过` / `有条件通过` 后才进入复核；`不通过` 先回实践修复再复测。不删 sandbox，不主动 `git commit`/push，除非用户要求。
5. **幂等**：重复运行同一个 skill = 更新/补齐，不产生重复文件或重复条目；保留历史变更记录。
6. **项目约定优先**：动文件前先看项目根 `AGENTS.md`、`README.md` 与 `docs/` 现状；沿用已有命名、术语、文档结构、模板与安全规则。
7. **写给下一位 Agent**：产物按“冷启动接手”标准写：路径、状态、下一步、依赖清晰；带时间戳，并提醒“状态只在此刻为真”。
8. **重大变更用户拍板**：方向、范围、验收口径、取舍的重大变化由用户决定；agent 负责给选项与推荐，不替用户拍板。实践中的细节修正可直接维护 `REQUEST.md`，但必须记入 §8 并告知用户。
9. **操作限定在工程目录**：本工作区上层可能是多个工程共用的 git 仓库；`git` 命令用 `git -C <工程目录> status --short -- .` / `git -C <工程目录> diff --stat -- .` 限定到该工程，不要用整仓状态判断某个工程的改动。
10. **测试独立**：测试 Agent 只测不改（不改代码 / 固件 / `docs/`）；测试准备阶段可在 `testbed/` 创建测试脚本 / 夹具，经用户批准可把 `TR-xx` 可测试性需求写入 `REQUEST.md`（记 §8）；缺陷交回实践 Agent 修，再由测试复测。测试判据来自 `REQUEST.md` + `TEST-PLAN.md`，不是实践 Agent 的 `PROGRESS.md` 自述。
11. **判据先于实现**：`TEST-PLAN.md` 的验收判据必须在测试准备阶段从 `REQUEST.md` 派生；实践后不能为了让测试通过而放宽判据。需求变更后要同步更新 `TEST-PLAN.md` 并记变更记录。
12. **规模门先于深挖**：`request-dig` 粗问后先按工作组轮次估规模；超 1 轮 / 参考上限 / 高未知 → 按端到端可交付功能竖切成小需求（`S-xx`）并先提出拆法；用户确认后落盘需求包（`PROGRAM.md` + 各片 `SLICE.md`）。不得等全问完才拆。人日 / 工期不作为门槛。
13. **拆法确认后需求包落盘，不做详细总盘**：拆法未确认前不落盘；用户确认拆法后，必须建 `sandbox/<program>/PROGRAM.md` 与每片 `S-xx-<slug>/SLICE.md`（公共背景、全局约束/决策、切片索引、小需求卡）。不建完整 `ROADMAP.md` / 总盘，不提前写各片 `REQUEST.md` / `R-xx`。确认后仍做覆盖检查，不丢原始范围；未落盘的需求包不算拆分收尾。
14. **每片独立闭环（含需求包内）**：每个 `S-xx` 交独立 request agent 读 `PROGRAM.md` + 本片 `SLICE.md` 后重新 `request-dig`；`REQUEST.md` / `PROGRESS.md` 等只写在本片目录；request 阶段可并行，实践 / 测试 / 复核按依赖串行；每片复核 + 沉淀 docs 后再下一片；后片实践前对齐前置片 `REQUEST.md` / `REVIEW.md` / 接口与现状。后片不得把同批其他片或“整体验收”计入本片范围。
15. **需求包级变更**：新增 / 合并 / 重排 / 拆分切片，或改全局约束 `PC` / 跨片决策 `PD` / 跨片接口，由用户拍板；批准后更新 `PROGRAM.md`（PD + 跨片变更记录）与受影响 `SLICE.md` / `REQUEST.md`。已发布 `S-xx` 编号不改；从原片再拆用 `S-xxA/B`。切片状态变化在阶段交接或收口时更新 `PROGRAM.md` 索引快照；冲突时以片 `PROGRESS.md` 为准。
16. **SKILL 路径变量**：各阶段 skill 的 `<conv>` 一律是相对 `sandbox/` 的路径——独立小需求是 `<YYYY-MM-DD>-<slug>`，需求包内子需求是 `<需求包目录>/<S-xx-slug>`。模板中的 `sandbox/<conv>/...` 自动适配嵌套；不要为需求包内子需求另建平行目录。`PROGRAM.md` / `SLICE.md` 只做导航与立项，不代替本片 `REQUEST.md`。

## 5. 常见误用

- 没收敛就写 spec → 先把开放问题问完（`/request-dig`）。
- 需求很大还一路问到底 → 粗问后先过规模门；超 1 轮先拆或先尖峰，别等写完大 REQUEST 才发现超大。
- 把 `R-xx` 编号拆碎、但全放同一批交付 → 总量没变；要拆成多个独立闭环的小需求（`S-xx`）。
- 按架构层 / 代码目录拆（“先 DL 后 AL”）→ 每片要端到端可验收；按功能模块切 = 按端到端可交付功能竖切，不是按代码功能模块横切。
- 用人日 / 工期当拆分门槛 → 用工作组轮次 + 规模画像。
- 拆成多片后自己替各片写详细 REQUEST → 需求包 / `SLICE.md` 只是输入；每片交独立 request agent 重新 dig。
- 拆完只在对话里、工程里没有需求包 → 用户确认拆法后必须建 `PROGRAM.md` + 各片 `S-xx-<slug>/SLICE.md`；否则拆分没收尾，也没有可交接的落点。
- 把 `PROGRAM.md` 写成第二份需求 / 总 ROADMAP → 只放全局背景、PG/PC/PD、切片索引与跨片变更；各片 `R-xx` / 验收 / 测试计划仍在自己的 `REQUEST.md` / `TEST-PLAN.md`。
- 一口气预写所有片的正式 REQUEST → 建包时每片只写 `SLICE.md`；等该片进入 request 阶段再写 `REQUEST.md`。
- 拿 `PROGRAM.md` 的切片状态当实时进度 → 索引只是带日期的快照；以各片 `PROGRESS.md` 为准，阶段交接 / 收口时更新索引。
- 把同批其他片或“整体验收”塞进本片 → 每个 request / handoff / TEST-PLAN / REVIEW 只承接自己的 `S-xx`；跨片只引用 `PD` / 前置片，不纳入本片验收。
- 拆完不检查原范围 → 拆分出口做覆盖检查；暂不做的进“不做（用户确认）”，不能悄悄漏。
- 拆分后 request 阶段并行，但实践前不读前置片接口 → 后片开工前先对齐前置片 REQUEST / REVIEW / 接口与现状。
- 复述＝照抄用户原话 → 用 `/request-explain` 重写并标出不确定项。
- 等代码写完再设计测试 → 削足适履；实践前先 `/test-prepare`，判据来自 `REQUEST.md`。
- 测试方法 / 用例跟着实现走 → 判据（oracle）必须来自验收标准；必要时先补可测试性需求。
- 可测试性需求只写在测试计划里 → 经用户批准写入 `REQUEST.md`，实践必须实现。
- 实践时无记录地改需求 → 可以直接改 `REQUEST.md`，但要在 §8 变更记录记明并告知用户；重大变化先问用户。
- 把 `REQUEST.md` 当冻结文档不敢改 → 它是活文档，实践 Agent 直接维护并记录即可。
- 所有小修都提变更申请 → 只有需要用户拍板的才走 `/practice-change-request`；普通细化直接改 + §8 记录。
- 拿“文档里写了”当验证 → 看证据，实际跑检查（`/practice-verify` 自测，`test-*` 独立测试）。
- 把“冒烟测试”当鲁棒性 → 冒烟只是浅层健康检查；原功能回归用 `/test-regression`，异常 / 长稳用 `/test-robustness`。
- 只烧录成功就算闭环 → 必须有“激励 → 回读观测 → 对判据 → 结论”的闭环证据（`/test-on-target`）。
- 测试 Agent 顺手改代码 → 只测不改；缺陷单交回实践 Agent 修再复测。
- 测试不通过直接进复核 → `/test-handoff` 应回实践修复，再复测。
- 把 sandbox 整个复制进 docs → 按 `/review-to-docs` 合并、去重、更新索引。
- 把 `/practice-log` 写成一句“已修好” → 按「开发进度 / 隐藏风险 / 表层问题 / 根本问题 / 解决方案 / 验证思路 / 术语」写全，用专家语言。
