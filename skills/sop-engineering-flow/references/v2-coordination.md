# 工程流程 2.0 — 协作、状态与锁契约

本文件是 [sop-engineering-flow](../SKILL.md) 的共享契约，Project Leader、Team Leader 和各专业 Agent 都必须遵守。它只规定协作控制面；`REQUEST.md`、`TEST-PLAN.md`、`TEST-REPORT.md`、`REVIEW.md` 等阶段产物仍是各自领域的唯一真源。

## 1. 三层职责与上下文

| 角色 | 上下文 | 负责 | 不负责 |
|---|---|---|---|
| 用户 | 人 | 范围、优先级、验收口径、重大风险、跨功能冲突；**每次合入 `main` 批准最终精确 SHA** | 手工复制 handoff、逐阶段换对话 |
| Project Leader | 每项目 1 个顶层根 Agent | 需求盘点、粗切工作包、估算、分配 Team Leader、依赖／容量调度、共享资源与 `main` 集成队列、向你汇总全局问题、最终合入 | 亲自写产品代码、替 Team Leader 做全部细节、替独立测试／复核签字 |
| Team Leader | 每个活跃工作包 1 个；Project Leader 的直接子 Agent，对用户可见 | 本功能／工作包全生命周期；需求澄清、包内拆 `S-xx`、派发专业子 Agent、功能内集成、重估负载、功能内问题直接问用户、向 Project Leader 报告 | 改其他工作包、直接合入 `main`、push 远端、自己代替独立测试或复核 |
| 工作 Agent | Team Leader 的子 Agent（depth 2），不继续委派 | 按角色手册完成被分配的一项专业工作 | 自扩范围、手工转交下一阶段、越过 Team Leader 改优先级 |

DSH 内置 Team 的一棵树 = 一个根及全部后代。当前运行时默认容量 `maxActiveSubagents=8` 包含所有活跃／驻留 Team Leader 与工作 Agent，根不占名额；`maxDepth=2` 允许根→Team Leader→工作 Agent，工作 Agent 不允许再嵌套。名额是运行时硬约束，具体值以 Project Leader 读取到的实时容量为准。

## 2. 路径

