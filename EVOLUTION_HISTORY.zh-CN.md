# SOP 进化历史

这份文档记录 `AI-Coding-Takeover-SOP` 的关键演进过程、取舍原因和沉淀下来的工程判断。

它不同于 `CHANGELOG.zh-CN.md`：

- `CHANGELOG.zh-CN.md` 记录“改了什么”。
- `VERSION.zh-CN.md` 记录“每个版本发布了什么能力”。
- 本文件记录“为什么这样演进、哪些方案被采用、哪些方案被舍弃、以后怎么继续进化”。

## 为什么要记录进化历史

有用。

AI 接管编码 SOP 本身会持续变化。只看最终文件，后来的 AI 或人可能不知道某条规则为什么存在，也不知道哪些方案已经讨论过但被舍弃。记录进化历史可以避免重复争论、重复造轮子，也能帮助新模型在 session 失忆后理解包的设计意图。

## 当前演进主线

### 0.1.0：形成可复用包形态

最初目标是把零散规范整理成一个可复制进项目根目录的 AI 编码接管包。

形成的核心结构：

- `README` / `USAGE` / `PLAYBOOK`：入口、用法、场景化流程。
- `specification/`：工程规则、Git、长时间运行、连续性恢复、安全、审查。
- `templates/`：复制到目标项目的 `AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`、`tasks.json`、`docs/`。
- `scripts/init-agent-project.ps1`：初始化目标项目。
- `skills/`：未来沉淀可复用 skill。

关键判断：

- 不依赖对话记忆，状态必须落到文件。
- 每个任务小步执行、验证、记录、提交。
- SOP 包必须项目无关，不能写入业务私有信息。

### 0.2.0：安全、权限、验收增强

外部反馈指出缺少权限边界、安全检查、验收标准、人工介入和环境隔离。判断后认为这些建议有效。

采用：

- 新增 `PERMISSIONS_AND_SAFETY.md`。
- 增强 `AGENTS.md`、`00_AI_WORKBOOK.md`、`tasks.json`、`WORK_REPORT.md`。
- 给任务增加权限等级、运行环境、人工介入、验证证据、提交要求。

舍弃：

- 没有把安全规则散落到多个文件里。

原因：

- 长时间 AI 自动开发最大的风险不是不会写代码，而是越权、跳过验证、忘记交接、误碰生产或密钥。

### 0.2.1：统一安全权威入口

再次收到建议新增 `SECURITY_BOUNDS.md`。判断后没有照搬。

采用：

- 把 `PERMISSIONS_AND_SAFETY.md` 明确为唯一安全权威入口。
- 在工程、Git、长运行、审查规范里引用它。
- 增加接管前 preflight 检查。

舍弃：

- 没有新增重复的 `SECURITY_BOUNDS.md`。

原因：

- 双安全文档会制造冲突。AI 换模型或 session 失忆后，多个相似权威入口会增加执行歧义。

### 0.3.0：项目接管健康检查

为了解决“项目复制了 SOP 后到底能不能接管”的问题，新增只读检查脚本。

新增：

- `scripts/test-takeover-readiness.ps1`

它检查：

- 必需文件是否存在。
- `AGENTS.md` / `00_AI_WORKBOOK.md` 是否包含关键入口和安全规则。
- `tasks.json` 是否有必要字段。
- Git 状态是否可接管。
- 是否存在敏感文件风险。

关键判断：

- 真实项目接管前应该先检查，而不是直接让 AI 改代码。

### 0.4.0：初始化预演

为了降低旧项目接管风险，给初始化脚本增加 `-DryRun`。

采用：

- 初始化前可预览会创建哪些目录、文件、Git 操作。
- `-DryRun` 不写入任何文件，不初始化 Git，不修改 Git 配置。

原因：

- 接手旧项目时，直接写入模板文件可能覆盖项目已有约定。先预演更安全。

### 0.5.0：跨平台支持和机器可读 manifest

用户询问是否支持 Linux。判断后补齐 Bash 脚本，并新增 manifest。

