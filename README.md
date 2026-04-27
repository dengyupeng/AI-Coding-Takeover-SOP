# AI-Coding-Takeover-SOP

AI-Coding-Takeover-SOP is a reusable AI coding project takeover package.

Copy this directory into a new or existing project when you want an AI coding agent to take over work in a controlled, recoverable, auditable way.

Quick Start: `QUICK_START.md` / `QUICK_START.zh-CN.md` - get started in 5 minutes.  
One-page reference: `QUICK_REFERENCE.md` / `QUICK_REFERENCE.zh-CN.md`.  
Skills guide: `SKILLS_USAGE.md` / `SKILLS_USAGE.zh-CN.md`.  
Chinese introduction: `INTRO.zh-CN.md`.  
Chinese README: `README.zh-CN.md`.  
Chinese file index: `FILES.zh-CN.md`.  
Chinese evolution history: `EVOLUTION_HISTORY.zh-CN.md`.  
Chinese evolution backlog: `EVOLUTION_BACKLOG.zh-CN.md`.  
Package version record: `VERSION.md`.  
Chinese version record: `VERSION.zh-CN.md`.

In one sentence: this package helps an AI coding agent take over a project through file-based context recovery, small verified tasks, Git-backed traceability, human-facing reports, and continuously evolving skills.

## What This Package Does

It gives a project:

- A project-level `AGENTS.md` entrypoint.
- A workspace/project/system takeover model for multi-repo environments.
- A standard `docs/00-10` documentation system.
- File-based handoff for model/tool switching.
- Structured handoff patterns for QA pass/fail, escalation, phase gates, sprint summaries, and incident transfer.
- Layered context retrieval rules so agents read entrypoints first, then working-set files, then deep context only when needed.
- Long-running agent task state.
- Git initialization and commit rules.
- Human-facing work reports.
- Permission boundaries, safety checks, acceptance gates, and human intervention triggers.
- A local `skills/` folder for accumulating project-specific AI workflows.
- A reusable subagent template for narrow, evidence-driven delegation.
- Starter skills for browser verification, debugging, security, Git discipline, documentation decisions, and frontend UI quality.
- Additional skills for autonomous coding loops and command allowlist safety.
- Skill quality evaluation and a tool-agnostic skills usage guide.
- A source document analysis pipeline that reads product/design documents, generates SPEC and PLAN with two human confirmation gates, then produces `tasks.json` for execution.
- A reusable command allowlist template for autonomous shell safety.
- A multi-project workspace spec plus workspace-map and system-relation templates for independent repos and frontend/backend split systems.
- A machine-readable `workspace.config.json` convention plus workspace readiness checks for multi-repo routing and repo-local Git identity expectations.
- Generated takeover packs plus readiness-first refresh wrappers for model/editor switching so the next AI does not have to re-scan everything from scratch.
- A workspace-initialization spec that keeps workspace-level setup separate from project-level setup.
- A first stack-specific takeover skill for Laravel + Filament projects.
- A self-improvement process so the package can evolve after real project use.

## Quick Start

From the parent workspace:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project
```

Preview initialization without writing files:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
```

Initialize with product/design documents for automatic SPEC/PLAN generation:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -SourceDocs C:\path\to\design-docs
```

Check takeover readiness:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh --target-path ./your-project
bash ./AI-Coding-Takeover-SOP/scripts/test-package-integrity.sh --package-path ./AI-Coding-Takeover-SOP
```

Initialize workspace-layer routing files:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

Preview workspace initialization:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

Check workspace routing readiness:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

Refresh a takeover pack for the next model or editor:

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger model_switch
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger workspace_check
```

Check whether an existing takeover pack is still fresh before trusting it after later edits or commits:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

Linux/macOS:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir
bash ./AI-Coding-Takeover-SOP/scripts/test-workspace-readiness.sh --workspace-path ./Code
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger model_switch
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-pack-freshness.sh --target-path ./your-project
```

After updating this SOP package, refresh hashes:

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

