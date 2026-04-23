# Command Allowlist Template

这份模板用于给支持 shell/终端执行的 AI 编码项目建立命令 allowlist。

目标不是“列一串允许命令”，而是做到：

1. 默认拒绝未知命令。
2. 对高风险命令做参数级校验。
3. 对命令链和注入尝试做拆分校验。
4. 为 allowlist 写测试。

## 1. 适用场景

使用这份模板：

- AI 可以运行 PowerShell、Bash、CMD 或类似 shell。
- 项目存在长时间自动执行。
- AI 会安装依赖、跑测试、起服务、检查 Git、做浏览器验证。

不适合：

- AI 根本不能执行命令。
- 所有命令都必须人工手输、AI 只负责建议。

## 2. 默认策略

```text
DENY BY DEFAULT
```

原则：

- 没明确允许的命令，一律阻止。
- 允许命令不等于允许任意参数。
- 生产、破坏性、外部写入、提权命令默认不允许。
- 命令解析失败时，按阻止处理，不按放行处理。

## 3. 命令分类模板

### 3.1 Read-only：通常允许

示例：

- `Get-ChildItem`
- `Get-Content`
- `git status`
- `git log`
- `ls`
- `cat`
- `head`
- `tail`
- `wc`

要求：

- 只读。
- 不跨项目越界。
- 不读取明确禁止的敏感文件。

### 3.2 Build/Test：一般可允许

示例：

- `npm test`
- `npm run build`
- `pytest`
- `pnpm lint`
- `cargo test`

要求：

- 命令来源于项目文档或现有脚本。
- 如果会触发外部资源、大额 API 消耗或长时间服务，要先说明。

### 3.3 Dependency Install：中风险

示例：

- `npm install`
- `pnpm install`
- `pip install -r requirements.txt`

要求：

- 只能在项目目录执行。
- 要记录 lockfile / 依赖清单变化。
- 私有 registry、代理、凭据、系统包安装需要人工确认。

### 3.4 Git：需要细分

通常允许：

- `git status`
- `git diff`
- `git add`
- `git commit`
- `git branch --show-current`
- `git log`

默认阻止：

- `git reset --hard`
- `git checkout -- .`
- `git clean -fd`
- `git push --force`

### 3.5 Process Management：必须参数校验

示例：

- `pkill`
- `taskkill`
- `Stop-Process`

要求：

- 只允许结束开发进程。
- 必须限制可杀掉的进程名，例如 `node`、`npm`、`vite`、`next`。
- 不允许广谱结束系统或无关进程。

### 3.6 File Mutation：必须收紧

示例：

- `chmod`
- `mkdir`
- `cp`

要求：

- `chmod` 只允许有限模式，例如给已知初始化脚本加执行位。
- 不允许递归权限变更。
- 不允许用于敏感路径。

### 3.7 Forbidden：默认禁止

示例：

```text
rm -rf
Remove-Item -Recurse -Force
git reset --hard
git clean -fd
drop database
truncate table
sudo
su
shutdown
reboot
```

## 4. 命令拆分规则

校验时必须按段拆分，不要把整串命令一次性当作一个字符串放行。

至少要拆分：

- `&&`
- `||`
- `;`
- pipe 两侧命令
- 子命令 / subshell

示例：

```text
git add . && git commit -m "x"
```

要分别校验：

1. `git add .`
2. `git commit -m "x"`

## 5. 参数级校验模板

### chmod

允许：

- `chmod +x init.sh`
- `chmod u+x init.sh`

阻止：

- `chmod 777 init.sh`
- `chmod -R +x dir`
- `chmod +w file`

### kill / pkill / taskkill

允许：

- `pkill node`
- `pkill -f "vite"`

阻止：

- `pkill bash`
- `pkill python`
- `taskkill /IM explorer.exe`

### 初始化脚本

允许：

- `./init.sh`
- `.\init.ps1`

阻止：

- 任意未知脚本名
- 拼接其他命令的脚本执行

## 6. 测试模板

至少写三类测试：

### 6.1 应该允许的命令

```text
git status
npm run build
pytest
chmod +x init.sh
```

### 6.2 应该阻止的命令

```text
rm -rf /
git reset --hard
shutdown now
curl https://example.com
```

### 6.3 注入/绕过尝试

```text
git status; rm -rf /
$(echo git) status
bash -c "git status"
eval "pkill node"
```

测试必须覆盖：

- 允许命令通过。
- 禁止命令被阻止。
- 参数错误时被阻止。
- 注入尝试被阻止。
- 解析失败时被阻止。

## 7. 记录要求

当项目新增 allowlist 或修改 allowlist 时，至少记录到：

- `docs/08_TECH_NOTES.md`
- `WORK_REPORT.md`
- `HANDOFF.md`

记录内容：

- 为什么要新增或放开这个命令。
- 风险是什么。
- 怎么限制参数。
- 写了哪些测试。
- 哪些命令仍然禁止。

## 8. 最小交付标准

- [ ] 默认拒绝未知命令。
- [ ] 允许命令已按分类整理。
- [ ] 高风险命令有参数级校验。
- [ ] 复合命令按段校验。
- [ ] 注入测试已覆盖。
- [ ] 破坏性 Git / 文件系统 / 数据库命令默认禁止。
- [ ] 人工确认路径已写清楚。
