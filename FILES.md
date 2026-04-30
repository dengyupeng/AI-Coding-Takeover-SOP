# File Index

This document describes the purpose of the main files and directories in `AI-Coding-Takeover-SOP`.

Use it when you need to quickly answer:

- what should I read first?
- where does a specific rule live?
- which files must be updated when the package evolves?

## Top-Level Files

| File | Purpose | When to Read | When to Update |
| --- | --- | --- | --- |
| `README.md` | English package entrypoint and feature overview. | First-time package exploration. | When package positioning, major capabilities, or quick entry structure change. |
| `README.zh-CN.md` | Chinese package entrypoint. | Chinese-first package exploration. | Keep aligned with `README.md` at the capability level. |
| `FIRST_README.md` | English first-read operator bridge guide. | Before first takeover command. | When scenario placement rules or default commands change. |
| `FIRST_README.zh-CN.md` | Chinese first-read operator bridge guide. | Before first takeover command in Chinese-first workflows. | Keep aligned with `FIRST_README.md`. |
| `QUICK_START.md` | English five-minute startup path. | Fast first-run setup. | When initialization or first-run flow changes. |
| `QUICK_START.zh-CN.md` | Chinese quick-start guide. | Chinese first-run setup. | Keep aligned with `QUICK_START.md`. |
| `QUICK_REFERENCE.md` | English one-page command and prompt cheat sheet. | High-frequency copy/paste usage. | When common commands or prompt entrypoints change. |
| `QUICK_REFERENCE.zh-CN.md` | Chinese one-page cheat sheet. | High-frequency Chinese usage. | Keep aligned with `QUICK_REFERENCE.md`. |
| `SKILLS_USAGE.md` | English guide for skill triggering, loading, and bundle structure. | When deciding whether to load or create a skill. | When skills or skill conventions change. |
| `SKILLS_USAGE.zh-CN.md` | Chinese skills usage guide. | Chinese skill reference. | Keep aligned with `SKILLS_USAGE.md`. |
| `INTRO.md` | English background and philosophy document. | When understanding why the package exists. | When package philosophy or scope changes. |
| `INTRO.zh-CN.md` | Chinese introduction. | Chinese background reading. | Keep aligned with `INTRO.md`. |
| `USAGE.md` | English usage manual. | Operational use after first contact. | When workflows or commands change. |
| `USAGE.zh-CN.md` | Chinese usage manual. | Chinese operational use. | Keep aligned with `USAGE.md`. |
| `PLAYBOOK.md` | English scenario-based operations guide. | When you need a concrete action path for a situation. | When scenario flows change. |
| `PLAYBOOK.zh-CN.md` | Chinese playbook. | Chinese scenario-based operation. | Keep aligned with `PLAYBOOK.md`. |
| `PROMPTS.md` | English canonical prompt library. | When copying standardized takeover/recovery prompts. | When package prompt standards change. |
| `PROMPTS.zh-CN.md` | Chinese canonical prompt library. | Chinese prompt copy/paste use. | Keep aligned with `PROMPTS.md` at the capability level. |
| `SOP_AGENTS.md` | Rules for maintaining this SOP package itself. | Before editing the package. | When package maintenance rules change. |
| `SOP_AGENTS.zh-CN.md` | Chinese SOP package maintenance rules. | Chinese maintenance work. | Keep aligned with `SOP_AGENTS.md`. |
| `EVOLUTION.md` | Rules for feeding reusable lessons back into the package. | When deciding whether a project lesson belongs here. | When evolution and absorption rules change. |
| `EVOLUTION.zh-CN.md` | Chinese evolution rules. | Chinese evolution work. | Keep aligned with `EVOLUTION.md`. |
| `EVOLUTION_HISTORY.md` | Narrative history of package evolution and tradeoffs. | When understanding why the package looks the way it does. | When important package-level design decisions are made. |
| `EVOLUTION_HISTORY.zh-CN.md` | Chinese evolution history. | Chinese historical context. | Keep aligned with `EVOLUTION_HISTORY.md`. |
| `EVOLUTION_BACKLOG.md` | Candidate future capabilities not yet adopted. | When planning the next iteration of the package. | When adding, adopting, or rejecting future ideas. |
| `EVOLUTION_BACKLOG.zh-CN.md` | Chinese evolution backlog. | Chinese planning context. | Keep aligned with `EVOLUTION_BACKLOG.md`. |
| `CHANGELOG.md` | Package change log. | When reviewing concrete package changes by release. | After every package change. |
| `CHANGELOG.zh-CN.md` | Chinese package changelog. | Chinese release review. | After every package change. |
| `VERSION.md` | English version record and release summaries. | When checking current package version and release meaning. | When releasing a new version. |
| `VERSION.zh-CN.md` | Chinese version record. | Chinese release lookup. | When releasing a new version. |
| `FILES.md` | This English file index. | When locating package responsibilities quickly. | When files, structure, or conventions change. |
| `FILES.zh-CN.md` | Chinese file index. | Chinese file lookup. | Keep aligned with `FILES.md`. |
| `PACKAGE_MANIFEST.json` | Machine-readable package manifest. | Automation, QA, backups, and package completeness checks. | When version, capabilities, or required files change. |
| `PACKAGE_HASHES.json` | SHA256 hash manifest for required files. | Integrity verification. | Regenerate after intentional tracked-file changes. |

