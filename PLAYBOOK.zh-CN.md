# AI 编码接管操作手册

这份 Playbook 面向实际执行。它回答的问题是：项目来了，不同阶段、不同场景下，AI 应该按什么顺序做事。

> **提示词引用**：本文件中的所有提示词均以 `PROMPTS.zh-CN.md`（中文权威提示词库）为准。如需完整提示词库或更新提示词，请查阅该文件。

原则：

- 先接管，再开发。
- 先恢复上下文，再判断下一步。
- 先小步验证，再扩大范围。
- 所有状态写入文件和 Git，不依赖对话记忆。
- 所有文档都会进化，真实项目中的可复用经验要反向沉淀到 SOP 和 skills。

## 场景 0：一个工作区里有多个项目

适用：`Code/` 这类目录下同时挂多个独立项目，或存在前后端分仓系统。

### 人执行

先初始化工作区层，而不是直接把工作区根目录当成项目根目录：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir
```

如果想先预览：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir --dry-run
```

### 完成标准

- [ ] 工作区已有 `workspace.config.json`
- [ ] 工作区已有 `docs/WORKSPACE_PROJECT_MAP.md`
- [ ] 需要时已有 `AGENTS.md`
- [ ] 需要时已有 `docs/systems/`
- [ ] 已编辑 `workspace.config.json`，填入模式、repos、git profiles 和 `takeover_enabled`
- [ ] 已运行 `test-workspace-readiness`
- [ ] 没有在工作区根目录生成项目级 `docs/00-10`
- [ ] 后续按真实仓库逐个执行项目级初始化

## 场景 1：新项目来了，第一步怎么做

适用：空项目、新仓库、刚创建的业务目录。

### 人执行

在父级工作区运行：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
```

如果 SOP 包已经复制进项目根目录，则在项目根目录运行：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath . -InitGit
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path . --init-git
```

### 给 AI 的第一次提示词

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改业务代码。
请检查 HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md、
git status 和最近 5 条 commit。
然后输出项目接管摘要：项目类型、技术栈、当前阶段、未提交改动、风险、阻塞和最安全的下一步任务。
```

### AI 必须输出

```text
项目接管摘要：
- 项目类型：
- 技术栈：
- 当前阶段：
- Git 状态：
- 缺失文档：
- 风险/阻塞：
- 最安全的下一步：
```

### 完成标准

- [ ] 项目根目录有 `AGENTS.md`。
- [ ] 有 `HANDOFF.md`、`WORK_REPORT.md`。
- [ ] 有 `docs/00-10`。
- [ ] Git 已初始化或状态已说明。
- [ ] AI 没有在接管摘要前修改业务代码。

## 场景 1b：新项目带产品/设计文档

适用：新项目初始化时已有产品文档、功能设计文档（PRD、产品说明、功能设计、API 契约、用户故事等），希望 AI 分析文档后自动规划任务，经人工确认后逐个执行。

### 人执行

在父级工作区运行（加 `-SourceDocs` 指定文档路径）：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -SourceDocs C:\path\to\design-docs
```

