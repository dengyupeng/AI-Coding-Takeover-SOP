# Changelog

## 2026-04-28 (0.21.1)

- Rewrote and cleaned the Chinese entry manuals `README.zh-CN.md`, `QUICK_START.zh-CN.md`, and `QUICK_REFERENCE.zh-CN.md` to remove visible old-encoding corruption.
- Rewrote and cleaned the Chinese skills/index/version chain in `SKILLS_USAGE.zh-CN.md`, `FILES.zh-CN.md`, `VERSION.zh-CN.md`, and `CHANGELOG.zh-CN.md`.
- Synced `VERSION.md`, `PACKAGE_MANIFEST.json`, and `PACKAGE_HASHES.json` for the Chinese documentation cleanup patch.

## 2026-04-28 (0.21.0)

- Added `skills/laravel-filament-takeover` as the first stack-specific takeover skill, covering Laravel entrypoints, Filament resource tracing, auth/policy checks, queue awareness, and migration safety.
- Cleaned visible encoding noise in high-traffic English docs such as `README.md`, `QUICK_START.md`, and `FILES.md` so the package entry manuals are readable without manual cleanup.
- Updated skill indexes, evolution docs, package manifest, and hashes to register the new capability.

## 2026-04-27 (0.20.1)

- Fixed `scripts/test-integration.ps1` and `.sh` so package QA and target-project readiness no longer share one ambiguous path.
- Fixed integration test JSON mode so it emits parseable JSON without progress text.
- Added English `QUICK_REFERENCE.md` and `SKILLS_USAGE.md` counterparts.
- Registered `skill-quality-evaluator` in `skills/README.md`, file indexes, and package manifest.
- Fixed project initialization to copy `templates/.env.example`, matching readiness expectations.
- Hardened `scripts/refresh-takeover-pack.ps1` sensitive-content scanning: it now avoids interactive prompts, skips heavy/generated directories, and can fail explicitly with `-FailOnSensitiveContent`.
- Reduced false-positive QA warnings: missing Bash is advisory unless `-RequireBash` is used, and bilingual section drift is advisory unless strict structure mode is enabled.
- Refined `autonomous-coding-loop` and `frontend-ui-quality` skills to stay tool-agnostic and domain-sensitive.
- Bumped package version to `0.20.1`.

## 2026-04-26 (0.20.0)

- Added **`memory-augmented-coding` skill**: local-first memory management inspired by OpenChronicle. Includes supersede-not-delete history, structured frontmatter for docs, session-aware context logging, and optional MCP query interface.
- Updated **`documentation-and-decision-records` skill**: added supersede-not-delete method for decision history tracking. Old decisions are marked `~~old text~~` with `#superseded-by:YYYYMMDD-HHMM-{6-char-hex}` tag, not deleted.
- Updated **`HANDOFF.md` template**: added YAML frontmatter with placeholder comments, and structured session log section.
- Updated **`skills/README.md`**: added `memory-augmented-coding` to current skills list.
- Updated **`PACKAGE_MANIFEST.json`**: added `memory-augmented-coding` to `required_directories` and `required_files`; added capabilities `memory_augmented_coding`, `supersede_not_delete_history`, `structured_frontmatter_docs`, `session_aware_context_logging`.
- Added **`scripts/bump-version.ps1`**: atomically bumps version across PACKAGE_MANIFEST.json, CHANGELOG.md, and PACKAGE_HASHES.json. Prevents version mismatch.
- Fixed **self-review defects**: unified timestamp format to ISO-8601 with `+08:00` timezone; fixed Supersede-Not-Delete ID format description (`{id}` → `{6-char-hex}`); simplified MCP section in `memory-augmented-coding/SKILL.md` to placeholder (removed unimplemented interface details); added frontmatter placeholder comments in `HANDOFF.md` template.
- Updated **`PACKAGE_HASHES.json`**: ran `scripts/update-package-hashes.ps1` to rehash all files.
- Bumped package version to `0.20.0`.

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
- [DOCS] Added historical-reference header to `specification/AI-Coding-Sop.md` with pointer to current authoritative specifications.
- [FIX] Aligned task completion gate checklist in `specification/PERMISSIONS_AND_SAFETY.md` with `templates/AGENTS.md` (added verification evidence and permission boundary review items).
- [FIX] Registered `specification/tasks.schema.json` in `PACKAGE_MANIFEST.json` required files and capabilities, and in `FILES.zh-CN.md`.
- Updated `PACKAGE_MANIFEST.json`, `FILES.zh-CN.md`, and both CHANGELOG files.
- [FIX] Created missing English versions: `INTRO.md`, `PLAYBOOK.md`, `EVOLUTION_BACKLOG.md`, `EVOLUTION_HISTORY.md` — bringing full language coverage for the intro, playbook, evolution backlog, and evolution history documents that previously only existed in Chinese.
- [FIX] Elevated `PROMPTS.md` and `PROMPTS.zh-CN.md` to canonical prompt authority status. Added 4 missing prompt categories (Bug Fix Flow, Pre-Launch Checklist, SOP Package in Project Root, Model Switch Handoff) to both files, ensuring complete coverage. Added cross-reference notes in `QUICK_REFERENCE.zh-CN.md` and `PLAYBOOK.zh-CN.md` pointing to `PROMPTS` as canonical source.
- [FIX] Clarified `HANDOFF.md` vs `progress.md` boundary in `specification/AGENT_CONTINUITY.md` section 3.2 and section 5: `HANDOFF.md` is the project-level summary state, `progress.md` is the turn-level log. Changed "or" to "and when applicable" to avoid the two being confused as interchangeable.
- Updated both CHANGELOG files.
- [FIX] Resolved conflict between `tasks.schema.json` and `LONG_RUNNING_AGENT.md`: added `completed_at` field to schema to allow runtime completion timestamps as documented in the long-running agent specification.
- [FIX] Added missing `ENGINEERING_RULES.md` reference to `templates/AGENTS.md` to match `specification/PROJECT_AGENTS_TEMPLATE.md`, ensuring initialized projects have access to implementation and testing rules.
- [FIX] Replaced real personal information in `specification/WORKSPACE_CONFIG.md` example with generic placeholders to prevent accidental exposure of author credentials.
- [FIX] Unified context conflict priority order between `specification/CONTEXT_RETRIEVAL.md` and `specification/AGENT_CONTINUITY.md`: both now use the same 7-level hierarchy including `HANDOFF.md` at level 4.
- [FIX] Replaced hardcoded Windows paths (`E:\2026\Code\...`) in `specification/SYSTEM_RELATION_TEMPLATE.md` and `specification/WORKSPACE_PROJECT_MAP_TEMPLATE.md` with generic `/path/to/...` placeholders.
- [FIX] Enhanced `scripts/test-takeover-readiness.ps1` and `scripts/test-takeover-readiness.sh` with runtime field format validation (ISO 8601 check for `completed_at`) and informational message about external JSON Schema validation tools.
