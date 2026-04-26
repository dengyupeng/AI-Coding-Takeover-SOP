# 文件说明索引

这份文档说明 `AI-Coding-Takeover-SOP` 中每个文件和目录的用途。

如果你第一次打开这个包，先看本文件可以快速知道每个文件该什么时候用。

## 顶层文件

| 文件 | 作用 | 什么时候看 | 什么时候更新 |
| --- | --- | --- | --- |
| `README.zh-CN.md` | 中文快速入口。说明这个包是什么、怎么快速开始。 | 第一次使用、给人介绍这个包时。 | 快速开始方式、目录结构、核心说明变化时。 |
| `README.md` | 英文快速入口。 | 需要英文说明或给英文工具/团队阅读时。 | 与中文 README 的核心入口同步。 |
| `QUICK_START.zh-CN.md` | 中文快速开始指南。5 分钟上手，从 0 到可接管的完整路径。 | 第一次使用，想最快跑通时。 | 快速开始流程变化时。 |
| `QUICK_START.md` | 英文快速开始指南。 | 英文环境下首次使用时。 | 与中文版同步。 |
| `QUICK_REFERENCE.zh-CN.md` | 中文一页速查。集中放最高频初始化命令、接管检查命令、五类提示词和失败默认处理。 | 想快速复制命令或提示词时。 | 高频入口、常用提示词、失败默认流程变化时。 |
| `INTRO.zh-CN.md` | 中文完整介绍。说明背景、解决的问题、核心思想、适用场景。 | 想理解这套 SOP 为什么存在时。 | 包定位、核心思想、适用场景变化时。 |
| `INTRO.md` | 英文完整介绍。与中文版保持同步。 | 需要英文介绍或给英文工具/团队阅读时。 | 包定位、核心思想、适用场景变化时。 |
| `USAGE.zh-CN.md` | 中文使用手册。说明怎么初始化项目、第一次怎么执行、日常怎么使用。 | 准备实际使用这个包时。 | 使用流程、命令、提示词变化时。 |
| `USAGE.md` | 英文使用手册。 | 需要英文使用说明时。 | 与中文使用手册保持核心流程一致。 |
| `PLAYBOOK.zh-CN.md` | 中文场景化操作手册。按"新项目、旧项目、开始任务、完成任务、模型切换"等场景给流程。所有提示词以 `PROMPTS.zh-CN.md` 为准。 | 不知道当前场景该怎么执行时。 | 新增场景、流程优化、提示词优化时。 |
| `PLAYBOOK.md` | 英文场景化操作手册。与中文版保持同步。所有提示词以 `PROMPTS.md` 为准。 | 需要英文场景手册时。 | 与中文 Playbook 同步。 |
| `SOP_AGENTS.md` | SOP 包自身的 AI 维护规则。 | 修改 `AI-Coding-Takeover-SOP` 包本身前。 | 包维护规则、进化规则、边界变化时。 |
| `SOP_AGENTS.zh-CN.md` | `SOP_AGENTS.md` 的中文说明版。 | 中文维护者修改 SOP 包本身前。 | 与 `SOP_AGENTS.md` 的核心规则同步。 |
| `EVOLUTION.md` | SOP 自我进化规则。说明什么经验能进入 SOP、如何抽象、如何新增 skill。 | 要把项目经验反向沉淀到 SOP 时。 | 进化流程、skill 标准、沉淀规则变化时。 |
| `EVOLUTION.zh-CN.md` | 自我进化规则中文版。 | 中文场景下沉淀 SOP 经验时。 | 与 `EVOLUTION.md` 的核心规则同步。 |
| `PROMPTS.md` | 英文权威提示词库。包内所有英文提示词均以本文件为准。 | 需要英文接管、恢复、日常任务、失败处理、交接、SOP 进化提示词时。 | 英文提示词优化，或与中文提示词库同步时。 |
| `PROMPTS.zh-CN.md` | 中文权威提示词库。覆盖所有场景提示词（16+ 类）。包内所有中文提示词均以本文件为准。 | 中文项目或中文 AI 会话中复制完整提示词时。 | 中文提示词优化。其他文件中的提示词由此派生。 |
| `PACKAGE_MANIFEST.json` | 机器可读包清单。记录版本、能力、入口文件、必需文件、必需目录和脚本示例。 | 自动化检查、备份、发布或判断包是否完整时。 | 版本、文件结构、脚本、能力变化时。 |
| `PACKAGE_HASHES.json` | 包文件 SHA256 哈希清单。 | 检查 SOP 包文件是否被复制坏、漏改或和清单不一致时。 | 每次修改被哈希跟踪的文件后，通过 `update-package-hashes` 脚本更新。 |
| `VERSION.md` | 版本记录。记录当前版本、版本规则、发布记录和下一版本候选。 | 需要知道当前 SOP 包版本或准备发布/备份时。 | 每次形成一个可识别版本时更新。 |
| `VERSION.zh-CN.md` | 版本记录中文版。 | 中文查看当前版本或发布记录时。 | 与 `VERSION.md` 同步更新。 |
| `CHANGELOG.md` | SOP 包变更记录。 | 查看 SOP 包演进历史时。 | 每次修改 SOP 包后都要更新。 |
| `CHANGELOG.zh-CN.md` | 变更记录中文版。 | 中文查看 SOP 演进历史时。 | 每次修改 SOP 包后都要更新。 |
| `FILES.zh-CN.md` | 当前文件。说明包内文件用途。 | 想快速知道每个文件干什么时。 | 新增、删除、改名文件或目录时。 |
| `EVOLUTION_HISTORY.zh-CN.md` | SOP 包进化历史中文版。记录版本演进、关键取舍、外部资料吸收情况和被舍弃方案。 | 想理解这套 SOP 为什么这样设计、后续 AI 接手维护本包时。 | 包演进路径、关键决策、外部资料吸收或舍弃方案变化时。 |
| `EVOLUTION_HISTORY.md` | SOP 包进化历史英文版。与中文版保持同步。 | 需要英文进化历史时。 | 与中文版同步更新。 |
| `EVOLUTION_BACKLOG.zh-CN.md` | SOP 包进化候选池中文版。记录暂未进入主规范、但未来可能采纳的能力候选。 | 想判断某个高级能力为什么还没进主规范，或准备规划下一阶段演进时。 | 新增、调整、采纳或放弃未来候选能力时。 |
| `EVOLUTION_BACKLOG.md` | SOP 包进化候选池英文版。与中文版保持同步。 | 需要英文候选池时。 | 与中文版同步更新。 |

