# Usage Manual

This manual explains how to use AI-Coding-Takeover-SOP on a new or existing coding project.

## Core Idea

AI-Coding-Takeover-SOP is copied into or used against a project so an AI coding agent can take over safely.

The system assumes:

- The AI may lose conversation context.
- The model/tool may change.
- The project may be inherited halfway through.
- Work must be recoverable through files and Git, not memory.
- All documents evolve as the workflow improves.

## AGENTS File Layers

There are three AGENTS-style files, and they have different responsibilities.

### 1. Workspace `AGENTS.md`

Example:

```text
E:\2026\Code\AGENTS.md
```

Purpose: tells agents in the current workspace where the SOP package lives.

This file is workspace-local. It is not the reusable project template.

### 2. SOP Package `SOP_AGENTS.md`

Path:

```text
AI-Coding-Takeover-SOP/SOP_AGENTS.md
```

Purpose: governs how agents maintain and evolve the SOP package itself.

Use it when editing this package.

### 3. Project Template `templates/AGENTS.md`

Path:

```text
AI-Coding-Takeover-SOP/templates/AGENTS.md
```

Purpose: copied into the target project root as:

```text
your-project/AGENTS.md
```

This is the project-level AI entrypoint used for actual project takeover.

Short version:

```text
workspace AGENTS.md     -> current workspace entrypoint
SOP_AGENTS.md           -> maintain this SOP package
templates/AGENTS.md     -> copied into projects
```

## Recommended Modes

### Mode G: Config-Driven Bootstrap Takeover

Use this when you want the operator to configure takeover once, then initialize and prepare the first takeover state with a single command.

Read `FIRST_README.md` first if the operator needs a scenario-by-scenario placement and command matrix.

This mode is the takeover bridge:

```text
start-takeover -> new-takeover-config -> takeover.config.json -> takeover.ps1 -> TAKEOVER_SETUP.md
```

#### Directory Rules

| Scenario | SOP package location | Config location | Command location |
| --- | --- | --- | --- |
| Single target project from a workspace | workspace root | workspace root | workspace root |
| Package copied into one project | project root under `AI-Coding-Takeover-SOP/` | project root | project root |
| Multi-project workspace | workspace root | workspace root or `configs/` | workspace root |
| Mixed workspace with multiple independent targets | workspace root | one config file per target | workspace root |

Operational rules:

- The command runs relative to the current directory.
- The default config file is `./takeover.config.json`.
- The real destination is always `target_path` inside the config.
- When you manage multiple targets, keep separate config files such as `backend.takeover.json` and `frontend.takeover.json`.

1. Default path: run the one-command bridge:

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./your-project
```

2. Wizard path: omit parameters and answer only the minimal prompts:

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

Wizard question set:

1. scenario
2. target project path
3. source docs path, only for `source_docs_project`

Git and bootstrap options stay on defaults in wizard mode. Use advanced flags only when you intentionally need to override them.

3. If you want to generate config without executing takeover yet, use the lower-level generator:

```powershell
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1 -Preset existing_project -TargetPath E:\2026\Code\your-project
```

Common variants:

```powershell
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1 -Preset new_project -TargetPath E:\2026\Code\greenfield
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1 -Preset source_docs_project -TargetPath E:\2026\Code\your-project -SourceDocsPath E:\2026\Docs\your-project
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1 -Preset existing_project -TargetPath E:\2026\Code\api -OutputPath .\configs\api.takeover.json
```

4. Review or edit these fields before bootstrapping when needed:

- `target_path`: project root to initialize
- `scenario`: `new_project`, `existing_project`, or `source_docs_project`
- `copy_package`: whether to copy the full SOP package into the target project
- `init_git`: whether to initialize Git if missing
- `source_docs_path`: where product/design docs live before bootstrap
- `source_docs_markdown_required`: whether Markdown should be treated as the preferred durable format
- `git.user_name` / `git.user_email`: local repo identity fallback values
- `bootstrap.*`: whether to write `TAKEOVER_SETUP.md`, run readiness, and refresh takeover pack

Use `templates/takeover.config.example.json` only when you want to hand-edit from scratch instead of starting from a preset.

5. Run the bootstrap command directly only when you intentionally want to split generation from execution:

```powershell
.\AI-Coding-Takeover-SOP\takeover.ps1
```

Linux/macOS:

```bash
bash ./AI-Coding-Takeover-SOP/takeover.sh
```

If you want a non-default config file:

```powershell
.\AI-Coding-Takeover-SOP\takeover.ps1 .\configs\backend.takeover.json
```

```bash
bash ./AI-Coding-Takeover-SOP/takeover.sh ./configs/backend.takeover.json
```

What this adds on top of `init-agent-project`:

- generates `TAKEOVER_SETUP.md` in the target project root
- records the scenario and takeover-mode rules in a first-read project doc
- copies configured source docs into `docs/source/`
- optionally sets local Git identity if missing
- runs readiness
- refreshes takeover pack

`TAKEOVER_SETUP.md` is meant to remove the need for a separate operator prompt whose only purpose is to explain the scenario. The agent should infer startup mode from project files.

### Workspace Layer: Initialize A Workspace

Use this when one directory contains multiple projects and you want workspace-level routing files without creating project-level `docs/00-10`.

Windows / PowerShell:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

Preview first without writing files:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

Linux/macOS / Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir
```

