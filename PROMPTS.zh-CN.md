# 常用提示词

这里是 `AI-Coding-Takeover-SOP` 的**中文权威提示词库**。所有 `QUICK_REFERENCE.zh-CN.md`、`USAGE.zh-CN.md`、`PLAYBOOK.zh-CN.md` 和 `PLAYBOOK.md` 中的提示词均以本文件为准。更新提示词时**先改这里**，再同步到其他文件。

## 使用规则

- 不依赖对话记忆，要求 AI 从文件和 Git 恢复上下文。
- 不让 AI 在接管摘要前修改业务代码。
- 不把密钥、私有 URL、客户数据或生产凭据写进提示词。
- 日常开发优先读取项目根目录的 `AGENTS.md`、`docs/00_AI_WORKBOOK.md`、`HANDOFF.md`、`WORK_REPORT.md`。
- 只有初始化、恢复、维护 SOP 包或调用专项 skill 时，才按需读取 `AI-Coding-Takeover-SOP/` 内相关文档。

## 提示词选择表

| 场景 | 使用哪个提示词 |
| --- | --- |
| 新项目或刚初始化 | 新项目接管 |
| 有产品/设计文档，要自动生成计划和任务 | 源文档分析 |
| 已有项目、中途接手 | 旧项目接管 |
| 普通开发会话 | 日常任务启动 |
| 模型失忆、session 断开、工具切换 | Session / 模型恢复 |
| 让 AI 连续多轮工作 | 长时间运行 |
| 当前任务做完 | 任务完成收尾 |
| 准备结束当前会话 | 结束会话交接 |
| 模型/工具切换前 | 模型切换交接 |
| 初始化、Git、依赖、测试、浏览器失败 | 失败处理 |
| Git 状态异常 | Git 状态异常 |
| 依赖安装失败 | 依赖安装失败 |
| 测试或构建失败 | 测试或构建失败 |
| 需要浏览器验证 | 浏览器验证 |
| 需要账号、密钥、权限或人工判断 | 人工介入请求 |
| Bug 修复 | Bug 修复流程 |
| 上线前检查 | 上线前检查 |
| 开发中途需求变更 | 需求变更处理 |
| SOP 包已在项目根目录 | SOP 包在项目根目录 |
| 实际项目暴露可复用经验 | SOP 自我进化 |
| 不知道该用哪个场景 | 万能默认提示词 |

## 新项目接管

```text
请读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。先不要修改业务代码。
请检查 HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md、
git status 和最近 5 条 commit。
然后输出项目接管摘要：项目类型、技术栈、当前阶段、未提交改动、风险、阻塞和最安全的下一步任务。
```

## 源文档分析

```text
这是一个新项目，产品/设计文档已放在 docs/source/ 中。
请先读取 AGENTS.md 和 docs/00_AI_WORKBOOK.md。不要修改业务代码。
然后读取 docs/source/ 中的所有文件。
如果项目中存在 AI-Coding-Takeover-SOP/skills/spec-plan-from-source-docs/SKILL.md，请读取并按照其流程执行。
如果不存在，请按以下流程操作：
1. 分析所有源文档，生成 docs/source/ANALYSIS_SUMMARY.md。
2. 根据分析结果填写 SPEC.md 草稿，信息不足处标记 [NEEDS CLARIFICATION]。
3. 展示 SPEC 草稿、假设列表和开放问题，等待我确认。
4. 确认后，拆分为 PLAN.md 草稿（小任务、可验证、单 session 可完成）。
5. 展示 PLAN 草稿，等待我确认。
6. 确认后，生成 tasks.json，填充 docs/01-03，更新 HANDOFF.md 和 WORK_REPORT.md，提交。
每一步都需要等待我确认后再进入下一步。
```

## 旧项目接管

```text
你正在接手一个已有项目。不要直接改代码。
请先读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，并查看 git status 和最近 5 条 commit。
然后汇报项目类型、技术栈、当前阶段、未提交改动、已知风险、阻塞和最安全的下一步。
```

## 日常任务启动

```text
请读取 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json（如果存在）、docs/06_PROGRESS.md 和 docs/08_TECH_NOTES.md。
选择一个最小、低风险、可验证的任务。
开始前请说明：目标、涉及文件、不涉及范围、验证方式、回滚方式。
未经确认不要扩大范围。
```

