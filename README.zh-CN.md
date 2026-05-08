# AI-Coding-Takeover-SOP

`AI-Coding-Takeover-SOP` 是一套可复用的 AI 编码项目接管包。

它的目标不是只让 AI “会写代码”，而是让 AI 能通过文件和 Git 稳定接管项目，在多轮会话、模型切换、半途接手和长任务场景里持续工作。

## 先看哪里

- 第一阅读：`FIRST_README.zh-CN.md`
- 快速开始：`QUICK_START.zh-CN.md`
- 一页速查：`QUICK_REFERENCE.zh-CN.md`
- 使用手册：`USAGE.zh-CN.md`
- 场景手册：`PLAYBOOK.zh-CN.md`
- Skills 说明：`SKILLS_USAGE.zh-CN.md`

默认用户路径是：

```text
FIRST_README.zh-CN.md -> start-takeover.ps1 / start-takeover.sh
```

## 默认接管桥梁

现在的默认桥梁是：

```text
start-takeover
  -> new-takeover-config
  -> takeover.config.json
  -> takeover.ps1
  -> TAKEOVER_SETUP.md
```

这条路径的含义是：

1. 先生成或补全配置
2. 再按配置执行接管
3. 在目标项目里写入 `TAKEOVER_SETUP.md`
4. 跑 readiness
5. 刷新 takeover pack

如果 AI 工具遵守 `AGENTS.md` 启动读取规则，通常不需要你再额外手输一段“请先接管项目”。

## 默认命令

PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\your-project
```

Bash：

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./your-project
```

如果不想写参数，就直接运行：

PowerShell：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

Bash：

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

向导默认只问 3 个问题：

1. 场景
2. 项目路径
3. 源文档路径，仅在 `docs` 场景出现

## `start-takeover` 和 `takeover` 的区别

它们不是重复关系。

- `start-takeover.ps1` / `.sh`：默认入口。负责“先生成配置，再执行接管”。
- `takeover.ps1` / `.sh`：低层入口。只负责“按已有配置执行接管”。

也就是说：

```text
start-takeover = 生成配置 + takeover
takeover       = 只执行 takeover.config.json
```

所以：

- 普通用户先用 `start-takeover`
- 高级用户、自动化脚本、拆分流程才直接用 `takeover`

## 这个包解决什么问题

- AI 新开会话后没有上下文
- 中途接手旧项目时容易误改
- 模型或工具切换后状态丢失
- AI 只改代码，不更新 handoff / progress / changelog
- 多项目工作区边界混乱
- 有源文档，但缺少稳定的 `source docs -> SPEC -> PLAN -> tasks` 落地路径

## 主要能力

- 项目级 `AGENTS.md` 入口
- 标准 `docs/00-10` 文档体系
- `TAKEOVER_SETUP.md` 首读场景文档
- readiness / integrity / freshness 检查
- takeover pack 生成与刷新
- 单项目 / 多项目 / 混合工作区支持
- `skills/` 可积累项目接管能力
- 源文档分析流程：`docs/source/` -> `SPEC` -> `PLAN` -> `tasks.json`

## 低层命令还有没有用

还有用，但不再是默认入口。

典型场景：

- 你想先生成人工检查过的 `takeover.config.json`
- 你想把“生成配置”和“执行接管”拆成两个阶段
- 你想在自动化脚本里单独调用接管执行器

对应命令：

```powershell
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1
.\AI-Coding-Takeover-SOP\takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/new-takeover-config.sh
bash ./AI-Coding-Takeover-SOP/takeover.sh
```

## 继续阅读

- `FIRST_README.zh-CN.md`：看场景、放置目录、执行目录、默认命令
- `QUICK_REFERENCE.zh-CN.md`：回头查命令
- `USAGE.zh-CN.md`：看高级流程
- `FILES.zh-CN.md`：查文件索引
- `VERSION.zh-CN.md` / `CHANGELOG.zh-CN.md`：看版本和变更
