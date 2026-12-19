---
name: practice-handoff
description: "实践阶段⑤｜实践收尾交接：更新进度、写 HANDOFF.md；按测试准备情况交接给测试执行 Agent 或复核 Agent。用户输入 /practice-handoff 或实践完成时使用。"
whenToUse: "用户调用 /practice-handoff；实践与自测完成，准备交接测试执行 / 复核时。"
metadata:
  workflow: sop-engineering-flow
  phase: practice
  step: 5
---

# practice-handoff — 实践 → 测试执行 / 复核交接

前置：实现与自测（`/practice-verify`）完成；`PROGRESS.md` 与事实一致；未决问题在 `PROBLEMS.md` / `PROGRESS.md` 有记录。若还有收尾没做，先更新 `PROGRESS.md`、需要时补 `/practice-log`。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。
>
> **需求包模式（若适用）**：`<conv>` 在需求包内是 `<需求包>/S-xx-<slug>/`。HANDOFF / 提示词里保留 `PROGRAM.md` 路径与本片 `SLICE.md`；只交接本片，不把其他片或“整体验收”算进本片。

## 做

1. **盘点实际状态**：
   - 改动清单（工程目录内 `git -C <工程目录> status --short -- .` / `git -C <工程目录> diff --stat -- .` / 实际文件；不要凭印象，不要用整仓状态）；
   - 逐条需求：实现位置 + 自测状态 + 证据（覆盖矩阵）；
   - 未解决的问题、风险、偏离需求的地方（及是否经用户确认）。
   - 若本片来自需求包：先读 `../PROGRAM.md` 与本片 `SLICE.md`；核对前置依赖是否已完成、接口是否已对齐；未完成或未对齐要写进 HANDOFF 与 PROGRESS。
2. **看测试准备情况**（是否测试已在 `request-handoff` 决定并准备）：
   - `TEST-PLAN.md` 存在 → **交接测试执行**：`当前阶段=测试执行`、`当前状态=待测试`；HANDOFF 写 `测试阶段：需要（TEST-PLAN 已准备）`；
   - `TEST-PLAN.md` 不存在，且此前记录 `测试阶段：不适用（原因）` → **交接复核**：`当前阶段=复核`、`当前状态=待复核`；
   - 本应测试但 `TEST-PLAN.md` 缺失 → 不要直接交测试执行：先告诉用户，回到 `/test-prepare` 补（或由用户明确决定跳过并写明原因）。
3. 更新 `PROGRESS.md`：按上一步设置当前阶段 / 当前状态；补全覆盖表；关键变更记录追加“实践完成，交测试执行 / 复核”。若来自需求包，只更新 `../PROGRAM.md` 本片状态快照为 `测试执行（待测试，<日期>）` 或 `复核（待复核，<日期>）`。
4. 写 `sandbox/<conv>/HANDOFF.md`（模板见下）。
5. 在对话里输出**对应分支**的可复制提示词（用代码块包好）：
   - 测试执行 → 「接手：测试执行阶段」提示词（新对话；加载 `test-start`）；
   - 不适用 → 「接手：复核阶段」提示词（加载 `review-submit`）。
6. 提醒用户：哪些是未验证的；不要当成已完成。

## HANDOFF.md 模板

````markdown
# 交接单：实践 → 测试执行（或：实践 → 复核）

- 生成时间：<YYYY-MM-DD HH:MM>
- 工程目录：`<绝对路径>`
- 需求包：<非需求包：— / PKG-xx｜名称；`sandbox/<program>/PROGRAM.md`>
- 会话目录：`sandbox/<conv>/`
- 交接人：实践阶段 Agent；接手：测试执行 Agent / 复核阶段 Agent
- 需求文档：`REQUEST.md` v<版本>（现行版 / 活文档；变更记录见 §8）
- 小需求：<S-0x｜名称（来自需求包 PKG-xx）/ 非拆分：—>
- 前置依赖：<无 / S-0y 已完成；需读 <路径>/REQUEST.md、REVIEW.md 与接口>
- 测试阶段：需要（TEST-PLAN 已准备）/ 不适用（原因）
- 当前状态：待测试 / 待复核

> 以下只在此刻为真；接手后先核对文件、仓库状态与实际产物，再行动。

