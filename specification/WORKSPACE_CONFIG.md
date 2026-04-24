# Workspace Config

这份规范定义工作区级机器可读配置文件：

```text
workspace.config.json
```

它的作用不是替代 `docs/WORKSPACE_PROJECT_MAP.md`，而是给脚本、自动检查和后续接管器提供稳定事实源。

核心分工：

- `workspace.config.json`：机器可读配置，给脚本和工具使用。
- `docs/WORKSPACE_PROJECT_MAP.md`：人类可读地图，给 AI 和维护者快速理解使用。
- `docs/systems/*.md`：跨仓系统关系和契约说明。

## 1. 为什么需要这个文件

仅靠 Markdown 很难稳定支持：

- 工作区模式切换：单项目、多个独立项目、多个关联系统。
- 多仓库 Git 账号配置。
- 脚本级健康检查。
- 其他模型 / 编辑器的最小接管顺序。

因此需要一个工作区级机器事实源。

## 2. 文件位置

推荐放在工作区根目录：

```text
Code/
  workspace.config.json
```

## 3. 推荐字段

```json
{
  "schema_version": 1,
  "workspace_name": "Code",
  "root_path": "E:/2026/Code",
  "workspace_mode": "multi_project_independent",
  "workspace_layer": {
    "enabled": true,
    "agents_required": false,
    "project_map_required": true,
    "systems_dir_required": false,
    "git_repo": false
  },
  "git_profiles": {
    "default": {
      "name": "AI Assistant",
      "email": "ai-assistant@example.local"
    }
  },
  "repos": [
    {
      "name": "AI-Coding-Takeover-SOP",
      "path": "AI-Coding-Takeover-SOP",
      "type": "independent",
      "system": "",
      "git_repo": true,
      "git_profile": "default",
      "takeover_enabled": true,
      "notes": ""
    }
  ]
}
```

## 4. 字段说明

### 4.1 顶层字段

- `schema_version`：当前配置版本，便于后续升级。
- `workspace_name`：工作区名称。
- `root_path`：工作区根目录绝对路径。
- `workspace_mode`：工作区模式。
- `workspace_layer`：工作区层文件和 Git 的要求。
- `git_profiles`：可复用 Git 身份配置。
- `repos`：工作区内仓库列表。

### 4.2 `workspace_mode`

允许值：

- `single_project`
- `multi_project_independent`
- `multi_project_systems`

含义：

- `single_project`：工作区基本等于一个项目，不默认要求工作区层文档。
- `multi_project_independent`：多个项目彼此独立，至少需要项目地图。
- `multi_project_systems`：多个仓库构成同一业务系统，需要系统文档。

### 4.3 `workspace_layer`

- `enabled`：是否启用工作区层。
- `agents_required`：是否要求工作区根目录存在 `AGENTS.md`。
- `project_map_required`：是否要求 `docs/WORKSPACE_PROJECT_MAP.md`。
- `systems_dir_required`：是否要求 `docs/systems/`。
- `git_repo`：是否要求工作区根目录本身是 Git 仓库。

### 4.4 `git_profiles`

这是“仓库 -> Git 身份”的映射来源。

每个 profile 推荐包含：

- `name`
- `email`

示例：

```json
"git_profiles": {
  "default": {
    "name": "ThinkCsly",
    "email": "thinkcsly@163.com"
  },
  "company": {
    "name": "Company Bot",
    "email": "bot@example.com"
  }
}
```

规则：

- 不要求脚本自动改全局 Git 配置。
- 推荐把 profile 应用到 repo-local `git config`。
- 工作区级健康检查应校验 repo 配置是否引用了存在的 profile。

### 4.5 `repos`

每个 repo 推荐字段：

- `name`
- `path`
- `type`
- `system`
- `git_repo`
- `git_profile`
- `takeover_enabled`
- `notes`

说明：

- `path` 可以是相对工作区根目录的相对路径，也可以是绝对路径。
- `type` 可与 `WORKSPACE_PROJECT_MAP.md` 中的项目类型保持一致。
- `system` 为空字符串表示不属于任何系统。
- `git_repo` 表示此目录按预期应为 Git 仓库。
- `git_profile` 引用 `git_profiles` 中的键。
- `takeover_enabled` 表示是否已纳入 AI 接管范围。

## 5. 模式建议

### 5.1 `single_project`

推荐：

```json
"workspace_mode": "single_project",
"workspace_layer": {
  "enabled": false,
  "agents_required": false,
  "project_map_required": false,
  "systems_dir_required": false,
  "git_repo": false
}
```

### 5.2 `multi_project_independent`

推荐：

```json
"workspace_mode": "multi_project_independent",
"workspace_layer": {
  "enabled": true,
  "agents_required": false,
  "project_map_required": true,
  "systems_dir_required": false,
  "git_repo": false
}
```

### 5.3 `multi_project_systems`

推荐：

```json
"workspace_mode": "multi_project_systems",
"workspace_layer": {
  "enabled": true,
  "agents_required": true,
  "project_map_required": true,
  "systems_dir_required": true,
  "git_repo": false
}
```

## 6. 初始化规则

`init-agent-workspace` 应默认创建 `workspace.config.json`。

推荐行为：

- 默认模式：`multi_project_independent`
- `single_project`：只创建配置，不默认创建工作区层文档
- `multi_project_independent`：默认创建 `docs/WORKSPACE_PROJECT_MAP.md`
- `multi_project_systems`：默认创建 `docs/WORKSPACE_PROJECT_MAP.md`、`AGENTS.md`、`docs/systems/`

## 7. 健康检查规则

当前可用脚本：

```text
scripts/test-workspace-readiness.ps1
scripts/test-workspace-readiness.sh
```

它们至少校验：

- `workspace.config.json` 是否存在并可解析
- `workspace_mode` 是否合法
- `workspace_layer` 是否与模式一致
- `git_profiles` 是否可被 `repos[*].git_profile` 正确引用
- `repos[*].path` 是否存在
- 需要是 Git 仓库的目录是否真的有 `.git`
- `multi_project_systems` 模式下是否存在对应系统文档
- 是否把项目级 `docs/00-10` 错放在工作区根目录
- `takeover_enabled` 的 repo 是否已具备最小项目级入口
- repo-local Git 身份是否与 `git_profiles` 匹配

## 8. 与其他文件的关系

- `WORKSPACE_INITIALIZATION.md`：说明工作区初始化的边界和默认输出
- `MULTI_PROJECT_WORKSPACE.md`：说明工作区 / 项目 / 系统三层模型
- `WORKSPACE_PROJECT_MAP_TEMPLATE.md`：项目地图的人类可读模板
- `workspace.config.json`：机器可读工作区配置
- `test-workspace-readiness`：工作区级健康检查入口

它们互相补充，不应互相替代。