## 顶层目录

| 目录 | 作用 | 什么时候看 | 什么时候更新 |
| --- | --- | --- | --- |
| `specification/` | 通用规范目录。存放工程规则、接手恢复、长运行 agent、Git、项目文档体系等规范。 | 需要理解某类规则细节时。 | 通用规则变化时。 |
| `templates/` | 项目和工作区初始化模板。初始化脚本会按场景复制这里的文件。 | 想知道新项目或新工作区会生成什么文件时。 | 目标项目结构、工作区结构、默认模板变化时。 |
| `scripts/` | 自动化脚本目录。包含 Windows/Linux 项目初始化、工作区初始化、接管包生成/刷新、初始化预演、接管健康检查、包完整性检查和哈希更新脚本。 | 需要一键初始化项目/工作区、为模型或编辑器切换刷新接管包、预览初始化动作、检查项目是否可接管、检查 SOP 包自身完整性或更新哈希时。 | 初始化逻辑、预演输出、接管摘要输出、刷新时机、检查规则、Git、安全检查、跨平台脚本、哈希策略变化时。 |
| `skills/` | 可复用 skill 沉淀目录。 | 某个 workflow 跨项目反复出现时。 | 新增或优化可复用 AI 工作流时。 |

## specification/ 目录

| 文件 | 作用 |
| --- | --- |
| `README.md` | specification 子目录说明。 |
| `ENGINEERING_RULES.md` | 通用工程规则，约束 AI 如何开发、验证、交付。 |
| `AGENT_CONTINUITY.md` | 中途接手、模型切换、session 失忆的恢复规范。 |
| `PROJECT_DOCS_SYSTEM.md` | 项目级 `docs/00-10` 文档体系规范。 |
| `CONTEXT_RETRIEVAL.md` | 上下文分层检索、渐进式披露和长期记忆边界规范。 |
| `TAKEOVER_PACK.md` | 生成式接管包规范。定义 `TAKEOVER_BRIEF.md`、`TAKEOVER_MANIFEST.json`、最小读取顺序、刷新时机和摘要边界。 |
| `WORKSPACE_CONFIG.md` | 工作区级机器配置规范。定义 `workspace.config.json`、工作区模式、Git profiles 和仓库清单。 |
| `WORKSPACE_INITIALIZATION.md` | 工作区层初始化规范。明确什么时候需要工作区级文档、默认创建哪些文件，以及未来工作区初始化脚本的边界。 |
| `MULTI_PROJECT_WORKSPACE.md` | 多项目工作区、独立项目和前后端分仓系统的接管规范。 |
| `GIT_PROJECT_SETUP.md` | Git 初始化、配置、提交、远程仓库规则。 |
| `HANDOFF_PATTERNS.md` | 标准任务交接、QA 打回、升级、阶段门禁、Sprint 与事故交接模式。 |
| `PERMISSIONS_AND_SAFETY.md` | 权限边界、安全检查、验收门禁、人工介入和环境隔离规则。 |
| `LONG_RUNNING_AGENT.md` | 长时间运行 AI 开发系统规范。 |
| `Ai-Coding-Sop.md` | 通用 AI 编码协作 SOP 原始文档，适合首次建项或调整规范时参考。 |
| `PROJECT_AGENTS_TEMPLATE.md` | 项目级 `AGENTS.md` 的说明模板。 |
| `SUBAGENT_TEMPLATE.md` | 可复用子代理模板。 |
| `WORKSPACE_PROJECT_MAP_TEMPLATE.md` | 工作区项目地图模板。 |
| `SYSTEM_RELATION_TEMPLATE.md` | 多仓系统关系模板。 |
| `HANDOFF_TEMPLATE.md` | `HANDOFF.md` 模板。 |
| `WORK_REPORT_TEMPLATE.md` | `WORK_REPORT.md` 模板，包含工作事项、验证记录、风险和安全 / 权限审计。 |
| `SPEC_TEMPLATE.md` | 项目/功能规格模板。 |
| `PLAN_TEMPLATE.md` | 任务拆分模板。 |
| `TASKS_TEMPLATE.json` | `tasks.json` 模板，包含任务、验收、验证证据、权限等级、运行环境、人工介入和提交要求。 |
| `PROGRESS_TEMPLATE.md` | `progress.md` 模板。 |
| `REVIEW_CHECKLIST.md` | 审查和上线前检查清单。 |
| `SOURCE_DOCS_ANALYSIS.md` | 源文档分析规范。定义分析规则、存放位置（`docs/source/`）、分析摘要格式和两阶段确认协议。 |
| `CHANGE_IMPACT_ANALYSIS.md` | 变更影响分析规范。定义修改核心逻辑前必须执行的静态分析流程：搜索调用方、定位受影响 API 契约和关联测试、输出影响报告，通过门禁后才能开始改代码。 |
| `tasks.schema.json` | `tasks.json` 的 JSON Schema 校验规则，用于自动化验证任务文件格式是否符合规范。 |
| `COMMAND_ALLOWLIST_TEMPLATE.md` | 命令 allowlist 模板。用于设计 deny-by-default、参数级校验、命令拆分和测试用例。 |

