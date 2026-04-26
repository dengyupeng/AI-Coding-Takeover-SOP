# 使用手册

这份文档说明如何在新项目或已有项目中使用 `AI-Coding-Takeover-SOP`。

如果你只想复制最常用的命令和提示词，先看 `QUICK_REFERENCE.zh-CN.md`。

如果你想按具体场景执行，例如“新项目来了”“接手已有项目”“开始任务”“完成任务”“模型切换”“长时间运行”，优先看 `PLAYBOOK.zh-CN.md`。

## 先看哪个文档

如果你是第一次使用，按这个顺序看：

1. `QUICK_REFERENCE.zh-CN.md`：一页速查，直接复制高频命令和提示词。
2. `USAGE.zh-CN.md`：了解这套 SOP 怎么用。
3. `PLAYBOOK.zh-CN.md`：按具体场景执行。
4. `templates/AGENTS.md`：了解复制进项目后的项目级规则。
5. `SOP_AGENTS.md`：只有维护 SOP 包本身时才看。
6. `EVOLUTION.md`：当你要让 SOP 自我进化时看。

如果你已经在具体项目里工作，优先看项目根目录的：

```text
AGENTS.md
docs/00_AI_WORKBOOK.md
HANDOFF.md
WORK_REPORT.md
```

不要在日常项目开发中反复读 SOP 包的所有文档。

这句话的意思不是“不再使用 SOP 包”，而是要区分“通用规则”和“项目上下文”：

- `AI-Coding-Takeover-SOP/` 是通用工具包，负责初始化、接管、恢复、校验、自我进化和沉淀 skills。
- 项目根目录的 `AGENTS.md`、`docs/00_AI_WORKBOOK.md`、`HANDOFF.md`、`WORK_REPORT.md` 才是日常开发入口。
- 日常任务优先读项目自己的入口文件，因为里面记录的是当前项目阶段、技术栈、风险、任务和最近决策。
- 只有在初始化项目、接手旧项目、模型失忆恢复、维护 SOP 包、或需要某个专项 skill 时，才读取 SOP 包中的相关文档。

简单判断：

| 场景 | 应该读什么 |
| --- | --- |
| 第一次使用 SOP 包 | `README.zh-CN.md`、`QUICK_REFERENCE.zh-CN.md`、`USAGE.zh-CN.md`、`PLAYBOOK.zh-CN.md` |
| 已把 SOP 包复制进新项目，准备初始化 | `AI-Coding-Takeover-SOP/USAGE.zh-CN.md`、`AI-Coding-Takeover-SOP/templates/`、初始化脚本 |
| 日常开发一个具体项目 | 项目根目录 `AGENTS.md`、`docs/00_AI_WORKBOOK.md`、`HANDOFF.md`、`WORK_REPORT.md` |
| 中途接手或 session 失忆 | 项目入口文件 + `HANDOFF.md` + 最近 Git 记录；必要时查 `specification/AGENT_CONTINUITY.md` |
| 需要专项能力 | 只读相关 `skills/*/SKILL.md` |
| 维护 SOP 包本身 | `SOP_AGENTS.md`、`EVOLUTION.md`、`PACKAGE_MANIFEST.json`、`CHANGELOG.md` |

这样做的原因是：SOP 包是“规范和工具”，项目文档是“当前事实”。日常开发反复通读整包会浪费上下文，还可能让 AI 把通用规则误当成当前项目事实。

## 五个高频提示词索引

这五个入口覆盖最常见的启动场景。更短的一页版见 `QUICK_REFERENCE.zh-CN.md`，完整提示词库见 `PROMPTS.zh-CN.md`。

