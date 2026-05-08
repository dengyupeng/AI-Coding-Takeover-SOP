# 变更记录

## 2026-05-08

- 将 `Ai-Learn/andrej-karpathy-skills-main` 中可复用的部分吸收到 `specification/ENGINEERING_RULES.md`：最小充分实现、不做投机抽象、每行改动可追溯、只清理当前改动造成的孤儿代码。
- 未将源包作为新的 SOP skill 导入，因为其核心指导与现有 SOP 行为规则高度重叠，且不满足本包“可复用工作流”级别的 skill 门槛。

## 2026-04-25

- 新增 `specification/SOURCE_DOCS_ANALYSIS.md`，定义源文档分析规则、存放位置、分析摘要格式和两阶段确认协议。
- 新增 skill：`skills/spec-plan-from-source-docs`，从产品/设计文档自动生成 SPEC、PLAN 和 tasks.json。
- 扩展 `init-agent-project.sh` 和 `init-agent-project.ps1`，新增 `--source-docs` / `-SourceDocs` 参数，支持初始化时复制源文档到 `docs/source/`。
- 在 `PROMPTS.md` 和 `PROMPTS.zh-CN.md` 中新增"源文档分析"提示词。
- 更新 USAGE、PLAYBOOK、QUICK_REFERENCE、文件索引、skills 索引、specification 索引和版本记录，补充源文档分析管道。
- 将包版本升级到 `0.15.0`。
- 把 freshness 自检接入 `refresh-takeover-pack`，新接管包生成后会立即回读并输出 freshness 状态。
- 更新 README、使用手册、速查和 Playbook，明确“复用旧接管包前先跑 `test-takeover-pack-freshness`”。
- 新增 `scripts/test-takeover-pack-freshness.ps1` 和 `scripts/test-takeover-pack-freshness.sh`，用于只读检查现有接管包是否 stale。
- 定义接管包新鲜度规则：优先根据事实源漂移和 Git 状态漂移判断，而不是只靠时间。
- 明确 `takeover-pack/` 的默认 Git 策略为忽略，只有项目明确需要提交交接生成物时才跟踪。
- 更新接管包生成脚本，让 `TAKEOVER_BRIEF.md` 与 `TAKEOVER_MANIFEST.json` 同时输出 freshness 元数据和 Git 跟踪建议。
- 将包版本升级到 `0.14.3`。

## 2026-04-24