Linux/macOS：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --source-docs /path/to/design-docs
```

### 给 AI 的第一次提示词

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

### AI 执行顺序

1. 读取项目入口文档。
2. 读取 `docs/source/` 中所有源文档。
3. 生成 `docs/source/ANALYSIS_SUMMARY.md`。
4. 填写 SPEC.md 草稿，不足处标 `[NEEDS CLARIFICATION]`。
5. **GATE 1**：展示 SPEC 草稿 + 假设 + 开放问题，等待人工确认。
6. 填写 PLAN.md 草稿，遵循工程规则。
7. **GATE 2**：展示 PLAN 草稿，等待人工确认。
8. 生成 tasks.json，填充 docs/01-03，更新状态文件，提交。

### 完成标准

- [ ] `docs/source/` 中所有文件都已读取并出现在 ANALYSIS_SUMMARY.md 中。
- [ ] SPEC.md 中每条需求都引用了源文档。
- [ ] 人工确认 SPEC 后才开始 PLAN（GATE 1 已通过）。
- [ ] 人工确认 PLAN 后才生成 tasks.json（GATE 2 已通过）。
- [ ] tasks.json 中的任务足够小，单 session 可完成。
- [ ] 没有发明源文档未提及的需求。

## 场景 2：接手已有项目

适用：已有代码、已有历史提交、别人做了一半、上下文不连续。

### 给 AI 的提示词

```text
你正在接手一个已有项目。不要直接改代码。
请先读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并查看 git status 和最近 5 条 commit。
然后汇报项目类型、技术栈、当前阶段、未提交改动、已知风险、阻塞和最安全的下一步。
```

### AI 执行顺序

1. 读取项目入口文档。
2. 检查 Git 状态。
3. 查看最近提交。
4. 识别技术栈和启动命令。
5. 识别缺失的接管文件。
6. 输出接管摘要。
7. 等用户确认后再改代码。

### 禁止

- 不读上下文直接改代码。
- 直接大范围重构。
- 覆盖未提交改动。
- 删除旧文档或历史代码。
- 推翻 `docs/08_TECH_NOTES.md` 中的已确认决策。

## 场景 3：SOP 包已经复制进项目根目录

适用：

```text
your-project/
  AI-Coding-Takeover-SOP/
```

### 第一次提示词

```text
当前项目根目录已经包含 AI-Coding-Takeover-SOP。
请先阅读 AI-Coding-Takeover-SOP/USAGE.zh-CN.md 和 AI-Coding-Takeover-SOP/README.md。
不要修改业务代码。
请检查当前项目是否已经存在 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json、progress.md 和 docs/00-10 文档。
然后告诉我缺少哪些接管文件，并给出初始化计划。
```

### 如果缺文件

```text
请根据 AI-Coding-Takeover-SOP/templates/ 中的模板，为当前项目补齐 AI 接管文件：
AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json、progress.md，以及 docs/00-10 文档。
不要覆盖已有文件；如果已有文件，请先说明差异并询问是否合并。
完成后检查 git status，并汇报创建了哪些文件。
```

### 下一步

接管文件补齐后，回到“场景 2：接手已有项目”。

## 场景 4：开始一个任务

适用：准备实现一个功能、修一个 bug、改一个页面、补一个 API。

### 给 AI 的提示词

```text
请读取 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json（如果存在）、docs/06_PROGRESS.md 和 docs/08_TECH_NOTES.md。
选择一个最小、低风险、可验证的任务。
开始前请说明：目标、涉及文件、不涉及范围、验证方式、回滚方式。
未经确认不要扩大范围。
```

### AI 开始前必须说明

```text
任务计划：
- 目标：
- 涉及文件：
- 不涉及：
- 验证方式：
- 回滚方式：
- 风险：
```

### 任务粒度标准

一个任务应满足：

- 能在一个 session 内完成。
- 能独立验证。
- 不混入无关重构。
- 最好不修改超过 5 个核心文件。

## 场景 5：完成一个任务

适用：任务实现完毕、bug 修复完毕、文档迁移完毕。

### AI 必须执行

1. 运行相关验证。
2. 更新 `HANDOFF.md`。
3. 更新 `WORK_REPORT.md`。
4. 更新 `tasks.json` 和 `progress.md`，如果使用长运行模式。
5. 更新 `docs/06_PROGRESS.md` 和 `docs/07_CHANGELOG.md`。
6. 如有技术决策、风险、踩坑，更新 `docs/08_TECH_NOTES.md`。
7. 查看 `git status` 和 `git diff --stat`。
8. 提交 Git commit。
9. 如果任务要交给下一个模型、编辑器或 session，运行 `refresh-takeover-pack` 刷新接管包。
10. 如果要复用一个不是刚刷新的旧接管包，先运行 `test-takeover-pack-freshness` 判断它是否 stale。
11. 汇报 commit hash、验证结果和下一步。

### 完成提示词

```text
请收尾当前任务。
运行相关验证，更新 HANDOFF.md、WORK_REPORT.md、必要的 docs 文档、tasks.json/progress.md（如果使用）。
然后查看 git status 和 git diff --stat，提交 commit。
如果任务后面要交给其他模型、编辑器或下一个 session，运行 refresh-takeover-pack 刷新 takeover-pack。
如果后面准备复用一个旧 takeover-pack，先运行 test-takeover-pack-freshness。
最后汇报改动范围、验证结果、commit hash、未验证项和下一步建议。
```

### 不允许

- 只说“完成了”。
- 不更新交接记录。
- 不验证就标记 done。
- 把多个无关任务合并成一个 commit。

## 场景 6：迭代已有项目

适用：一个项目已经被接管，后续持续开发。

### 每轮迭代

```text
READ -> SELECT -> PLAN -> IMPLEMENT -> VERIFY -> RECORD -> COMMIT -> NEXT
```

### 给 AI 的提示词

```text
请读取 AGENTS.md、HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md。
从当前待办中选择一个最小、低风险、可验证的下一步。
先输出任务计划，确认范围后再执行。
```

### 迭代优先级

优先做：

1. 阻塞主流程的问题。
2. 可验证的小功能。
3. 缺失的测试和文档。
4. 已知风险的收敛。

谨慎做：

- 大重构。
- 数据库结构变更。
- auth/payment/security 相关逻辑。
- 生产部署配置。

## 场景 7：Bug 修复

适用：功能异常、测试失败、构建失败、线上/本地报错。

### 给 AI 的提示词

```text
请按 bug 修复流程处理。先复现问题，不要直接猜。
请说明复现步骤、错误现象、初步定位、最小修复方案、验证方式。
修复后补充回归验证，并更新 HANDOFF.md、WORK_REPORT.md 和必要的技术记录。
```

### AI 流程

1. Reproduce：复现。
2. Localize：定位。
3. Minimize：最小修复。
4. Verify：验证。
5. Guard：补测试或防回归记录。
6. Record：更新记录。
7. Commit：提交。

## 场景 8：浏览器/UI 验证

适用：前端页面、登录注册、表单、后台、端到端流程。

### 给 AI 的提示词

```text
请进行浏览器验证。
启动项目后，在浏览器执行真实用户路径。
检查页面显示、交互、控制台错误、网络请求和关键状态。
如果失败，请定位前端、后端、数据库或第三方 API 中的问题，并做最小修复。
```

### 验证记录必须包含

- 访问 URL。
- 操作路径。
- 看到的现象。
- 控制台/网络错误。
- 修复内容。
- 复测结果。

## 场景 9：模型/工具切换

适用：Codex -> Gemini、Gemini -> Claude Code、会话断开后重开。

### 当前模型结束前

先刷新一个接管包，给下一个模型或编辑器最小读取顺序。刷新脚本会先跑 readiness 检查，再生成最新接管包：

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger model_switch
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger model_switch
```

