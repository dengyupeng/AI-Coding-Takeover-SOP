# 文件索引

本文说明 `AI-Coding-Takeover-SOP` 里主要文件和目录的职责。

## 顶层文件

- `README*`：入口和能力概览
- `QUICK_START*`：快速上手
- `QUICK_REFERENCE*`：速查
- `USAGE*`：完整手册
- `PLAYBOOK*`：场景化操作
- `PROMPTS*`：权威提示词库
- `SKILLS_USAGE*`：Skills 说明
- `VERSION*` / `CHANGELOG*`：版本和变更记录
- `FILES*`：文件索引
- `PACKAGE_MANIFEST.json`：机器可读清单
- `PACKAGE_HASHES.json`：哈希清单

## `templates/`

- `templates/AGENTS.md`：项目级 AI 入口规则
- `templates/HANDOFF.md`：交接模板
- `templates/WORK_REPORT.md`：工作汇报模板
- `templates/tasks.json`：任务队列模板
- `templates/progress.md`：多轮日志模板
- `templates/takeover.config.example.json`：配置驱动 bootstrap 的示例配置
- `templates/docs/00_AI_WORKBOOK.md`：项目启动入口
- `templates/docs/01_*` - `10_*`：标准文档模板

## `scripts/`

- `init-agent-project.*`：普通项目初始化
- `bootstrap-project-takeover.*`：读取配置，一条命令完成初始化、写 `TAKEOVER_SETUP.md`、跑 readiness、刷新 takeover pack
- `init-agent-workspace.*`：工作区初始化
- `test-takeover-readiness.*`：项目 readiness
- `test-workspace-readiness.*`：工作区 readiness
- `generate-takeover-pack.*`：生成 takeover pack
- `refresh-takeover-pack.*`：刷新 takeover pack
- `test-takeover-pack-freshness.*`：检查 takeover pack 新鲜度
- `test-package-integrity.*`：检查包完整性
- `update-package-hashes.*`：刷新哈希

## 推荐阅读顺序

第一次看包：

1. `README.zh-CN.md`
2. `QUICK_START.zh-CN.md`
3. `QUICK_REFERENCE.zh-CN.md`
4. `USAGE.zh-CN.md`

如果你要走“先配置，再一条命令接管”的路径：

1. `templates/takeover.config.example.json`
2. `QUICK_START.zh-CN.md`
3. `USAGE.zh-CN.md`
4. `templates/AGENTS.md`
