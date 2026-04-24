# Workspace Initialization

这份规范定义“工作区层初始化”该怎么做。

它解决的问题不是“如何初始化单个项目”，而是：

- 一个目录下有多个项目时，工作区层要不要建文档。
- 工作区层应该生成哪些文件。
- 工作区层和项目层的边界是什么。
- 未来如果做自动化脚本，脚本应该创建什么，不应该创建什么。

核心规则：

- 工作区初始化不是项目初始化。
- 工作区层默认不承载项目级 `docs/00-10`。
- 工作区层是可选能力，只在多项目导航或跨仓协作场景下启用。
- `workspace.config.json` 应作为工作区级机器事实源。

## 1. 什么时候用这份规范

使用本规范：

- 一个工作区目录下有多个独立项目仓库。
- 一个工作区目录下有前端仓库、后端仓库、管理后台等多仓系统。
- 需要维护工作区级 `docs/WORKSPACE_PROJECT_MAP.md`。
- 需要维护 `docs/systems/*.md` 来描述跨仓契约和联调顺序。
- 需要让工作区层规则本身具备可追踪、可恢复的文件入口。

不要因为“目录名叫 `Code/`”就默认启用工作区初始化。

## 2. 什么时候不要用

以下场景不要优先做工作区初始化：

- 当前只有一个活跃项目。
- 工作区只是随手放项目的目录，不需要维护地图或系统关系。
- 任务只涉及单个仓库，且没有跨仓上下文需求。

这种情况直接做项目级初始化即可：

```text
project-root -> AGENTS.md / HANDOFF.md / WORK_REPORT.md / tasks.json / progress.md / docs/00-10
```

## 3. 决策树

### 3.1 单项目或无关联项目

推荐：

- 不建立工作区层文档，或只保留一个极简的工作区 `AGENTS.md`。
- 直接在实际项目仓库执行项目级初始化。

### 3.2 多个独立项目

推荐最小工作区层：

- `workspace.config.json`，记录工作区模式、仓库列表和 Git 身份配置。
- `AGENTS.md`，说明这是工作区入口，不是项目根目录。
- `docs/WORKSPACE_PROJECT_MAP.md`，记录有哪些项目、各自路径和类型。

通常不需要：

- 工作区级 `HANDOFF.md`
- 工作区级 `tasks.json`
- 工作区级 `docs/00-10`

### 3.3 多个关联项目或前后端分仓系统

推荐工作区层：

- `workspace.config.json`
- `AGENTS.md`
- `docs/WORKSPACE_PROJECT_MAP.md`
- `docs/systems/`
- `docs/systems/<system-name>.md`

项目级文件仍然要分别存在于各仓库内。

## 4. 当前脚本的默认输出

当前工作区初始化脚本默认总会创建：

```text
workspace-root/
  workspace.config.json
```

根据模式和开关，再决定是否创建：

```text
workspace-root/
  AGENTS.md
  docs/
    WORKSPACE_PROJECT_MAP.md
    systems/
```

模式规则：

- `single_project`：默认只创建 `workspace.config.json`
- `multi_project_independent`：默认创建 `workspace.config.json` 和 `docs/WORKSPACE_PROJECT_MAP.md`
- `multi_project_systems`：默认创建 `workspace.config.json`、`AGENTS.md`、`docs/WORKSPACE_PROJECT_MAP.md`、`docs/systems/`

以下内容仍可显式开关：

- `AGENTS.md`：使用 `-CreateWorkspaceAgents` / `--create-workspace-agents`
- `docs/systems/`：使用 `-CreateSystemsDir` / `--create-systems-dir`

原因：

- `workspace.config.json` 是最小机器入口。
- `WORKSPACE_PROJECT_MAP.md` 是最小人工路由入口。
- `AGENTS.md` 和 `docs/systems/` 很常用，但不是每个工作区都需要。

## 5. 工作区初始化脚本绝不能默认创建的内容

以下内容不应在工作区根目录默认创建：

- `HANDOFF.md`
- `WORK_REPORT.md`
- `tasks.json`
- `progress.md`
- `docs/00_AI_WORKBOOK.md`
- `docs/01_PRODUCT_SPEC.md`
- `docs/02_REQUIREMENTS.md`
- `docs/03_TECH_DESIGN.md`
- `docs/04_API_SPEC.md`
- `docs/05_DATA_MODEL.md`
- `docs/06_PROGRESS.md`
- `docs/07_CHANGELOG.md`
- `docs/08_TECH_NOTES.md`
- `docs/09_DEPLOY_GUIDE.md`
- `docs/10_GIT_WORKFLOW.md`

