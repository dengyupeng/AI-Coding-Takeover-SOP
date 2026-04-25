# SOP 进化候选池

这份文档用于记录 `AI-Coding-Takeover-SOP` 的未来能力候选。

它和其他几个文件的职责不同：

- `CHANGELOG.zh-CN.md`：记录已经发生的改动。
- `VERSION.zh-CN.md`：记录已经发布的版本。
- `EVOLUTION_HISTORY.zh-CN.md`：记录已经形成的关键取舍和演进理由。
- 本文件：记录“现在先不进主规范，但以后可能进入”的候选能力。

核心规则：

- 候选能力可以记录，但不能因为“看起来高级”就直接写入主规范。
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

### EB-001 工作区初始化脚本

- 来源：多项目工作区真实使用，以及工作区层 / 项目层混淆问题。
- 当前状态：`adopted`
- 优先级：高
- 目标形态：新增独立的 `init-agent-workspace` 脚本，而不是继续堆到 `init-agent-project`。
- 为什么有价值：
  - 反复出现“工作区级 `docs/WORKSPACE_PROJECT_MAP.md`、`docs/systems/` 是否会自动创建”的疑问。
  - 多项目工作区需要独立初始化入口，但不应该生成项目级 `docs/00-10`。
- 采纳结果：
  - 已在 `0.11.0` 通过 `scripts/init-agent-workspace.ps1` 和 `scripts/init-agent-workspace.sh` 实现。
  - 默认只创建工作区地图，`AGENTS.md` 和 `docs/systems/` 改为显式开关。
  - 已在 `0.12.0` 增补 `workspace.config.json` 规则和工作区健康检查脚本。
- 重新评估条件：
  - 后续如果要加入工作区 Git profile 批量应用器，或把工作区事实源接到生成式接管器，再作为下一阶段候选继续演进。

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
  - 可能补强“跨 session 检索项目历史”的能力。
  - 对大型项目的历史排查、上下文检索有帮助。
- 为什么暂不采纳：
  - 当前 SOP 已通过 `HANDOFF.md`、`progress.md`、`docs/`、Git 形成最小可恢复事实源。
  - 一旦直接引入具体记忆插件，容易破坏工具中立性和隐私边界。
- 重新评估条件：
  - 出现跨项目复用的、插件无关的知识语料抽象。
  - 能明确定义敏感信息过滤、索引层级和退出机制。

### EB-004 项目时间线 / 进化报告

- 来源：长期维护项目时，对“为什么走到今天这一步”的叙事性回顾需求。
- 当前状态：`watch`
- 优先级：低
- 目标形态：人类可读报告模板，可能是 `WORK_REPORT` 的补充文档，不直接替代 `CHANGELOG`。
- 为什么有价值：
  - `CHANGELOG` 适合记录变化，不适合讲清演进脉络。
- 为什么暂不采纳：
  - 当前 `EVOLUTION_HISTORY.zh-CN.md` 已覆盖 SOP 包自身叙事；项目侧是否需要同类文件，还缺统一触发条件。
- 重新评估条件：
  - 多个项目都出现“需要给人快速讲清历史演进”的固定场景。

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
  - 有助于把“模板”进一步落到几个高频协作角色样例上。
- 为什么当前暂缓：
  - 当前更需要先把子代理模板和使用边界跑顺。
  - 过早引入大量角色，会稀释本包“工程接管 SOP”的主定位。
- 重新评估条件：
  - 真实项目里重复出现 2-3 个稳定子代理角色，并且边界清晰。

### EB-007 生成式接管包 / 接管摘要器

- 来源：跨模型、跨编辑器切换时，不希望每次都从头扫描全部工作区和项目文档。
- 当前状态：`adopted`
- 优先级：高
- 目标形态：根据 `workspace.config.json`、`AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`、`docs/` 和 Git 状态，生成最小可读的接管摘要和读取顺序。
- 为什么有价值：
  - 能让 Codex、Gemini、Claude Code、不同 IDE 更快接手。
  - 能把“先读什么、后读什么”从人工经验转成稳定输出。
- 采纳结果：
  - 已在 `0.13.0` 通过 `specification/TAKEOVER_PACK.md`、`scripts/generate-takeover-pack.ps1` 和 `scripts/generate-takeover-pack.sh` 实现。
  - 标准输出为 `takeover-pack/TAKEOVER_BRIEF.md` 与 `takeover-pack/TAKEOVER_MANIFEST.json`。
  - 已支持项目级接管、工作区级接管，以及工作区下的 `repo` / `system` 聚焦。
- 重新评估条件：
  - 后续如要加入接管包自动刷新、任务完成自动更新或 IDE 插件集成，再作为下一阶段候选继续演进。

### EB-008 接管包自动刷新与收尾挂钩

- 来源：接管包已经落地后，后续最自然的问题变成“何时自动刷新”。
- 当前状态：`adopted`
- 优先级：中
- 目标形态：在任务收尾、模型切换前或工作区健康检查后，自动提示或刷新接管包。
- 为什么有价值：
  - 避免接管包生成后长期过期。
  - 让多模型接力更接近固定闭环，而不是临时手动动作。
- 采纳结果：
  - 已在 `0.14.0` 通过 `scripts/refresh-takeover-pack.ps1` 和 `scripts/refresh-takeover-pack.sh` 实现。
  - 刷新前会先跑项目级或工作区级 readiness 检查，再调用底层 `generate-takeover-pack`。
  - 已支持 `task_closeout`、`model_switch`、`workspace_check` 和 `manual` 四类触发值。
- 重新评估条件：
  - 如果后续要加入接管包新鲜度检测、Git 跟踪策略或 IDE 插件集成，再作为下一阶段候选继续演进。

### EB-009 接管包新鲜度 / Git 跟踪策略

- 来源：接管包开始进入固定流程后，会自然出现“它是否过期”和“是否应该进入 Git”的边界问题。
- 当前状态：`done`
- 优先级：低
- 目标形态：定义接管包新鲜度判断、推荐 `.gitignore` / 跟踪策略，以及何时提醒重新刷新。
- 为什么有价值：
  - 可减少“代码已提交但接管包还是旧的”这类认知偏差。
  - 可减少生成物把工作树弄脏后，AI 和人都不确定该不该提交的情况。
- 已采纳实现：
  - 已在 `0.14.1` 通过 `specification/TAKEOVER_PACK.md`、`specification/GIT_PROJECT_SETUP.md`、`scripts/generate-takeover-pack.ps1` 和 `scripts/generate-takeover-pack.sh` 实现。
  - 默认 Git 策略改为忽略 `takeover-pack/`，只在项目明确需要提交交接生成物时跟踪。
  - 接管包输出新增 freshness 元数据，按事实源漂移和 Git 漂移判断 stale，并保留 7 天软提醒阈值。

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
4. 再把本文件中的状态更新为 `adopted`，或改成下一阶段候选。
