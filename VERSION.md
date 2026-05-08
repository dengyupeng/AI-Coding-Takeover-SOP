# Version

This file tracks package versions for `AI-Coding-Takeover-SOP`.

Use `CHANGELOG.md` for detailed change history. Use this file for release/version-level records.

## Current Version

```text
0.26.5
```

Status: absorbed reusable Karpathy-style implementation guardrails into engineering rules

Release date: 2026-05-08

## Versioning Rules

Use semantic versioning:

```text
MAJOR.MINOR.PATCH
```

- `MAJOR`: Breaking changes to package structure, initialization flow, required files, or project integration behavior.
- `MINOR`: New reusable capability, new template set, new script, new skill category, or major documentation workflow improvement.
- `PATCH`: Fixes, wording improvements, prompt improvements, small template adjustments, typo fixes.

## Release Records

### 0.26.5 - 2026-05-08

Absorbed reusable implementation guardrails from an external skill reference.

Includes:

- Added minimum-sufficient-implementation guidance to `specification/ENGINEERING_RULES.md`.
- Added anti-speculative-abstraction and traceable-change rules to `specification/ENGINEERING_RULES.md`.
- Clarified that cleanup should be limited to unused code or files created by the current change.

### 0.26.4 - 2026-04-30

Chinese changelog and version record localization cleanup.

Includes:

- Rewrote `CHANGELOG.zh-CN.md` recent release records in Chinese.
- Rewrote `VERSION.zh-CN.md` current status and recent release records in Chinese.
- Synced manifest, version records, changelog records, and package hashes.

### 0.26.3 - 2026-04-30

Default entrypoint drift cleanup across docs and generated setup.

Includes:

- Fixed top-level operator docs so the default path consistently points to `start-takeover` with short aliases instead of older bootstrap-style wording.
- Fixed generated `TAKEOVER_SETUP.md` so it records the short `takeover.ps1` or `takeover.sh` command rather than the longer internal script path.
- Updated manifest script examples so PowerShell and Bash examples match the current default operator flow.

### 0.26.2 - 2026-04-30

Aligned Bash short aliases with the Windows default entrypoint.

Includes:

- Added Bash `start-takeover.sh` short flags `-P`, `-T`, `-D`, and `-C`.
- Added Bash preset aliases `existing`, `new`, and `docs` so the default Bash and PowerShell takeover commands now match semantically.
- Updated first-read and quick-start docs to show Bash and PowerShell one-command takeover examples side by side.

### 0.26.1 - 2026-04-30

Short preset aliases and clarified Chinese operator docs.

Includes:

- Added short `start-takeover.ps1` aliases: `-P`, `-T`, `-D` plus preset values `existing`, `new`, and `docs`.
- Repositioned Chinese entry manuals so `FIRST_README.zh-CN.md` stays the default operator bridge and longer split commands are documented as advanced-only usage.
- Expanded `FIRST_README.zh-CN.md` with concrete directory-layout examples for single-project, project-local, multi-project, source-doc, and mixed-workspace scenarios.

### 0.26.0 - 2026-04-30

First-read bridge guide and 3-question wizard release.

Includes:

- Added `FIRST_README.md` and `FIRST_README.zh-CN.md` as the first operator-facing scenario, directory, and command guides.
- Promoted `start-takeover` as the default visible operator path in entry manuals and demoted older split commands to advanced usage.
- Tightened wizard positioning around the 3-question flow: scenario, target path, and source-doc path only when needed.

### 0.25.0 - 2026-04-30

One-command takeover bridge and wizard release.

Includes:

- Added `start-takeover.ps1` and `start-takeover.sh` as the default one-command takeover entrypoints.
- Added interactive wizard behavior so `start-takeover` and `new-takeover-config` can ask a small set of questions when run without required parameters.
- Updated the visible entry manuals so operators see the one-command bridge first, while the lower-level generator remains available for split workflows.

### 0.24.0 - 2026-04-30

Takeover bridge and config generator release.

