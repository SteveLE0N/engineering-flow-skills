---
schema: engineering-flow-v2/leadership-handoff
project: <项目名>
project_root: <工程根绝对路径>
from_generation: <NN>
to_generation: <NN+1>
prepared_at: <YYYY-MM-DD HH:MM zzz>
retiring_leader_status: retired
board_snapshot_at: <YYYY-MM-DD HH:MM zzz>
verified_main_branch: <实际抓取的分支名，如 master 或 main>
verified_main_sha: <40位 SHA>
---

# Project Leader 交接书 — generation-<NN> → generation-<NN+1>

> 本文件由上一代 Project Leader 在停止写入前完成。继任者必须把这里当作**可能有延迟的快照**：先核对真实 Git、看板和阶段产物，不盲信文字，也不凭旧对话记忆补全。

## 1. 一句话交接

<项目现阶段目标是什么，为什么换届，下一任最先做什么。>

## 2. 项目基线与工作区核验

- 实际 `main`／`master` 分支：<...>，SHA：<...>，抓取时间：<...>
- 主工作树状态：<clean／列出未提交/未跟踪相关项>；是否有共享过程文件不提交：<说明>
- `git worktree list --porcelain` 摘要：<每个 worktree 路径→分支→HEAD SHA>
- 功能分支／切片分支列表与未合并提交：<...>
- 已归档或要忽略的旧手动会话/旧产品副本：<...>
- 核对命令与结果：<可复跑命令或证据路径>

## 3. 工作包总表（以 PROJECT_BOARD 为索引）

| WP | 状态 | Team Leader（旧树完整路径） | 当前阶段／切片 | 依赖与前置对齐 | 分支／worktree | 当前候选 SHA | 下一步 |
|---|---|---|---|---|---|---|---|
| WP-xx | active/queued/... | <old-root-name/...> | <...> | <...> | <...> | <...> | <...> |

详细正文链接：`work-packages/WP-xx.md`（不要在此抄整篇需求）。

## 4. 旧 Team 树的实际状态（新根不能直接继承）

- DSH 说明：旧 Team Leader／工作 Agent 属于旧 Project Leader 根树；新顶层会话是新的根和名额池，不能对它 `send_message`、不能复用其 Team 任务板成员关系。以下旧会话只作为历史／证据，是否已完成由文件与 Git 核对。
- 已排空／冷态旧 Team Leader：<完整路径、最后里程碑、最后写入时间>
- 仍有活动或未确认停止的旧 Agent：<完整路径、任务、为何未能排空；新负责人不得假定已停>
- 已知遗留问题：<...>
- 需要保留供审计的旧会话标题／证据引用：<...>

## 5. 未完成工作与可继续队列

- 可立即继续（产物齐全、无未完成写入）：<WP/S，下一步，输入路径>
- 被阻塞：<缺台架／外部环境／第三方，当前负责人或系统，解除条件>
- 需重估／重切：<...>
- 明确不要重做的事：<已确认决策、已关闭问题、无效候选及原因>

## 6. 资源、租约与 main 集成队列

| 资源／锁 | 当前持有旧 WP/S | 用途 | 期限／释放条件 | 新负责人处理 |
|---|---|---|---|---|
| main-merge | — | main 合入队列 | — | <可用／尚有候选进行中> |
| <bench:...> | <...> | <...> | <...> | <物理设备是否已安全归还？继续持有需重新确认？> |

- 当前未完成的最终候选／测试／复核：<WP、SHA、状态、证据路径>
- 是否存在用户已批准但未执行的精确 SHA：<无／SHA、用户原话记录路径；若旧负责人未执行，新负责人不得假定旧授权自动延续，向用户确认>
- Project Leader 待用户决定事项：<路径到 PROJECT_BOARD §6；逐项说明>

## 7. 用户已确认的范围、验收、风险与审批状态

- 当前生效的需求版本：<各 WP REQUEST 路径/版本>
- 已接受的残余风险／有条件通过项：<WP、条件、用户确认依据>
- 批准失效条件提醒：任何新提交改变 SHA、或 main 前进需新整合，旧批准失效。每次 main 合入按现行用户政策执行精确 SHA 批准；若用户已明确更改该政策，记原文与时间。
- 交接期间禁止新开始：<新需求接收、合入、烧录/硬件操作、重大修改等>

## 8. 文档与真源位置

- 项目看板：`sandbox\_coordination\PROJECT_BOARD.md`
- 工作包：`sandbox\_coordination\work-packages\`
- 阶段产物：<各绝对路径/索引>
- 代码／固件位置：<worktree/分支>
- 交接原则：只引用路径与摘要，不复制完整日志；新负责人按需读。

## 9. 继任者启动清单

1. 核对 `LEADERSHIP.md` 为 `retired`、本交接书完整；
2. 用只读 Git／目录检查验证第 2 节和候选 SHA；
3. 逐 WP 核对 PROJECT_BOARD、WORK_PACKAGE、REQUEST／TEST／REVIEW 的实际状态与差异；
4. 将本代记录归档到 `leadership/generation-<NN>/`，再写下一代 `LEADERSHIP.md` 为 `active`；
5. 对可继续 WP 在**自己的新树**里启新 Team Leader，只给任务单、路径与必要摘要；
6. 不直接控制旧树成员，不写旧负责人未完成写入的 worktree／main；
7. 把核对差异、当前 main、恢复的 WP 队列、待用户决定事项简短报告用户。

## 10. 旧负责人签署

- 本代最后写入时间：<...>
- 旧负责人声明：本代已停止新增工作包与派发；不再写项目看板、不改共享资源、不合入 main；后续仅保存历史。若任何一项未完成，不得把状态改为 `retired`，须如实说明原因并保持 `retiring` 或报告阻塞。
