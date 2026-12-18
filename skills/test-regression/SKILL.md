---
name: test-regression
description: "测试执行③｜回归测试：对照改动前基线 / 已知良好版本，验证原功能没有被改坏（全量 Must + 改动影响面）。用户输入 /test-regression 或代码/固件修改后需要确认旧功能未退化时使用。"
whenToUse: "用户调用 /test-regression；完成修改（尤其修 BUG 后）需要确认原功能没有退化时。"
metadata:
  workflow: sop-engineering-flow
  phase: test
  step: 3
---

> **v2 角色手册**：独立测试执行 Agent按 Team Leader 指定的候选／基线与影响面执行；结果回报 Team Leader 并记入阶段 TEST-LOG／TEST-REPORT，不改实现。


# test-regression — 回归测试

**回归测试（regression test）**：改动后确认**原有行为没有退化**。不是只测新功能，也不能用“以前没问题”代替证据。

前置：`TEST-PLAN.md` 已存在；没有就先 `/test-start`。你是测试 Agent，**只测不改**。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。

## 做

1. **确定基线（baseline）**：改动前已知良好的固件 / 版本 / commit（或上次测试通过的记录）。写清基线是什么；没有基线就说明限制，改用 `REQUEST.md` 中既有 `Must` 需求作为回归判据。
2. **划定回归范围**：
   - 全量 `Must` 需求（至少）；
   - 改动影响面：同一模块、调用链、共享接口 / 协议、时序、中断 / 调度、存储 / 配置、电源 / 复位路径等（用 `git diff` 与 `PROBLEMS.md` 的隐藏风险辅助）；
   - 上一轮失败的用例、已知易回归点。
3. 用**当前构建**重跑相关 `TC-xx`（可复用原用例；若改动改变了期望，更新 `TEST-PLAN.md` 并说明原因、关联 `R-xx` / 变更记录）。
4. 记录结果到 `TEST-LOG.md` 的“运行记录”（轮次、固件版本、用例、结果、证据）；失败写 `BUG-xx`，标注“回归”与对照基线（原来在哪个版本通过）。
5. 与基线对比：哪些原功能仍通过、哪些退化 / 无法验证；无法验证的写清楚原因。

## 判据

- **通过**：基线中通过的 Must 用例仍全部通过，且无新回归缺陷；
- **失败 / 阻塞**：任一回退或无法确认 → 记 BUG / 未验证，不掩盖。
- 不要只抽测“容易过”的用例；影响面不明确时从宽。

## 术语

基线 baseline；回归 regression；影响面 / 爆炸半径 blast radius；向后兼容 backward compatibility；金标准 golden reference；已知良好 known-good；差异 diff。
