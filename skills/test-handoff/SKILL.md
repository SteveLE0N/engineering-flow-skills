---
name: test-handoff
description: "测试执行⑦｜测试交接：写 HANDOFF.md 并按 TEST-REPORT 结论分流——通过/有条件通过 → 复核 Agent；不通过 → 实践 Agent 修复提示词。用户输入 /test-handoff 时使用。"
whenToUse: "用户调用 /test-handoff；/test-report 给出结论后，准备交接复核或退回实践修复时。"
metadata:
  workflow: sop-engineering-flow
  phase: test
  step: 7
---

# test-handoff — 测试交接（按结论分流）

前置：`TEST-REPORT.md` 已有明确结论（没有先 `/test-report`）。你是测试 Agent，**只测不改**。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。
>
> **需求包模式（若适用）**：`<conv>` 在需求包内是 `<需求包>/S-xx-<slug>/`。先读 `../PROGRAM.md` 与本片 `SLICE.md`；只交接本片测试结论，不把其他片或“整体验收”算进本片。

## 做

1. 读 `TEST-REPORT.md`、`TEST-LOG.md`、`REQUEST.md`、`PROGRESS.md` 与最近交接；来自需求包时读 `../PROGRAM.md` 与本片 `SLICE.md`。
2. 更新 `PROGRESS.md`：
   - **通过 / 有条件通过 / 不适用** → `当前阶段=复核`、`当前状态=待复核`；
   - **不通过** → `当前阶段=实践（修复）`、`当前状态=进行中`（或 `阻塞`）；关键变更记录写“测试不通过，BUG-xx 待修”。
   - 关键变更记录追加本轮结论。
   - 若来自需求包：只更新 `../PROGRAM.md` 本片状态快照为 `复核（待复核，<日期>）` 或 `实践修复（<日期>）`，不改其他片。
3. 写 `sandbox/<conv>/HANDOFF.md`（模板见下），写明测试结论与下一步。
4. 在对话里**按结论输出对应代码块**：
   - **通过 / 有条件通过 / 不适用** → 「接手：复核阶段」提示词（加载 `review-submit`，读 TEST-REPORT / TEST-LOG / REQUEST / ...）；
   - **不通过** → 「接手：实践阶段 — 测试缺陷修复」提示词（加载 `practice-start`，读 TEST-REPORT、TEST-LOG 的未关闭 BUG、REQUEST、PROGRESS、PROBLEMS；只修列出的 BUG；修完 `/practice-verify` → `/practice-handoff` 再交测试复测）。
5. 提醒用户：哪些是未验证 / 有条件 / 未关闭缺陷，不能当已通过。

## HANDOFF.md 模板

````markdown
# 交接单：测试 → 复核（或：测试 → 实践修复）

- 生成时间：<YYYY-MM-DD HH:MM>
- 工程目录：`<绝对路径>`
- 需求包：<非需求包：— / PKG-xx｜名称；`sandbox/<program>/PROGRAM.md`>
- 会话目录：`sandbox/<conv>/`
- 交接人：测试阶段 Agent；接手：<复核阶段 Agent / 实践阶段 Agent>
- 需求文档：`REQUEST.md` v<版本>（现行版）
- 小需求：<S-0x｜名称（来自需求包 PKG-xx）/ 非拆分：—>
- 前置依赖：<无 / S-0y 已完成；需读 <路径>/REQUEST.md、REVIEW.md 与接口>
- 测试结论：通过 / 有条件通过 / 不通过 / 不适用
- 当前状态：待复核 / 待修复

> 以下只在此刻为真；接手后先核对文件与实际状态，再行动。

## 1. 先读什么（按顺序）

1. 本文件
2. `sandbox/<conv>/TEST-REPORT.md`（测试结论 + 覆盖矩阵）
3. `sandbox/<conv>/TEST-LOG.md`（运行记录 + 缺陷单）
4. `sandbox/<conv>/REQUEST.md`、`PROGRESS.md`、`PROBLEMS.md`
5. 若来自需求包：`sandbox/<program>/PROGRAM.md` 与本片 `SLICE.md`
6. 工程 `AGENTS.md`、`README.md`、`docs/` 与相关代码 / 产物

