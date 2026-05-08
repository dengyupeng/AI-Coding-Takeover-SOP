# AI-Coding-Takeover-SOP 介绍

`AI-Coding-Takeover-SOP` 是一套用于 **AI 接管编码项目** 的通用 SOP 包。

它的目标不是让 AI 只会“写代码”，而是让 AI 能以工程化方式接手一个项目：先恢复上下文，再判断风险，再拆分任务，再小步实现、验证、记录、提交，并在模型切换或会话失效后继续工作。

## 它解决什么问题

AI 编码最常见的问题不是不会写某段代码，而是：

- 新会话没有上下文。
- 模型切换后忘记项目状态。
- 中途接手旧项目时不知道从哪里开始。
- 写完代码不更新文档、不记录风险。
- 长时间运行后流程漂移。
- 多个 AI 工具接力时互相覆盖。
- 没有统一的任务、进度、交接和汇报格式。

`AI-Coding-Takeover-SOP` 用文件化规范解决这些问题。

## 核心思想

```text
不要依赖对话记忆。
所有关键状态都必须写入文件和 Git。
```

AI 每次开始工作时，都应该从项目文件恢复状态，而不是依赖上一次对话：

- `AGENTS.md`：项目级 AI 入口规则。
- `docs/00_AI_WORKBOOK.md`：项目级启动流程。
- `HANDOFF.md`：模型/工具切换交接状态。
- `WORK_REPORT.md`：面向人的工作事项汇报。
- `tasks.json`：机器可读任务队列。
- `progress.md`：长时间运行 agent 的轮次日志。
- `docs/06_PROGRESS.md`：项目进度。
- `docs/07_CHANGELOG.md`：变更记录。
- `docs/08_TECH_NOTES.md`：技术决策和踩坑记录。
- Git commit：可追踪、可回滚的代码历史。

## 适合什么场景

适合：

- 新项目初始化 AI 协作规范。
- 接手已有代码项目。
- 多模型/多工具协作，例如 Codex、Gemini、Claude Code 切换。
- 长时间自动运行 AI 开发任务。
- 需要 AI 自主测试、修复、提交、交接。
- 需要沉淀团队自己的 AI 编码 skills。

不适合：

- 一次性小脚本。
- 不需要任何记录和交接的临时实验。
- 没有 Git、没有文件持久化、不能审计的高风险生产操作。

## 包里有什么

```text
AI-Coding-Takeover-SOP/
  README.md                 -> 快速入口
  README.zh-CN.md           -> 中文快速入口
  FILES.zh-CN.md            -> 文件说明索引
  INTRO.zh-CN.md            -> 中文介绍
  INTRO.md                  -> 英文介绍
  USAGE.zh-CN.md            -> 中文使用手册
  USAGE.md                  -> 英文使用手册
  PLAYBOOK.zh-CN.md         -> 中文场景化操作手册
  PLAYBOOK.md               -> 英文场景化操作手册
  SOP_AGENTS.md             -> SOP 包自身维护规则
  SOP_AGENTS.zh-CN.md       -> SOP 包维护规则中文版
  EVOLUTION.md              -> SOP 自我进化规则
  EVOLUTION.zh-CN.md        -> SOP 自我进化规则中文版
  EVOLUTION_HISTORY.zh-CN.md -> SOP 进化历史中文版
  EVOLUTION_HISTORY.md      -> SOP 进化历史英文版
  EVOLUTION_BACKLOG.zh-CN.md -> SOP 进化候选池中文版
  EVOLUTION_BACKLOG.md      -> SOP 进化候选池英文版
  PROMPTS.md                -> 英文权威提示词库
  PROMPTS.zh-CN.md          -> 中文权威提示词库
  VERSION.md                -> 版本记录
  VERSION.zh-CN.md          -> 中文版本记录
  CHANGELOG.md              -> SOP 变更记录
  CHANGELOG.zh-CN.md        -> 中文变更记录
  specification/            -> 通用规范
  templates/                -> 初始化项目用模板
  scripts/                  -> 初始化脚本
  skills/                   -> 可积累的通用技能
```

## 它的工作流

标准流程：

```text
TAKEOVER -> RESTORE CONTEXT -> PLAN -> IMPLEMENT -> VERIFY -> RECORD -> COMMIT -> HANDOFF
```

对应动作：

1. **Takeover**：读取项目入口，确认当前状态。
2. **Restore Context**：从文档、Git、交接文件恢复上下文。
3. **Plan**：选择一个最小、低风险、可验证的任务。
4. **Implement**：只实现当前任务，不做无关重构。
5. **Verify**：运行测试、构建、浏览器/API 验证。
6. **Record**：更新 `HANDOFF.md`、`WORK_REPORT.md`、docs。
7. **Commit**：提交 Git，保证可追踪可回滚。
8. **Handoff**：为下一次 session 或下一个模型留下清晰状态。

## 怎么用

在父级工作区执行：

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

然后在目标项目中对 AI 说：

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改代码。
请输出项目接管摘要，并给出最安全的下一步任务。
```

更多场景见：

- `USAGE.zh-CN.md`
- `PLAYBOOK.zh-CN.md`

## 如何持续进化

这套 SOP 不是静态文档。

每次真实项目中发现可复用经验，都应该反向沉淀：

```text
项目经验 -> 抽象通用规则 -> 更新 SOP/模板/提示词 -> 必要时新增 skill -> 更新 CHANGELOG
```

原则：

- 项目私有细节留在项目里。
- 通用经验进入 SOP。
- 重复工作流沉淀到 `skills/`。
- 所有文档都可以进化，但必须保持可复用、可审计、无密钥。

## 一句话总结

`AI-Coding-Takeover-SOP` 是一套让 AI 从“会写代码”升级为“能接管、能交接、能验证、能持续进化”的编码项目接管规范包。
