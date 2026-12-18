---
schema: engineering-flow-v2/project-board
project: <项目名>
project_root: <工程根目录绝对路径>
main_branch: main
verified_main_sha: <最近一次确认的 main SHA>
updated_at: <YYYY-MM-DD HH:MM zzz>
owner: Project Leader
---

# 项目看板 — <项目名>

> 本文件是过程控制面，由 Project Leader 独占维护；不是需求、测试或复核的正式真源。需求正文看各工作包的 `REQUEST.md`，测试看 `TEST-PLAN.md` / `TEST-REPORT.md`，复核看 `REVIEW.md`。

## 1. 策略

- 每 Team Leader 活跃工作包上限：`1`
- 每活跃工作包同时进入实现或测试执行的切片上限：`2`
- DSH 子 Agent 树总名额（根不占）：`<从运行时读取，初始 8>`
- 每次合入 `main`：必须由用户批准最终精确 SHA
- 当前项目阶段：`规划中 | 执行中 | 收尾 | 已交付`
- 下一检查点／汇报时间：<...>

## 2. 工作包索引

| WP | 标题 | Team Leader（Agent 名） | 状态 | 依赖 | 估算（轮次／点数） | 当前候选 SHA | 下一步／阻塞 |
|---|---|---|---|---|---|---|---|
| WP-01 | <...> | <team-...> | planned | — | <...> | — | <...> |

工作包详情：`work-packages/WP-01.md` 等；每个 Team Leader 只写自己的文件。

## 3. Team 与运行时名额台账

| Agent 名 | 角色 | 父级 | 负责 WP／切片 | 是否占用名额 | 当前状态／下一步 |
|---|---|---|---|---|---|
| lead | Project Leader（根） | — | 全局 | 否 | 运行中 |
| <team-...> | Team Leader | lead | WP-01 | 是 | <...> |

> 名额包含活跃、启动中、空闲驻留、停止中的全部非根后代。工作 Agent 是 depth 2，不再委派。实际可用性以 `list_agents`／运行时返回为准。

## 4. 共享资源与租约

| 资源 ID | 类型（code/build/docs/dut/bench/user） | 当前持有者（WP/S） | 用途 | 授予时间 | 到期／释放条件 | 状态 |
|---|---|---|---|---|---|---|
| main-merge | main 集成锁 | Project Leader | 串行合入与最终候选验证窗口 | — | 单次合并完成／中止 | 空闲 |

> Team Leader 申请独占资源后，由 Project Leader 登记；未登记的硬件租约无效。

## 5. `main` 集成队列

| 顺序 | WP | 最终候选 SHA | 基于 main SHA | 用户批准状态（待批／已批／失效／已合并） | 备注 |
|---|---|---|---|---|---|
| — | — | — | — | — | — |

## 6. 待用户决策（全局／跨功能）

| ID | 提出者 | 问题／选项／推荐 | 影响 | 状态 |
|---|---|---|---|---|
| — | — | — | — | — |

> 功能内范围／验收问题由对应 Team Leader 在自己的可见对话直接问用户并记入其工作包；这里只汇总跨功能、全局优先级、资源冲突、最终合入批准。

## 7. 里程碑与最近变更

| 时间 | 事件 | 证据／路径 |
|---|---|---|
| <YYYY-MM-DD HH:MM> | 建立项目看板 | 本文件 |
