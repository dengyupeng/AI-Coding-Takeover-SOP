# AI 接管一页速查

这一页只保留默认入口、高频命令和最少说明。

先读：

- `FIRST_README.zh-CN.md`

## 1. 默认一键接管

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

精简向导：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

## 2. 文档怎么用

- `FIRST_README.zh-CN.md`：先看场景和目录。
- `QUICK_START.zh-CN.md`：只看最短操作路径。
- `QUICK_REFERENCE.zh-CN.md`：需要时回来速查命令。
- `USAGE.zh-CN.md`：只有你要看高级流程时再打开。

## 3. 目录速查

| 场景 | SOP 放哪里 | 在哪里执行 |
| --- | --- | --- |
| 单项目工作区 | 工作区根目录 | 工作区根目录 |
| SOP 已复制进项目 | 项目根目录 | 项目根目录 |
| 多项目工作区 | 工作区根目录 | 工作区根目录 |
| 混合工作区 | 工作区根目录 | 工作区根目录 |

## 4. 向导只问什么

1. 场景
2. 项目路径
3. 源文档路径，仅在 `docs` 场景出现

Git 和 bootstrap 细项默认不问。

## 5. 高级拆分命令

只有在你明确要拆分流程时，才用这些：

```powershell
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1 -Preset existing_project -TargetPath E:\2026\Code\your-project
.\AI-Coding-Takeover-SOP\takeover.ps1
```

## 6. 常用检查

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```
