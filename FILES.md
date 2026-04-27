# File Index

This document describes the purpose of every file and directory in `AI-Coding-Takeover-SOP`.

If you are opening this package for the first time, reading this file will quickly tell you what each file is for and when to use it.

## Top-Level Files

| File | Purpose | When to Read | When to Update |
| --- | --- | --- | --- |
| `README.md` | English quick entry. Describes what this package is and how to get started quickly. | First-time use, when introducing this package to others. | When quick-start methods, directory structure, or core descriptions change. |
| `README.zh-CN.md` | Chinese quick entry. | When Chinese documentation is preferred. | Keep in sync with `README.md` core content. |
| `QUICK_START.md` | English quick-start guide. Get an AI agent to take over your project in 5 minutes. | First-time users who want a minimal step-by-step guide. | When initialization flow or common commands change. |
| `QUICK_START.zh-CN.md` | Chinese quick-start guide. | Chinese first-time users. | Keep in sync with `QUICK_START.md`. |
| `QUICK_REFERENCE.md` | English one-page cheat sheet. Concentrates the most frequent initialization commands, takeover checks, prompt categories, and failure handling. | When you want to quickly copy English commands or prompts. | When high-frequency entry points, common prompts, or failure default flows change. |
| `QUICK_REFERENCE.zh-CN.md` | Chinese one-page cheat sheet. Concentrates the most frequent initialization commands, takeover checks, five prompt categories, and failure default handling. | When you want to quickly copy commands or prompts. | When high-frequency entry points, common prompts, or failure default flows change. |
| `SKILLS_USAGE.md` | English guide for when and how to load reusable skills. | When an agent or maintainer needs skill trigger rules and usage examples. | When skills are added, removed, renamed, or significantly changed. |
| `SKILLS_USAGE.zh-CN.md` | Chinese guide for when and how to load reusable skills. | Chinese skill usage reference. | Keep in sync with `SKILLS_USAGE.md`. |
| `INTRO.md` | English full introduction. Covers background, problems solved, core philosophy, and applicable scenarios. | When you want to understand why this SOP exists. | When package positioning, core philosophy, or applicable scenarios change. |
| `INTRO.zh-CN.md` | Chinese full introduction. Keep in sync with `INTRO.md`. | When Chinese introduction is needed. | Keep in sync with `INTRO.md` core content. |
| `USAGE.md` | English usage manual. Covers how to initialize a project, first-time execution, and daily usage. | When preparing to actually use this package. | When usage flows, commands, or prompts change. |
| `USAGE.zh-CN.md` | Chinese usage manual. | Chinese users preparing to use this package. | Keep core flows consistent with `USAGE.md`. |
| `PLAYBOOK.md` | English scenario-based operational manual. Covers flows for new projects, existing projects, task start, task completion, model switching, etc. All prompts are derived from `PROMPTS.md`. | When you don't know what to do in a specific scenario. | When new scenarios are added, flows are optimized, or prompts are improved. |
| `PLAYBOOK.zh-CN.md` | Chinese scenario-based operational manual. Keep in sync with `PLAYBOOK.md`. All prompts are derived from `PROMPTS.zh-CN.md`. | Chinese scenario-based operations. | Keep in sync with `PLAYBOOK.md`. |
| `SOP_AGENTS.md` | AI maintenance rules for the SOP package itself. | Before modifying the `AI-Coding-Takeover-SOP` package itself. | When package maintenance rules, evolution rules, or boundaries change. |
| `SOP_AGENTS.zh-CN.md` | Chinese version of `SOP_AGENTS.md`. | Chinese maintainers modifying the SOP package. | Keep core rules in sync with `SOP_AGENTS.md`. |
| `EVOLUTION.md` | SOP self-evolution rules. Describes what experiences can enter the SOP, how to abstract them, and how to add new skills. | When you want to feed project experience back into the SOP. | When evolution flows, skill standards, or沉淀 rules change. |
| `EVOLUTION.zh-CN.md` | Chinese version of self-evolution rules. | Chinese scenarios for沉淀 SOP experience. | Keep core rules in sync with `EVOLUTION.md`. |
| `PROMPTS.md` | English canonical prompt library. All English prompts in this package are derived from this file. | When you need English takeover, recovery, daily task, failure handling, handoff, or SOP evolution prompts. | When English prompts are optimized or synced with the Chinese prompt library. |
| `PROMPTS.zh-CN.md` | Chinese canonical prompt library. Covers 16+ prompt categories. All Chinese prompts in this package are derived from this file. | Chinese projects or Chinese AI sessions where you need to copy complete prompts. | When Chinese prompts are optimized. Prompts in other files are derived from this. |
| `PACKAGE_MANIFEST.json` | Machine-readable package manifest. Records version, capabilities, entry files, required files, required directories, and script examples. | Automated checks, backups, releases, or verifying package completeness. | When version, file structure, scripts, or capabilities change. |
| `PACKAGE_HASHES.json` | Package file SHA256 hash manifest. | Checking whether SOP package files were copied incorrectly, modified unexpectedly, or are inconsistent with the manifest. | After modifying any hash-tracked file, regenerate via `update-package-hashes` scripts. |
| `VERSION.md` | Version record. Tracks current version, versioning rules, release records, and next-version candidates. | When you need to know the current SOP package version or prepare a release/backup. | Update whenever a recognizable version is formed. |
| `VERSION.zh-CN.md` | Chinese version record. | Chinese users checking current version or release records. | Keep in sync with `VERSION.md`. |
| `CHANGELOG.md` | SOP package change log. | Reviewing SOP package evolution history. | Update after every SOP package modification. |
| `CHANGELOG.zh-CN.md` | Chinese change log. | Chinese users reviewing SOP evolution history. | Update after every SOP package modification. |
| `FILES.md` | This file. Describes the purpose of every file in the package. | When you want to quickly know what each file does. | When files or directories are added, removed, or renamed. |
| `FILES.zh-CN.md` | Chinese version of this file. | Chinese users wanting a file index. | Keep in sync with `FILES.md`. |
| `EVOLUTION_HISTORY.md` | English SOP package evolution history. Records version evolution, key tradeoffs, external material absorption, and discarded approaches. | Understanding why this SOP is designed this way, or when a future AI takes over maintaining this package. | When package evolution path, key decisions, external material absorption, or discarded approaches change. |
| `EVOLUTION_HISTORY.zh-CN.md` | Chinese SOP package evolution history. Keep in sync with `EVOLUTION_HISTORY.md`. | Chinese users reviewing evolution history. | Keep in sync with `EVOLUTION_HISTORY.md`. |
| `EVOLUTION_BACKLOG.md` | English SOP package evolution candidate pool. Records capabilities that are not yet in the main specification but may be adopted in the future. | Judging why an advanced capability hasn't entered the main spec yet, or planning next-phase evolution. | When adding, adjusting, adopting, or abandoning future candidate capabilities. |
| `EVOLUTION_BACKLOG.zh-CN.md` | Chinese SOP package evolution candidate pool. Keep in sync with `EVOLUTION_BACKLOG.md`. | Chinese users reviewing the candidate pool. | Keep in sync with `EVOLUTION_BACKLOG.md`. |