### 1. 新项目

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改业务代码。
请检查 HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md、
git status 和最近 5 条 commit。
然后输出项目接管摘要：项目类型、技术栈、当前阶段、未提交改动、风险、阻塞和最安全的下一步任务。
```

### 1b. 有产品/设计文档的新项目

如果初始化时用了 `--source-docs` / `-SourceDocs`，源文档已在 `docs/source/` 中：

```text
这是一个新项目，产品/设计文档已放在 docs/source/ 中。
请先读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。不要修改业务代码。
然后读取 docs/source/ 中的所有文件。
如果项目中存在 AI-Coding-Takeover-SOP/skills/spec-plan-from-source-docs/SKILL.md，请读取并按照其流程执行。
如果不存在，请按以下流程操作：
1. 分析所有源文档，生成 docs/source/ANALYSIS_SUMMARY.md。
2. 根据分析结果填写 SPEC.md 草稿，信息不足处标记 [NEEDS CLARIFICATION]。
3. 展示 SPEC 草稿、假设列表和开放问题，等待我确认。
4. 确认后，拆分为 PLAN.md 草稿（小任务、可验证、单 session 可完成）。
5. 展示 PLAN 草稿，等待我确认。
6. 确认后，生成 tasks.json，填充 docs/01-03，更新 HANDOFF.md 和 WORK_REPORT.md，提交。
每一步都需要等待我确认后再进入下一步。
```

### 2. 旧项目

```text
你正在接手一个已有项目。不要直接改代码。
请先读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并查看 git status 和最近 5 条 commit。
然后汇报项目类型、技术栈、当前阶段、未提交改动、已知风险、阻塞和最安全的下一步。
```

### 3. 日常任务

```text
请读取 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json（如果存在）、docs/06_PROGRESS.md 和 docs/08_TECH_NOTES.md。
选择一个最小、低风险、可验证的任务。
开始前请说明：目标、涉及文件、不涉及范围、验证方式、回滚方式。
未经确认不要扩大范围。
```

### 4. 模型失忆 / session 恢复

```text
你正在恢复一个中断的 AI 编码会话。不要凭记忆继续。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
progress.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，
然后检查 git status 和最近 5 条 commit。
请总结当前状态、未提交改动、最近验证结果、风险和下一步建议。
```

### 5. 长时间运行

```text
请读取 AGENTS.md、HANDOFF.md、tasks.json、progress.md 和 docs/06_PROGRESS.md。
领取下一个 pending 且未阻塞的任务。
只实现这个任务，完成验证，更新记录，提交 commit，并汇报 commit hash。
```

## 最短路径速查

### 工作区层

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

如果想先预览工作区初始化动作：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

Linux/macOS / Bash：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir
```

始终会创建：

```text
workspace.config.json
```

模式决定其余默认输出：

```text
single_project               -> workspace.config.json
multi_project_independent    -> workspace.config.json + docs/WORKSPACE_PROJECT_MAP.md
multi_project_systems        -> workspace.config.json + AGENTS.md + docs/WORKSPACE_PROJECT_MAP.md + docs/systems/
```

可选开关仍可显式追加：

```text
AGENTS.md
docs/systems/
```

编辑完 `workspace.config.json` 后，建议先跑一次工作区级健康检查，再进入子仓库：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-workspace-readiness.sh --workspace-path ./Code
```

检查内容包括：

- `workspace.config.json` 是否可解析
- 工作区模式和 `workspace_layer` 是否一致
- `AGENTS.md`、`docs/WORKSPACE_PROJECT_MAP.md`、`docs/systems/` 是否齐全
- repo 路径、Git profile、repo-local Git 身份是否匹配
- `takeover_enabled` 的 repo 是否具备最小项目级入口
- 是否把项目级 `docs/00-10` 错放在工作区根目录

任务收尾、模型 / 编辑器切换前，或工作区层准备交接时，推荐优先刷新接管包。刷新脚本会先跑 readiness 检查，再生成最新接管包：

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger task_closeout
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger model_switch
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger task_closeout
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./Code --focus-repo your-project --trigger model_switch
```

默认输出：

```text
takeover-pack/TAKEOVER_BRIEF.md
takeover-pack/TAKEOVER_MANIFEST.json
```

