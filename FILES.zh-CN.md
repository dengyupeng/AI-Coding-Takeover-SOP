# 文件索引

这份文档说明 `AI-Coding-Takeover-SOP` 中主要文件和目录的用途，帮助你快速定位“先读什么、什么时候改什么”。

## 顶层文件

| 文件 | 用途 | 什么时候读 | 什么时候改 |
| --- | --- | --- | --- |
| `README.zh-CN.md` | 中文快速入口 | 第一次接触这套包 | 入口说明变化时 |
| `README.md` | 英文快速入口 | 英文读者或对外介绍 | 英文入口变化时 |
| `QUICK_START.zh-CN.md` | 中文 5 分钟上手 | 新用户快速跑通流程 | 初始化流程变化时 |
| `QUICK_START.md` | 英文 5 分钟上手 | 英文新用户 | 英文快速上手变化时 |
| `QUICK_REFERENCE.zh-CN.md` | 中文一页速查 | 高频命令 / 提示词复制 | 高频入口变化时 |
| `QUICK_REFERENCE.md` | 英文一页速查 | 英文高频速查 | 英文高频入口变化时 |
| `SKILLS_USAGE.zh-CN.md` | 中文 Skills 手册 | 判断何时该加载哪个 Skill | Skills 变化时 |
| `SKILLS_USAGE.md` | 英文 Skills 手册 | 英文 Skill 说明 | Skills 变化时 |
| `INTRO.zh-CN.md` | 中文完整介绍 | 想理解设计理念 | 包定位变化时 |
| `INTRO.md` | 英文完整介绍 | 英文完整介绍 | 英文定位变化时 |
| `USAGE.zh-CN.md` | 中文使用手册 | 准备真正上手时 | 用法变化时 |
| `USAGE.md` | 英文使用手册 | 英文详细用法 | 英文用法变化时 |
| `PLAYBOOK.zh-CN.md` | 中文场景化操作手册 | 不知道当前场景该怎么做时 | 场景流程变化时 |
| `PLAYBOOK.md` | 英文场景化操作手册 | 英文场景执行 | 英文场景流程变化时 |
| `SOP_AGENTS.zh-CN.md` | 包级维护规则（中文） | 修改 SOP 包本身前 | 维护边界变化时 |
| `SOP_AGENTS.md` | 包级维护规则（英文） | 英文维护说明 | 维护边界变化时 |
| `EVOLUTION.zh-CN.md` | 自我进化规则（中文） | 想把项目经验回流进 SOP 时 | 演进方法变化时 |
| `EVOLUTION.md` | 自我进化规则（英文） | 英文演进说明 | 演进方法变化时 |
| `EVOLUTION_HISTORY.zh-CN.md` | 中文演进历史 | 想知道为什么这样设计 | 关键取舍变化时 |
| `EVOLUTION_HISTORY.md` | 英文演进历史 | 英文历史说明 | 关键取舍变化时 |
| `EVOLUTION_BACKLOG.zh-CN.md` | 中文候选能力池 | 规划下一阶段能力 | 候选能力变化时 |
| `EVOLUTION_BACKLOG.md` | 英文候选能力池 | 英文候选能力说明 | 候选能力变化时 |
| `PROMPTS.zh-CN.md` | 中文权威提示词库 | 需要复制完整提示词时 | 提示词变化时 |
| `PROMPTS.md` | 英文权威提示词库 | 英文提示词 | 提示词变化时 |
| `VERSION.zh-CN.md` | 中文版本记录 | 看当前版本和发布记录 | 每次形成新版本时 |
| `VERSION.md` | 英文版本记录 | 英文版本记录 | 每次形成新版本时 |
| `CHANGELOG.zh-CN.md` | 中文变更记录 | 查看中文变更历史 | 每次改包后 |
| `CHANGELOG.md` | 英文变更记录 | 查看英文变更历史 | 每次改包后 |
| `PACKAGE_MANIFEST.json` | 机器可读包清单 | 自动化检查 / 发布 / 备份 | 结构或能力变化时 |
| `PACKAGE_HASHES.json` | 文件哈希清单 | 校验包是否被意外改动 | 每次改动后重算 |
| `FILES.zh-CN.md` | 这份文件 | 想快速定位文件职责 | 文件结构变化时 |
| `FILES.md` | 英文文件索引 | 英文文件索引 | 文件结构变化时 |

