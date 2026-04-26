# Changelog

## 2026-04-26 (0.19.0)

- Rewrote `templates/docs/07_CHANGELOG.md`: switched from flat date-log format to **version-block format** (`[X.Y.Z] - YYYY-MM-DD`) with Added / Changed / Fixed / Breaking Changes categories; descriptions are user-facing, not implementation details; added `[Unreleased]` staging section; added AI maintenance rules as a comment block at the bottom.
- Updated `templates/docs/10_GIT_WORKFLOW.md` changelog section to match the new format; clarified that descriptions must be user-facing and that version bump + changelog + manifest sync must happen in the same commit.
- Updated `templates/AGENTS.md` Version and Changelog Rules section to match the new format and enforce same-commit requirement.
- Bumped package version to `0.19.0`.

## 2026-04-26 (0.18.0)

- Added **`.gitignore` audit rule** to `templates/AGENTS.md`: on takeover, check if `.gitignore` exists; create one if missing; if present, check for common sensitive patterns and append any that are missing; never remove existing entries; report any already-tracked sensitive files to the user.
- Added **Version and Changelog Rules** section to `templates/AGENTS.md`: defines semantic versioning (MAJOR.MINOR.PATCH), version storage location (`docs/06_PROGRESS.md` + project manifest sync), and mandatory changelog requirement (code or doc changes must produce an entry — "when applicable" is not acceptable).
- Strengthened Task Completion Requirements in `templates/AGENTS.md`: changelog and version bump are now explicitly mandatory, not optional.
- Added **Version Management** and **Changelog** sections to `templates/docs/10_GIT_WORKFLOW.md` with version bump rules, manifest sync requirement, and changelog format.
- Set `Current version` default to `0.1.0` in `templates/docs/06_PROGRESS.md`.
- Bumped package version to `0.18.0`.

## 2026-04-26 (0.17.0)

- Added `templates/.gitignore` general-purpose template covering secrets, OS noise, dependency directories, build artifacts, test coverage, logs, and AI session exports; lock files are kept; project-specific section at the bottom.
- Updated `scripts/init-agent-project.ps1` and `scripts/init-agent-project.sh` to copy `.gitignore` to the target project on init (Copy-IfMissing — does not overwrite existing files).
- Fixed `scripts/test-package-integrity.ps1` line 163: switched to `[System.IO.File]::ReadAllText(..., UTF8)` to avoid Windows ANSI encoding misreading UTF-8 Chinese characters, which caused false-positive parse errors in the PowerShell syntax check.
- Updated `PACKAGE_MANIFEST.json` with new `gitignore_template` capability, added `templates/.gitignore` to required files, bumped version to `0.17.0`.
- Updated `FILES.zh-CN.md` with `templates/.gitignore` entry.

## 2026-04-26 (0.16.0)