## Top-Level Directories

| Directory | Purpose | When to Read | When to Update |
| --- | --- | --- | --- |
| `specification/` | General specifications directory. Contains engineering rules, takeover recovery, long-running agents, Git, project documentation system, etc. | When you need to understand the details of a specific rule. | When general rules change. |
| `templates/` | Project and workspace initialization templates. Initialization scripts copy files from here based on scenario. | When you want to know what files a new project or workspace will generate. | When target project structure, workspace structure, or default templates change. |
| `scripts/` | Automation scripts directory. Contains Windows/Linux project initialization, workspace initialization, takeover pack generation/refresh, dry-run previews, takeover health checks, package integrity checks, and hash update scripts. | When you need one-click project/workspace initialization, refresh takeover packs for model/editor switching, preview initialization actions, check whether a project is ready for takeover, check SOP package integrity, or update hashes. | When initialization logic, preview output, takeover summary output, refresh triggers, check rules, Git, security checks, cross-platform scripts, or hash strategy change. |
| `skills/` | Reusable skill沉淀 directory. | When a workflow appears repeatedly across projects. | When adding or optimizing reusable AI workflows. |

## specification/ Directory

| File | Purpose |
| --- | --- |
| `README.md` | Description of the specification subdirectory. |
| `ENGINEERING_RULES.md` | General engineering rules constraining how AI develops, verifies, and delivers. |
| `AGENT_CONTINUITY.md` | Specification for mid-stream takeover, model switching, and session recovery. |
| `PROJECT_DOCS_SYSTEM.md` | Project-level `docs/00-10` documentation system specification. |
| `CONTEXT_RETRIEVAL.md` | Context layered retrieval, progressive disclosure, and long-term memory boundary specification. |
| `TAKEOVER_PACK.md` | Generative takeover pack specification. Defines `TAKEOVER_BRIEF.md`, `TAKEOVER_MANIFEST.json`, minimum read order, refresh triggers, and summary boundaries. |
| `WORKSPACE_CONFIG.md` | Workspace-level machine configuration specification. Defines `workspace.config.json`, workspace modes, Git profiles, and repository lists. |
| `WORKSPACE_INITIALIZATION.md` | Workspace-level initialization specification. Clarifies when workspace-level documents are needed, which files are created by default, and boundaries for future workspace initialization scripts. |
| `MULTI_PROJECT_WORKSPACE.md` | Multi-project workspace, independent repositories, and frontend/backend split-repo system takeover specification. |
| `GIT_PROJECT_SETUP.md` | Git initialization, configuration, commit, and remote repository rules. |
| `HANDOFF_PATTERNS.md` | Standard task handoff, QA rejection, escalation, phase gates, sprint, and incident transfer patterns. |
| `PERMISSIONS_AND_SAFETY.md` | Permission boundaries, security checks, acceptance gates, human intervention, and environment isolation rules. |
| `LONG_RUNNING_AGENT.md` | Long-running AI development system specification. |
| `Ai-Coding-Sop.md` | General AI coding collaboration SOP original document. Suitable for first-time project setup or specification adjustment reference. |
| `PROJECT_AGENTS_TEMPLATE.md` | Project-level `AGENTS.md` description template. |
| `SUBAGENT_TEMPLATE.md` | Reusable subagent template. |
| `WORKSPACE_PROJECT_MAP_TEMPLATE.md` | Workspace project map template. |
| `SYSTEM_RELATION_TEMPLATE.md` | Multi-repo system relation template. |
| `HANDOFF_TEMPLATE.md` | `HANDOFF.md` template. |
| `WORK_REPORT_TEMPLATE.md` | `WORK_REPORT.md` template, including work items, verification records, risks, and security/permission audits. |
| `SPEC_TEMPLATE.md` | Project/feature specification template. |
| `PLAN_TEMPLATE.md` | Task breakdown template. |
| `TASKS_TEMPLATE.json` | `tasks.json` template, including tasks, acceptance, verification evidence, permission levels, environments, human intervention, and commit requirements. |
| `PROGRESS_TEMPLATE.md` | `progress.md` template. |
| `REVIEW_CHECKLIST.md` | Review and pre-launch checklist. |
| `SOURCE_DOCS_ANALYSIS.md` | Source document analysis specification. Defines analysis rules, storage location (`docs/source/`), analysis summary format, and two-phase confirmation protocol. |
| `CHANGE_IMPACT_ANALYSIS.md` | Change impact analysis specification. Defines the static analysis flow that must be executed before modifying core logic: search callers, locate affected API contracts and related tests, output impact report, and only begin code changes after passing the gate. |
| `tasks.schema.json` | `tasks.json` JSON Schema validation rules, for automated validation of whether task file format conforms to specification. |
| `COMMAND_ALLOWLIST_TEMPLATE.md` | Command allowlist template. Used for designing deny-by-default, parameter-level validation, command splitting, and test cases. |