原因：

- 这些文件默认属于项目层，而不是工作区导航层。
- 一旦工作区根目录也生成项目级文档，AI 很容易把工作区误认成单个项目根目录。

## 6. 与 `init-agent-project` 的关系

未来工作区初始化应是独立命令，而不是 `init-agent-project` 的附属参数。

原因：

- 项目初始化关心的是“单仓库接管”。
- 工作区初始化关心的是“项目集合导航和系统关系”。
- 两者职责不同，错误输出的代价也不同。

正确关系：

```text
先决定是否需要工作区层
-> 如需要，初始化 workspace layer
-> 再按具体仓库逐个执行 project init
```

错误做法：

- 用项目初始化脚本直接把工作区根目录当成项目根目录。
- 在工作区初始化时顺带去改子仓库。
- 让一个工作区脚本自动帮所有子项目创建项目级文档而不经确认。

## 7. 脚本参数边界

当前 `init-agent-workspace` 支持：

- `-WorkspacePath` / `--workspace-path`
- `-WorkspaceMode` / `--workspace-mode`
- `-DryRun` / `--dry-run`
- `-InitGit` / `--init-git`
- `-CreateWorkspaceAgents` / `--create-workspace-agents`
- `-CreateSystemsDir` / `--create-systems-dir`

其中：

- `-WorkspaceMode`：支持 `single_project`、`multi_project_independent`、`multi_project_systems`
- `-DryRun`：只预览动作，不写文件。
- `-InitGit`：默认关闭。
- `-CreateWorkspaceAgents`：默认关闭，按需创建工作区入口 `AGENTS.md`。
- `-CreateSystemsDir`：默认关闭，可在多项目但暂未确认跨仓系统时稍后再创建。

## 8. Git 规则

工作区根目录是否初始化 Git，是可选决策，不是默认要求。

推荐：

- `AI-Coding-Takeover-SOP/` 自己保持独立 Git 仓库。
- 各真实项目各自保持独立 Git 仓库。
- 工作区根目录只在你要长期维护工作区级 `docs/`、地图、系统关系和规则时，才考虑建立轻量管理仓库。

即使工作区根目录建立 Git，也不改变以下规则：

- 代码提交仍应在各项目仓库内完成。
- 不在工作区根目录替代项目仓库做业务代码提交。

## 9. 初始化后的最低动作

工作区层初始化完成后，至少做这些事：

1. 编辑 `workspace.config.json`，确认工作区模式、`git_profiles`、`repos` 和 `takeover_enabled`。
2. 填写 `docs/WORKSPACE_PROJECT_MAP.md`，如果当前模式需要它。
3. 确认哪些目录是真实项目，哪些只是资料或依赖目录。
4. 对存在跨仓关系的系统建立 `docs/systems/<system>.md`。
5. 明确哪些项目已完成项目级初始化，哪些还没有。
6. 运行 `test-workspace-readiness`，确认工作区层状态可被其他模型稳定接手。
7. 后续单仓任务只进入对应项目，不在工作区层直接改业务代码。

## 10. 已有混放文档时的处理

如果工作区根目录已经有一套项目型 `docs/00-10`，先判断：

- 这个工作区根目录本身是不是一个真实项目。
- 这些文档到底属于工作区层，还是某个具体项目。

如果工作区根目录不是实际项目：

- 不要继续把项目级文档留在工作区根目录作为长期事实源。
- 应逐步迁回对应项目仓库。
- 工作区层只保留地图、系统关系和必要的入口说明。

如果工作区根目录本身就是一个真实项目：

- 那它既是项目层，也是工作区承载目录。
- 必须明确哪些文档是项目级事实源，哪些只是工作区导航补充。

## 11. 未来自动化的验收标准

未来工作区初始化脚本至少应满足：

- [ ] 默认创建 `workspace.config.json`
- [ ] 默认不创建项目级 `docs/00-10`
- [ ] 默认不触碰子项目仓库
- [ ] 支持 `DryRun`
- [ ] 不覆盖已有工作区文件
- [ ] 工作区 Git 初始化默认关闭
- [ ] 可选创建 `docs/systems/`
- [ ] 初始化后的文件能直接支撑 `MULTI_PROJECT_WORKSPACE.md` 的读取顺序
- [ ] 能与工作区级健康检查脚本配套使用