## templates/ 目录

这些文件会被 `scripts/init-agent-project.ps1` 复制到目标项目。

| 文件/目录 | 复制到目标项目后 | 作用 |
| --- | --- | --- |
| `templates/AGENTS.md` | `AGENTS.md` | 目标项目的 AI 入口规则。 |
| `templates/WORKSPACE_AGENTS.md` | `AGENTS.md` | 工作区级 `AGENTS.md` 模板，仅在工作区初始化时按需复制。 |
| `templates/HANDOFF.md` | `HANDOFF.md` | 模型/工具切换、session 恢复的交接状态。 |
| `templates/WORK_REPORT.md` | `WORK_REPORT.md` | 面向人的工作事项汇报表，包含安全 / 权限审计区。 |
| `templates/tasks.json` | `tasks.json` | 长时间运行 agent 的任务队列，包含验收门禁、权限等级、环境和人工介入字段。 |
| `templates/progress.md` | `progress.md` | 长时间运行 agent 的轮次日志。 |
| `templates/.gitignore` | `.gitignore` | 通用 `.gitignore` 模板。覆盖密钥、OS 噪音、依赖目录、构建产物、测试覆盖率、日志和 AI 会话导出；保留 lockfile；底部留有项目专属扩展区。 |
| `templates/docs/00_AI_WORKBOOK.md` | `docs/00_AI_WORKBOOK.md` | 目标项目 AI session 启动入口。 |
| `templates/docs/01_PRODUCT_SPEC.md` | `docs/01_PRODUCT_SPEC.md` | 产品说明。 |
| `templates/docs/02_REQUIREMENTS.md` | `docs/02_REQUIREMENTS.md` | 需求说明。 |
| `templates/docs/03_TECH_DESIGN.md` | `docs/03_TECH_DESIGN.md` | 技术设计。 |
| `templates/docs/04_API_SPEC.md` | `docs/04_API_SPEC.md` | API / tool contract 说明。 |
| `templates/docs/05_DATA_MODEL.md` | `docs/05_DATA_MODEL.md` | 数据模型。 |
| `templates/docs/06_PROGRESS.md` | `docs/06_PROGRESS.md` | 项目进度。 |
| `templates/docs/07_CHANGELOG.md` | `docs/07_CHANGELOG.md` | 项目变更记录。 |
| `templates/docs/08_TECH_NOTES.md` | `docs/08_TECH_NOTES.md` | 技术决策和问题记录。 |
| `templates/docs/09_DEPLOY_GUIDE.md` | `docs/09_DEPLOY_GUIDE.md` | 部署说明。 |
| `templates/docs/10_GIT_WORKFLOW.md` | `docs/10_GIT_WORKFLOW.md` | Git 工作流。 |
| `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md` | `docs/WORKSPACE_PROJECT_MAP.md` | 工作区级项目地图模板，由工作区初始化脚本复制。 |
| `templates/ci-cd/github-actions.yml` | — | GitHub Actions CI/CD 模板。包含包完整性、双语同步、链接检查和 Markdown lint 的完整流水线。 |
| `templates/ci-cd/gitlab-ci.yml` | — | GitLab CI/CD 模板。功能同 GitHub Actions 模板。 |
| `templates/ci-cd/README.md` | — | CI/CD 模板目录说明，介绍使用方式和自定义方法。 |

