# Takeover Pack

这份规范定义“生成式接管包”能力。

它解决的问题是：

- 模型切换时，不想每次从头阅读全部工作区和项目文档。
- 编辑器切换时，不希望新工具靠聊天记录猜测当前状态。
- 工作区 / 项目 / 系统三层同时存在时，需要一个稳定的最小读取顺序。

核心原则：

- 接管包是**生成物**，不是新的事实源。
- 原始事实源仍然是 `AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`、`docs/`、`tasks.json`、`progress.md`、`workspace.config.json` 和 Git。
- 接管包负责“先读什么、当前状态是什么、下一步是什么”，不负责代替原始文档。

## 1. 输出文件

推荐生成到目标目录下的独立目录，例如：

```text
takeover-pack/
  TAKEOVER_BRIEF.md
  TAKEOVER_MANIFEST.json
```

其中：

- `TAKEOVER_BRIEF.md`：给人和模型看的最小可读摘要。
- `TAKEOVER_MANIFEST.json`：给脚本和工具看的机器可读读取顺序和状态摘要。

## 2. 作用边界

接管包应该回答：

- 当前是工作区、系统还是项目接管。
- 当前目标是什么。
- 必须先读哪些文件。
- 当前 Git 状态、最近提交、关键风险和下一步是什么。

接管包不应该做：

- 代替原始项目文档。
- 写入新的业务事实。
- 自动修改项目代码或子仓库状态。
- 把敏感信息从原始文档重新复制到新的长期文件里。

## 3. 支持的作用域

### 3.1 Project Scope

当目标目录是单个项目根目录时，生成项目接管包。

最小事实源：

- `AGENTS.md`
- `docs/00_AI_WORKBOOK.md`
- `HANDOFF.md`
- `docs/06_PROGRESS.md`
- `docs/08_TECH_NOTES.md`
- `tasks.json`
- `progress.md`
- Git

### 3.2 Workspace Scope

当目标目录包含 `workspace.config.json` 时，生成工作区接管包。

最小事实源：

- `AGENTS.md`，如果存在
- `workspace.config.json`
- `docs/WORKSPACE_PROJECT_MAP.md`，如果存在
- `docs/systems/*.md`，按目标 system 读取
- 相关 repo 的项目级入口文件

### 3.3 Focus Types

工作区级接管包可以进一步聚焦到：

- `workspace`
- `system`
- `repo`

推荐规则：

- 用户明确指定 `repo` 时，聚焦该 repo。
- 用户明确指定 `system` 时，聚焦该 system。
- `single_project` 模式且只有一个 repo 时，可自动聚焦该 repo。
- `multi_project_systems` 模式且只有一个 system 时，可自动聚焦该 system。
- 其他情况默认保持 `workspace` 级摘要，不替用户猜目标。

## 4. `TAKEOVER_BRIEF.md` 推荐结构

```markdown
# Takeover Brief

- Generated at:
- Generator version:
- Scope:
- Focus:
- Root path:

## Current State

- Current phase:
- Current task:
- Git branch:
- Last commit:
- Working tree:

## Minimal Read Order

1. ...
2. ...

## Known Risks

- ...

## Safe Next Step

- ...

## Notes

- This pack is generated. Source of truth remains the original files and Git.
```

要求：

- 控制在 1-2 屏内。
- 优先写“最小必须知道”的事实。
- 不复制大量原文。

## 5. `TAKEOVER_MANIFEST.json` 推荐字段

```json
{
  "schema_version": 1,
  "generated_at": "2026-04-24T10:00:00+08:00",
  "generator_version": "0.14.1",
  "scope": "workspace",
  "focus": {
    "type": "system",
    "name": "example-system"
  },
  "root_path": "E:/2026/Code",
  "summary": {
    "current_phase": "",
    "current_task": "",
    "branch": "",
    "last_commit": "",
    "working_tree": "clean"
  },
  "read_order": [
    {
      "path": "AGENTS.md",
      "reason": "workspace entrypoint"
    }
  ],
  "optional_reads": [],
  "warnings": [],
  "next_step": "",
  "freshness": {
    "stale_if": [
      "Any listed source-of-truth file changes after generation.",
      "The focused Git branch, HEAD commit, or working tree state changes after generation."
    ],
    "warning_if_older_than_hours": 168
  },
  "git_tracking": {
    "default_mode": "ignore",
    "recommended_gitignore_entries": [
      "takeover-pack/"
    ]
  }
}
```

## 6. 读取顺序规则

接管包输出的 `read_order` 必须遵守 `CONTEXT_RETRIEVAL.md`：

- 先 L1 入口文件
- 再 L2 当前工作集入口
- 深层背景文档只进入 `optional_reads`

坏做法：

- 把整个 `docs/` 全塞进 `read_order`
- 把所有历史归档默认列为“必须读取”

## 7. Git 规则

接管包可以读取并摘要 Git 状态，但不能自动提交。

可包含：

- 当前分支
- 最近提交
- 工作区是否有未提交改动

不应包含：

- 敏感 diff 内容
- 大段 patch

## 8. 安全规则

- 不把 `.env`、token、密钥、客户数据写进接管包。
- 不大段复制原始文档内容。
- 如果原始文档有 `<private>` 或等价敏感标记，不进入接管包。
- 接管包允许写“需要人工提供凭据”，不允许写真实值。

