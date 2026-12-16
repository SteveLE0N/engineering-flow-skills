---
name: request-handoff
description: "需求阶段④｜交接实践：写 HANDOFF.md 并输出可直接复制给实践 Agent 的提示词。用户输入 /request-handoff 时使用。"
whenToUse: "用户调用 /request-handoff；需求文档已落盘、准备换一个新对话进入实践阶段时。"
metadata:
  workflow: sop-engineering-flow
  phase: request
  step: 4
---

# request-handoff — 需求 → 实践交接

把需求阶段收口成一页交接单 + 一段可直接粘贴给下一个 Agent 的提示词。
前置：`REQUEST.md` 与 `PROGRESS.md` 已存在且为当前版本；没有就先停下，让用户运行 `/request-to-spec`。

> 共享约定见 `sop-engineering-flow`；本会话若还没加载，先用 `skill` 工具加载它。

## 做

1. 重读 `REQUEST.md`、`PROGRESS.md` 与最近对话；若发现过期/矛盾，先更新文件并在回复里说明。
2. 写 `sandbox/<conv>/HANDOFF.md`（模板见下）。
3. 在对话里输出一个**可复制给下一个 Agent** 的代码块（模板见下）。要短、自包含、可执行。
4. 告诉用户：把整块复制到新对话即可；sandbox 不要删。
5. 如果仍有会阻断实践的未决问题 / 需求还未获用户确认：先明说，不要假装可以交接；让用户决定是补问还是接受假设。

## HANDOFF.md 模板

````markdown
# 交接单：需求 → 实践

- 生成时间：<YYYY-MM-DD HH:MM>
- 工程目录：`<绝对路径>`
- 会话目录：`sandbox/<conv>/`
- 交接人：需求阶段 Agent；接手：实践阶段 Agent
- 需求文档：`REQUEST.md` v1（现行版，实践阶段可继续维护；变更记录见 §8）
- 当前进度：`PROGRESS.md`（需求阶段完成，实践未开始）

> 以下只在此刻为真；接手后先核对文件、仓库状态与实际产物，再行动。

## 1. 先读什么（按顺序）

1. 本文件
2. `sandbox/<conv>/REQUEST.md` — 唯一需求来源（重点：§3 非目标、§4 验收标准、§5 约束）
3. `sandbox/<conv>/PROGRESS.md`
4. 工程根 `AGENTS.md`、`README.md` 与 `docs/` 相关文档
5. 与本次需求相关的现有代码 / 文件 / 产物（现状以实际为准）

## 2. 已确认的事（不要重开）

- 目标：…
- 关键决定：D-01 …
- 非目标：…

## 3. 未决问题与风险

- Q-01 …（影响 / 需要谁拍板）

## 4. 下一步

- 用 `/practice-start` 接手：核对现状 → 复述理解与计划 → 更新 `PROGRESS.md` → 开始实践。
- 过程中：`/practice-log` 记问题与隐藏风险；`/practice-verify` 验证；`PROGRESS.md` 随做随更新。
- 完成后：`/practice-handoff` 决定并交接：需要测试 → 测试 Agent；不需要（纯文档 / 设计）→ 复核 Agent。

## 5. 禁止 / 注意

- 不要重做需求访谈；`REQUEST.md` 是活文档，实践阶段可直接维护，但每次实质修改要写入 §8 变更记录并告知用户；重大范围 / 验收变化、或需要用户拍板的方案取舍，用 `/practice-change-request` 提选项、等批准后再改。
- 遵守工程 `AGENTS.md` 的安全与验证规则。
````

不要整段复制需求正文——用路径 + 编号引用；只保留接手必须知道的约束。

## 对话里输出的可复制提示词

````text
【接手：实践阶段】
项目：<项目名>
工程目录：<绝对路径>
会话目录：<绝对路径>\sandbox\<conv>\

你是实践阶段 Agent。用户已确认需求文档，请接手落地。

第一步：调用 skill 工具加载 practice-start，然后按顺序读：
1. sandbox\<conv>\HANDOFF.md
2. sandbox\<conv>\REQUEST.md（唯一需求来源；实践阶段你是它的维护者之一：可直接改，但要记 §8 变更记录）
3. sandbox\<conv>\PROGRESS.md
4. 工程目录的 AGENTS.md / README.md 与相关 docs/

先向我简短复述你的理解与实施计划，并核对现状；没有阻塞性歧义就开始做，有就列出来问我。
规则：不要重做需求访谈；REQUEST.md 是活文档，直接改可以，但每次实质修改要写入 §8 变更记录并告知我；重大范围 / 验收变化或需要我拍板的方案取舍，用 practice-change-request 提选项、等我批准后再改；边做边更新 PROGRESS.md，遇到问题用 practice-log 记录到 PROBLEMS.md；完成后用 practice-handoff 决定并交接（需要测试→测试 Agent，否则→复核 Agent）。
````

## 注意

- 提示词里不要放密钥、口令、个人敏感信息。
- 交接单里写明“状态只在此刻为真”，接手者要重新核对。
- 建议把路径写成实际存在的绝对路径（含空格要保留）；给下一个 Agent 的提示词用代码块包好，方便整段复制。