- [FIX] Fixed `VERSION.md` and `VERSION.zh-CN.md` "Next Version Candidates" section to reference `0.17.0` instead of the already-released `0.16.0`. Updated candidate items to remove already-completed items (takeover-pack freshness, workspace migration) and add current priorities.
- [FIX] Added `specification/tasks.schema.json` — a JSON Schema (draft-07) for validating `tasks.json` files used in long-running agent workflows.
- [FIX] Synced `specification/PROJECT_AGENTS_TEMPLATE.md` with `templates/AGENTS.md` v0.16 changes: added Skill Resolution Rule section, updated Required Reading, Startup Directive, Task Completion Requirements, Git Rules, and Handoff Requirements to match the current template.
- [FIX] Archived adopted backlog items (EB-001, EB-007, EB-008, EB-009) from the active candidates into a dedicated "已归档候选项" section in `EVOLUTION_BACKLOG.zh-CN.md`.
- [DOCS] Added `-CopyPackage` / `--copy-package` behavior note in `USAGE.md` and `USAGE.zh-CN.md`: the package copy includes `PACKAGE_HASHES.json`, and hash state reflects copy-time snapshots.
- [DOCS] Added `python3` dependency note to `QUICK_REFERENCE.zh-CN.md` for Linux/macOS users running takeover-pack scripts.
- [DOCS] Added historical-reference header to `specification/Ai-Coding-Sop.md` with pointer to current authoritative specifications.
- [FIX] Aligned task completion gate checklist in `specification/PERMISSIONS_AND_SAFETY.md` with `templates/AGENTS.md` (added verification evidence and permission boundary review items).
- [FIX] Registered `specification/tasks.schema.json` in `PACKAGE_MANIFEST.json` required files and capabilities, and in `FILES.zh-CN.md`.
- Updated `PACKAGE_MANIFEST.json`, `FILES.zh-CN.md`, and both CHANGELOG files.
- [FIX] Created missing English versions: `INTRO.md`, `PLAYBOOK.md`, `EVOLUTION_BACKLOG.md`, `EVOLUTION_HISTORY.md` — bringing full language coverage for the intro, playbook, evolution backlog, and evolution history documents that previously only existed in Chinese.
- [FIX] Elevated `PROMPTS.md` and `PROMPTS.zh-CN.md` to canonical prompt authority status. Added 4 missing prompt categories (Bug Fix Flow, Pre-Launch Checklist, SOP Package in Project Root, Model Switch Handoff, Universal Default Prompt) to both files, ensuring complete coverage. Added cross-reference notes in `QUICK_REFERENCE.zh-CN.md` and `PLAYBOOK.zh-CN.md` pointing to `PROMPTS` as canonical source.
- [FIX] Clarified `HANDOFF.md` vs `progress.md` boundary in `specification/AGENT_CONTINUITY.md` section 3.2 and section 5: `HANDOFF.md` is the project-level summary state, `progress.md` is the turn-level log. Changed "or" to "and when applicable" to avoid the two being confused as interchangeable.
- Updated `PACKAGE_MANIFEST.json` with 4 new English files, `FILES.zh-CN.md`, `INTRO.zh-CN.md`, both CHANGELOG files.
- [FIX] Added Scenario 15 "Requirements Change" to `PLAYBOOK.zh-CN.md` and `PLAYBOOK.md`. Added corresponding "Requirements Change Handling" prompt to `PROMPTS.zh-CN.md` and `PROMPTS.md`. The workflow covers: understand change → impact assessment (with `CHANGE_IMPACT_ANALYSIS.md` reference for core logic/API/data model changes) → diff display → human gate → execute in small tasks → record updates. Closes the gap where the SOP had no structured handling for mid-development requirement changes.
- Updated both CHANGELOG files.
- [FIX] Resolved conflict between `tasks.schema.json` and `LONG_RUNNING_AGENT.md`: added `completed_at` field to schema to allow runtime completion timestamps as documented in the long-running agent specification.
- [FIX] Added missing `ENGINEERING_RULES.md` reference to `templates/AGENTS.md` to match `specification/PROJECT_AGENTS_TEMPLATE.md`, ensuring initialized projects have access to implementation and testing rules.
- [FIX] Replaced real personal information in `specification/WORKSPACE_CONFIG.md` example with generic placeholders to prevent accidental exposure of author credentials.
- [FIX] Unified context conflict priority order between `specification/CONTEXT_RETRIEVAL.md` and `specification/AGENT_CONTINUITY.md`: both now use the same 7-level hierarchy including `HANDOFF.md` at level 4.
- [FIX] Replaced hardcoded Windows paths (`E:\2026\Code\...`) in `specification/SYSTEM_RELATION_TEMPLATE.md` and `specification/WORKSPACE_PROJECT_MAP_TEMPLATE.md` with generic `/path/to/...` placeholders.
- [FIX] Enhanced `scripts/test-takeover-readiness.ps1` and `scripts/test-takeover-readiness.sh` with runtime field format validation (ISO 8601 check for `completed_at`) and informational message about external JSON Schema validation tools.
- [FIX] Created `templates/.env.example` template file, closing the gap where 7 files referenced `.env.example` but no template existed in the templates directory.
- [FIX] Changed `specification/TASKS_TEMPLATE.json` skill field from placeholder string `"[skill-name or null]"` to `null` to align with schema definition.
- [FIX] Removed example artifacts (`takeover-pack/TAKEOVER_BRIEF.md`, `takeover-pack/TAKEOVER_MANIFEST.json`) that were specific to the author's project and should not be distributed as part of the SOP package.
- Updated both CHANGELOG files, `PACKAGE_HASHES.json`, and ran package integrity check.
- [FIX] Synchronized `EVOLUTION.md` with `EVOLUTION.zh-CN.md`: added bilingual workflow notation and dual CHANGELOG reference to match the Chinese version's more complete format.
- [FIX] Enhanced skill trigger boundaries: expanded "When Not To Use" sections in `git-versioning-discipline`, `autonomous-coding-loop`, and `security-hardening` skills with additional exclusion conditions for clearer activation boundaries.
- [FIX] Added `docs/` directory existence warning to `scripts/generate-takeover-pack.ps1` and `scripts/generate-takeover-pack.sh`: when the target project's `docs/` directory is missing, the generator now emits a clear warning instead of silently skipping documentation collection.
- Updated both CHANGELOG files, `PACKAGE_HASHES.json`, and ran package integrity check.

