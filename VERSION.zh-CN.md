# 版本记录

本文件记录 `AI-Coding-Takeover-SOP` 的版本信息。

详细变更看 `CHANGELOG.zh-CN.md` 或 `CHANGELOG.md`；版本级发布记录看本文件。

## 当前版本

```text
0.19.0
```

状态：版本区块 changelog 格式版本

发布日期：2026-04-26

## 版本规则

采用语义化版本：

```text
MAJOR.MINOR.PATCH
```

- `MAJOR`：破坏性变化，例如目录结构、初始化流程、必需文件、项目接入方式发生不兼容变化。
- `MINOR`：新增可复用能力，例如新增模板组、脚本、skill 分类、重要文档流程。
- `PATCH`：修复和小改进，例如措辞优化、提示词优化、模板字段小调整、错别字修复。

## 发布记录

### 0.19.0 - 2026-04-26

版本区块 changelog 格式版本。

包含：

- `templates/docs/07_CHANGELOG.md` 改为版本区块格式，含 [Unreleased] 暂存区和 AI 维护规则注释。
- `templates/docs/10_GIT_WORKFLOW.md` changelog 章节与新格式对齐。
- `templates/AGENTS.md` Version and Changelog Rules 与新格式对齐。
- 更新 PACKAGE_MANIFEST、CHANGELOG、VERSION 和包哈希。

### 0.18.0 - 2026-04-26

gitignore 审查、版本管理与 changelog 强制规则版本。

包含：

- `templates/AGENTS.md` 新增 `.gitignore` 审查规则和 Version and Changelog Rules 章节。
- Task Completion Requirements 中 changelog/version 改为强制要求。
- `templates/docs/10_GIT_WORKFLOW.md` 新增版本管理和 changelog 章节。
- `templates/docs/06_PROGRESS.md` 版本字段默认值设为 `0.1.0`。
- 更新 PACKAGE_MANIFEST、CHANGELOG、VERSION 和包哈希。

### 0.17.0 - 2026-04-26

gitignore 模板与包完整性编码修复版本。

包含：

- 新增 `templates/.gitignore` 通用模板。
- 初始化脚本自动复制 `.gitignore` 到目标项目。
- 修复 `test-package-integrity.ps1` UTF-8 编码解析 bug。
- 更新 PACKAGE_MANIFEST、FILES.zh-CN.md、CHANGELOG、VERSION 和包哈希。

### 0.16.0 - 2026-04-26

变更影响分析、技能解析规则与测试优先规则版本。

包含：

- 新增 `specification/CHANGE_IMPACT_ANALYSIS.md`，定义修改核心逻辑前的静态分析流程和影响报告格式。
- 在 `specification/ENGINEERING_RULES.md` 中新增 Skill Resolution Rule 和 Test-Driven/Test-First 规则。
- 在 `specification/TASKS_TEMPLATE.json` 和 `templates/tasks.json` 中新增 `skill` 和 `test_driven` 字段。
- 在 `templates/AGENTS.md` 中新增 Skill Resolution Rule 章节。
- 更新 PACKAGE_MANIFEST、FILES.zh-CN.md、CHANGELOG、VERSION 和包哈希。

### 0.15.0 - 2026-04-25

源文档分析管道版本。

包含：

- 新增 `specification/SOURCE_DOCS_ANALYSIS.md`，定义源文档分析规则、存放位置、摘要格式和两阶段确认协议。
- 新增 skill：`skills/spec-plan-from-source-docs`，从产品/设计文档自动生成 SPEC、PLAN 和 tasks.json。
- 扩展 `init-agent-project.sh` 和 `init-agent-project.ps1`，新增 `--source-docs` / `-SourceDocs` 参数，初始化时复制源文档到 `docs/source/`。
- 在 `PROMPTS.md` 和 `PROMPTS.zh-CN.md` 中新增"源文档分析"提示词。
- 更新 USAGE、PLAYBOOK、QUICK_REFERENCE、文件索引、skills 索引、specification 索引、manifest、变更记录和包哈希。

说明：