## Top-Level Directories

| Directory | Purpose | When to Read | When to Update |
| --- | --- | --- | --- |
| `specification/` | General reusable specifications and rules. | When you need the authoritative rule for a topic. | When reusable package rules evolve. |
| `templates/` | Files copied into target projects and workspaces. | When checking what initialization produces. | When target-project or workspace defaults change. |
| `scripts/` | Automation scripts for initialization, QA, and package maintenance. | When running setup, refresh, readiness, or integrity workflows. | When script behavior changes. |
| `skills/` | Reusable workflow bundles stored as `SKILL.md` plus optional support files. | When loading or authoring skills. | When skill inventory or skill conventions change. |

## `specification/`

| File | Purpose |
| --- | --- |
| `README.md` | Overview of the specification set. |
| `ENGINEERING_RULES.md` | Core implementation, verification, and delivery rules. |
| `AGENT_CONTINUITY.md` | Handoff and recovery rules for interrupted or switched sessions. |
| `PROJECT_DOCS_SYSTEM.md` | Standard project `docs/00-10` system, including the optional `specs/current` and `specs/change/` track. |
| `CONTEXT_RETRIEVAL.md` | Layered context loading rules. |
| `SOURCE_DOCS_ANALYSIS.md` | Source-document-to-SPEC/PLAN/tasks pipeline, with optional large-change spec output. |
| `CHANGE_IMPACT_ANALYSIS.md` | Required impact analysis process before changing core logic. |
| `TAKEOVER_PACK.md` | Rules for generated takeover packs. |
| `WORKSPACE_CONFIG.md` | `workspace.config.json` structure and meaning. |
| `WORKSPACE_INITIALIZATION.md` | Workspace initialization boundaries and defaults. |
| `MULTI_PROJECT_WORKSPACE.md` | Multi-repo and multi-system workspace takeover guidance. |
| `GIT_PROJECT_SETUP.md` | Git setup and repository discipline rules. |
| `HANDOFF_PATTERNS.md` | Structured handoff patterns for QA, escalation, incidents, and phase gates. |
| `PERMISSIONS_AND_SAFETY.md` | Single authority for permissions, safety, and acceptance gates. |
| `LONG_RUNNING_AGENT.md` | Long-running autonomous execution rules. |
| `Ai-Coding-Sop.md` | Historical general SOP source document. |
| `PROJECT_AGENTS_TEMPLATE.md` | Reference structure for project-level `AGENTS.md`. |
| `SUBAGENT_TEMPLATE.md` | Template for narrow delegated agent work. |
| `WORKSPACE_PROJECT_MAP_TEMPLATE.md` | Template for workspace project maps. |
| `SYSTEM_RELATION_TEMPLATE.md` | Template for multi-repo system relationships. |
| `HANDOFF_TEMPLATE.md` | Reference template for `HANDOFF.md`. |
| `WORK_REPORT_TEMPLATE.md` | Reference template for `WORK_REPORT.md`. |
| `SPEC_TEMPLATE.md` | Feature or project specification template. |
| `PLAN_TEMPLATE.md` | Task-planning template. |
| `TASKS_TEMPLATE.json` | Template for `tasks.json`. |
| `PROGRESS_TEMPLATE.md` | Template for long-running `progress.md`. |
| `REVIEW_CHECKLIST.md` | Review and pre-release checklist. |
| `COMMAND_ALLOWLIST_TEMPLATE.md` | Template for safe command allowlists. |
| `tasks.schema.json` | JSON Schema for `tasks.json`. |

