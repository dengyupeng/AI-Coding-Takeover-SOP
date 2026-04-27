# AGENTS.md

This file is the project-level entrypoint for AI coding agents.

## Required Reading

Before changing code in this project, read:

1. `AGENTS.md`
2. `skills/README.md`, if a `skills/` directory is present
3. `docs/00_AI_WORKBOOK.md`, if present
4. `HANDOFF.md`, if present
5. `docs/06_PROGRESS.md`, if present
6. `docs/08_TECH_NOTES.md`, if present

If the full SOP package exists in this project, also read:

- `AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md`
- `AI-Coding-Takeover-SOP/specification/AGENT_CONTINUITY.md`, for recovery or handoff sessions
- `AI-Coding-Takeover-SOP/specification/ENGINEERING_RULES.md`, for implementation and testing rules

## Startup Directive

For a first takeover or recovery session:

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md.
If a skills/ directory exists, read skills/README.md to discover available skills.
If present, read AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md.
Do not edit code yet.
Produce a takeover summary with current phase, git state, risks, blockers, permission boundary, environment, and safest next task.
```

## Skill Resolution Rule

When a project contains a `skills/` directory, the Agent MUST read `skills/README.md` at startup.
If the current task (in `tasks.json`) contains a `skill` field, or if the task matches a specific skill domain, the Agent MUST prioritize loading and strictly following the instructions in `skills/<name>/SKILL.md`.

**Important — tool-agnostic loading**: Skills are triggered by reading files, not by any platform-specific tool (such as `use_skill`). This works identically in CodeBuddy, Codex, IDEA, VS Code, or any other AI coding tool. The Agent simply reads the `SKILL.md` file and follows its instructions.

## Project State Files

- `HANDOFF.md`: model/tool switching state.
- `WORK_REPORT.md`: human-facing work report.
- `tasks.json`: machine-readable task queue.
- `progress.md`: agent turn-by-turn handoff log.
- `docs/06_PROGRESS.md`: human-readable project progress.
- `docs/07_CHANGELOG.md`: change history.
- `docs/08_TECH_NOTES.md`: technical decisions and known issues.

## Default Workflow

```text
READ CONTEXT -> PLAN SMALL TASK -> IMPLEMENT -> VERIFY -> UPDATE RECORDS -> COMMIT -> HANDOFF
```

## Task Completion Requirements

Before marking a task complete:

- [ ] Acceptance criteria are met.
- [ ] Relevant tests/build/lint/manual checks were run or explicitly marked unavailable.
- [ ] Verification evidence is recorded in the task, `HANDOFF.md`, or `WORK_REPORT.md`.
- [ ] Permission boundary and safety checklist were reviewed.
- [ ] `HANDOFF.md` is updated.
- [ ] `WORK_REPORT.md` is updated.
- [ ] `docs/06_PROGRESS.md` version number is bumped and phase/status is current.
- [ ] `docs/07_CHANGELOG.md` has a new entry for this change (mandatory if code or docs changed).
- [ ] `docs/08_TECH_NOTES.md` is updated for decisions, risks, or unusual fixes.
- [ ] Git commit is created for completed work, unless the user asked not to commit.

## Permission And Safety Boundaries

Allowed by default:

- Task-relevant source code.
- Tests.
- Documentation.
- Non-sensitive examples such as `.env.example`.

Ask first:

- Database migrations.
- Auth, payment, permissions, upload, or security-sensitive code.
- Deployment, CI/CD, production configuration.
- Dependencies.
- Large refactors or renames.

Never modify or commit unless explicitly requested:

- `.env`, real secrets, tokens, private keys.
- Production data, customer data, user data.
- Vendor dependencies or generated third-party code.
- Files unrelated to the current task.

Stop and ask for human input when real credentials, production access, irreversible operations, or unclear acceptance criteria are involved.

Record high-risk decisions, skipped checks, and human approvals in `WORK_REPORT.md` and `docs/08_TECH_NOTES.md`.

## Git Rules

- Check `git status` before editing.
- Do not overwrite uncommitted changes without understanding them.
- Do not run destructive Git commands unless explicitly requested.
- Do not commit secrets or `.env` files.

## .gitignore Rule

On first takeover or when running `git status` reveals untracked noise:

1. Check whether `.gitignore` exists in the project root.
2. If it does not exist, copy the SOP template (or create a minimal one) covering: secrets (`.env`, `*.key`, `*.pem`), OS noise (`.DS_Store`, `Thumbs.db`), dependency directories (`node_modules/`, `.venv/`), build output (`dist/`, `build/`), logs, and test coverage artifacts. Keep lock files tracked.
3. If it already exists, check whether common sensitive patterns (`.env`, `*.key`, `*.pem`) are covered. If any are missing, append them — do not rewrite the existing file.
4. Never remove entries from an existing `.gitignore` without explicit user approval.
5. After creating or modifying `.gitignore`, run `git status` again to confirm previously-tracked sensitive files are now ignored. If any were already tracked, report them to the user — do not `git rm` them without explicit approval.

## Version and Changelog Rules

Every project must maintain a version number and a changelog. The AI is responsible for keeping both up to date.

### Version number

- Stored in `docs/06_PROGRESS.md` under `Current version`, and optionally in `package.json`, `pyproject.toml`, `Cargo.toml`, or a dedicated `VERSION` file if the project uses one.
- Follow semantic versioning: `MAJOR.MINOR.PATCH`.
  - `PATCH`: bug fixes, documentation updates, minor tweaks — no new features, no breaking changes.
  - `MINOR`: new features, backward-compatible.
  - `MAJOR`: breaking changes.
- On every task completion that changes code or docs, bump the version and update `docs/06_PROGRESS.md`.
- If the project has a `package.json` or equivalent manifest, keep its version field in sync.
- Version bump, changelog entry, and manifest sync must all happen in the same commit.

### Changelog format

`docs/07_CHANGELOG.md` uses version blocks, not a flat date log:

```markdown
## [X.Y.Z] - YYYY-MM-DD

### 新增
- User-facing description of new feature.

### 变更
- Behavior change (non-breaking).

### 修复
- Bug fix description.

### 破坏性变更
- Breaking change (triggers MAJOR bump).
```

Rules:

- Descriptions must be user-facing — what changed for the user, not how it was implemented.
- Omit categories with no changes.
- Pure internal changes (refactor, test, CI) that have no user-visible effect may be omitted or grouped under `内部`.
- "When applicable" is not acceptable — if code or docs changed, a changelog entry is required.

## Handoff Requirements

Final response must include:

- What changed.
- Key files.
- Verification performed.
- Commit hash, if committed.
- Unverified items or risks.
- Next recommended action.

