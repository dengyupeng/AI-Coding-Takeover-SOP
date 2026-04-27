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

### Phase 1: Project Initialization (Initializer Agent)

If the project is not initialized for long-running work:

1. **Read Specifications** - Read `AGENTS.md`, `docs/00_AI_WORKBOOK.md`, and any spec files.
2. **Create/Normalize Task List** - Ensure each task has acceptance criteria and verification method.
3. **Setup Instructions** - Create or document setup/run/test commands.
4. **Git State** - Initialize or document Git state.
5. **Write State Files** - Create initial `progress.md`, `HANDOFF.md`, `WORK_REPORT.md`.

### Phase 2: Feature Development Workflow

For each feature/task, follow this tool-agnostic workflow:

1. **Discovery** - Understand what needs to be built. Read all relevant specs and docs.
2. **Codebase Exploration** - Inspect existing code, tests, and local patterns. Use parallel reads or delegated agents only when the current tool and user policy allow them.
3. **Ambiguity Check** - If a missing decision would change architecture, data, security, or user-visible behavior, ask before implementing. Otherwise make a conservative local assumption and record it.
4. **Design Choice** - Pick the smallest design that satisfies the task and matches the existing project. Record trade-offs when there is meaningful risk.
5. **Implementation** - Implement one bounded task per session.
6. **Quality Review** - Review the diff, run the planned verification, and investigate high-confidence issues before handoff.
7. **Summary** - Record what was done, key decisions, files modified, verification evidence, and remaining risks.

### Phase 3: Coding Session (Coding Agent)

For each coding session:

1. **Read State** - Read project entry files, `HANDOFF.md`, `tasks.json`, and recent `progress.md`.
2. **Check Git** - Run `git status` and check recent commits.
3. **Regression Sentinel** - Verify 1-2 already-passing core paths still pass. If sentinel fails, switch to `debugging-error-recovery`.
4. **Pick Task** - Select one pending unblocked task from `tasks.json`.
5. **State Intent** - Clearly state: goal, files affected, out-of-scope items, verification method, rollback plan.
6. **Implement** - Follow the feature development workflow above.
7. **Verify** - Run tests/build and browser runtime verification when relevant.
8. **Update State** - Update only task status/evidence fields. Do not delete or weaken tasks.
9. **Commit** - Commit one logical task with clear message.
10. **Handoff** - End session with clean handoff and clear next step.

### Phase 4: Iterative Loop (Optional)

For tasks with clear completion promises, use an iterative loop:

1. **Define Completion Promise** - A clear string that indicates success (e.g., "All tests pass", "Lint passes").
2. **Run -> Check -> Repeat** - Run implementation, check if the completion promise is met, and continue only while the next action is clear.
3. **Set Max Iterations** - Always set a safety limit (e.g., `--max-iterations 10`).
4. **Incremental Goals** - Break large tasks into stages; each stage has its own completion promise.
5. **Self-Correction** - Use TDD loop: write test → implement → test fails → fix → test passes.

**Stop Condition**: The loop stops when the completion promise text appears in the output, or max iterations reached.

### Phase 5: Constraints

These constraints apply to all autonomous coding work.

#### 1. Avoid Speculative Work

- **No unrelated theoretical fixes**: Every change must map to the selected task, an observed failure, or a documented risk in the project state.
- **Evidence required for bug work**: Record the failing command, error message, broken behavior, or reproduction notes before marking a bug fixed.
- **Feature work is allowed**: For planned features, use acceptance criteria and verification evidence as the proof source.

#### 2. Human in the Loop

- **Respect project policy**: Follow `AGENTS.md`, `tasks.json`, and the user's current instruction for whether commits can be created autonomously.
- **Show or summarize the diff**: Before commit or handoff, provide enough changed-file context for review. Use full diffs when the user or project policy requires them.
- **No silent commits**: Every commit must be described in `HANDOFF.md` with a clear rationale.

#### 3. One Problem Per Session

- **Single focus**: Each coding session addresses exactly one task from `tasks.json`.
- **No unrelated additions**: Do not fix unrelated issues in the same session unless they block the selected task and are recorded as such.
- **Clean handoff**: When the session ends, only one task should change status.

#### 4. Anti-Slop Checklist

Before marking any task as complete, verify:

- [ ] Output was tested against a real scenario (not a "looks good" guess)
- [ ] No generic filler content was generated
- [ ] No unnecessary files were created
- [ ] Commit message describes *what* and *why*, not just "update files"
- [ ] `HANDOFF.md` explains what actually changed, not a generic summary

#### 5. Domain-Specific Belongs in Plugins

- If a change only benefits a specific project, team, or workflow, it belongs in a separate plugin — not in core SOP skills.
- Before modifying a core skill, ask: "Would this be useful to someone working on a completely different project?"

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
| Solving theoretical problems | Tie every change to a task, observed failure, or documented risk. |
| Silent commits | Follow project commit policy and record commit rationale in handoff. |

## Handoff Notes

- Record current task, regression sentinel result, verification commands, changed files, commit hash, blockers, and next task.
