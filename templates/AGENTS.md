# AGENTS.md

This file is the project-level entrypoint for AI coding agents.

## Required Reading

Before changing code in this project, read:

1. `AGENTS.md`
2. `docs/00_AI_WORKBOOK.md`, if present
3. `HANDOFF.md`, if present
4. `docs/06_PROGRESS.md`, if present
5. `docs/08_TECH_NOTES.md`, if present

If the full SOP package exists in this project, also read:

- `AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md`
- `AI-Coding-Takeover-SOP/specification/AGENT_CONTINUITY.md`, for recovery or handoff sessions

## Startup Directive

For a first takeover or recovery session:

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md.
If present, read AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md.
Do not edit code yet.
Produce a takeover summary with current phase, git state, risks, blockers, permission boundary, environment, and safest next task.
```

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
- [ ] `docs/06_PROGRESS.md` and `docs/07_CHANGELOG.md` are updated when applicable.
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

## Handoff Requirements

Final response must include:

- What changed.
- Key files.
- Verification performed.
- Commit hash, if committed.
- Unverified items or risks.
- Next recommended action.

