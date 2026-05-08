---
name: frontend-ui-quality
description: Build and review production-quality frontend UI. Use when creating or changing user-facing pages, components, responsive layouts, visual states, or interaction flows.
---

# Frontend UI Quality

## Overview

Use this skill to keep UI work from looking unfinished, generic, or broken at runtime. It combines domain-aware visual direction, component discipline, responsive checks, accessibility basics, and real browser verification.

## When To Use

- New page, component, dashboard, form, or tool UI.
- Responsive layout changes.
- Visual polish or UX fixes.
- Frontend state, loading, empty, error, or disabled states.
- Browser-facing feature review.
- When the user wants distinctive, non-generic AI-generated UI.

## When Not To Use

- Backend-only or CLI-only work.
- Internal docs with no rendered UI.
- When a deliberately plain/utility aesthetic is explicitly requested.

## Inputs

- Existing design system or component conventions.
- Target users and primary workflow.
- Required viewports and routes.
- Browser verification method.
- Desired aesthetic direction (if known).

## Aesthetic Principles

Before coding, commit to a clear aesthetic direction that fits the product, audience, and existing design system. Avoid generic AI-looking UI, but do not force decoration into tools that need to be quiet, dense, and operational.

### Design Thinking

- **Purpose**: What problem does this interface solve? Who uses it?
- **Tone**: Pick a direction that matches the domain: utilitarian and scan-friendly for operational tools, expressive for games and creative work, refined for brand/product pages, calm for health/finance/legal contexts.
- **Differentiation**: What makes the interface specific to this product rather than a template?

### Typography

- Follow the existing design system when one exists.
- If starting fresh, choose readable fonts with enough character for the domain.
- Do not replace a mature system font stack just to appear novel.

### Color & Theme

- Commit to a cohesive aesthetic. Use CSS variables for consistency.
- Dominant colors with sharp accents outperform timid, evenly-distributed palettes.
- Avoid overused purple gradients on white unless the existing brand already owns that direction.

### Motion & Interaction

- Use motion to clarify state changes and interactions.
- Prioritize CSS-only solutions for HTML; use Motion library for React when available.
- Focus on high-impact moments: one well-orchestrated page load with staggered reveals (`animation-delay`) creates more delight than scattered micro-interactions.
- Use hover/focus/pressed states that feel intentional and accessible.

### Spatial Composition

- Consider asymmetry or editorial layouts only when they improve the product's tone and comprehension.
- Generous negative space OR controlled density — commit to a direction.

### Backgrounds & Visual Details

- Use atmosphere and depth when they support the experience.
- Keep operational screens restrained: prioritize hierarchy, density, alignment, and repeat-use ergonomics over decorative effects.

### Risk Patterns

- Cliched color schemes that ignore the brand or domain.
- Predictable layouts with no product-specific hierarchy.
- Decorative backgrounds, custom cursors, or animation that reduce usability.
- Lack of context-specific character.

## Process

1. **Design Direction**: Choose a clear aesthetic direction before writing code.
2. Inspect existing UI patterns before adding new styles.
3. Define the primary user workflow and make it reachable on the first relevant screen.
4. Implement complete states: loading, empty, error, disabled, success, and validation.
5. Use stable dimensions for fixed-format UI elements to avoid layout shift.
6. Apply aesthetic principles: typography, color, motion, spatial composition.
7. Check responsive behavior on desktop and mobile.
8. Check keyboard and accessible labels for interactive controls.
9. Avoid generic visual filler and unnecessary nested cards.
10. Verify in browser with `browser-runtime-verification`.
11. Record screenshots or observations in task evidence.

## Outputs

- UI implementation or review findings.
- Aesthetic direction chosen and rationale.
- Responsive verification notes.
- Accessibility/interaction notes.
- Remaining visual risks.

## Verification

- [ ] Build/lint/typecheck ran when available.
- [ ] Browser runtime check completed.
- [ ] Desktop and mobile layout checked when relevant.
- [ ] Text does not overflow or overlap.
- [ ] Interactive states are present and usable.
- [ ] Aesthetic direction is distinctive (not generic AI slop).
- [ ] Typography follows the design system or has a clear domain reason.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Looks fine in code but broken in browser | Use runtime browser verification. |
| Missing empty/error/loading states | Require state checklist before completion. |
| Mobile overflow | Check mobile viewport before handoff. |
| Inconsistent design language | Reuse existing components and spacing patterns. |
| Generic AI aesthetics (Inter + purple gradient) | Apply aesthetic principles before coding. |

## Handoff Notes

- Include routes checked, viewport sizes, screenshots/observations, aesthetic direction chosen, and any unverified UI states.
