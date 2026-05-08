# AI Assistant 编码协作通用 SOP

> **历史参考文件**：本文档是 `AI-Coding-Takeover-SOP` 包早期的通用 SOP 原始稿（v1.1）。现行规范已分发到 `specification/` 目录下的各专项文件中：
> - `ENGINEERING_RULES.md`：工程规则、实现规范、测试规范
> - `PROJECT_DOCS_SYSTEM.md`：`docs/00-10` 文档体系规范
> - `PERMISSIONS_AND_SAFETY.md`：权限边界、安全检查
> - `AGENT_CONTINUITY.md`：中途接手、模型切换恢复
> - `GIT_PROJECT_SETUP.md`：Git 初始化和提交规则
>
> 本文档保留作为设计参考和首次建项时的补充阅读，但日常开发应以 `specification/` 中的专项规范和项目内 `AGENTS.md` + `docs/00_AI_WORKBOOK.md` 为准。如本文档与专项规范冲突，以专项规范为准。

**版本**：v1.1
**适用场景**：IDE + AI Assistant 协同开发，包括 Claude、Cursor、CodyBuddy、Gemini、Codex、Copilot 等工具。
**核心目标**：建立一套可迁移、可追溯、跨 AI 工具可接力的工程协作规范。

## 0. 使用边界

`Ai-Coding-Sop.md` 是通用 SOP，用于项目首次建立协作文档体系、接手旧项目时整理上下文、或需要调整 AI 协作规范时阅读。

项目进入稳定开发后，每次新 Session 不再重复阅读本通用 SOP，而是直接执行项目内 `docs/00_AI_WORKBOOK.md` 中定义的“AI 每次 Session 启动流程”。

职责边界：

- `Ai-Coding-Sop.md`：通用方法论、目录模板、流程模板，不写具体项目需求。
- `docs/00_AI_WORKBOOK.md`：具体项目的 AI 必读入口、启动流程、项目专属规则。
- `docs/01` 到 `docs/10`：项目标准核心文档。
- `docs/11` 起：项目可选扩展文档，由具体项目自行定义。

## 1. 核心理念

1. 文档驱动开发：所有开发动作以项目文档为依据，AI 开始工作前必须恢复上下文。
2. 进度可追溯：每一次功能、修复、文档迁移、技术决策都要记录。
3. AI 无状态假设：默认新 AI 没有历史记忆，必须通过 `docs/` 恢复上下文。
4. 工具无关：更换 AI 工具时，只要执行同一套启动流程即可接力。
5. 项目规则优先：通用 SOP 只提供框架，具体执行以项目内 `docs/00_AI_WORKBOOK.md` 为准。

## 2. 标准目录结构

项目根目录建议包含以下文档结构：

```text
project-root/
├── Ai-Coding-Sop.md              # 通用 SOP，可选；首次建项或规范调整时读取
├── docs/
│   ├── 00_AI_WORKBOOK.md         # 项目级 AI 必读入口与 Session 启动流程
│   ├── 01_PRODUCT_SPEC.md        # 产品说明书
│   ├── 02_REQUIREMENTS.md        # 产品需求文档 / PRD 索引
│   ├── 03_TECH_DESIGN.md         # 技术方案 / 架构设计
│   ├── 04_API_SPEC.md            # 接口文档
│   ├── 05_DATA_MODEL.md          # 数据模型 / 数据库设计
│   ├── 06_PROGRESS.md            # 开发进度表
│   ├── 07_CHANGELOG.md           # 变更日志 / 功能修复记录
│   ├── 08_TECH_NOTES.md          # 技术决策与问题解决记录
│   ├── 09_DEPLOY_GUIDE.md        # 部署与上线指南
│   ├── 10_GIT_WORKFLOW.md        # Git 分支与版本管理规范
│   └── 11_*.md                   # 可选扩展文档：完整 PRD、设计稿、测试账号、迁移映射等
├── README.md
└── src/ or app/
```

说明：

