---
name: project-lead-retire
description: "Project Leader 受控退休｜由当前在任的 Project Leader 执行：标记 retiring、停止新派单、排空或冻结旧 Team 树、核对并落盘看板与阶段状态、写 LEADERSHIP_HANDOFF.md，最后标 retired 交棒给新顶层会话。上下文将满或需要在里程碑边界换届时使用。"
whenToUse: "用户在当前 Project Leader 对话输入 /project-lead-retire，或要求旧 Project Leader 写交接文档并退场时。"
metadata:
  workflow: sop-engineering-flow
  role: project-leader-retire
  version: "2.0"
---

# project-lead-retire — 当前 Project Leader 受控退休

你是**当前在任的 Project Leader**。本 skill 只让旧负责人把项目安全地交出去；不是辞职后直接停止思考，也不是删除上下文。用户理解正确：**旧 Leader 写交接，新 Leader 读交接**，但还必须冻结旧树、核对真实状态、保持单一活跃负责人。

先加载 `sop-engineering-flow`，读其 `references/v2-coordination.md` 以及 `references/templates/LEADERSHIP.md`、`LEADERSHIP_HANDOFF.md`；它们以 skill Base directory 为根。你只能操作本项目 `<root>\sandbox\_coordination\` 的治理文档并让旧树落盘；不写产品代码、不改需求结论、不删历史。

## 1. 确认身份与进入 retiring

1. 确认自己是当前在任 Project Leader（本对话就是看板创建／恢复的根）。若用户在新顶层会话或别的角色对话调用：拒绝执行，告诉用户应由**旧在任 Project Leader** 退休，再由新会话 `/project-lead-hire`。
2. 定位 `<root>\sandbox\_coordination\PROJECT_BOARD.md` 与 `LEADERSHIP.md`。
   - `LEADERSHIP.md` 已有且 `status=active`：读取世代号，继续。
   - 旧实验板没有 `LEADERSHIP.md`：你是当前唯一负责人，可从模板补建 `generation: 1`、`status: active`、`incumbent_started_at` 用实际可证时间／unknown；在本步骤立即改为 `retiring`，不编造过去时间。
   - `status` 已 `retiring` 或 `retired`：残留调用；不要重复启动新工作，只核对并补全交接。
3. **第一动作先写 `LEADERSHIP.md` 的 `status: retiring`**、`updated_at`、`last_checkpoint_at`。从这一刻起：
   - 不接收新需求／新工作包；
   - 不再创建新 Team Leader 或新工作 Agent；
   - 不新开测试／烧录／构建／合入 `main`；
   - 新负责人不能在这个状态接管（`/project-lead-hire` 必须等 `retired`）。
4. 用一句话告知用户：“已停止新派单，正在排空并写交接；未发出退休完成前我仍是唯一负责人。”

## 2. 排空或冻结旧树（先事实，后交接）

向每个尚在活动的 Team Leader 发明确、简短指令（同一 Team 树 `send_message`，使用完整名）：

- 停止接收新任务、停止启动新子 Agent、不要开始新测试或合入；
- 完成当前**安全的原子步骤**后立即把实际状态、当前候选 SHA、自测／测试／复核／阻塞、资源持有、下一步写入自己的 `WORK_PACKAGE.md` 与阶段产物；
- 归还硬件：按现有结果完成最小安全状态（停止运动、释放负载等），不要为交接开始新实验；租约在台账注明“旧负责人退休，待新负责人核对后重颁”或已释放；
- 回复一条 `[WP-xx][drain] 状态=… SHA=… 证据路径=… 未完成=… 是否仍有后台工作=…`，然后结束，不再等待新任务。

允许继续处理 Team Leader 的完成通知，但**不要 `wait_agent` 长轮询或自己读全文**；完成通知会唤醒你。若旧树仍有后台工作无法在当前上下文预算内排空：不能谎称完成，记录在交接书第4节“仍有活动或未确认停止”的具体 WP／Agent／最后动作，保持 `retiring` 或明确让用户先暂停／决定，绝不标 `retired`。

如果你已经接近上下文耗尽，不要展开新分析：优先保存以下最小集合——`LEADERSHIP.md` retiring、当前看板状态、各 WP 最新 `WORK_PACKAGE.md`、明确未排空项；**交接书必须写到足够让全新 Agent 继续**。

## 3. 只读核对真实基线（摘要级）

只读必要事实，不通读源码／日志：

1. `<root>` 当前分支与实际 `main`（本项目实际可能是 `master`，以看板/Git 为准）的完整 SHA、`git status --short --branch`、`git worktree list --porcelain`、相关本地分支与未合并候选 `git log` 摘要。所有命令限定在 `<root>` 或指定 worktree，不改动。
2. `PROJECT_BOARD.md`、各 `work-packages\WP-*.md`、需求／测试／复核文件的**路径、版本、状态、候选 SHA**。
3. 活动资源与租约、`main` 集成队列、待用户决定、已批准未执行、已接受风险、未关闭 BUG。
4. 如果发现记录的候选 SHA 不存在／工作树有无法归属的改动／实际 main 与看板不一致：写为差异或阻塞，留给新负责人核对；不要 reset、stash、删除或替别人补提交。

不要为了写交接把所有原文复制进上下文或交接书；交接书只写状态、路径、SHA、差异、下一步。

## 4. 写入完整交接书

更新看板／工作包至最后事实后，按 `sop-engineering-flow/references/templates/LEADERSHIP_HANDOFF.md` 写：

`<root>\sandbox\_coordination\LEADERSHIP_HANDOFF.md`

必须自包含且可核验，至少覆盖：

- 从 generation NN 交接到 NN+1、准备时间、当前 `main` 分支与完整 SHA、工作树与 worktree／分支列表；
- 每个 WP：状态、负责旧 Team Leader 完整路径、阶段／切片、依赖、分支／worktree、候选 SHA、下一步与阻塞、正式产物绝对路径；
- **旧 Team 树的实际状态**：已排空、仍活跃／未确认停止、旧成员完整名；明确新顶层根不能直接 `send_message` 控制旧树成员，旧会话仅保留历史（可由用户查看）；
- 可继续／阻塞／需重切的队列、已做决策、明确不要重做事项、未关闭 BUG／有条件通过／待用户决定；
- 全部资源租约及实际是否归还，main 合并队列；有没有已批准未执行 SHA 及用户现行审批政策原文证据；
- 文档与真源路径、旧负责人已停止写入的声明与签署时间。若有未完成停止项，不得宣称 retired。

**禁止**在交接书里写密钥、口令、个人敏感信息；只引用证据路径。

## 5. 归档并标记 retired

1. 再次确认所有旧活动已停止或如实记录未停项；可安全冻结且交接完整时：
   - 把 `LEADERSHIP.md` 更新为 `status: retired`、`retired_at`、`retired_by: generation-NN`、`handoff_path` 指向实际交接书、`updated_at`；
   - 保留当前 `LEADERSHIP_HANDOFF.md` 供新负责人读取；可复制旧记录到 `leadership\generation-NN\`，但不删除看板、工作包、阶段产物或旧交接；历史归档可留给 `/project-lead-hire` 做。
2. 一旦 `retired`，**你只读**：不再写 `PROJECT_BOARD.md`、不更新工作包业务状态、不发新任务、不改产品／docs、不合入 `main`。收到通知也只保存历史；对用户问旧项目进度可以说“已退休，以下为交接时快照”。
3. 最终回复用户（短）：
   - 已退休世代、交接书绝对路径、看板／main 的最后核对 SHA；
   - 仍可继续的 WP／队列与显式阻塞，特别是物理台架是否需人工处理；
   - “现在可在同一项目根的新顶层对话调用 `/project-lead-hire` 接任；新根不能直接管理旧 Team Leader，会用产物与任务单重建。”

若任何关键核对失败、仍无法停止旧写入、交接不完整或上下文不足：**保持 `retiring`，不要标 retired**，明确告诉用户缺什么、现在不能安全 hire。