Includes:

- Added preset-based config generators: `new-takeover-config.ps1` and `new-takeover-config.sh`.
- Added package-root generator wrappers so operators can create `takeover.config.json` without hand-editing the template.
- Elevated the takeover bridge in entry docs: `new-takeover-config` -> `takeover.config.json` -> `takeover.ps1` -> `TAKEOVER_SETUP.md`.

### 0.23.1 - 2026-04-30

Bootstrap entrypoint and placement guidance patch.

Includes:

- Added package-root `takeover.ps1` and `takeover.sh` wrappers so the common bootstrap command no longer needs the long `scripts/bootstrap-project-takeover.*` path.
- Changed bootstrap scripts so `takeover.config.json` in the current directory is the default config path.
- Updated the top-level manuals to document where the SOP package should live and where operators should run commands for single-project, project-local, multi-project, and mixed-workspace setups.

### 0.23.0 - 2026-04-30

Config-driven bootstrap takeover release.

Includes:

- Added `scripts/bootstrap-project-takeover.ps1` and `.sh` so operators can configure takeover once and bootstrap a project with one command.
- Added `templates/takeover.config.example.json` as the config template for target path, scenario, Git fallback identity, source-doc path, and bootstrap behavior.
- Added generated `TAKEOVER_SETUP.md` workflow so the first AI session can infer takeover type and constraints from project files instead of relying on a manual operator prompt.
- Updated project templates, entry docs, and indexes to document the config-driven bootstrap path.
- Repaired remaining high-traffic Chinese docs that were still unusable or outdated in the takeover entry chain.

### 0.22.2 - 2026-04-30

Chinese manual chain repair patch.

Includes:

- Rewrote `README.zh-CN.md` so the Chinese package entrypoint is readable again.
- Rewrote `QUICK_START.zh-CN.md`, `QUICK_REFERENCE.zh-CN.md`, and `USAGE.zh-CN.md` to restore the Chinese manual chain after systemic encoding corruption.
- Rewrote `VERSION.zh-CN.md` and `CHANGELOG.zh-CN.md` so the Chinese release records are usable again.
- Synced `CHANGELOG.md`, `VERSION.md`, `PACKAGE_MANIFEST.json`, and package hashes for the patch release.

### 0.22.1 - 2026-04-30

File index sync and Chinese file index cleanup patch.

Includes:

- Rewrote `FILES.md` so the package index reflects the current package structure and new conventions.
- Rewrote `FILES.zh-CN.md` to remove visible encoding corruption and restore Chinese file-index usability.
- Synced `CHANGELOG.md`, `CHANGELOG.zh-CN.md`, `VERSION.md`, `VERSION.zh-CN.md`, `PACKAGE_MANIFEST.json`, and package hashes for the patch release.

### 0.22.0 - 2026-04-30

Change-spec and portable skill-bundle conventions release.

Includes:

- Added an optional `specs/current` plus `specs/change/<YYYYMMDD-scope>/spec.md` workflow to `specification/PROJECT_DOCS_SYSTEM.md`.
- Extended `specification/SOURCE_DOCS_ANALYSIS.md` so large source-doc-driven work can materialize a scoped change spec without replacing canonical `docs/`.
- Expanded `SKILLS_USAGE.md` and `skills/README.md` with portable skill bundle structure, support-material guidance, and vendored-skill provenance/license rules.
- Updated `EVOLUTION.md` and `README.md` so external repositories are absorbed as reusable patterns with explicit provenance instead of being mirrored wholesale.
- Synced `CHANGELOG.md`, `VERSION.md`, `PACKAGE_MANIFEST.json`, and package hashes for the release.

### 0.21.1 - 2026-04-28

Chinese documentation encoding cleanup patch.

Includes:

