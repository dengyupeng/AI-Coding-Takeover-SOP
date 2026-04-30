# 版本记录

本文记录 `AI-Coding-Takeover-SOP` 的版本信息。

详细变更请看 `CHANGELOG.zh-CN.md` 或 `CHANGELOG.md`。

## 当前版本

```text
0.26.3
```

状态：default entrypoint drift cleanup across docs and generated setup

发布日期：2026-04-30

## 版本规则

采用语义化版本：

```text
MAJOR.MINOR.PATCH
```

- `MAJOR`：目录结构、初始化流程、必需文件或集成行为发生不兼容变化
- `MINOR`：新增可复用能力、模板、脚本、Skill 类别或重要工作流
- `PATCH`：修复、文案优化、小模板调整、提示词优化、编码清理

## 发布记录

### 0.26.3 - 2026-04-30

Default entrypoint drift cleanup across docs and generated setup.

- Fixed top-level docs that still showed older bootstrap wording or longer default commands after `start-takeover` became the primary operator path.
- Fixed generated `TAKEOVER_SETUP.md` to record the short `takeover.ps1` / `takeover.sh` command instead of the longer internal bootstrap script path.
- Updated manifest script examples so Windows and Bash defaults now align with the current short-alias entry flow.

### 0.26.2 - 2026-04-30

Aligned Bash short aliases with the Windows default entrypoint.

- Added Bash `start-takeover.sh` short flags `-P`, `-T`, `-D`, and `-C`.
- Added Bash preset aliases `existing`, `new`, and `docs` so the default Bash and PowerShell takeover commands now match semantically.
- Updated first-read and quick-start docs to show Bash and PowerShell one-command takeover examples side by side.

### 0.26.1 - 2026-04-30

Short preset aliases and clarified Chinese operator docs.

- Added short `start-takeover.ps1` aliases: `-P`, `-T`, `-D` plus preset values `existing`, `new`, and `docs`.
- Repositioned Chinese entry manuals so `FIRST_README.zh-CN.md` stays the default operator bridge and longer split commands are documented as advanced-only usage.
- Expanded `FIRST_README.zh-CN.md` with concrete directory-layout examples for single-project, project-local, multi-project, source-doc, and mixed-workspace scenarios.

### 0.26.0 - 2026-04-30

First-read bridge guide and 3-question wizard release.

- Added `FIRST_README.md` and `FIRST_README.zh-CN.md`.
- Made `start-takeover` the default visible operator path.
- Tightened the wizard around the 3-question flow.
