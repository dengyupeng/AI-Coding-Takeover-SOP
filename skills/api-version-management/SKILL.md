---
name: api-version-management
description: Manage API versioning across breaking and non-breaking changes, including URL/header-based versioning, deprecation policies, changelog updates, and client migration guides. Use when changing API endpoints, request/response schemas, or adding new API versions.
---

# API Version Management

## Overview

Use this skill to manage API versioning systematically. Every API change must be classified as breaking or non-breaking, versioned appropriately, documented, and communicated to consumers.

## When To Use

- Adding, modifying, or removing API endpoints.
- Changing request/response schemas (fields, types, validation rules).
- Changing authentication/authorization requirements for endpoints.
- Changing rate limiting, pagination, or error response formats.
- Deprecating an API version or endpoint.
- Publishing a new API version (major or minor).

## When Not To Use

- Internal helper functions with no external exposure.
- Database schema changes that don't affect API contracts.
- UI-only changes with no API surface.
- Configuration or environment variable changes.
- Documentation-only updates to existing API docs that don't change behavior.

## Inputs

- Current API specification (OpenAPI/Swagger, GraphQL schema, or endpoint documentation).
- Proposed changes: new/modified endpoints, schema changes, behavioral changes.
- API versioning strategy in use (URL path `/v1/`, header `Accept-Version`, query param `?version=`).
- Deprecation policy and SLA for consumer migration.
- Client impact analysis: which clients call which endpoints.

## Process

1. **Classify the Change**:
   - **Breaking**: removing endpoints/fields, changing field types, changing auth requirements, changing error codes.
   - **Non-breaking**: adding new optional fields, adding new endpoints, relaxing validation, adding response headers.
2. **Determine Version Strategy**:
   - Breaking change -> new major API version (e.g., `/v2/`).
   - Non-breaking change -> can be added to current version.
3. **Implement**:
   - Create new versioned routes/handlers if breaking.
   - Add new fields/types with backward-compatible defaults if non-breaking.
   - Update API specification document (OpenAPI YAML/JSON, or project API doc).
4. **Maintain Old Version**:
   - Keep the old version functional during the deprecation window.
   - If deprecating, add `Deprecation` and `Sunset` HTTP headers to old endpoints.
   - Route old version through an adapter/shim if internal logic changed significantly.
5. **Update Documentation**:
   - Update API docs with new endpoint/field descriptions.
   - Add migration guide for consumers: old -> new mapping, timeline.
   - Update `docs/07_CHANGELOG.md` with API change entries.
6. **Communicate**: Add a deprecation notice with clear sunset date if applicable.
7. **Test**: Verify old and new versions work correctly together. Run contract tests on both versions.

## Outputs

- Modified API specification file(s).
- Updated `docs/07_CHANGELOG.md` or API-specific changelog.
- Migration guide for API consumers (if breaking).
- Deprecation notices with sunset dates (if applicable).

## Verification

- [ ] Change classified as breaking or non-breaking.
- [ ] Version strategy applied correctly (new major version for breaking changes).
- [ ] Both old and new versions work correctly (if keeping both).
- [ ] API specification document updated.
- [ ] Deprecation headers or notices added for sunsetting endpoints.
- [ ] Consumer migration guide written (for breaking changes).
- [ ] Changelog updated with API change entry.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Breaking change without version bump | Classify every API change before implementation. |
| Old version silently removed | Maintain old version through deprecation window. |
| Missing deprecation notice | Always add `Deprecation`/`Sunset` headers for sunsetting endpoints. |
| Schema change breaks existing clients | Use optional fields and default values for non-breaking additions. |
| Version sprawl (too many active versions) | Define a clear deprecation policy with maximum supported versions. |

## Handoff Notes

- Record the API versions currently active, their deprecation status, and sunset dates.
- Note which clients are still on deprecated versions (if known).
- Reference the migration guide and API spec file paths.