- 新增 `scripts/refresh-takeover-pack.ps1` 和 `scripts/refresh-takeover-pack.sh`，作为带 readiness 前置检查的接管包刷新包装器。
- 新增按触发场景刷新的接管包流程，覆盖 `task_closeout`、`model_switch`、`workspace_check` 和手动刷新。
- 更新 `specification/TAKEOVER_PACK.md`、README、使用手册、速查、Playbook、文件说明索引、manifest、版本记录、进化历史、进化候选池、完整性检查和包哈希，发布 `0.14.0`。
- 将包版本升级到 `0.14.0`。
- 新增 `specification/TAKEOVER_PACK.md`，定义生成式接管包的输出边界、最小读取顺序和安全规则。
- 新增 `scripts/generate-takeover-pack.ps1` 和 `scripts/generate-takeover-pack.sh`，生成 `TAKEOVER_BRIEF.md` 与 `TAKEOVER_MANIFEST.json`。
- 支持项目级、工作区级、工作区 `repo` / `system` 聚焦三类接管包生成。
- 更新 README、使用手册、速查、Playbook、specification 索引、文件说明索引、manifest、版本记录、进化历史、进化候选池和包哈希，发布 `0.13.0`。
- 将包版本升级到 `0.13.0`。
- 新增 `specification/WORKSPACE_CONFIG.md`，定义机器可读的工作区模式、仓库清单和 Git profile 配置。
- 新增 `scripts/test-workspace-readiness.ps1` 和 `scripts/test-workspace-readiness.sh`，提供只读的工作区接管健康检查。
- 扩展 `init-agent-workspace`：始终创建 `workspace.config.json`，并正式支持工作区模式。
- 更新工作区模板和规范，明确 `workspace.config.json` 是工作区级机器事实源。
- 为 `0.12.0` 更新 README、使用手册、速查、Playbook、文件说明索引、specification 索引、manifest、版本记录、进化历史和包哈希。
- 将包版本升级到 `0.12.0`。
- 新增 `templates/WORKSPACE_AGENTS.md`，作为工作区级 `AGENTS.md` 模板。
- 新增 `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md`，作为工作区地图初始化模板。
- 新增 `scripts/init-agent-workspace.ps1` 和 `scripts/init-agent-workspace.sh`，用于独立初始化工作区层文档。
- 更新 `specification/WORKSPACE_INITIALIZATION.md`，与当前脚本默认行为保持一致。
- 修正 Bash 包完整性检查脚本，使其优先读取 `PACKAGE_MANIFEST.json`，不再依赖旧版本硬编码。
- 为 `0.11.0` 更新 README、使用手册、速查、Playbook、文件说明索引、manifest、版本记录、进化历史和包哈希。
- 将包版本升级到 `0.11.0`。
- 新增 `EVOLUTION_BACKLOG.zh-CN.md`，用于记录暂未进入主规范的未来能力候选。
- 新增 `specification/WORKSPACE_INITIALIZATION.md`，用于定义工作区层初始化边界、默认输出和未来脚本要求。
- 为 `0.10.0` 更新 README、specification 索引、文件说明索引、manifest、版本记录、进化历史和包哈希。
- 将包版本升级到 `0.10.0`。
- 新增 `specification/CONTEXT_RETRIEVAL.md`，用于分层上下文加载、渐进式披露和长期记忆边界。
- 新增 `specification/SUBAGENT_TEMPLATE.md`，用于窄职责、证据驱动的子代理定义。
- 为 `0.9.2` 和 `0.9.3` 更新连续性、项目文档体系、安全规范、README、specification 索引、文件说明索引、manifest、版本记录、进化历史和包哈希。
- 将包版本升级到 `0.9.3`。
- 新增 `specification/HANDOFF_PATTERNS.md`，用于标准任务交接、QA 通过 / 打回、升级、阶段门禁、Sprint 和事故交接。
- 为 `0.9.1` 更新 README、specification 索引、文件说明索引、manifest、版本记录、进化历史和包哈希。
- 将包版本升级到 `0.9.1`。
- 新增 `specification/MULTI_PROJECT_WORKSPACE.md`，用于多个仓库、独立项目与前后端分仓系统的工作区级接管。
- 新增 `specification/WORKSPACE_PROJECT_MAP_TEMPLATE.md`，用于维护工作区项目地图和路由入口。
- 新增 `specification/SYSTEM_RELATION_TEMPLATE.md`，用于维护跨仓系统的契约、联调顺序和兼容性记录。
- 为 `0.9.0` 更新 README、specification 索引、文件说明索引、manifest、版本记录、进化历史和包哈希。
- 将包版本升级到 `0.9.0`。

## 2026-04-23