## scripts/ 目录

| 文件 | 作用 |
| --- | --- |
| `scripts/init-agent-project.ps1` | 初始化目标项目的 AI 接管文件，可选复制完整 SOP 包、初始化 Git、复制源文档（`-SourceDocs`），并支持 `-DryRun` 只预览不写入。 |
| `scripts/init-agent-workspace.ps1` | 初始化工作区层文件。始终创建 `workspace.config.json`，并根据 `WorkspaceMode` 决定是否创建工作区地图、`AGENTS.md`、`docs/systems/` 和工作区 Git。 |
| `scripts/test-workspace-readiness.ps1` | 只读检查工作区层是否具备稳定接管条件，覆盖 `workspace.config.json`、工作区模式、工作区文件、repo 路径、Git profiles、repo-local Git 身份和系统文档。 |
| `scripts/generate-takeover-pack.ps1` | 生成项目级或工作区级接管包，输出 `TAKEOVER_BRIEF.md` 和 `TAKEOVER_MANIFEST.json`，供 Gemini、Claude、Codex 和不同 IDE 快速接手。 |
| `scripts/refresh-takeover-pack.ps1` | 先运行项目级或工作区级 readiness 检查，再按 `task_closeout`、`model_switch`、`workspace_check` 等触发场景刷新接管包。 |
| `scripts/test-takeover-readiness.ps1` | 只读检查目标项目是否具备 AI 接管条件，覆盖必需文件、Git、任务字段、安全规范和敏感文件风险。 |
| `scripts/test-package-integrity.ps1` | Windows / PowerShell 下检查 SOP 包自身是否完整。 |
| `scripts/test-bilingual-sync.ps1` | Windows / PowerShell 下检查 `.zh-CN.md` 与 `.md` 配对、时间戳漂移和章节结构差异。 |
| `scripts/test-link-validity.ps1` | Windows / PowerShell 下扫描 Markdown 内部链接并验证目标文件存在性。 |
| `scripts/test-integration.ps1` | Windows / PowerShell 下串行运行所有质量检查（包完整性、双语同步、链接检查、接管准备度），输出统一报告。 |
| `scripts/update-package-hashes.ps1` | Windows / PowerShell 下根据 manifest 重算 `PACKAGE_HASHES.json`。 |
| `scripts/init-agent-project.sh` | Linux/macOS / Bash 下初始化目标项目，支持 `--copy-package`、`--init-git`、`--source-docs`、`--dry-run`。 |
| `scripts/init-agent-workspace.sh` | Linux/macOS / Bash 下初始化工作区层文件，支持 `--workspace-mode`、`--create-workspace-agents`、`--create-systems-dir`、`--init-git`、`--dry-run`。 |
| `scripts/test-workspace-readiness.sh` | Linux/macOS / Bash 下只读检查工作区层是否具备稳定接管条件。 |
| `scripts/generate-takeover-pack.sh` | Linux/macOS / Bash 下生成项目级或工作区级接管包，默认要求 `python3`。 |
| `scripts/refresh-takeover-pack.sh` | Linux/macOS / Bash 下先做 readiness 检查，再按触发场景刷新接管包，默认要求 `python3`。 |
| `scripts/test-takeover-readiness.sh` | Linux/macOS / Bash 下只读检查目标项目是否具备 AI 接管条件。 |
| `scripts/test-package-integrity.sh` | Linux/macOS / Bash 下检查 SOP 包自身是否完整。 |
| `scripts/test-bilingual-sync.sh` | Linux/macOS / Bash 下检查 `.zh-CN.md` 与 `.md` 配对、时间戳漂移和章节结构差异。 |
| `scripts/test-link-validity.sh` | Linux/macOS / Bash 下扫描 Markdown 内部链接并验证目标文件存在性。 |
| `scripts/test-integration.sh` | Linux/macOS / Bash 下串行运行所有质量检查，输出统一报告。 |
| `scripts/update-package-hashes.sh` | Linux/macOS / Bash 下根据 manifest 重算 `PACKAGE_HASHES.json`。 |

