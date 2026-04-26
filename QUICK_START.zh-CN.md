# 快速开始

在 **5 分钟内** 让 AI 编码代理接管你的项目。

## 前提条件

- PowerShell 5.1+ (Windows) 或 Bash 4+ (Linux/macOS)
- Git（可选但推荐）
- 你希望 AI 工作的项目目录

## 步骤 1：获取 SOP 包

克隆或下载本仓库到你的工作区：

```bash
git clone https://github.com/your-org/AI-Coding-Takeover-SOP.git
```

## 步骤 2：初始化你的项目

运行初始化脚本。这会在你的项目中创建标准的 AI 入口文件。

### Windows (PowerShell)

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 `
  -TargetPath C:\path\to\your-project `
  -CopyPackage `
  -InitGit
```

### Linux/macOS (Bash)

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh \
  --target-path ./your-project \
  --copy-package \
  --init-git
```

这会创建：
- `AGENTS.md` — 项目级 AI 入口规则
- `docs/00_AI_WORKBOOK.md` — 启动工作流
- `HANDOFF.md` — 模型切换状态
- `tasks.json` — 任务队列模板
- `docs/06_PROGRESS.md`、`docs/07_CHANGELOG.md`、`docs/08_TECH_NOTES.md`
- 如不存在则初始化 Git

## 步骤 3：检查接管准备度

验证你的项目是否已准备好被 AI 接管：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 `
  -TargetPath C:\path\to\your-project
```

或 Bash：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh \
  --target-path ./your-project
```

在继续之前修复所有警告。

## 步骤 4：开始 AI 接管

在你的 AI 编码工具中打开项目。AI 会先读取 `AGENTS.md`，然后 `docs/00_AI_WORKBOOK.md`，然后评估项目状态并开始工作。

## 步骤 5：生成接管包（可选）

切换模型或编辑器时，生成接管包让下一个 AI 不需要从头开始：

```powershell
.\AI-Coding-Takeover-SOP\scripts\generate-takeover-pack.ps1 `
  -TargetPath C:\path\to\your-project
```

接管包会保存到 `takeover-pack/`，包含下一个 AI 恢复工作所需的全部信息。

## 多项目工作区

如果你管理多个相关项目（如前端 + 后端）：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 `
  -WorkspacePath C:\path\to\workspace `
  -WorkspaceMode multi_project_systems `
  -CreateWorkspaceAgents `
  -CreateSystemsDir
```

然后用 `init-agent-project` 初始化每个子项目。

## 常用命令

| 命令 | 用途 |
|------|------|
| `init-agent-project` | 为单个项目初始化 AI 接管 |
| `init-agent-workspace` | 为多项目工作区初始化路由 |
| `test-takeover-readiness` | 检查项目是否准备好被 AI 接管 |
| `test-workspace-readiness` | 检查工作区路由和配置 |
| `generate-takeover-pack` | 为模型切换生成交接包 |
| `refresh-takeover-pack` | 更新现有接管包 |
| `test-package-integrity` | 验证 SOP 包文件哈希 |
| `test-integration` | 一键运行所有质量检查 |

## 下一步

- 阅读 `INTRO.zh-CN.md` 了解完整概念和设计理念。
- 阅读 `PLAYBOOK.zh-CN.md` 获取详细的操作流程。
- 阅读 `USAGE.zh-CN.md` 了解高级用法和自定义。
- 探索 `skills/` 目录，添加可复用的 AI 工作流到项目中。
- 探索 `specification/` 目录，查看完整的规则集和模板。
