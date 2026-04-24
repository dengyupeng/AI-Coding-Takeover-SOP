# Project Docs System

这份规范用于项目级 `docs/` 文档体系。它解决的问题是：让 AI 每次进入一个项目时，读固定入口、固定索引、固定进度，而不是随机扫描过期文档或 vendor 目录。

上下文读取顺序和深度控制，进一步遵守 `CONTEXT_RETRIEVAL.md`。

## 1. 适用场景

使用本规范：

- 项目已有多份 PRD、技术方案、进度、变更记录。
- 多个 AI 工具或多轮会话需要共享上下文。
- 旧文档目录和新文档目录并存，需要确定唯一标准来源。
- 项目长期迭代，需要记录技术决策和历史风险。

## 2. 推荐目录

```text
docs/
  00_AI_WORKBOOK.md       -> AI 必读入口和启动流程
  01_PRODUCT_SPEC.md      -> 产品定位、品牌、核心机制
  02_REQUIREMENTS.md      -> 当前需求和 PRD 索引
  03_TECH_DESIGN.md       -> 技术架构和模块边界
  04_API_SPEC.md          -> API/工具接口索引
  05_DATA_MODEL.md        -> 数据模型索引
  06_PROGRESS.md          -> 当前进度、待办、阻塞
  07_CHANGELOG.md         -> 最近变更
  08_TECH_NOTES.md        -> 技术决策、问题记录、风险
  09_DEPLOY_GUIDE.md      -> 部署说明
  10_GIT_WORKFLOW.md      -> 分支与提交规范
```

深度文档从 `11_` 开始编号，例如：

```text
11_PRODUCT_SYSTEM_PRD.md
12_PRODUCT_PRD_V1.md
13_MATCHING_SERVICE_DESIGN.md
14_TECH_STACK_V1.md
15_UI_DESIGN_BRIEF.md
16_BACKGROUND_ARCHIVE.md
17_TEST_ACCOUNTS.md
18_DOCS_MIGRATION_MAP.md
```

## 3. AI Session 启动流程

如果项目存在 `docs/00_AI_WORKBOOK.md`，每次新会话必须先读它。

默认读取顺序：

1. `docs/00_AI_WORKBOOK.md`
2. `docs/01_PRODUCT_SPEC.md`
3. `docs/02_REQUIREMENTS.md`
4. `docs/03_TECH_DESIGN.md`
5. `docs/04_API_SPEC.md`
6. `docs/05_DATA_MODEL.md`
7. `docs/06_PROGRESS.md`
8. `docs/07_CHANGELOG.md` 最近 5 条
9. `docs/08_TECH_NOTES.md`

深度文档只在任务相关时读取。不要为了“多了解”一次性加载所有大文档。

推荐做法：

- 先读索引和摘要
- 再读当前任务相关文档
- 最后才读历史深文档

启动后必须汇报：

- 项目当前阶段。
- 最近完成的功能或变更。
- 当前待办或建议下一步。
- 是否存在阻塞或高风险事项。

## 4. 首次建项流程

首次建立项目，或把旧项目纳入 AI 协作体系时，按以下顺序执行：

1. 创建或整理 `docs/` 目录。
2. 编写 `docs/00_AI_WORKBOOK.md`，明确项目专属启动流程、必读文档顺序、禁止事项和汇报格式。
3. 编写或迁入 `docs/01_PRODUCT_SPEC.md` 与 `docs/02_REQUIREMENTS.md`。
4. 编写或迁入 `docs/03_TECH_DESIGN.md`、`docs/04_API_SPEC.md`、`docs/05_DATA_MODEL.md`。
5. 建立 `docs/06_PROGRESS.md`、`docs/07_CHANGELOG.md`、`docs/08_TECH_NOTES.md`。
6. 建立 `docs/09_DEPLOY_GUIDE.md` 与 `docs/10_GIT_WORKFLOW.md`。
7. 将完整 PRD、设计说明、测试账号、历史交接等深度资料归档到 `docs/11_*.md`。
8. 如存在旧文档目录，建立 `docs/18_DOCS_MIGRATION_MAP.md`。
9. 在项目 `README.md` 或根目录 `AGENTS.md` 标注：AI 请先阅读 `docs/00_AI_WORKBOOK.md`。
10. 从下一次 session 开始，直接执行 `docs/00_AI_WORKBOOK.md`，不再反复读取通用 SOP。

## 5. 唯一标准上下文源

项目必须声明哪个目录是标准上下文源。

推荐规则：

- `docs/` 是当前标准上下文源。
- 旧目录只作为历史原件保留。
- 如果 `docs/` 和旧目录内容冲突，以 `docs/` 为准。
- 只有用户明确要求核对历史原件时，才读取旧目录。

迁移关系写入 `docs/18_DOCS_MIGRATION_MAP.md`。

## 6. 文档更新规则

每次完成代码、配置、数据库、文案、部署或重要调试后，按影响范围更新文档：

