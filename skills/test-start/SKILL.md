---
name: test-start
description: "测试执行①｜测试执行接手：接 TEST-PLAN / TEST-TOOLING，核对构建与台架，初始化 TEST-LOG，按计划执行测试。用户输入 /test-start 或实践交接要求测试时使用。"
whenToUse: "用户调用 /test-start；收到「实践 → 测试执行」交接提示词后的第一个 skill；修复后的复测也先从这里接手。"
metadata:
  workflow: sop-engineering-flow
  phase: test
  step: 1
---

# test-start — 测试执行接手

前置：`TEST-PLAN.md` 与 `TEST-TOOLING.md` 已在**测试准备**阶段完成；收到「实践 → 测试执行」交接。你是测试 Agent，**只测不改**：不改实现代码 / 固件 / 需求文档 / `docs/`。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。
>
> **需求包模式（若适用）**：`<conv>` 在需求包内是 `<需求包>/S-xx-<slug>/`。读 `../PROGRAM.md`（全局约束 / 跨片边界 / 索引）与本片 `SLICE.md`；只测本片范围，索引状态以本片 `PROGRESS.md` 为准。

## 做

1. **找到工程目录与会话目录**：用交接 / 用户给的路径；没有时按 `sop-engineering-flow` 的规则，不确定就问。
2. **按顺序读**：
   - `sandbox/<conv>/HANDOFF.md`
   - `sandbox/<conv>/REQUEST.md`（现行版；验收标准）
   - `sandbox/<conv>/TEST-PLAN.md`（测试准备产出的方法 / 用例 / 判据 / `TR-xx`）
   - `sandbox/<conv>/TEST-TOOLING.md`（台架 / 工具 / 就绪检查）
   - `sandbox/<conv>/PROGRESS.md`、`PROBLEMS.md`
   - 若来自需求包：`../PROGRAM.md` 与本片 `SLICE.md`
   - 已有 `TEST-LOG.md` / `TEST-REPORT.md`（若存在 → 你在做**复测**）
   - 工程 `AGENTS.md`、`README.md`、`docs/`（安全红线、测试规范）、实际代码 / 产物 / 固件
3. **先核对计划**：
   - 对照 `REQUEST.md` 当前版本与 `TEST-PLAN.md` 记录的版本：实践期间需求是否变更（§8 变更记录）？若有，检查 `TEST-PLAN.md` 的覆盖 / 判据是否已同步；没同步就指出，先补（或交回测试 Agent 更新）并记录，**不能删减验收判据**；
   - 若 `TEST-PLAN.md` 缺失或明显是实践后临时编的：不要从代码反推判据；先说明，必要时 `/test-prepare` 补（标注 `late`）或问用户。
4. **判断是首测还是复测**：
   - 首测：`TEST-PLAN.md` 存在、没有 `TEST-REPORT.md` / 没有 `TEST-LOG.md` → 建 `TEST-LOG.md` 骨架，轮次 `T1`；
   - 复测：`TEST-REPORT.md` 结论为不通过，或 `TEST-LOG.md` 有未关闭 `BUG-xx` → 读修复交接与未关闭 BUG；本轮范围 = 重跑失败项 + 影响面回归 + 新增必要项；保留原 `TC-xx` / `BUG-xx` 编号，轮次 +1。
5. **补执行信息（不重写判据）**：把当前构建 / 固件 commit、版本号、哈希、板卡 / 序列号、实际接口与工具版本，补进 `TEST-PLAN.md` 的「执行信息」和 `TEST-TOOLING.md`；若与准备时有差异，记入 `TEST-PLAN.md` 的变更记录。
6. **核对测试前提**（缺什么就记成阻塞，不要假设）：板卡 / 台架、供电与限流、接线、探针；SWD / JTAG / RTT / UART 端口与日志抓取；工具链版本；`AGENTS.md` 里的安全限制。
7. **更新 `PROGRESS.md`**：当前阶段=测试执行、当前状态=进行中、最后更新时间；关键变更记录追加“测试执行开始（轮次 Tn）”；保留历史。
8. **回复用户**：本轮测试范围、TC 数、发现的阻塞 / 缺失环境、下一步（`/test-on-target`、`/test-regression`、`/test-robustness`；遇到问题 `/test-log`）。

## 边界

- **只测不改**：不改代码、固件、`REQUEST.md`、`docs/`；`TEST-PLAN.md` 只允许补执行信息 / 记录变更，不能放宽验收判据（要改判据 → 需求或方法有问题，回用户）。
- 不重复实践 Agent 的自测；测试判据来自 `REQUEST.md` 与 `TEST-PLAN.md`，不是 `PROGRESS.md` 的自述。
- 不编造结果；没跑就是未验证。安全红线优先。
- 来自需求包时只测本片 `S-xx`；不改 `PROGRAM.md` / 其他片；不把“整体验收”纳入本片判据。
- 实际执行的用例与结果写在 `TEST-LOG.md`；最后用 `/test-report` 汇总。
