---
name: git-versioning-discipline
description: Keep AI work reviewable and reversible with disciplined Git usage. Use for every coding task, especially before editing, before committing, and when finishing a task.
---

# Git Versioning Discipline

## Overview

Use this skill to keep changes small, traceable, and recoverable. Git is the rollback mechanism for long-running AI work.

## When To Use

- Before editing any project.
- Before marking a task complete.
- Before switching models or ending a session.
- When there are uncommitted changes.
- When a task needs its own commit.

## When Not To Use

- Read-only exploration where the user explicitly does not want Git operations.
- Projects without a Git repository initialized.
- When the user has explicitly asked not to commit (e.g., "just show me the code, don't commit").
- Emergency hotfixes where the user wants immediate changes without commit overhead (still record in WORK_REPORT.md).

## Inputs

- `git status`.
- Recent commits.
- Current task id/title.
- Changed files and verification results.

## Process

1. Run or inspect `git status` before editing.
2. Identify user/unrelated changes and avoid overwriting them.
3. Keep the task small enough for a focused commit.
4. Separate unrelated changes, formatting-only changes, dependency changes, and behavior changes.
5. Verify before committing.
6. Review `git diff --stat` and relevant diff.
7. Commit with a clear message when the task is complete and the user did not forbid commits.
8. Record commit hash in `HANDOFF.md`, `WORK_REPORT.md`, `progress.md`, or task state.

## Outputs

- Clean explanation of changed files.
- Commit message.
- Commit hash, if created.
- Uncommitted or skipped-commit reason, if any.

## Verification

- [ ] `git status` checked before editing.
- [ ] Unrelated changes were preserved.
- [ ] Diff reviewed before commit.
- [ ] Verification ran or skipped reason recorded.
- [ ] Commit hash recorded when committed.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Overwriting user work | Treat unknown uncommitted changes as user-owned. |
| Giant mixed commits | Split tasks and commits by logical purpose. |
| Committing secrets | Check `.env`, keys, tokens, and generated sensitive files before commit. |
| Destructive recovery | Do not run destructive Git commands unless explicitly requested. |

## Handoff Notes

- Include branch, last commit, dirty/clean status, and next safe Git action.