## 顶层目录

| 目录 | 用途 |
| --- | --- |
| `specification/` | 通用规则和规范 |
| `templates/` | 初始化时复制到目标项目或工作区的模板 |
| `scripts/` | 自动化脚本 |
| `skills/` | 可复用 Skills |
| `takeover-pack/` | 接管包产物目录（运行时生成） |

## specification/ 目录

| 文件 | 用途 |
| --- | --- |
| `ENGINEERING_RULES.md` | 工程实现、验证、交付规则 |
| `AGENT_CONTINUITY.md` | 中断恢复、模型切换、session 失忆恢复 |
| `PROJECT_DOCS_SYSTEM.md` | 项目 `docs/00-10` 文档体系规范 |
| `CONTEXT_RETRIEVAL.md` | 分层上下文读取规则 |
| `TAKEOVER_PACK.md` | 接管包的结构和生成边界 |
| `WORKSPACE_CONFIG.md` | `workspace.config.json` 规范 |
| `WORKSPACE_INITIALIZATION.md` | 工作区初始化边界 |
| `MULTI_PROJECT_WORKSPACE.md` | 多项目工作区接管规范 |
| `GIT_PROJECT_SETUP.md` | Git 初始化、提交、远程规则 |
| `HANDOFF_PATTERNS.md` | 标准化交接模式 |
| `PERMISSIONS_AND_SAFETY.md` | 权限与安全单一权威入口 |
| `LONG_RUNNING_AGENT.md` | 长时间运行 agent 的任务闭环 |
| `SOURCE_DOCS_ANALYSIS.md` | 源文档分析流程 |
| `CHANGE_IMPACT_ANALYSIS.md` | 改动前影响分析流程 |
| `COMMAND_ALLOWLIST_TEMPLATE.md` | 命令 allowlist 模板 |
| `REVIEW_CHECKLIST.md` | 审查和上线前清单 |
| `tasks.schema.json` | `tasks.json` 的 Schema |

## templates/ 目录

这些文件会在初始化时复制到目标项目或工作区。

| 文件 / 目录 | 复制后位置 | 用途 |
| --- | --- | --- |
| `templates/AGENTS.md` | `AGENTS.md` | 项目级 AI 入口规则 |
| `templates/WORKSPACE_AGENTS.md` | 工作区 `AGENTS.md` | 工作区级入口模板 |
| `templates/HANDOFF.md` | `HANDOFF.md` | 交接和恢复状态 |
| `templates/WORK_REPORT.md` | `WORK_REPORT.md` | 面向人的工作汇报 |
| `templates/tasks.json` | `tasks.json` | 长时间运行任务队列 |
| `templates/progress.md` | `progress.md` | 轮次日志 |
| `templates/.gitignore` | `.gitignore` | 通用忽略模板 |
| `templates/.env.example` | `.env.example` | 安全环境变量示例 |
| `templates/docs/00_AI_WORKBOOK.md` | `docs/00_AI_WORKBOOK.md` | AI 启动入口 |
| `templates/docs/01_PRODUCT_SPEC.md` | `docs/01_PRODUCT_SPEC.md` | 产品说明 |
| `templates/docs/02_REQUIREMENTS.md` | `docs/02_REQUIREMENTS.md` | 需求说明 |
| `templates/docs/03_TECH_DESIGN.md` | `docs/03_TECH_DESIGN.md` | 技术设计 |
| `templates/docs/04_API_SPEC.md` | `docs/04_API_SPEC.md` | API / 工具契约 |
| `templates/docs/05_DATA_MODEL.md` | `docs/05_DATA_MODEL.md` | 数据模型 |
| `templates/docs/06_PROGRESS.md` | `docs/06_PROGRESS.md` | 项目进度 |
| `templates/docs/07_CHANGELOG.md` | `docs/07_CHANGELOG.md` | 项目变更记录 |
| `templates/docs/08_TECH_NOTES.md` | `docs/08_TECH_NOTES.md` | 技术决策和问题记录 |
| `templates/docs/09_DEPLOY_GUIDE.md` | `docs/09_DEPLOY_GUIDE.md` | 部署说明 |
| `templates/docs/10_GIT_WORKFLOW.md` | `docs/10_GIT_WORKFLOW.md` | Git 工作流 |
| `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md` | `docs/WORKSPACE_PROJECT_MAP.md` | 工作区项目地图 |
| `templates/ci-cd/github-actions.yml` | 手动复制 | GitHub Actions 模板 |
| `templates/ci-cd/gitlab-ci.yml` | 手动复制 | GitLab CI 模板 |
| `templates/ci-cd/README.md` | 不复制 | CI/CD 模板说明 |