如果当前处在工作区层，而且要明确交给某个 repo 或 system：

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger workspace_check
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./Code --focus-repo your-project --trigger workspace_check
```

输出会写到：

```text
takeover-pack/TAKEOVER_BRIEF.md
takeover-pack/TAKEOVER_MANIFEST.json
```

```text
请准备模型切换交接。
更新 HANDOFF.md、WORK_REPORT.md、progress.md（如果存在）。
记录当前任务、最近验证、未提交改动、阻塞、风险和下一步建议。
检查 git status，并说明是否已经提交 commit。
```

### 新模型接手时

如果接管包不是刚生成的（例如上一个模型没有刷新），先检查 freshness：

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-pack-freshness.sh --target-path ./your-project
```

如果 freshness 检查通过，再让新模型读取：

```text
你正在接手另一个模型留下的项目状态。不要直接改代码。
请先读取 takeover-pack/TAKEOVER_BRIEF.md。
然后按 takeover-pack/TAKEOVER_MANIFEST.json 中的 read_order 增量读取原始文件。
必要时再补读 optional_reads。
最后检查 git status 和最近 5 条 commit，并复述当前状态、风险、未提交改动和下一步建议。
```

## 场景 10：Session 失效或模型失忆

适用：上下文没了、AI 明显忘记项目、历史对话不可用。

### 恢复提示词

```text
你正在恢复一个中断的 AI 编码会话。不要凭记忆继续。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
progress.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，
然后检查 git status 和最近 5 条 commit。
请总结当前状态、未提交改动、最近验证结果、风险和下一步建议。
```