- Added `specification/CHANGE_IMPACT_ANALYSIS.md` defining the static analysis process AI must run before modifying core logic: grep for callers, locate affected API contracts and related tests, output an impact report, then pass the gate before writing implementation code.
- Added **Skill Resolution Rule** to `specification/ENGINEERING_RULES.md`: when a task declares a `skill` field, the Agent must load `skills/<name>/SKILL.md` before executing.
- Strengthened **Test-Driven/Test-First rule** in `specification/ENGINEERING_RULES.md`: tasks marked `test_driven: true` or classified as bug fixes/new features must have failing test cases written before implementation code is changed.
- Added `skill` and `test_driven` fields to `specification/TASKS_TEMPLATE.json` and `templates/tasks.json`.
- Added **Skill Resolution Rule** section to `templates/AGENTS.md`.
- Updated `PACKAGE_MANIFEST.json` with new capabilities (`change_impact_analysis`, `skill_resolution_rule`, `test_driven_task_enforcement`) and added `specification/CHANGE_IMPACT_ANALYSIS.md` to required files.
- Updated `FILES.zh-CN.md` with `CHANGE_IMPACT_ANALYSIS.md` entry.
- Bumped package version to `0.16.0`.

## 2026-04-25

- Added `specification/SOURCE_DOCS_ANALYSIS.md` defining source document analysis rules, storage location, summary format, and two-stage confirmation protocol.
- Added skill: `skills/spec-plan-from-source-docs` for generating SPEC, PLAN, and tasks.json from product/feature design documents.
- Extended `init-agent-project.sh` and `init-agent-project.ps1` with `--source-docs` / `-SourceDocs` parameter to copy source documents into `docs/source/` during initialization.
- Added "Source Document Analysis" prompt to `PROMPTS.md` and `PROMPTS.zh-CN.md`.
- Updated USAGE docs, PLAYBOOK, QUICK_REFERENCE, file index, skills index, specification index, and VERSION records for source-docs pipeline.
- Bumped package version to `0.15.0`.
- Integrated freshness self-check output into `refresh-takeover-pack` so a newly generated pack is immediately revalidated.
- Updated README, usage docs, quick reference, and playbook to make `test-takeover-pack-freshness` the default check before trusting an older pack.
- Added `scripts/test-takeover-pack-freshness.ps1` and `scripts/test-takeover-pack-freshness.sh` as read-only freshness checkers for existing takeover packs.
- Defined takeover-pack freshness rules based on source-of-truth drift and Git-state drift instead of time-only age.
- Added default Git guidance to ignore `takeover-pack/` unless a project explicitly needs committed handoff artifacts.
- Updated takeover-pack generators to emit freshness metadata snapshots and Git-tracking recommendations in both brief and manifest output.
- Bumped package version to `0.14.3`.

## 2026-04-24

