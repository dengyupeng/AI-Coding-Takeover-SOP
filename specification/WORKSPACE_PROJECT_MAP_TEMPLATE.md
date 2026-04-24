# Workspace Project Map

用这份模板描述一个工作区里有哪些项目，以及它们之间的关系。

## Workspace

- Workspace name:
- Root path:
- Maintainer:
- Last updated:

## Projects

| Project | Path | Type | System | Stack | Git repo | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| example-frontend | `E:\2026\Code\example-frontend` | frontend | example-system | Next.js | yes | active | - |
| example-api | `E:\2026\Code\example-api` | backend | example-system | Laravel | yes | active | - |
| example-miniapp | `E:\2026\Code\example-miniapp` | independent | - | UniApp | yes | active | - |

Type 建议值：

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

- 当任务只涉及单个项目时，直接进入该项目仓库执行项目级接管。
- 当任务涉及多个项目时，先读取对应系统关系文档，再进入相关仓库。
- 工作区层不直接代替项目层提交代码。

## Risks / Blockers

- 

## Recommended Next Step

- 
