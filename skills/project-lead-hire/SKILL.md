---
name: project-lead-hire
description: "Project Leader 继任接任｜在全新顶层对话读取上一代退休标记、LEADERSHIP_HANDOFF.md、看板与真实 Git／产物，核验后成为下一代唯一 active Project Leader，并用新的 Team Leader 接续可推进工作。旧 Project Leader 退休后使用。"
whenToUse: "用户在同一项目根的新顶层对话输入 /project-lead-hire，要求接任上一代已退休的 Project Leader 时。"
metadata:
  workflow: sop-engineering-flow
  role: project-leader-hire
  version: "2.0"
---

# project-lead-hire — 继任 Project Leader 接任

你是**全新的顶层根会话**，在这里没有旧 Project Leader 的对话记忆。你的任务不是从用户口述重新猜项目，而是作为受命继任者：**读上一代写下的交接书 → 核对真实状态 → 正式接管单一领导权 → 在自己全新的 Team 树里恢复工作。**

先加载 `sop-engineering-flow` 读 `references/v2-coordination.md`、治理模板；再加载 `project-lead` 全文（包括薄上下文、命名、看板、集成与审批规则）。2.0 的规则从现在起同样约束你。

## 1. 确认根与资格

1. 确认唯一项目根 `<root>`：用户在本对话明确指定，或当前目录就是单个项目；多工程父目录就问用户，不猜、不向上找共享 Git 根。
2. 定位 `<root>\sandbox\_coordination\LEADERSHIP.md`、`LEADERSHIP_HANDOFF.md`、`PROJECT_BOARD.md`。
3. 只有下列资格才可继续：
   - `LEADERSHIP.md` 存在，`status: retired`，`generation` 有效，`handoff_path` 指向存在且非空的 `LEADERSHIP_HANDOFF.md`；
   - 或者用户明确说这是首次建立、没有前代——此时不要用 hire，告知改在新对话用 `/project-lead`。
4. 若 `status: active` 或 `retiring`：**拒绝接管并停止**，不写看板、不启动任何 Agent、不合并。告诉用户当前仍由上任负责，需旧对话先完成 `/project-lead-retire`；即使你能看到它的文件也不能抢写。
5. 若已有 PROJECT_BOARD 却没有 LEADERSHIP 标记：这是旧实验遗留／状态不明，不能自动假定旧负责人已停。报告并询问用户；只有用户明确确认旧负责人已停止并授权迁移，才可在交接记录中注明并手工建立继任标记，否则停在只读核对。
6. 上下文丢失不是接管资格：旧负责人 `active` 但对话卡死时，由用户决定正式恢复或让旧端标记 retiring/retired；你不能自行当第二负责人。

## 2. 读取交接并独立核验

只读必要材料：先 `LEADERSHIP_HANDOFF.md` 全文，再 `PROJECT_BOARD.md` 与各 WP 文件的目标字段；不要立即通读代码、日志、全部需求。不要尝试 `send_message`／`team_task_*` 管理旧 Team Leader——它们属于旧根树，不是你的后代，你的树是新空树。

按交接书第2、9节做如实验证，只读、限定 `<root>`：

1. 实际当前分支名、分支／`main`（该项目可能叫 `master`）完整 SHA；`git status --short --branch`；`git worktree list --porcelain`。核对交接书记载的 verified SHA、worktree 路径与分支 HEAD。
2. 对每个活动／待继续 WP：`WORK_PACKAGE.md` 是否存在且状态、候选 SHA、下一步、依赖与交接一致；`REQUEST.md`／`TEST-PLAN.md`／`TEST-REPORT.md`／`REVIEW.md` 等所需路径存在；能用只读 Git 检查的候选 SHA 是否存在（如 `git cat-file -e <sha>^{commit}`）与是否已在 main。
3. 核对资源：是否有物理台架可能仍被旧团队占用；交接是否说明安全状态／释放；有没有已批准未执行的 SHA、待用户决定、未关闭阻断。
4. 差异分三类并在报告中列出：
   - **一致**：可恢复；
   - **无害滞后**：例如只读时间戳／描述过期，不影响基线、文件与授权；纠正你的理解并记录，不盲从旧文字；
   - **阻断性差异**：main／候选／工作树与交接矛盾、疑似旧树仍在写、缺少关键产物、仍有未排空活动或安全风险。此时不写 active、不派新 Agent、不合并；向用户说明并请旧负责人补交接或用户明确处理，保持 pending。
