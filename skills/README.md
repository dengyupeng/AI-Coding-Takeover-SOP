# Skills

This directory stores reusable, project-neutral AI takeover skills.

A skill is a workflow that has proven useful across projects. Do not add project-specific facts here.

## When To Add A Skill

Add a skill when you have a repeatable process for:

- Taking over a specific tech stack.
- Debugging a recurring class of failure.
- Setting up a third-party service safely.
- Running browser or API verification.
- Migrating project documentation.
- Auditing model/tool outputs.

## Structure

```text
skills/
  skill-name/
    SKILL.md
    assets/
    references/
    examples/
    scripts/
    LICENSE
```

Use `_template/SKILL.md`.

Notes:

- `assets/` is for starter files, templates, fixtures, or reusable artifacts the skill expects the agent to read first.
- `references/` is for checklists, research notes, and decision aids.
- `examples/` is for concrete sample outputs when the workflow benefits from them.
- `LICENSE` is required when vendoring or adapting upstream skill material with its own license terms.
- Record upstream provenance in the skill frontmatter `origin` and keep the adapted bundle project-neutral.

## Current Skills

- `_template`: template for creating new skills.
- `browser-runtime-verification`: verify browser-facing features with real runtime evidence.
- `debugging-error-recovery`: systematically reproduce, isolate, fix, and guard against failures.
- `security-hardening`: review and harden auth, permissions, input, dependencies, external services, and secrets handling.
- `git-versioning-discipline`: keep AI work small, reviewable, reversible, and traceable through Git.
- `documentation-and-decision-records`: record decisions, tradeoffs, docs updates, and handoff context. Supports supersede-not-delete history.
- `frontend-ui-quality`: build and review production-quality browser UI.
- `autonomous-coding-loop`: operate long-running multi-session coding loops with persistent state and regression sentinels.
- `command-allowlist-safety`: design and test safe shell command allowlists for autonomous agents.
- `spec-plan-from-source-docs`: analyze product/feature design documents and generate SPEC, PLAN, and tasks.
- `database-migration`: manage database schema migrations safely, including versioning, rollback, data integrity, and zero-downtime strategies.
- `api-version-management`: manage API versioning across breaking and non-breaking changes, with deprecation policies and client migration guides.
- `laravel-filament-takeover`: take over Laravel + Filament projects with framework-aware startup reading order, runtime checks, migration safety, and admin-panel review patterns.
- `memory-augmented-coding`: enhance coding workflows with local-first memory management, supersede-not-delete history, and structured session-aware context (inspired by OpenChronicle).
- `skill-quality-evaluator`: evaluate and optimize `SKILL.md` files with an 8-dimension quality rubric.