## 2. 测试摘要

- 结论：…
- 用例：共 …；通过 …；不通过 …；阻塞 …；未验证 …
- 未关闭缺陷：BUG-xx …

## 3. 未验证项、遗留风险与限制

## 4. 下一步

- 通过 / 有条件通过 / 不适用 → `/review-submit` → 用户确认 → `/review-to-docs`
- 不通过 → 实践 Agent 修复 BUG-xx → 重新 `/practice-handoff` → 测试 Agent 复测 → `/test-report` → `/test-handoff`
````

## 对话里输出的可复制提示词

### 通过 / 有条件通过 / 不适用 → 复核 Agent

````text
【接手：复核阶段】
项目：<项目名>
工程目录：<绝对路径>
需求包：<无 / PKG-xx｜名称；PROGRAM.md: <绝对路径>\sandbox\<program>\PROGRAM.md>
会话目录：<绝对路径>\sandbox\<conv>\

你是复核阶段 Agent。测试阶段已完成（结论：<通过/有条件通过/不适用>），请独立复核需求完备性与交付闭环。

第一步：调用 skill 工具加载 review-submit，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\TEST-REPORT.md、TEST-PLAN.md、TEST-LOG.md
3. sandbox\<conv>\REQUEST.md（需求文档，现行版）
4. sandbox\<conv>\PROGRESS.md、PROBLEMS.md
5. 若来自需求包：sandbox\<program>\PROGRAM.md 与本片 SLICE.md
6. 工程目录 AGENTS.md / README.md、docs/，以及实际代码与产物

本步只读，不改 docs/ 和实现。逐条核对「需求→实现→验证」，特别是测试覆盖与证据；列出缺口与需要我拍板的问题，给出「通过 / 有条件通过 / 驳回」的结论并写入 sandbox\<conv>\REVIEW.md。
用户同意结论后，再运行 /review-to-docs 把成果与经验合并进 docs/。
````

### 不通过 → 实践 Agent 修复

````text
【接手：实践阶段 — 测试缺陷修复】
项目：<项目名>
工程目录：<绝对路径>
需求包：<无 / PKG-xx｜名称；PROGRAM.md: <绝对路径>\sandbox\<program>\PROGRAM.md>
会话目录：<绝对路径>\sandbox\<conv>\

测试阶段结论：不通过。请修复测试发现的缺陷，然后重新交测试。

第一步：调用 skill 工具加载 practice-start，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\TEST-REPORT.md
3. sandbox\<conv>\TEST-LOG.md（未关闭的 BUG-xx）
4. sandbox\<conv>\REQUEST.md（需求文档，现行版）
5. 若来自需求包：sandbox\<program>\PROGRAM.md 与本片 SLICE.md
6. sandbox\<conv>\PROGRESS.md、PROBLEMS.md，以及工程 AGENTS.md / README.md / docs/ 与实际代码/产物

要求：
- 本轮只修 TEST-LOG.md 中未关闭的 BUG-xx（及由它直接导致的问题）；修复后更新 BUG 状态与 PROGRESS / PROBLEMS。
- 不改需求文档，除非发现需求本身有缺口 → 用 /practice-change-request 提选项，经我批准后再改。
- 修完用 /practice-verify 自测，再 /practice-handoff 重新交给测试 Agent 复测（说明修复了哪些 BUG、影响面是什么）。
- 测试 Agent 只测不改；测试结论以 TEST-REPORT 为准。
````

## 注意

- 不把未验证的项说成已验证；不隐藏失败与缺陷。
- 来自需求包时：只交本片；不要改 `PROGRAM.md` / 其他片；本片状态以 `PROGRESS.md` 为准，索引快照由阶段交接 / 收口更新。
- 不删 `sandbox/`；不主动 `git commit` / push。