## templates/ Directory

These files are copied into the target project by `scripts/init-agent-project.ps1`.

| File/Directory | Copied To Target Project As | Purpose |
| --- | --- | --- |
| `templates/AGENTS.md` | `AGENTS.md` | Target project AI entry rules. |
| `templates/WORKSPACE_AGENTS.md` | `AGENTS.md` | Workspace-level `AGENTS.md` template, copied on demand during workspace initialization only. |
| `templates/HANDOFF.md` | `HANDOFF.md` | Model/tool switching and session recovery handoff state. |
| `templates/WORK_REPORT.md` | `WORK_REPORT.md` | Human-facing work item report, including security/permission audit section. |
| `templates/tasks.json` | `tasks.json` | Long-running agent task queue, including acceptance gates, permission levels, environments, and human intervention fields. |
| `templates/progress.md` | `progress.md` | Long-running agent turn-by-turn log. |
| `templates/.env.example` | `.env.example` | Safe environment variable example template; never stores real secrets. |
| `templates/docs/00_AI_WORKBOOK.md` | `docs/00_AI_WORKBOOK.md` | Target project AI session startup entry. |
| `templates/docs/01_PRODUCT_SPEC.md` | `docs/01_PRODUCT_SPEC.md` | Product specification. |
| `templates/docs/02_REQUIREMENTS.md` | `docs/02_REQUIREMENTS.md` | Requirements specification. |
| `templates/docs/03_TECH_DESIGN.md` | `docs/03_TECH_DESIGN.md` | Technical design. |
| `templates/docs/04_API_SPEC.md` | `docs/04_API_SPEC.md` | API / tool contract specification. |
| `templates/docs/05_DATA_MODEL.md` | `docs/05_DATA_MODEL.md` | Data model. |
| `templates/docs/06_PROGRESS.md` | `docs/06_PROGRESS.md` | Project progress. |
| `templates/docs/07_CHANGELOG.md` | `docs/07_CHANGELOG.md` | Project change log. |
| `templates/docs/08_TECH_NOTES.md` | `docs/08_TECH_NOTES.md` | Technical decisions and issue records. |
| `templates/docs/09_DEPLOY_GUIDE.md` | `docs/09_DEPLOY_GUIDE.md` | Deployment guide. |
| `templates/docs/10_GIT_WORKFLOW.md` | `docs/10_GIT_WORKFLOW.md` | Git workflow. |
| `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md` | `docs/WORKSPACE_PROJECT_MAP.md` | Workspace-level project map template, copied by workspace initialization script. |
| `templates/ci-cd/github-actions.yml` | `.github/workflows/sop-checks.yml` (copy manually) | GitHub Actions CI/CD pipeline template for SOP quality checks. |
| `templates/ci-cd/gitlab-ci.yml` | `.gitlab-ci.yml` (copy manually) | GitLab CI/CD pipeline template for SOP quality checks. |
| `templates/ci-cd/README.md` | Documentation for CI/CD templates. |