- `<root>`：工程根目录，即用户的工程文件夹，不用上层多工程共用 Git 根替代。
- 共享协调目录：`<root>\sandbox\_coordination\`，**不进功能分支、不提交到 main、不能作为正式需求／测试真源**。没有时由 Project Leader 从本 skill 目录的 `references/templates/` 初始化。
- 阶段产物：`<root>\sandbox\<YYYY-MM-DD>-<WP或S标识>-<slug>\`。Team Leader 分派时给专业 Agent 明确绝对路径；旧手册中的“找 sandbox／用户调用”在 v2 中由 Team Leader 给出的路径和任务为准。
- 功能分支：每个工作包一条 `feat/WP-xx-<slug>`；其 worktree 放在项目外的兄弟目录，例如 `<root父目录>\<工程名>-worktrees\WP-xx-<slug>`，绝对路径写入工作包。
- 并行写入的 `S-xx` 才从功能分支开短期 `slice/WP-xx/S-xx-<slug>` 分支及 worktree；顺序切片可直接在同一功能 worktree 推进。绝不在 `main` 工作树直接改产品文件。

模板：[PROJECT_BOARD.md](templates/PROJECT_BOARD.md)、[WORK_PACKAGE.md](templates/WORK_PACKAGE.md)。

## 3. 写入所有权

- `PROJECT_BOARD.md`：只由 Project Leader 写。
- `work-packages/WP-xx.md`：由负责该包的 Team Leader 写；其他角色只读或向 Team Leader 报告。
- `requests/`、`approvals/`、`locks/`：Project Leader 写。Team Leader 通过 `send_message` 向根（`lead`）申请／报告；也可用 DSH 共享 Team 任务板做运行时待办镜像，但**文件看板与阶段产物是持久真源**，Team 任务板不替代它们。
- 专业 Agent 只写 Team Leader 指定的阶段产物／自己的隔离 worktree，并在完成消息里报告结果；不直接写项目看板。

## 4. 工作包与负载

- **工作包（`WP-xx`）**：Project Leader 粗切的一个内聚、可独立交付验收的单元，分配给一个 Team Leader。大需求按功能模块拆成多个包；相关、边界清楚的小需求可以合进一个包。
- **切片（`WP-xx/S-yy`）**：Team Leader 在包内按交付行为／实现批次继续拆的执行单元，有明确关联需求、写入范围与依赖。
- **估算**：用相对负载点或工作组轮次＋规模画像（功能主题、验收条数、模块数、测试环境、高未知、预计轮次）；不得把人日当承诺。记下估算区间、置信度，需求澄清后重估。
- **硬 WIP**：每个 Team Leader 同时只有 **1 个**活跃工作包；该包内同时进入实现或测试执行的切片最多 **2 个**。需求调研、测试设计可提前但不占“写入切片”名额。其他包在 Project Leader 队列等待。团队数量不预设业务上限，但受运行时总名额与共享资源约束。

## 5. 状态词

- 工作包 `state`：`planned`（已规划未分配完）→ `queued`（已分配等容量／依赖）→ `active`（需求／设计／实践／测试／复核中）→ `awaiting_approval`（最终候选待用户批准）→ `merging` → `done`；另有 `blocked`、`waiting_user`、`waiting_resource`、`cancelled`。
- 切片 `state`：`planned` → `ready_for_practice`（需求与测试设计就绪）→ `practicing` → `self_test_passed` → `testing` → `fixing` → `reviewing` → `docs_integration` → `ready_for_merge` → `merged`；另有 `blocked`、`cancelled`。Team Leader 必须在工作包文件记录每条切片的当前状态、候选 SHA、证据路径、阻塞原因与下一步。

## 6. 专业角色与门禁

| 职能 | 子 Agent 名称示例 | 加载的旧版手册 | 核心产出与约束 |
|---|---|---|---|
| 需求澄清 | Team Leader 亲自做，必要时只读调研子 Agent | `request-dig`、`request-explain`、`request-to-spec` | 需求先收敛并让用户确认；范围／验收修改走用户。旧 `request-handoff` 的人工提示词流程不使用。 |
| 测试设计 | `td-*` | `test-prepare` | 实践前只从需求定判据、用例、工具、台架；`TR-xx` 须用户批准；不审判最终实现。 |
| 实践 | `dev-*` | `practice-start`、`practice-log`、`practice-change-request`、`practice-verify` | 实现与自测，写代码／日志／自测证据；不得给自己签独立测试通过。 |
| 测试执行 | `test-*` | `test-start`、`test-on-target`、`test-regression`、`test-robustness`、`test-log`、`test-report` | 在指定候选 SHA 上独立执行，只测不改产品，写运行记录／BUG／报告／原始证据；失败回实践，不以自测或文档替代。 |
| 独立复核 | `reviewer-*` | `review-brief`（可选）、`review-submit` | 只读审计需求完备性、证据可信度、需求→实现→验证闭环，写 `REVIEW.md` 与文档候选；不改实现／需求／docs，不代替测试取证，不合并。 |
| 文档整合 | `docs-*` | `review-to-docs` | 仅在用户同意复核结论后，按已确认范围把沉淀写入自己的功能 worktree，形成 docs-only 提交；不直接改 `main`。 |
| 过程日志 | 对应实践／测试 Agent | `practice-log`、`test-log` | 由发生该工作的专业 Agent 写，不另设“全权修改者”。 |

旧 `practice-handoff`、`test-handoff`、`request-handoff` 的**人工复制提示词／换新对话**职责由 Team Leader 自动调度取代；其模板可作为报告格式参考，不能要求用户手工转交。旧手册中“用户调用”“不主动 commit”等规则在 v2 的显式分工与隔离 worktree 下，以本契约和 Team Leader 的任务单为准：专业 Agent 可在自己的分支本地 commit，但不得 push、不得切到 main、不得改其他 worktree。

**强制三方独立**：实践 Agent ≠ 测试执行 Agent ≠ 复核 Agent。Team Leader、Project Leader 不默认兼任何一方。测试执行与复核不得由同一角色完成。独立测试执行者不得修改产品；复核只读。测试设计者只设计方案与工具，不替实践实现。

## 7. 每个 `S-xx` 的门禁与流水

1. **需求**：Team Leader 对用户做需求挖掘 → 复述确认 → 写需求文档与进度。关联 `R-xx` 每条有可判定验收与验证线索。
2. **测试设计**：测试设计 Agent 在实践前交付测试计划／工具就绪；实践不得用新实现反推判据。
3. **实践自测**：实践 Agent 在隔离分支完成后提交候选并自测，记录变更与证据。
4. **独立测试**：Team Leader 集成可测候选并锁定 SHA，独立测试执行者按计划出结论、BUG 与证据。
5. **独立复核**：测试结论通过／有条件通过且用户接受后，独立复核者审计；不通过／驳回按缺口回实践或需求阶段。
6. **文档与最终候选**：用户同意复核结论后，文档整合者只改本功能 docs；复核者确认 docs-only 增量与最终 SHA，最终候选冻结。
7. **批准与合入**：Project Leader 将最终 SHA、基线、摘要、测试／复核、风险、文档变化交用户明确批准；批准后只允许合入那个 SHA 到 `main`。

不同 `S-xx`／不同工作包可以处于不同阶段形成流水；同一片内顺序门禁不跳过。依赖未完成的分片可先做需求／测试设计，进入实践前必须核对前置产物与接口。

## 8. 并行写入、资源租约与共享瓶颈

- 同一 `WP` 最多 2 个实现／测试执行的活跃切片；仅当 `write_scopes` 不相交且无未完成硬依赖时才同时写入。文件范围重叠或范围不清就串行，或由 Project Leader 重切。
- 每个实现切片优先使用自己的短期 worktree；构建输出尽量放该 worktree 的独立目录。共享构建目录若无法隔离，必须列为独占资源 `build:<name>`。
- Team Leader 在需要硬件或独占资源前向 Project Leader 申请；Project Leader 在 `PROJECT_BOARD.md` 资源租约表登记后才生效。租约写清资源 ID、持有团队／切片、用途、开始／到期／释放。烧录、在板测试、长稳必须独占 `dut:<id>`／`bench:<id>` 等资源；测试结束归还并恢复安全状态。
- 共享 `docs/` 与配置改动经写范围预约；最终 main 合入由 Project Leader 串行队列。不得同时合入两个候选。
- 用户决策时间也是共享瓶颈：功能内问题由 Team Leader 直接、批量地用带推荐选项的卡片问；跨功能／全局问题由 Project Leader 汇总。阻塞问题立即问，非阻塞项集中到检查点。

## 9. 最终 SHA 与批准

- Team Leader 先让自己的功能分支包含当前 `main` 的必要变更（经 Project Leader 授予集成窗口），消除冲突并形成最终候选 SHA；冲突解决若改产品代码，交实践角色并按影响范围重跑独立测试，复核最终增量。
- Project Leader 在单一 main 集成队列中确认：最新 `main` 仍是候选基线、测试与复核证据对应当前候选、无未关闭阻断、文档增量已核对，然后向用户出示精确 SHA 请求批准。
- 批准绑定该 SHA。若批准后候选 SHA 变了或 `main` 前进导致需要新整合，原批准作废，重新验证并再次请求。不得强推、`reset --hard`、绕过保护或夹带 commits。
- 用户批准后 Project Leader 才可在 `main` 工作树执行快进／受控合并到该 SHA；若失败，停止并报告，不改写历史。合入后记录实际 `main` SHA。

## 10. 失联、重估与恢复

- Project Leader／Team Leader 在上下文压缩或恢复后先重读自己的 skill、`PROJECT_BOARD.md`、对应 `WORK_PACKAGE.md` 与阶段产物；不以记忆代替落盘事实。
- Team Leader 发现超载、阻塞或需跨功能协调，发送清晰报告给 Project Leader 并更新工作包状态。任何角色不得用“先做完再说”绕过容量、独立性或审批门。
- 子 Agent 配额满时不忙等循环；记录 `waiting_resource`，待现有子 Agent 释放名额或由 Project Leader 安排下一轮。Team Leader 可复用独立测试执行者做同一候选的复测，但新正式复核应指定未参与实现／测试的复核者。

## 11. Project Leader 领导权与换届

- 同一项目、同一协调域任一时刻只允许 **1 个 `active` Project Leader**。`sandbox\_coordination\LEADERSHIP.md` 记录当前世代、状态、更新时间、交接书路径；只有它指定的现任可写 `PROJECT_BOARD.md`、派 Team Leader、写批准并合入 main。
- **计划内交接优先于上下文耗尽救火**：Project Leader 平时薄上下文、全量状态落盘；在自然里程碑（工作包交付／批次合并／新阶段前）可主动换届。不要在实践改到一半、测试执行或未决合入中间退休。
- **旧负责人 `/project-lead-retire`**（见 [project-lead-retire](../../project-lead-retire/SKILL.md)）：在旧顶层对话加载；先把 `LEADERSHIP.md` 改 `retiring`（禁止新派单、新测试、合入），通知旧 Team 排空到安全原子步骤并落盘；只读核对 main、候选 SHA、worktree、租约；写 `LEADERSHIP_HANDOFF.md`（模板在 `references/templates/`）；归档旧台账并把状态改 `retired`。如果旧树仍在写、交接不全或不能安全冻结，保持 `retiring` 并如实报告，不能假退休。退休后旧负责人只读，不再写看板／工作包／产品。
- **新负责人 `/project-lead-hire`**（见 [project-lead-hire](../../project-lead-hire/SKILL.md)）：由用户在同一项目根**新开的顶层对话**加载；确认 `LEADERSHIP.md` 为 `retired` 且有完整交接书，独立用 Git／文件核对基线、候选 SHA、产物和旧树是否停稳。发现阻断差异不激活、不派单。核验通过后把旧台账／交接书复制归档到 `leadership\generation-NN\`，写新 `LEADERSHIP.md` 为 `generation: NN+1`、`status: active`，才可恢复调度。
- **DSH 树边界**：新顶层会话是新的根树，旧 Team Leader／工作 Agent 属于旧根树，不能由新根用 `send_message` 等工具直接管理，也不会自动加入新 Team。旧会话保留为只读历史与证据。新负责人需在确认旧写入停止后，在自己的新树里用自描述名称启动新 Team Leader，并提供交接书、WP 与阶段产物路径；新 TL 从产物接手，不假定继承旧对话记忆。
- `/project-lead` 用于新项目或同一在任会话恢复；若另一个新顶层会话看到 active／retiring，必须拒绝接管。已有 retired 标记则引导使用 `/project-lead-hire`。旧实验看板没有 `LEADERSHIP.md` 时，在没有用户明确授权或旧负责人未停的情况下不得自行当第二负责人。