Linux/macOS:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/update-package-hashes.sh --package-path ./AI-Coding-Takeover-SOP
```

Chinese usage manual: `USAGE.zh-CN.md`.  
Chinese one-page reference: `QUICK_REFERENCE.zh-CN.md`.  
Chinese scenario playbook: `PLAYBOOK.zh-CN.md`.

For the shortest startup path, read `QUICK_REFERENCE.md` first, then `USAGE.md`.

If the whole `AI-Coding-Takeover-SOP/` directory has already been copied into a project root, see `USAGE.md` for the first-run path from inside the project.

Then start a new AI session in the target project and say:

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md. Do not edit code yet.
Produce a takeover summary: current stage, git state, risks, blockers, and the safest next task.
```

## Package Structure

```text
AI-Coding-Takeover-SOP/
  README.md
  QUICK_REFERENCE.md
  QUICK_REFERENCE.zh-CN.md
  SKILLS_USAGE.md
  SKILLS_USAGE.zh-CN.md
  SOP_AGENTS.md
  CHANGELOG.md
  EVOLUTION_HISTORY.md
  EVOLUTION_HISTORY.zh-CN.md
  EVOLUTION_BACKLOG.md
  EVOLUTION_BACKLOG.zh-CN.md
  EVOLUTION.md
  PROMPTS.md
  PACKAGE_MANIFEST.json
  PACKAGE_HASHES.json
  VERSION.md
  VERSION.zh-CN.md
  specification/  -> reusable rules and SOPs
  templates/      -> files copied into target projects and workspaces
  scripts/        -> initialization, readiness, takeover-pack, integrity, and hash-update scripts
  skills/         -> reusable and evolving takeover skills
```

## AGENTS File Layers

There are three different AGENTS-style files. They should not be confused:

- Workspace `AGENTS.md`: lives outside this package and points the current workspace to this SOP package.
- `SOP_AGENTS.md`: lives inside this package and governs how agents maintain and evolve the SOP package itself.
- `templates/AGENTS.md`: copied into target projects as the project-level AI entrypoint.

## Workspace Initialization Boundary

Workspace-level setup is intentionally separate from project-level setup.

If you need to decide whether a workspace should have its own map and system docs, or what a future workspace initializer should create, see:

- `specification/WORKSPACE_CONFIG.md`
- `specification/WORKSPACE_INITIALIZATION.md`
- `specification/TAKEOVER_PACK.md`
- `scripts/test-workspace-readiness.ps1`

## Target Project Structure

After initialization, the target project should contain:

```text
project-root/
  AGENTS.md
  HANDOFF.md
  WORK_REPORT.md
  tasks.json
  progress.md
  docs/
    00_AI_WORKBOOK.md
    01_PRODUCT_SPEC.md
    02_REQUIREMENTS.md
    03_TECH_DESIGN.md
    04_API_SPEC.md
    05_DATA_MODEL.md
    06_PROGRESS.md
    07_CHANGELOG.md
    08_TECH_NOTES.md
    09_DEPLOY_GUIDE.md
    10_GIT_WORKFLOW.md
```

## Core Rule

Do not rely on conversation memory.

Every important state must be written to:

- `HANDOFF.md`
- `WORK_REPORT.md`
- `docs/06_PROGRESS.md`
- `docs/07_CHANGELOG.md`
- `docs/08_TECH_NOTES.md`
- `tasks.json` / `progress.md` for long-running agents
- Git commits

## Documentation Evolves

All documents in this package are living documents.

When real project use reveals a better workflow, safer boundary, clearer template, or reusable skill, update the package. Do not treat any SOP, prompt, checklist, or template as frozen.

Follow `EVOLUTION.md` for changes.

## When To Update This Package

Update AI-Coding-Takeover-SOP when:

- A project reveals a repeated failure mode.
- A prompt or workflow works reliably across projects.
- A new model/tool needs special handling.
- A new safety boundary is discovered.
- A project-specific solution becomes generally reusable.

Follow `EVOLUTION.md` before changing this package.
