---
name: documentation-and-decision-records
description: Record project context, decisions, tradeoffs, and handoff knowledge. Use when architecture, APIs, data models, deployment, risks, or recurring explanations change.
---

# Documentation And Decision Records

## Overview

Use this skill to preserve why a change was made. Code shows what changed; docs explain context, constraints, alternatives, and future handoff notes.

## When To Use

- Architecture or data model decisions.
- API/tool contract changes.
- Deployment or environment changes.
- Security, migration, dependency, or integration decisions.
- When future agents would otherwise need to rediscover context.

## When Not To Use

- Obvious implementation details already clear from code.
- Throwaway experiments that will not remain in the project.

## Inputs

- Changed behavior and files.
- Alternatives considered.
- Risk and rollback notes.
- Existing `docs/` structure.

## Process

1. Decide whether the knowledge belongs in project docs or the reusable SOP package.
2. Put project-specific facts in the project, not in the SOP package.
3. Update the smallest relevant document:
   - `docs/03_TECH_DESIGN.md` for architecture.
   - `docs/04_API_SPEC.md` for API/tool contracts.
   - `docs/05_DATA_MODEL.md` for schema/data.
   - `docs/07_CHANGELOG.md` for behavior/config/doc changes.
   - `docs/08_TECH_NOTES.md` for decisions, risks, and unusual fixes.
   - `HANDOFF.md` for next-agent state.
   - `WORK_REPORT.md` for human-facing work summary.
4. **[Supersede-Not-Delete]** For decisions that change over time:
   - Locate the old decision in `docs/08_TECH_NOTES.md`
   - Mark old text with `~~old text~~` and append `#superseded-by:YYYYMMDD-HHMM-{6-char-hex}`
   - Append new decision with timestamp heading `[YYYY-MM-DDTHH:MM:SS+08:00]`
   - Include reason for change and link to new decision
   - Update `docs/07_CHANGELOG.md` in parallel (changelog is additive, not superseded)
5. Record alternatives and consequences for expensive-to-reverse decisions.
6. Keep docs concise and update them as living documents.

### Supersede-Not-Delete Example

```markdown
## [2026-04-20T10:00:00+08:00] Auth provider decision
~~Chose Firebase Auth for simplicity.~~ #superseded-by:20260422-1430-a1b2c3
**Reason**: Firebase adds vendor lock-in; team wants self-hosted.
**New**: Use Laravel Sanctum + Passport for OAuth2 support.

## [2026-04-22T14:30:00+08:00] Auth provider decision (updated)
Using Laravel Sanctum for token auth, Passport for OAuth2.
Config in `config/sanctum.php` and `composer.json`.
```

## Outputs

- Updated project docs.
- Decision or tradeoff record.
- Handoff-ready context.

## Verification

- [ ] Relevant docs updated.
- [ ] Project-specific details stayed out of the reusable SOP package.
- [ ] Decision includes reason and consequence, not only conclusion.
- [ ] Handoff state is current.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Docs repeat code | Document why, not obvious what. |
| SOP polluted by project facts | Keep client names, URLs, secrets, and product specifics in the project. |
| Decisions lost in chat | Write decisions into files before ending session. |
| Docs become stale | Update docs in the same task as behavior changes. |

## Handoff Notes

- Point the next agent to the exact doc section that explains the decision.
