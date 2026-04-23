---
name: frontend-ui-quality
description: Build and review production-quality frontend UI. Use when creating or changing user-facing pages, components, responsive layouts, visual states, or interaction flows.
---

# Frontend UI Quality

## Overview

Use this skill to keep UI work from looking unfinished, generic, or broken at runtime. It combines component discipline, responsive checks, accessibility basics, and real browser verification.

## When To Use

- New page, component, dashboard, form, or tool UI.
- Responsive layout changes.
- Visual polish or UX fixes.
- Frontend state, loading, empty, error, or disabled states.
- Browser-facing feature review.

## When Not To Use

- Backend-only or CLI-only work.
- Internal docs with no rendered UI.

## Inputs

- Existing design system or component conventions.
- Target users and primary workflow.
- Required viewports and routes.
- Browser verification method.

## Process

1. Inspect existing UI patterns before adding new styles.
2. Define the primary user workflow and make it reachable on the first relevant screen.
3. Implement complete states: loading, empty, error, disabled, success, and validation.
4. Use stable dimensions for fixed-format UI elements to avoid layout shift.
5. Check responsive behavior on desktop and mobile.
6. Check keyboard and accessible labels for interactive controls.
7. Avoid generic visual filler and unnecessary nested cards.
8. Verify in browser with `browser-runtime-verification`.
9. Record screenshots or observations in task evidence.

## Outputs

- UI implementation or review findings.
- Responsive verification notes.
- Accessibility/interaction notes.
- Remaining visual risks.

## Verification

- [ ] Build/lint/typecheck ran when available.
- [ ] Browser runtime check completed.
- [ ] Desktop and mobile layout checked when relevant.
- [ ] Text does not overflow or overlap.
- [ ] Interactive states are present and usable.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Looks fine in code but broken in browser | Use runtime browser verification. |
| Missing empty/error/loading states | Require state checklist before completion. |
| Mobile overflow | Check mobile viewport before handoff. |
| Inconsistent design language | Reuse existing components and spacing patterns. |

## Handoff Notes

- Include routes checked, viewport sizes, screenshots/observations, and any unverified UI states.
