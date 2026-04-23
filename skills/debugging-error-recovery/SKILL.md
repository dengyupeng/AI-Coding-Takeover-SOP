---
name: debugging-error-recovery
description: Systematically recover from failing tests, broken builds, runtime errors, regressions, or unclear bugs. Use when something unexpected happens and guessing would increase risk.
---

# Debugging Error Recovery

## Overview

Use this skill when work stops being linear. The rule is: stop adding features, preserve evidence, reproduce, isolate, fix the root cause, add a guard, verify, then resume.

## When To Use

- Tests fail.
- Build, lint, or typecheck fails.
- Browser console shows runtime errors.
- API returns unexpected errors.
- A behavior regression appears.
- A previous task is suspected to have broken something.

## When Not To Use

- No failure exists and the task is only planning.
- The user asked for a high-level review without making changes.

## Inputs

- Error output, logs, screenshots, failing command, or repro steps.
- Recent commits and `git status`.
- Relevant task acceptance criteria.

## Process

1. Stop unrelated implementation work.
2. Preserve the exact error output and reproduction steps.
3. Reproduce the failure with the smallest reliable command or user flow.
4. Localize the failing layer: UI, API, database, build tooling, dependency, external service, or test.
5. Reduce the issue to the smallest failing case.
6. Identify the root cause before changing code.
7. Apply the smallest fix that addresses the cause.
8. Add or update a regression test, validation, or documented guard.
9. Re-run the failing check and the nearest relevant broader check.
10. Record evidence and remaining risk.

## Outputs

- Root-cause summary.
- Minimal fix.
- Regression guard.
- Verification evidence.
- Handoff note explaining what failed and why it is now safe.

## Verification

- [ ] Failure was reproduced or non-reproducibility was documented.
- [ ] Root cause was identified.
- [ ] Fix was scoped to the cause.
- [ ] Regression guard exists or skipped reason is recorded.
- [ ] Original failing check now passes.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Fixing symptoms | Require a root-cause statement before editing. |
| Hiding failures | Never mark task complete with unexplained failing checks. |
| Broad risky rewrites | Prefer the smallest fix and defer refactor unless necessary. |
| Losing evidence | Copy key error output into `HANDOFF.md` or `WORK_REPORT.md`. |

## Handoff Notes

- Include failing command, fixed command, changed files, and any checks still not run.
