# Agent Continuity

这份规范用于处理三类常见断点：

1. 中途接手一个已有项目，不是从连续迭代开始。
2. 动态更换模型或工具，例如 Codex -> Gemini -> Claude Code -> Codex。
3. 对话 session 失效、上下文被截断、模型“失忆”。

核心原则：不要依赖模型记忆。所有可恢复状态都必须落到文件、git、测试结果和明确的交接记录里。

上下文恢复时，读取顺序和读取范围遵守 `CONTEXT_RETRIEVAL.md`，不要一次性加载全部文档。

## 1. Continuity Files

每个需要长期维护或多人/多模型接力的项目，建议具备：

```text
AGENTS.md                 -> 当前项目的 agent 行为入口
docs/00_AI_WORKBOOK.md    -> 项目级启动流程
docs/06_PROGRESS.md       -> 人类可读总进度
docs/07_CHANGELOG.md      -> 变更历史
docs/08_TECH_NOTES.md     -> 技术决策和坑点
docs/10_GIT_WORKFLOW.md   -> 分支和提交规则
tasks.json                -> 机器可读任务状态，可选但推荐
progress.md               -> agent 每轮交接日志，可选但推荐
HANDOFF.md                -> 当前交接摘要，动态维护
```

如果项目还没有这些文件，接手第一步不是写业务代码，而是先做项目接管盘点。

## 2. 中途接手项目流程

当项目不是从头开始、也不是连续上下文时，执行 Intake Mode：

```text
INTAKE -> INVENTORY -> RESTORE CONTEXT -> IDENTIFY NEXT SAFE TASK -> PLAN -> ACT
```

### Step 1: Intake

先读取项目入口：

1. 根目录 `AGENTS.md`
2. `docs/00_AI_WORKBOOK.md`，如果存在
3. `README.md`
4. `docs/06_PROGRESS.md`
5. `docs/08_TECH_NOTES.md`
6. `git status`
7. 最近 5-10 条 commit

不要一上来全量扫描 vendor、node_modules、public assets、历史归档目录。

### Step 2: Inventory

输出一段接管摘要：

```text
接管摘要：
- 项目类型：
- 技术栈：
- 当前阶段：
- 最近改动：
- 未提交改动：
- 已知风险：
- 可安全执行的下一步：
- 需要用户确认的问题：
```

如果缺少 docs 或任务状态，先建议补齐最小文档骨架。

### Step 3: Restore Context

只恢复当前任务需要的上下文：

- 要改的文件。
- 相关测试。
- 相关接口/数据模型文档。
- 最近相关变更记录。
- 已确认技术决策。

优先按三层读取：

1. L1 入口文件。
2. L2 当前任务工作集。
3. L3 深层背景文档，仅在需要时读取。

如果上下文冲突，以优先级处理：

1. 用户当前明确指令
2. 当前项目 `AGENTS.md`
3. 当前项目 `docs/00_AI_WORKBOOK.md`
4. `HANDOFF.md`
5. `docs/08_TECH_NOTES.md`
6. 当前代码和测试
7. 历史归档

发现冲突必须明说，不要自行选择。

### Step 4: Identify Next Safe Task

中途接手时，只选择低风险、边界清楚、可验证的下一步。

不要直接做：

- 大范围重构。
- 数据库历史迁移重写。
- auth/payment/security 逻辑重写。
- 生产配置变更。
- 删除旧代码或历史文档。

### Step 5: Plan and Act

开始前写清：

```text
我将执行的最小任务：
- 目标：
- 涉及文件：
- 不涉及：
- 验证方式：
- 回滚方式：
```

完成后更新交接文档。

## 3. 动态更换模型/工具

模型和工具可以换，但项目状态不能只存在于某个模型的对话里。

### 3.1 Model-Neutral State

必须把以下信息写入模型无关文件：

- 当前阶段。
- 当前任务。
- 已完成任务。
- 未完成任务。
- 阻塞事项。
- 最近验证结果。
- 最近 commit。
- 下一个建议动作。