- Added `scripts/refresh-takeover-pack.ps1` and `scripts/refresh-takeover-pack.sh` as readiness-first takeover-pack refresh wrappers.
- Added trigger-aware takeover-pack refresh flow for `task_closeout`, `model_switch`, `workspace_check`, and manual refresh.
- Updated `specification/TAKEOVER_PACK.md`, README, usage docs, quick reference, playbook, file index, manifest, version records, evolution history, backlog, integrity checks, and package hashes for `0.14.0`.
- Bumped package version to `0.14.0`.
- Added `specification/TAKEOVER_PACK.md` to define takeover-pack outputs, minimal read order, and safety boundaries.
- Added `scripts/generate-takeover-pack.ps1` and `scripts/generate-takeover-pack.sh` to emit `TAKEOVER_BRIEF.md` and `TAKEOVER_MANIFEST.json`.
- Added support for project-scope, workspace-scope, and focused workspace `repo` / `system` takeover-pack generation.
- Updated README, usage docs, quick reference, playbook, specification index, file index, manifest, version records, evolution history, backlog, and package hashes for `0.13.0`.
- Bumped package version to `0.13.0`.
- Added `specification/WORKSPACE_CONFIG.md` for machine-readable workspace mode, repo inventory, and Git profile configuration.
- Added `scripts/test-workspace-readiness.ps1` and `scripts/test-workspace-readiness.sh` for read-only workspace routing checks.
- Expanded workspace initialization so `init-agent-workspace` always creates `workspace.config.json` and supports explicit workspace modes.
- Updated workspace templates and specs to treat `workspace.config.json` as the machine-readable workspace fact source.
- Updated README, usage docs, quick reference, playbook, file index, specification index, manifest, version records, evolution history, and package hashes for `0.12.0`.
- Bumped package version to `0.12.0`.
- Added `templates/WORKSPACE_AGENTS.md` as the workspace-level `AGENTS.md` template.
- Added `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md` as the workspace-map initialization template.
- Added `scripts/init-agent-workspace.ps1` and `scripts/init-agent-workspace.sh` for dedicated workspace-layer initialization.
- Updated `specification/WORKSPACE_INITIALIZATION.md` to match current script defaults.
- Fixed the Bash package integrity checker to prefer `PACKAGE_MANIFEST.json` instead of stale hardcoded version values.
- Updated README, usage docs, quick reference, playbook, file index, manifest, version records, evolution history, and package hashes for `0.11.0`.
- Bumped package version to `0.11.0`.
- Added `EVOLUTION_BACKLOG.zh-CN.md` to track future capabilities that are not yet part of the main package rules.
- Added `specification/WORKSPACE_INITIALIZATION.md` to define workspace-level initialization boundaries, default outputs, and future script requirements.
- Updated README, specification index, file index, manifest, version records, evolution history, and package hashes for `0.10.0`.
- Bumped package version to `0.10.0`.
- Added `specification/CONTEXT_RETRIEVAL.md` for layered context loading, progressive disclosure, and long-term memory boundaries.
- Added `specification/SUBAGENT_TEMPLATE.md` for narrow, evidence-driven subagent definitions.
- Updated continuity, docs-system, safety rules, README, specification index, file index, manifest, version records, evolution history, and package hashes for `0.9.2` and `0.9.3`.
- Bumped package version to `0.9.3`.
- Added `specification/HANDOFF_PATTERNS.md` for structured task handoff, QA pass/fail, escalation, phase gate, sprint, and incident handoff patterns.
- Updated README, specification index, file index, manifest, version records, evolution history, and package hashes for `0.9.1`.
- Bumped package version to `0.9.1`.
- Added `specification/MULTI_PROJECT_WORKSPACE.md` for workspace-level takeover across multiple repos, independent projects, and frontend/backend split systems.
- Added `specification/WORKSPACE_PROJECT_MAP_TEMPLATE.md` for workspace-wide project inventory and routing.
- Added `specification/SYSTEM_RELATION_TEMPLATE.md` for cross-repo system contracts, integration order, and compatibility notes.
- Updated README, specification index, file index, manifest, version records, evolution history, and package hashes for `0.9.0`.
- Bumped package version to `0.9.0`.

## 2026-04-23