如果你准备复用一个在后续本地修改或新 commit 之后留下来的旧接管包，先检查 freshness：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-pack-freshness.sh --target-path ./your-project
```

建议切换模型或 IDE 时先让新的 AI 读取：

1. `TAKEOVER_BRIEF.md`
2. 按 `TAKEOVER_MANIFEST.json` 的 `read_order` 增量读取

如果你明确想跳过 readiness 检查，或要把生成动作嵌入别的自动化，再直接调用底层生成器：

```powershell
.\AI-Coding-Takeover-SOP\scripts\generate-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project
```

### 新项目

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

如果想先预览初始化动作：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
```

Linux/macOS / Bash：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
```

如果有产品/设计文档，加 `-SourceDocs` / `--source-docs`：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -SourceDocs C:\path\to\design-docs
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --source-docs /path/to/design-docs
```

先跑一次接管健康检查：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project
```

然后对 AI 说：

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改代码。
请输出项目接管摘要，并给出最安全的下一步任务。
```

### 已有项目

先把 `AI-Coding-Takeover-SOP/` 复制进项目根目录，或从父级工作区运行初始化脚本。

再检查接管条件：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

然后对 AI 说：

```text
你正在接手一个已有项目。不要直接改代码。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并查看 git status 和最近 5 条 commit。
然后输出接管摘要和最安全的下一步。
```

### 继续做下一个任务

```text
请读取 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json（如果存在）、docs/06_PROGRESS.md。
选择一个最小、低风险、可验证的任务。
先说明目标、涉及文件、不涉及范围、验证方式和回滚方式。
```

### 任务完成收尾

```text
请收尾当前任务。
运行相关验证，更新 HANDOFF.md、WORK_REPORT.md、必要的 docs 文档、tasks.json/progress.md（如果使用）。
然后查看 git status 和 git diff --stat，提交 commit。
最后汇报改动范围、验证结果、commit hash、未验证项和下一步建议。
```

### 不知道当前属于哪种情况

```text
请先进入 AI Coding Takeover 模式。
不要直接改代码。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
WORK_REPORT.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，
并检查 git status 和最近 5 条 commit。
然后告诉我：当前阶段、风险、阻塞、未提交改动、最安全的下一步任务。
```

## 核心思想

`AI-Coding-Takeover-SOP` 是一套 AI 接管编码项目的标准流程包。

它默认承认几个现实问题：

- AI 可能丢失上下文。
- 模型或工具可能切换，例如 Codex、Gemini、Claude Code 来回切换。
- 项目可能是中途接手，不一定从零开始。
- 工作状态必须靠文件和 Git 恢复，而不是靠对话记忆。
- 所有文档都会随着真实项目实践持续进化。

## 三类 AGENTS 文件的区别

这套 SOP 里会出现三类 AGENTS 文件，它们职责不同，不能混用。

### 1. 工作区级 `AGENTS.md`

示例：

```text
E:\2026\Code\AGENTS.md
```

作用：告诉当前整个工作区里的 AI，规范源在哪里。

它通常只在你的本地工作区存在，不一定复制进每个项目。

### 2. SOP 包维护规则 `SOP_AGENTS.md`

路径：

```text
AI-Coding-Takeover-SOP/SOP_AGENTS.md
```

作用：约束 AI 如何维护和进化 `AI-Coding-Takeover-SOP` 这个包本身。

比如：

- 什么内容可以进入 SOP 包。
- 什么内容不能进入 SOP 包。
- 如何沉淀通用 skill。
- 如何更新 `CHANGELOG.md`。

### 3. 项目级模板 `templates/AGENTS.md`

路径：

```text
AI-Coding-Takeover-SOP/templates/AGENTS.md
```

作用：初始化项目时复制到目标项目根目录，变成：

```text
your-project/AGENTS.md
```

这是 AI 接管具体项目时真正读取的项目级入口。

它告诉 AI：

- 先读哪些项目文档。
- 如何更新 `HANDOFF.md`。
- 如何更新 `WORK_REPORT.md`。
- 如何提交 Git。
- 每个任务完成后要更新哪些记录。

简单记：

```text
工作区 AGENTS.md       -> 当前工作区入口
SOP_AGENTS.md          -> 维护 SOP 包本身
templates/AGENTS.md    -> 复制到项目根目录，接管具体项目
```

## 推荐使用方式

### 方式一：从外部初始化项目

