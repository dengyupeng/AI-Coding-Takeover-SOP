# Handoff

This file is the model-neutral handoff state for AI-assisted development.

Update it before switching models/tools, ending a session, pausing work, or handing the project to another agent.

## Current State

- Project:
- Repository/path:
- Branch:
- Current phase:
- Current task:
- Task source: `tasks.json` | `PLAN.md` | `docs/06_PROGRESS.md` | other:
- Last commit:
- Last verified:

## Recently Completed

- [YYYY-MM-DD HH:mm] [What was completed, with commit hash if available]

## In Progress

- Task:
- Goal:
- Files currently involved:
- Current status:
- Known partial work:

## Open Tasks

- [ ] [Next task]
- [ ] [Future task]

## Blockers / Risks

- [Blocker or risk]
- Required human input:

## Verification State

```text
Last commands run:
- [command] -> [result]

Manual/browser verification:
- [what was checked] -> [result]

Not yet verified:
- [item]
```

## Recovery Commands

```bash
# Install dependencies
[command]

# Run development server
[command]

# Run tests
[command]

# Run build
[command]
```

## Next Recommended Step

[One concrete next action that a new agent can safely take.]

## Notes for Next Agent

- Do not assume conversation history is available.
- Read `AGENTS.md` first.
- If present, read `docs/00_AI_WORKBOOK.md` next.
- Check `git status` before editing.
- Do not overwrite uncommitted changes without understanding them.