新增：

- `PACKAGE_MANIFEST.json`
- `init-agent-project.sh`
- `test-takeover-readiness.sh`
- `test-package-integrity.ps1`
- `test-package-integrity.sh`

关键判断：

- Windows 用 PowerShell。
- Linux/macOS 不应该依赖 PowerShell，应该有 Bash 原生入口。
- 包自身也需要完整性检查，否则复制、备份、进化后容易缺文件。

### 0.6.0：包哈希校验

为了进一步防止包被复制坏、漏改、文件和清单不一致，新增 SHA256 哈希清单。

新增：

- `PACKAGE_HASHES.json`
- `update-package-hashes.ps1`
- `update-package-hashes.sh`

增强：

- `test-package-integrity` 会校验哈希。
- `SOP_AGENTS` 增加维护要求：修改包后更新 manifest、重算 hashes、跑完整性检查。

关键判断：

- 哈希不应该手工维护，必须由脚本生成。
- `PACKAGE_HASHES.json` 自身不参与哈希，避免自引用问题。

### 0.7.0：沉淀第一批本地 skills

从 `agent-skills-main` 中选择高频、跨项目价值最高的方向，本地化为自己的 skills。

新增 skills：

- `browser-runtime-verification`
- `debugging-error-recovery`
- `security-hardening`
- `git-versioning-discipline`
- `documentation-and-decision-records`
- `frontend-ui-quality`

关键判断：

- 不直接复制外部仓库全部 skill。
- 只沉淀最常用、最能支撑 AI 接管项目闭环的工作流。
- 本地 skill 要服务 `AI-Coding-Takeover-SOP` 的文件体系：`AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`、`tasks.json`、`docs/`。

### 0.7.1：降低使用入口成本，补齐失败处理

使用过程中发现 `USAGE.zh-CN.md` 已经比较完整，但首次使用者需要更短的复制入口；同时 Playbook 对失败场景的处理还不够集中。

新增：

- `QUICK_REFERENCE.zh-CN.md` 一页速查。
- `USAGE.zh-CN.md` 五类高频提示词索引。
- `PLAYBOOK.zh-CN.md` 失败场景处理。

关键判断：

- 长文档负责完整性，速查文件负责启动效率。
- 失败不是异常路径，而是 AI 接管项目的常态路径，必须有固定处理方式。
- 遇到初始化、Git、依赖、测试、浏览器验证和人工介入问题时，AI 应该暂停、记录、交接，而不是硬做或假装完成。

### 0.7.2：统一提示词库

0.7.1 增加了一页速查、使用手册高频入口和 Playbook 失败处理后，`PROMPTS.zh-CN.md` 反而落后，提示词出现多处来源。

采用：

- 将 `PROMPTS.zh-CN.md` 扩展为中文统一提示词库。
- 与 `QUICK_REFERENCE.zh-CN.md` 和 `USAGE.zh-CN.md` 的五类高频入口保持一致。
- 补齐任务收尾、失败处理、Git 异常、依赖失败、测试 / 构建失败、浏览器验证、人工介入、SOP 自我进化等提示词。
- 轻量同步英文 `PROMPTS.md`，避免中英文提示词结构长期分叉。

关键判断：

- `QUICK_REFERENCE.zh-CN.md` 负责最快复制。
- `PROMPTS.zh-CN.md` 负责完整提示词库。
- `PLAYBOOK.zh-CN.md` 负责场景流程和失败路径。
- 三者应互相引用，但不能各自演化成三套互相冲突的提示词。

### 0.7.3 / 0.8.0 / 0.8.1：把 long-running harness 和命令安全做实

学习 `claude-quickstarts-main` 后，判断最有价值的不是它的 Claude 示例应用，而是两个工程模式：

1. 长时间运行 agent 需要更强的 harness。
2. 命令 allowlist 不能只写一句规则，必须有模板和测试思路。

采用：

