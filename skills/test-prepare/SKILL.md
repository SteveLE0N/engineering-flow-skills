---
name: test-prepare
description: "测试准备（实践前）｜从需求导出测试方法与工具：读 REQUEST.md 的验收标准（不依赖新实现），写 TEST-PLAN.md 与 TEST-TOOLING.md，提出可测试性需求并准备测试台架。用户输入 /test-prepare 或需求交接要求先做测试准备时使用。"
whenToUse: "用户调用 /test-prepare；收到「需求 → 测试准备」交接提示词后加载；在实践开始前确定测试方法、判据与工具时。"
metadata:
  workflow: sop-engineering-flow
  phase: test-prepare
  step: 1
---

# test-prepare — 测试准备（实践前）

在实践开始前，围绕功能需求确定**怎么测、用什么测**：产出 `TEST-PLAN.md`（测试方法 / 用例 / 判据）与 `TEST-TOOLING.md`（测试台架 / 工具 / 自检）。
核心原则：**测试判据先于实现**——判据（test oracle）来自 `REQUEST.md` 的验收标准，不能来自已经写出来的代码；否则就是削足适履（implementation-coupled tests）。

前置：收到「需求 → 测试准备」交接。你是**测试准备 Agent（测试 Agent 的前段）**。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。
>
> **需求包模式（若适用）**：`<conv>` 在需求包内是 `<需求包>/S-xx-<slug>/`。先读 `../PROGRAM.md`（全局约束 PC / 跨片决策 PD / 索引）与本片 `SLICE.md`；本片测试判据仍只来自 `REQUEST.md` 和本片范围，不把其他片或整体验收纳入。

## 做

1. **找到工程目录与会话目录**：用交接 / 用户给的路径；不清楚就问。
2. **按顺序读**：
   - `sandbox/<conv>/HANDOFF.md`
   - `sandbox/<conv>/REQUEST.md`（现行版；逐条看验收标准）
   - 若 `REQUEST.md` 来自需求包：读 `../PROGRAM.md` 与本片 `SLICE.md`；若头部有前置依赖，再读前置片 `REQUEST.md`、`REVIEW.md` 与接口 / 现状；只按本片范围准备测试。前置片尚未完成时，把接口 / 前置状态记为待对齐风险，不假设已就绪。
   - `REQUEST.md` 的 §9「验证与可测试性（初步）」：需求阶段已问出的验证方式、观测接口、现有台架 / 工具线索
   - `sandbox/<conv>/PROGRESS.md`、`PROBLEMS.md`（若已有）
   - 工程 `AGENTS.md`、`README.md`、`docs/`（既有测试规范、安全红线、接口 / 硬件资料）
   - 既有系统 / 旧版本 / 器件手册（用于设计台架与观测方式）
   - **不要读尚未实现的新代码来反推判据**（实践还没开始；判据必须先来自需求）
3. **测试方法（写进 `TEST-PLAN.md`）**：
   - 逐条 `R-xx` 找验收标准（结合 §9 验证线索）；模糊 / 不可判定 / 缺验收 → 列出来问用户（标 `Q`），不要自己补；
   - 只覆盖本片的生效 `R-xx`；其他片与“整体验收”不在本片测试范围；本片若为首片超限，核对用户接受记录。
   - **竖切自检**：本片 `REQUEST.md` 的目标 / 验收里必须有用户或测试可观察、可独立判定的端到端结果；若验收全是“某层 / 某模块 / 某原语完成”而无外部可观察行为 → 不是可测试的竖切片，停下来向用户指出，回 `/request-dig` 重切，不要把它当纯模块单测来测。
   - 测试策略：测哪些类型（在板闭环 / 回归 / 鲁棒性 / 稳定性）、范围、风险优先级；
   - 用例 `TC-xx`：每条至少映射一个 `R-xx`；写清前置条件、激励 / 步骤、期望结果 / 判据（oracle）、证据计划；按需包含正例、负例、边界；
   - 覆盖矩阵：`R-xx → TC-xx`；所有生效 `Must` 必须覆盖；
   - 入口 / 退出条件；测试结论词表（通过 / 有条件通过 / 不通过 / 不适用）；
   - 风险与假设。
4. **可测试性需求 `TR-xx`（关键）**：
   - 检查：要观测什么、要控制 / 激励什么？需要哪些接口？（SWD / JTAG / RTT / UART、日志、测试点、调试命令、版本 / 哈希回读、遥测、故障注入钩子…）
   - 写成 `TR-01`…：需求 / 条件、为什么需要、如何验证、优先级；
   - **交用户批准**：给选项 / 影响 / 推荐。用户批准后写入 `REQUEST.md`（作为新的 `R-xx` 或 `C-xx`，并在 §8 变更记录追加：日期 / 改了什么 / 依据），同时更新 `TEST-PLAN.md` 的覆盖；用户不批准 → 写进 `TEST-PLAN.md` 的「未采纳 / 已知限制」，并说明对测试的影响；
   - 未经批准不要擅自改 `REQUEST.md`。
