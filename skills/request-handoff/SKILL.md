---
name: request-handoff
description: "需求阶段④｜需求 → 测试准备 / 实践交接：决定是否需要测试；写 HANDOFF.md 并输出给测试准备 Agent 或实践 Agent 的可复制提示词。用户输入 /request-handoff 时使用。"
whenToUse: "用户调用 /request-handoff；需求文档已落盘、准备换一个新对话进入测试准备或实践阶段时。"
metadata:
  workflow: sop-engineering-flow
  phase: request
  step: 4
---

> **v2 兼容说明**：工程流程 2.0 不再由用户复制本交接提示词；阶段交接由 Team Leader 自动派发专业子 Agent。本文件仅保留为报告／模板参考，不得要求用户手动转交；实际进度看 Project Board 与 WORK_PACKAGE。


# request-handoff — 需求 → 测试准备 / 实践交接

把需求阶段收口成一页交接单 + 一段可直接粘贴给下一个 Agent 的提示词。
前置：`REQUEST.md` 与 `PROGRESS.md` 已存在且为当前版本；没有就先停下，让用户运行 `/request-to-spec`。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。
>
> 若本次是拆分包里的小需求（`REQUEST.md` 头部有拆分来源 / 同批 / 前置依赖）：先核对前置片状态；前置未完成时不要假装可以闭环，在 HANDOFF 与回复里标明“实践前必须先完成并对齐”。HANDOFF 只承接本片范围，不把同批其他片算进来。

## 做

1. 重读 `REQUEST.md`、`PROGRESS.md` 与最近对话；若发现过期 / 矛盾，先更新文件并在回复里说明。
2. **决定是否需要测试**（写进 `HANDOFF.md`）：
   - **需要测试**：有可运行产物（固件 / 代码 / 脚本 / 上位机 / 板卡可上电验证）→ 先进入**测试准备**阶段。
   - **不适用**：纯文档 / 架构 / 方案，没有可运行物 → 跳过测试准备与测试执行，并写明原因。
   - 拿不准 → 问用户。**不要为了流程短而跳过测试。**
3. 更新 `PROGRESS.md`：
   - 需要测试 → `当前阶段=测试准备`、`当前状态=进行中`；
   - 不适用 → `当前阶段=实践`、`当前状态=进行中`；
   - 关键变更记录追加“需求落盘，进入测试准备 / 实践”。
4. 写 `sandbox/<conv>/HANDOFF.md`（模板见下）。
5. 在对话里输出**对应分支**的可复制提示词（用代码块包好）：
   - 需要测试 → 「接手：测试准备阶段」提示词（新对话；加载 `test-prepare`）；
   - 不适用 → 「接手：实践阶段」提示词（加载 `practice-start`）。
6. 告诉用户：把整块复制到新对话即可；sandbox 不要删。
7. 如果仍有会阻断实践的未决问题 / 需求还未获用户确认：先明说，不要假装可以交接；让用户决定是补问还是接受假设。

## HANDOFF.md 模板

````markdown
# 交接单：需求 → 测试准备（或：需求 → 实践）

- 生成时间：<YYYY-MM-DD HH:MM>
- 工程目录：`<绝对路径>`
- 会话目录：`sandbox/<conv>/`
- 交接人：需求阶段 Agent；接手：测试准备 Agent / 实践阶段 Agent
- 需求文档：`REQUEST.md` v1（现行版，实践阶段可继续维护；变更记录见 §8）
- 小需求：<S-0x｜名称（来自拆分包）/ 非拆分：—>
- 前置依赖：<无 / S-0y 已完成；需读 <路径>/REQUEST.md、REVIEW.md 与接口>
- 测试阶段：需要（先测试准备）/ 不适用（原因）
- 当前状态：待测试准备 / 待实践

> 以下只在此刻为真；接手后先核对文件、仓库状态与实际产物，再行动。

## 1. 先读什么（按顺序）