- 在 `LONG_RUNNING_AGENT.md` 中加入回归哨兵、任务事实源规则、initializer / coding-agent 分工。
- 新增 `skills/autonomous-coding-loop`。
- 新增 `specification/COMMAND_ALLOWLIST_TEMPLATE.md`。
- 新增 `skills/command-allowlist-safety`。

关键判断：

- 长运行 agent 每轮做新任务前，必须先验证 1-2 个已通过核心路径。
- 任务清单是跨 session 的事实源，不能随意删除或降低验收。
- 允许命令名不等于允许所有参数；`chmod`、进程终止、初始化脚本、Git 高风险子命令等都要做参数级校验。
- allowlist 必须配测试，否则容易被命令链或注入绕过。

### 0.9.0：补上多项目工作区这一层

随着真实工作区出现“一个 `Code/` 目录下同时挂多个项目”的情况，单纯的项目级接管已经不够。

典型问题：

- 工作区根目录不是 Git 仓库，却被误当成项目根目录。
- `toedit-ai` 和 `yiwensanzhiapi` 这种前后端分仓项目，经常被 AI 当成两个完全无关的仓库。
- 跨仓任务只记在前端或后端某一个仓库里，导致另一边上下文丢失。

采用：

- 新增 `MULTI_PROJECT_WORKSPACE.md`。
- 新增 `WORKSPACE_PROJECT_MAP_TEMPLATE.md`。
- 新增 `SYSTEM_RELATION_TEMPLATE.md`。
- 正式定义工作区层 / 项目层 / 系统层三层模型。

关键判断：

- 工作区层负责导航，不负责代替项目仓库做 Git 提交。
- 项目层仍然是实际开发、验证、记录和 commit 的主战场。
- 系统层负责描述“多个仓库组成同一业务系统”的契约和联调关系。
- 前后端分仓项目不应该强行合并上下文，也不应该完全彼此隔离；中间必须有一层系统关系文档。

### 0.9.1：把交接从“一个文件”升级成“一个模式库”

随着工作区层、多项目层、长运行层逐渐完善，单一 `HANDOFF.md` 已经不足以覆盖所有交接场景。

典型缺口：

- QA 打回时，问题描述不够结构化，容易漏证据、漏影响范围。
- 连续失败时，没有统一升级格式，容易继续死磕。
- 阶段门禁和事故响应缺少标准化交接文本。

采用：

- 新增 `HANDOFF_PATTERNS.md`。
- 把交接拆成：标准任务交接、QA 通过 / 打回、升级、阶段门禁、Sprint 交接、事故交接。
- 明确 `HANDOFF.md` 仍然是总状态入口，不承担所有事件型明细。

关键判断：

- 总状态和事件记录必须分层，否则 `HANDOFF.md` 会膨胀成无法恢复的流水账。
- 多 agent / 多模型协作时，交接的核心不是“写很多”，而是字段固定、证据充分、下一步明确。
- “同一问题 3 次失败后升级”要写成规则，不应只停留在口头经验。

### 0.9.2 / 0.9.3：吸收记忆系统的方法论，而不是绑定记忆系统本身

从 `claude-mem` 学到的真正有价值部分，不是它的 worker、数据库或 viewer，而是两条方法论：

1. 上下文检索应该分层，不要一上来灌满。
2. 长期记忆必须有隐私边界，不是什么都能记。

同时，从 `awesome-devbuddy` 的组织方式中确认：后续需要沉淀自己的子代理时，应该先有一个轻量模板，而不是直接扩成大角色库。

采用：

- 新增 `CONTEXT_RETRIEVAL.md`。
- 新增 `SUBAGENT_TEMPLATE.md`。
- 在 `AGENT_CONTINUITY.md`、`PROJECT_DOCS_SYSTEM.md`、`PERMISSIONS_AND_SAFETY.md` 中补强对应规则。

关键判断：

- SOP 可以吸收“持久记忆方法论”，但不能变成某个记忆插件的使用手册。
- 项目接管系统最怕的不是读少，而是无边界乱读、乱记、乱落盘。
- 子代理模板要先强调窄职责和证据驱动，避免未来演化成一堆难维护的人设文件。

