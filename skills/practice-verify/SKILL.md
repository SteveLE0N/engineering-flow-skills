---
name: practice-verify
description: "实践阶段④｜实践自测与取证：按 REQUEST.md 的验收标准逐条验证并留存真实证据。用户输入 /practice-verify，或在完成实现、里程碑、准备交接测试/复核前使用。"
whenToUse: "用户调用 /practice-verify；完成实现后、里程碑处、或准备交接测试 / 复核前。"
metadata:
  workflow: sop-engineering-flow
  phase: practice
  step: 4
---

> **v2 角色手册**：实践 Agent 按 Team Leader 给定的候选与阶段目录自测、留证并回报；这是自测，不是测试执行者的独立结论。可在自己的 worktree 本地 commit 修复，不 push、不合 main。


# practice-verify — 实践自测与取证

按 `REQUEST.md` 的验收标准逐条验证，记录实际证据。这是**实践 Agent 的自测（self-check）**，不等于测试阶段的独立测试；独立测试由测试 Agent 的 `test-*` 完成，有测试阶段时以其结论（`TEST-REPORT.md`）为准。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。

## 做

1. 从 `REQUEST.md` 的 §4 列出每条需求的验收标准（`R-xx`）。
2. 找现成的验证方式：项目 `AGENTS.md` / `README.md` / `tools/` / 测试脚本 / 构建命令；优先用已有的，不造轮子。
3. 逐条验证并记录：

   | 需求 | 验收标准 | 怎么验（实际命令/操作） | 结果 | 证据 | 结论 |
   |---|---|---|---|---|---|
   | R-01 | … | … | … | `evidence/…` | 通过 / 不通过 / 未验证 / 不适用 |

4. 证据落在 `sandbox/<conv>/evidence/`（命令输出、日志、截图、文件路径等）；不要只凭记忆转述。
5. 如实标注证据档位：设计/推断 ≠ 已验证；项目若有 `设计/验证/量产` 之类制度，沿用。测试没跑就是未验证，不能升档。
6. 更新 `PROGRESS.md` 的需求覆盖与“已完成 / 下一步”；若发现新问题，用 `/practice-log` 记入 `PROBLEMS.md`。
7. 若验证失败：写清失败现象与影响，不要粉饰；未通过的项列为缺口。

## 回复用户

- 通过 / 不通过 / 未验证 的计数 + 阻断项 + 下一步。
