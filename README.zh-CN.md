# AI-Coding-Takeover-SOP

`AI-Coding-Takeover-SOP` 是一套可复用的 **AI 编码项目接管 SOP 包**。

当你希望 AI 接手一个新项目、旧项目、半路项目，或者需要在 Codex、Gemini、Claude Code 等不同模型/工具之间切换时，可以把这套 SOP 放进项目，让 AI 按统一流程恢复上下文、拆任务、写代码、验证、记录、提交和交接。

## 一句话说明

这套包让 AI 从“会写代码”升级为“能接管项目、恢复上下文、执行小任务、验证结果、记录状态、提交 Git、支持换模型继续干活”的工程化协作系统。

## 它解决的问题

- 新 AI session 没有上下文。
- 换模型后不知道项目做到哪里。
- 中途接手旧项目时容易乱改代码。
- AI 写完代码不更新文档、不做工作汇报。
- 长时间运行后任务状态丢失。
- 多个 AI 工具接力时互相覆盖。
- 没有统一的 Git、handoff、progress、report 规范。
- 单一 `HANDOFF.md` 难以覆盖 QA 打回、升级、事故和阶段门禁这些交接场景。
- 缺少明确的权限边界、安全检查、验收门禁和人工介入条件。
- 缺少适合长时间自动编码的 harness 规则，以及命令 allowlist 模板和测试思路。
- 有产品/设计文档但不知道怎么让 AI 自动分析、规划任务并经人工确认后执行。
- 一个工作区里同时有多个独立项目、前后端分仓项目时，AI 容易混淆边界。
- AI 容易一次性读满所有文档，导致上下文浪费、重点丢失，甚至把敏感信息写进长期记录。
- 模型或编辑器切换时，新的 AI 往往还要从头重扫工作区和项目文档。
- 接管包生成后如果长期不刷新，很快又会过期。

## 推荐先读

- `QUICK_REFERENCE.zh-CN.md`：一页速查，高频命令和提示词。
- `FILES.zh-CN.md`：文件说明索引。
- `INTRO.zh-CN.md`：完整中文介绍。
- `USAGE.zh-CN.md`：中文使用手册。
- `PLAYBOOK.zh-CN.md`：按场景执行的操作手册。
- `EVOLUTION_HISTORY.zh-CN.md`：SOP 包进化历史和关键取舍。
- `EVOLUTION_BACKLOG.zh-CN.md`：未来能力候选池。
- `VERSION.md`：版本记录。
- `VERSION.zh-CN.md`：中文版本记录。

## 快速开始

从父级工作区初始化一个项目：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project
```

初始化前预览会创建和跳过哪些文件：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
```

把完整 SOP 包也复制进项目：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage
```

同时初始化 Git：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

带产品/设计文档初始化（AI 会分析文档、生成 SPEC/PLAN，经人工确认后生成 tasks.json）：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -SourceDocs C:\path\to\design-docs
```

检查项目是否已具备 AI 接管条件：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS 使用 Bash：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project
bash ./AI-Coding-Takeover-SOP/scripts/test-package-integrity.sh --package-path ./AI-Coding-Takeover-SOP
```

初始化工作区层文档：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

预演工作区初始化：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

检查工作区层是否已具备稳定接管条件：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

为其他模型或编辑器刷新接管包：

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger model_switch
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger workspace_check
```

如果接管包生成后又发生了本地修改或新的 commit，先检查 freshness 再决定是否继续复用：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir
bash ./AI-Coding-Takeover-SOP/scripts/test-workspace-readiness.sh --workspace-path ./Code
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger model_switch
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-pack-freshness.sh --target-path ./your-project
```

更新 SOP 包后重算哈希：

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/update-package-hashes.sh --package-path ./AI-Coding-Takeover-SOP
```

## 初始化后第一次提示词

