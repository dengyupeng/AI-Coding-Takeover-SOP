# 使用手册

这份手册说明如何在新项目、旧项目、单项目工作区、多项目工作区和混合工作区里使用 `AI-Coding-Takeover-SOP`。

## 这些文档还有没有用

有用，但职责不同，不该都当成默认入口：

- `FIRST_README.zh-CN.md`：默认入口。先看这个。
- `QUICK_START.zh-CN.md`：最短上手步骤。
- `QUICK_REFERENCE.zh-CN.md`：命令速查页。
- `USAGE.zh-CN.md`：详细说明和高级拆分流程。

也就是说，普通用户通常只需要：

1. `FIRST_README.zh-CN.md`
2. `start-takeover.ps1`

只有在你需要查细节、拆分流程、做自动化时，才继续看后面的文档。

## 默认入口

默认入口已经统一成：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

先读：

- `FIRST_README.zh-CN.md`

再执行：

- `start-takeover.ps1`

## 接管桥梁

默认桥梁是：

```text
start-takeover -> new-takeover-config -> takeover.config.json -> takeover.ps1 -> TAKEOVER_SETUP.md
```

这意味着：

1. 生成或补全配置
2. 初始化目标项目
3. 生成首读文档 `TAKEOVER_SETUP.md`
4. 跑 readiness
5. 刷新 takeover pack

## 向导模式

如果你不带关键参数执行：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

它默认只问 3 个问题：

1. 场景
2. 项目路径
3. 源文档路径，仅在 `docs` 场景出现

Git 和 bootstrap 细项都走默认值，只在高级模式里暴露。

## 推荐命令

### 1. 旧项目

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./your-project
```

### 2. 新项目

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P new -T E:\2026\Code\new-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P new -T ./new-project
```

### 3. 带源文档的项目

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P docs -T E:\2026\Code\your-project -D E:\2026\Docs\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P docs -T ./your-project -D ./docs-source
```

### 4. SOP 已复制进项目

在项目根目录执行：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T .
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T .
```

## 目录规则

| 场景 | SOP 放哪里 | 在哪里执行 |
| --- | --- | --- |
| 单项目工作区 | 工作区根目录 | 工作区根目录 |
| SOP 已复制进项目 | 项目根目录 | 项目根目录 |
| 多项目工作区 | 工作区根目录 | 工作区根目录 |
| 混合工作区 | 工作区根目录 | 工作区根目录 |

## 低层命令还有没有用

还有用，但不再是默认入口。

适用场景：

- 你想先生成配置，再人工检查
- 你要把“生成配置”和“执行接管”拆成两个阶段
- 你要在自动化脚本里单独调用某个步骤

这些命令包括：

```powershell
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1
.\AI-Coding-Takeover-SOP\takeover.ps1
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1
```

## 常用检查

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```
