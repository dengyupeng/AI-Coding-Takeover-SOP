# Quick Start

Get an AI coding agent to take over your project in **5 minutes**.

Read `FIRST_README.md` first if you want the scenario, directory, and command matrix before doing anything else.

## Prerequisites

- PowerShell 5.1+ (Windows) or Bash 4+ (Linux/macOS)
- Git (optional but recommended)
- A project directory you want AI to work on

## Step 1: Get the SOP Package

Clone or download this repository to your workspace:

```bash
git clone https://github.com/your-org/AI-Coding-Takeover-SOP.git
```

## Step 1A: Default One-Command Takeover

If you want to start takeover in one command:

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T C:\path\to\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./your-project
```

This is the takeover bridge:

```text
start-takeover -> new-takeover-config -> takeover.config.json -> takeover.ps1 -> TAKEOVER_SETUP.md
```

This flow:

- initializes the target project
- optionally copies source docs into `docs/source/`
- generates `TAKEOVER_SETUP.md` as the first scenario/config reading doc
- runs readiness
- refreshes takeover pack

When your AI tool respects `AGENTS.md` startup reading, this path usually removes the need for a separate manual takeover prompt.

Default behavior:

- run from the current directory
- default config path is `.\takeover.config.json`
- actual target project still comes from `target_path` inside the config

Useful presets:

- `new` / `new_project`
- `existing` / `existing_project`
- `docs` / `source_docs_project`

Interactive wizard:

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

When run without parameters, it asks a small set of questions and then generates the config automatically before starting takeover.

Advanced split path still exists, but it is no longer the default:

```powershell
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1 -Preset existing_project -TargetPath C:\path\to\your-project
.\AI-Coding-Takeover-SOP\takeover.ps1
```

## Step 2: Initialize Your Project

Run the initialization script. This creates the standard AI entrypoint files in your project.

### Windows (PowerShell)

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 `
  -TargetPath C:\path\to\your-project `
  -CopyPackage `
  -InitGit
```

### Linux/macOS (Bash)

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh \
  --target-path ./your-project \
  --copy-package \
  --init-git
```

What this does:

- Creates `AGENTS.md` - AI entry rules for your project
- Creates `docs/00_AI_WORKBOOK.md` - startup workflow
- Creates `HANDOFF.md` - model switching state
- Creates `tasks.json` - task queue template
- Creates `docs/06_PROGRESS.md`, `docs/07_CHANGELOG.md`, and `docs/08_TECH_NOTES.md`
- Initializes Git if not already present

## Step 3: Check Readiness

Verify your project is ready for AI takeover:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 `
  -TargetPath C:\path\to\your-project
```

Or Bash:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-readiness.sh \
  --target-path ./your-project
```

Fix any warnings before proceeding.

## Step 4: Start AI Takeover

Open your project in your AI coding tool. The AI should read `AGENTS.md` first, then `docs/00_AI_WORKBOOK.md`, then assess the project state and begin work.

## Step 5: Generate Takeover Pack (Optional)

When switching models or editors, generate a takeover pack so the next AI does not start from scratch:

```powershell
.\AI-Coding-Takeover-SOP\scripts\generate-takeover-pack.ps1 `
  -TargetPath C:\path\to\your-project
```

The pack is saved to `takeover-pack/` and contains the summary and reading order needed to resume work.

## Multi-Project Workspace

If you manage multiple related projects, for example frontend + backend:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 `
  -WorkspacePath C:\path\to\workspace `
  -WorkspaceMode multi_project_systems `
  -CreateWorkspaceAgents `
  -CreateSystemsDir
```

Then initialize each sub-project with `init-agent-project`.

## Common Commands

| Command | Purpose |
| --- | --- |
| `init-agent-project` | Bootstrap a single project for AI takeover |
| `init-agent-workspace` | Bootstrap a workspace with multiple projects |
| `test-takeover-readiness` | Check if a project is ready for AI takeover |
| `test-workspace-readiness` | Check workspace routing and configuration |
| `generate-takeover-pack` | Generate handoff pack for model switching |
| `refresh-takeover-pack` | Update an existing takeover pack |
| `test-package-integrity` | Validate SOP package file hashes |
| `test-integration` | Run all quality checks in one command |

## Next Steps

- Read `INTRO.md` for the full concept and philosophy.
- Read `PLAYBOOK.md` for the detailed operational workflow.
- Read `USAGE.md` for advanced usage patterns and customization.
- Explore `skills/` for reusable AI workflows you can add to your project.
- Explore `specification/` for the full rule set and templates.