- 源文档分析管道遵循两阶段确认协议：先确认 SPEC（AI 对文档的解读），再确认 PLAN（任务拆分）。两个 gate 都通过后才生成 tasks.json。
- 源文档保留在 `docs/source/` 中作为参考，不应删除。
- tasks.json 确认后，使用长时间运行模式或 `autonomous-coding-loop` skill 执行任务。

### 0.14.3 - 2026-04-25

接管包新鲜度工作流集成版本。

包含：

- 更新 `scripts/refresh-takeover-pack.ps1`。
- 更新 `scripts/refresh-takeover-pack.sh`。
- 更新 README、使用手册、速查和 Playbook，把“复用旧接管包前先跑 freshness 检查”写成默认流程。
- 让 refresh 输出在刷新后自动打印 freshness 检查摘要。
- 更新变更记录、manifest 和包哈希。

说明：

- refresh 仍然只负责生成新接管包；freshness 检查继续保持只读。
- 是否继续信任旧接管包，现在明确要求先通过 `test-takeover-pack-freshness` 再决定。

### 0.14.2 - 2026-04-25

接管包新鲜度检查器版本。

包含：

- 新增 `scripts/test-takeover-pack-freshness.ps1`。
- 新增 `scripts/test-takeover-pack-freshness.sh`。
- 把接管包新鲜度规则落成只读检查命令，对比 source-of-truth 文件和 Git 快照与 manifest 中的存档值。
- 更新 `specification/TAKEOVER_PACK.md`、变更记录、manifest 和包哈希。

说明：

- 新鲜度检查器不会修改接管包、`.gitignore` 或原始事实源文件。
- 年龄仍然只是 warning 信号，stale 仍以事实源漂移和 Git 漂移为主。

### 0.14.1 - 2026-04-25

接管包新鲜度规则版本。

包含：

- 更新 `specification/TAKEOVER_PACK.md`。
- 更新 `specification/GIT_PROJECT_SETUP.md`。
- 更新 `scripts/generate-takeover-pack.ps1`。
- 更新 `scripts/generate-takeover-pack.sh`。
- 为接管包新增基于事实源漂移和 Git 漂移的新鲜度元数据。
- 明确默认 Git 策略：忽略 `takeover-pack/`，除非项目明确需要提交交接生成物。
- 更新变更记录、manifest 和包哈希。

说明：

- 接管包是否过期，优先由事实源变化和 Git 状态变化决定，而不是由年龄单独决定。
- 年龄仍可作为软提醒信号，但不应成为唯一失效标准。

### 0.14.0 - 2026-04-24

接管包刷新版本。

包含：

- 新增 `scripts/refresh-takeover-pack.ps1`。
- 新增 `scripts/refresh-takeover-pack.sh`。
- 正式加入以 readiness 检查为前置的接管包刷新流程，覆盖 `task_closeout`、`model_switch`、`workspace_check` 和手动刷新。
- 把接管包刷新接到现有项目级 / 工作区级健康检查链路，而不是把生成动作继续当作盲目手工步骤。
- 更新 `specification/TAKEOVER_PACK.md`、README、使用手册、速查、Playbook、文件说明索引、manifest、变更记录、进化历史、进化候选池、完整性检查和包哈希。

说明：

- `refresh-takeover-pack` 现在是推荐交接入口；`generate-takeover-pack` 继续保留为底层生成器。
- 刷新脚本仍然不会自动提交，也不会替代原始事实源文件。

### 0.13.0 - 2026-04-24

接管包生成版本。

包含：

- 新增 `specification/TAKEOVER_PACK.md`。
- 新增 `scripts/generate-takeover-pack.ps1`。
- 新增 `scripts/generate-takeover-pack.sh`。
- 正式把“其他模型 / IDE 接手时的接管器”落成生成式接管包：输出 `TAKEOVER_BRIEF.md` 和 `TAKEOVER_MANIFEST.json`。
- 支持项目级接管、工作区级接管、工作区下 `repo` / `system` 聚焦，以及最小读取顺序输出。
- 更新 README、使用手册、速查、Playbook、specification 索引、文件说明索引、manifest、变更记录、进化历史、进化候选池和包哈希。

说明：