- Added `specification/COMMAND_ALLOWLIST_TEMPLATE.md` for deny-by-default shell policy, argument validation, segmented command validation, and allowlist test design.
- Added skill: `skills/command-allowlist-safety`.
- Added skill: `skills/autonomous-coding-loop`.
- Strengthened `specification/LONG_RUNNING_AGENT.md` with regression sentinels, stricter task-source-of-truth rules, initializer vs coding-agent role split, and stronger browser/allowlist guidance.
- Updated README, file index, skills index, manifest, version records, evolution history, Bash integrity checker, and package hashes for `0.8.1`.
- Bumped package version to `0.8.1`.
- Expanded `PROMPTS.zh-CN.md` into the Chinese unified prompt library aligned with quick reference, usage manual, and playbook prompts.
- Added reusable prompt entries for daily task start, task closeout, failure handling, Git abnormal state, dependency install failure, test/build failure, browser verification, human intervention, and SOP evolution.
- Lightly synchronized `PROMPTS.md` with the same reusable prompt structure.
- Updated quick reference, usage manual, file index, manifest, version records, evolution history, Bash integrity checker, and package hashes for `0.7.2`.
- Bumped package version to `0.7.2`.
- Added `QUICK_REFERENCE.zh-CN.md` as a one-page Chinese quick reference for high-frequency commands, five common prompts, task closeout, and failure handling.
- Added a prominent five-scenario prompt index to `USAGE.zh-CN.md`: new project, existing project, daily task, session/model recovery, and long-running mode.
- Added failure handling guidance to `PLAYBOOK.zh-CN.md` for initialization failure, Git issues, dependency install failure, test/build failure, browser verification failure, and human intervention.
- Updated README, file index, manifest, version records, Bash integrity checker, and package hashes for `0.7.1`.
- Bumped package version to `0.7.1`.
- Clarified the daily reading boundary in `USAGE.zh-CN.md`: project work should start from project entry files, while SOP package docs should be read only for initialization, recovery, package maintenance, or relevant skills.
- Added `EVOLUTION_HISTORY.zh-CN.md` to record package evolution rationale and decisions.
- Added starter skills for browser runtime verification, debugging/error recovery, security hardening, Git versioning discipline, documentation/decision records, and frontend UI quality.
- Updated skills index, README, file index, manifest, version records, and package hashes for `0.7.0`.
- Bumped package version to `0.7.0`.
- Added `PACKAGE_HASHES.json` as the SHA256 hash manifest for package files.
- Added hash refresh scripts: `scripts/update-package-hashes.ps1` and `scripts/update-package-hashes.sh`.
- Extended package integrity checks to validate package hashes.
- Updated README, usage manuals, file index, manifest, and version records with hash workflow.
- Bumped package version to `0.6.0`.
- Added `PACKAGE_MANIFEST.json` as the machine-readable package manifest.
- Added Windows package integrity checker: `scripts/test-package-integrity.ps1`.
- Added Linux/macOS Bash scripts: `scripts/init-agent-project.sh`, `scripts/test-takeover-readiness.sh`, and `scripts/test-package-integrity.sh`.
- Updated README, usage manuals, and file index with Windows and Linux/macOS commands.
- Bumped package version to `0.5.0`.
- Added `-DryRun` to `scripts/init-agent-project.ps1`.
- Dry-run previews target directory creation, takeover file creation, docs creation, package copy, and Git initialization/config/status actions.
- Dry-run does not write files, create directories, initialize Git, or change Git config.
- Updated README, usage manuals, and file index with dry-run commands.
- Bumped package version to `0.4.0`.
- Added `scripts/test-takeover-readiness.ps1` for read-only target project takeover health checks.
- The readiness check covers required files, recommended docs, workbook safety gates, task JSON shape, Git state, SOP package presence, safety specification availability, handoff/report fields, and common tracked sensitive-file patterns.
- Added `-RequirePackage`, `-FailOnWarning`, and `-Json` options to the readiness checker.
- Updated initialization script completion output to suggest the readiness check.
- Updated README, usage manuals, and file index with readiness-check commands.
- Bumped package version to `0.3.0`.
- Marked `PERMISSIONS_AND_SAFETY.md` as the single authoritative safety and permission entrypoint.
- Added safety-spec references to engineering, long-running agent, Git, and review specifications.
- Added first-takeover startup directive and AI workbook preflight checks.
- Strengthened review checks for unfinished TODO/stub/mock-only logic.
- Added least-privilege, infrastructure-change, protected-branch, and external-leakage safety boundaries.
- Bumped package version to `0.2.1`.
- Added centralized permissions, safety, acceptance gate, human intervention, and environment isolation specification.
- Strengthened project templates with safety boundaries and acceptance gates.
- Added structured permission, environment, human-intervention, verification-evidence, and commit fields to task templates.
- Added safety/permission audit fields to work report templates.
- Bumped package version to `0.2.0`.

## 2026-04-22

- Created AI-Coding-Takeover-SOP package.
- Added reusable specification set.
- Added project templates for AI takeover.
- Added initialization script.
- Added skills folder and skill template.
- Added package self-evolution rules.
- Clarified first-run flow when the SOP package is manually copied into a project root.
- Added Chinese scenario playbook for project intake, task execution, iteration, recovery, launch checks, and SOP evolution.
- Added Chinese usage quick-start routing and shortest-path prompts.
- Added Chinese package introduction.
- Added Chinese README.
- Added Chinese file index.
- Added package version record.
- Added Chinese versions for important top-level package documents.