This always creates:

```text
workspace.config.json
```

Mode defaults then decide the rest:

```text
single_project               -> workspace.config.json
multi_project_independent    -> workspace.config.json + docs/WORKSPACE_PROJECT_MAP.md
multi_project_systems        -> workspace.config.json + AGENTS.md + docs/WORKSPACE_PROJECT_MAP.md + docs/systems/
```

Optional switches can still force:

```text
AGENTS.md
docs/systems/
```

It does not create project-level `HANDOFF.md`, `WORK_REPORT.md`, `tasks.json`, `progress.md`, or `docs/00-10`.

After editing `workspace.config.json`, verify the workspace layer before entering child repos:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

Linux/macOS:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-workspace-readiness.sh --workspace-path ./Code
```

The workspace readiness check covers `workspace.config.json`, workspace mode consistency, required workspace files, repo paths, Git profile references, repo-local Git identity, system docs, and misplaced project-level docs at the workspace root.

Before task closeout, model/editor switching, or a workspace-level handoff, prefer refreshing the takeover pack so readiness is checked first and the next AI reads only the minimum necessary context:

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger task_closeout
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger model_switch
```

Linux/macOS:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger task_closeout
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./Code --focus-repo your-project --trigger model_switch
```

Default output:

```text
takeover-pack/TAKEOVER_BRIEF.md
takeover-pack/TAKEOVER_MANIFEST.json
```

If you want to trust an existing pack after later edits or commits, check freshness first:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-pack-freshness.sh --target-path ./your-project
```

Recommended handoff order for the next AI:

1. Read `TAKEOVER_BRIEF.md`.
2. Follow the `read_order` from `TAKEOVER_MANIFEST.json`.

Use the lower-level generator only when you intentionally want to skip readiness checks or build the pack inside another automation layer:

```powershell
.\AI-Coding-Takeover-SOP\scripts\generate-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project
```

### Mode A: Initialize A Project From Outside

Use this when `AI-Coding-Takeover-SOP` lives in a parent workspace and you want to initialize a target project.

Windows / PowerShell:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project
```

Preview first without writing files:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -DryRun
```

Linux/macOS / Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project
```

This creates:

```text
AGENTS.md
HANDOFF.md
WORK_REPORT.md
tasks.json
progress.md
docs/00_AI_WORKBOOK.md
docs/01_PRODUCT_SPEC.md
...
docs/10_GIT_WORKFLOW.md
```

### Mode B: Copy The Whole Package Into A Project

Use this when the target project should carry its own full SOP package.

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage
```