## scripts/ Directory

| File | Purpose |
| --- | --- |
| `scripts/init-agent-project.ps1` | Initialize target project AI takeover files. Optionally copies full SOP package, initializes Git, copies source documents (`-SourceDocs`), and supports `-DryRun` for preview-only mode. |
| `scripts/init-agent-workspace.ps1` | Initialize workspace-level files. Always creates `workspace.config.json`, and depending on `WorkspaceMode` may create workspace map, `AGENTS.md`, `docs/systems/`, and workspace Git. |
| `scripts/test-workspace-readiness.ps1` | Read-only check whether workspace layer has stable takeover conditions. Covers `workspace.config.json`, workspace mode, workspace files, repo paths, Git profiles, repo-local Git identity, and system documents. |
| `scripts/generate-takeover-pack.ps1` | Generate project-level or workspace-level takeover pack, outputting `TAKEOVER_BRIEF.md` and `TAKEOVER_MANIFEST.json` for quick handoff to Gemini, Claude, Codex, and different IDEs. |
| `scripts/refresh-takeover-pack.ps1` | First runs project-level or workspace-level readiness checks, then refreshes the takeover pack according to trigger scenarios such as `task_closeout`, `model_switch`, `workspace_check`. |
| `scripts/test-takeover-readiness.ps1` | Read-only check whether target project has AI takeover conditions. Covers required files, Git, task fields, security specifications, and sensitive file risks. |
| `scripts/test-package-integrity.ps1` | Check SOP package integrity on Windows / PowerShell. |
| `scripts/update-package-hashes.ps1` | Recalculate `PACKAGE_HASHES.json` from manifest on Windows / PowerShell. |
| `scripts/test-bilingual-sync.ps1` | Check consistency between `.zh-CN.md` and `.md` file pairs, including timestamp drift and section structure mismatches. |
| `scripts/test-link-validity.ps1` | Scan all Markdown files for internal links and verify target file existence. |
| `scripts/test-integration.ps1` | Run package quality checks and optional target-project readiness checks sequentially. Uses `PackagePath` for SOP package QA and `TargetPath` for project takeover readiness. |
| `scripts/init-agent-project.sh` | Linux/macOS / Bash target project initialization. Supports `--copy-package`, `--init-git`, `--source-docs`, `--dry-run`. |
| `scripts/init-agent-workspace.sh` | Linux/macOS / Bash workspace-level file initialization. Supports `--workspace-mode`, `--create-workspace-agents`, `--create-systems-dir`, `--init-git`, `--dry-run`. |
| `scripts/test-workspace-readiness.sh` | Linux/macOS / Bash read-only workspace layer takeover condition check. |
| `scripts/generate-takeover-pack.sh` | Linux/macOS / Bash project-level or workspace-level takeover pack generation. Requires `python3` by default. |
| `scripts/refresh-takeover-pack.sh` | Linux/macOS / Bash readiness check first, then refresh takeover pack by trigger scenario. Requires `python3` by default. |
| `scripts/test-takeover-readiness.sh` | Linux/macOS / Bash read-only target project takeover condition check. |
| `scripts/test-package-integrity.sh` | Linux/macOS / Bash SOP package integrity check. |
| `scripts/update-package-hashes.sh` | Linux/macOS / Bash recalculate `PACKAGE_HASHES.json` from manifest. |
| `scripts/test-bilingual-sync.sh` | Linux/macOS / Bash bilingual sync check. |
| `scripts/test-link-validity.sh` | Linux/macOS / Bash link validity check. |
| `scripts/test-integration.sh` | Linux/macOS / Bash integration test runner. Uses `--package-path` for SOP package QA and optional `--target-path` for project takeover readiness. |

