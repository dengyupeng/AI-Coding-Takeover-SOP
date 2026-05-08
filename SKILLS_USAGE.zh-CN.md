# Skills 使用手册

这份文档是 `AI-Coding-Takeover-SOP` 中所有 Skills 的统一使用说明，适合 AI 编码助手和用户本人快速判断“什么时候该加载哪个 Skill”。

## 什么是 Skill

Skill 是一段 **可复用的工作流规范**，以 `skills/<name>/SKILL.md` 的形式存放。

- Skill 描述“怎么做”，不是“做什么业务功能”
- Skill 应保持项目无关
- AI 遇到匹配场景时应优先加载对应 Skill
- 用户也可以显式要求 AI 读取某个 Skill

## 如何触发 Skill

### 方式一：AI 自动加载

项目 `AGENTS.md` 会要求 AI 在存在 `skills/` 目录时检查相关 Skill。每个 Skill 的 frontmatter `description` 和 `When To Use` 决定触发边界。

例如：用户说“帮我审查这个登录流程的权限风险”，AI 应加载 `skills/security-hardening/SKILL.md`。

### 方式二：用户显式指定

```text
请读取 skills/frontend-ui-quality/SKILL.md，然后按它的流程审查这个页面。
```

这种直接读文件的方式跨平台兼容，不依赖某个产品专有的 `use_skill` 指令。

## Skill 列表

当前 Skills：

| # | Skill | 一句话用途 |
| --- | --- | --- |
| 1 | `autonomous-coding-loop` | 长时间、多 session 的任务执行闭环 |
| 2 | `memory-augmented-coding` | 保留跨 session 决策和上下文状态 |
| 3 | `frontend-ui-quality` | 生产级 UI 生成与审查 |
| 4 | `debugging-error-recovery` | 系统化复现、定位和修复故障 |
| 5 | `security-hardening` | 安全审查与加固 |
| 6 | `git-versioning-discipline` | Git 提交纪律与可追溯性 |
| 7 | `documentation-and-decision-records` | 决策记录与文档更新 |
| 8 | `spec-plan-from-source-docs` | 从源文档生成 SPEC / PLAN / tasks |
| 9 | `database-migration` | 数据库迁移安全流程 |
| 10 | `api-version-management` | API 版本演进与弃用管理 |
| 11 | `laravel-filament-takeover` | Laravel + Filament 项目接管 |
| 12 | `command-allowlist-safety` | Shell 命令白名单安全设计 |
| 13 | `browser-runtime-verification` | 浏览器运行时验证 |
| 14 | `skill-quality-evaluator` | 评估和优化 Skill 本身的质量 |

## 各 Skill 的典型触发场景

### 1. autonomous-coding-loop

适合：

- “长时间运行”
- “多 session 连续干活”
- 项目里已经有 `tasks.json`

不适合：

- 一次性小修复
- 纯探索性分析

### 2. memory-augmented-coding

适合：

- 需要长期保留设计决策
- 需要更结构化的 handoff
- `docs/08_TECH_NOTES.md` 决策积累较多

不适合：

- 简单 Markdown 记录就够用的项目

### 3. frontend-ui-quality

适合：

- 页面、组件、仪表盘、表单
- 响应式布局、加载态、错误态、空态
- 视觉审查与交互打磨

不适合：

- 纯后端或 CLI 工作

### 4. debugging-error-recovery

适合：

- 测试失败
- 构建失败
- 运行时报错
- 明确的 bug / regression

不适合：

- 没有实际故障，只是在做高层规划

### 5. security-hardening

适合：

- 登录、权限、角色
- Token、Secret、Webhook、上传
- 支付、依赖升级、生产配置

不适合：

- 纯视觉样式调整

### 6. git-versioning-discipline

适合：

- 提交前
- 收尾前
- 工作树很脏时

不适合：

- 用户明确要求只读分析

### 7. documentation-and-decision-records

适合：

- 架构决策
- API 合约变化
- 部署、安全、数据模型变化
- 后续 AI 容易遗忘的背景信息

不适合：

- 实现本身已经足够清楚的小改动

### 8. spec-plan-from-source-docs

适合：

- 从 PRD、产品文档、设计文档开始做项目
- 需要先产出 SPEC、PLAN，再生成 `tasks.json`

不适合：

- 项目已经有稳定的 SPEC / PLAN

### 9. database-migration

适合：

- 建表、改列、加索引
- 数据回填
- 回滚计划

不适合：

- 只读查询
- 没有 schema 变化的 ORM 调整

### 10. api-version-management

适合：

- API breaking / non-breaking change
- 版本升级
- 弃用策略

不适合：

- 不暴露给外部的内部 helper

### 11. laravel-filament-takeover

适合：

- `composer.json` 明确是 Laravel
- 存在 `app/Filament/`
- 任务涉及 Eloquent、Policy、Job、Migration、Sanctum、Admin CRUD

不适合：

- 普通 PHP 项目
- 纯前端仓库

### 12. command-allowlist-safety

适合：

- 设计自动化 agent 的命令白名单
- 需要参数级命令安全校验

不适合：

- 没有命令执行需求的纯文档工作

### 13. browser-runtime-verification

适合：

- 浏览器行为验证
- 登录流程、表单提交、移动端表现
- 只有真实渲染后才能发现的问题

不适合：

- 纯后端变更且验收标准不依赖浏览器

### 14. skill-quality-evaluator

适合：

- 审查某个 `SKILL.md`
- 给 Skill 打分
- 优化新建 Skill 的结构质量

不适合：

- 一次性普通 prompt

## 快速触发关键词对照

| 关键词 | 推荐 Skill |
| --- | --- |
| 长时间运行 / 多 session | `autonomous-coding-loop` |
| 记住决策 / 跨 session 记忆 | `memory-augmented-coding` |
| 页面 / 组件 / UI 审查 | `frontend-ui-quality` |
| bug / 报错 / 回归 | `debugging-error-recovery` |
| 权限 / Token / Secret / 支付 | `security-hardening` |
| Git / commit / 收尾 | `git-versioning-discipline` |
| 架构决策 / 技术记录 | `documentation-and-decision-records` |
| 源文档生成计划 | `spec-plan-from-source-docs` |
| 迁移 / schema / backfill | `database-migration` |
| API 版本 / 弃用 | `api-version-management` |
| Laravel / Filament / Sanctum | `laravel-filament-takeover` |
| 命令白名单 / sandbox | `command-allowlist-safety` |
| 浏览器验证 / 截图 / runtime | `browser-runtime-verification` |
| Skill 打分 / Skill 评审 | `skill-quality-evaluator` |

## Skill 维护规则

新增 Skill 时至少同步更新：

- `skills/README.md`
- `SKILLS_USAGE.md`
- `SKILLS_USAGE.zh-CN.md`
- `FILES.md`
- `FILES.zh-CN.md`
- `PACKAGE_MANIFEST.json`
- `PACKAGE_HASHES.json`

新增 Skill 前先问两个问题：

1. 这个流程是否跨项目重复出现？
2. 这个流程是否能写成项目无关的步骤，而不是业务细节？

如果答案是否定的，就不要做成 Skill，写进项目文档或现有规范更合适。
