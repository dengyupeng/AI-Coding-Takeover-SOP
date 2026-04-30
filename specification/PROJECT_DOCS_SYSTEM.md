# Project Docs System

This specification defines the project-level documentation system under `docs/`.

Its purpose is to give every AI session a fixed entrypoint, fixed status records, and a controlled read order so agents do not start by randomly scanning stale folders, historical notes, or vendor trees.

Context read order and depth control are further constrained by `CONTEXT_RETRIEVAL.md`.

## 1. When To Use This

Use this system when:

- a project already has multiple PRDs, technical notes, or progress records
- more than one AI tool or more than one session needs to share context
- old and new document directories coexist and one source of truth must be declared
- the project will iterate long enough to need decision history and change tracking

## 2. Recommended Core Directory

```text
docs/
  00_AI_WORKBOOK.md       -> AI startup entrypoint and required read order
  01_PRODUCT_SPEC.md      -> product positioning, brand, and product boundaries
  02_REQUIREMENTS.md      -> active requirements and PRD index
  03_TECH_DESIGN.md       -> architecture and module boundaries
  04_API_SPEC.md          -> API and tool contracts
  05_DATA_MODEL.md        -> data model index
  06_PROGRESS.md          -> current progress, blockers, next steps
  07_CHANGELOG.md         -> recent user-visible or behavior-relevant changes
  08_TECH_NOTES.md        -> decisions, compatibility notes, risks
  09_DEPLOY_GUIDE.md      -> deployment and environment operations
  10_GIT_WORKFLOW.md      -> branch, commit, and release rules
```

Deep documents start at `11_`, for example:

```text
11_PRODUCT_SYSTEM_PRD.md
12_PRODUCT_PRD_V1.md
13_MATCHING_SERVICE_DESIGN.md
14_TECH_STACK_V1.md
15_UI_DESIGN_BRIEF.md
16_BACKGROUND_ARCHIVE.md
17_TEST_ACCOUNTS.md
18_DOCS_MIGRATION_MAP.md
```

## 2.1 Optional Change-Spec Track

For change-heavy repositories, architecture programs, or large multi-step refactors, add an optional `specs/` tree beside `docs/`:

```text
specs/
  current/
    status.md
    architecture-boundaries.md
    roadmap.md
  change/
    YYYYMMDD-scope-name/
      spec.md
```

Use it for:

- multi-step architectural changes
- maintainability programs or migration waves
- work that needs deeper research and design than `docs/06_PROGRESS.md` should hold
- cases where "current state" and "proposed change" should stay visibly separate

Rules:

- `docs/00-10` remains the project startup and operating source of truth.
- `specs/current/` is optional and records current-state design facts that are too detailed or too fast-moving for the core `docs/` set.
- `specs/change/<id>/spec.md` is optional and scoped to one change program or implementation wave.
- After implementation, promote durable outcomes back into `docs/03_TECH_DESIGN.md`, `docs/04_API_SPEC.md`, `docs/05_DATA_MODEL.md`, `docs/06_PROGRESS.md`, and `docs/08_TECH_NOTES.md` as appropriate.
- Do not let `specs/change/` become a graveyard of stale proposals. Mark status clearly and archive or supersede old change specs.

## 3. AI Session Startup Flow

If `docs/00_AI_WORKBOOK.md` exists, every new session must read it first.

Default read order:

1. `docs/00_AI_WORKBOOK.md`
2. `docs/01_PRODUCT_SPEC.md`
3. `docs/02_REQUIREMENTS.md`
4. `docs/03_TECH_DESIGN.md`
5. `docs/04_API_SPEC.md`
6. `docs/05_DATA_MODEL.md`
7. `docs/06_PROGRESS.md`
8. `docs/07_CHANGELOG.md` latest entries
9. `docs/08_TECH_NOTES.md`

Deep documents should be read only when they are relevant to the task. Do not load every large document just to "know more."

If `specs/current/` exists and the task is architectural, migration-heavy, or tied to an active change program, read the relevant `specs/current/*` file and matching `specs/change/<id>/spec.md` after the normal `docs/00-08` startup path.

Recommended reading discipline:

- read indexes and summaries first
- then read the documents directly related to the current task
- only then read historical deep documents

After startup, the AI should report:

- current project stage
- most recently completed feature or change
- current recommended next step
- blockers or high-risk items, if any

## 4. First-Time Project Setup Flow

When creating a new project or bringing an old project into this system:

1. Create or normalize the `docs/` directory.
2. Write `docs/00_AI_WORKBOOK.md` with project-specific startup rules, read order, forbidden areas, and reporting format.
3. Create or migrate `docs/01_PRODUCT_SPEC.md` and `docs/02_REQUIREMENTS.md`.
4. Create or migrate `docs/03_TECH_DESIGN.md`, `docs/04_API_SPEC.md`, and `docs/05_DATA_MODEL.md`.
5. Create `docs/06_PROGRESS.md`, `docs/07_CHANGELOG.md`, and `docs/08_TECH_NOTES.md`.
6. Create `docs/09_DEPLOY_GUIDE.md` and `docs/10_GIT_WORKFLOW.md`.
7. Archive full PRDs, design docs, test accounts, and historical handoff materials into `docs/11_*.md`.
8. If legacy document directories exist, create `docs/18_DOCS_MIGRATION_MAP.md`.
9. If the project has ongoing architecture programs or large refactor tracks, add optional `specs/current/` and `specs/change/`.
10. In project `README.md` or root `AGENTS.md`, state that AI should read `docs/00_AI_WORKBOOK.md` first.
11. From the next session onward, execute `docs/00_AI_WORKBOOK.md` directly instead of re-reading the general SOP.

