# Multi-Project Workspace

这份规范用于“一个工作区目录下包含多个项目仓库”的场景。

典型例子：

- `Code/` 下有多个彼此独立的项目。
- `Code/` 下同时存在一个前端仓库和一个后端仓库，它们属于同一业务系统。
- 同一个工作区里，既有独立项目，也有成对协作项目。

核心原则：不要把“工作区”误当成“单个项目仓库”。

## 1. 三层结构

推荐用三层来接管：

```text
WORKSPACE -> PROJECT -> SYSTEM
```

### 1.1 Workspace Layer

工作区层负责管理“项目集合”，不直接承载某个单一项目的开发上下文。

适合放在工作区根目录：

```text
Code/
  AGENTS.md
  workspace.config.json
  AI-Coding-Takeover-SOP/
  docs/
    WORKSPACE_PROJECT_MAP.md
    systems/
      some-system.md
```

工作区层回答：

- 这里有哪些项目。
- 哪些项目彼此独立。
- 哪些项目属于同一业务系统。
- 接手某类任务时，应该进入哪个仓库。
- 各仓库预期使用哪个 Git 身份。

### 1.2 Project Layer

项目层负责单个仓库的日常开发、验证、记录、交接和 Git 提交。

每个项目仓库都应该独立拥有：

```text
project-root/
  AGENTS.md
  HANDOFF.md
  WORK_REPORT.md
  tasks.json
  progress.md
  docs/
```

项目层回答：

- 这个仓库当前做到哪。
- 当前任务是什么。
- 改哪些文件。
- 如何验证。
- 最近 commit 和风险是什么。

### 1.3 System Layer

系统层用于描述“多个仓库组成同一业务系统”的关系。

例如：

- `toedit-ai` = 前端
- `yiwensanzhiapi` = 后端 / 管理接口

系统层不承载代码提交，但承载跨仓协作约束。

系统层回答：

- 哪几个仓库属于同一系统。
- 前后端如何联调。
- 共享环境、鉴权、接口边界是什么。
- 跨仓任务如何拆解。
- 哪些变更必须双仓同步。

## 2. 工作区不等于 Git 仓库

默认情况下，工作区根目录不是必须的 Git 仓库。

推荐默认策略：

- 每个真实项目目录各自保持自己的 Git 仓库。
- 工作区根目录只作为项目集合和导航入口。
- 不要为了“统一管理”就把多个无关项目强行并到一个 Git 仓库。

只有在用户明确要做 monorepo 或 workspace-repo 时，才把工作区本身初始化成 Git 仓库。

## 3. 独立项目接管

对于彼此独立的项目：

- 逐个项目单独初始化接管文件。
- AI 只进入当前任务相关仓库。
- 不要把一个项目的 `AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md` 当成另一个项目的规则来源。

适用例子：

- `wechat`
- `yctech.toedit.com`

## 4. 前后端分仓系统接管

对于“前端仓库 + 后端仓库 + 后台管理仓库”这种组合，推荐：

1. 每个仓库保持独立 Git。
2. 工作区层维护项目地图。
3. 系统层维护仓库关系和接口边界。
4. 跨仓任务先写系统级拆解，再进入各自仓库执行。

不要直接做：

- 在工作区层混合提交多个仓库的代码。
- 让一个仓库的 `tasks.json` 代替整个系统的任务事实源。
- 用一个仓库的 `AGENTS.md` 覆盖另一个仓库的限制。

## 5. 推荐文件

### 5.1 工作区机器配置

推荐创建：

```text
Code/workspace.config.json
```

可用 `WORKSPACE_CONFIG.md` 理解字段结构，或用 `init-agent-workspace` 自动生成初始文件。

它应该至少包含：

- 工作区模式
- 工作区层是否启用
- 是否要求 `AGENTS.md`
- 是否要求 `docs/WORKSPACE_PROJECT_MAP.md`
- 是否要求 `docs/systems/`
- 可复用 `git_profiles`
- 工作区内仓库列表

### 5.2 工作区项目地图

推荐创建：

```text
Code/docs/WORKSPACE_PROJECT_MAP.md
```

