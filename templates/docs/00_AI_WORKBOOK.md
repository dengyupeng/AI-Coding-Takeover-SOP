# AI Workbook

This is the project-level entrypoint for AI coding sessions.

## Takeover Preflight

Do not edit code until these checks are complete:

- [ ] `AGENTS.md` and this workbook were read.
- [ ] `AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md` was read when the SOP package exists.
- [ ] Git state and uncommitted changes are understood.
- [ ] Current task has clear acceptance criteria and verification steps.
- [ ] Permission level, risk level, and environment are identified.
- [ ] Human intervention triggers are known.
- [ ] No production system, real user account, payment flow, or real credential is being used by default.

If any item cannot be completed, record the reason in `HANDOFF.md` and `WORK_REPORT.md` before proceeding.

## Session Startup

Every new AI session must:

1. Read `AGENTS.md`.
2. Read `TAKEOVER_SETUP.md` if present.
3. Read this file.
4. Read `HANDOFF.md` if present.
5. Read `docs/06_PROGRESS.md`.
6. Read `docs/07_CHANGELOG.md` recent entries.
7. Read `docs/08_TECH_NOTES.md`.
8. Check `git status`.

Then report:

- Current project phase.
- Recent completed work.
- Uncommitted changes.
- Known blockers/risks.
- Safest next task.

If `TAKEOVER_SETUP.md` exists, use it as the scenario/config source for the first session and follow any source-document or takeover-mode restriction written there before editing code.

## Project Rules

- Do not edit code before restoring context.
- Do not overwrite uncommitted changes.
- Do not commit secrets or `.env` files.
- Update `HANDOFF.md` and `WORK_REPORT.md` after each task.
- Update project docs when behavior, APIs, data models, deployment, or decisions change.

## Permission Boundaries

AI may modify task-relevant source, tests, docs, and non-sensitive examples.

AI must ask before changing:

- Database migrations.
- Auth, payment, permissions, upload, or security-sensitive code.
- Deployment, CI/CD, production configuration.
- Dependencies or global formatting rules.
- Large renames or broad refactors.

AI must not modify or commit:

- `.env`, real keys, tokens, private certificates.
- Production data, customer data, user data.
- Vendor dependencies or generated third-party code.
- Files unrelated to the current task.

## Safety And Acceptance Gate

Before marking work complete:

- [ ] Acceptance criteria are met.
- [ ] Relevant tests/build/lint/manual checks ran or skipped reason is recorded.
- [ ] Verification evidence is recorded.
- [ ] No secrets or production credentials were added.
- [ ] Dependency or security checks were run when dependencies, auth, uploads, payments, or external APIs changed.
- [ ] Permission level stayed within the task scope.
- [ ] `HANDOFF.md` is updated.
- [ ] `WORK_REPORT.md` is updated.
- [ ] `docs/06_PROGRESS.md` and `docs/07_CHANGELOG.md` are updated when applicable.
- [ ] `docs/08_TECH_NOTES.md` is updated for decisions, risks, or unusual fixes.
- [ ] Git commit is created unless the user asked not to commit.

Recommended security checks:

- Secret/token check in changed files.
- Dependency vulnerability check when dependencies changed.
- Auth/permission review when user access changed.
- Input validation review when external input changed.
- Build, lint, typecheck, or tests for the touched stack.

## Human Intervention Triggers

Stop and ask the user when:

- Real credentials, API keys, cloud resources, or external platform setup are required.
- Production data or production configuration is involved.
- An irreversible operation is needed.
- Acceptance criteria are unclear.
- Requirements, docs, and code conflict.
- Risk is high.

## Environment Isolation

- Work in local/test/container/sandbox environments by default.
- Use project-local virtual environments, containers, or dependency isolation when the stack supports it.
- Do not operate production systems unless explicitly authorized.
- Do not use real user accounts, real payments, or real messaging by default.

## Deep Docs

Read `docs/11_*` and later files only when relevant to the task.
