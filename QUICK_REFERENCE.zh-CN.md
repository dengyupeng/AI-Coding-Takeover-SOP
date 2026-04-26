# AI Coding Takeover 一页速查

这份文件只放最高频操作。需要完整提示词库时看 `PROMPTS.zh-CN.md`（中文权威提示词库），需要完整说明时看 `USAGE.zh-CN.md`，需要按场景执行时看 `PLAYBOOK.zh-CN.md`。**所有提示词以 `PROMPTS.zh-CN.md` / `PROMPTS.md` 为准。**

> **Linux/macOS 用户注意**：部分 Bash 脚本（`generate-takeover-pack.sh`、`refresh-takeover-pack.sh`、`test-takeover-pack-freshness.sh`）依赖 `python3` 来生成接管包 JSON 和计算哈希。请确保系统已安装 `python3`。PowerShell 脚本无此依赖。

## 0. 先判断当前场景

| 场景 | 入口 |
| --- | --- |
| 第一次使用这套包 | `README.zh-CN.md` -> `USAGE.zh-CN.md` |
| 新项目初始化 | 运行初始化脚本，然后用”新项目”提示词 |
| 有产品/设计文档 | 初始化时加 `--source-docs`，然后用”源文档分析”提示词 |
| 已有项目接管 | 先恢复上下文，不直接改代码 |
| 日常任务 | 读项目入口文件，选一个小任务 |
| 模型失忆/换模型 | 从文件和 Git 恢复，不凭记忆继续 |
| 长时间运行 | 每轮只做一个 `tasks.json` 中的小任务 |

## 1. 初始化命令

Windows / PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

带产品/设计文档初始化：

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

工作区预演：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --source-docs ./your-prd --copy-package --init-git
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir
```

## 2. 接管健康检查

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

低层生成器保留给手动场景：

```powershell
.\AI-Coding-Takeover-SOP\scripts\generate-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project
```

切换模型或 IDE 时，先读 `TAKEOVER_BRIEF.md`，再按 manifest 的 `read_order` 增量读取。

## 4. 五个高频提示词

### 新项目

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改业务代码。
请检查 HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md、
git status 和最近 5 条 commit。
然后输出项目接管摘要：项目类型、技术栈、当前阶段、未提交改动、风险、阻塞和最安全的下一步任务。
```

### 源文档分析（有产品/设计文档时）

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

### 旧项目

```text
你正在接手一个已有项目。不要直接改代码。
请先读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并查看 git status 和最近 5 条 commit。
然后汇报项目类型、技术栈、当前阶段、未提交改动、已知风险、阻塞和最安全的下一步。
```

### 日常任务

```text
请读取 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json（如果存在）、docs/06_PROGRESS.md 和 docs/08_TECH_NOTES.md。
选择一个最小、低风险、可验证的任务。
开始前请说明：目标、涉及文件、不涉及范围、验证方式、回滚方式。
未经确认不要扩大范围。
```

### 模型失忆 / session 恢复

```text
你正在恢复一个中断的 AI 编码会话。不要凭记忆继续。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
progress.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，
然后检查 git status 和最近 5 条 commit。
请总结当前状态、未提交改动、最近验证结果、风险和下一步建议。
```

### 长时间运行

```text
请读取 AGENTS.md、HANDOFF.md、tasks.json、progress.md 和 docs/06_PROGRESS.md。
领取下一个 pending 且未阻塞的任务。
只实现这个任务，完成验证，更新记录，提交 commit，并汇报 commit hash。
```

## 5. 任务完成收尾

```text
请收尾当前任务。
运行相关验证，更新 HANDOFF.md、WORK_REPORT.md、必要的 docs 文档、tasks.json/progress.md（如果使用）。
然后查看 git status 和 git diff --stat，提交 commit。
最后汇报改动范围、验证结果、commit hash、未验证项和下一步建议。
```

## 6. 失败时的默认处理

不要硬做、不要假装完成。按这个顺序：

1. 复现失败。
2. 记录错误命令、日志、截图或现象。
3. 判断是环境、依赖、Git、测试、代码、第三方服务还是权限问题。
4. 能安全修复就做最小修复并复测。
5. 不能安全修复就暂停，更新 `HANDOFF.md`、`WORK_REPORT.md`、必要的 `docs/08_TECH_NOTES.md`，向人类请求介入。

常用阻塞提示词：

```text
当前任务遇到阻塞。请不要绕过失败。
请记录失败命令、错误现象、已尝试操作、可能原因、需要人工提供的信息或权限。
然后更新 HANDOFF.md 和 WORK_REPORT.md，并给出最小可恢复的下一步。
```
