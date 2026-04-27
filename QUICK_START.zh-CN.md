# 快速开始

在 **5 分钟内** 让 AI 编码助手接管你的项目。

## 前提条件

- PowerShell 5.1+（Windows）或 Bash 4+（Linux/macOS）
- Git（可选但推荐）
- 一个你希望 AI 工作的项目目录

## 第 1 步：拿到 SOP 包

克隆或下载本仓库到你的工作区：

```bash
git clone https://github.com/your-org/AI-Coding-Takeover-SOP.git
```

## 第 2 步：初始化项目

运行初始化脚本，创建标准 AI 接管入口文件。

### Windows（PowerShell）

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 `
  -TargetPath C:\path\to\your-project `
  -CopyPackage `
  -InitGit
```

### Linux/macOS（Bash）

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh \
  --target-path ./your-project \
  --copy-package \
  --init-git
```

这一步会：

- 创建 `AGENTS.md`：项目级 AI 入口规则
- 创建 `docs/00_AI_WORKBOOK.md`：启动工作流
- 创建 `HANDOFF.md`：模型切换状态
- 创建 `tasks.json`：任务队列模板
- 创建 `docs/06_PROGRESS.md`、`docs/07_CHANGELOG.md`、`docs/08_TECH_NOTES.md`
- 如项目还没有 Git，则初始化 Git

## 第 3 步：检查接管准备度

验证项目是否已准备好被 AI 接管：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 `
  -TargetPath C:\path\to\your-project
```

或 Bash：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh \
  --target-path ./your-project
```

如果有 warning，先修掉再继续。

## 第 4 步：启动 AI 接管

在你的 AI 编码工具里打开项目。AI 应先读 `AGENTS.md`，再读 `docs/00_AI_WORKBOOK.md`，然后评估当前状态并开始工作。

## 第 5 步：生成接管包（可选）

当你要切换模型或编辑器时，生成接管包，避免下一个 AI 从头扫描：

```powershell
.\AI-Coding-Takeover-SOP\scripts\generate-takeover-pack.ps1 `
  -TargetPath C:\path\to\your-project
```

接管包会保存到 `takeover-pack/`，用于后续恢复工作。

## 多项目工作区

如果你在同一个工作区里管理多个相关项目，例如前端 + 后端：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 `
  -WorkspacePath C:\path\to\workspace `
  -WorkspaceMode multi_project_systems `
  -CreateWorkspaceAgents `
  -CreateSystemsDir
```

然后再分别对每个子项目运行 `init-agent-project`。

## 常用命令

| 命令 | 作用 |
| --- | --- |
| `init-agent-project` | 为单个项目初始化 AI 接管文件 |
| `init-agent-workspace` | 为多项目工作区初始化路由层 |
| `test-takeover-readiness` | 检查项目接管健康度 |
| `test-workspace-readiness` | 检查工作区路由和配置 |
| `generate-takeover-pack` | 生成切换模型用的接管包 |
| `refresh-takeover-pack` | 刷新现有接管包 |
| `test-package-integrity` | 检查 SOP 包完整性 |
| `test-integration` | 一键运行全部质量检查 |

## 下一步

- 读 `INTRO.zh-CN.md`：理解整套设计理念
- 读 `PLAYBOOK.zh-CN.md`：按场景执行
- 读 `USAGE.zh-CN.md`：看完整用法
- 读 `SKILLS_USAGE.zh-CN.md`：看 Skills 如何触发和维护
- 读 `FILES.zh-CN.md`：快速定位每个文件的职责