### 0.10.0：把未来候选和工作区初始化边界单独落盘

随着多项目工作区真实使用增多，出现了两个反复问题：

1. 工作区级 `docs/WORKSPACE_PROJECT_MAP.md`、`docs/systems/*.md` 到底是不是引入 SOP 时自动创建。
2. 一些“未来高级能力”该不该直接塞进主规范。

采用：

- 新增 `EVOLUTION_BACKLOG.zh-CN.md`，单独记录未来能力候选。
- 新增 `specification/WORKSPACE_INITIALIZATION.md`，专门定义工作区层初始化边界。
- 明确未来如果新增工作区初始化脚本，应是独立能力，而不是继续堆进 `init-agent-project`。

关键判断：

- “先记录、后采纳”比“有想法就塞进主规范”更稳定。
- 工作区层是可选导航层，不等于项目层，不应默认生成项目级 `docs/00-10`。
- 单项目或无关联项目时，直接做项目级初始化即可，不必强行建工作区层。
- 工作区初始化和项目初始化必须分开，否则很容易让 AI 把工作区根目录误认成项目根目录。

### 0.11.0：把工作区初始化从规则落到脚本

在 `0.10.0` 把边界写清后，下一步就是把工作区初始化真正做成可执行能力。

采用：

- 新增 `templates/WORKSPACE_AGENTS.md`。
- 新增 `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md`。
- 新增 `scripts/init-agent-workspace.ps1` 和 `scripts/init-agent-workspace.sh`。
- 更新 `WORKSPACE_INITIALIZATION.md`，让规范与脚本默认行为一致。
- 顺手修正 Bash 包完整性检查脚本中的旧版本硬编码问题。

关键判断：

- 工作区初始化脚本应该默认最小化，只创建 `docs/WORKSPACE_PROJECT_MAP.md`。
- `AGENTS.md` 和 `docs/systems/` 不是每个工作区都需要，因此改为显式开关。
- `init-agent-project` 不应继续膨胀成“项目 + 工作区通吃”的脚本。
- 包完整性检查如果长期使用 Bash，也必须跟 manifest 对齐，否则将来每次发版都会悄悄失真。

### 0.12.0：把工作区配置和健康检查接上

在 `0.11.0` 有了工作区初始化脚本后，新的真实问题变成了：

- 工作区层到底该如何声明“我是单项目、多个独立项目，还是多仓系统”。
- 多仓库 Git 身份应该放在哪个统一入口里。
- 其他模型或编辑器接手时，如何不用重扫所有 Markdown，就先知道工作区边界和 repo 路由。

采用：

- 新增 `WORKSPACE_CONFIG.md`，正式定义 `workspace.config.json`。
- 让 `init-agent-workspace` 始终创建 `workspace.config.json`，并支持 `WorkspaceMode`。
- 新增 `test-workspace-readiness.ps1` 和 `.sh`，只读检查工作区模式、工作区文件、repo 路径、Git profiles、repo-local Git 身份、系统文档和误放的项目文档。
- 把 `workspace.config.json` 明确成后续接管器的机器事实源。

关键判断：

- 只靠 Markdown 很难稳定驱动工作区脚本、Git 账号映射和后续接管器。
- 工作区健康检查必须是只读检查，不能边检查边帮用户改子仓库。
- Git 仓库检测不能只看“是否在某个 work tree 里”，否则父仓库里的普通目录会被误判成独立仓库；仓库根路径必须比对到位。
- 先把工作区模式、repo 清单和 Git profile 收到一个机器事实源里，后面的生成式接管器才有稳定输入。

### 0.13.0：把“接管器”正式做成生成物

在 `0.12.0` 明确了 `workspace.config.json` 这个机器事实源后，“其他模型 / IDE 接手时不要重扫所有文档”的需求终于有了稳定输入。

采用：

