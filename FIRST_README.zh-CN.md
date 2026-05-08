# 第一阅读

如果你想用最短路径接管项目，先看这份文档。

## 默认规则

默认入口只用：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

它是真正的一键接管桥梁：

```text
start-takeover
  -> new-takeover-config
  -> takeover.config.json
  -> takeover.ps1
  -> TAKEOVER_SETUP.md
```

如果不带参数，它会进入精简向导模式。

## 这些文档各自干什么

- `FIRST_README.zh-CN.md`：先判断场景、放置目录、执行目录、默认命令。
- `QUICK_START.zh-CN.md`：只看最短上手步骤。
- `QUICK_REFERENCE.zh-CN.md`：一页速查常用命令。
- `USAGE.zh-CN.md`：只有你要看高级拆分流程时再读。

## SOP 包应该放哪里

原则只有一条：

- 把 `AI-Coding-Takeover-SOP/` 放在“管理目标项目的那一层”。
- 命令就在这一层执行。
- `takeover.config.json` 也默认落在这一层。

### 场景 1：单项目工作区

例子：

```text
E:\2026\Code\
  AI-Coding-Takeover-SOP\
  qingSui\
```

这种情况：

- SOP 放在 `E:\2026\Code\`
- 命令也在 `E:\2026\Code\` 执行

命令：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T .\qingSui
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./qingSui
```

### 场景 2：SOP 已复制进项目根目录

例子：

```text
E:\2026\Code\qingSui\
  AI-Coding-Takeover-SOP\
  app\
  docs\
```

这种情况：

- SOP 放在项目根目录
- 命令也在项目根目录执行

命令：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T .
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T .
```

### 场景 3：多项目工作区

例子：

```text
E:\2026\Code\
  AI-Coding-Takeover-SOP\
  api\
  web\
  admin\
```

这种情况：

- SOP 放在工作区根目录
- 命令也在工作区根目录执行
- 每次用 `-T` 指向具体项目

命令：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T .\api
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T .\web
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./api
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./web
```

### 场景 4：源文档驱动的项目

例子：

```text
E:\2026\
  AI-Coding-Takeover-SOP\
  Code\qingSui\
  Docs\qingSui\
```

这种情况：

- SOP 放在能同时管理代码目录和源文档目录的那一层
- 命令也在这一层执行

命令：

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P docs -T .\Code\qingSui -D .\Docs\qingSui
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P docs -T ./Code/qingSui -D ./Docs/qingSui
```

### 场景 5：混合工作区

例子：

```text
E:\2026\
  AI-Coding-Takeover-SOP\
  Code\api\
  Code\web\
  Docs\product\
```

这种情况仍然是：

- SOP 放工作区根目录
- 命令在工作区根目录执行
- 目标项目用 `-T` 指向，源文档用 `-D` 指向

## 推荐命令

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

## 精简向导

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

默认只问 3 个问题：

1. 场景
2. 项目路径
3. 源文档路径，仅在 `docs` 场景出现

Git 和 bootstrap 细项全部走默认值，只在高级模式里暴露。

## 高级命令

下面这些仍然有用，但不再是默认入口：

- `new-takeover-config.ps1`：只生成配置
- `takeover.ps1`：基于已有配置执行接管
- `templates/takeover.config.example.json`：从零手工改配置
- `scripts/init-agent-project.ps1`：只做底层项目初始化

只有在你明确要拆分流程或做自动化时，才需要它们。