- 接管包是生成物，不是新的事实源。
- 原始事实仍然以 `AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`、`docs/`、`tasks.json`、`progress.md`、`workspace.config.json` 和 Git 为准。
- 这版优先保证 PowerShell 路径可用；Bash 入口同步给出，但仍建议在有 `bash` 的环境下做语法复核。

### 0.12.0 - 2026-04-24

工作区配置与健康检查版本。

包含：

- 新增 `specification/WORKSPACE_CONFIG.md`。
- 新增 `scripts/test-workspace-readiness.ps1`。
- 新增 `scripts/test-workspace-readiness.sh`。
- 扩展工作区初始化能力：始终创建 `workspace.config.json`，并正式支持工作区模式。
- 把工作区初始化接到只读健康检查链路，检查工作区模式、工作区文件、repo 路径、Git profile、repo-local Git 身份、系统文档和工作区根目录误放的项目文档。
- 更新 README、使用手册、速查、Playbook、文件说明索引、specification 索引、manifest、变更记录、进化历史和包哈希。

说明：

- `workspace.config.json` 现在是工作区级机器事实源，可供脚本和未来接管器使用。
- 工作区健康检查刻意保持只读，用于在进入子仓库前先验证结构。

### 0.11.0 - 2026-04-24

工作区初始化脚本版本。

包含：

- 新增 `templates/WORKSPACE_AGENTS.md`。
- 新增 `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md`。
- 新增 `scripts/init-agent-workspace.ps1`。
- 新增 `scripts/init-agent-workspace.sh`。
- 将工作区初始化正式落为独立脚本能力，不修改 `init-agent-project` 的职责边界。
- 更新 `specification/WORKSPACE_INITIALIZATION.md`，与脚本当前默认行为保持一致。
- 修正 Bash 包完整性检查脚本，使其优先跟随 `PACKAGE_MANIFEST.json` 而不是旧版本号硬编码。
- 更新 README、使用手册、速查、Playbook、文件说明索引、manifest、变更记录、进化历史和包哈希。

说明：

- 工作区初始化默认只创建 `docs/WORKSPACE_PROJECT_MAP.md`。
- `AGENTS.md` 和 `docs/systems/` 需要显式开关创建，避免把工作区根目录误初始化成项目根目录。

### 0.10.0 - 2026-04-24

工作区初始化规划与进化候选池版本。

包含：

- 新增 `EVOLUTION_BACKLOG.zh-CN.md`。
- 新增 `specification/WORKSPACE_INITIALIZATION.md`。
- 正式把“未来高级能力候选”从主规范中分离，改为进入独立 backlog 管理。
- 正式定义工作区初始化边界：工作区层是可选能力，不等于项目层，也不应默认生成项目级 `docs/00-10`。
- 更新 README、specification 索引、文件说明索引、manifest、变更记录、进化历史和包哈希。

说明：

- 这一版先把规则和边界写清，还没有实现独立的工作区初始化脚本。
- 未来若新增 `init-agent-workspace`，应作为独立能力实现，而不是继续堆进 `init-agent-project`。

### 0.9.3 - 2026-04-24

子代理模板版本。

包含：

- 新增 `specification/SUBAGENT_TEMPLATE.md`。
- 新增可复用子代理模板，强调窄职责、证据驱动和明确交回格式。
- 更新 README、specification 索引、文件说明索引、manifest、变更记录、进化历史和包哈希。

说明：

- 这个模板刻意保持轻量和工具中立。
- 它适合沉淀你自己的项目专项子代理，不适合演变成一个庞杂角色库。

### 0.9.2 - 2026-04-24

上下文检索版本。

包含：

- 新增 `specification/CONTEXT_RETRIEVAL.md`。
- 正式定义分层上下文检索：先入口、再工作集、最后深层背景。
- 新增长期记忆 / 交接文件中的敏感信息边界指导。
- 更新连续性、项目文档体系、安全规范、manifest 和索引。

说明：

- 这一版吸收了持久记忆系统中真正有价值的部分，但不把 SOP 绑定到任何特定插件。
- 读得越多不等于做得越准，目标是“最小充分上下文”。

### 0.9.1 - 2026-04-24

