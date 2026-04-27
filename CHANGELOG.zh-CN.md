# 变更记录

## 2026-04-28 (0.21.1)

- 重写并清洗中文入口文档：`README.zh-CN.md`、`QUICK_START.zh-CN.md`、`QUICK_REFERENCE.zh-CN.md`
- 重写并清洗中文索引与版本链：`SKILLS_USAGE.zh-CN.md`、`FILES.zh-CN.md`、`VERSION.zh-CN.md`、`CHANGELOG.zh-CN.md`
- 同步更新英文 `CHANGELOG.md`、`VERSION.md`、`PACKAGE_MANIFEST.json` 和 `PACKAGE_HASHES.json`

## 2026-04-28 (0.21.0)

- 新增 `skills/laravel-filament-takeover`，作为第一个栈专项接管 Skill
- 清理高频英文入口文档中的可见编码噪音
- 更新 Skill 索引、演进文档、manifest 和哈希

## 2026-04-27 (0.20.1)

- 修复 `scripts/test-integration.ps1` 和 `.sh`，让包 QA 与目标项目 readiness 不再混用同一路径
- 修复集成测试 JSON 模式，确保输出可直接解析的纯 JSON
- 新增英文 `QUICK_REFERENCE.md` 和 `SKILLS_USAGE.md`
- 修复项目初始化时复制 `templates/.env.example`
- 加固 `scripts/refresh-takeover-pack.ps1` 的敏感内容扫描
- 降低 Bash 缺失与中英结构差异带来的 QA 误报

## 2026-04-26 (0.20.0)

- 新增 `memory-augmented-coding` Skill
- 更新 `documentation-and-decision-records`，支持 supersede-not-delete 决策历史
- 更新 `HANDOFF.md` 模板，加入结构化 frontmatter 和 session log

## 说明

- `CHANGELOG.zh-CN.md` 现在只保留干净、可维护的中文版本块记录
- 更细的历史演进背景请看 `VERSION.zh-CN.md`、`EVOLUTION_HISTORY.zh-CN.md` 和 Git 历史
