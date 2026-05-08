# 版本记录

本文记录 `AI-Coding-Takeover-SOP` 的版本信息。

详细变更请看 `CHANGELOG.zh-CN.md` 或 `CHANGELOG.md`。

## 当前版本

```text
0.26.5
```

状态：吸收外部 skill 中可复用的实现约束规则

发布日期：2026-05-08

## 版本规则

采用语义化版本：

```text
MAJOR.MINOR.PATCH
```

- `MAJOR`：目录结构、初始化流程、必需文件或集成行为发生不兼容变化
- `MINOR`：新增可复用能力、模板、脚本、Skill 类别或重要工作流
- `PATCH`：修复、文案优化、小模板调整、提示词优化、编码清理

## 发布记录

### 0.26.5 - 2026-05-08

吸收外部 skill 参考中的可复用实现约束。

- 在 `specification/ENGINEERING_RULES.md` 中补充最小充分实现规则。
- 在 `specification/ENGINEERING_RULES.md` 中补充反投机抽象和改动可追溯规则。
- 明确清理范围仅限当前改动产生的未使用代码和文件。

### 0.26.4 - 2026-04-30

中文变更记录和中文版本记录清理。

- 将 `CHANGELOG.zh-CN.md` 的近期版本记录改为中文。
- 将 `VERSION.zh-CN.md` 的当前状态和近期发布记录改为中文。
- 同步版本、清单和哈希。

### 0.26.3 - 2026-04-30

默认入口漂移清理。

- 修正顶层文档中残留的旧 bootstrap 说法和较长默认命令。
- 修正生成的 `TAKEOVER_SETUP.md`，让它记录较短的 `takeover.ps1` / `takeover.sh` 命令。
- 更新清单中的脚本示例，让 Windows 和 Bash 默认入口保持一致。

### 0.26.2 - 2026-04-30

Bash 短别名与 Windows 默认入口对齐。

- 为 Bash `start-takeover.sh` 增加短参数 `-P`、`-T`、`-D` 和 `-C`。
- 增加 Bash 场景别名 `existing`、`new` 和 `docs`。
- 在第一阅读和快速开始文档中补充 Windows / Bash 对照示例。

### 0.26.1 - 2026-04-30

短别名和中文入口文档清理。

- 为 PowerShell `start-takeover.ps1` 增加短参数 `-P`、`-T`、`-D`。
- 增加场景别名 `existing`、`new` 和 `docs`。
- 扩展 `FIRST_README.zh-CN.md` 的目录放置示例。

### 0.26.0 - 2026-04-30

第一阅读桥梁和 3 问向导发布。

- 新增 `FIRST_README.md` 和 `FIRST_README.zh-CN.md`。
- 将 `start-takeover` 作为默认可见入口。
- 将向导流程收敛为 3 个问题。
