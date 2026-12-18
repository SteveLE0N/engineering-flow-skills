# 工程流程 2.0 本地试点复盘（2026-12-18）

- **状态**：已归档，停止作为日常项目开发流程。
- **归档版本**：`VERSION=2.0.0-local.3`，功能实现完成于 `2acc778` 及后续文档提交；对外发布为实验分支 `v2-experimental`，供研究参考。
- **范围**：实验分支与稳定基线隔离；发布后远端默认 `main` 仍为 `4757caa`（v1，含 21 个流程 skill＋`skill-library-sync`），不把 v2 设为默认。
- **试点项目**：RoboHand16DOFN6（`C:\Users\37914\Desktop\ST Projects\1 SIS\260206 Robotic Hand D16G5SP932\3.Software\RoboHand16DOFN6`）；实验产物仍保留在该项目 `sandbox\_coordination\`、`sandbox\...` 与相关 worktree 中，不随 skill 归档删除。
- **现场信息**：Project Leader 顶层对话、Team Leaders／测试设计等子 Agent 可见；旧实验看板、工作包和阶段产物已落盘。归档前本机为试用已安装 26 个 v2 skill。

## 试了什么

把原本人工逐阶段交接的五阶段 SOP 改造成层级 Agent 团队：

- 顶层 Project Leader 按工作量切内聚工作包并分派 Team Leaders；
- Team Leader 自动调度测试设计、实践、独立测试执行、独立复核、文档整合；
- 片内保留门禁，跨切片／功能尝试流水并行；
- 每工作包独立 Git worktree／分支、共享项目看板、资源租约；
- 后期增加薄上下文／事件驱动约束、可读 Agent 命名，以及 `project-lead-retire`／`project-lead-hire` 受控换届。

## 实际反馈

用户完成一个项目内实测后的结论：**架构有意思，但不如预期好用。**

1. 一个功能会创建较多 Agent 同时工作，管理面比预期复杂。
2. 并行是否真正提升交付效率没有确认；还没有与 v1 对照的墙钟、返工率等量化数据。
3. token 消耗明显增加，投入产出比不理想。
4. 后续项目开发暂不沿用 v2；回到稳定的 v1 角色流程手册（需求、测试、实践、复核），继续使用既有稳定做法。

这是基于本次试点的主观体验与方向决策，不是“多 Agent 一定无效”的普适结论；任务类型、模型、调度纪律和运行时实现都会影响结果。

## 试点中定位到的具体问题（供以后改进 skill 参考）

1. **Project Leader 容易过度参与**：实测中它反复 `wait_agent`、轮询检查进度、亲自通读设计文档并转发；应事件驱动、薄上下文、只收里程碑摘要、只转路径。
2. **上下文隔离有价值，但不能免费获得速度**：独立测试／复核能避免锚定，但每个子 Agent 都需要建上下文、读取资料、并发占名额；小任务收益不足会被协调开销淹没。
3. **命名与可见性影响可管理性**：`td-01`、`team-01` 等内部编号在扁平 UI 列表中难判断归属；改为 `[WP-xx][角色]` description 和 `wp01-team-lead/test-design` 等自描述路径更好。
4. **runtime 并发是树级**：默认每根树 8 个非根驻留后代共享；Team Leader 本身占名额，多个团队与每团队多 worker 互相挤占。历史冷会话可累积并可见，但不能把休眠历史当活跃容量。
5. **一个项目应只有一个 active Project Leader**：每多开一个顶层负责人会有独立 8 名额和新树，但旧树成员不能由新根直接控制；需要排空、交接文件、单一领导权台账与新团队从产物接手。
6. **流程治理本身有成本**：看板、状态、交接、资源锁、角色独立性与审批记录增加开销；对当前工程规模与节奏，这套开销可能大于并行收益。

## 保留的 v2 参考资产

- Git 实验分支 `v2-experimental` 与归档标签（见标签说明）；完整提交历史 `bc3bc8b`→`a3c4a84`→`2acc778` 及复盘／发布说明提交。
- v2 skill：`project-lead`、`team-lead`、`project-lead-retire`、`project-lead-hire`、改写后的 `sop-engineering-flow` 与协作参考／模板；其余角色手册是 v1 内容加 v2 覆盖提示。
- 运行中的真实产物位于上述试点项目 `sandbox\_coordination\`；不要把它们当作 v1 的正式真源。

## 恢复的稳定配置

- 本地仓库分支切回 `main@4757caa`；安装副本恢复 v1（22 个 skill），v2 额外入口不再出现在 DSH 可调用目录。
- DSH desktop profile 恢复：移除实验用的 `subagent` / `agent-team` 覆盖（`maxDepth`、`maxActiveSubagents`、`defaultEnabled` 回到安装默认，不再为 v2 定制）；之后若重新试验再显式配置。
- `EngineeringFlowSkillsSync` 自动任务恢复启用，继续跟随远端 `main`。v1 安装备份保留在 `%USERPROFILE%\.dsh\backups\`。

## 后续若要重新评估

不要直接恢复成默认流程。先明确要解决的是吞吐、上下文压力还是质量独立性；选择可测的单一问题做小范围对照试点，并预先记录 wall-clock、返工／冲突、token 消耗与维护开销。达到约定收益才推广，否则保留为讨论参考。
