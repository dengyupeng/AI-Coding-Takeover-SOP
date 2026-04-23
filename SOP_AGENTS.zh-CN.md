# SOP_AGENTS 中文说明

这是 `AI-Coding-Takeover-SOP` 包自身的 AI 维护规则。

注意：这个文件不是复制进业务项目的项目级 `AGENTS.md`。

## 目的

`AI-Coding-Takeover-SOP` 是一个可复用的 AI 编码项目接管包。它必须保持项目无关。

不要把具体项目需求、真实凭据、客户名称、生产 URL、私有业务逻辑写入这个包。

## 修改本包前必须阅读

1. `README.zh-CN.md`
2. `EVOLUTION.zh-CN.md`
3. `PACKAGE_MANIFEST.json`
4. `specification/ENGINEERING_RULES.md`
5. `specification/AGENT_CONTINUITY.md`
6. `specification/PROJECT_DOCS_SYSTEM.md`
7. `specification/GIT_PROJECT_SETUP.md`

## 包维护规则

- 可复用规则放入 `specification/`。
- 目标项目初始文件放入 `templates/`。
- 自动化逻辑放入 `scripts/`。
- 项目无关、可重复的工作流放入 `skills/`。
- 包行为变化时更新 `CHANGELOG.zh-CN.md` / `CHANGELOG.md`。
- 文件、脚本、目录、入口或能力变化时，更新 `PACKAGE_MANIFEST.json`。
- 有意修改包后，运行 `scripts/update-package-hashes.ps1` 重算哈希。
- 把包视为稳定版本前，运行 `scripts/test-package-integrity.ps1`。
- 只有跨项目复用价值明确的流程，才沉淀为 skill。

## 自我进化规则

真实项目暴露出可复用经验时：

1. 项目具体细节留在项目里。
2. 抽象出通用规则。
3. 更新本包中最小相关文件。
4. 更新 `CHANGELOG.zh-CN.md` / `CHANGELOG.md`。
5. 如果是可重复工作流，新增或更新 `skills/`。

## 验证要求

修改本包后：

- 确认 `scripts/init-agent-project.ps1` 仍能生成合理目标项目结构。
- 确认模板不包含真实密钥或具体项目事实。
- 确认入口文档仍指向当前文件名。
- 确认 `PACKAGE_HASHES.json` 已更新。
- 确认包完整性检查没有 error。