Common commands:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project
```

Preview initialization:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
```

Copy full SOP package:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage
```

Initialize with Git:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

Check takeover health:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

Run integration test suite:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-integration.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS initialization and checks:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
bash ./AI-Coding-Takeover-SOP/scripts/test-workspace-readiness.sh --workspace-path ./Code
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project
bash ./AI-Coding-Takeover-SOP/scripts/test-package-integrity.sh --package-path ./AI-Coding-Takeover-SOP
bash ./AI-Coding-Takeover-SOP/scripts/update-package-hashes.sh --package-path ./AI-Coding-Takeover-SOP
bash ./AI-Coding-Takeover-SOP/scripts/test-integration.sh --target-path ./your-project
```

Initialize workspace layer:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

Preview workspace initialization:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

Check workspace takeover health:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

Refresh project or workspace takeover pack:

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger task_closeout
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger model_switch
```

## skills/ Directory

| File/Directory | Purpose |
| --- | --- |
| `skills/README.md` | Describes how to accumulate skills. |
| `skills/_template/SKILL.md` | New skill template. |
| `skills/browser-runtime-verification/SKILL.md` | Browser runtime verification skill. |
| `skills/debugging-error-recovery/SKILL.md` | Systematic debugging and error recovery skill. |
| `skills/security-hardening/SKILL.md` | Security hardening skill. |
| `skills/git-versioning-discipline/SKILL.md` | Git versioning discipline skill. |
| `skills/documentation-and-decision-records/SKILL.md` | Documentation and decision records skill. |
| `skills/frontend-ui-quality/SKILL.md` | Frontend UI quality skill. |
| `skills/autonomous-coding-loop/SKILL.md` | Long-running autonomous coding loop skill. |
| `skills/command-allowlist-safety/SKILL.md` | Command allowlist safety skill. |
| `skills/spec-plan-from-source-docs/SKILL.md` | Source document analysis skill. Automatically generates SPEC, PLAN, and tasks.json from product/design documents. |
| `skills/database-migration/SKILL.md` | Database migration skill. Safe schema migrations, versioning, rollback, data integrity, and zero-downtime strategies. |
| `skills/api-version-management/SKILL.md` | API version management skill. Breaking/non-breaking change management, deprecation policies, and client migration guides. |
| `skills/laravel-filament-takeover/SKILL.md` | Laravel + Filament takeover skill. Startup reading order, runtime checks, service boundaries, migration safety, and admin-panel review workflow. |
| `skills/memory-augmented-coding/SKILL.md` | Memory-augmented coding skill. Local-first session memory, supersede-not-delete history, and structured handoff state. |
| `skills/skill-quality-evaluator/SKILL.md` | Skill quality evaluator. Scores and optimizes `SKILL.md` files with an 8-dimension rubric. |

When a workflow appears repeatedly across projects, it can be沉淀 as a skill.

Examples:

- Taking over a Laravel project.
- Fixing browser E2E environments.
- Configuring Supabase.
- Debugging auth/session.
- Auditing AI tool schemas.

## Recommended Reading Order

First-time exploration:

1. `README.md`
2. `QUICK_START.md`
3. `QUICK_REFERENCE.md`
4. `INTRO.md`
5. `USAGE.md`
6. `PLAYBOOK.md`

Preparing to take over a project:

1. `QUICK_REFERENCE.md`
2. `USAGE.md`
3. `PLAYBOOK.md`
4. `templates/AGENTS.md`

Preparing to maintain the SOP package:

1. `SOP_AGENTS.md`
2. `EVOLUTION.md`
3. `EVOLUTION_HISTORY.md`
4. `EVOLUTION_BACKLOG.md`
5. `FILES.md`
6. `CHANGELOG.md`

## Maintenance Rules

When adding, removing, or renaming any top-level file, directory, template, script, or skill, you must同步 update:

- `FILES.md`
- `FILES.zh-CN.md`
- `VERSION.md`
- `VERSION.zh-CN.md`
- `README.md`, if entry descriptions are affected
- `README.zh-CN.md`, if Chinese entry descriptions are affected
- `CHANGELOG.md`
- `CHANGELOG.zh-CN.md`
- `PACKAGE_MANIFEST.json`
- `PACKAGE_HASHES.json`, generated via `scripts/update-package-hashes.ps1` or `scripts/update-package-hashes.sh`

After modifications, it is recommended to run:

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```
