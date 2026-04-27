# AI-Coding-Takeover-SOP

`AI-Coding-Takeover-SOP` 是一套可复用的 **AI 编码项目接管 SOP 包**。

当你希望 AI 接手一个新项目、旧项目、半途项目，或者需要在 Codex、Gemini、Claude Code 等不同模型/工具之间切换时，可以把这套 SOP 放进项目，让 AI 按统一流程恢复上下文、拆任务、写代码、验证、记录、提交和交接。

快速入口：

- `QUICK_START.zh-CN.md`：5 分钟快速上手
- `QUICK_REFERENCE.zh-CN.md`：一页速查
- `SKILLS_USAGE.zh-CN.md`：Skills 使用手册
- `INTRO.zh-CN.md`：完整介绍
- `FILES.zh-CN.md`：文件索引
- `VERSION.zh-CN.md`：版本记录
- `CHANGELOG.zh-CN.md`：变更记录

如果需要英文文档，对应入口为：

- `README.md`
- `QUICK_START.md`
- `QUICK_REFERENCE.md`
- `SKILLS_USAGE.md`
- `VERSION.md`
- `CHANGELOG.md`

## 一句话说明

这套包让 AI 从“会写代码”升级为“能接管项目、恢复上下文、执行小任务、验证结果、记录状态、提交 Git、支持换模型继续干活”的工程化协作系统。

## 它解决的问题

- 新 AI session 没有上下文
- 换模型后不知道项目做到哪里
- 中途接手旧项目时容易乱改代码
- AI 写完代码不更新文档、不做工作汇报
- 长时间运行后任务状态丢失
- 多个 AI 工具接力时互相覆盖
- 缺少统一的 Git、handoff、progress、report 规范
- 单一 `HANDOFF.md` 难以覆盖 QA 打回、升级、事故和阶段门禁等交接场景
- 缺少明确的权限边界、安全检查、验收门禁和人工介入条件
- 缺少适合长时间自动编码的 harness 规则，以及命令 allowlist 模板和测试思路
- 有产品/设计文档却不知道怎么让 AI 自动分析、规划任务并经人工确认后执行
- 一个工作区里同时有多个独立项目、前后端分仓项目时，AI 容易混淆边界
- AI 容易一次性读满所有文档，导致上下文浪费、重点丢失，甚至把敏感信息写进长期记录
- 模型或编辑器切换时，新的 AI 往往还要从头重扫工作区和项目文档

## 推荐先读

首次使用建议按这个顺序：

1. `QUICK_REFERENCE.zh-CN.md`
2. `QUICK_START.zh-CN.md`
3. `USAGE.zh-CN.md`
4. `PLAYBOOK.zh-CN.md`
5. `FILES.zh-CN.md`

如果你要维护这套 SOP 包本身，再加读：

1. `SOP_AGENTS.zh-CN.md`
2. `EVOLUTION.zh-CN.md`
3. `EVOLUTION_HISTORY.zh-CN.md`
4. `EVOLUTION_BACKLOG.zh-CN.md`

## 快速开始

从父工作区初始化一个项目：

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

带产品/设计文档初始化：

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
```

## 工作区模式

如果你要管理多个相关项目，例如前端 + 后端：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

检查工作区路由是否健康：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

## 切换模型前的推荐动作

在切换模型或编辑器前，先刷新接管包：

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger model_switch
```

如果要先判断现有接管包是否过期：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

## 这套包包含什么

- 项目级 `AGENTS.md` 入口
- 工作区 / 项目 / 系统 三层接管模型
- 标准 `docs/00-10` 文档体系
- 文件化 handoff 和进度恢复
- QA、升级、阶段门禁、事故交接模板
- 分层上下文读取规则
- 长时间运行 agent 的任务状态管理
- Git 初始化和提交规范
- 面向人的工作报告
- 权限边界、安全检查、验收门禁和人工介入规则
- 本地 `skills/` 目录，用于沉淀项目无关的可复用工作流
- 子代理模板和技能评估能力
- 源文档分析流程：从产品/设计文档生成 SPEC、PLAN、`tasks.json`
- 命令 allowlist 模板
- 多项目工作区和系统关系模板
- `workspace.config.json` 机器可读约定
- 接管包生成、刷新和新鲜度检查
- 第一个栈专项 skill：Laravel + Filament 接管流程

## 核心规则

不要依赖对话记忆。

重要状态必须写进：

- `HANDOFF.md`
- `WORK_REPORT.md`
- `docs/06_PROGRESS.md`
- `docs/07_CHANGELOG.md`
- `docs/08_TECH_NOTES.md`
- `tasks.json`
- `progress.md`
- Git 提交

## 文档会演进

这套包里的所有文档都是活文档。

当真实项目暴露出更好的工作流、更安全的边界、更清晰的模板或新的可复用 skill 时，就应该更新这套包，而不是把它当作冻结规范。