恢复完成前，不允许继续原任务。

## 场景 11：长时间自动运行

适用：让 AI 连续跑多个 session，自动领取任务、验证、提交。

### 前置条件

- `tasks.json` 中任务足够小。
- 每个任务有验收标准。
- 每个任务有验证方式。
- `progress.md` 用于每轮交接。
- Git 可提交。

### 每轮提示词

```text
请读取 AGENTS.md、HANDOFF.md、tasks.json、progress.md 和 docs/06_PROGRESS.md。
领取下一个 pending 且未阻塞的任务。
只实现这个任务，完成验证，更新记录，提交 commit，并汇报 commit hash。
```

### 每轮结束条件

- 当前任务 done 或 blocked。
- 状态文件已更新。
- commit 已提交或说明无法提交原因。
- 下一轮能从文件恢复。

## 场景 12：上线前检查

适用：准备发布、部署、合并主分支。

### 给 AI 的提示词

```text
请执行上线前检查。
读取 AGENTS.md、docs/09_DEPLOY_GUIDE.md、docs/10_GIT_WORKFLOW.md、HANDOFF.md、WORK_REPORT.md。
检查测试、构建、环境变量、数据库迁移、回滚方案、已知风险。
输出 GO / NO-GO 结论和阻塞项。
```

### 必须检查

- 测试结果。
- 构建结果。
- 环境变量。
- 数据库迁移。
- 回滚方案。
- 监控或冒烟检查。
- 未解决风险。

## 场景 13：SOP 自我进化

适用：实际项目中发现流程缺陷、提示词不好用、模板缺字段、某个 workflow 可复用。

### 给 AI 的提示词

```text
请把这次项目接管中可复用的经验，抽象成通用规则。
不要写入本项目的业务细节、客户信息、密钥或私有 URL。
请更新 AI-Coding-Takeover-SOP 中最小相关文档、模板、脚本或 skills，并记录到 CHANGELOG.md。
```

### 进化规则

- 项目细节留在项目里。
- 通用规则进入 SOP。
- 重复 workflow 进入 `skills/`。
- 提示词改进进入 `PROMPTS.md` 或手册。
- 每次进化必须更新 `CHANGELOG.md`。

## 场景 14：失败场景处理

适用：初始化失败、Git 未配置、依赖装不上、测试失败、构建失败、浏览器验证失败、AI 需要人工介入。

核心原则：

- 不绕过失败。
- 不把失败任务标记为完成。
- 不为了通过测试而删除测试或降低验收标准。
- 先区分问题类型，再做最小修复。
- 不能安全修复时，暂停并请求人工介入。

### 通用失败处理提示词

```text
当前任务遇到失败。请不要绕过失败，也不要把任务标记为完成。
请按以下顺序处理：
1. 记录失败命令、错误日志、截图或现象。
2. 判断问题属于初始化、Git、依赖、测试、构建、运行时、第三方服务、权限或需求不清。
3. 给出最小修复方案和不会做的范围。
4. 如果能安全修复，先做最小修复并复测。
5. 如果不能安全修复，停止操作，更新 HANDOFF.md、WORK_REPORT.md 和必要的 docs/08_TECH_NOTES.md。
最后汇报：失败原因、已尝试操作、当前状态、需要人工提供的信息、下一步建议。
```

### 初始化失败

常见原因：

- 目标路径不存在或权限不足。
- 已有文件和模板冲突。
- 脚本执行策略限制。
- SOP 包不完整或哈希不一致。

AI 应执行：

1. 先运行 `-DryRun` 或等价预演。
2. 不覆盖已有 `AGENTS.md`、`docs/`、`HANDOFF.md`、`WORK_REPORT.md`。
3. 列出冲突文件和建议合并方式。
4. 运行包完整性检查。
5. 如果是权限或执行策略问题，给出人工操作指引，不擅自提升权限。

推荐提示词：

```text
初始化失败。请先不要覆盖任何已有文件。
请运行初始化预演或说明预演结果，列出缺失文件、冲突文件、权限问题和建议处理方式。
如果需要人工确认覆盖、合并或修改执行策略，请暂停并明确说明。
```

