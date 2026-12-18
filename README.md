# engineering-flow-skills v2 (experimental)

> **实验归档分支**：本分支为 `v2-experimental`，基于稳定版 `main@4757caa`，保留工程流程 2.0 的设计、skill 与一次真实项目试点后的复盘。它**不是默认分支，不推荐直接用于日常交付**。远端 `main` 仍是稳定版 1.x；只有明确研究或重新验证这套思路时再切换到本分支。请看试验结果与成本记录：[`docs/experiments/2026-12-18-v2-local-trial.md`](docs/experiments/2026-12-18-v2-local-trial.md)。

1.x 是一套给 **DeepSeek Harness（DSH）** 的单工作组流程：需求 → 测试准备 → 实践 → 测试执行 → 复核。它质量门完整，但需要用户人工复制 handoff、逐阶段换对话，跨功能／跨切片几乎全部串行。

2.0 保留五阶段的专业方法与真实门禁，把编排改成**层级 Agent 团队 + 自动调度 + 隔离 worktree + 共享看板 + 用户按精确 SHA 批准合入**。

## 2.0 角色

```text
用户
└─ Project Leader（每项目 1 个，顶层可见根 Agent）
   ├─ Team Leader A（每个活跃工作包 1 个，可见子 Agent）
   │  ├─ 测试设计 Agent
   │  ├─ 实践 Agent(s)
   │  ├─ 测试执行 Agent
   │  ├─ 独立复核 Agent
   │  └─ 文档整合 Agent
   └─ Team Leader B …
```

- **用户**：决定范围、优先级、验收口径、重大风险、跨功能冲突；**每次合入 `main` 必须明确批准最终候选的完整 SHA**。
- **Project Leader**：把用户的大／小需求按工作量切成内聚工作包（大需求按功能模块拆，小需求相关者可合并），估算负载、分派多个 Team Leader、管理依赖／容量／共享资源／`main` 集成队列，汇总全局问题并执行获批合入。
- **Team Leader**：向 Project Leader 负责，接手重估；包内继续拆 `S-xx`，自动派发专业子 Agent，组织功能内集成，向用户直接问功能内问题，向 Project Leader 上报超载／跨功能冲突。
- **专业 Agent**：只做自己的专业工作，不由用户手工传棒。实践、独立测试执行、独立复核必须是不同 Agent；复核只读；Leader 默认不兼这些角色。

硬约束：每个 Team Leader 同时 **1 个活跃工作包**，包内最多 **2 个实现／测试执行切片**；团队数量不预设固定业务上限，由依赖、运行时名额和共享资源调度。不要把点估算当人天承诺。

**子 Agent 命名（2.0.0-local.2 起）**：Team Leader 用 `wp01-team-lead`；其工作人员用 `test-design`、`practice`、`test-exec`、`reviewer`、`docs`，完整路径自动是 `wp01-team-lead/test-design`。`description` 统一 `[WP-xx][角色] 动作／对象`，让 UI 直接显示角色。`project-lead` 按事件驱动工作：不轮询等待、不通读长文、只转路径与摘要；所有业务状态以看板／工作包为准，UI 时长不等于状态。

## 从 v1 到 v2 的关键变化

| 1.x | 2.0 |
|---|---|
| 用户手工复制 HANDOFF 提示词、每阶段换新对话 | 主对话只有 Project Leader；Team Leader 与专业 Agent 由系统自动委派、通知和回传 |
| 每片独立走完整串行链 | 片内门禁保留，不同 `S-xx`／不同工作包流水并行 |
| 一个共享工作区 | 每工作包隔离功能分支＋worktree；有并行价值的切片才开短期子分支 |
| 需求规模门只有单工作组视角 | Project Leader 做项目级粗切、估算、打包、负载均衡；Team Leader 二次细化并上报超载 |
| 复核后直接改 docs | 独立复核只给文档候选；用户同意后文档整合 Agent 只在功能 worktree 落 docs-only 提交 |
| 无明确 main 合并角色 | Project Leader 管集成队列；用户批准最终精确 SHA 后才可合入 |
| 同一个 Project Leader 长期承载直到上下文耗尽 | 单一 active 负责人＋持久台账；可在里程碑边界由旧负责人写 `LEADERSHIP_HANDOFF.md` 退休，新顶层会话核验后接任（2.0.0-local.3） |

## 新增顶层入口

- [`project-lead`](skills/project-lead/SKILL.md)：在项目根打开的新对话输入 `/project-lead`，把一批项目需求交给它。它是每项目唯一顶层负责人，分解工作包、启动 Team Leader 并管理全局。
- [`project-lead-retire`](skills/project-lead-retire/SKILL.md)：在**旧 Project Leader 对话**输入 `/project-lead-retire`。先冻结为 `retiring`、停止新派单并排空／写明旧 Team 树，核对 main 与候选，写 `LEADERSHIP_HANDOFF.md` 后标 `retired` 只读。
- [`project-lead-hire`](skills/project-lead-hire/SKILL.md)：在**同项目新开顶层对话**输入 `/project-lead-hire`。只有上一代 `retired` 且有完整交接书才可核验并成为下一代唯一 `active`；旧 Team 成员仍属旧根树，不可直接消息管理，新负责人按产物在自己的树中重建 Team Leader。
- [`team-lead`](skills/team-lead/SKILL.md)：通常由 Project Leader 作为 depth 1 子 Agent 启动；也可加载来了解职责。它负责一个工作包，自动调度其专业子 Agent。
- [`sop-engineering-flow`](skills/sop-engineering-flow/SKILL.md)：2.0 共享契约总览；细则见 [`v2-coordination.md`](skills/sop-engineering-flow/references/v2-coordination.md) 与模板。

