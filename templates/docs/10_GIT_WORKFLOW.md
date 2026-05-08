# Git Workflow

## Branches

- `main`: stable branch
- `develop`: development branch
- `feature/<scope>`: feature work
- `fix/<scope>`: fixes
- `release/<version>`: release preparation

## Commit Format

```text
<type>(<scope>): <subject>

[AI: tool/model]
```

Types:

- `feat`
- `fix`
- `docs`
- `test`
- `refactor`
- `chore`
- `build`
- `ci`

## Version Management

This project uses semantic versioning: `MAJOR.MINOR.PATCH`.

| Bump | When |
| --- | --- |
| `PATCH` | Bug fix, doc update, minor tweak — no new feature, no breaking change |
| `MINOR` | New feature, backward-compatible |
| `MAJOR` | Breaking change |

Version is the single source of truth in `docs/06_PROGRESS.md` (`Current version` field).

If the project has a manifest file (`package.json`, `pyproject.toml`, `Cargo.toml`, `VERSION`), keep it in sync with `docs/06_PROGRESS.md` on every version bump.

Version bump must happen in the same commit as the changelog entry — never in a separate commit.

## Changelog

每次任务完成后，AI 必须在 `docs/07_CHANGELOG.md` 写入版本区块：

```markdown
## [X.Y.Z] - YYYY-MM-DD

### 新增
- 面向用户的功能描述，一句话。

### 变更
- 已有功能的行为变化（非破坏性）。

### 修复
- Bug 修复描述。

### 破坏性变更
- 不向后兼容的变化（触发 MAJOR 升级）。
```

规则：

- 描述面向用户，不写实现细节（"新增用户登录功能" 而非 "在 auth.ts 第 42 行加了 if 判断"）。
- 无变更的分类可省略。
- 纯内部变更（重构、测试、CI）不影响用户可见行为时，可归入 `内部` 分类或省略。
- 版本区块与版本号 bump、manifest 同步必须在同一个 commit 中完成。

## Forbidden Unless Explicitly Requested

```bash
git reset --hard
git checkout -- .
git clean -fd
git push --force
```
