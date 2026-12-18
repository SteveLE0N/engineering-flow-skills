---
schema: engineering-flow-v2/project-leadership
project: <项目名>
project_root: <工程根绝对路径>
generation: 1
incumbent: project-lead
incumbent_started_at: <YYYY-MM-DD HH:MM zzz>
status: active
last_checkpoint_at: <YYYY-MM-DD HH:MM zzz>
retired_at: <未退休填 null / 否则 ISO 时间>
retired_by: <未退休填 null / 否则 generation>
predecessor_generation: <第一代填 null / 否则旧代号>
handoff_path: <当前生效或上一次退休交接书的绝对路径；无则 null>
updated_at: <YYYY-MM-DD HH:MM zzz>
---

# 项目领导权台账 — <项目名>

> 本文件由当前唯一活跃的 Project Leader 维护，是“谁有权写 PROJECT_BOARD、派 Team Leader、进入 main 集成”的单一控制记录。它不是需求／测试真源。

## 当前状态

- 状态：`active`（在任）｜`retiring`（排空中，禁止新派单与新合入）｜`retired`（已退休，只读）
- 当前世代：`generation-<NN>`
- 在任说明：<顶层对话标题/运行时可得的 Session 标识等；不填写密钥>
- 上次核对：<时间>

## 状态含义

- 只有 `active` 的现任 Project Leader 可写 `PROJECT_BOARD.md`、`leadership` 台账、启新 Team Leader、合入 `main`。
- `retiring`：旧负责人正在排空和写交接；新负责人不得接管。
- `retired`：交接书已完成并核对，等待 `/project-lead-hire` 产生下一代 `active`。旧会话只读。

## 历史归档

| 世代 | 负责人时段 | 交接书路径 | 状态 |
|---|---|---|---|
| generation-01 | <start> → <end 或至今> | <path 或 —> | <active/retired> |