### Git 未配置或 Git 状态异常

常见原因：

- 当前目录不是 Git 仓库。
- `user.name` / `user.email` 未配置。
- 存在未提交改动。
- 当前分支不适合提交。
- 远程仓库未配置或有分叉历史。

AI 应执行：

1. 运行 `git status`、`git branch --show-current`、`git log --oneline -5`。
2. 检查 `git config user.name` 和 `git config user.email`。
3. 如果不是 Git 仓库，先问用户是否初始化。
4. 如果有未提交改动，先说明改动来源和影响，不覆盖、不回滚。
5. 需要 push、改 remote、强制操作时必须请求人工确认。

推荐提示词：

```text
Git 状态异常。请不要执行 reset、clean、force push 或覆盖未提交改动。
请检查 git status、当前分支、最近 5 条 commit、user.name、user.email。
然后说明：是否能安全提交、需要用户确认什么、最小可恢复下一步是什么。
```

### 依赖安装失败

常见原因：

- 网络或 registry 不可用。
- lockfile 和 package manager 不匹配。
- Node/Python/PHP/Java 等版本不匹配。
- 原生依赖缺少系统库。
- 权限、缓存或代理问题。

AI 应执行：

1. 识别项目使用的包管理器和 lockfile。
2. 不随意删除 lockfile。
3. 不直接升级大版本依赖。
4. 记录失败命令和完整错误摘要。
5. 优先使用项目已有安装命令。
6. 如果需要换源、代理、系统库或凭据，暂停请求人工介入。

推荐提示词：

```text
依赖安装失败。请先识别项目包管理器、lockfile、运行时版本和失败命令。
不要删除 lockfile，不要随意升级大版本依赖。
请给出最小修复方案；如果需要网络、代理、系统库或私有 registry 权限，请暂停并说明人工需要做什么。
```

### 测试或构建失败

常见原因：

- 真实 bug。
- 测试环境缺少配置。
- 快照或 mock 过期。
- 类型、lint、格式化失败。
- 改动范围影响了公共接口。

AI 应执行：

1. 保存失败命令和关键错误。
2. 判断失败是否由本次改动引入。
3. 只修与当前任务相关的问题。
4. 不删除测试、不降低断言、不跳过失败测试，除非用户确认。
5. 修复后重跑同一命令。
6. 若无法修复，将任务标为 blocked，并记录下一步。

推荐提示词：

```text
测试或构建失败。请不要删除测试、降低断言或跳过失败项。
请定位失败是否由本次改动引入，做最小修复，并重跑同一验证命令。
如果无法修复，请更新 HANDOFF.md、WORK_REPORT.md、docs/08_TECH_NOTES.md，并把任务标记为 blocked。
```

### 浏览器验证失败

常见原因：

- 前端渲染错误。
- API 请求失败。
- 登录/session 状态异常。
- 数据库或第三方服务返回异常。
- 移动端布局溢出或交互不可用。

AI 应执行：

1. 记录访问 URL、操作路径、失败页面和控制台/网络错误。
2. 区分前端、后端、数据库、第三方 API、环境变量问题。
3. 优先做最小端到端修复。
4. 修复后用同一用户路径复测。
5. 如果涉及真实账号、支付、生产数据或外部提交动作，先请求人工确认。

推荐提示词：

```text
浏览器验证失败。请记录 URL、操作步骤、截图/现象、控制台错误和网络请求。
请区分问题属于前端、后端、数据库、第三方 API 还是环境变量。
只做最小修复，修复后用同一路径复测，并把验证证据写入 WORK_REPORT.md。
```

### 源文档分析失败

可能的失败：

- AI 发明了源文档未提及的需求。
- AI 跳过了确认 gate（SPEC gate 或 PLAN gate）。
- `ANALYSIS_SUMMARY.md` 遗漏了某些源文档。
- SPEC 中有未标记的假设（应标 `[NEEDS CLARIFICATION]`）。

处理方式：

