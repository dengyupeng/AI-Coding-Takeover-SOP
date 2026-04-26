---
name: memory-augmented-coding
description: Enhance AI coding workflows with local-first memory management inspired by OpenChronicle. Use when projects need persistent context across sessions, decision history tracking, or structured handoff state.
---

# Memory-Augmented Coding

## Overview

This skill brings memory-augmented workflows to AI coding projects. It adapts ideas from OpenChronicle (local-first memory, supersede-not-delete history, structured markdown storage) into the AI-Coding-Takeover-SOP framework.

Core principles:
- **Local-first**: all memory stays in project files, no external service required
- **Supersede-not-delete**: old decisions are struck through, not removed
- **Session-aware context**: work is logged per session, with idle detection for natural boundaries
- **Structured frontmatter**: YAML metadata for machine-readable context
- **MCP-ready** (future): memory may be queried via Model Context Protocol in future versions

## When To Use

- Project has accumulated many decisions and needs historical context preserved
- Multiple agents/sessions need to recover "why was this done?"
- Handoff state needs to be more structured than free-text
- Team wants to accumulate reusable memory across projects

## When Not To Use

- Simple single-session tasks
- Projects where file-based memory is sufficient without structuring
- When adding frontmatter would conflict with existing doc formats

## Inputs

- Existing project docs (`docs/`, `HANDOFF.md`, `progress.md`)
- Decision history in `docs/08_TECH_NOTES.md`
- Changelog in `docs/07_CHANGELOG.md`

## Process

### 1. Assess Current Memory State

Check if the project already has:
- `HANDOFF.md` with handoff state
- `progress.md` with turn-by-turn log
- `docs/08_TECH_NOTES.md` with decisions
- `docs/07_CHANGELOG.md` with change history

If yes, proceed to step 2. If no, run project initialization first.

### 2. Apply Supersede-Not-Delete to Decision Records

When updating a decision in `docs/08_TECH_NOTES.md`:

1. Locate the old decision entry
2. Mark it as superseded:
   `~~Old decision text~~ #superseded-by:YYYYMMDD-HHMM-{6-char-hex}`
3. Append new decision entry with:
   - Timestamp heading `[YYYY-MM-DDTHH:MM:SS+08:00]`
   - Reason for change
   - New decision
4. Update the search index if present (e.g., `composer` for PHP, `ctags` for generic code)

Example:
```markdown
## [2026-04-20T10:00:00+08:00] Database choice
~~Use SQLite for local development.~~ #superseded-by:20260422-1430-a1b2c3
**Reason**: Performance requirements changed with user growth.
**New**: Migrate to PostgreSQL for production, keep SQLite for local dev.

## [2026-04-22T14:30:00+08:00] Database choice (updated)
Production uses PostgreSQL 16. Local dev uses SQLite. Migration scripts in `database/migrations/`.
```

### 3. Add Structured Frontmatter to Key Docs

Add YAML frontmatter to `HANDOFF.md`, `WORK_REPORT.md`, `docs/08_TECH_NOTES.md`:

```markdown
---
description: Short summary for agent consumption
status: active | dormant | archived
created: 2026-04-20T10:00:00+08:00
updated: 2026-04-22T14:30:00+08:00
entry_count: 5
needs_compact: false
---
```

Fields:
| Field | Meaning |
| --- | --- |
| `description` | One-line summary for quick scanning |
| `status` | `active` (in use), `dormant` (untouched > N days), `archived` (done) |
| `created` | ISO-8601 timestamp with timezone |
| `updated` | Auto-updated on every write |
| `entry_count` | Cached count of decision/entry blocks |
| `needs_compact` | Flag for compaction when entry_count grows large |

### 4. Structure Handoff Entries as Session-Aware Blocks

In `HANDOFF.md`, log work in session blocks:

```markdown
## Session [2026-04-22T09:00:00+08:00 - 2026-04-22T11:30:00+08:00]

**Goal**: Implement user authentication
**Files**: `app/Http/Controllers/AuthController.php`, `config/sanctum.php`
**Outcome**: Completed. Tests pass. Committed as `a1b2c3d`.

**Decisions made**:
- Use Sanctum instead of Passport (see `docs/08_TECH_NOTES.md#auth-choice`)

**Next agent start here**:
Read `docs/08_TECH_NOTES.md`, then run `php artisan test`.
```

Session boundaries are auto-detected by:
- Idle > 5 minutes between tasks
- App/task switch with no clear continuity
- Max session length 2 hours (force flush)

### 5. (Future) MCP Query Interface

Reserved for future enhancement. When MCP integration is implemented, memory files in `docs/` can be exposed as an MCP resource/tool endpoint so that MCP-capable agents (Claude Code, Cursor, etc.) can query project memory programmatically.

Until implemented, agents should read markdown files directly. See future MCP spec for interface details (do not hardcode function names here).

## Outputs

- Updated `HANDOFF.md` with structured session blocks
- Updated `docs/08_TECH_NOTES.md` with supersede-not-delete history
- Key docs now have YAML frontmatter
- (Future) MCP query endpoint for docs

## Verification

- [ ] Decision updates use `~~old text~~` + `#superseded-by:` format
- [ ] YAML frontmatter is valid and has `description`, `status`, `updated`
- [ ] Session blocks in `HANDOFF.md` have goal, files, outcome, next-step
- [ ] No old decisions were deleted — only marked superseded
- [ ] `docs/07_CHANGELOG.md` still updated in parallel (supersede does not replace changelog)

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Overwriting old decisions | Always use supersede-not-delete; train agent to strike, not delete |
| Frontmatter syntax errors | Validate YAML with `python -c "import yaml; yaml.safe_load(...)"` |
| Sessions too long/short | Tune idle gap (default 5 min) and max session (default 2h) per project |
| MCP section confusion | Mark MCP as future-only; agents read files directly for now |

## Handoff Notes

- The memory-augmented format is backward-compatible: old `HANDOFF.md` without frontmatter still works
- Agents that do not know about supersede-not-delete will still read struck-through text correctly
- Compact large `docs/08_TECH_NOTES.md` when `entry_count > 50` and `needs_compact: true`
