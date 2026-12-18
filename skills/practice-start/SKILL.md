---
name: practice-start
description: "实践阶段①｜接手实践：读交接与需求文档，核对现状，复述理解与计划，更新 PROGRESS.md 后开工。用户输入 /practice-start 或交接要求接手时使用。"
whenToUse: "用户调用 /practice-start；收到「需求 → 实践」或「测试准备 → 实践」交接提示词 / HANDOFF.md 后第一个加载的 skill。"
metadata:
  workflow: sop-engineering-flow
  phase: practice
  step: 1
---

> **v2 角色手册**：本方法由 Team Leader 指派的实践 Agent（独立于测试与复核）加载。按 Team Leader 任务单在所属 worktree／分支本地 commit 候选，不 push、不切 main、不改其他工作树或长期 docs。旧文“用户调用／不主动 commit”等由任务单与 sop 2.0 契约覆盖。


# practice-start — 接手实践

前置：收到「需求 → 实践」交接（`HANDOFF.md` 或可复制提示词）。本 skill 是实践阶段第一步。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。

## 做

1. **找到工程目录与会话目录**：优先用交接 / 用户给的路径；没有时，若当前工作目录本身就是一个工程文件夹（不是上层共同父目录如 `D:\Projects`）就用它，否则问用户，不猜。工程目录 = 用户正在做的工程文件夹（不是上层 `.git` 根）。
2. **按顺序读**：
   - `sandbox/<conv>/HANDOFF.md`
   - `sandbox/<conv>/REQUEST.md`（唯一需求来源；逐条看验收标准。它是活文档，实践阶段由你直接维护）
   - 若 `REQUEST.md` 来自拆分（头部有拆分来源 / 同批 / 前置依赖）：读前置片的 `REQUEST.md`、`REVIEW.md` 与接口 / 现状；**前置片未完成先停**，接口不一致先对齐（§8 / 变更申请）。request 阶段可并行，但本片进入实践前必须完成这一步。
   - `sandbox/<conv>/TEST-PLAN.md`、`TEST-TOOLING.md`（测试准备产出：验收判据 / 用例 / 可测试性需求）
   - `sandbox/<conv>/PROGRESS.md`
   - 若已有 `TEST-REPORT.md` / `TEST-LOG.md`（测试退回修复）：读 `TEST-REPORT.md` 与未关闭 `BUG-xx`，把修复它们作为本轮输入
   - 工程 `AGENTS.md`、`README.md`、`docs/` 中相关文档
   - 与需求相关的现有代码 / 文件 / 产物
3. **核对交接与现状**：路径是否存在、状态是否过期、文件是否齐全、`git -C <工程目录> status --short -- .` / 实际产物是否一致。有出入，以当前实际为准，并在回复中指出。`git status` / `git diff` 要限定在工程目录内，避免混入同仓库的其他工程。
4. **向用户复述（简短）**：
   - 目标（1–2 句）与要交付的结果；
   - 实施计划：拆成可独立验证的步骤/切片（每步写明“做完怎么验”）；
   - 你发现的歧义、风险、缺失信息，以及会怎么处理。
   - 若本片来自拆分：说明前置依赖核对结果（完成 / 未完成 / 待对齐）与本片边界。
   不要为了确认而确认：**没有阻塞性歧义就直接开始第一步**；若有影响方向/范围/验收的缺口，列出来等用户拍板。
5. **更新 `PROGRESS.md`**：阶段=实践、状态=进行中、最后更新时间、当前状态、下一步；把计划简要写入；保留历史。
6. **动手做**。遵守工程 `AGENTS.md` 的安全规则和验证要求。
7. **收尾**：完成实现后用 `/practice-verify` 自测，再用 `/practice-handoff` 交接；有 `TEST-PLAN.md` 时它会输出给测试执行 Agent 的提示词（否则交复核）。修复测试退回的 `BUG-xx` 后，也要重新 `/practice-verify` → `/practice-handoff` 交回测试复测。

## 边界

- 需求唯一来源是 `REQUEST.md`，它是**活文档（living document）**：实践中可以直接改（改条目、加条目、调整验收标准），但每次实质修改必须在 §8 变更记录追加一行（日期、改了什么、为什么/依据），并在回复里告知用户；涉及范围 / 验收口径的重大变化、或需要用户在多个方案里拍板的，用 `/practice-change-request` 提带选项的申请，等用户批准后再改。
- 若本片来自拆分：只在拆分包 `S-xx` 的范围内做，不把同批其他片纳入。发现范围扩大 / 会超 1 个工作组轮次 → `/practice-change-request`，选项里提出再拆片或另立小需求。
- 不修改 `docs/`（长期文档留到 `/review-to-docs`）；不删除 `sandbox/`。
- 若已有 `TEST-PLAN.md`：实现要满足它的验收判据与已批准的可测试性需求；不得为通过测试擅自改判据。需求变更后同步 `TEST-PLAN.md` 的覆盖 / 变更记录（或交给测试 Agent 更新）。
- 验证只认实际执行过的；没验证过的标“未验证”。`/practice-verify` 是**自测**；独立测试由测试 Agent 的 `test-*` 完成，测试结论以 `TEST-REPORT.md` 为准。
- **测试 Agent 只测不改**：它出的 `BUG-xx` 由你修复；修完更新 `TEST-LOG.md` 里的 BUG 状态（或让测试 Agent 在复测时更新）并重新交测。
- 不重建需求访谈；已确认的决定和“非目标”不要重开。
