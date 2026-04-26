---
name: autonomous-coding-loop
description: Build or operate a long-running autonomous coding loop with initializer/coding agent roles, persistent task state, regression sentinels, verification evidence, and Git-backed handoff. Use when a project should run across many agent sessions.
---

# Autonomous Coding Loop

## Overview

Use this skill when AI coding work must continue across many fresh sessions. The goal is to avoid relying on chat memory by making the project recoverable from files, tests, browser evidence, and Git.

## When To Use

- A project has many small tasks and may run for hours or days.
- The user wants an AI agent to repeatedly pick the next task.
- Multiple models/tools may take turns.
- A project needs autonomous implementation plus verification and commits.

## When Not To Use

- One-off small fixes that can be completed in a single session.
- Projects without permission to run tests, commands, or Git commits.
- Work involving production data, real payments, or sensitive accounts without a sandbox.
- When the user wants interactive, back-and-forth collaboration rather than autonomous execution.
- Exploratory prototyping where requirements are unclear and may change frequently.

## Inputs

- `AGENTS.md`
- `docs/00_AI_WORKBOOK.md`, if present
- `tasks.json` or `feature_list.json`
- `progress.md`
- `HANDOFF.md`
- `WORK_REPORT.md`
- Relevant specification and test/build commands
- Safety rules from `specification/PERMISSIONS_AND_SAFETY.md`

## Process

1. Confirm the project has persistent state files and Git.
2. If the project is not initialized for long-running work, act as Initializer Agent:
   - Read the project specification.
   - Create or normalize the task list.
   - Ensure each task has acceptance and verification.
   - Create setup/run instructions.
   - Initialize or document Git state.
   - Write initial `progress.md`, `HANDOFF.md`, and `WORK_REPORT.md`.
3. For each coding session, act as Coding Agent:
   - Read project entry files and recent progress.
   - Check Git status and recent commits.
   - Run a regression sentinel: verify 1-2 already passing core paths.
   - If the sentinel fails, stop new feature work and switch to `debugging-error-recovery`.
   - Pick one pending unblocked task.
   - State goal, files, out-of-scope items, verification, and rollback.
   - Implement only that task.
   - Verify through tests/build and browser runtime when relevant.
   - Update only task status/evidence fields; do not delete or weaken tasks.
   - Update handoff/report/progress.
   - Commit one logical task.
4. End the session with a clean handoff and clear next step.

## Outputs

- Updated task state.
- Verification evidence.
- Updated `progress.md`, `HANDOFF.md`, and `WORK_REPORT.md`.
- Git commit hash or clear reason why no commit was made.
- Next recommended task.

## Verification

- [ ] Persistent state files exist and are current.
- [ ] Regression sentinel passed or failure was recorded.
- [ ] Only one task was implemented.
- [ ] Acceptance and verification were not weakened.
- [ ] Evidence was recorded.
- [ ] Git status was checked.
- [ ] Commit was created or blocked reason was documented.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Agent relies on previous chat memory | Start every session from files and Git. |
| Agent marks work done without proof | Require verification evidence before status change. |
| Agent edits task descriptions to pass | Treat task list as a source of truth; only update status/evidence. |
| Regressions accumulate | Run 1-2 core passing checks before new work. |
| One session grows too large | One task per session, then handoff and exit. |
| Unsafe command execution | Use command allowlists and `command-allowlist-safety`. |

## Handoff Notes

- Record current task, regression sentinel result, verification commands, changed files, commit hash, blockers, and next task.