- Rewrote and cleaned the main Chinese entry docs: `README.zh-CN.md`, `QUICK_START.zh-CN.md`, and `QUICK_REFERENCE.zh-CN.md`.
- Rewrote and cleaned the main Chinese indexes and version chain: `SKILLS_USAGE.zh-CN.md`, `FILES.zh-CN.md`, `VERSION.zh-CN.md`, and `CHANGELOG.zh-CN.md`.
- Synced the English version records, package manifest, and package hashes to match the patch release.

### 0.21.0 - 2026-04-28

First tech-stack-specific takeover skill release.

Includes:

- Added `skills/laravel-filament-takeover` for Laravel + Filament projects.
- Cleaned high-visibility English manual encoding issues in entry docs and indexes.
- Updated skills indexes, manifest, evolution backlog/history, and package hashes.

### 0.20.1 - 2026-04-27

Quality hardening patch.

Includes:

- Fixed integration QA so package checks use `PackagePath`, project readiness checks use `TargetPath`, and JSON mode emits parseable JSON.
- Added English `QUICK_REFERENCE.md` and `SKILLS_USAGE.md` counterparts.
- Registered `skill-quality-evaluator` in skill indexes and package manifest.
- Fixed project initialization to copy `.env.example`, matching readiness expectations.
- Hardened `refresh-takeover-pack.ps1` sensitive-content scanning to avoid interactive prompts and skip heavy/generated directories.
- Reduced false-positive QA warnings for missing Bash and intentionally divergent bilingual document structure.
- Updated autonomous coding and frontend UI skills to remove tool-specific assumptions and absolute design rules.
- Updated PACKAGE_MANIFEST, CHANGELOG, VERSION, and package hashes.

### 0.20.0 - 2026-04-26

Memory-augmented coding release.

Includes:

- Added `skills/memory-augmented-coding`.
- Added supersede-not-delete history guidance and structured frontmatter workflow.
- Added session-aware context logging guidance.
- Bumped package version to `0.20.0`.

### 0.19.0 - 2026-04-26

Version-block changelog format release.

Includes:

- `templates/docs/07_CHANGELOG.md` rewritten to version-block format with [Unreleased] staging and AI maintenance rules comment.
- `templates/docs/10_GIT_WORKFLOW.md` changelog section aligned to new format.
- `templates/AGENTS.md` Version and Changelog Rules aligned to new format.
- Updated PACKAGE_MANIFEST, CHANGELOG, VERSION, and package hashes.

### 0.18.0 - 2026-04-26

Gitignore audit, version management, and changelog enforcement release.

Includes:

- Added `.gitignore` audit rule and Version and Changelog Rules section to `templates/AGENTS.md`.
- Changelog and version bump are now mandatory in Task Completion Requirements.
- Added version management and changelog sections to `templates/docs/10_GIT_WORKFLOW.md`.
- Set `Current version` default to `0.1.0` in `templates/docs/06_PROGRESS.md`.
- Updated PACKAGE_MANIFEST, CHANGELOG, VERSION, and package hashes.

### 0.17.0 - 2026-04-26

Gitignore template and package integrity encoding fix release.

Includes:

- Added `templates/.gitignore` general-purpose template.
- Init scripts now copy `.gitignore` to the target project.
- Fixed `test-package-integrity.ps1` UTF-8 encoding parse bug.
- Updated PACKAGE_MANIFEST, FILES.zh-CN.md, CHANGELOG, VERSION, and package hashes.

### 0.16.0 - 2026-04-26

Change impact analysis, skill resolution rule, and TDD enforcement release.

Includes:

- Added `specification/CHANGE_IMPACT_ANALYSIS.md` defining the static analysis process and impact report format required before modifying core logic.
- Added Skill Resolution Rule and Test-Driven/Test-First rule to `specification/ENGINEERING_RULES.md`.
- Added `skill` and `test_driven` fields to `specification/TASKS_TEMPLATE.json` and `templates/tasks.json`.
- Added Skill Resolution Rule section to `templates/AGENTS.md`.
- Updated PACKAGE_MANIFEST, FILES.zh-CN.md, CHANGELOG, VERSION, and package hashes.

### 0.15.0 - 2026-04-25