## `templates/`

These files are copied into target projects or workspaces by initialization scripts.

| File/Directory | Copied As | Purpose |
| --- | --- | --- |
| `templates/AGENTS.md` | `AGENTS.md` | Project-level AI entrypoint rules. |
| `templates/WORKSPACE_AGENTS.md` | workspace `AGENTS.md` | Workspace-level AI routing entrypoint. |
| `templates/HANDOFF.md` | `HANDOFF.md` | Human-readable handoff state. |
| `templates/WORK_REPORT.md` | `WORK_REPORT.md` | Human-facing work summary. |
| `templates/tasks.json` | `tasks.json` | Long-running task queue. |
| `templates/progress.md` | `progress.md` | Agent turn log for long-running work. |
| `templates/.gitignore` | `.gitignore` | Baseline ignore rules. |
| `templates/.env.example` | `.env.example` | Safe environment-variable example file. |
| `templates/takeover.config.example.json` | copied and edited manually | Config template for one-command bootstrap takeover. |
| `takeover.ps1` / `takeover.sh` | package-root launchers | Short bootstrap entrypoints that default to `./takeover.config.json`. |
| `new-takeover-config.ps1` / `new-takeover-config.sh` | package-root generators | Short preset-based config generators for `takeover.config.json`. |
| `start-takeover.ps1` / `start-takeover.sh` | package-root bridge entrypoints | One-command takeover entrypoint; can also run as an interactive wizard. |
| `templates/docs/00_AI_WORKBOOK.md` | `docs/00_AI_WORKBOOK.md` | Project-specific AI startup entrypoint. |
| `templates/docs/01_PRODUCT_SPEC.md` | `docs/01_PRODUCT_SPEC.md` | Product spec template. |
| `templates/docs/02_REQUIREMENTS.md` | `docs/02_REQUIREMENTS.md` | Requirements template. |
| `templates/docs/03_TECH_DESIGN.md` | `docs/03_TECH_DESIGN.md` | Technical design template. |
| `templates/docs/04_API_SPEC.md` | `docs/04_API_SPEC.md` | API contract template. |
| `templates/docs/05_DATA_MODEL.md` | `docs/05_DATA_MODEL.md` | Data model template. |
| `templates/docs/06_PROGRESS.md` | `docs/06_PROGRESS.md` | Progress template. |
| `templates/docs/07_CHANGELOG.md` | `docs/07_CHANGELOG.md` | Changelog template. |
| `templates/docs/08_TECH_NOTES.md` | `docs/08_TECH_NOTES.md` | Technical notes template. |
| `templates/docs/09_DEPLOY_GUIDE.md` | `docs/09_DEPLOY_GUIDE.md` | Deployment guide template. |
| `templates/docs/10_GIT_WORKFLOW.md` | `docs/10_GIT_WORKFLOW.md` | Git workflow template. |
| `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md` | `docs/WORKSPACE_PROJECT_MAP.md` | Workspace map template. |
| `templates/ci-cd/` | copied manually | CI/CD examples for SOP checks. |

## `scripts/`