## 9. 新鲜度规则

接管包是否“过期”，优先看**事实源和 Git 状态是否变化**，不是只看生成时间。

接管包应视为 **stale** 的情况：

- 任一已列入 manifest 的 source-of-truth 文件在接管包生成后又发生变化。
- 聚焦 repo 的 Git 分支、最近 commit 或 working tree 状态在生成后发生变化。
- 工作区接管包聚焦到 repo / system 时，相关 repo 的交接文件或 Git 摘要发生变化。

接管包不应仅因为“生成时间老”就自动判定失效；如果事实源和 Git 状态都没有变化，它仍可能可用。

但仍建议增加一个**软提醒阈值**，例如：

- 超过 `168` 小时（7 天）未刷新时，提示人工复核是否需要重新刷新。

推荐输出：

- `freshness.generated_at`
- `freshness.latest_source_update_at`
- `freshness.tracked_sources[]`
- `freshness.git_snapshot`
- `freshness.stale_if[]`
- `freshness.warning_if_older_than_hours`

这样下一个 agent 不需要猜“它是不是旧了”，而是可以基于明确快照判断。

## 10. 生成时机

推荐在这些时机生成或刷新：

- 模型切换前
- 编辑器切换前
- 任务收尾完成并写好 handoff 记录后
- 工作区初始化完成后
- 工作区健康检查通过后
- 进入长期阻塞，需要明确交接时
- 准备交给其他 agent / IDE 继续执行时

其中：

- `generate-takeover-pack` 是底层生成器，只负责输出接管包。
- `refresh-takeover-pack` 是推荐入口，会先做 readiness 检查，再按触发场景刷新接管包。

## 11. Git 跟踪策略

默认策略：

- `takeover-pack/` 应视为可重建生成物。
- 没有明确协作需求时，推荐加入 `.gitignore`，默认不跟踪。

推荐 `.gitignore` 条目：

```gitignore
takeover-pack/
```

适合**跟踪进 Git**的例外场景：

- 团队明确依赖“提交后的接管包”做跨机器、跨账号或远程 code review 交接。
- 下游自动化、外部 IDE 或审计流程要求直接从 Git 读取接管包，而不是本地重新生成。
- 当前项目明确把“生成后的交接快照”当作要一起审阅的交付物之一。

不适合跟踪进 Git 的典型场景：

- 只是本机模型切换、编辑器切换或 session 恢复。
- 日常开发过程中高频刷新，会反复把工作树弄脏。
- 接管包内容主要用于临时恢复，不需要进入长期历史。

如果项目选择跟踪：

- 只在明确交接边界刷新，例如 `task_closeout`、`model_switch`。
- 与 `HANDOFF.md`、`docs/06_PROGRESS.md`、`docs/07_CHANGELOG.md` 等事实源更新一起提交。
- 不要把“频繁刷新 takeover-pack”变成日常编码中的默认脏改动来源。

## 12. 与其他文件的关系

- `AGENT_CONTINUITY.md`：定义中断恢复和模型切换原则。
- `CONTEXT_RETRIEVAL.md`：定义最小读取顺序。
- `WORKSPACE_CONFIG.md`：提供工作区级机器事实源。
- `HANDOFF.md`：项目级当前状态事实源。
- `WORK_REPORT.md`：人类汇报事实源。
- `TAKEOVER_BRIEF.md` / `TAKEOVER_MANIFEST.json`：生成式接管输出。

它们互相配合，但接管包不能替代原始文档。

## 13. 刷新包装器

推荐脚本：

- `scripts/refresh-takeover-pack.ps1`
- `scripts/refresh-takeover-pack.sh`
- `scripts/test-takeover-pack-freshness.ps1`
- `scripts/test-takeover-pack-freshness.sh`

推荐触发值：

- `manual`：手动刷新，适合日常临时交接。
- `task_closeout`：任务完成后刷新，给下一个模型或编辑器留下最小读取顺序。
- `model_switch`：模型 / IDE 切换前刷新。
- `workspace_check`：工作区 readiness 检查通过后刷新。

包装器行为：

- 先根据目标类型运行 `test-takeover-readiness` 或 `test-workspace-readiness`。
- `not_ready` 时停止刷新，不生成新的接管包。
- 可选在出现 warning 时停止：`-FailOnReadinessWarning` / `--fail-on-readiness-warning`。
- readiness 通过后，再调用 `generate-takeover-pack`。
- 刷新完成后输出下一步提示，明确这是 task closeout、model switch 还是 workspace check 场景。

边界：

- 包装器不自动提交、不自动 push，也不自动修改项目事实源。
- 包装器可以提醒接管包的新鲜度与 Git 跟踪建议，但不自动修改 `.gitignore`。
- 接管包本身仍然是可重建生成物；默认 Git 策略仍应偏向忽略，除非项目明确要求跟踪。

新鲜度检查器行为：

- 读取现有 `TAKEOVER_MANIFEST.json` 中的 `freshness` 元数据。
- 对比当前 source-of-truth 文件时间戳与生成时快照。
- 对比当前 Git branch / last commit / working tree 与生成时快照。
- 超过软提醒阈值时给出 warning，但不会仅因年龄判定 stale。
- `stale` 时退出非零，适合被 handoff、CI 或外层脚本调用。