5. **测试工具 / 台架（写进 `TEST-TOOLING.md`，脚本放 `sandbox/<conv>/testbed/`）**：
   - 设计 test harness：烧录 / 复位、激励 / 模拟、观测采集（SWD / JTAG / RTT / UART、日志、仪器）、夹具 / 接线 / 限流；
   - 记录工具、版本、运行命令、证据命名；
   - 做 **tooling readiness check（工具就绪自检）**：能做的现在做；需上板才能验的标 `待上板确认`，写清上板后的第一步；
   - 测试工具尽量使用对外接口 / 协议 / 可观测接口（黑盒 / 行为），不依赖内部私有实现。
6. **写 `HANDOFF.md`（测试准备 → 实践）**，并在对话里输出给**实践 Agent** 的可复制提示词（模板见下）。
7. **更新 `PROGRESS.md`**：关键变更记录追加“测试准备完成：TEST-PLAN vN / TEST-TOOLING 就绪 / TR 批准情况”；若来自需求包，只更新 `../PROGRAM.md` 本片状态快照为 `实践（测试准备完成，<日期>）`；不改 `docs/`、不改实现 / 固件。
8. **回复用户**：测试策略摘要、TC 数、TR 决策、tooling readiness、阻塞项、下一步（复制提示词给实践 Agent）。

## TEST-PLAN.md 模板

````markdown
# 测试计划：<标题>

- 版本：v1 · <YYYY-MM-DD>（测试准备阶段产出；执行期改动记入 §变更记录）
- 测试人：测试 Agent（测试准备）
- 需求文档：`REQUEST.md` v<版本>
- 测试结论词表：通过 / 有条件通过 / 不通过 / 不适用

## 1. 范围与策略

- 必测：Must R-xx；抽测：…；不测：…（原因）
- 本轮重点：功能验收 / 回归 / 鲁棒性 / 稳定性
- 判据来源：`REQUEST.md` §4 的验收标准（不得依赖实现细节）

## 2. 入口条件

- [ ] 需求已确认（`REQUEST.md` 已落盘）
- [ ] 测试台架与工具就绪（见 `TEST-TOOLING.md`）
- [ ] 构建 / 固件可复现（执行时补 commit / 版本 / 哈希）

## 3. 退出条件（判据）

- 所有生效 Must 都有测试结果与证据；
- 无未关闭的阻断缺陷（Blocker）；
- 未验证项明确列出。

## 4. 测试用例

| TC | 关联 R-xx | 类型 | 前置条件 | 步骤 / 激励 | 期望结果 / 判据（oracle） | 证据计划 |
|---|---|---|---|---|---|---|
| TC-01 | R-01 | 在板闭环 | … | … | … | `evidence/test-…` |

## 5. 可测试性需求（TR）

| TR | 需求 / 条件 | 为什么需要 | 如何验证 | 状态（待批准 / 已入 REQUEST / 未采纳） |
|---|---|---|---|---|
| TR-01 | … | … | … | 待批准 |

## 6. 风险与假设

## 7. 变更记录

| 日期 | 版本 | 改了什么 | 原因 / 依据 |
|---|---|---|---|
| <日期> | v1 | 测试准备初稿 | 需求基线 |
````

用例类型用：`在板闭环` / `回归` / `鲁棒性` / `稳定性`。能合并的就合并，别为凑数拆碎；优先级按“高风险 / Must / 改动影响面”排序。

## TEST-TOOLING.md 模板

````markdown
# 测试工具与台架：<标题>

- 日期：<YYYY-MM-DD>
- 对应计划：`TEST-PLAN.md` v<版本>
- DUT / 构建：<板卡、固件构建方式；commit / 版本 / 哈希执行时补>
- 供电 / 限流 / 夹具 / 测试点：…
- 调试 / 观测接口：SWD / JTAG / RTT / UART（端口、波特率、通道）；其他仪器
- 激励 / 模拟：…
- 工具与版本：…
- 脚本 / 配置：`sandbox/<conv>/testbed/…`（用途、怎么运行）
- 证据采集：格式、命名（`evidence/test-T<轮次>-<TC>-<说明>.log`）、保存位置

## Tooling readiness check