## Session / 模型恢复

```text
你正在恢复一个中断的 AI 编码会话。不要凭记忆继续。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
progress.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，
然后检查 git status 和最近 5 条 commit。
请总结当前状态、未提交改动、最近验证结果、风险和下一步建议。
```

## 长时间运行

```text
请读取 AGENTS.md、HANDOFF.md、tasks.json、progress.md 和 docs/06_PROGRESS.md。
领取下一个 pending 且未阻塞的任务。
只实现这个任务，完成验证，更新记录，提交 commit，并汇报 commit hash。
```

## 任务完成收尾

```text
请收尾当前任务。
运行相关验证，更新 HANDOFF.md、WORK_REPORT.md、必要的 docs 文档、tasks.json/progress.md（如果使用）。
然后查看 git status 和 git diff --stat，提交 commit。
最后汇报改动范围、验证结果、commit hash、未验证项和下一步建议。
```

## 结束会话交接

```text
在结束本次会话前，请更新 HANDOFF.md 和 WORK_REPORT.md。
如果使用长时间运行模式，也更新 progress.md 和 tasks.json。
请记录当前分支、最近 commit、验证结果、进行中的工作、阻塞、风险和下一步建议。
检查 git status，并说明是否有未提交改动。
不要给下一个模型留下模糊状态。
```

## 模型切换交接

```text
请准备模型切换交接。
更新 HANDOFF.md、WORK_REPORT.md、progress.md（如果存在）。
记录当前任务、最近验证、未提交改动、阻塞、风险和下一步建议。
检查 git status，并说明是否已经提交 commit。
然后运行 refresh-takeover-pack 刷新接管包，生成最新接管摘要供下一个模型读取。
```

## 失败处理

```text
当前任务遇到失败。请不要绕过失败，也不要把任务标记为完成。
请按以下顺序处理：
1. 记录失败命令、错误日志、截图或现象。
2. 判断问题属于初始化、Git、依赖、测试、构建、运行时、第三方服务、权限或需求不清。
3. 给出最小修复方案和不会做的范围。
4. 如果能安全修复，先做最小修复并复测。
5. 如果不能安全修复，停止操作，更新 HANDOFF.md、WORK_REPORT.md 和必要的 docs/08_TECH_NOTES.md。
最后汇报：失败原因、已尝试操作、当前状态、需要人工提供的信息、下一步建议。
```

## Git 状态异常

```text
Git 状态异常。请不要执行 reset、clean、force push 或覆盖未提交改动。
请检查 git status、当前分支、最近 5 条 commit、user.name、user.email。
然后说明：是否能安全提交、需要用户确认什么、最小可恢复下一步是什么。
```

## 依赖安装失败

```text
依赖安装失败。请先识别项目包管理器、lockfile、运行时版本和失败命令。
不要删除 lockfile，不要随意升级大版本依赖。
请给出最小修复方案；如果需要网络、代理、系统库或私有 registry 权限，请暂停并说明人工需要做什么。
```

## 测试或构建失败

```text
测试或构建失败。请不要删除测试、降低断言或跳过失败项。
请定位失败是否由本次改动引入，做最小修复，并重跑同一验证命令。
如果无法修复，请更新 HANDOFF.md、WORK_REPORT.md、docs/08_TECH_NOTES.md，并把任务标记为 blocked。
```

## 浏览器验证

```text
请进行浏览器验证。
启动项目后，在浏览器执行真实用户路径。
检查页面显示、交互、控制台错误、网络请求和关键状态。
如果失败，请记录 URL、操作步骤、截图/现象、控制台错误和网络请求。
请区分问题属于前端、后端、数据库、第三方 API 还是环境变量。
只做最小修复，修复后用同一路径复测，并把验证证据写入 WORK_REPORT.md。
```

## Bug 修复流程

```text
请按 bug 修复流程处理。先复现问题，不要直接猜。
请说明复现步骤、错误现象、初步定位、最小修复方案、验证方式。
修复后补充回归验证，并更新 HANDOFF.md、WORK_REPORT.md 和必要的技术记录。
流程：Reproduce（复现）-> Localize（定位）-> Minimize（最小修复）-> Verify（验证）-> Guard（防回归）-> Record（记录）-> Commit（提交）。
```