- 进度变化：更新 `docs/06_PROGRESS.md`。
- 用户可见或行为变化：更新 `docs/07_CHANGELOG.md`。
- 技术决策、风险、兼容策略：更新 `docs/08_TECH_NOTES.md`。
- API 变化：更新 `docs/04_API_SPEC.md`。
- 数据结构变化：更新 `docs/05_DATA_MODEL.md`。
- 部署步骤变化：更新 `docs/09_DEPLOY_GUIDE.md`。
- Git 规则变化：更新 `docs/10_GIT_WORKFLOW.md`。

不要只改代码不改交接文档。

## 7. 核心文档模板

### 7.1 `docs/06_PROGRESS.md`

```markdown
# 开发进度表

## 项目信息

- 项目名称：
- 当前版本：
- 当前阶段：
- 最近更新：

## 总体进度

- [ ] 需求确认
- [ ] 技术选型
- [ ] MVP 开发
- [ ] 测试
- [ ] 上线

## 功能清单

| 编号 | 功能名称 | 状态 | 最近记录 | 备注 |
| --- | --- | --- | --- | --- |
| F001 | 用户登录 | 待开始 | - | - |

## 阻塞与风险

- 暂无

## 下一步计划

1. 
2. 
```

### 7.2 `docs/07_CHANGELOG.md`

```markdown
# 变更日志

## YYYY-MM-DD

- [FEAT][AI工具] 新增功能说明。
- [FIX][AI工具] 修复问题说明。
- [DOCS][AI工具] 更新文档说明。
```

常用类型：

- `FEAT`：新功能。
- `FIX`：Bug 修复。
- `DOCS`：文档。
- `TEST`：测试。
- `REFACTOR`：重构。
- `CHORE`：配置、构建、依赖。

### 7.3 `docs/10_GIT_WORKFLOW.md`

```markdown
# Git 版本管理规范

## 分支策略

- `main`：稳定分支
- `develop`：开发分支
- `feature/<scope>`：功能分支
- `fix/<scope>`：修复分支
- `release/<version>`：发布分支

## Commit 格式

<type>(<scope>): <subject>

[AI: 工具名]
```

## 8. 技术决策记录格式

`docs/08_TECH_NOTES.md` 中的每条技术决策建议使用：

```markdown
## [YYYY-MM-DD] [标题]

**问题**：[遇到的问题或背景]

**定位**：[如何判断原因]

**决策/解决**：[最终做法]

**影响范围**：[影响哪些模块、环境或历史数据]

**验证**：[命令、测试、日志、截图或人工验证]

**后续**：[剩余风险或下一步]
```

## 9. AI 切换交接检查清单

从一个 AI 工具切换到另一个 AI 工具，或从一个长会话切换到新会话时，确认：

- 上一个任务是否完成。
- `docs/06_PROGRESS.md` 是否准确。
- `docs/07_CHANGELOG.md` 是否记录最近变更。
- `docs/08_TECH_NOTES.md` 是否记录新增技术决策。
- 是否存在未提交或未说明的本地改动。
- 新 AI 是否已执行 `docs/00_AI_WORKBOOK.md` 中的启动流程。

## 10. 上线协作流程

上线前至少确认：

1. 上线范围在进度表中明确。
2. 测试通过。
3. 环境变量已核对。
4. 数据库迁移可执行，且有回滚策略。
5. 构建产物可复现。
6. 灰度、冒烟或回归检查清单已准备。
7. 上线完成后更新进度、变更日志和版本记录。

## 11. 禁忌事项

- 不得在未执行项目 session 启动流程的情况下直接改代码。
- 不得推翻 `docs/08_TECH_NOTES.md` 中已确认的技术决策，除非用户明确同意。
- 不得遗忘更新 `docs/06_PROGRESS.md` 与 `docs/07_CHANGELOG.md`。
- 不得把通用 SOP 写成具体项目需求文档。
- 不得在项目稳定后要求每次 session 重读通用 SOP。
- 不得在没有任务需要的情况下把整个 `docs/11_*.md` 深度文档全部重新读取一遍。
- 不得在未经确认的情况下删除或大范围重构既有代码。
- 不得把多个无关功能混入同一次提交或同一条变更记录。

## 12. 测试账号与密钥

测试账号可以记录在 `docs/17_TEST_ACCOUNTS.md`，但必须遵守：

- 只记录测试环境账号。
- 不记录真实用户账号。
- 不记录生产密码、API key、私钥、token。
- 如果必须说明密钥获取方式，只写步骤，不写真实值。

## 13. 和 Long-Running Agent 的关系

项目级 docs 系统负责“上下文源”。

长时间运行 agent 还需要额外文件：

```text
tasks.json
progress.md
```

如果项目已经有 `docs/06_PROGRESS.md`，它可以作为人类可读总进度；`progress.md` 仍建议作为 agent 每轮交接日志，避免把自动运行日志和产品进度混在一起。