Linux/macOS / Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package
```

The target project will contain:

```text
AI-Coding-Takeover-SOP/
AGENTS.md
HANDOFF.md
WORK_REPORT.md
tasks.json
progress.md
docs/
```

> **Note**: `-CopyPackage` copies the entire SOP package including `PACKAGE_HASHES.json`. If you later modify SOP files inside the project, run `scripts/update-package-hashes` within the copied package to keep hashes in sync, or run `scripts/test-package-integrity` against the original package outside the project. The copied `PACKAGE_HASHES.json` reflects the hash state at copy time.

### Mode C: Initialize Git Too

Use this for new projects or old projects that need Git setup.

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

Linux/macOS / Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
```

The script checks/sets project-level Git user config if missing.

Add `-DryRun` / `--dry-run` to preview directory creation, file copy, package copy, and Git initialization actions without changing the target project:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --dry-run
```

### Mode C2: Initialize With Source Documents

Use this when you have product/feature design documents (PRD, product spec, feature design, API contracts, user stories, etc.) and want the AI to analyze them, generate a structured plan, and execute tasks after human confirmation.

Windows / PowerShell:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -SourceDocs C:\path\to\design-docs
```

Linux/macOS / Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --source-docs /path/to/design-docs
```

This copies all files from the specified path into `docs/source/` inside the target project. After initialization, use the source document analysis prompt:

```text
This is a new project with product/design documents in docs/source/.
Read AGENTS.md and docs/00_AI_WORKBOOK.md first. Do not edit application code.
Then read all files in docs/source/.
If AI-Coding-Takeover-SOP/skills/spec-plan-from-source-docs/SKILL.md exists, read it and follow its process.
Otherwise:
1. Analyze all source documents, produce docs/source/ANALYSIS_SUMMARY.md.
2. Draft SPEC.md from the analysis. Mark gaps with [NEEDS CLARIFICATION].
3. Present the SPEC draft, assumptions, and open questions. Wait for confirmation.
4. After confirmation, draft PLAN.md (small tasks, verifiable, single-session each).
5. Present the PLAN draft. Wait for confirmation.
6. After confirmation, generate tasks.json, populate docs/01-03, update HANDOFF.md and WORK_REPORT.md, commit.
Wait for my confirmation at each gate before proceeding.
```

The skill follows a two-gate confirmation protocol: SPEC gate (verify the AI's interpretation of your documents) and PLAN gate (verify the task breakdown). No tasks are generated until both gates pass. See `specification/SOURCE_DOCS_ANALYSIS.md` and `skills/spec-plan-from-source-docs/SKILL.md` for the full process.

### Mode D: Check Takeover Readiness

Use this before first takeover, existing-project intake, or model/tool recovery.

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

Require the full SOP package to be copied into the target project:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project -RequirePackage
```

Emit JSON for automation:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project -Json
```

The check covers required takeover files, workbook safety gates, task JSON shape, Git state, safety specification availability, handoff/report fields, and common tracked sensitive-file patterns.

Exit codes:

- `0`: ready, or ready with warnings.
- `1`: errors found. With `-FailOnWarning`, warnings also return `1`.

Linux/macOS equivalent:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project --json
```

### Mode E: Check Package Integrity

Use this before backing up, copying, or treating the SOP package as a stable version.

Windows / PowerShell:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

Linux/macOS / Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-package-integrity.sh --package-path ./AI-Coding-Takeover-SOP
```

The integrity check covers `PACKAGE_MANIFEST.json`, required files/directories, version sync, JSON templates, script syntax, and duplicate safety-entrypoint risks.

### Mode F: Update Package Hashes

After changing SOP docs, templates, scripts, or the manifest, refresh `PACKAGE_HASHES.json`.

Windows / PowerShell:

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

Linux/macOS / Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/update-package-hashes.sh --package-path ./AI-Coding-Takeover-SOP
```

Recommended release flow:

```text
edit SOP -> update VERSION/CHANGELOG/FILES -> run update-package-hashes -> run test-package-integrity
```

## First AI Prompt After Initialization

Use this after files are created:

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md. Do not edit code yet.
Check HANDOFF.md, WORK_REPORT.md, docs/06_PROGRESS.md, docs/08_TECH_NOTES.md,
git status, and recent commits.
Produce a takeover summary: current stage, tech stack, uncommitted changes,
risks, blockers, and the safest next task.
```

If you initialized with `--source-docs` / `-SourceDocs`, use the source document analysis prompt from Mode C2 instead.

## First Run After Copying The SOP Package Into A Project

If the project already contains:

```text
your-project/
  AI-Coding-Takeover-SOP/
