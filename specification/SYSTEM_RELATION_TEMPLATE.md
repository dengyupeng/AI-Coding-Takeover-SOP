# System Relation

用这份模板描述“多个仓库组成同一业务系统”的关系。

## System Overview

- System name:
- Business goal:
- Workspace:
- Last updated:

## Repositories

| Repo | Path | Role | Owner | Branch | Notes |
| --- | --- | --- | --- | --- | --- |
| frontend-app | `E:\2026\Code\frontend-app` | frontend | - | main | - |
| api-service | `E:\2026\Code\api-service` | backend | - | main | - |
| admin-console | `E:\2026\Code\admin-console` | admin | - | main | - |

## Contracts

### Auth / Session

- Login flow:
- Token/cookie strategy:
- Refresh strategy:
- Logout behavior:

### API / Data Boundaries

- Frontend base URL:
- Backend base URL:
- Shared models:
- Required headers:
- Error response shape:

### Shared Environments

- Local:
- Staging:
- Production:

## Integration Workflow

### Default Change Order

1. Clarify whether the task is frontend-only, backend-only, or cross-repo.
2. For cross-repo work, update or create a short system-level spec first.
3. Implement contract changes in the source repo.
4. Update consuming repo(s).
5. Run integration verification.
6. Update repo-local handoff/report files.
7. Update this system relation file with compatibility notes if needed.

### Release / Deployment Order

1. 
2. 
3. 

## Cross-Repo Task Split

| Task | Repo | Acceptance | Verification |
| --- | --- | --- | --- |
| Example: add upload endpoint | api-service | endpoint available and documented | tests + manual API check |
| Example: connect upload page | frontend-app | UI works with new endpoint | build + browser verification |

## Known Risks

- 

## Human Intervention Triggers

- Production env or secret changes are required.
- Data migration or irreversible cleanup is required.
- Auth/session contract changes could break existing clients.
- Integration verification cannot be completed locally.

## Compatibility Notes

- 

## Recent Integration Evidence

- Date:
- Verified path:
- Result:
- Related commits:
