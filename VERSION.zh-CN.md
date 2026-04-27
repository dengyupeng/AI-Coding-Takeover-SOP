# 版本记录

本文档记录 `AI-Coding-Takeover-SOP` 的版本信息。

详细变更看 `CHANGELOG.zh-CN.md` 或 `CHANGELOG.md`；版本级发布记录看本文档。

## 当前版本

```text
0.21.1
```

状态：中文文档编码清洗补丁版

发布日期：2026-04-28

## 版本规则

采用语义化版本：

```text
MAJOR.MINOR.PATCH
```

- `MAJOR`：目录结构、初始化流程、必需文件、项目接入行为发生不兼容变化
- `MINOR`：新增可复用能力、模板、脚本、Skill 分类或重要工作流
- `PATCH`：修复、措辞优化、文档清洗、小模板调整、错别字修复

## 发布记录

### 0.21.1 - 2026-04-28

中文文档编码清洗补丁版。

包含：

- 重写并清洗中文入口文档：`README.zh-CN.md`、`QUICK_START.zh-CN.md`、`QUICK_REFERENCE.zh-CN.md`
- 重写并清洗中文索引与版本链：`SKILLS_USAGE.zh-CN.md`、`FILES.zh-CN.md`、`VERSION.zh-CN.md`、`CHANGELOG.zh-CN.md`
- 同步更新英文版本记录、变更记录、包清单与哈希

### 0.21.0 - 2026-04-28

第一个栈专项接管 Skill 版本。

包含：

- 新增 `skills/laravel-filament-takeover`
- 清理高频英文入口文档中的可见编码噪音
- 更新 Skill 索引、演进文档、manifest 和哈希

### 0.20.1 - 2026-04-27

质量加固补丁版。

包含：

- 修复集成 QA 路径分离
- 增加英文 `QUICK_REFERENCE.md` 和 `SKILLS_USAGE.md`
- 降低 Bash 缺失和中英结构差异带来的误报
- 加固 `refresh-takeover-pack` 敏感内容扫描

## 下一个版本候选

潜在 `0.22.0` 改进：

- 增加下一个栈专项 Skill，例如 Next.js、Vue 或 Supabase
- 给 readiness 检查接入更严格的 `tasks.schema.json` 验证
- 继续清洗剩余中文历史文档中的旧编码残留
