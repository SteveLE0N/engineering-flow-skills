---
name: test-start
description: "测试阶段①｜测试接手与测试计划：读交接/需求/风险，核对构建与测试环境，写出 TEST-PLAN.md（用例、判据、证据计划）并开始独立测试。用户输入 /test-start 或实践交接要求测试时使用。"
whenToUse: "用户调用 /test-start；收到「实践 → 测试」交接提示词后第一个加载的 skill；修复后的复测也先从这里接手。"
metadata:
  workflow: sop-engineering-flow
  phase: test
  step: 1
---

# test-start — 测试接手与测试计划

前置：收到「实践 → 测试」交接（`HANDOFF.md` 或可复制提示词）。你是**测试 Agent**，独立验证；**只测不改**：不改实现代码 / 固件 / 需求文档 / `docs/`，只写测试文档与证据。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。

## 做

1. **找到工程目录与会话目录**：用交接 / 用户给的路径；没有时按 `sop-engineering-flow` 的规则，不确定就问。
2. **按顺序读**：
   - `sandbox/<conv>/HANDOFF.md`
   - `sandbox/<conv>/REQUEST.md`（当前版本；验收标准是测试判据的根）
   - `sandbox/<conv>/PROGRESS.md`、`PROBLEMS.md`（改动、已知问题、隐藏风险）
   - 工程 `AGENTS.md`、`README.md`、`docs/`（尤其是验证/测试规范、安全红线）
   - 实际代码 / 构建产物 / 固件 / 硬件说明；`git -C <工程目录> status --short -- .` 与 `diff --stat -- .`
   - 已有 `TEST-PLAN.md` / `TEST-LOG.md` / `TEST-REPORT.md`（若存在 → 你在做**复测**）
3. **判断是首测还是复测**：
   - 首测：还没有 `TEST-PLAN.md` → 写新计划，轮次 `T1`；
   - 复测：已有 `TEST-REPORT.md` 结论为不通过，或 `TEST-LOG.md` 有未关闭 `BUG-xx` → 读修复交接与未关闭 BUG；本轮范围 = 重跑失败项 + 影响面回归 + 新增必要项；保留原 `TC-xx` / `BUG-xx` 编号，轮次 +1。
4. **核对测试前提**（缺什么就记成阻塞，不要假设）：
   - 固件 / 构建：commit、版本号、二进制哈希、烧录方式；
   - 板卡 / 台架：板号 / 序列号、供电与限流、接线、探针；
   - 调试 / 观测接口：SWD / JTAG / RTT / UART（端口、波特率、通道）、日志抓取方式；
   - 工具链与版本；安全限制（`AGENTS.md` 里的运动 / 电流 / 温度等红线）。
5. **写 `TEST-PLAN.md`**（模板见下）：用例编号 `TC-01` 起；每个生效 `R-xx`（至少所有 Must）必须映射到至少一个 TC；从 `REQUEST.md` 验收标准 + 改动影响面 + 风险导出用例。
6. **初始化 `TEST-LOG.md`**（若没有）：写标题与“运行记录 / 缺陷单”两个骨架（模板见 `/test-log`）。
7. **更新 `PROGRESS.md`**：当前阶段=测试、当前状态=进行中、最后更新时间；关键变更记录追加“测试开始（轮次 Tn）”；保留历史。
8. **回复用户**：本轮测试范围、TC 数、发现的阻塞 / 缺失环境、下一步（先 `/test-on-target`，再 regression / robustness；遇到问题 `/test-log`）。

## TEST-PLAN.md 模板

````markdown
# 测试计划：<标题>

- 轮次：T1（复测 Tn）
- 日期：<YYYY-MM-DD>
- 测试人：测试 Agent
- 需求文档：`REQUEST.md` v<版本>
- 构建 / 固件：commit `<sha>` · 版本 `<ver>` · sha256 `<hash>`
- 板卡 / 台架：<板号 / 序列号 / 接线 / 供电 / 限流>
- 调试 / 观测接口：<SWD / JTAG / RTT / UART：端口、波特率、通道>
- 测试结论词表：通过 / 有条件通过 / 不通过 / 不适用

## 1. 范围与策略

- 必测：Must R-xx；抽测：…；不测：…（原因）
- 本轮重点：新功能 / 回归 / 鲁棒性 / 稳定性

## 2. 入口条件

- [ ] 构建 / 固件可复现（commit、哈希）…
- [ ] 板卡 / 工具链 / 接口就绪 …

## 3. 退出条件（判据）

- 所有生效 Must 都有测试结果与证据；
- 无未关闭的阻断缺陷（Blocker）；
- 未验证项明确列出。

## 4. 测试用例

| TC | 关联 R-xx | 类型 | 前置条件 | 步骤 / 激励 | 期望结果 / 判据 | 证据计划 |
|---|---|---|---|---|---|---|
| TC-01 | R-01 | 在板闭环 | … | … | … | `evidence/test-…` |
````

用例类型用：`在板闭环` / `回归` / `鲁棒性` / `稳定性`。能合并的就合并，别为凑数拆碎；优先级按“高风险 / Must / 改动影响面”排序。

## 边界

- 只测不改：不改代码、固件、`REQUEST.md`、`docs/`；要改也只在 `sandbox/` 的测试文档与 `evidence/` 里。
- 不重复实践 Agent 已做过的自测就算了；测试阶段是**独立验证**，判据来自 `REQUEST.md`，不是来自 `PROGRESS.md` 的自述。
- 不编造结果；没跑就是未验证。安全红线优先。