Source document analysis pipeline release.

Includes:

- Added `specification/SOURCE_DOCS_ANALYSIS.md` defining source document analysis rules, storage location, summary format, and two-stage confirmation protocol.
- Added skill: `skills/spec-plan-from-source-docs` for generating SPEC, PLAN, and tasks.json from product/feature design documents.
- Extended `init-agent-project.sh` and `init-agent-project.ps1` with `--source-docs` / `-SourceDocs` parameter to copy source documents into `docs/source/` during initialization.
- Added "Source Document Analysis" prompt to `PROMPTS.md` and `PROMPTS.zh-CN.md`.
- Updated USAGE, PLAYBOOK, QUICK_REFERENCE, file index, skills index, specification index, manifest, changelog, and package hashes.

Notes:

- The source-docs pipeline follows a two-gate confirmation protocol: SPEC gate (verify AI interpretation) and PLAN gate (verify task breakdown). No tasks are generated until both gates pass.
- Source documents are retained in `docs/source/` as reference and should not be deleted.
- After tasks.json is confirmed, use Long-Running Mode or the `autonomous-coding-loop` skill to execute tasks.

### 0.14.3 - 2026-04-25

Takeover pack freshness workflow integration release.

Includes:

- Updated `scripts/refresh-takeover-pack.ps1`.
- Updated `scripts/refresh-takeover-pack.sh`.
- Updated README, usage docs, quick reference, and playbook to route users through freshness checking before trusting an older pack.
- Made refresh output print the post-refresh freshness check summary automatically.
- Updated changelog, manifest, and package hashes.

Notes:

- The refresh flow still only regenerates the pack; freshness checking remains read-only.
- Trusting an older pack is now explicitly documented as a separate decision that should be gated by `test-takeover-pack-freshness`.

### 0.14.2 - 2026-04-25

Takeover pack freshness checker release.

Includes:

- Added `scripts/test-takeover-pack-freshness.ps1`.
- Added `scripts/test-takeover-pack-freshness.sh`.
- Turned takeover-pack freshness rules into a read-only command that compares tracked source files and Git snapshots against the stored manifest.
- Updated `specification/TAKEOVER_PACK.md`, changelog, manifest, and package hashes.

Notes:

- The freshness checker does not modify the pack, `.gitignore`, or source-of-truth files.
- Age remains a soft warning only; source drift and Git drift are still the primary stale signals.

### 0.14.1 - 2026-04-25

Takeover pack freshness guidance release.

Includes:

- Updated `specification/TAKEOVER_PACK.md`.
- Updated `specification/GIT_PROJECT_SETUP.md`.
- Updated `scripts/generate-takeover-pack.ps1`.
- Updated `scripts/generate-takeover-pack.sh`.
- Added source-drift and Git-drift based freshness metadata to generated takeover packs.
- Added default Git guidance to ignore `takeover-pack/` unless a project explicitly needs committed handoff artifacts.
- Updated changelog, manifest, and package hashes.

Notes:

- Takeover-pack staleness is now defined primarily by source-of-truth changes and Git-state changes, not by age alone.
- Aging can still be surfaced as a review warning, but it is a soft prompt rather than the sole invalidation rule.

### 0.14.0 - 2026-04-24

Takeover pack refresh release.

Includes:

- Added `scripts/refresh-takeover-pack.ps1`.
- Added `scripts/refresh-takeover-pack.sh`.
- Added readiness-first takeover-pack refresh flow for `task_closeout`, `model_switch`, `workspace_check`, and manual refresh.
- Connected takeover-pack refresh to existing project and workspace readiness checks instead of turning generation into a blind default step.
- Updated `specification/TAKEOVER_PACK.md`, README, usage docs, quick reference, playbook, file index, manifest, changelog, evolution history, backlog, integrity checks, and package hashes.

Notes:

- `refresh-takeover-pack` is the recommended handoff entrypoint; `generate-takeover-pack` remains the lower-level generator.
- The refresh wrapper still does not auto-commit or replace the original source-of-truth files.