- 新增 `specification/COMMAND_ALLOWLIST_TEMPLATE.md`，用于命令 allowlist 的 deny-by-default、参数级校验、命令分段校验和测试设计。
- 新增 skill：`skills/command-allowlist-safety`。
- 新增 skill：`skills/autonomous-coding-loop`。
- 增强 `specification/LONG_RUNNING_AGENT.md`，加入回归哨兵、更严格的任务事实源规则、initializer / coding-agent 分工，以及更强的浏览器 / allowlist 指导。
- 为 `0.8.1` 更新 README、文件说明索引、skills 索引、manifest、版本记录、进化历史、Bash 完整性检查和包哈希。
- 将包版本升级到 `0.8.1`。
- 将 `PROMPTS.zh-CN.md` 扩展为中文统一提示词库，并与一页速查、使用手册、Playbook 中的提示词对齐。
- 新增可复用提示词：日常任务启动、任务完成收尾、失败处理、Git 状态异常、依赖安装失败、测试 / 构建失败、浏览器验证、人工介入、SOP 自我进化。
- 轻量同步 `PROMPTS.md` 的英文提示词结构。
- 为 `0.7.2` 更新一页速查、使用手册、文件说明索引、manifest、版本记录、进化历史、Bash 完整性检查和包哈希。
- 将包版本升级到 `0.7.2`。
- 新增 `QUICK_REFERENCE.zh-CN.md`，作为中文一页速查，集中放高频命令、五类常用提示词、任务收尾和失败默认处理。
- 在 `USAGE.zh-CN.md` 中新增更醒目的五类提示词索引：新项目、旧项目、日常任务、模型失忆 / session 恢复、长时间运行。
- 在 `PLAYBOOK.zh-CN.md` 中新增失败场景处理，覆盖初始化失败、Git 异常、依赖安装失败、测试 / 构建失败、浏览器验证失败和人工介入。
- 为 `0.7.1` 更新 README、文件说明索引、manifest、版本记录、Bash 完整性检查和包哈希。
- 将包版本升级到 `0.7.1`。
- 优化 `USAGE.zh-CN.md` 的阅读边界说明，明确日常项目开发应优先读取项目入口文件，只有初始化、恢复、维护 SOP 或调用专项 skill 时才按需读取 SOP 包相关文档。
- 新增 `EVOLUTION_HISTORY.zh-CN.md`，记录包进化原因和关键取舍。
- 新增首批 starter skills：浏览器运行时验证、调试/错误恢复、安全加固、Git 版本纪律、文档/决策记录、前端 UI 质量。
- 为 `0.7.0` 更新 skills 索引、README、文件说明索引、manifest、版本记录和包哈希。
- 将包版本升级到 `0.7.0`。
- 新增 `PACKAGE_HASHES.json`，作为 SOP 包文件的 SHA256 哈希清单。
- 新增哈希刷新脚本：`scripts/update-package-hashes.ps1` 和 `scripts/update-package-hashes.sh`。
- 增强包完整性检查，支持校验包文件哈希。
- 更新 README、使用手册、文件说明索引、manifest 和版本记录，补充哈希工作流。
- 将包版本升级到 `0.6.0`。
- 新增 `PACKAGE_MANIFEST.json`，作为机器可读包清单。
- 新增 Windows 包完整性检查脚本：`scripts/test-package-integrity.ps1`。
- 新增 Linux/macOS Bash 脚本：`scripts/init-agent-project.sh`、`scripts/test-takeover-readiness.sh`、`scripts/test-package-integrity.sh`。
- 更新 README、使用手册和文件说明索引，补充 Windows 与 Linux/macOS 两套命令。
- 将包版本升级到 `0.5.0`。
- 给 `scripts/init-agent-project.ps1` 新增 `-DryRun`。
- 初始化预演会展示目标目录创建、接管文件创建、docs 创建、完整 SOP 包复制、Git 初始化 / 配置 / 状态检查等计划动作。
- 初始化预演不会写入文件、创建目录、初始化 Git 或修改 Git 配置。
- 更新 README、使用手册和文件说明索引，补充预演命令。
- 将包版本升级到 `0.4.0`。
- 新增 `scripts/test-takeover-readiness.ps1`，用于只读检查目标项目是否具备 AI 接管条件。
- 接管健康检查覆盖必需文件、推荐文档、AI Workbook 安全门禁、任务 JSON 结构、Git 状态、SOP 包是否存在、安全规范是否可用、handoff/report 字段和常见敏感文件跟踪风险。
- 健康检查脚本支持 `-RequirePackage`、`-FailOnWarning` 和 `-Json`。
- 初始化脚本执行完成后，会提示可运行接管健康检查。
- 更新 README、使用手册和文件说明索引，补充健康检查命令。
- 将包版本升级到 `0.3.0`。
- 明确 `PERMISSIONS_AND_SAFETY.md` 是安全与权限边界的唯一权威入口，不新增重复的 `SECURITY_BOUNDS.md`。
- 在工程规则、长时间运行 agent、Git、审查清单等规范顶部增加安全规范引用。
- 在项目 agent 模板中加入首次接管启动指令。
- 在 AI Workbook 模板中加入接管前强制检查。
- 增强审查清单，检查未说明的 TODO、stub、mock-only 逻辑和未完成路径。
- 补充最小权限、基础设施变更、受保护分支和外部泄露边界。
- 将包版本升级到 `0.2.1`。
- 新增 `PERMISSIONS_AND_SAFETY.md`，集中定义权限边界、安全检查、验收门禁、人工介入和环境隔离规则。
- 增强项目模板 `AGENTS.md`、`docs/00_AI_WORKBOOK.md`、`tasks.json` 的安全和验收规则。
- 增强任务模板字段，加入权限等级、运行环境、人工介入、验证证据、提交要求。
- 增强工作汇报表模板，加入安全 / 权限审计区。
- 将包版本升级到 `0.2.0`。
- 新增包版本记录：`VERSION.md`、`VERSION.zh-CN.md`。
- 新增中文版本文件：`EVOLUTION.zh-CN.md`、`PROMPTS.zh-CN.md`、`SOP_AGENTS.zh-CN.md`、`CHANGELOG.zh-CN.md`。
- 更新文件说明索引和入口文档。

## 2026-04-22

- 创建 `AI-Coding-Takeover-SOP` 包。
- 添加可复用 specification 规范集。
- 添加项目初始化模板。
- 添加 PowerShell 初始化脚本。
- 添加 skills 目录和 skill 模板。
- 添加 SOP 自我进化规则。
- 明确 SOP 包手动复制进项目根目录后的第一次执行流程。
- 添加中文场景化操作手册，覆盖项目接管、任务执行、迭代、恢复、上线检查和 SOP 进化。
- 添加中文使用手册的最短路径和提示词速查。
- 添加中文包介绍。
- 添加中文 README。
- 添加中文文件说明索引。
