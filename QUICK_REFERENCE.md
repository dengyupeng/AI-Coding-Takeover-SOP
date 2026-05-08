# AI Coding Takeover One-Page Reference

Use this page when you need the fastest path through initialization, readiness checks, takeover-pack refresh, common prompts, and failure handling.

## 0. First Identify The Scenario

| Scenario | Use |
| --- | --- |
| Config-first takeover bridge | Run `start-takeover`, let it generate `takeover.config.json`, then let AI read `TAKEOVER_SETUP.md` automatically. |
| New project | Initialize project files, optionally copy the SOP package and initialize Git. |
| Existing project | Add takeover files, read project docs, and produce a takeover summary before editing. |
| Multi-repo workspace | Initialize workspace routing and use `workspace.config.json`. |
| Model/editor switch | Refresh a takeover pack and hand the next agent the brief first. |
| Long-running work | Use `tasks.json`, `progress.md`, `HANDOFF.md`, Git, and verification evidence. |

## 1. Initialization Commands

Default one-command takeover:

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./your-project
```

Bridge:

```text
start-takeover -> new-takeover-config -> takeover.config.json -> takeover.ps1 -> TAKEOVER_SETUP.md
```

Wizard:

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

Advanced split path:

```powershell
.\AI-Coding-Takeover-SOP\new-takeover-config.ps1 -Preset existing_project -TargetPath E:\2026\Code\your-project
.\AI-Coding-Takeover-SOP\takeover.ps1
```

Placement shorthand:

| Situation | Run from | Command |
| --- | --- | --- |
| Workspace root, single project | workspace root | `.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\your-project` |
| Project root, package copied in | project root | `.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T .` |
| Workspace root, named config | workspace root | `.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\api -ConfigPath .\configs\api.takeover.json` |

Windows / PowerShell:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -DryRun
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

Linux / macOS:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --dry-run
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
```

Workspace layer:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

## 2. Takeover Readiness Checks

Project:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-readiness.ps1 -TargetPath E:\2026\Code\your-project
```

Workspace:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-workspace-readiness.ps1 -WorkspacePath E:\2026\Code
```

SOP package:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

## 3. Takeover Pack Refresh / Generation

Prefer refresh when handing work to another model or editor:

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger model_switch
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger workspace_check
```

Generate directly only when you do not need the readiness-first wrapper:

```powershell
.\AI-Coding-Takeover-SOP\scripts\generate-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project
```

Before trusting an old pack:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

## 4. Five Common Prompts

### New Project

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md. Do not edit code yet.
Produce a takeover summary: current stage, git state, risks, blockers, and safest next task.
```

### Source Document Analysis

```text
Read the source documents under docs/source/.
Generate SPEC and PLAN, then wait for confirmation before creating tasks.json.
```

### Existing Project

```text
Read AGENTS.md, HANDOFF.md, WORK_REPORT.md, tasks.json, and docs/00_AI_WORKBOOK.md.
Report current state and the smallest safe next task before editing.
```

### Daily Task

```text
Pick one pending task from tasks.json, state the files and verification plan, implement it, verify it, update project state, and stop with a handoff.
```

### Model Memory Loss / Session Recovery

```text
Ignore prior chat memory. Recover only from files and Git.
Read TAKEOVER_BRIEF.md first if present, then HANDOFF.md and tasks.json.
```

### Long-Running Work

```text
Use the autonomous-coding-loop skill.
Each session may complete only one task, must record verification evidence, and must update HANDOFF.md.
```

## 5. Task Closeout

Before closing a task:

- Run the smallest relevant verification first, then expand if risk requires it.
- Update `docs/06_PROGRESS.md`, `docs/07_CHANGELOG.md`, and `docs/08_TECH_NOTES.md` when the change affects project state or decisions.
- Update `tasks.json`, `progress.md`, `HANDOFF.md`, and `WORK_REPORT.md`.
- Record Git status and commit hash, or the reason no commit was made.
- Refresh takeover pack when another model/editor needs to resume.

## 6. Default Failure Handling

When verification fails:

- Stop new feature work.
- Preserve the failing command and output.
- Switch to `debugging-error-recovery`.
- Fix the root cause or write a precise handoff with reproduction steps.
- Do not weaken acceptance criteria or mark the task complete without evidence.