### 0.13.0 - 2026-04-24

Takeover pack generation release.

Includes:

- Added `specification/TAKEOVER_PACK.md`.
- Added `scripts/generate-takeover-pack.ps1`.
- Added `scripts/generate-takeover-pack.sh`.
- Turned the cross-model / cross-editor handoff concept into a generated takeover pack that outputs `TAKEOVER_BRIEF.md` and `TAKEOVER_MANIFEST.json`.
- Supports project scope, workspace scope, and focused `repo` / `system` routing inside a workspace.
- Updated README, usage docs, quick reference, playbook, specification index, file index, manifest, changelog, evolution history, backlog, and package hashes.

Notes:

- The takeover pack is a generated artifact, not a new source of truth.
- Source of truth remains `AGENTS.md`, `HANDOFF.md`, `WORK_REPORT.md`, `docs/`, `tasks.json`, `progress.md`, `workspace.config.json`, and Git.
- This release verifies the PowerShell path end to end; Bash usage is shipped in parallel and should still be syntax-checked in a real Bash environment.

### 0.12.0 - 2026-04-24

Workspace config and readiness release.

Includes:

- Added `specification/WORKSPACE_CONFIG.md`.
- Added `scripts/test-workspace-readiness.ps1`.
- Added `scripts/test-workspace-readiness.sh`.
- Expanded workspace initialization to always create `workspace.config.json` and support explicit workspace modes.
- Connected workspace setup to a read-only readiness check that validates workspace mode, required workspace files, repo paths, Git profile references, repo-local Git identity, system docs, and misplaced project docs.
- Updated README, usage docs, quick reference, playbook, file index, specification index, manifest, changelog, evolution history, and package hashes.

Notes:

- `workspace.config.json` is now the machine-readable workspace fact source for scripts and future takeover-pack generation.
- Workspace readiness is intentionally read-only; it verifies structure before child-repo work starts.

### 0.11.0 - 2026-04-24

Workspace initialization script release.

Includes:

- Added `templates/WORKSPACE_AGENTS.md`.
- Added `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md`.
- Added `scripts/init-agent-workspace.ps1`.
- Added `scripts/init-agent-workspace.sh`.
- Turned workspace initialization into a dedicated script capability without changing the responsibility boundary of `init-agent-project`.
- Updated `specification/WORKSPACE_INITIALIZATION.md` to match the current default script behavior.
- Fixed the Bash package integrity checker to prefer `PACKAGE_MANIFEST.json` over stale version hardcoding.
- Updated README, usage docs, quick reference, playbook, file index, manifest, changelog, evolution history, and package hashes.

Notes:

- Workspace initialization now defaults to creating only `docs/WORKSPACE_PROJECT_MAP.md`.
- Workspace `AGENTS.md` and `docs/systems/` are explicit opt-in switches, which keeps workspace roots from being misinitialized as project roots.

### 0.10.0 - 2026-04-24

Workspace initialization planning and evolution backlog release.

Includes:

- Added `EVOLUTION_BACKLOG.zh-CN.md`.
- Added `specification/WORKSPACE_INITIALIZATION.md`.
- Split future advanced-capability candidates out of the main specifications into a dedicated backlog document.
- Formalized the workspace-initialization boundary: workspace setup is optional, separate from project setup, and should not generate project-level `docs/00-10` by default.
- Updated README, specification index, file index, manifest, changelog, evolution history, and package hashes.

Notes:

- This release intentionally defines the rules first; it does not yet add a dedicated workspace initialization script.
- If a future `init-agent-workspace` is added, it should remain separate from `init-agent-project`.

### 0.9.3 - 2026-04-24

Subagent template release.

Includes:

- Added `specification/SUBAGENT_TEMPLATE.md`.
- Added a reusable template for narrow, evidence-driven subagent delegation.
- Updated README, specification index, file index, manifest, changelog, evolution history, and package hashes.

Notes:

- This template is intentionally lightweight and tool-neutral.
- It is meant for your own specialized project agents or orchestrated helper roles, not a giant role library.

### 0.9.2 - 2026-04-24

Context retrieval release.

Includes:

- Added `specification/CONTEXT_RETRIEVAL.md`.
- Formalized layered context retrieval: entrypoints first, working set second, deep context last.
- Added long-term memory boundary guidance for sensitive information.
- Updated continuity, project docs, safety rules, manifest, and indexes.

Notes:

- This release absorbs the useful part of persistent-memory systems without making the SOP depend on any specific plugin.
- Reading more documents is not inherently better; the goal is minimum sufficient context.

### 0.9.1 - 2026-04-24

Handoff patterns release.

Includes:

- Added `specification/HANDOFF_PATTERNS.md`.
- Added reusable patterns for task handoff, QA pass/fail, escalation, phase gates, sprint handoff, and incident handoff.
- Clarified that `HANDOFF.md` remains the project-wide current-state entrypoint, while event-specific handoffs should use structured patterns.
- Updated README, specification index, file index, manifest, changelog, evolution history, and package hashes.

Notes:

- This release improves long-running multi-agent coordination without changing project initialization templates.
- The default escalation rule is now explicit: stop and escalate after 3 failed attempts on the same problem.

### 0.9.0 - 2026-04-24

Multi-project workspace takeover release.

Includes:

- Added `specification/MULTI_PROJECT_WORKSPACE.md`.
- Added `specification/WORKSPACE_PROJECT_MAP_TEMPLATE.md`.
- Added `specification/SYSTEM_RELATION_TEMPLATE.md`.
- Added a formal workspace/project/system takeover model for directories that contain multiple independent repos and frontend/backend split systems.
- Updated README, specification index, file index, manifest, changelog, evolution history, and package hashes.

Notes:

- A workspace root is not automatically a Git repo.
- Commits still belong in the concrete project repos.
- Cross-repo work should be coordinated through system-level docs, not hidden inside one repo's task files.

### 0.8.1 - 2026-04-23

Command allowlist template and safety skill release.

Includes:

- Added `specification/COMMAND_ALLOWLIST_TEMPLATE.md`.
- Added skill: `skills/command-allowlist-safety`.
- Added command allowlist guidance for deny-by-default, argument validation, command-segment validation, and injection-test coverage.
- Updated manifest, file index, README, changelog, evolution history, Bash integrity checker, and package hashes.

Notes:

- This release turns command safety from a rule into a reusable template plus skill.
- Allowing a command name is not enough; risky commands must be validated at the argument level.

### 0.8.0 - 2026-04-23

Autonomous coding loop skill release.

Includes:

- Added skill: `skills/autonomous-coding-loop`.
- Added a reusable workflow for initializer/coding-agent role split, persistent task state, regression sentinels, one-task-per-session execution, verification evidence, and Git-backed handoff.
- Updated skills index, manifest, changelog, and package hashes.

Notes:

- This is the first long-running harness skill extracted specifically for autonomous multi-session coding.

### 0.7.3 - 2026-04-23

Long-running agent harness hardening patch.

Includes:

- Strengthened `specification/LONG_RUNNING_AGENT.md`.
- Added regression sentinel rules: verify 1-2 already passing core paths before new work.
- Added stricter task-source-of-truth rules: do not delete or weaken tasks/tests; only update status/evidence by default.
- Added initializer-agent vs coding-agent role split.
- Added stronger browser verification and command allowlist guidance.

Notes:

- This patch focuses on preventing silent regressions and task-list corruption in long autonomous runs.

### 0.7.2 - 2026-04-23

Unified prompt library alignment patch.

Includes:

- Expanded `PROMPTS.zh-CN.md` into the Chinese unified prompt library.
- Aligned `PROMPTS.zh-CN.md` with the five high-frequency entries from `QUICK_REFERENCE.zh-CN.md` and `USAGE.zh-CN.md`.
- Added reusable Chinese prompts for daily task start, task closeout, failure handling, Git abnormal state, dependency install failure, test/build failure, browser verification, human intervention, and SOP evolution.
- Lightly synchronized `PROMPTS.md` with the same reusable prompt structure.
- Updated quick reference, usage manual, file index, manifest, changelog, evolution history, Bash integrity checker, and package hashes.

Notes:

- `QUICK_REFERENCE.zh-CN.md` remains the shortest copy-paste entry.
- `PROMPTS.zh-CN.md` is now the full Chinese reusable prompt library.
- This is a patch release because it improves prompt consistency without changing templates, scripts, or target project initialization behavior.

### 0.7.1 - 2026-04-23

Usage quick reference and failure handling patch.

Includes:

- Added `QUICK_REFERENCE.zh-CN.md` as a one-page Chinese quick reference for high-frequency commands and prompts.
- Added a prominent five-scenario prompt index to `USAGE.zh-CN.md`: new project, existing project, daily task, session/model recovery, and long-running mode.
- Added failure handling to `PLAYBOOK.zh-CN.md` for initialization failure, Git issues, dependency install failure, test/build failure, browser verification failure, and human intervention.
- Updated README, file index, manifest, Bash integrity checker, changelog, and package hashes.

Notes:

- This is a patch release because it improves documentation usability without changing initialization behavior or target project templates.
- Failure handling rules intentionally require pause and handoff updates instead of hiding failures or lowering acceptance standards.

### 0.7.0 - 2026-04-23

Starter skills and evolution history release.

Includes:

- Added `EVOLUTION_HISTORY.zh-CN.md` to record package evolution rationale, adopted ideas, rejected ideas, and future evolution rules.
- Added starter skill: `skills/browser-runtime-verification`.
- Added starter skill: `skills/debugging-error-recovery`.
- Added starter skill: `skills/security-hardening`.
- Added starter skill: `skills/git-versioning-discipline`.
- Added starter skill: `skills/documentation-and-decision-records`.
- Added starter skill: `skills/frontend-ui-quality`.
- Updated skills index, README, file index, manifest, changelog, and package hashes.

Notes:

- The evolution history is intentionally narrative. It complements `CHANGELOG.md`, which remains the mechanical change log.
- Starter skills were adapted from the useful patterns in `agent-skills-main` and aligned with this package's `AGENTS.md`, `HANDOFF.md`, `WORK_REPORT.md`, `tasks.json`, and `docs/` workflow.
- The package does not mirror external repositories wholesale; only reusable, project-neutral workflows are absorbed.

### 0.6.0 - 2026-04-23

Package hash validation release.

Includes:

- Added `PACKAGE_HASHES.json` as the SHA256 hash manifest for package files.
- Added Windows hash refresh script: `scripts/update-package-hashes.ps1`.
- Added Linux/macOS hash refresh script: `scripts/update-package-hashes.sh`.
- Extended `scripts/test-package-integrity.ps1` to validate `PACKAGE_HASHES.json` against current files.
- Extended `scripts/test-package-integrity.sh` to validate hashes when `python3` is available.
- Updated README, usage manuals, file index, manifest, and changelog with hash update workflow.

Notes:

- Run the hash update script after intentional SOP package edits.
- Run package integrity checks before backing up or treating the SOP package as stable.
- This release was requested as `0.0.6`; it is recorded as `0.6.0` to preserve the existing semantic version sequence.

### 0.5.0 - 2026-04-23

Cross-platform manifest and integrity release.

Includes:

- Added `PACKAGE_MANIFEST.json` as the machine-readable package manifest.
- Added Windows package integrity checker: `scripts/test-package-integrity.ps1`.
- Added Linux/macOS Bash initialization script: `scripts/init-agent-project.sh`.
- Added Linux/macOS Bash takeover readiness checker: `scripts/test-takeover-readiness.sh`.
- Added Linux/macOS Bash package integrity checker: `scripts/test-package-integrity.sh`.
- Updated README, usage manuals, and file index with Windows and Linux/macOS commands.

