---
name: sop-engineering-flow
description: "工程流程 2.0｜层级 Agent 团队 SOP：Project Leader 按工作量切片并分派 Team Leader，Team Leader 调度专业子 Agent，保留需求→测试设计→实践→独立测试→独立复核的门禁，用 worktree 与资源锁支持流水并行。用户开始项目级团队协作、或需要 2.0 角色／产物／合入契约时加载。"
whenToUse: "用户输入 /sop-engineering-flow，或 Project Leader／Team Leader／工作 Agent 需要 2.0 角色边界、协作看板、门禁与产物运行时。"
metadata:
  workflow: sop-engineering-flow
  version: "2.0"
---

# 工程流程 2.0 — 层级 Agent 团队 SOP

> 本文件是共享契约总览；细则见 [references/v2-coordination.md](references/v2-coordination.md) 与[看板模板](references/templates/PROJECT_BOARD.md)、[工作包模板](references/templates/WORK_PACKAGE.md)。阶段方法仍由原 `request-*`／`test-*`／`practice-*`／`review-*` 手册承载；在 2.0 中它们是**专业角色手册**，不再要求用户手工换对话或复制提示词。

## 1. 为什么改、保留什么

旧版把“需求收敛 → 先定测试判据 → 实践 → 独立测试 → 复核”做得严谨，但把人工传话当成默认编排，而且所有切片都串行。2.0 保留五阶段的真实依赖和独立门禁，把人工传递换成层级 Agent 团队；把串行推进改成**片内守门、跨切片／跨功能流水并行**。

- **唯一正式需求源**：相关阶段目录的 `REQUEST.md`（活文档，实质修改记 §8）。
- **进度真源**：`PROGRESS.md`；实践问题：`PROBLEMS.md`；测试计划／判据：`TEST-PLAN.md`；工具台架：`TEST-TOOLING.md`；运行／缺陷：`TEST-LOG.md`；测试结论：`TEST-REPORT.md`；复核：`REVIEW.md`。
- **过程控制面**：项目共享目录 `sandbox\_coordination\` 下的项目看板与工作包文件；它只引用真源，不复制长正文，也不提交到功能分支／`main`。

## 2. 角色层级

```text
用户（范围、优先级、验收、重大风险、跨功能冲突；每次合入 main 的精确 SHA 批准者）
└─ Project Leader（每项目 1 个顶层根 Agent）
   ├─ Team Leader A（功能／工作包 A）
   │  ├─ 测试设计 Agent
   │  ├─ 实践 Agent(s)
   │  ├─ 测试执行 Agent
   │  ├─ 独立复核 Agent
   │  └─ 文档整合 Agent
   └─ Team Leader B …
