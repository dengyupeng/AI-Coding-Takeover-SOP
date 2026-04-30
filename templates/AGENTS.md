# AGENTS.md

This file is the project-level entrypoint for AI coding agents.

## Required Reading

Before changing code in this project, read:

1. `AGENTS.md`
2. `TAKEOVER_SETUP.md`, if present
3. `skills/README.md`, if a `skills/` directory is present
4. `docs/00_AI_WORKBOOK.md`, if present
5. `HANDOFF.md`, if present
6. `docs/06_PROGRESS.md`, if present
7. `docs/08_TECH_NOTES.md`, if present

If the full SOP package exists in this project, also read:

- `AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md`
- `AI-Coding-Takeover-SOP/specification/AGENT_CONTINUITY.md`, for recovery or handoff sessions
- `AI-Coding-Takeover-SOP/specification/ENGINEERING_RULES.md`, for implementation and testing rules

## Startup Directive

For a first takeover or recovery session:

```text
Read AGENTS.md.
If TAKEOVER_SETUP.md exists, read it before the workbook and treat it as the scenario/config source for this repository.
If a skills/ directory exists, read skills/README.md to discover available skills.
Read docs/00_AI_WORKBOOK.md.
If present, read AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md.
Do not edit code yet.
Produce a takeover summary with current phase, git state, risks, blockers, permission boundary, environment, and safest next task.
```

If `TAKEOVER_SETUP.md` says this is a source-document-driven takeover, the agent must read `docs/source/` and stay in source-document analysis mode before editing application code.

## Skill Resolution Rule

When a project contains a `skills/` directory, the agent must read `skills/README.md` at startup.
If the current task in `tasks.json` contains a `skill` field, or if the task clearly matches a specific skill domain, the agent must prioritize loading and following `skills/<name>/SKILL.md`.

Important: skills are file-driven, not platform-tool driven. They work by reading `SKILL.md`, not by relying on a platform-specific `use_skill` mechanism.

## Project State Files

- `TAKEOVER_SETUP.md`: first scenario/config document for config-driven takeover bootstraps.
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
- [ ] `docs/07_CHANGELOG.md` has a new entry for this change if code or docs changed.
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
2. If it does not exist, copy the SOP template or create a minimal one covering: secrets (`.env`, `*.key`, `*.pem`), OS noise (`.DS_Store`, `Thumbs.db`), dependency directories (`node_modules/`, `.venv/`), build output (`dist/`, `build/`), logs, and test coverage artifacts. Keep lock files tracked.
3. If it already exists, check whether common sensitive patterns (`.env`, `*.key`, `*.pem`) are covered. If any are missing, append them. Do not rewrite the existing file.
4. Never remove entries from an existing `.gitignore` without explicit user approval.
5. After creating or modifying `.gitignore`, run `git status` again to confirm previously tracked sensitive files are now ignored. If any were already tracked, report them to the user. Do not `git rm` them without explicit approval.

## Version and Changelog Rules

Every project must maintain a version number and a changelog. The AI is responsible for keeping both up to date.

### Version Number

- Store the version in `docs/06_PROGRESS.md` under `Current version`, and optionally in `package.json`, `pyproject.toml`, `Cargo.toml`, or a dedicated `VERSION` file when the project uses one.
- Follow semantic versioning: `MAJOR.MINOR.PATCH`.
  - `PATCH`: bug fixes, documentation updates, minor tweaks with no new feature and no breaking change.
  - `MINOR`: new backward-compatible features.
  - `MAJOR`: breaking changes.
- On every task completion that changes code or docs, bump the version and update `docs/06_PROGRESS.md`.
- If the project has a manifest version field, keep it in sync.
- Version bump, changelog entry, and manifest sync must all happen in the same commit.

### Changelog Format

`docs/07_CHANGELOG.md` uses version blocks:

```markdown
## [X.Y.Z] - YYYY-MM-DD

### Added
- User-facing description of new feature.

### Changed
- Behavior change that is not breaking.

### Fixed
- Bug fix description.

### Breaking Changes
- Breaking change description.
```

Rules:

- Descriptions must be user-facing.
- Omit categories with no changes.
- Pure internal changes with no user-visible effect may be omitted or grouped under `Internal`.
- If code or docs changed, a changelog entry is required.

## Handoff Requirements

Final response must include:

- What changed.
- Key files.
- Verification performed.
- Commit hash, if committed.
- Unverified items or risks.
- Next recommended action.