- 新增 `TAKEOVER_PACK.md`，明确接管包是生成物，不是新的事实源。
- 新增 `generate-takeover-pack.ps1` 和 `.sh`。
- 统一输出 `TAKEOVER_BRIEF.md` 和 `TAKEOVER_MANIFEST.json`。
- 支持项目级、工作区级、`repo` 聚焦和 `system` 聚焦。
- 把读取顺序显式绑定到 `CONTEXT_RETRIEVAL.md`，避免又退回“什么都读一遍”的老问题。

关键判断：

- 真正要交给下一个模型的，不是另一份手写大文档，而是“最小摘要 + 增量读取顺序”。
- 接管包必须可丢弃、可重建，不能变成新的长期事实源。
- 风险信息应优先来自 `HANDOFF.md` 的 `Blockers / Risks`，而不是只靠脚本生成告警。
- 先把 PowerShell 路径做扎实，再通过同一规范对齐 Bash 路径，比一开始追求两端都复杂更稳。

### 0.14.0：把接管包刷新正式接到收尾和切换流程

在 `0.13.0` 有了稳定生成器之后，新的问题不是“能不能生成”，而是“什么时候刷新、刷新前要不要先验状态”。

采用：

- 新增 `refresh-takeover-pack.ps1` 和 `.sh`。
- 把刷新动作拆成独立包装器，而不是继续往 `generate-takeover-pack` 里堆触发逻辑。
- 刷新前先调用 `test-takeover-readiness` 或 `test-workspace-readiness`。
- 正式支持 `task_closeout`、`model_switch`、`workspace_check` 和 `manual` 四类触发值。
- 更新 README、使用手册、速查和 Playbook，把刷新脚本提升为推荐入口。

关键判断：

- “自动刷新”真正要固定下来的不是定时器，而是触发点和前置校验。
- 生成器和包装器要分层：一个只负责产物，一个负责挂到流程。
- readiness 没过时应该停止刷新，而不是继续生成一个看起来很新的旧状态摘要。
- 接管包刷新仍然不能越权成自动提交器；原始事实源和 Git 提交边界不变。

## 外部资料吸收情况

### `agent-skills-main`

已吸收：

- skill 的目录结构和触发思路。
- spec -> plan -> build -> test -> review -> ship 的工程流程。
- 安全、调试、浏览器测试、Git、文档、前端质量等高频 skill 思路。

未直接采用：

- 没有整体复制所有 skill。
- 没有保留外部仓库的工具/插件结构。

原因：

- 当前包的目标是“AI 编码接管 SOP”，不是通用 skill 仓库镜像。

### `claude-quickstarts-main`

已吸收：

- autonomous coding 的任务队列、进度日志、小步任务、验证、commit、长时间运行思路。
- browser/computer use 的隔离和安全边界。
- 工具调用、外部系统、人类介入的工程化流程。

未直接采用：

- 没有复制具体 Claude API demo、RAG demo、客服 agent、金融 agent 实现。

原因：

- 那些是示例应用，不是本 SOP 的核心。

## 被明确舍弃或避免的方向

- 不新增重复安全权威文件。
- 不把项目私有信息写入通用 SOP。
- 不把所有外部 skill 原样复制进来。
- 不让初始化脚本默认覆盖已有文件。
- 不让长时间运行依赖单次对话上下文。
- 不把生产操作设为默认能力。

## 后续进化原则

1. 真实项目中重复出现三次以上的问题，优先考虑沉淀成 skill。
2. 只把可复用原则写进 SOP，项目细节留在项目。
3. 每次包结构变化，同步更新：
   - `PACKAGE_MANIFEST.json`
   - `FILES.zh-CN.md`
   - `VERSION.md`
   - `VERSION.zh-CN.md`
   - `CHANGELOG.md`
   - `CHANGELOG.zh-CN.md`
   - `PACKAGE_HASHES.json`
4. 每次视为稳定版本前，运行：

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

5. 如果 Linux/macOS 环境可用，也运行：

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-package-integrity.sh --package-path ./AI-Coding-Takeover-SOP
```
