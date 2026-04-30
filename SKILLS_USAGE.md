# Skills Usage Guide

This file is the unified usage guide for every reusable skill in `AI-Coding-Takeover-SOP`. It is written for AI coding agents and humans who want to understand when a skill should be loaded.

## What Is A Skill

A skill is a reusable workflow stored as a `SKILL.md` file under `skills/`.

- A skill describes how to work, not what feature to build.
- A skill should be project-neutral.
- Agents should load a matching skill when a task fits its domain.
- Users may also explicitly ask the agent to read and follow a skill.

## Skill Bundle Anatomy

The minimum skill is one file:

```text
skills/<name>/SKILL.md
```

When the workflow needs supporting material, prefer this portable shape:

```text
skills/
  skill-name/
    SKILL.md
    assets/       # starter files, templates, sample payloads
    references/   # checklists, research notes, decision criteria
    examples/     # optional example outputs or fixtures
    scripts/      # optional helper scripts that belong to the workflow
    LICENSE       # optional, required when vendoring upstream material
```

Rules:

- Keep bundles file-based and tool-agnostic.
- Put reusable support material next to the skill instead of retyping it in prompts.
- Prefer small, inspectable assets and references over large copied repositories.
- If a skill is adapted or vendored from an external source, record provenance in frontmatter `origin`, preserve any required license file, and note what was generalized for this package.

## How To Trigger A Skill

Skills are file-based and tool-agnostic. They do not require a platform-specific command such as `use_skill`; the agent reads the relevant `skills/<name>/SKILL.md` file and follows it.

### Method 1: Agent Loads Automatically

At startup, the project `AGENTS.md` tells the agent to read `skills/README.md` when a `skills/` directory exists. Each skill's frontmatter `description` and `When To Use` section define trigger conditions.

Example: if the user asks for an authentication security review, the agent should load `skills/security-hardening/SKILL.md`.

### Method 2: User Names A Skill

Users can explicitly ask for a skill:

```text
Read skills/frontend-ui-quality/SKILL.md, then review this page according to that workflow.
```

This direct file-reading pattern works across CodeBuddy, Codex, IDEA, VS Code, and other AI coding tools.

## Skill List

Current skills:

| # | Skill | Purpose |
| --- | --- | --- |
| 1 | `autonomous-coding-loop` | Run long multi-session coding work with persistent state. |
| 2 | `memory-augmented-coding` | Preserve cross-session memory, decisions, and structured handoff state. |
| 3 | `frontend-ui-quality` | Build or review production-quality UI. |
| 4 | `debugging-error-recovery` | Reproduce, isolate, fix, and guard against failures. |
| 5 | `security-hardening` | Review and harden auth, permissions, input, secrets, dependencies, and production-like config. |
| 6 | `git-versioning-discipline` | Keep AI work reviewable, reversible, and traceable through Git. |
| 7 | `documentation-and-decision-records` | Record decisions, tradeoffs, docs updates, and handoff context. |
| 8 | `spec-plan-from-source-docs` | Turn product/source docs into SPEC, PLAN, and tasks. |
| 9 | `database-migration` | Manage schema and data migrations safely. |
| 10 | `api-version-management` | Manage breaking and non-breaking API changes. |
| 11 | `laravel-filament-takeover` | Take over Laravel + Filament codebases with safe startup checks and framework-specific review flow. |
| 12 | `command-allowlist-safety` | Design safe shell command allowlists. |
| 13 | `browser-runtime-verification` | Verify browser-facing behavior in a real runtime. |
| 14 | `skill-quality-evaluator` | Score and improve skill quality with a structured rubric. |

## 1. autonomous-coding-loop

Use for projects with many small tasks that may span hours, days, or multiple models. It requires persistent state files, verification evidence, and Git-aware handoff.

Typical triggers:

- "long-running", "multi-session", "keep taking tasks"
- `tasks.json` exists and the user wants the agent to pick the next task
- Work should continue across model/editor switches

Do not use it for a one-off small fix or unclear exploratory work.

## 2. memory-augmented-coding

Use when a project needs durable memory of decisions, session context, and superseded technical choices.

Typical triggers:

- "remember the decision", "why was this designed this way"
- cross-session handoff needs more structure
- `docs/08_TECH_NOTES.md` has growing decision history

Do not use it when existing simple markdown handoff is enough.

## 3. frontend-ui-quality

Use for user-facing UI pages, components, dashboards, forms, responsive layout, interaction states, and visual polish.

Typical triggers:

- "page", "component", "dashboard", "form"
- "responsive", "UI review", "visual polish"
- loading, empty, error, disabled, or success states

Do not use it for backend-only or CLI-only work.

## 4. debugging-error-recovery

Use when tests, builds, runtime flows, or API calls fail and the agent needs a disciplined repair loop.

Typical triggers:

- "bug", "error", "failure", "regression"
- "tests fail", "build fails", "runtime error"
- behavior is wrong and needs reproduction

Do not use it for pure planning without a concrete failure.

## 5. security-hardening

Use when touching authentication, authorization, user input, file upload, webhooks, secrets, dependency changes, payments, or production-like configuration.

