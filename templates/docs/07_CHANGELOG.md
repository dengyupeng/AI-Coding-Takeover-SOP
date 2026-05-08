# Changelog

版本号遵循语义化版本规范（`MAJOR.MINOR.PATCH`）。每个版本区块由 AI 在任务完成时自动维护，人工可随时补充。

---

## [Unreleased]

> 已完成但尚未发版的变更暂存于此，发版时移入对应版本区块。

---

## [0.1.0] - YYYY-MM-DD

### 新增

- 初始化项目文档体系（`docs/00_AI_WORKBOOK.md`、`docs/01-10`）。
- 建立 AI 接管入口（`AGENTS.md`、`HANDOFF.md`、`WORK_REPORT.md`）。

### 变更

- （无）

### 修复

- （无）

### 破坏性变更

- （无）

---

<!-- 版本区块格式说明（AI 维护规则）

每次任务完成后，AI 必须：
1. 判断本次变更属于 PATCH / MINOR / MAJOR。
2. 在文件顶部新增对应版本区块（或追加到 [Unreleased]）。
3. 在对应分类下用一句话描述变更，面向用户，不写实现细节。
4. 同步更新 docs/06_PROGRESS.md 的 Current version 字段。
5. 如项目有 package.json / pyproject.toml / Cargo.toml / VERSION，同步更新版本号。

分类规则：
- 新增：新功能、新接口、新配置项。
- 变更：已有功能的行为变化（非破坏性）。
- 修复：Bug 修复。
- 破坏性变更：不向后兼容的接口或行为变化（触发 MAJOR 升级）。
- 内部：重构、测试、文档、CI，不影响用户可见行为（可省略此分类）。

-->
