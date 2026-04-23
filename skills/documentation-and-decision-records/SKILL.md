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
4. Record alternatives and consequences for expensive-to-reverse decisions.
5. Keep docs concise and update them as living documents.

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