可用 `WORKSPACE_PROJECT_MAP_TEMPLATE.md` 初始化。

它应该至少包含：

- 项目名
- 目录路径
- 是否独立
- 是否属于某个系统
- 技术栈
- 部署环境
- 当前负责人或接手状态
- 备注

### 5.3 系统关系文档

对于多仓协作系统，推荐创建：

```text
Code/docs/systems/<system-name>.md
```

可用 `SYSTEM_RELATION_TEMPLATE.md` 初始化。

它应该至少包含：

- 系统名称
- 组成仓库
- 每个仓库的角色
- 共享环境和域名
- API base URL
- 鉴权 / session 机制
- 联调顺序
- 发布顺序
- 跨仓任务拆解方式

## 6. 接管流程

### 6.1 进入工作区的新会话

当 AI 进入工作区根目录而不是某个项目根目录时，先执行：

```text
WORKSPACE INTAKE -> IDENTIFY TARGET PROJECT OR SYSTEM -> ENTER RELEVANT REPO -> PROJECT INTAKE
```

第一步不要直接改代码。

先做：

1. 读取工作区 `AGENTS.md`。
2. 读取 `workspace.config.json`，如果存在。
3. 读取 `docs/WORKSPACE_PROJECT_MAP.md`，如果存在。
4. 如为跨仓系统任务，读取对应 `docs/systems/<system>.md`。
5. 确认当前任务属于哪个项目或哪个系统。
6. 只进入相关仓库继续项目级接管。

### 6.2 单仓任务

如果任务只属于单个仓库：

```text
ENTER PROJECT -> READ PROJECT ENTRYPOINTS -> PLAN -> BUILD -> VERIFY -> UPDATE RECORDS -> COMMIT
```

### 6.3 跨仓任务

如果任务涉及多个仓库：

```text
READ SYSTEM DOC -> SPLIT FE/BE TASKS -> EXECUTE REPO BY REPO -> VERIFY INTEGRATION -> UPDATE ALL RECORDS
```

建议顺序：

1. 写系统级变更说明或 spec。
2. 拆成前端子任务、后端子任务。
3. 在后端仓库完成接口或数据契约。
4. 在前端仓库对接并验证。
5. 做联调验证。
6. 分别提交各自仓库的 commit。
7. 更新系统关系文档中的兼容性和联调记录。

## 7. Git 规则

多项目工作区下的 Git 规则：

- commit 永远在具体项目仓库里做。
- 不在工作区层替代项目仓库做提交。
- 跨仓改动要拆成仓库内独立 commit。
- 每个仓库的 `HANDOFF.md` 和 `WORK_REPORT.md` 都要更新。
- 如果有系统级联调变化，额外更新系统关系文档。

## 8. 文档优先级

当多层文档同时存在时，按以下优先级解释：

1. 用户当前明确指令。
2. 当前项目仓库的 `AGENTS.md`。
3. 当前项目仓库的 `docs/00_AI_WORKBOOK.md`。
4. 当前系统关系文档。
5. 工作区项目地图。
6. `workspace.config.json`。
7. 通用 SOP 包规范。

如果冲突，必须明确指出，不能自行拍板覆盖。

## 9. 禁止事项

- 不要把工作区根目录误当成单个项目根目录。
- 不要把多个无关项目的上下文混在一个任务里。
- 不要把跨仓任务只记录在某一个仓库里。
- 不要在一个 commit 里混合多个仓库的改动说明。
- 不要在没有系统关系文档的情况下大规模联动修改前后端。

## 10. 最小落地标准

一个多项目工作区达到“可被 AI 稳定接管”的最低标准：

- [ ] 工作区有 `workspace.config.json`。
- [ ] 工作区有 `AGENTS.md`。
- [ ] 工作区有 `docs/WORKSPACE_PROJECT_MAP.md`。
- [ ] 每个活跃项目仓库有自己的项目级接管文件。
- [ ] 每个跨仓系统都有系统关系文档。
- [ ] AI 知道当前任务属于工作区层、项目层还是系统层。
- [ ] Git 操作只在具体仓库执行。

如果未达到，优先补 `workspace.config.json`、地图和系统关系，再继续跨仓任务。