- `docs/00_AI_WORKBOOK.md` 必须是日常 AI Session 的唯一入口。
- `docs/01` 到 `docs/10` 是强建议核心文档。
- `docs/11` 起不固定命名，用于放项目深度文档。
- 旧目录、聊天记录、设计稿导出、需求原件可以迁入 `docs/11` 起，并由项目自行维护迁移映射。

## 3. 首次建项流程

首次建立项目或把旧项目纳入 AI 协作体系时，按以下顺序执行：

1. 阅读本 `Ai-Coding-Sop.md`。
2. 创建或整理 `docs/` 目录。
3. 编写 `docs/00_AI_WORKBOOK.md`，明确项目专属启动流程、必读文档顺序、禁止事项和汇报格式。
4. 编写或迁入 `docs/01_PRODUCT_SPEC.md` 与 `docs/02_REQUIREMENTS.md`。
5. 编写或迁入 `docs/03_TECH_DESIGN.md`、`docs/04_API_SPEC.md`、`docs/05_DATA_MODEL.md`。
6. 建立 `docs/06_PROGRESS.md`、`docs/07_CHANGELOG.md`、`docs/08_TECH_NOTES.md`。
7. 建立 `docs/09_DEPLOY_GUIDE.md` 与 `docs/10_GIT_WORKFLOW.md`。
8. 将完整 PRD、设计说明、测试账号、历史交接等深度资料归档到 `docs/11` 起的扩展文档。
9. 在 `README.md` 或仓库说明中标注：AI 请先阅读 `docs/00_AI_WORKBOOK.md`。
10. 从下一次 Session 开始，直接执行 `docs/00_AI_WORKBOOK.md` 中的启动流程。

## 4. AI 每次 Session 启动流程模板

每个项目应在 `docs/00_AI_WORKBOOK.md` 中固化以下流程，并根据项目实际扩展：

```text
你现在作为本项目的 AI 编码助手。请严格按以下顺序执行：

1. 阅读 docs/00_AI_WORKBOOK.md，确认协作规范、启动流程和项目专属规则。
2. 阅读 docs/01_PRODUCT_SPEC.md 和 docs/02_REQUIREMENTS.md，掌握产品定位与需求。
3. 阅读 docs/03_TECH_DESIGN.md、docs/04_API_SPEC.md 和 docs/05_DATA_MODEL.md，了解技术架构、接口范围和数据模型。
4. 阅读 docs/06_PROGRESS.md，确认当前阶段、已完成项、待办项和阻塞项。
5. 阅读 docs/07_CHANGELOG.md 最近 5 条，了解近期变更。
6. 阅读 docs/08_TECH_NOTES.md，了解已有技术决策，避免推翻重来。
7. 根据本次任务类型，只在需要时读取 docs/11 起的项目扩展文档。

读完后，请用一段话向我汇报：
- 项目当前阶段
- 最近完成的功能或变更
- 本次建议下一步任务
- 是否存在未解决阻塞
```

原则：

- 日常 Session 以 `docs/00_AI_WORKBOOK.md` 为入口，不以本通用 SOP 为入口。
- 项目扩展文档由 `docs/00_AI_WORKBOOK.md` 或对应索引文件说明，避免 AI 每次全量扫描。
- 若用户明确指定某个文档或目录，应按用户指令处理，并在必要时更新项目作业书。

## 5. 开发任务执行 SOP

每次开发任务遵循以下流程：

1. 确认上下文：执行项目内 Session 启动流程。
2. 明确任务类型：产品功能、技术修复、品牌文案、文档迁移、基础设施、上线部署或代码审查。
3. 拆解任务：说明任务理解、涉及文件、实现步骤、潜在风险。
4. 实施变更：遵循既有架构和 `docs/08_TECH_NOTES.md`，避免无关重构。
5. 自测验证：优先运行最小相关测试集，必要时扩大到全量测试。
6. 更新文档：按变更性质更新进度、变更日志、技术决策、接口文档或数据模型。
7. 汇报结果：说明改动范围、验证结果、未处理风险和建议下一步。

## 6. 文档更新规则

完成任务后必须主动判断是否更新以下文档：