## 1. 先读什么（按顺序）

1. 本文件
2. `sandbox/<conv>/REQUEST.md` — 需求文档（唯一需求来源；活文档）
3. `sandbox/<conv>/TEST-PLAN.md`、`TEST-TOOLING.md`（需要测试执行时）
4. `sandbox/<conv>/PROGRESS.md` — 进度与需求覆盖
5. `sandbox/<conv>/PROBLEMS.md` — 实践日志（隐藏风险、根因、验证、术语）
6. 若来自需求包：`sandbox/<program>/PROGRAM.md` 与本片 `SLICE.md`
7. 工程 `AGENTS.md`、`README.md`、`docs/` 与本次相关的代码 / 产物

## 2. 做了什么（改动概览）

- …（文件/模块 + 一句话）

## 3. 需求覆盖（详见 PROGRESS.md）

| 需求 | 实现位置 | 自测状态 | 证据 |
|---|---|---|---|
| R-01 | … | 已验证 / 已实现（未验证）/ 阻塞 | `evidence/…` |

## 4. 未解决问题、风险与偏离

- …

## 5. 下一步

- 测试执行 → `/test-start` → `/test-on-target` / `/test-regression` / `/test-robustness` → `/test-report` → `/test-handoff`
- 不适用 → `/review-submit` → 用户确认 → `/review-to-docs`
````

## 对话里输出的可复制提示词

### 需要测试执行 → 测试执行 Agent

````text
【接手：测试执行阶段】
项目：<项目名>
工程目录：<绝对路径>
需求包：<无 / PKG-xx｜名称；PROGRAM.md: <绝对路径>\sandbox\<program>\PROGRAM.md>
会话目录：<绝对路径>\sandbox\<conv>\

你是测试阶段 Agent，独立验证；只测不改（不改实现代码 / 固件 / 需求 / docs）。
测试准备已完成：TEST-PLAN.md / TEST-TOOLING.md 已就绪。

第一步：调用 skill 工具加载 test-start，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\REQUEST.md（需求文档）
3. sandbox\<conv>\TEST-PLAN.md、TEST-TOOLING.md
4. sandbox\<conv>\PROGRESS.md、PROBLEMS.md
5. 若来自需求包：sandbox\<program>\PROGRAM.md 与本片 SLICE.md
6. 工程目录 AGENTS.md / README.md、docs/，以及实际代码与产物

流程：/test-start 接手 → /test-on-target（在板闭环）、/test-regression（原功能回归）、/test-robustness（鲁棒 / 稳定）；发现问题用 /test-log 记 BUG-xx；收尾 /test-report → /test-handoff。
发现缺陷只记录、不修；交回实践 Agent 修复，修完再复测。
````

### 测试不适用 → 复核 Agent

````text
【接手：复核阶段】
项目：<项目名>
工程目录：<绝对路径>
需求包：<无 / PKG-xx｜名称；PROGRAM.md: <绝对路径>\sandbox\<program>\PROGRAM.md>
会话目录：<绝对路径>\sandbox\<conv>\

你是复核阶段 Agent。实践已完成，测试阶段不适用（原因：<…>），请独立复核需求完备性与交付闭环。

第一步：调用 skill 工具加载 review-submit，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\REQUEST.md（需求文档）
3. sandbox\<conv>\PROGRESS.md、PROBLEMS.md
4. 若来自需求包：sandbox\<program>\PROGRAM.md 与本片 SLICE.md
5. 工程目录 AGENTS.md / README.md、docs/，以及实际代码与产物

本步只读，不改 docs/ 和实现。逐条核对「需求→实现→验证」，列出缺口与需要我拍板的问题，给出「通过 / 有条件通过 / 驳回」的结论并写入 sandbox\<conv>\REVIEW.md。
用户同意结论后，再运行 /review-to-docs 把成果与经验合并进 docs/。
````

## 注意

- 不把未验证的项说成已验证；不隐藏失败与偏离。
- 若本片来自需求包：保留需求包 / SLICE / 前置依赖信息；不把其他片或“整体验收”当作本片范围；不把索引快照当实时状态。
- 不删 `sandbox/`；不主动 `git commit` / push。