```text
源文档分析出现问题。请不要继续生成 tasks.json。
请检查：
1. ANALYSIS_SUMMARY.md 是否覆盖了 docs/source/ 中的所有文件。
2. SPEC.md 中每条需求是否都引用了源文档。
3. 是否有未标记 [NEEDS CLARIFICATION] 的假设。
4. 是否跳过了 SPEC 确认或 PLAN 确认。
如果发现问题，回退到对应的 gate 重新展示，等待我确认。
```

### AI 要求人工介入

必须人工介入的情况：

- 需要真实密钥、账号、验证码、支付、生产权限。
- 需要修改生产配置、CI/CD、基础设施或数据库迁移策略。
- 需要删除/覆盖不确定文件。
- 连续多次验证失败。
- 需求、验收标准或安全边界不清。

AI 必须输出：

```text
人工介入请求：
- 阻塞事项：
- 当前状态：
- 已尝试：
- 不能继续的原因：
- 需要人类提供：
- 风险：
- 人类完成后 AI 的下一步：
```

同时更新：

- `HANDOFF.md`
- `WORK_REPORT.md`
- `progress.md`，如果使用长时间运行模式
- `tasks.json`，把当前任务标为 `blocked`
- `docs/08_TECH_NOTES.md`，如果涉及技术决策或踩坑

## 场景 15：需求变更

适用：开发中途收到需求调整、范围变更、产品方向微调、或用户反馈导致需求修改。

核心原则：

- 不假设变更小就直接改代码。
- 先评估影响，再展示变更方案，等确认后执行。
- 不丢弃已有成果，除非明确被新需求取代且已记录原因。

### 给 AI 的提示词

参见 `PROMPTS.zh-CN.md` — 需求变更处理。

### AI 执行顺序

1. Understand（理解变更）：复述新旧需求差异。
2. Assess（影响评估）：列出受影响任务、文件、可复用部分、需回滚部分。
   - 涉及核心逻辑/API/数据模型或超过 3 个文件时，执行 `CHANGE_IMPACT_ANALYSIS.md` 流程。
3. Diff（差异展示）：更新 SPEC.md / PLAN.md 草稿，标出变更。
4. **GATE**：展示影响评估和文档草稿，等待人工确认。
5. Execute（执行变更）：
   - 回滚或废弃明确被取代的代码，记录原因。
   - 保留可复用部分。
   - 按小任务逐步实现新需求。
6. Record（更新记录）：更新 tasks.json、HANDOFF.md、WORK_REPORT.md、docs/06、docs/07。

### AI 必须输出

```text
需求变更影响评估：
- 新旧需求差异：
- 受影响已完成任务：
- 受影响文件：
- 可复用部分：
- 需回滚/废弃部分：
- 整体风险：
- 建议变更计划（小任务列表）：
- 需要人工确认的问题：
```

### 禁止

- 不评估影响直接改代码。
- 丢弃已完成代码不记录原因。
- 改动中混入无关需求或重构。
- 跳过 SPEC/PLAN 文档更新。
- 不等人确认就大范围执行变更。

## 阶段总览

| 阶段 | 目标 | 关键文件 | AI 不能做什么 |
| --- | --- | --- | --- |
| 初始化 | 建立接管文件 | `AGENTS.md`, `docs/00-10` | 不能直接改业务代码 |
| 接管 | 恢复上下文 | `HANDOFF.md`, `docs/06`, `docs/08` | 不能猜当前状态 |
| 计划 | 选小任务 | `tasks.json`, `docs/06` | 不能扩大范围 |
| 实现 | 小步开发 | 源码 + 测试 | 不能无关重构 |
| 验证 | 证明可用 | 测试/构建/浏览器 | 不能只说看起来可以 |
| 记录 | 可交接 | `HANDOFF.md`, `WORK_REPORT.md` | 不能漏记录 |
| 提交 | 可回滚 | Git commit | 不能提交 secrets |
| 进化 | 积累 SOP/skills | `CHANGELOG.md`, `skills/` | 不能写入项目私密信息 |

## 最重要的默认提示词

当你不知道该用哪个场景时，用这个：

```text
请先进入 AI Coding Takeover 模式。
不要直接改代码。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
WORK_REPORT.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，
并检查 git status 和最近 5 条 commit。
然后告诉我：当前阶段、风险、阻塞、未提交改动、最安全的下一步任务。
```