Notes:

- Windows uses PowerShell scripts.
- Linux/macOS can use Bash scripts directly without installing PowerShell.
- Bash scripts should be run with `bash ./AI-Coding-Takeover-SOP/scripts/<script>.sh`; executable bits may need to be set after copying across filesystems.
- Package integrity checks should be run before backing up or treating the SOP package as a stable version.

### 0.4.0 - 2026-04-23

Initialization dry-run release.

Includes:

- Added `-DryRun` to `scripts/init-agent-project.ps1`.
- Dry-run previews target directory creation, takeover file creation, docs directory creation, docs file creation, full package copy, and Git initialization/config/status actions.
- Dry-run works even when the target path does not exist.
- Dry-run does not create directories, copy files, initialize Git, or change Git config.
- Updated README, usage manuals, and file index with dry-run commands.

Notes:

- Use this before touching existing projects, inherited projects, or projects with unknown local changes.
- This release remains compatible with the `0.3.0` readiness-check flow.

### 0.3.0 - 2026-04-23

Project takeover readiness release.

Includes:

- Added `scripts/test-takeover-readiness.ps1`.
- Checks required takeover files, recommended docs, AI workbook safety gates, task JSON shape, Git state, SOP package presence, safety specification availability, handoff/report fields, and common tracked sensitive-file patterns.
- Supports `-RequirePackage`, `-FailOnWarning`, and `-Json`.
- Initialization script now suggests running the readiness check after setup.
- Updated README, usage manuals, and file index with readiness-check commands.

Notes:

- The script is read-only against the target project.
- This release makes new-project intake, existing-project takeover, and model/tool recovery easier to verify before code edits.

### 0.2.1 - 2026-04-23

Safety entrypoint consolidation patch.

Includes:

- Marked `PERMISSIONS_AND_SAFETY.md` as the single authoritative safety and permission entrypoint.
- Added safety-spec references to engineering, long-running agent, Git, and review specifications.
- Added first-takeover startup directive to project agent templates.
- Added takeover preflight checks to the AI workbook template.
- Strengthened review checks for unfinished TODO/stub/mock-only logic.
- Added least-privilege, infrastructure-change, protected-branch, and external-leakage safety boundaries.

Notes:

- This release intentionally does not add a separate `SECURITY_BOUNDS.md`, because that would create duplicate authority.
- Existing `0.2.0` package structure remains compatible.

### 0.2.0 - 2026-04-23

Safety and acceptance hardening release.

Includes:

- Centralized permissions and safety specification.
- Explicit file and command permission boundaries.
- Security checklist and task acceptance gate.
- Human intervention triggers.
- Environment isolation rules.
- Structured task template fields for permission level, environment, human intervention, verification evidence, and commit requirements.
- Work report safety/permission audit section.

Notes:

- This release makes the SOP safer for existing-project takeover, model switching, and longer autonomous coding loops.
- The package remains backward-compatible with the `0.1.0` directory shape.

### 0.1.0 - 2026-04-23

Initial reusable AI coding takeover SOP package.

Includes:

- Package introduction and usage docs.
- Chinese README, introduction, usage manual, playbook, and file index.
- SOP package maintenance rules.
- Evolution protocol.
- Reusable prompts.
- Engineering, continuity, project docs, Git, long-running agent, and review specifications.
- Project initialization templates.
- PowerShell project initialization script.
- Skills directory and skill template.

Notes:

- This is the first stable local package shape.
- Future real-project use should drive refinements.
- All documents are living documents and may evolve.

## Next Version Candidates

Potential `0.23.0` improvements:

- Add the next tech-stack-specific skill (e.g., Next.js, Vue, or Supabase).
- Add built-in `tasks.schema.json` validation to readiness checks when a validator is available.
- Improve ENGINEERING_RULES.md "~100 lines" threshold to be language-aware or configurable.
- Add stricter bilingual sync metadata so intentionally language-specific files can be declared explicitly.
