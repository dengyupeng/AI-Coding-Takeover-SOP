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

## Forbidden Unless Explicitly Requested

```bash
git reset --hard
git checkout -- .
git clean -fd
git push --force
```
