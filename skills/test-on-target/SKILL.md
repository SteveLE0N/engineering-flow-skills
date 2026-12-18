---
name: test-on-target
description: "测试执行②｜在板闭环测试：烧录并锁定固件版本 → 施加激励 → 经 SWD/JTAG/RTT/UART 回读 → 对照 R-xx 验收判据 → 留证/复测。用户输入 /test-on-target 或需在目标板上闭环验证时使用。"
whenToUse: "用户调用 /test-on-target；需要在目标硬件上按验收标准验证（在板闭环测试）时。"
metadata:
  workflow: sop-engineering-flow
  phase: test
  step: 2
---

> **v2 角色手册**：独立测试执行 Agent 在 Team Leader 给定的候选 SHA 上按计划取证；需要烧录或硬件台架时先确认 Team Leader 已取得 Project Leader 登记的独占租约，结束报告释放。只测不改产品。


# test-on-target — 在板闭环测试（on-target verification）

**闭环** = 激励 → 板端运行 → 通过调试 / 日志接口回读观测 → 与判据比对 → 结论 / 复测。只“烧录成功”或“灯亮了”不算闭环：必须有可核对的观测证据和判定。
标准叫法：**在板验证 / 目标板验证（on-target verification）**。

前置：`TEST-PLAN.md` 已存在（没有就先 `/test-start`）。你是测试 Agent，**只测不改**。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。

## 做

1. **锁定被测对象**：记录固件 commit / 版本 / 哈希、板卡 / 序列号、接线与接口配置；本轮中不要换固件或板卡（换了就重开本轮并注明）。
2. **安全准备**：按工程 `AGENTS.md` 的安全红线设置限流、限位、急停 / 回退；不碰未知状态。
3. **烧录与 bring-up（冒烟检查）**：
   - 烧录 / 复位 → 读回版本号 / 构建信息 / 哈希 → 经 SWD / JTAG / RTT / UART 确认能连上、有日志；
   - 最小健康检查（启动日志、心跳、关键外设应答）→ 不通过就停，先记 `BUG-xx`，不进入正式用例。
4. **逐条执行 TEST-PLAN 中的在板闭环用例（`TC-xx`）**：
   - 施加激励 / 操作（真实外设、按键、信号源、上位机指令…）；
   - 经调试接口回读：SWD / JTAG 变量 / 寄存器、RTT 日志、UART 串口日志、遥测数据；
   - 保存原始证据到 `sandbox/<conv>/evidence/`（文件名含 `test-T<轮次>-<TC>-<说明>.log` 等）；
   - 在 `TEST-LOG.md` 的“运行记录”登记：时间、轮次、固件版本 / commit、用例、结果（通过 / 不通过 / 阻塞 / 未验证）、证据路径；
   - 对照 TEST-PLAN 的期望结果 / 判据判定。判据必须来自 `REQUEST.md` 的验收标准或 `TEST-PLAN.md`，不能临时放水。
5. **失败就记缺陷**：按 `/test-log` 写 `BUG-xx`（复现步骤、期望 vs 实际、证据、严重度、关联 R / TC）。**不要改代码 / 固件。**
6. **复测**：若本轮是修复后的复测，重跑原失败用例并追加新一轮运行记录；只有证据显示通过才可标为通过 / 关闭。
7. 本轮结果写进 `TEST-LOG.md`；阶段收尾交 `/test-report` 汇总。

## 证据要求

- 每条通过 / 不通过都要能复现：能追到 **固件版本 + 板卡 + 用例 + 原始日志 / 数据 / 截图**；不转述、不编造。
- 区分“设计预期”与“实测结果”；没测到就写未验证。
- 每次测试结束恢复安全状态（停机 / 断电 / 释放负载），按工程规范。

## 术语

在板验证 on-target verification；SWD（Serial Wire Debug）、JTAG、RTT（Real-Time Transfer）、UART；遥测 telemetry；可观测性 observability；冒烟检查 smoke check；判据 criterion；证据 evidence；构建哈希 build hash。