常用命令：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project
```

预览初始化动作：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
```

复制完整 SOP 包：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage
```

同时初始化 Git：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

检查接管健康状态：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS 初始化和检查：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
bash ./AI-Coding-Takeover-SOP/scripts/test-workspace-readiness.sh --workspace-path ./Code
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project
bash ./AI-Coding-Takeover-SOP/scripts/test-package-integrity.sh --package-path ./AI-Coding-Takeover-SOP
bash ./AI-Coding-Takeover-SOP/scripts/update-package-hashes.sh --package-path ./AI-Coding-Takeover-SOP
```

初始化工作区层：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

预览工作区初始化动作：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

检查工作区接管健康状态：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

刷新项目或工作区接管包：

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger task_closeout
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger model_switch
```

## skills/ 目录

| 文件/目录 | 作用 |
| --- | --- |
| `skills/README.md` | 说明如何沉淀 skill。 |
| `skills/_template/SKILL.md` | 新 skill 模板。 |
| `skills/browser-runtime-verification/SKILL.md` | 浏览器运行时验证 skill。 |
| `skills/debugging-error-recovery/SKILL.md` | 系统化调试和错误恢复 skill。 |
| `skills/security-hardening/SKILL.md` | 安全加固 skill。 |
| `skills/git-versioning-discipline/SKILL.md` | Git 版本纪律 skill。 |
| `skills/documentation-and-decision-records/SKILL.md` | 文档和决策记录 skill。 |
| `skills/frontend-ui-quality/SKILL.md` | 前端 UI 质量 skill。 |
| `skills/autonomous-coding-loop/SKILL.md` | 长时间自动编码循环 skill。 |
| `skills/command-allowlist-safety/SKILL.md` | 命令 allowlist 安全 skill。 |
| `skills/spec-plan-from-source-docs/SKILL.md` | 源文档分析 skill。从产品/设计文档自动生成 SPEC、PLAN 和 tasks.json。 |
| `skills/database-migration/SKILL.md` | 数据库迁移 skill。安全迁移、版本控制、回滚计划、零停机策略。 |
| `skills/api-version-management/SKILL.md` | API 版本管理 skill。版本策略、破坏性变更管理、弃用通知、迁移指南。 |

当一个流程跨项目反复出现，就可以沉淀成 skill。

示例：

- 接手 Laravel 项目。
- 修复浏览器 E2E 环境。
- 配置 Supabase。
- 调试 auth/session。
- 审核 AI tool schema。

## 最推荐阅读顺序

第一次了解：

1. `README.zh-CN.md`
2. `QUICK_REFERENCE.zh-CN.md`
3. `INTRO.zh-CN.md`
4. `USAGE.zh-CN.md`
5. `PLAYBOOK.zh-CN.md`

准备实际接管项目：

1. `QUICK_REFERENCE.zh-CN.md`
2. `USAGE.zh-CN.md`
3. `PLAYBOOK.zh-CN.md`
4. `templates/AGENTS.md`

准备维护 SOP 包：

1. `SOP_AGENTS.md`
2. `EVOLUTION.md`
3. `EVOLUTION_HISTORY.zh-CN.md`
4. `EVOLUTION_BACKLOG.zh-CN.md`
5. `FILES.zh-CN.md`
6. `CHANGELOG.md`

## 维护规则

新增、删除、改名任何顶层文件、目录、模板、脚本或 skill 时，必须同步更新：

- `FILES.zh-CN.md`
- `VERSION.md`
- `VERSION.zh-CN.md`
- `README.zh-CN.md`，如果影响入口说明
- `README.md`，如果影响英文入口
- `CHANGELOG.md`
- `CHANGELOG.zh-CN.md`
- `PACKAGE_MANIFEST.json`
- `PACKAGE_HASHES.json`，通过 `scripts/update-package-hashes.ps1` 或 `scripts/update-package-hashes.sh` 生成

修改后建议运行：

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```