## 上线前检查

```text
请执行上线前检查。
读取 AGENTS.md、docs/09_DEPLOY_GUIDE.md、docs/10_GIT_WORKFLOW.md、HANDOFF.md、WORK_REPORT.md。
检查测试、构建、环境变量、数据库迁移、回滚方案、已知风险。
输出 GO / NO-GO 结论和阻塞项。
```

必须检查项：

- 测试结果。
- 构建结果。
- 环境变量。
- 数据库迁移。
- 回滚方案。
- 监控或冒烟检查。
- 未解决风险。

## 需求变更处理

```text
需求发生了变更。请不要直接开始改代码，也不要丢弃已有成果。
请按以下流程处理：
1. 理解变更：复述你理解的新旧需求差异。
2. 影响评估：列出哪些已完成任务/文件受影响、哪些部分可复用、哪些需要回滚。
   - 如果涉及核心逻辑、API、数据模型或超过 3 个文件，请参考 AI-Coding-Takeover-SOP/specification/CHANGE_IMPACT_ANALYSIS.md 执行变更影响分析。
3. 差异展示：更新受影响的 SPEC.md 或 PLAN.md 草稿，标出变更部分。
4. 等待确认：展示影响评估和文档草稿，等待我确认后再执行。
5. 执行变更：
   - 先回滚或废弃明确被取代的代码（记录原因）。
   - 保留可复用部分。
   - 按小任务逐步实现新需求。
6. 更新记录：更新 tasks.json、HANDOFF.md、WORK_REPORT.md、docs/06_PROGRESS.md 和 docs/07_CHANGELOG.md。
禁止：不评估影响直接改代码、丢弃已有成果不说明原因、混入无关修改。
```

## SOP 包在项目根目录

```text
当前项目根目录已经包含 AI-Coding-Takeover-SOP。
请先阅读 AI-Coding-Takeover-SOP/USAGE.zh-CN.md 和 AI-Coding-Takeover-SOP/README.md。
不要修改业务代码。
请检查当前项目是否已经存在 AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json、progress.md 和 docs/00-10 文档。
然后告诉我缺少哪些接管文件，并给出初始化计划。
```

如果缺文件：

```text
请根据 AI-Coding-Takeover-SOP/templates/ 中的模板，为当前项目补齐 AI 接管文件：
AGENTS.md、HANDOFF.md、WORK_REPORT.md、tasks.json、progress.md，以及 docs/00-10 文档。
不要覆盖已有文件；如果已有文件，请先说明差异并询问是否合并。
完成后检查 git status，并汇报创建了哪些文件。
```

## 人工介入请求

```text
当前任务需要人工介入。请停止高风险操作，并输出：

人工介入请求：
- 阻塞事项：
- 当前状态：
- 已尝试：
- 不能继续的原因：
- 需要人类提供：
- 风险：
- 人类完成后 AI 的下一步：

同时更新 HANDOFF.md、WORK_REPORT.md、progress.md（如果使用）、
tasks.json（如果使用，把当前任务标为 blocked）和必要的 docs/08_TECH_NOTES.md。
```

## SOP 自我进化

```text
请复盘这次项目接管过程，提取可复用的 AI 接管经验。
不要复制项目专属细节、客户信息、密钥、私有 URL 或生产凭据。
如果经验具有通用价值，请提出对 AI-Coding-Takeover-SOP 的最小更新：
规范规则、模板、脚本、提示词或新 skill。
更新后请同步 CHANGELOG、VERSION、PACKAGE_MANIFEST 和 PACKAGE_HASHES，并运行包完整性检查。
```

## 万能默认提示词

当不知道该用哪个场景时，用这个：

```text
请先进入 AI Coding Takeover 模式。
不要直接改代码。
请读取 AGENTS.md、docs/00_AI_WORKBOOK.md（如果存在）、HANDOFF.md（如果存在）、
WORK_REPORT.md（如果存在）、docs/06_PROGRESS.md、docs/08_TECH_NOTES.md，
并检查 git status 和最近 5 条 commit。
然后告诉我：当前阶段、风险、阻塞、未提交改动、最安全的下一步任务。
```