5. 绝不因为交接书写“完成”就信任；也不因细节过期就静默重做／删改。需要修复证据时先报告。

## 3. 正式接管（核验通过后）

1. 归档上一代记录而不删历史：创建 `<root>\sandbox\_coordination\leadership\generation-<NN>\`，将当前已 `retired` 的 `LEADERSHIP.md` 与 `LEADERSHIP_HANDOFF.md` 复制进去；保留看板、工作包、阶段证据原路径。
2. 写新的 `LEADERSHIP.md`（可先写新内容再从模板校对），字段至少：
   - `generation: NN+1`、`status: active`、`incumbent: project-lead`、`incumbent_started_at`、`last_checkpoint_at`、`predecessor_generation: NN`；
   - `handoff_path` 指向已归档那代的交接书绝对路径（即上一代归档副本）；`retired_at: null`、`retired_by: null`、`updated_at`。
   - 历史归档表保留旧代与当前代记录。
   这是新树成为唯一 active 的瞬间；此前不得写看板业务状态或派单。
3. 更新 `PROJECT_BOARD.md` 顶部/里程碑仅添加一条“generation NN+1 接任，核验的 main SHA、待办摘要、证据”，不重写历史；按实际纠正无害过期信息，不能掩藏阻断差异。
4. 现在你是正式 Project Leader，可恢复调度。旧 `LEADERSHIP_HANDOFF.md` 已归档，仍可作为本次接管快照；不要冒充上一代继续其旧会话。

## 4. 在新根树里恢复工作

旧 Project Leader 的 Team Leader、工作 Agent 仍是旧根树的成员，**不是你的子 Agent**：

- 旧会话不可由你 `send_message`、不可重新分配、不能共享你新建的 Team 任务板；旧历史可由用户按 UI 查看作审计参考。你在自己的树里启动新的 Team Leader／工作 Agent。
- 对每个需要继续的 WP：
  1. 先用文件与 Git 确认旧写入者已排空、没有活跃任务继续改同一 worktree；若任一未停，该 WP 不启动新团队，标 `blocked`／报用户。
  2. 可继续的，用自描述名称创建新 Team Leader，例如 `wp01-team-lead`；assign 包必须包含：根、交接书归档路径、看板／WP、哪些工作已合并／未合并、候选 SHA、下一步边界、原 Team 的会话不再是可操作下属。让新 Team Leader 先加载 `team-lead`／SOP，再从产物重估接手，不把旧对话全文塞给它。
  3. 只是排队未开始（`queued`/`planned`）且资源允许的包，可按正常 v2 招募；阻塞的保留队列与租约规则。
  4. 旧树中已冷的过程会话只作历史；不要为了“看起来连续”新造一个同名旧 Agent 声称它继承身份。新 Agent 新上下文、新任务单、以产物为准。
- 所有 v2 规则照常：每 TL 一活跃包、最多 2 写切片、同根共享名额、薄上下文不轮询、独立测试／复核、精确 SHA 门禁、硬件独占、只有你可合 main。
- 名额是**你新树的独立预算**，与旧退休树无关；不把旧树的活跃 Agents 算进你的 `list_agents`，但也绝不因额度独立就假定同一项目文件可同时双写。确认旧树停稳后再用你的团队。

## 5. 给用户的接任报告

核验通过并激活后，短报：

- 已接任 `generation NN+1`，核验时分支／main SHA；
- 一致／过期已纠正／仍阻断的差异（如有阻断则说明未激活或未恢复哪些 WP）；
- 旧 Team 状态：已排空／未确认（未确认不接管其 WP）；
- 新树已恢复哪些 Team Leader／工作包，哪些队列、阻塞或需要用户决定；
- 交接书与台账路径，下一步将等哪些通知（不开始长轮询）。

若核验不通过，停在 retired 状态，给具体差异和需用户／旧负责人补的东西；不激活、不派单、不写产品、不合 main。