- `docs/06_PROGRESS.md`：功能状态、待办、阻塞、当前阶段变化。
- `docs/07_CHANGELOG.md`：每次功能、修复、文档迁移、配置变更。
- `docs/08_TECH_NOTES.md`：重要技术决策、踩坑、兼容策略、暂不处理的风险。
- `docs/04_API_SPEC.md`：新增、修改或废弃接口。
- `docs/05_DATA_MODEL.md`：新增、修改或废弃数据表、字段、状态机。
- `docs/09_DEPLOY_GUIDE.md`：部署步骤、环境变量、上线检查变化。
- `docs/10_GIT_WORKFLOW.md`：分支、提交、版本策略变化。
- `docs/11` 起扩展文档：完整 PRD、视觉设计、测试账号、迁移映射等项目自定义内容。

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

- `FEAT`：新功能
- `FIX`：Bug 修复
- `DOCS`：文档
- `TEST`：测试
- `REFACTOR`：重构
- `CHORE`：配置、构建、依赖

### 7.3 `docs/08_TECH_NOTES.md`

```markdown
# 技术决策与问题记录

## [YYYY-MM-DD] 决策标题

**决策**：

**原因**：

**影响范围**：

**后续**：
```

### 7.4 `docs/10_GIT_WORKFLOW.md`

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

## 8. AI 切换交接检查清单

从一个 AI 工具切换到另一个时，人工或新 AI 应确认：

- 上一个任务是否完成。
- `docs/06_PROGRESS.md` 是否准确。
- `docs/07_CHANGELOG.md` 是否记录最近变更。
- `docs/08_TECH_NOTES.md` 是否记录新增技术决策。
- 是否存在未提交或未说明的本地改动。
- 新 AI 是否已执行项目内 Session 启动流程。

## 9. 上线协作流程

上线前应参考 `docs/09_DEPLOY_GUIDE.md`，至少确认：

1. 进度表中上线范围已明确。
2. 测试通过。
3. 环境变量已核对。
4. 数据库迁移可执行且有回滚策略。
5. 构建产物可复现。
6. 灰度或回归检查清单已准备。
7. 上线完成后更新进度、变更日志和版本记录。

## 10. 禁忌事项

- 不得在未执行项目内 Session 启动流程的情况下直接改代码。
- 不得推翻 `docs/08_TECH_NOTES.md` 中已确认的技术决策，除非用户明确同意。
- 不得遗忘更新 `docs/06_PROGRESS.md` 与 `docs/07_CHANGELOG.md`。
- 不得把通用 SOP 写成具体项目需求文档。
- 不得在项目稳定后要求每次 Session 重读本通用 SOP。
- 不得在未经确认的情况下删除或大范围重构既有代码。
- 不得把多个无关功能混入同一次提交或同一条变更记录。

## 11. 维护规则

- 通用协作方法变化时，更新 `Ai-Coding-Sop.md`。
- 具体项目的启动流程、品牌、架构、文档清单变化时，更新 `docs/00_AI_WORKBOOK.md`。
- 具体项目的需求和实现变化时，更新对应 `docs/` 文档。
- 若通用 SOP 与项目作业书冲突，项目内执行以 `docs/00_AI_WORKBOOK.md` 为准；通用 SOP 应随后修正。

## 12. 首次项目启动提示词

首次建立项目文档体系时，可以使用：

```text
你现在作为本项目的 AI 编码助手。请先阅读 Ai-Coding-Sop.md，按通用 SOP 帮我建立 docs/ 文档体系，并生成 docs/00_AI_WORKBOOK.md 作为后续每次 Session 的唯一启动入口。完成后更新 docs/06_PROGRESS.md、docs/07_CHANGELOG.md、docs/08_TECH_NOTES.md。
```

后续日常开发提示词应改为：

```text
你现在作为本项目的 AI 编码助手。请严格执行 docs/00_AI_WORKBOOK.md 中的 AI 每次 Session 启动流程，读完后汇报当前阶段、最近完成、建议下一步和已知阻塞。
```