Typical triggers:

- "auth", "permission", "role"
- "token", "secret", "webhook", "upload"
- "payment", "production config", "dependency upgrade"

Do not use it for purely cosmetic UI changes with no security surface.

## 6. git-versioning-discipline

Use before edits, before completion, or whenever the working tree has important uncommitted state.

Typical triggers:

- "commit", "version control", "git status"
- task closeout
- dirty working tree

Do not use it to force commits when the user has asked for read-only analysis.

## 7. documentation-and-decision-records

Use when a change affects architecture, APIs, deployment, data models, security decisions, or future handoff context.

Typical triggers:

- "architecture decision", "tradeoff", "technical note"
- API contract changes
- deployment or safety decisions

Do not use it when the implementation is self-explanatory and no durable decision was made.

## 8. spec-plan-from-source-docs

Use when the project starts from product, design, PRD, API, or feature source documents.

Typical triggers:

- "analyze these product docs"
- "generate SPEC/PLAN/tasks"
- initialization used a `--source-docs` argument

This skill has two confirmation gates: SPEC approval, then PLAN approval.

## 9. database-migration

Use for schema changes, data migrations, data backfills, rollback planning, and multi-environment database coordination.

Typical triggers:

- create table, add/drop column, change index
- data cleanup or backfill
- zero-downtime migration concerns

Do not use it for read-only queries or pure ORM code with no schema change.

## 10. api-version-management

Use for endpoint changes, request/response schema changes, auth requirement changes, deprecations, and migration guides.

Typical triggers:

- "API version", "v1/v2", "breaking change"
- "deprecate this endpoint"
- client migration concerns

Do not use it for internal helpers that do not expose an API contract.

## 11. laravel-filament-takeover

Use when the project stack is Laravel, especially with Filament admin panels, Sanctum auth, queued jobs, migrations, and policy-driven backoffice flows.

Typical triggers:

- `composer.json` shows Laravel packages
- `app/Filament/`, `routes/web.php`, `routes/api.php`, or `artisan` workflow are central
- the user asks to take over a Laravel, Filament, or Sanctum-based project

Do not use it for generic PHP projects that do not follow Laravel conventions.

## 12. command-allowlist-safety

Use when designing or reviewing the commands an autonomous agent may run.

Typical triggers:

- "allowlist", "command safety", "sandbox"
- automated build/test/deploy command execution
- parameter-level command validation

Do not use it for pure documentation tasks with no command execution.

## 13. browser-runtime-verification

Use when a change needs real browser evidence, especially for login/session flows, forms, frontend API calls, responsive behavior, and visual bugs.

Typical triggers:

- "browser verification", "screenshot", "runtime"
- "login flow", "form submit", "mobile"
- bugs visible only after rendering

Do not use it for backend-only changes unless a browser flow is the acceptance criterion.

## 14. skill-quality-evaluator

Use to score or improve `SKILL.md` files using the package's 8-dimension rubric.

Typical triggers:

- "evaluate this skill", "skill score", "skill quality"
- "optimize this skill", "skill review"
- adding a new reusable skill to the package

Do not use it for one-off prompts that are not stored as a skill.

## Skill Maintenance

Skills should be added only when a workflow repeats across projects and can be expressed without project-specific facts.

### When To Add A Skill

Add a skill for repeated workflows such as tech-stack takeover, recurring debugging, safe third-party setup, browser/API verification, documentation migration, or model/tool output audits.

### How To Create A New Skill

1. Copy `skills/_template/SKILL.md`.
2. Fill in frontmatter: `name`, `description`, and optional `origin`.
3. Write `When To Use` and `When Not To Use`.
4. Add `assets/`, `references/`, `examples/`, or `scripts/` only when they materially improve repeatability.
5. Define concrete process steps and outputs.
6. Add verification checks.
7. Preserve provenance and license metadata when adapting upstream skill material.
8. Update `skills/README.md`, this guide, `FILES.md`, `PACKAGE_MANIFEST.json`, and hashes.

### Skill Quality Check

After drafting a skill, run the `skill-quality-evaluator` workflow on it and record major weaknesses before relying on it in real project work.

## Quick Reference: Trigger Keywords

| Scenario | Skill |
| --- | --- |
| Long multi-task work | `autonomous-coding-loop` |
| Cross-session memory | `memory-augmented-coding` |
| Page/component/UI review | `frontend-ui-quality` |
| Failed tests or runtime bugs | `debugging-error-recovery` |
| Auth, permissions, secrets, payments | `security-hardening` |
| Commit discipline | `git-versioning-discipline` |
| Architecture or API decisions | `documentation-and-decision-records` |
| Product docs to task plan | `spec-plan-from-source-docs` |
| Schema or data migrations | `database-migration` |
| API versioning or deprecation | `api-version-management` |
| Laravel + Filament project takeover | `laravel-filament-takeover` |
| Command safety | `command-allowlist-safety` |
| Browser runtime checks | `browser-runtime-verification` |
| Skill scoring or optimization | `skill-quality-evaluator` |