## 5. Single Source Of Truth

Each project must declare which directory is the standard context source.

Recommended rule:

- `docs/` is the current source of truth
- old directories are preserved only as historical originals
- if `docs/` conflicts with an old directory, `docs/` wins
- old directories are read only when the user explicitly asks to verify historical originals

Migration relationships belong in `docs/18_DOCS_MIGRATION_MAP.md`.

## 6. Update Rules

After code, config, database, docs, deployment, or important debugging work, update the affected documents:

- progress changes -> `docs/06_PROGRESS.md`
- user-visible or behavior-relevant changes -> `docs/07_CHANGELOG.md`
- technical decisions, risk, compatibility strategy -> `docs/08_TECH_NOTES.md`
- API changes -> `docs/04_API_SPEC.md`
- data structure changes -> `docs/05_DATA_MODEL.md`
- deployment flow changes -> `docs/09_DEPLOY_GUIDE.md`
- Git rule changes -> `docs/10_GIT_WORKFLOW.md`

Do not update code without updating the handoff and documentation records that explain the new state.

## 7. Core Templates

### 7.1 `docs/06_PROGRESS.md`

```markdown
# Progress

## Project Info

- Project name:
- Current version:
- Current stage:
- Last updated:

## Overall Status

- [ ] Requirements confirmed
- [ ] Technical direction chosen
- [ ] MVP implemented
- [ ] Tested
- [ ] Released

## Feature List

| ID | Feature | Status | Last Note | Notes |
| --- | --- | --- | --- | --- |
| F001 | User login | not_started | - | - |

## Blockers And Risks

- None

## Next Steps

1.
2.
```

### 7.2 `docs/07_CHANGELOG.md`

```markdown
# Changelog

## YYYY-MM-DD

- [FEAT][AI Tool] Added feature summary.
- [FIX][AI Tool] Fixed issue summary.
- [DOCS][AI Tool] Updated documentation summary.
```

Common categories:

- `FEAT`
- `FIX`
- `DOCS`
- `TEST`
- `REFACTOR`
- `CHORE`

### 7.3 `docs/10_GIT_WORKFLOW.md`

```markdown
# Git Workflow

## Branch Strategy

- `main`: stable branch
- `develop`: integration branch
- `feature/<scope>`: feature work
- `fix/<scope>`: fixes
- `release/<version>`: release prep

## Commit Format

<type>(<scope>): <subject>

[AI: tool-name]
```

## 8. Technical Decision Record Format

Each decision in `docs/08_TECH_NOTES.md` should preferably follow this shape:

```markdown
## [YYYY-MM-DD] [Title]

**Problem**: [What issue or background exists]

**Diagnosis**: [How the cause was identified]

**Decision / Fix**: [What was decided or changed]

**Impact**: [Which modules, environments, or historical data are affected]

**Verification**: [Commands, tests, logs, screenshots, or manual checks]

**Follow-up**: [Remaining risk or next step]
```

## 9. AI Switch / Handoff Checklist

When switching AI tools, models, or long sessions:

- Is the previous task actually complete?
- Is `docs/06_PROGRESS.md` accurate?
- Is `docs/07_CHANGELOG.md` updated?
- Is `docs/08_TECH_NOTES.md` updated for new decisions?
- Are there local changes that are uncommitted or unexplained?
- Has the new AI executed the startup flow from `docs/00_AI_WORKBOOK.md`?

## 10. Release Collaboration Checklist

Before release, confirm at least:

1. the release scope is explicit in progress records
2. tests passed
3. environment variables were checked
4. database migrations are runnable and rollback strategy exists
5. build artifacts are reproducible
6. smoke or regression checks are prepared
7. progress, changelog, and version records are updated after release

## 11. Forbidden Moves

- Do not edit code before running the project startup flow.
- Do not overturn confirmed decisions in `docs/08_TECH_NOTES.md` without explicit approval.
- Do not forget `docs/06_PROGRESS.md` and `docs/07_CHANGELOG.md`.
- Do not turn the general SOP into product-specific requirements.
- Do not require stable projects to re-read the general SOP every session.
- Do not reload every `docs/11_*.md` file unless the task actually requires it.
- Do not delete or broadly refactor existing code without confirmation.
- Do not combine unrelated changes into one commit or one changelog note.

## 12. Test Accounts And Secrets

Test accounts may be documented in `docs/17_TEST_ACCOUNTS.md`, but:

- only record test-environment accounts
- never record real-user accounts
- never record production passwords, API keys, private keys, or tokens
- if access steps must be explained, record the process, not the real secret value

## 13. Relationship To Long-Running Agents

The project-level `docs/` system is the human-readable context source.

Long-running agents usually still need:

```text
tasks.json
progress.md
```

If the project already has `docs/06_PROGRESS.md`, that file can remain the human-facing overall status record. `progress.md` should still be used as the agent's turn-by-turn log so machine execution traces do not pollute the main project progress document.
