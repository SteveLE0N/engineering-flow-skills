---
name: practice-handoff
description: "实践阶段⑤｜交接复核：更新进度、写 HANDOFF.md，并输出可直接复制给复核 Agent 的提示词。用户输入 /practice-handoff 或实践完成时使用。"
whenToUse: "用户调用 /practice-handoff；实践与基本验证完成，准备换一个新对话进入复核阶段时。"
metadata:
  workflow: engineering-flow
  phase: practice
  step: 5
---

# practice-handoff — 实践 → 复核交接

前置：实现与基本验证完成；`PROGRESS.md` 与事实一致；未决问题在 `PROBLEMS.md` / `PROGRESS.md` 有记录。若还有收尾没做，先做（把 `PROGRESS.md` 更新到与事实一致、需要时补 `/practice-log`）。

> 共享约定见 `engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。

## 做

1. **盘点实际状态**：
   - 改动清单（工程目录内 `git -C <工程目录> status --short -- .` / `git -C <工程目录> diff --stat -- .` / 实际文件；不要凭印象，不要用整仓状态）；
   - 逐条需求：实现位置 + 验证状态 + 证据（覆盖矩阵）；
   - 未解决的问题、风险、偏离需求的地方（及是否经用户确认）。
2. 更新 `PROGRESS.md`：阶段=复核、状态=待复核、更新时间，补全覆盖表。
3. 写 `sandbox/<conv>/HANDOFF.md`（模板见下）。
4. 在对话里输出一个**可复制给复核 Agent** 的提示词代码块（模板见下）。
5. 提醒用户：哪些是未验证的；不要当成已完成。

## HANDOFF.md 模板

````markdown
# 交接单：实践 → 复核

- 生成时间：<YYYY-MM-DD HH:MM>
- 工程目录：`<绝对路径>`
- 会话目录：`sandbox/<conv>/`
- 交接人：实践阶段 Agent；接手：复核阶段 Agent
- 需求文档：`REQUEST.md` v<版本>（现行版 / 活文档；变更记录见 §8）
- 当前状态：`待复核`

> 以下只在此刻为真；接手后先核对文件、仓库状态与实际产物，再行动。

## 1. 先读什么（按顺序）

1. 本文件
2. `sandbox/<conv>/REQUEST.md` — 需求文档（唯一需求来源；活文档）
3. `sandbox/<conv>/PROGRESS.md` — 进度与需求覆盖
4. `sandbox/<conv>/PROBLEMS.md` — 问题与解决
5. 工程 `AGENTS.md`、`README.md`、`docs/` 与本次相关的代码 / 产物

## 2. 做了什么（改动概览）

- …（文件/模块 + 一句话）

## 3. 需求覆盖（详见 PROGRESS.md）

| 需求 | 实现位置 | 验证状态 | 证据 |
|---|---|---|---|
| R-01 | … | 已验证 / 已实现（未验证）/ 阻塞 | `evidence/…` |

## 4. 未解决问题、风险与偏离

- …

## 5. 下一步

- `/review-submit`：复核需求完备性与实现验证覆盖 → `REVIEW.md`。
- 用户同意结论后：`/review-to-docs` 合并进 `docs/`。
````

## 对话里输出的可复制提示词

````text
【接手：复核阶段】
项目：<项目名>
工程目录：<绝对路径>
会话目录：<绝对路径>\sandbox\<conv>\

你是复核阶段 Agent。用户认为需求已基本闭环，请独立复核：需求是否完备、实现与验证是否闭环。

第一步：调用 skill 工具加载 review-submit，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\REQUEST.md（需求文档，活文档）
3. sandbox\<conv>\PROGRESS.md、PROBLEMS.md
4. 工程目录 AGENTS.md / README.md、docs/，以及实际代码与产物

本步只读，不改 docs/ 和实现。逐条核对「需求→实现→验证」，列出缺口与需要用户拍板的问题，给出「通过 / 有条件通过 / 驳回」的结论并写入 sandbox\<conv>\REVIEW.md。
用户同意结论后，再运行 /review-to-docs 把成果与经验合并进 docs/。
````

## 注意

- 不把未验证的项说成已验证；不隐藏失败与偏离。
- 不删 `sandbox/`；不主动 `git commit` / push。
