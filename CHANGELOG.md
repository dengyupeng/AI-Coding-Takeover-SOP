# Changelog

## 2026-05-08

- Absorbed the reusable parts of `Ai-Learn/andrej-karpathy-skills-main` into `specification/ENGINEERING_RULES.md`: minimum sufficient implementation, no speculative abstractions, traceable line-level changes, and cleanup limited to orphans created by the current change.
- Decided not to import the source package as a new SOP skill because its core guidance overlaps existing SOP behavior rules and does not meet the package's reusable workflow skill bar.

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