在目标项目根目录开启 AI 会话：

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改代码。
请检查 HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md、
git status 和最近 5 条 commit。
然后输出项目接管摘要：项目类型、技术栈、当前阶段、未提交改动、风险、阻塞和最安全的下一步任务。
```

## 包结构

```text
AI-Coding-Takeover-SOP/
  README.md                 -> 英文快速入口
  README.zh-CN.md           -> 中文快速入口
  QUICK_REFERENCE.zh-CN.md  -> 中文一页速查
  FILES.zh-CN.md            -> 文件说明索引
  INTRO.zh-CN.md            -> 中文介绍
  EVOLUTION_HISTORY.zh-CN.md -> 包进化历史
  EVOLUTION_BACKLOG.zh-CN.md -> 未来能力候选池
  USAGE.zh-CN.md            -> 中文使用手册
  PLAYBOOK.zh-CN.md         -> 中文场景化操作手册
  SOP_AGENTS.md             -> 维护 SOP 包自身的规则
  SOP_AGENTS.zh-CN.md       -> SOP 包维护规则中文版
  EVOLUTION.md              -> SOP 自我进化规则
  EVOLUTION.zh-CN.md        -> SOP 自我进化规则中文版
  PROMPTS.md                -> 常用提示词
  PROMPTS.zh-CN.md          -> 中文常用提示词
  PACKAGE_MANIFEST.json     -> 机器可读包清单
  PACKAGE_HASHES.json       -> 包文件 SHA256 哈希清单
  VERSION.md                -> 版本记录
  VERSION.zh-CN.md          -> 中文版本记录
  CHANGELOG.md              -> 变更记录
  CHANGELOG.zh-CN.md        -> 中文变更记录
  specification/            -> 通用规范
  templates/                -> 初始化项目和工作区用模板
  scripts/                  -> Windows/Linux 项目初始化、工作区初始化、接管包生成/刷新、预演、健康检查、完整性检查和哈希更新脚本
  skills/                   -> 可积累的通用技能，当前已含首批高频 skill、长时间自动编码循环、命令 allowlist 安全和源文档分析 skill
```

## 初始化后目标项目结构

```text
project-root/
  AGENTS.md
  HANDOFF.md
  WORK_REPORT.md
  tasks.json
  progress.md
  docs/
    00_AI_WORKBOOK.md
    01_PRODUCT_SPEC.md
    02_REQUIREMENTS.md
    03_TECH_DESIGN.md
    04_API_SPEC.md
    05_DATA_MODEL.md
    06_PROGRESS.md
    07_CHANGELOG.md
    08_TECH_NOTES.md
    09_DEPLOY_GUIDE.md
    10_GIT_WORKFLOW.md
```

## 三类 AGENTS 文件

不要混淆：

- 工作区 `AGENTS.md`：告诉当前工作区 AI，SOP 包在哪里。
- `SOP_AGENTS.md`：维护 `AI-Coding-Takeover-SOP` 包本身时使用。
- `templates/AGENTS.md`：复制到目标项目根目录，成为项目级 AI 入口。

## 分层上下文检索

现在这套 SOP 明确要求：

- 先读入口文件
- 再读当前任务工作集
- 最后才读深层背景文档

对应规范见：

- `specification/CONTEXT_RETRIEVAL.md`
- `specification/TAKEOVER_PACK.md`

## 子代理模板

如果后续要沉淀自己的专项子代理，可使用：

- `specification/SUBAGENT_TEMPLATE.md`

## 多项目工作区

如果你的 `Code/` 这类目录下面同时挂着多个项目，不要把它当成单一项目仓库。

现在这套 SOP 额外支持三层接管：

- 工作区层：管理项目地图和系统关系
- 项目层：单个仓库自己的接管文件、Git 和日常任务
- 系统层：前后端分仓或多仓系统的联调关系

其中工作区层现在有两个固定入口：

- `workspace.config.json`：机器可读事实源，给脚本和后续接管器使用
- `docs/WORKSPACE_PROJECT_MAP.md`：人类可读地图，给 AI 和维护者快速理解使用

对应规范见：

- `specification/WORKSPACE_CONFIG.md`
- `specification/WORKSPACE_INITIALIZATION.md`
- `specification/MULTI_PROJECT_WORKSPACE.md`
- `specification/WORKSPACE_PROJECT_MAP_TEMPLATE.md`
- `specification/SYSTEM_RELATION_TEMPLATE.md`

## 核心规则

不要依赖对话记忆。

关键状态必须写入：

- `HANDOFF.md`
- `WORK_REPORT.md`
- `docs/06_PROGRESS.md`
- `docs/07_CHANGELOG.md`
- `docs/08_TECH_NOTES.md`
- `tasks.json` / `progress.md`
- Git commit

## 文档会持续进化

这套 SOP 不是一次性文档。

当真实项目暴露出更好的流程、更安全的边界、更清晰的模板或可复用技能时，应更新本包。

进化流程：

```text
项目经验 -> 抽象通用规则 -> 更新 SOP/模板/提示词 -> 必要时新增 skill -> 更新 CHANGELOG
```

## 更多文档

- `QUICK_REFERENCE.zh-CN.md`：一页速查，高频命令和提示词。
- `INTRO.zh-CN.md`：中文完整介绍。
- `USAGE.zh-CN.md`：中文使用手册。
- `PLAYBOOK.zh-CN.md`：场景化操作手册。
- `EVOLUTION.md`：如何让 SOP 自我进化。
- `EVOLUTION_BACKLOG.zh-CN.md`：未来能力候选池。
- `skills/README.md`：如何沉淀自己的 skills。
