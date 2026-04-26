# SOP 进化候选池

这份文档用于记录 `AI-Coding-Takeover-SOP` 的未来能力候选。

它和其他几个文件的职责不同：

- `CHANGELOG.zh-CN.md`：记录已经发生的改动。
- `VERSION.zh-CN.md`：记录已经发布的版本。
- `EVOLUTION_HISTORY.zh-CN.md`：记录已经形成的关键取舍和演进理由。
- 本文件：记录"现在先不进主规范，但以后可能进入"的候选能力。

核心规则：

- 候选能力可以记录，但不能因为"看起来高级"就直接写入主规范。
- 只有在真实项目中重复证明有价值、边界清楚、可复用时，才进入 `specification/`、`templates/`、`scripts/` 或 `skills/`。
- 候选项默认保持工具中立，不为某个 IDE、插件或单一模型强绑定。

## 状态定义

- `watch`：已观察到，但暂未设计。
- `planned`：方向确认，后续可能立项。
- `specified`：规则或设计已写清，等待实现。
- `adopted`：已经进入主规范 / 模板 / 脚本 / skill。
- `deferred`：暂缓，未来条件成熟再评估。
- `rejected`：明确不适合本包。

## 评估标准

候选项要进入主规范，至少要满足：

- 跨项目可复用，不依赖某个具体业务。
- 与现有文件体系兼容：`AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`、`docs/`、`tasks.json`、`progress.md`。
- 不破坏当前包的工具中立性。
- 能说清楚边界：默认启用还是按需启用、项目层还是工作区层、规则还是脚本、主规范还是 skill。
- 有明确验证方式，而不是只停留在概念描述。

## 当前候选

### EB-002 工作区 / 项目混放文档迁移助手

- 来源：真实工作区里出现根目录 `docs/` 同时承载工作区层和项目层文档的情况。
- 当前状态：`watch`
- 优先级：中
- 目标形态：迁移指南，必要时再考虑脚本或 checklist。
- 为什么有价值：
  - 混放后容易出现双权威入口，AI 不知道该优先读哪个层级。
- 为什么暂不采纳：
  - 迁移策略强依赖现有目录结构，自动化误伤风险高。
- 重新评估条件：
  - 工作区文档混放问题重复出现。
  - 已总结出低风险迁移顺序和回滚方式。

### EB-003 项目知识语料 / 长期记忆增强层

- 来源：`claude-mem` 一类持久记忆系统的方法论。
- 当前状态：`watch`
- 优先级：中
- 目标形态：可选增强层规范，而不是强制依赖插件。
- 为什么有价值：
  - 可能补强"跨 session 检索项目历史"的能力。
  - 对大型项目的历史排查、上下文检索有帮助。
- 为什么暂不采纳：
  - 当前 SOP 已通过 `HANDOFF.md`、`progress.md`、`docs/`、Git 形成最小可恢复事实源。
  - 一旦直接引入具体记忆插件，容易破坏工具中立性和隐私边界。
- 重新评估条件：
  - 出现跨项目复用的、插件无关的知识语料抽象。
  - 能明确定义敏感信息过滤、索引层级和退出机制。

### EB-004 项目时间线 / 进化报告

- 来源：长期维护项目时，对"为什么走到今天这一步"的叙事性回顾需求。
- 当前状态：`watch`
- 优先级：低
- 目标形态：人类可读报告模板，可能是 `WORK_REPORT` 的补充文档，不直接替代 `CHANGELOG`。
- 为什么有价值：
  - `CHANGELOG` 适合记录变化，不适合讲清演进脉络。
- 为什么暂不采纳：
  - 当前 `EVOLUTION_HISTORY.zh-CN.md` 已覆盖 SOP 包自身叙事；项目侧是否需要同类文件，还缺统一触发条件。
- 重新评估条件：
  - 多个项目都出现"需要给人快速讲清历史演进"的固定场景。

### EB-005 技术栈专用 starter skills

- 来源：真实项目中反复出现 Laravel、Next.js、Vue、Supabase、WeChat 等栈的接管套路。
- 当前状态：`planned`
- 优先级：中
- 目标形态：少量高价值、可验证的技术栈专用 skill。
- 为什么有价值：
  - 能把通用 SOP 延伸到高频栈的专项工作流。
- 为什么暂不一次性采纳：
  - 如果没有稳定边界，容易退化成大型角色库或碎片化技巧集合。
- 重新评估条件：
  - 同一技术栈在多个项目里重复使用，且流程差异不大。

### EB-006 精选子代理样例集

- 来源：`agency-agents` 类项目的角色组织方式，以及当前已加入的 `SUBAGENT_TEMPLATE.md`。
- 当前状态：`deferred`
- 优先级：低
- 目标形态：少量证据驱动的样例，而不是大规模角色库。
- 为什么有价值：
  - 有助于把"模板"进一步落到几个高频协作角色样例上。
- 为什么当前暂缓：
  - 当前更需要先把子代理模板和使用边界跑顺。
  - 过早引入大量角色，会稀释本包"工程接管 SOP"的主定位。
- 重新评估条件：
  - 真实项目里重复出现 2-3 个稳定子代理角色，并且边界清晰。

## 已归档候选项

以下候选项已被正式采纳并实现，保留在此作为历史记录：

### [归档] EB-001 工作区初始化脚本

- 原状态：`adopted`
- 采纳版本：0.11.0
- 实现：`scripts/init-agent-workspace.ps1`、`scripts/init-agent-workspace.sh`
- 说明：已在 0.11.0 实现独立工作区初始化脚本，并在 0.12.0 增补 `workspace.config.json` 和健康检查。

### [归档] EB-007 生成式接管包 / 接管摘要器

- 原状态：`adopted`
- 采纳版本：0.13.0
- 实现：`specification/TAKEOVER_PACK.md`、`scripts/generate-takeover-pack.ps1/.sh`
- 说明：已输出 `TAKEOVER_BRIEF.md` 和 `TAKEOVER_MANIFEST.json`，支持项目级、工作区级和聚焦模式。

### [归档] EB-008 接管包自动刷新与收尾挂钩

- 原状态：`adopted`
- 采纳版本：0.14.0
- 实现：`scripts/refresh-takeover-pack.ps1`、`scripts/refresh-takeover-pack.sh`
- 说明：已支持 `task_closeout`、`model_switch`、`workspace_check`、`manual` 四种触发模式。

### [归档] EB-009 接管包新鲜度 / Git 跟踪策略

- 原状态：`done`
- 采纳版本：0.14.1
- 实现：`specification/TAKEOVER_PACK.md`（更新）、`scripts/generate-takeover-pack.ps1/.sh`（更新）、`scripts/test-takeover-pack-freshness.ps1/.sh`
- 说明：已定义事实源漂移+Git 漂移为主的新鲜度判断，默认忽略 `takeover-pack/`，7 天软提醒阈值。

## 使用规则

当你想把一个新想法记进本文件时，至少写清：

- 来源项目或来源资料。
- 当前观察到的能力。
- 为什么现在不进入主规范。
- 未来在什么条件下重评。
- 预计会落到 `specification/`、`templates/`、`scripts/` 还是 `skills/`。

当一个候选项被正式采纳后：

1. 先把实际规则或实现写进主文件。
2. 更新 `CHANGELOG`、`VERSION`、`PACKAGE_MANIFEST.json` 和 `PACKAGE_HASHES.json`。
3. 在 `EVOLUTION_HISTORY.zh-CN.md` 记录为什么采纳。
4. 再把本文件中的候选项移入"已归档候选项"区。