```

- **Project Leader**：[project-lead](../project-lead/SKILL.md)。盘点需求，根据工作量把大需求按功能拆包、把相关小需求合成包，估算，分配给多个 Team Leader；调度依赖、名额与共享资源；汇总全局问题；管理 `main` 集成队列并执行你批准的合入。
- **Project Leader 任期**：[project-lead-retire](../project-lead-retire/SKILL.md) 由旧在任者冻结新派单、排空旧树、写 `LEADERSHIP_HANDOFF.md` 并标 `retired`；[project-lead-hire](../project-lead-hire/SKILL.md) 在新的顶层会话核验交接并成为下一代唯一 `active`。同一项目任一时刻只有一个 active 负责人；旧树的 Team Leader 不可由新根直接管理，须按产物新建。
- **Team Leader**：[team-lead](../team-lead/SKILL.md)。每个活跃工作包一个，对包交付负责；接手重估，包内再拆 `S-xx`／任务，调度专业子 Agent，组织功能内集成；功能内问题直接问用户，跨功能／全局上报 Project Leader。
- **专业 Agent**：由 Team Leader 以独立、新鲜上下文启动，按角色手册工作并回报。实践、独立测试执行、独立复核必须是不同 Agent；Leader 默认不亲自兼这些角色。
- **用户**：只做人的决策和最终合入批准；无需手工复制提示词、逐阶段开新对话。

Project Leader 和 Team Leader 都是可见的 Agent 对话；专业工作 Agent 是 Team Leader 管理的子 Agent。DSH 原生 Team 中，根和全部后代共享默认 8 个活跃子 Agent 名额（根不占），默认最大委派深度为 1；2.0 要求把深度配置为至少 `2`（Project Leader→Team Leader→工作 Agent），工作 Agent 不再向下委派。名额不足时记录排队，不能假设每个 Team Leader 各有 8 个名额。

## 3. 工作量切片与分派（Project Leader）

1. **盘点**：把用户提的大／小需求、约束、未知整理为候选清单；事实自己查证，方向／验收由用户决定。
2. **粗切工作包**：大需求按端到端可交付的功能模块拆；相关且有共同交付边界的小需求合并为一个内聚工作包。禁止按代码层／目录硬切、按条数平均切，或用它制造第二套需求正文。
3. **估算**：用相对负载点或工作组轮次＋规模画像（主题、验收条数、模块、测试环境、高未知、预计轮次、置信度），不按人日。需求澄清后 Team Leader 必须重估；超出容量约定即回报 Project Leader 重切、排队、调资源或改派；改变范围／验收须用户批准。
4. **容量硬约束**：每个 Team Leader 同时 **1 个活跃工作包**；包内同时进入实现或测试执行的切片最多 **2 个**。团队总数不设固定业务上限，但受运行时 8 名额、硬件／构建等共享资源和用户决策容量约束。
5. **分派**：为工作包建功能分支／worktree／阶段目录，启动一个 Team Leader（DSH 本地 subagent，depth 1；自描述名称如 `wp01-team-lead`，description 以 `[WP-01][Team Leader]` 开头），通过初始任务单交目标、边界、依赖、估算、资源与路径。分配变化由 Project Leader 写看板；Team Leader 只维护自己的 `WORK_PACKAGE.md`。
6. **持续调度**：维护依赖、容量、资源租约、阻塞和待你决策；Team Leader 上报里程碑／风险；Project Leader 更新看板，不重复替它当项目经理。

## 4. 每个 `S-xx` 的质量门

| 顺序 | 谁 | 输入 → 输出（均由团队自动传递） | 退出条件 |
|---|---|---|---|
| 1 需求 | Team Leader（可只读调研） | 用户需求 → `REQUEST.md`、`PROGRESS.md` | 收敛、完备、用户确认；每条生效需求可验收且有验证线索 |
| 2 测试设计 | 独立测试设计 Agent | 需求 → `TEST-PLAN.md`、`TEST-TOOLING.md`、`testbed/` | 判据从需求导出，先于实现；`TR-xx` 获批并记录；工具／台架就绪 |
| 3 实践 | 实践 Agent(s) | 需求＋测试计划 → 代码候选、`PROBLEMS.md`、自测证据 | 实现自测通过、变更本地提交；失败／缺口如实记录 |
| 4 独立测试 | 测试执行 Agent | 候选 SHA＋计划 → `TEST-LOG.md`、BUG、`TEST-REPORT.md`、`evidence/` | 只测不改；结论通过／有条件通过／不通过，证据对应当前 SHA |
| 5 独立复核 | 独立复核 Agent | 全部阶段产物＋实际代码 | 写 `REVIEW.md`：通过／有条件通过／驳回；不改实现、需求、docs |
| 6 文档沉淀 | 文档整合 Agent | 用户同意的复核结论＋文档候选 | 只在自己的功能 worktree 改 docs、形成 docs-only 提交；sandbox 保留 |
| 7 合入 | Project Leader | 最终 SHA、证据、你批准 | 只把批准的精确 SHA 合入 `main`；实际结果入看板／工作包 |

- 门禁不可跳：测试判据不得等实现完按代码反推；自测不能替代独立测试；独立测试执行者与复核者不能由同一 Agent 兼任；复核者只读，不能自己改实现或 docs。
- 流水可并行：A 片实践／测试时，B 片可需求澄清／测试设计；不同工作包可各自推进。同片内保持上表顺序。
- 修复循环：测试不通过或复核驳回，由 Team Leader 派原实践角色修复，独立测试／复核重验；证据与问题号不回退、不删历史。功能内小修不重问用户；改范围／验收或重大风险回用户。

## 5. 分支、工作区与合入

- `main` 是可信基线，由 Project Leader 管理；每个工作包一条 `feat/WP-xx-<slug>` 功能分支和隔离 worktree。Team Leader 对功能分支负责。
- 只有确有并行写入价值的独立 `S-xx` 才从功能分支开短期 `slice/WP-xx/S-yy-<slug>` worktree；完成后先合回功能分支。写入范围重叠或依赖未完成就串行。不得多个功能共改一个工作树。
- 同一时刻每 Team Leader 最多 2 个实现／测试执行切片；每条写入声明范围，构建／硬件／共享 docs 需资源锁。硬件台架经 Project Leader 登记租约后独占。
- 最终候选必须是已实际验证的精确 SHA：先对齐最新 `main`、解决冲突并重测受影响范围、复核最终增量；Project Leader 把 SHA、差异、测试与复核结论、风险、文档变更交你批准。
- **批准仅对该 SHA 有效**。批准后候选变了或 `main` 变化导致需新整合，则失效重来。批准后 Project Leader 才可 `main` fast-forward／受控合并；不强推、不 `reset --hard`、不改写历史、不夹带提交。
- Team Leader、工作 Agent 不合入 `main`、不推送远端（除用户明确指示）；`docs/` 仅在用户同意复核结论后由文档整合角色在自己的功能分支修改。

## 6. 产物目录与真源边界

```text
<root>\
  sandbox\_coordination\           # 仅过程控制面，不提交、不进功能分支
    PROJECT_BOARD.md               # Project Leader 独占写
    work-packages\WP-xx.md         # 对应 Team Leader 写
    requests\ approvals\ locks\    # Project Leader 写
  sandbox\<日期>-WP-xx-<slug>\     # 工作包阶段产物（需求／测试／证据／复核）
  sandbox\...\work-packages\...    # 由各 Owner 记录，不复制阶段正文