原 `request-*`／`test-*`／`practice-*`／`review-*` 保留为**专业角色手册**；v2 中不再由用户逐条输入，由 Team Leader 按任务单让对应 Agent 加载。旧 `*-handoff` 人工复制流程已由 Team Leader 自动调度取代，只留报告模板参考。每个旧手册开头有 v2 角色覆盖说明。

## 必须满足的 DSH 运行时

在 **插件 → 子智能体**（Host `subagent` 设置）中：

- `maxDepth = 2`：根 Project Leader → depth 1 Team Leader → depth 2 工作 Agent；工作 Agent 不能再嵌套；
- `maxActiveSubagents` 默认 `8`：这是一棵 subagent 树（根不占）全部活跃／启动中／空闲驻留后代的共享名额，不是每个 Agent 或每个 Team Leader 各有 8 个。试点暂用 8；容量不足时由 Project Leader 排队或在用户决定后调高。
- DSH 的 Team 模式在根会话开启（默认可配置为开启），Team 的持久化共享任务板属于同一棵树；文件看板和阶段产物仍是持久真源。

本机 `~/.dsh/profiles/desktop/cordis.patch.yml` 已为本地试点设置 `maxDepth: 2`、`maxActiveSubagents: 8`、Team 默认开启。修改后新委派生效；实际嵌套委派已做探针验证。

## 目录与真源

```text
<工程根>/
  sandbox/_coordination/             # 项目级共享过程控制面：不随功能分支提交
    PROJECT_BOARD.md                 # Project Leader 独占写
    work-packages/WP-xx.md           # 对应 Team Leader 写
    requests/ approvals/ locks/      # Project Leader
    LEADERSHIP.md                    # 当前世代唯一 active 负责人；retiring/retired 状态
    LEADERSHIP_HANDOFF.md            # 上一代退休时写的交接书
    leadership/generation-NN/        # 历届已退休台账与交接归档
  sandbox/<date>-WP-xx-<slug>/       # 阶段产物：REQUEST/TEST-PLAN/证据/REVIEW 等
  <产品代码由各功能 worktree 管理>
```

- 正式需求、测试计划、测试记录、测试报告、复核仍分别是 `REQUEST.md`、`TEST-PLAN.md`、`TEST-LOG.md`、`TEST-REPORT.md`、`REVIEW.md` 唯一真源；看板只存索引、状态、估算、依赖、资源租约与批准记录。
- 每个功能分支 `feat/WP-xx-<slug>` 由其 Team Leader 负责，worktree 在工程根外兄弟目录；并行写入的独立切片用短期 `slice/WP-xx/S-yy-<slug>` 分支／worktree，完成后先合回功能分支。
- 共享代码、构建目录、硬件板卡／烧录器／台架、共享 docs 与用户决策用看板登记／资源租约协调；硬件独占。任何角色不 `reset --hard`、不重写历史、不擅自 push。
- 最终候选冻结为精确 SHA，独立测试／复核与用户批准都针对它；合入前若 SHA 变化或 `main` 前进产生新整合，批准失效重来。只有 Project Leader 能合入 `main`，且只执行用户已明确批准的提交。
- 换届不是简单清空上下文：旧负责人写交接、排空旧树并标 `retired`；新顶层会话是新根／新名额池，不能直接控制旧 Team，须核验交接后用新 Team Leader 从产物接手。任何时刻同一项目只有一个 `active` Project Leader。

## 历史记录：当时的本机本地试用方式

```powershell
# 仅在隔离研究环境或重新试点时使用；先备份当前已安装的稳定版 skill
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\engineering-flow-skills\install-skills.ps1"
```

v2 试用期间旧 `EngineeringFlowSkillsSync` 任务暂停，避免它按 v1 的 `main` 自动覆盖。试点结束后，本机已切回 `main`（4757caa）、恢复 v1 的 22 个 skill、撤销实验用 DSH 配置并恢复自动任务；本分支仅归档供研究参考。

## 当前包含的 skill

- **编排**：`project-lead`、`project-lead-retire`、`project-lead-hire`、`team-lead`、`sop-engineering-flow`
- **需求**：`request-dig`、`request-explain`、`request-to-spec`（`request-handoff` 保留模板）
- **测试设计**：`test-prepare`
- **实践**：`practice-start`、`practice-log`、`practice-change-request`、`practice-verify`（`practice-handoff` 保留模板）
- **独立测试执行**：`test-start`、`test-on-target`、`test-regression`、`test-robustness`、`test-log`、`test-report`（`test-handoff` 保留模板）
- **独立复核与沉淀**：`review-brief`、`review-submit`、`review-to-docs`
- **库维护**：`skill-library-sync`（本地实验期间不要用它把 main 的 v1 自动覆盖 v2）

> 本仓库只包含 Markdown 指令与 PowerShell 工具脚本，不含密钥或隐私数据。2.0 为本地实验版本，阶段产物与命名仍可在真实试点后迭代。