- [ ] 工具可运行（版本、依赖）
- [ ] 串口 / SWD / RTT 能连通（有 DUT 时）
- [ ] 激励 / 采集 / 解析链路可跑通
- [ ] 证据命名与目录就绪
- 未验证项：<待上板确认 …>

## 已知限制 / 风险
````

## HANDOFF.md 模板（测试准备 → 实践）

````markdown
# 交接单：测试准备 → 实践

- 生成时间：<YYYY-MM-DD HH:MM>
- 工程目录：`<绝对路径>`
- 需求包：<非需求包：— / PKG-xx｜名称；`sandbox/<program>/PROGRAM.md`>
- 会话目录：`sandbox/<conv>/`
- 交接人：测试准备 Agent；接手：实践阶段 Agent
- 需求文档：`REQUEST.md` v<版本>（现行版；变更记录见 §8）
- 小需求：<S-0x｜名称（来自需求包 PKG-xx）/ 非拆分：—>
- 前置依赖：<无 / S-0y 已完成；需读 <路径>/REQUEST.md、REVIEW.md 与接口>
- 测试准备：`TEST-PLAN.md` v<版本>；`TEST-TOOLING.md`（就绪 / 待上板项）
- 已批准的可测试性需求：TR-xx → REQUEST.md R-xx / C-xx（或：无）
- 当前状态：待实践

> 以下只在此刻为真；接手后先核对文件与实际状态，再行动。

## 1. 先读什么（按顺序）

1. 本文件
2. `sandbox/<conv>/REQUEST.md`（需求文档）
3. `sandbox/<conv>/TEST-PLAN.md`（测试用例 / 判据）
4. `sandbox/<conv>/TEST-TOOLING.md`（测试台架与可测试性条件）
5. `sandbox/<conv>/PROGRESS.md`、`PROBLEMS.md`
6. 若来自需求包：`sandbox/<program>/PROGRAM.md` 与本片 `SLICE.md`
7. 工程 `AGENTS.md`、`README.md`、`docs/` 与相关代码 / 产物

## 2. 测试准备结论

- 测试策略摘要：…
- 已批准的可测试性需求 / 必须满足的观测条件：…
- 待上板确认项：…

## 3. 对实践的要求

- 实现需通过 `TEST-PLAN.md` 的验收判据；完成后 `/practice-verify` → `/practice-handoff`（交测试执行）。
- 若需求变更 → `/practice-change-request`；变更后同步 `TEST-PLAN.md`（或交给测试 Agent 更新）并记录。
- 不要为了让测试通过而改判据；发现方法不可行，先提出。
````

## 对话里输出的可复制提示词

````text
【接手：实践阶段】
项目：<项目名>
工程目录：<绝对路径>
需求包：<无 / PKG-xx｜名称；PROGRAM.md: <绝对路径>\sandbox\<program>\PROGRAM.md>
会话目录：<绝对路径>\sandbox\<conv>\

你是实践阶段 Agent。需求文档已确认，测试准备已完成（TEST-PLAN.md / TEST-TOOLING.md 已就绪）。

第一步：调用 skill 工具加载 practice-start，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\REQUEST.md（需求文档）
3. sandbox\<conv>\TEST-PLAN.md、TEST-TOOLING.md（测试判据与可测试性条件）
4. sandbox\<conv>\PROGRESS.md、PROBLEMS.md
5. 若来自需求包：sandbox\<program>\PROGRAM.md 与本片 SLICE.md
6. 工程目录 AGENTS.md / README.md、docs/ 与相关代码/产物

先向我简短复述理解与实施计划；没有阻塞性歧义就开始。
规则：不要重做需求访谈；REQUEST.md 是活文档，改要记 §8、重大变更先问我；实现要满足 TEST-PLAN 的验收判据和已批准的可测试性需求；完成后 /practice-verify → /practice-handoff（交测试执行）。
````

## 边界

- **只测不改**：不改实现代码 / 固件 / `docs/`；`REQUEST.md` 只在用户批准 `TR-xx` 时改，并记 §8。
- 只测本片（`S-xx`）范围；其他片、整体验收不纳入本片判据。
- 不改 `PROGRAM.md` / `SLICE.md` / 其他片；需求包索引状态由阶段交接 / 收口维护。
- 不以实现反推判据；不为了让测试容易通过而放宽验收标准。
- 测试工具 / 脚本可以写到 `sandbox/<conv>/testbed/`；不要动产品源码。
- 之后若需求变化导致测试方法 / 判据要调整：记入 `TEST-PLAN.md` 的变更记录，且不能削弱 `REQUEST.md` 的验收标准；重大分歧回用户。
- 不删 `sandbox/`；不主动 `git commit` / push。