| File | Purpose |
| --- | --- |
| `init-agent-project.ps1` / `.sh` | Initialize project takeover files and optionally copy the whole package. |
| `new-takeover-config.ps1` / `.sh` | Generate a takeover config from a preset such as `new_project`, `existing_project`, or `source_docs_project`. |
| `start-takeover.ps1` / `.sh` | Run the full bridge: config generation plus takeover execution, with interactive prompts when arguments are omitted. |
| `bootstrap-project-takeover.ps1` / `.sh` | Read a takeover config, initialize the target project, write `TAKEOVER_SETUP.md`, run readiness, and refresh takeover pack. |
| `init-agent-workspace.ps1` / `.sh` | Initialize workspace-layer routing files and `workspace.config.json`. |
| `test-takeover-readiness.ps1` / `.sh` | Read-only target-project readiness check. |
| `test-workspace-readiness.ps1` / `.sh` | Read-only workspace readiness check. |
| `generate-takeover-pack.ps1` / `.sh` | Generate project or workspace takeover packs. |
| `refresh-takeover-pack.ps1` / `.sh` | Readiness-first takeover-pack refresh wrapper. |
| `test-takeover-pack-freshness.ps1` / `.sh` | Check whether a takeover pack is stale. |
| `test-package-integrity.ps1` / `.sh` | Validate package integrity and required-file health. |
| `test-bilingual-sync.ps1` / `.sh` | Check bilingual file synchronization and structure drift. |
| `test-link-validity.ps1` / `.sh` | Validate internal Markdown links. |
| `test-integration.ps1` / `.sh` | Run package QA and optional target-project readiness. |
| `update-package-hashes.ps1` / `.sh` | Recalculate `PACKAGE_HASHES.json`. |
| `bump-version.ps1` / `.sh` | Bump package version and related release metadata. |

## `skills/`

Each skill is a reusable workflow bundle. The minimum form is `skills/<name>/SKILL.md`. Some skills may also include `assets/`, `references/`, `examples/`, `scripts/`, and `LICENSE`.

| Skill | Purpose |
| --- | --- |
| `_template` | Baseline template for authoring new skills. |
| `autonomous-coding-loop` | Long-running multi-session execution workflow. |
| `browser-runtime-verification` | Browser-based runtime verification workflow. |
| `command-allowlist-safety` | Safe shell allowlist design workflow. |
| `debugging-error-recovery` | Structured debugging and repair workflow. |
| `documentation-and-decision-records` | Documentation and decision-record discipline. |
| `frontend-ui-quality` | Frontend build/review quality workflow. |
| `git-versioning-discipline` | Git hygiene and reviewability workflow. |
| `security-hardening` | Security review and hardening workflow. |
| `spec-plan-from-source-docs` | Source-doc analysis to SPEC/PLAN/tasks workflow. |
| `database-migration` | Safe database migration workflow. |
| `api-version-management` | API versioning and deprecation workflow. |
| `laravel-filament-takeover` | Laravel + Filament takeover workflow. |
| `memory-augmented-coding` | Durable cross-session memory workflow. |
| `skill-quality-evaluator` | Structured skill evaluation workflow. |

## Recommended Reading Order

First-time exploration:

1. `README.md`
2. `QUICK_START.md`
3. `QUICK_REFERENCE.md`
4. `INTRO.md`
5. `USAGE.md`
6. `PLAYBOOK.md`

When taking over a project:

1. `QUICK_REFERENCE.md`
2. `USAGE.md`
3. `PLAYBOOK.md`
4. `templates/AGENTS.md`

When maintaining this SOP package:

1. `SOP_AGENTS.md`
2. `EVOLUTION.md`
3. `EVOLUTION_HISTORY.md`
4. `EVOLUTION_BACKLOG.md`
5. `FILES.md`
6. `CHANGELOG.md`

## Maintenance Rules

When adding, removing, renaming, or substantially changing any top-level file, directory, template, script, or skill, update at least:

- `FILES.md`
- `FILES.zh-CN.md`
- `VERSION.md`
- `VERSION.zh-CN.md`
- `CHANGELOG.md`
- `CHANGELOG.zh-CN.md`
- `PACKAGE_MANIFEST.json`
- `PACKAGE_HASHES.json`

If the package entrypoint or capability summary changed, also update:

- `README.md`
- `README.zh-CN.md`
- related quick-start or quick-reference documents when affected

Recommended validation after changes:

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```
