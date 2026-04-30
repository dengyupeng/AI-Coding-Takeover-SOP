# 快速开始

目标：用最少步骤完成项目接管准备。

## 第 1 步：先看第一阅读

先读：

- `FIRST_README.zh-CN.md`

它负责告诉你：

- 你属于哪种场景
- `AI-Coding-Takeover-SOP/` 应该放在哪一层目录
- 命令应该在哪一层执行
- 默认一键命令是什么

## 第 2 步：执行默认一键接管

旧项目：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./your-project
```

新项目：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P new -T E:\2026\Code\new-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P new -T ./new-project
```

带源文档：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P docs -T E:\2026\Code\your-project -D E:\2026\Docs\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P docs -T ./your-project -D ./docs-source
```

## 第 3 步：不想写参数就直接走向导

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

默认只问 3 个问题：

1. 场景
2. 项目路径
3. 源文档路径，仅在需要时出现

## 第 4 步：只有高级模式才用拆分命令

默认不再推荐：

```powershell
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1
.\AI-Coding-Takeover-SOP\takeover.ps1
```

它们仍然保留，但只适合高级或自动化场景。