交接模式版本。

包含：

- 新增 `specification/HANDOFF_PATTERNS.md`。
- 新增标准任务交接、QA 通过 / 打回、升级、阶段门禁、Sprint 交接和事故交接模式。
- 明确 `HANDOFF.md` 仍然是项目总状态入口，而事件型交接应使用结构化模式。
- 更新 README、specification 索引、文件说明索引、manifest、变更记录、进化历史和包哈希。

说明：

- 这一版增强了长时间运行、多模型接力和多角色协作下的交接能力，不改变项目初始化模板。
- 默认升级规则正式写清：同一问题连续 3 次失败后停止硬做，进入升级交接。

### 0.9.0 - 2026-04-24

多项目工作区接管版本。

包含：

- 新增 `specification/MULTI_PROJECT_WORKSPACE.md`。
- 新增 `specification/WORKSPACE_PROJECT_MAP_TEMPLATE.md`。
- 新增 `specification/SYSTEM_RELATION_TEMPLATE.md`。
- 正式加入工作区层 / 项目层 / 系统层三层接管模型，覆盖多个独立仓库与前后端分仓系统。
- 更新 README、specification 索引、文件说明索引、manifest、变更记录、进化历史和包哈希。

说明：

- 工作区根目录不自动等于 Git 仓库。
- commit 仍然在具体项目仓库内执行。
- 跨仓协作应通过系统关系文档协调，而不是偷偷塞进某一个仓库的任务文件。

### 0.8.1 - 2026-04-23

命令 allowlist 模板与安全 skill 版本。

包含：

- 新增 `specification/COMMAND_ALLOWLIST_TEMPLATE.md`。
- 新增 skill：`skills/command-allowlist-safety`。
- 新增命令 allowlist 指南，覆盖 deny-by-default、参数级校验、命令分段校验和注入测试覆盖。
- 更新 manifest、文件索引、README、changelog、进化历史、Bash 完整性检查和包哈希。

说明：

- 这一版把命令安全从“规则”提升为“可复用模板 + skill”。
- 允许命令名不等于允许所有参数；高风险命令必须做参数级校验。

### 0.8.0 - 2026-04-23

长时间自动编码循环 skill 版本。

包含：

- 新增 skill：`skills/autonomous-coding-loop`。
- 新增可复用工作流：initializer / coding-agent 分工、持久化任务状态、回归哨兵、每轮单任务执行、验证证据和 Git 交接。
- 更新 skills 索引、manifest、changelog 和包哈希。

说明：

- 这是第一个专门为多轮自主编码沉淀的长运行 harness skill。

### 0.7.3 - 2026-04-23

长时间运行 agent harness 加固补丁版本。

包含：

- 增强 `specification/LONG_RUNNING_AGENT.md`。
- 新增回归哨兵规则：做新任务前先验证 1-2 个已通过的核心路径。
- 新增更严格的任务事实源规则：默认不能删除或降低任务 / 测试，只能更新状态和证据。
- 新增 initializer agent 与 coding agent 分工说明。
- 增强浏览器验证和命令 allowlist 指导。

说明：

- 这一版主要防止长时间自动运行中出现静默回归和任务清单被破坏。

### 0.7.2 - 2026-04-23

统一提示词库对齐补丁版本。

包含：

- 将 `PROMPTS.zh-CN.md` 扩展为中文统一提示词库。
- 将 `PROMPTS.zh-CN.md` 与 `QUICK_REFERENCE.zh-CN.md`、`USAGE.zh-CN.md` 中的五类高频入口对齐。
- 新增中文可复用提示词：日常任务启动、任务完成收尾、失败处理、Git 状态异常、依赖安装失败、测试 / 构建失败、浏览器验证、人工介入、SOP 自我进化。
- 轻量同步 `PROMPTS.md` 的英文提示词结构。
- 更新一页速查、使用手册、文件索引、manifest、changelog、进化历史、Bash 完整性检查和包哈希。

说明：

- `QUICK_REFERENCE.zh-CN.md` 继续作为最短复制入口。
- `PROMPTS.zh-CN.md` 现在作为完整中文可复用提示词库。
- 这是补丁版本，因为它提升提示词一致性，不改变模板、脚本或目标项目初始化行为。