适合 `AI-Coding-Takeover-SOP` 放在父级工作区中，只用它初始化目标项目。

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project
```

如果只是想预览，不写入任何文件：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -DryRun
```

执行后，目标项目会生成：

```text
AGENTS.md
HANDOFF.md
WORK_REPORT.md
tasks.json
progress.md
docs/00_AI_WORKBOOK.md
docs/01_PRODUCT_SPEC.md
...
docs/10_GIT_WORKFLOW.md
```

### 方式二：把完整 SOP 包复制进项目

适合目标项目需要自带完整 SOP 包，方便以后脱离父级工作区独立使用。

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage
```

目标项目会包含：

```text
AI-Coding-Takeover-SOP/
AGENTS.md
HANDOFF.md
WORK_REPORT.md
tasks.json
progress.md
docs/
```

> **注意**：`-CopyPackage` / `--copy-package` 会复制整个 SOP 包，包括 `PACKAGE_HASHES.json`。如果在项目内修改了 SOP 包文件，应运行项目内包的 `scripts/update-package-hashes` 来同步哈希，或针对项目外的原始包运行 `test-package-integrity`。复制后的 `PACKAGE_HASHES.json` 反映的是复制时刻的哈希状态。

### 方式三：同时初始化 Git

适合新项目，或者还没有 Git 的旧项目。

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

脚本会检查 Git 仓库，并在缺少项目级 Git 用户配置时设置默认值。

加 `-DryRun` 时，脚本只输出计划动作，不创建目录、不复制文件、不修改 Git 配置：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
```

### 方式三b：带产品/设计文档初始化

适合有现成产品文档、功能设计文档（PRD、产品说明、功能设计、API 契约、用户故事等）的新项目。AI 会分析文档、生成结构化计划，经人工确认后逐个执行任务。

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -SourceDocs C:\path\to\design-docs
```

Linux/macOS / Bash：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --source-docs /path/to/design-docs
```

脚本会把指定路径下的所有文件复制到目标项目的 `docs/source/` 中。初始化完成后，使用"有产品/设计文档的新项目"提示词（见上方 1b）启动源文档分析流程。

分析流程遵循两阶段确认协议：先确认 SPEC（AI 对文档的解读是否正确），再确认 PLAN（任务拆分是否合理）。两个 gate 都通过后才生成 tasks.json。详见 `specification/SOURCE_DOCS_ANALYSIS.md` 和 `skills/spec-plan-from-source-docs/SKILL.md`。

### 方式四：接管前健康检查

适合新项目初始化后、旧项目接手前、模型切换恢复前执行。

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project
```

如果要求目标项目必须自带完整 SOP 包：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project -RequirePackage
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project --require-package
```

如果要给自动化流程读取 JSON：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project -Json
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project --json
```

检查内容包括：

- `AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`、`tasks.json`、`progress.md` 和核心 `docs/` 是否存在。
- `AGENTS.md` 是否引用 workbook、handoff、work report 和安全边界。
- `docs/00_AI_WORKBOOK.md` 是否包含接管前检查、权限边界、验收门禁、人工介入和环境隔离。
- `tasks.json` 是否可解析，任务字段是否包含验收、验证证据、权限等级、环境、人工介入和提交要求。
- Git 是否初始化、工作区是否有未提交改动、是否有初始 commit。
- 是否能找到 `PERMISSIONS_AND_SAFETY.md`。
- `WORK_REPORT.md` 和 `HANDOFF.md` 是否包含后续接力所需字段。
- 常见敏感文件是否被 Git 跟踪。

退出码：

- `0`：可接管，或只有警告。
- `1`：存在错误，不建议直接接管。
- 加 `-FailOnWarning` 时，只要有警告也返回 `1`。

### 方式五：检查 SOP 包自身完整性

备份、复制、发布一个稳定版本前，先检查 SOP 包自身是否完整。

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

Linux/macOS / Bash：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-package-integrity.sh --package-path ./AI-Coding-Takeover-SOP
```

检查内容包括：