推荐写入 `HANDOFF.md`：

```markdown
# Handoff

## Current State

- Project:
- Current phase:
- Current task:
- Branch:
- Last commit:
- Last verified:

## What Changed Recently

- ...

## Open Tasks

- ...

## Blockers / Risks

- ...

## Next Recommended Step

- ...

## Recovery Commands

```bash
[install/test/build commands]
```

可直接复制 `specification/HANDOFF_TEMPLATE.md` 作为项目根目录的 `HANDOFF.md`。
```

### 3.2 模型切换协议

每次切换模型或工具前，当前 agent 必须：

1. 更新 `HANDOFF.md`（项目总状态摘要：当前任务、最近验证、阻塞、下一步）。
2. 如果使用长运行模式，更新 `progress.md`（轮次日志：本次做了什么、验证了什么）。
3. 更新 `docs/06_PROGRESS.md` 和 `docs/07_CHANGELOG.md`，如有项目文档体系。
4. 记录验证命令和结果。
5. 确认 `git status`，说明是否有未提交改动。
6. 如果任务完成，提交 commit。

新 agent 接手时必须：

1. 读取 `AGENTS.md` 和项目 workbook。
2. 读取 `HANDOFF.md` 或最近的 `progress.md`。
3. 查看 `git status` 和最近 commit。
4. 复述当前状态和下一步。
5. 等用户确认或执行低风险下一步。

不要在接手时通读整个 `docs/` 或所有历史文档；先按 `CONTEXT_RETRIEVAL.md` 的渐进式披露规则恢复最小充分上下文。

## 4. Session 失效/失忆恢复流程

当对话失效、上下文截断、模型明显忘记项目状态时，不要继续原任务。执行 Recovery Mode：

```text
STOP -> READ ENTRYPOINTS -> READ HANDOFF -> CHECK GIT -> SUMMARIZE -> CONTINUE
```

### Recovery Prompt

可以直接给新会话以下提示：

```text
你正在接手一个中断的 AI 编码会话。不要直接改代码。
请先读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并查看 git status 和最近 5 条 commit。
然后汇报当前阶段、未提交改动、最近完成、阻塞、下一步建议。
```

### Recovery Output

恢复后必须输出：

```text
恢复摘要：
- 我读取了：
- 当前分支：
- 未提交改动：
- 最近 commit：
- 当前任务：
- 可继续点：
- 风险/阻塞：
- 建议下一步：
```

## 5. Handoff 更新时机

以下情况必须更新 `HANDOFF.md`（总状态摘要）。如果使用长运行模式，同时更新 `progress.md`（轮次日志）：

- 完成一个任务。
- 中断前。
- 切换模型/工具前。
- 遇到阻塞。
- 修改技术决策。
- 执行数据库迁移、依赖变更、部署配置变更。
- 做端到端验证后。

## 6. 防止多模型互相覆盖

多模型接力时常见问题是“后来的模型推翻前面的决策”。防护规则：

- 已确认技术决策写入 `docs/08_TECH_NOTES.md`。
- 新模型不得推翻技术决策，除非用户明确同意。
- 对旧决策有疑问时，只能提出变更建议，不能直接改。
- 任何大范围重构必须先写计划和回滚方案。
- 未提交改动存在时，先理解改动来源，不要覆盖。

## 7. 最小可恢复项目标准

一个项目达到“可被任意模型接手”的最低标准：

- [ ] 有明确入口：`AGENTS.md` 或 `docs/00_AI_WORKBOOK.md`。
- [ ] 有当前进度：`docs/06_PROGRESS.md`、`HANDOFF.md` 或 `progress.md`。
- [ ] 有技术决策记录：`docs/08_TECH_NOTES.md` 或等价文档。
- [ ] 有可运行命令：测试、构建、启动命令。
- [ ] 有 git 历史。
- [ ] 当前未提交改动可解释。
- [ ] 下一步任务可验证。

如果不满足，先补齐恢复能力，再继续开发。
