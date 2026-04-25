# Git Project Setup

> Git、提交、回滚和环境隔离相关高风险操作，必须遵守 `PERMISSIONS_AND_SAFETY.md`。

这份规范用于项目初始化、接手旧项目、长期 AI 开发前的 Git 准备。

## 1. AGENTS.md 的位置

`AGENTS.md` 应该存在于项目根目录。

规范包中的 `AGENTS.md` 或 `specification/templates/AGENTS.project.md` 是模板；真正运行项目时，项目根目录必须有自己的：

```text
project-root/
  AGENTS.md
```

项目根目录的 `AGENTS.md` 负责告诉当前工具：

- 本项目的规范入口在哪里。
- 是否存在 `docs/00_AI_WORKBOOK.md`。
- 是否使用 `HANDOFF.md`、`tasks.json`、`progress.md`。
- 当前项目禁止做什么。
- 完成任务后要更新哪些记录。

## 2. 新项目 Git 初始化

新项目启动时执行：

```bash
git init
git status
```

然后创建最小文件：

```text
AGENTS.md
README.md
.gitignore
docs/00_AI_WORKBOOK.md
docs/06_PROGRESS.md
docs/07_CHANGELOG.md
docs/08_TECH_NOTES.md
HANDOFF.md
```

首次提交：

```bash
git add AGENTS.md README.md .gitignore docs HANDOFF.md
git commit -m "chore(project): initialize agent workflow"
```

## 3. 接手旧项目 Git 检查

接手旧项目时，先执行：

```bash
git status
git branch --show-current
git log --oneline -5
```

如果不是 Git 仓库：

1. 询问用户是否允许初始化 Git。
2. 创建 `.gitignore`。
3. 做初始提交。

如果已有未提交改动：

- 不要覆盖。
- 不要自动丢弃。
- 先说明哪些文件已修改。
- 判断这些改动是否与当前任务相关。
- 必要时请求用户确认。

## 4. Git 用户配置检查

提交前检查：

```bash
git config user.name
git config user.email
```

如果未配置，优先使用项目级配置，不强行改全局配置：

```bash
git config user.name "AI Assistant"
git config user.email "ai-assistant@example.local"
```

如果用户有指定身份，使用用户指定值。

## 5. 推荐 .gitignore

按项目技术栈调整，通用基础：

```gitignore
# dependencies
node_modules/
vendor/
.venv/
__pycache__/

# env/secrets
.env
.env.*
!.env.example
*.pem
*.key

# build/cache
dist/
build/
.next/
.cache/
storage/logs/
*.log

# OS/IDE
.DS_Store
Thumbs.db
.idea/
.vscode/

# local agent/runtime artifacts
.agent-tmp/
playwright-report/
test-results/
takeover-pack/
```

`takeover-pack/` 的默认建议是**忽略**，因为它是可重建生成物，不是新的事实源。

如果项目明确要求把交接快照提交进 Git，先确认：

- 是否真的需要跨机器、远程审阅或离线恢复时直接读取接管包。
- 是否接受它在频繁刷新时带来的额外 diff 噪声。
- 是否能保证刷新接管包时同步更新 `HANDOFF.md`、`docs/06_PROGRESS.md` 等事实源。

只有上述条件成立时，才考虑把 `takeover-pack/` 从 `.gitignore` 中移除并显式跟踪。

## 6. Commit 规则

默认格式：

```text
<type>(<scope>): <subject>

[AI: tool/model]
```

常用类型：

- `feat`：功能。
- `fix`：修复。
- `docs`：文档。
- `test`：测试。
- `refactor`：重构。
- `chore`：配置、依赖、脚手架。
- `build`：构建系统。
- `ci`：CI/CD。

长时间运行 agent 的任务提交可以使用：

```text
task-<id>: <short summary>
```

## 7. 每次任务完成后的 Git 流程

每个任务完成后：

1. 运行验证命令。
2. 更新任务状态和交接记录。
3. 更新工作事项汇报表。
4. 查看 diff。
5. 提交代码。

命令：

```bash
git status
git diff --stat
git add [files]
git commit -m "<type>(<scope>): <subject>"
```

提交后记录 commit hash 到：

- `HANDOFF.md`
- `progress.md`，如果存在
- `docs/06_PROGRESS.md`，如果是人类可读总进度
- `docs/07_CHANGELOG.md`
- `WORK_REPORT.md`

## 8. 禁止操作

除非用户明确要求，不得执行：

```bash
git reset --hard
git checkout -- .
git clean -fd
git push --force
```

不得把 `.env`、token、私钥、生产配置提交进仓库。

## 9. 远程仓库

是否添加 remote、是否 push，由用户决定。

添加前必须确认：

```bash
git remote -v
```

如需添加：

```bash
git remote add origin [repo-url]
git push -u origin main
```

如果远程已有历史，必须先说明合并策略，不能直接强推。