- `PACKAGE_MANIFEST.json` 是否存在且版本一致。
- 必需文件和目录是否齐全。
- 关键 JSON 模板是否可解析。
- PowerShell / Bash 脚本是否能做语法解析。
- 是否出现重复安全权威入口，例如 `SECURITY_BOUNDS.md`。

需要给自动化流程读取时，增加 `-Json` 或 `--json`。

### 方式六：更新 SOP 包哈希

当你修改了 SOP 包中的文档、模板、脚本或 manifest 后，需要重算哈希，否则完整性检查会提示 hash mismatch。

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

Linux/macOS / Bash：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/update-package-hashes.sh --package-path ./AI-Coding-Takeover-SOP
```

推荐流程：

```text
修改 SOP -> 更新 VERSION/CHANGELOG/FILES -> 运行 update-package-hashes -> 运行 test-package-integrity
```

## 初始化后第一次 AI 提示词

项目初始化完成后，在目标项目根目录开启新 AI 会话，使用：

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改代码。
请检查 HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md、
git status 和最近提交记录。
然后输出项目接管摘要：当前阶段、技术栈、未提交改动、风险、阻塞和最安全的下一步任务。
```

## 已经把 SOP 包复制进项目根目录后，第一次怎么执行

如果你已经手动把整个目录复制进项目根目录，例如：

```text
your-project/
  AI-Coding-Takeover-SOP/
```

那么第一次不要直接让 AI 改代码。先让 AI 执行接管初始化。

### 第一步：让 AI 阅读 SOP 使用手册

在项目根目录开启 AI 会话，输入：

```text
当前项目根目录已经包含 AI-Coding-Takeover-SOP。
请先阅读 AI-Coding-Takeover-SOP/USAGE.zh-CN.md 和 AI-Coding-Takeover-SOP/README.md。
不要修改业务代码。
请检查当前项目是否已经存在 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json、progress.md 和 docs/00-10 文档。
然后告诉我缺少哪些接管文件，并给出初始化计划。
```

### 第二步：让 AI 初始化接管文件

如果项目还没有接管文件，让 AI 执行：

```text
请根据 AI-Coding-Takeover-SOP/templates/ 中的模板，为当前项目补齐 AI 接管文件：
AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json、progress.md，以及 docs/00-10 文档。
不要覆盖已有文件；如果已有文件，请先说明差异并询问是否合并。
完成后检查 git status，并汇报创建了哪些文件。
```

也可以直接运行脚本：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath .
```

如果还要初始化 Git：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath . -InitGit
```

### 第三步：让 AI 做第一次项目接管摘要

接管文件存在后，再输入：

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改代码。
请检查 HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md、
git status 和最近 5 条 commit。
然后输出项目接管摘要：项目类型、技术栈、当前阶段、未提交改动、风险、阻塞和最安全的下一步任务。
```

### 第四步：确认后再开始开发

只有当接管摘要清楚、风险可控、下一步任务明确后，才让 AI 开始做具体任务。

建议提示词：

```text
基于刚才的接管摘要，请只执行最安全的下一个小任务。
开始前说明目标、涉及文件、不涉及范围、验证方式和回滚方式。
完成后更新 HANDOFF.md、WORK_REPORT.md、必要的 docs 文档，并提交 Git commit。
```

## 日常 AI 会话启动

普通开发会话使用：

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。
从 HANDOFF.md 和 docs/06_PROGRESS.md 恢复上下文。
汇报当前阶段、最近工作、阻塞和最安全的下一步任务。
```

日常会话默认不要求 AI 通读 `AI-Coding-Takeover-SOP/` 下的所有文档。只有当项目入口文件引用了某份 SOP 规范，或当前任务需要某个专项 skill 时，再按需读取最小相关文件。

## 中途接手项目

如果项目不是从零开始，或者你不确定当前状态，先不要让 AI 改代码。

使用：

```text
你正在接手一个已有项目。不要直接改代码。
请先读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并查看 git status 和最近 5 条 commit。
然后汇报项目类型、技术栈、当前阶段、未提交改动、已知风险、阻塞和最安全的下一步。
```

## Session 失效或模型失忆

