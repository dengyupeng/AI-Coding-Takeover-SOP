# AI Coding Takeover 一页速查

这份文档只放最高频操作。  
完整提示词看 `PROMPTS.zh-CN.md`，完整说明看 `USAGE.zh-CN.md`，按场景执行看 `PLAYBOOK.zh-CN.md`。

> Linux/macOS 用户注意：部分 Bash 脚本，例如 `generate-takeover-pack.sh`、`refresh-takeover-pack.sh`、`test-takeover-pack-freshness.sh`，依赖 `python3` 生成 JSON 或计算哈希。请确认系统已安装 `python3`。

## 0. 先判断当前场景

| 场景 | 入口 |
| --- | --- |
| 第一次使用这套包 | `README.zh-CN.md` -> `QUICK_START.zh-CN.md` |
| 新项目初始化 | 跑初始化脚本，然后用“新项目”提示词 |
| 有产品/设计文档 | 初始化时加 `--source-docs` / `-SourceDocs` |
| 已有项目接管 | 先恢复上下文，不直接改代码 |
| 日常任务 | 读项目入口文件，选一个最小任务 |
| 模型失忆 / 换模型 | 从文件和 Git 恢复，不凭记忆继续 |
| 长时间运行 | 每轮只做一个 `tasks.json` 里的小任务 |

## 1. 初始化命令

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

带源文档初始化：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -SourceDocs E:\2026\Docs\your-prd -CopyPackage -InitGit
```

工作区层初始化：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

预演，不写文件：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --source-docs ./your-prd --copy-package --init-git
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir
```

## 2. 健康检查

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project
bash ./AI-Coding-Takeover-SOP/scripts/test-workspace-readiness.sh --workspace-path ./Code
```

## 3. 接管包刷新 / 生成

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger task_closeout
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger model_switch
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger task_closeout
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./Code --focus-repo your-project --trigger model_switch
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-pack-freshness.sh --target-path ./your-project
```

默认输出：

```text
takeover-pack/TAKEOVER_BRIEF.md
takeover-pack/TAKEOVER_MANIFEST.json
```

## 4. 五个高频提示词

### 新项目

```text
请只读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改业务代码。
请检查 HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md、git status 和最近 5 条 commit。
然后输出项目接管摘要：项目类型、技术栈、当前阶段、未提交改动、风险、阻塞和最安全的下一步任务。
```

### 有源文档的新项目

```text
这是一个新项目，产品/设计文档已放在 docs/source/ 中。
请先读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md，不要修改业务代码。
然后读取 docs/source/ 中的所有文件。
如果存在 skills/spec-plan-from-source-docs/SKILL.md，请读取并按其流程执行。
先生成分析摘要和 SPEC 草稿，等待我确认；确认后再生成 PLAN；再次确认后再生成 tasks.json。
```

### 已有项目

```text
你正在接手一个已有项目。不要直接改代码。
请先读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并查看 git status 和最近 5 条 commit。
然后汇报项目类型、技术栈、当前阶段、未提交改动、已知风险、阻塞和最安全的下一步。
```

### 日常任务

```text
请读取 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json（如果存在）、docs/06_PROGRESS.md 和 docs/08_TECH_NOTES.md。
选择一个最小、低风险、可验证的任务。
开始前请说明目标、涉及文件、不涉及范围、验证方式和回滚方式。
未经确认不要扩大范围。
```

### 模型失忆 / session 恢复

```text
你正在恢复一个中断的 AI 编码会话。不要凭记忆继续。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、progress.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并检查 git status 和最近 5 条 commit。
然后给出恢复摘要：已完成、未完成、风险、阻塞和下一步最安全任务。
```

## 5. 长时间运行模式最短规则

- 每轮只做一个任务
- 没有验证，不算完成
- 没有记录，不算完成
- 没有 handoff，不算完成
- 连续 3 次同类失败，停止并升级

## 6. 包维护常用命令

更新哈希：

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

包完整性检查：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

一键集成检查：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-integration.ps1 -PackagePath . -SkipReadiness
```
