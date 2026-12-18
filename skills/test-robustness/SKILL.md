---
name: test-robustness
description: "测试执行④｜鲁棒性与稳定性：用无效输入、边界值、异常时序、断连/掉电/故障注入与长稳循环，验证系统在恶劣条件下稳定且可恢复。用户输入 /test-robustness 时使用。"
whenToUse: "用户调用 /test-robustness；需要在异常输入、边界或长时间运行下验证稳定性 / 鲁棒性时。"
metadata:
  workflow: sop-engineering-flow
  phase: test
  step: 4
---

> **v2 角色手册**：独立测试执行 Agent 按测试计划与环境安全约束执行，硬件独占用租约；测试条件、证据和结果回报 Team Leader，不改实现。


# test-robustness — 鲁棒性与稳定性测试

不要和「冒烟测试」混：冒烟（smoke check）只是浅层健康检查；鲁棒性 / 稳定性测的是**恶劣条件与长时间运行**。

前置：`TEST-PLAN.md` 已存在；没有就先 `/test-start`。你是测试 Agent，**只测不改**。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。

## 两类

- **鲁棒性（robustness）**：异常 / 边界 / 故障下行为是否可控、可恢复。
- **稳定性 / 长稳（stability / soak）**：长时间或多循环运行后是否仍稳定。

## 设计用例（按适用性选，不要机械全上）

- **边界值 / 等价类**：min / max、0、负数、超长、极端配置、满 / 空；
- **无效输入 / 畸形帧**：CRC 错误、丢包、错序、重复、非法命令、异常参数、超时；
- **异常时序 / 并发**：复位中途、热插拔、断连重连、忙时并发、竞态；
- **故障注入**：掉电 / 欠压（brown-out）、通信干扰、传感器异常、看门狗、时钟异常；
- **资源耗尽**：内存 / 队列 / 栈 / 描述符泄漏；日志背压；
- **长稳**：运行时长或循环次数、样本量；监测复位次数、错误率、丢包、时延、内存增长、栈水位、温升、功耗等。
- 写明**判据与停止条件**：多长时间、多少循环、容错阈值、安全上限。

## 做

1. 在 `TEST-PLAN.md` 追加鲁棒性 / 稳定性用例（`TC-xx`），写清激发条件与判据，关联 `R-xx` / 约束。
2. 按计划执行，记录到 `TEST-LOG.md` 的“运行记录”；保留原始日志 / 数据到 `evidence/`。
3. 发现异常 → `/test-log` 记 `BUG-xx`（含复现条件、触发边界、证据）；只测不改。
4. **安全**：限定限流、限位、温度 / 时间；按 `AGENTS.md` 的硬限制，测试后恢复状态。
5. 汇总观测趋势（不是只看“没崩”）：复位次数、错误率、内存 / 栈、功耗 / 温升等。

## 术语

鲁棒性 robustness；稳定性 stability；长稳 / 老化 soak test；压力 stress test；故障注入 fault injection；边界值分析 BVA；等价类划分 equivalence partitioning；看门狗 watchdog；掉电 / 欠压 brown-out；复位 reset；可恢复性 recoverability；可观测性 observability。
