# 变更记录

## 2026-05-08 (0.26.5)

- 将 `Ai-Learn/andrej-karpathy-skills-main` 中可复用的部分吸收到 `specification/ENGINEERING_RULES.md`：最小充分实现、不做投机抽象、每行改动可追溯、只清理当前改动造成的孤儿代码。
- 未将源包作为新的 SOP skill 导入，因为其核心指导与现有 SOP 行为规则高度重叠，且不满足本包“可复用工作流”级别的 skill 门槛。

## 2026-04-30 (0.26.4)

- 将 `CHANGELOG.zh-CN.md` 的近期版本记录改为中文，避免中文入口文档中残留英文说明。
- 将 `VERSION.zh-CN.md` 的当前状态和近期发布记录改为中文。
- 同步版本、清单和哈希，保持中文版本链可读且可校验。

## 2026-04-30 (0.26.3)

- 修正顶层文档中残留的旧 bootstrap 说法和较长默认命令，统一指向 `start-takeover` 默认入口。
- 修正生成的 `TAKEOVER_SETUP.md`，让它记录较短的 `takeover.ps1` / `takeover.sh` 命令，而不是内部 bootstrap 脚本路径。
- 更新 `PACKAGE_MANIFEST.json` 中的脚本示例，让 Windows 和 Bash 默认命令都符合当前短别名入口。

## 2026-04-30 (0.26.2)

- 为 Bash 入口 `start-takeover.sh` 增加短参数：`-P`、`-T`、`-D`、`-C`。
- 为 Bash 入口增加场景别名：`existing`、`new`、`docs`，让 Bash 和 PowerShell 的默认接管命令语义一致。
- 在第一阅读和快速开始文档中补充 Windows / Bash 对照示例。

## 2026-04-30 (0.26.1)

- 为 PowerShell 入口 `start-takeover.ps1` 增加短参数：`-P`、`-T`、`-D`。
- 增加场景别名：`existing`、`new`、`docs`。
- 调整中文入口文档分层，让 `FIRST_README.zh-CN.md` 保持默认桥梁入口，较长的拆分命令只作为高级用法说明。
- 扩展 `FIRST_README.zh-CN.md`，补充单项目、项目内放置、多项目、源文档和混合工作区的目录示例。

## 2026-04-30 (0.26.0)

- 新增 `FIRST_README.md` 和 `FIRST_README.zh-CN.md`，作为场景、目录和命令的第一阅读文档。
- 将 `start-takeover` 提升为默认可见入口，并将旧的拆分命令降级为高级用法。
- 将向导流程收敛为 3 个问题：场景、项目路径、源文档路径（仅需要时出现）。

## 2026-04-30 (0.25.0)

- 新增 `start-takeover.ps1` 和 `start-takeover.sh`，作为默认一键接管入口。
- 为接管配置生成加入交互式向导能力，缺少关键参数时自动询问。
- 更新入口手册，让默认路径优先展示 `start-takeover`，保留 `new-takeover-config` 作为底层配置生成工具。

## 2026-04-30 (0.24.0)

- 新增基于预设的配置生成器：`new-takeover-config.ps1` 和 `new-takeover-config.sh`。
- 新增包根目录包装入口，让用户无需手写 JSON 即可生成 `takeover.config.json`。
- 在入口文档中明确接管桥梁：`new-takeover-config -> takeover.config.json -> takeover.ps1 -> TAKEOVER_SETUP.md`。