```

阶段产物目录可由 Team Leader 指定并在工作包文件登记；旧手册里的“当前目录下 `sandbox/<会话>/`”在 2.0 以 Team Leader 给出的绝对路径为准。工具代码／脚本改动只在隔离 worktree 分支；过程文档留在共享 sandbox，不随产品分支合并。正式产物文件名／编号沿用：`G-` 目标、`R-` 需求、`C-` 约束、`D-` 决策、`Q-` 未决、`P-` 实践问题、`TR-` 可测试性需求、`TC-` 用例、`BUG-` 缺陷、`WP-` 工作包、`S-` 切片（引用用 `WP-xx/S-yy`）；编号不复用。

## 7. 交流、审批与持久化

- 功能内范围／验收／风险：对应 Team Leader 在自己的可见对话直接、批量向用户请示，带选项、代价、推荐，记入工作包；跨功能接口、全局优先级、共享资源冲突、最终合入审批由 Project Leader 汇总，不重复轰炸用户。
- 用户只批准自己权限内事项：范围、优先级、验收、重大风险、跨功能冲突、每次 main 合并精确 SHA。Leader 可以自行处理可逆技术选择、任务分派和流程调度，不能替用户扩缩范围或代批合入。
- 看板只由 Project Leader 写，工作包只由其 Team Leader 写；其他成员通过 `send_message` 报告。DSH 的 `team_task_*` 仅可作运行时任务镜像，不能替代文件看板和阶段产物；其 `write_scopes` 只是提示，实际锁由契约和 Git 隔离保证。
- 任何角色压缩／恢复上下文后先重读自己的角色 skill、看板、工作包与阶段产物；未验证就写“未验证”，缺证据不能升档，不编造完成。
- **领导权台账** `LEADERSHIP.md`：同一项目只有一个 `active` Project Leader。进入 `retiring` 表示停止新派单／新合入并排空；写完整交接书后才可 `retired` 只读；新顶层会话只有通过 `/project-lead-hire` 才可由 `retired` 转下一代 `active`，普通 `/project-lead` 新会话不得抢写。

## 8. 旧版角色手册在 2.0 的使用

`request-dig`／`request-explain`／`request-to-spec`、`test-prepare`、`practice-start`／`practice-log`／`practice-change-request`／`practice-verify`、`test-start`／`test-on-target`／`test-regression`／`test-robustness`／`test-log`／`test-report`、`review-brief`／`review-submit`／`review-to-docs` 继续作为专业方法手册。v2 中：

1. 只有被 Team Leader 指派的专业 Agent 或 Team Leader 自己按任务单加载，不要求用户输入那些斜杠命令。
2. 手册中的“汇报给用户”若属功能内决策，先报 Team Leader；由它直接问你或上报 Project Leader。工作 Agent 不直接改项目优先级。
3. 手册中的“新对话／复制提示词 handoff”由 Team Leader 的自动子 Agent 调度取代；旧 `request-handoff`、`practice-handoff`、`test-handoff` 只保留报告／模板参考，不用于人工传棒。
4. 旧手册说“不主动 commit／push”在 v2 由任务单明确：可在自己 slice／功能 worktree 本地 commit 候选，不得 push、不得合入 main、不得越过写范围；只读复核者仍只写 `REVIEW.md` 及复核证据。

`skill-library-sync` 仍是 skill 库维护工具，不属于工程交付阶段。v2 为本地实验分支时不要把它推到远端或让旧 `main` 自动更新覆盖本机试用副本。
