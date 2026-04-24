# Workspace AGENTS.md

This file is the workspace-level entrypoint for AI coding agents.

## Purpose

This directory is a workspace or project collection. It is not automatically a single project repo.

Use this file to decide:

- which project repo the current task belongs to
- whether the task spans multiple repos and needs a system doc
- whether any change should happen at the workspace layer at all

## Required Reading

Before editing anything from the workspace root, read:

1. `AGENTS.md`
2. `workspace.config.json`, if present
3. `docs/WORKSPACE_PROJECT_MAP.md`, if present
4. `docs/systems/<system>.md`, if the task spans multiple repos

If the full SOP package exists in this workspace, also read when relevant:

- `AI-Coding-Takeover-SOP/specification/MULTI_PROJECT_WORKSPACE.md`
- `AI-Coding-Takeover-SOP/specification/WORKSPACE_INITIALIZATION.md`, when maintaining workspace setup itself

## Startup Directive

When starting from the workspace root:

```text
Read AGENTS.md and docs/WORKSPACE_PROJECT_MAP.md.
Check workspace.config.json first when it exists so mode, repo paths, and git profiles are not guessed.
If the task spans multiple repos, read the relevant docs/systems/<system>.md.
Do not edit code yet.
Produce a workspace intake summary with target repo or system, git boundaries, risks, blockers, and safest next step.
```

## Layer Rules

- Workspace layer: project inventory, routing, and system relations.
- Project layer: repo-local `AGENTS.md`, `HANDOFF.md`, `WORK_REPORT.md`, `tasks.json`, `progress.md`, `docs/`, and Git.
- System layer: cross-repo contracts, integration order, and compatibility notes.

## Default Workflow

```text
WORKSPACE INTAKE -> IDENTIFY TARGET PROJECT OR SYSTEM -> ENTER RELEVANT REPO -> PROJECT INTAKE
```

## Allowed Changes At Workspace Layer

- `AGENTS.md`
- `docs/WORKSPACE_PROJECT_MAP.md`
- `docs/systems/*.md`
- SOP package docs, if the task is to maintain the SOP package itself

## Do Not Do From Workspace Root

- Do not create project-level `docs/00-10` here unless this root is also a real project.
- Do not commit child-repo business code from the workspace root.
- Do not let one repo's `AGENTS.md` override another repo's rules.

## Handoff Requirements

Final response should include:

- target repo or system
- workspace docs changed, if any
- verification performed
- repos not yet checked
- recommended next step
