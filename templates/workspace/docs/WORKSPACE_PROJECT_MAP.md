# Workspace Project Map

This file is the workspace-level routing map.

It is not a project requirements document and not a project progress log.

Keep this file aligned with `workspace.config.json` when that config exists. The JSON file is the machine-readable source for scripts; this Markdown map is the human-readable route summary.

Use it to answer:

1. Which projects exist in this workspace.
2. Which projects are independent.
3. Which projects belong to the same business system.
4. Which repo an AI should enter before doing project-level work.

## Workspace

- Workspace name:
- Root path:
- Maintainer:
- Last updated:
- SOP authority:

## Projects

| Project | Path | Type | System | Stack | Git repo | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| example-frontend | `E:\2026\Code\example-frontend` | frontend | example-system | Next.js | yes | active | - |
| example-api | `E:\2026\Code\example-api` | backend | example-system | Laravel | yes | active | - |
| example-miniapp | `E:\2026\Code\example-miniapp` | independent | - | UniApp | yes | active | - |

Type suggestions:

- `frontend`
- `backend`
- `admin`
- `mobile`
- `miniapp`
- `independent`
- `infra`

## Systems

| System | Repos | Shared environment | Main integration points | Notes |
| --- | --- | --- | --- | --- |
| example-system | `example-frontend`, `example-api` | staging / production | auth, user profile, content APIs | - |

## Entry Rules

- Single-repo task: enter that repo and follow project-level takeover.
- Cross-repo task: read the related `docs/systems/<system>.md` first, then enter each relevant repo.
- Workspace docs do not replace repo-local handoff, report, or Git history.

## Risks / Blockers

- 

## Recommended Next Step

- 
