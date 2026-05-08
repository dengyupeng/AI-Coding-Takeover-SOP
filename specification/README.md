# Specification

这个目录用于沉淀 AI agent 项目的统一规范。它结合两类实践：

- `claude-quickstarts-main`：Claude API、RAG、browser/computer use、autonomous coding 等实现参考。
- `agent-skills-main`：spec -> plan -> build -> test -> review -> ship 的工程流程规范。

## 使用方式

开始任何非 trivial 改动前，先建立或更新对应规格：

1. 使用 `SPEC_TEMPLATE.md` 写清楚目标、范围、验收标准和边界。
2. 使用 `PLAN_TEMPLATE.md` 拆成可验证的小任务。
3. 编码时按 `ENGINEERING_RULES.md` 执行：小步实现、测试验证、审查后交付。

## 文件说明

- `ENGINEERING_RULES.md`：统一工程规则，约束 agent 和人工开发行为。
- `AGENT_CONTINUITY.md`：中途接手、模型切换、session 失忆的恢复规范。
- `PROJECT_DOCS_SYSTEM.md`：项目级 `docs/` 文档体系规范。
- `CONTEXT_RETRIEVAL.md`：上下文分层检索、渐进式披露和长期记忆边界规范。
- `TAKEOVER_PACK.md`：生成式接管包规范，定义最小读取顺序、摘要边界和输出文件。
- `WORKSPACE_CONFIG.md`：工作区级机器配置规范，定义工作区模式、Git profiles 和仓库清单。
- `WORKSPACE_INITIALIZATION.md`：工作区层初始化规范，明确什么时候需要工作区级文档，以及未来工作区初始化脚本应创建哪些文件。
- `MULTI_PROJECT_WORKSPACE.md`：多项目工作区和前后端分仓系统接管规范。
- `GIT_PROJECT_SETUP.md`：项目 Git 初始化、配置、提交和远程规则。
- `HANDOFF_PATTERNS.md`：标准任务交接、QA 打回、升级、阶段门禁和事故交接模式。
- `PERMISSIONS_AND_SAFETY.md`：权限边界、安全检查、验收门禁、人工介入和环境隔离规则。
- `LONG_RUNNING_AGENT.md`：长时间运行 AI 开发系统规范。
- `Ai-Coding-Sop.md`：通用 AI 编码协作 SOP 原始文档（历史参考）。现行规范已分发到各专项文件。如与专项规范冲突，以专项规范为准。
- `CHANGE_IMPACT_ANALYSIS.md`：变更影响分析规范，定义修改核心逻辑前必须执行的静态分析流程。
- `tasks.schema.json`：`tasks.json` 的 JSON Schema 校验规则（draft-07）。
- `PROJECT_AGENTS_TEMPLATE.md`：可复制到项目根目录的项目级 `AGENTS.md` 模板。
- `SUBAGENT_TEMPLATE.md`：可复用子代理模板。
- `WORKSPACE_PROJECT_MAP_TEMPLATE.md`：工作区项目地图模板。
- `SYSTEM_RELATION_TEMPLATE.md`：前后端分仓或多仓系统关系模板。
- `SPEC_TEMPLATE.md`：需求规格模板，用于新项目、新功能或较大改动。
- `PLAN_TEMPLATE.md`：任务拆分模板，用于把规格转成可执行任务。
- `TASKS_TEMPLATE.json`：可持久化任务列表模板。
- `PROGRESS_TEMPLATE.md`：跨会话进度日志模板。
- `HANDOFF_TEMPLATE.md`：模型/工具切换或 session 恢复用的交接模板。
- `WORK_REPORT_TEMPLATE.md`：面向人的工作事项汇报表模板。
- `REVIEW_CHECKLIST.md`：代码审查和上线前检查清单。
- `SOURCE_DOCS_ANALYSIS.md`：源文档分析规范，定义分析规则、存放位置、摘要格式和两阶段确认协议。
- `COMMAND_ALLOWLIST_TEMPLATE.md`：命令 allowlist 模板。

## 默认生命周期

```text
SPEC -> PLAN -> BUILD -> TEST -> REVIEW -> SHIP
```

每一步都必须有可验证证据。不能用“看起来可以”替代测试、构建、日志、截图或人工确认。