### 0.7.1 - 2026-04-23

一页速查与失败处理补丁版本。

包含：

- 新增 `QUICK_REFERENCE.zh-CN.md`，作为中文一页速查，集中放高频命令和提示词。
- 在 `USAGE.zh-CN.md` 中新增更醒目的五类提示词索引：新项目、旧项目、日常任务、模型失忆 / session 恢复、长时间运行。
- 在 `PLAYBOOK.zh-CN.md` 中新增失败场景处理，覆盖初始化失败、Git 异常、依赖安装失败、测试 / 构建失败、浏览器验证失败、AI 请求人工介入。
- 更新 README、文件索引、manifest、Bash 完整性检查、changelog 和包哈希。

说明：

- 这是补丁版本，因为它提升文档可用性，不改变初始化行为或目标项目模板。
- 失败处理规则强调暂停、记录、交接和人工介入，不允许隐藏失败或降低验收标准。

### 0.7.0 - 2026-04-23

首批 skills 与进化历史版本。

包含：

- 新增 `EVOLUTION_HISTORY.zh-CN.md`，记录包进化原因、采用方案、舍弃方案和后续进化规则。
- 新增 skill：`skills/browser-runtime-verification`。
- 新增 skill：`skills/debugging-error-recovery`。
- 新增 skill：`skills/security-hardening`。
- 新增 skill：`skills/git-versioning-discipline`。
- 新增 skill：`skills/documentation-and-decision-records`。
- 新增 skill：`skills/frontend-ui-quality`。
- 更新 skills 索引、README、文件索引、manifest、changelog 和包哈希。

说明：

- 进化历史是叙事型记录，用来补充 `CHANGELOG.zh-CN.md` 的机械变更记录。
- 首批 skill 吸收了 `agent-skills-main` 中有用的模式，并对齐本包的 `AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`、`tasks.json` 和 `docs/` 工作流。
- 本包不整体镜像外部仓库，只吸收可复用、项目无关的工作流。

### 0.6.0 - 2026-04-23

包哈希校验版本。

包含：

- 新增 `PACKAGE_HASHES.json`，作为 SOP 包文件的 SHA256 哈希清单。
- 新增 Windows 哈希刷新脚本：`scripts/update-package-hashes.ps1`。
- 新增 Linux/macOS 哈希刷新脚本：`scripts/update-package-hashes.sh`。
- 增强 `scripts/test-package-integrity.ps1`，可校验 `PACKAGE_HASHES.json` 与当前文件是否一致。
- 增强 `scripts/test-package-integrity.sh`，在存在 `python3` 时可校验哈希。
- 更新 README、使用手册、文件索引、manifest 和 changelog，补充哈希更新流程。

说明：

- 每次有意修改 SOP 包后，应运行哈希刷新脚本。
- 备份或把 SOP 包视为稳定版本前，应运行包完整性检查。
- 本次用户口头写的是 `0.0.6`；为保持既有语义化版本顺序，实际记录为 `0.6.0`。

### 0.5.0 - 2026-04-23

跨平台清单与完整性检查版本。

包含：

- 新增 `PACKAGE_MANIFEST.json`，作为机器可读包清单。
- 新增 Windows 包完整性检查脚本：`scripts/test-package-integrity.ps1`。
- 新增 Linux/macOS Bash 初始化脚本：`scripts/init-agent-project.sh`。
- 新增 Linux/macOS Bash 接管健康检查脚本：`scripts/test-takeover-readiness.sh`。
- 新增 Linux/macOS Bash 包完整性检查脚本：`scripts/test-package-integrity.sh`。
- 更新 README、使用手册和文件索引，补充 Windows 与 Linux/macOS 两套命令。

说明：

- Windows 使用 PowerShell 脚本。
- Linux/macOS 可以直接使用 Bash 脚本，不要求安装 PowerShell。
- Bash 脚本建议用 `bash ./AI-Coding-Takeover-SOP/scripts/<script>.sh` 方式执行；跨文件系统复制后，如需直接执行，可能需要自行设置可执行权限。
- 备份或把 SOP 包视为稳定版本前，建议先运行包完整性检查。