```

do not ask the AI to edit code immediately. First ask it to initialize takeover state.

Step 1:

```text
This project root already contains AI-Coding-Takeover-SOP.
Read AI-Coding-Takeover-SOP/USAGE.md and AI-Coding-Takeover-SOP/README.md.
Do not edit application code.
Check whether AGENTS.md, HANDOFF.md, WORK_REPORT.md, tasks.json, progress.md,
and docs/00-10 exist in this project.
Report missing takeover files and propose an initialization plan.
```

Step 2:

```text
Using AI-Coding-Takeover-SOP/templates/, create missing takeover files:
AGENTS.md, HANDOFF.md, WORK_REPORT.md, tasks.json, progress.md, and docs/00-10.
Do not overwrite existing files. If a file exists, explain the difference and ask before merging.
Then check git status and report what was created.
```

Or run:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath .
```

Step 3:

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md. Do not edit code yet.
Check HANDOFF.md, WORK_REPORT.md, docs/06_PROGRESS.md, docs/08_TECH_NOTES.md,
git status, and the latest 5 commits.
Produce a takeover summary: project type, tech stack, current phase,
uncommitted changes, risks, blockers, and the safest next task.
```

Only after this summary is clear should the AI start implementation.

## Daily AI Session Startup

For normal sessions:

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md.
Restore context from HANDOFF.md and docs/06_PROGRESS.md.
Report current phase, recent work, blockers, and the safest next task.
```

## Completing A Task

Every completed task should update:

- `HANDOFF.md`
- `WORK_REPORT.md`
- `progress.md`, if using long-running mode
- `tasks.json`, if using long-running mode
- `docs/06_PROGRESS.md`, when project progress changes
- `docs/07_CHANGELOG.md`, when behavior/docs/config changed
- `docs/08_TECH_NOTES.md`, when a decision/risk/fix matters later
- Git commit history

Before task closeout, model switching, or workspace handoff, consider refreshing the takeover pack:

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger task_closeout
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger task_closeout
```

## Long-Running Mode

For autonomous multi-session coding:

1. Break work into small tasks in `tasks.json`.
2. Each AI session picks one pending unblocked task.
3. The AI implements, verifies, updates state files, commits, and exits.
4. The next session starts fresh and reads state from files.

Useful prompt:

```text
Read AGENTS.md, HANDOFF.md, tasks.json, progress.md, and docs/06_PROGRESS.md.
Pick the next pending unblocked task.
Implement only that task, verify it, update records, commit, and report the commit hash.
```

## Evolving The SOP

All documents evolve.

When a project teaches a reusable lesson:

1. Record project-specific details in the project, not in the SOP package.
2. Extract the reusable principle.
3. Update the smallest relevant SOP file.
4. If it is a repeatable workflow, add a skill under `skills/`.
5. Update `CHANGELOG.md`.

Do not add secrets, client data, private URLs, or one-off project details to the SOP package.

If real use shows that a manual, prompt, template, or script is unclear, update the SOP immediately:

```text
Extract the reusable lesson from this takeover.
Do not include project-specific business details.
Update the smallest relevant AI-Coding-Takeover-SOP file, template, script, or skill,
and add a CHANGELOG.md entry.
```

## Skill Accumulation

Use `skills/` to store reusable workflows.

Create a new skill when a workflow repeats across projects, for example:

- Taking over a Laravel project.
- Recovering a broken browser E2E setup.
- Setting up Supabase safely.
- Debugging auth/session issues.
- Auditing AI tool schemas.

Start from:

```text
skills/_template/SKILL.md
```

## Safety Rules

- Do not trust conversation memory.
- Do not overwrite uncommitted changes.
- Do not commit `.env`, keys, tokens, or production secrets.
- Do not run destructive Git commands unless explicitly requested.
- Do not change confirmed technical decisions without user approval.
- Do not let a generic SOP override the project `AGENTS.md` or `docs/00_AI_WORKBOOK.md`.