当对话失效、上下文断掉、模型换了，使用：

```text
你正在恢复一个中断的 AI 编码会话。不要凭记忆继续。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
progress.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，
然后检查 git status 和最近 5 条 commit。
请总结当前状态、未提交改动、最近验证结果、风险和下一步建议。
```

## 每次任务完成后必须更新

每个任务完成后，AI 不应该只说“完成了”。必须更新：

- `HANDOFF.md`
- `WORK_REPORT.md`
- `progress.md`，如果使用长时间运行模式
- `tasks.json`，如果使用长时间运行模式
- `docs/06_PROGRESS.md`，当项目进度变化时
- `docs/07_CHANGELOG.md`，当行为、文档或配置变化时
- `docs/08_TECH_NOTES.md`，当有技术决策、风险、踩坑或重要修复时
- Git commit

任务收尾、模型切换或工作区交接前，建议刷新接管包：

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger task_closeout
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger task_closeout
```

## 长时间运行模式

适合让 AI 连续工作多个 session。

流程：

1. 把任务拆进 `tasks.json`。
2. 每轮 AI session 只领取一个 `pending` 且未阻塞的任务。
3. AI 实现、验证、更新状态文件、提交 commit，然后退出。
4. 下一轮 session 重新从文件恢复状态。

常用提示词：

```text
请读取 AGENTS.md、HANDOFF.md、tasks.json、progress.md 和 docs/06_PROGRESS.md。
领取下一个 pending 且未阻塞的任务。
只实现这个任务，完成验证，更新记录，提交 commit，并汇报 commit hash。
```

## 工作汇报

`WORK_REPORT.md` 是给人看的工作事项汇报表。

它和 `progress.md` 不一样：

- `progress.md` 偏 AI 接力日志。
- `HANDOFF.md` 偏模型/工具切换交接。
- `WORK_REPORT.md` 偏人类审阅、日报、周报、审计。

建议每次完成任务后追加：

- 做了什么。
- 涉及哪些模块。
- 验证结果。
- commit hash。
- 风险和下一步。

## SOP 如何进化

所有文档都会进化。

当真实项目中发现可复用经验：

1. 项目细节留在项目里，不要写进通用 SOP。
2. 抽象出通用原则。
3. 更新最小相关 SOP 文件。
4. 如果是重复工作流，沉淀到 `skills/`。
5. 更新 `CHANGELOG.md`。

不要把密钥、客户数据、私有 URL、一次性项目细节写进 SOP 包。

如果你在使用过程中发现手册不清楚、流程缺步骤、提示词不好用，应该立即反向更新 `AI-Coding-Takeover-SOP`：

```text
请把这次项目接管中可复用的经验，抽象成通用规则。
不要写入本项目的业务细节。
请更新 AI-Coding-Takeover-SOP 中最小相关文档、模板、脚本或 skills，并记录到 CHANGELOG.md。
```

## Skill 积累

可复用工作流放到：

```text
skills/
```

当一个流程跨项目反复出现时，就可以沉淀成 skill，例如：

- 接手 Laravel 项目。
- 修复浏览器 E2E 测试环境。
- 安全配置 Supabase。
- 调试登录/session 问题。
- 审核 AI tool schema。

新 skill 从模板开始：

```text
skills/_template/SKILL.md
```

## 安全规则

- 不依赖对话记忆。
- 不覆盖未提交改动。
- 不提交 `.env`、key、token、生产密钥。
- 不执行破坏性 Git 命令，除非用户明确要求。
- 不擅自推翻已确认的技术决策。
- 不让通用 SOP 覆盖项目自己的 `AGENTS.md` 或 `docs/00_AI_WORKBOOK.md`。

接管前建议先运行：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

## 最推荐的实际用法

新项目或旧项目接手时：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

如果有产品/设计文档，加 `-SourceDocs`：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -SourceDocs C:\path\to\design-docs
```

然后开启 AI 会话：

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改代码。
请输出项目接管摘要，并给出最安全的下一步任务。
```

如果初始化时带了源文档，改用"有产品/设计文档的新项目"提示词（见上方 1b）。