### 0.4.0 - 2026-04-23

初始化预演版本。

包含：

- 给 `scripts/init-agent-project.ps1` 新增 `-DryRun`。
- 预演会展示目标目录创建、接管文件创建、docs 目录创建、docs 文件创建、完整 SOP 包复制、Git 初始化 / 配置 / 状态检查等计划动作。
- 目标路径不存在时也可以预演。
- 预演不会创建目录、复制文件、初始化 Git 或修改 Git 配置。
- 更新 README、使用手册和文件索引，补充预演命令。

说明：

- 接手旧项目、中途项目、状态不明项目之前，建议先用 `-DryRun` 预览。
- 与 `0.3.0` 的接管健康检查流程保持兼容。

### 0.3.0 - 2026-04-23

项目接管健康检查版本。

包含：

- 新增 `scripts/test-takeover-readiness.ps1`。
- 检查必需接管文件、推荐文档、AI Workbook 安全门禁、任务 JSON 结构、Git 状态、SOP 包是否存在、安全规范是否可用、handoff/report 字段和常见敏感文件跟踪风险。
- 支持 `-RequirePackage`、`-FailOnWarning` 和 `-Json`。
- 初始化脚本执行完成后会提示运行接管健康检查。
- 更新 README、使用手册和文件索引，补充健康检查命令。

说明：

- 该脚本只读检查目标项目，不修改项目文件。
- 这一版让新项目接入、旧项目接管、模型/工具恢复前的状态确认更自动化。

### 0.2.1 - 2026-04-23

安全入口统一补丁版本。

包含：

- 明确 `PERMISSIONS_AND_SAFETY.md` 是安全与权限边界的唯一权威入口。
- 在工程规则、长时间运行 agent、Git、审查清单等规范顶部增加安全规范引用。
- 在项目 agent 模板中加入首次接管启动指令。
- 在 AI Workbook 模板中加入接管前强制检查。
- 增强审查清单，检查未说明的 TODO、stub、mock-only 逻辑和未完成路径。
- 补充最小权限、基础设施变更、受保护分支和外部泄露边界。

说明：

- 本次没有新增单独的 `SECURITY_BOUNDS.md`，避免形成重复权威入口。
- 与 `0.2.0` 的包结构保持兼容。

### 0.2.0 - 2026-04-23

安全与验收增强版本。

包含：

- 新增集中式权限与安全规范。
- 明确文件和命令的权限边界。
- 明确安全检查清单和任务验收门禁。
- 明确人工介入触发条件。
- 明确环境隔离规则。
- 增强任务模板字段，加入权限等级、运行环境、人工介入、验证证据、提交要求。
- 增强工作汇报表，加入安全 / 权限审计区。

说明：

- 这一版更适合旧项目接管、模型切换、长时间自动编码循环。
- 与 `0.1.0` 的目录结构保持兼容。

### 0.1.0 - 2026-04-23

第一个稳定的本地可复用 AI 编码接管 SOP 包。

包含：

- 包介绍和使用文档。
- 中文 README、完整介绍、使用手册、场景化操作手册、文件索引。
- SOP 包自身维护规则。
- SOP 自我进化规则。
- 常用提示词。
- 工程规则、连续性恢复、项目文档体系、Git、长时间运行 agent、审查清单等规范。
- 项目初始化模板。
- PowerShell 项目初始化脚本。
- skills 目录和 skill 模板。

说明：

- 这是第一版稳定包形态。
- 后续应通过真实项目使用持续优化。
- 所有文档都是活文档，允许持续进化。

## 下一版本候选

潜在 `0.17.0` 改进：

- 增加第一个技术栈专用 skill（如 Laravel、Next.js、Vue、Supabase）。
- 将 `tasks.schema.json` 接入 readiness 检查，实现自动化任务格式校验。
- 优化 `ENGINEERING_RULES.md` 中"~100 行"阈值，改为按语言区分的可配置规则。
- 将已采纳的候选池条目（EB-001、EB-007、EB-008、EB-009）归档到独立历史区。