## scripts/ 目录

| 文件 | 用途 |
| --- | --- |
| `init-agent-project.ps1` / `.sh` | 初始化项目 |
| `init-agent-workspace.ps1` / `.sh` | 初始化工作区层 |
| `test-takeover-readiness.ps1` / `.sh` | 项目接管健康检查 |
| `test-workspace-readiness.ps1` / `.sh` | 工作区健康检查 |
| `generate-takeover-pack.ps1` / `.sh` | 生成接管包 |
| `refresh-takeover-pack.ps1` / `.sh` | 刷新接管包 |
| `test-takeover-pack-freshness.ps1` / `.sh` | 检查接管包是否过期 |
| `test-package-integrity.ps1` / `.sh` | 校验包完整性 |
| `test-bilingual-sync.ps1` / `.sh` | 校验中英文件对齐情况 |
| `test-link-validity.ps1` / `.sh` | 校验文档内部链接 |
| `test-integration.ps1` / `.sh` | 一键运行整套质量检查 |
| `update-package-hashes.ps1` / `.sh` | 重算 `PACKAGE_HASHES.json` |
| `bump-version.ps1` / `.sh` | 版本号同步更新 |

## skills/ 目录

| Skill | 用途 |
| --- | --- |
| `browser-runtime-verification` | 浏览器运行时验证 |
| `debugging-error-recovery` | 系统化调试与故障恢复 |
| `security-hardening` | 安全审查与加固 |
| `git-versioning-discipline` | Git 纪律和可追溯性 |
| `documentation-and-decision-records` | 决策记录与文档更新 |
| `frontend-ui-quality` | 生产级 UI 质量把关 |
| `autonomous-coding-loop` | 长时间运行任务闭环 |
| `command-allowlist-safety` | 命令白名单设计 |
| `spec-plan-from-source-docs` | 从源文档生成 SPEC / PLAN / tasks |
| `database-migration` | 数据库迁移安全流程 |
| `api-version-management` | API 版本管理 |
| `laravel-filament-takeover` | Laravel + Filament 项目接管 |
| `memory-augmented-coding` | 跨 session 记忆和决策保留 |
| `skill-quality-evaluator` | Skill 质量评估 |

## 推荐阅读顺序

### 第一次探索

1. `README.zh-CN.md`
2. `QUICK_START.zh-CN.md`
3. `QUICK_REFERENCE.zh-CN.md`
4. `INTRO.zh-CN.md`
5. `USAGE.zh-CN.md`
6. `PLAYBOOK.zh-CN.md`

### 准备接管项目

1. `QUICK_REFERENCE.zh-CN.md`
2. `USAGE.zh-CN.md`
3. `PLAYBOOK.zh-CN.md`
4. `templates/AGENTS.md`

### 准备维护 SOP 包

1. `SOP_AGENTS.zh-CN.md`
2. `EVOLUTION.zh-CN.md`
3. `EVOLUTION_HISTORY.zh-CN.md`
4. `EVOLUTION_BACKLOG.zh-CN.md`
5. `FILES.zh-CN.md`
6. `CHANGELOG.zh-CN.md`

## 维护规则

新增、删除或重命名任何顶层文件、目录、模板、脚本或 Skill 时，至少同步更新：

- `FILES.md`
- `FILES.zh-CN.md`
- `VERSION.md`
- `VERSION.zh-CN.md`
- `CHANGELOG.md`
- `CHANGELOG.zh-CN.md`
- `PACKAGE_MANIFEST.json`
- `PACKAGE_HASHES.json`

完成后建议运行：

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```