1. 本文件
2. `sandbox/<conv>/REQUEST.md` — 唯一需求来源（重点：§3 非目标、§4 验收标准、§5 约束、§9 验证与可测试性初步）
3. `sandbox/<conv>/PROGRESS.md`
4. 工程根 `AGENTS.md`、`README.md` 与 `docs/` 相关文档
5. 与本次需求相关的现有代码 / 文件 / 产物（现状以实际为准）

## 2. 已确认的事（不要重开）

- 目标：…
- 关键决定：D-01 …
- 非目标：…

## 3. 未决问题与风险

- Q-01 …（影响 / 需要谁拍板）

## 4. 下一步

- 需要测试 → 先 `/test-prepare`（产出 `TEST-PLAN.md` / `TEST-TOOLING.md`）→ 再 `/practice-start`
- 不适用 → `/practice-start`
- 实践完成后：`/practice-handoff`（按测试准备情况交测试执行 / 复核）

## 5. 禁止 / 注意

- 不要重做需求访谈；`REQUEST.md` 是活文档，实践阶段可直接维护，但每次实质修改要写入 §8 变更记录并告知用户；重大范围 / 验收变化、或需要用户拍板的方案取舍，用 `/practice-change-request` 提选项、等批准后再改。
- 只承接本片（`S-xx`）范围；不把同批其他片或“整体验收”纳入本片的交接 / 验收。
- 遵守工程 `AGENTS.md` 的安全与验证规则。
````

不要整段复制需求正文——用路径 + 编号引用；只保留接手必须知道的约束。

## 对话里输出的可复制提示词

### 需要测试 → 测试准备 Agent

````text
【接手：测试准备阶段】
项目：<项目名>
工程目录：<绝对路径>
会话目录：<绝对路径>\sandbox\<conv>\

你是测试准备 Agent（测试 Agent 的前段）。实践还没开始，请依据 REQUEST.md 的验收标准确定测试方法与工具，不要依赖尚未实现的新代码。

第一步：调用 skill 工具加载 test-prepare，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\REQUEST.md（需求文档；重点 §4 验收标准、§9 验证与可测试性初步）
3. sandbox\<conv>\PROGRESS.md
4. 工程目录 AGENTS.md / README.md、docs/（既有接口 / 硬件 / 测试资料）

产出 TEST-PLAN.md 与 TEST-TOOLING.md；如发现需求缺少可观测性 / 测试接口，提可测试性需求（TR-xx）让我批准后再写入 REQUEST.md。
完成后输出给实践 Agent 的提示词（practice-start）。
````

### 测试不适用 → 实践 Agent

````text
【接手：实践阶段】
项目：<项目名>
工程目录：<绝对路径>
会话目录：<绝对路径>\sandbox\<conv>\

你是实践阶段 Agent。用户已确认需求文档；测试阶段不适用（原因：<…>），请接手落地。

第一步：调用 skill 工具加载 practice-start，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\REQUEST.md（唯一需求来源；实践阶段你是它的维护者之一：可直接改，但要记 §8 变更记录）
3. sandbox\<conv>\PROGRESS.md
4. 工程目录的 AGENTS.md / README.md 与相关 docs/

先向我简短复述你的理解与实施计划，并核对现状；没有阻塞性歧义就开始做，有就列出来问我。
规则：不要重做需求访谈；REQUEST.md 是活文档，直接改可以，但每次实质修改要写入 §8 变更记录并告知我；重大范围 / 验收变化或需要我拍板的方案取舍，用 practice-change-request 提选项、等我批准后再改；边做边更新 PROGRESS.md，遇到问题用 practice-log 记录到 PROBLEMS.md；完成后用 practice-handoff 按测试准备情况交接（有 TEST-PLAN 则交测试执行，否则交复核）。
````

## 注意

- 提示词里不要放密钥、口令、个人敏感信息。
- 交接单里写明“状态只在此刻为真”，接手者要重新核对。
- 建议把路径写成实际存在的绝对路径（含空格要保留）；给下一个 Agent 的提示词用代码块包好，方便整段复制。
