# SOP Evolution Backlog

This document records future capability candidates for `AI-Coding-Takeover-SOP`.

It differs from other files:

- `CHANGELOG.md`: records changes that have already happened.
- `VERSION.md`: records released versions.
- `EVOLUTION_HISTORY.md`: records key trade-offs and evolution rationale.
- This file: records candidate capabilities that "don't enter main specs now, but may later."

Core rules:

- Candidates may be recorded, but must not be written into main specs just because they "look advanced."
- Only enter `specification/`, `templates/`, `scripts/`, or `skills/` when proven valuable, well-bounded, and reusable across real projects.
- Candidates default to tool-neutral; no binding to a specific IDE, plugin, or single model.

## Status Definitions

- `watch`: observed, but not yet designed.
- `planned`: direction confirmed; may be scoped later.
- `specified`: rules or design written; awaiting implementation.
- `adopted`: has entered main specification / template / script / skill.
- `deferred`: postponed; reassess when conditions mature.
- `rejected`: explicitly unsuitable for this package.

## Evaluation Criteria

For a candidate to enter main specs, it must at minimum:

- Be reusable across projects, not tied to specific business logic.
- Be compatible with the existing file system: `AGENTS.md`, `HANDOFF.md`, `WORK_REPORT.md`, `docs/`, `tasks.json`, `progress.md`.
- Not break the package's tool neutrality.
- Have clear boundaries: default-enabled or opt-in, project-layer or workspace-layer, rule or script, main spec or skill.
- Have clear verification methods, not just conceptual descriptions.

## Current Candidates

### EB-002 Workspace/Project Mixed Document Migration Assistant

- Source: real workspaces where root `docs/` carries both workspace-layer and project-layer documents.
- Status: `watch`
- Priority: medium
- Target form: migration guide; script or checklist only if needed.
- Why valuable:
  - Mixed placement often creates dual authority entry points, leaving AI unsure which layer to read first.
- Why not adopted now:
  - Migration strategy depends heavily on existing directory structure; automation carries high risk of accidental damage.
- Re-evaluation conditions:
  - Mixed workspace/project document placement recurs repeatedly.
  - A low-risk migration sequence and rollback method has been summarized.

### EB-003 Project Knowledge Corpus / Long-Term Memory Enhancement Layer

- Source: methodology from `claude-mem`-type persistent memory systems.
- Status: `watch`
- Priority: medium
- Target form: optional enhancement layer spec, not a mandatory plugin dependency.
- Why valuable:
  - May strengthen "cross-session project history retrieval" capability.
  - Helpful for historical investigation and context retrieval in large projects.
- Why not adopted now:
  - The current SOP already provides minimal recoverable fact sources via `HANDOFF.md`, `progress.md`, `docs/`, and Git.
  - Directly introducing specific memory plugins would easily break tool neutrality and privacy boundaries.
- Re-evaluation conditions:
  - A plugin-independent knowledge corpus abstraction that is cross-project reusable emerges.
  - Sensitive information filtering, index hierarchy, and exit mechanisms are clearly defined.

### EB-004 Project Timeline / Evolution Report

- Source: long-term maintained projects need narrative review of "why we got here."
- Status: `watch`
- Priority: low
- Target form: human-readable report template; may supplement `WORK_REPORT` without replacing `CHANGELOG`.
- Why valuable:
  - `CHANGELOG` is good for recording changes, not for explaining evolution arcs.
- Why not adopted now:
  - `EVOLUTION_HISTORY.md` already covers the SOP package's own narrative; whether project-side needs similar files lacks uniform trigger conditions.
- Re-evaluation conditions:
  - Multiple projects encounter the fixed scenario of "needing to quickly explain historical evolution to humans."

### EB-005 Tech-Stack-Specific Starter Skills

- Source: real projects repeatedly show takeover patterns for Laravel, Next.js, Vue, Supabase, WeChat, etc.
- Status: `planned`
- Priority: medium
- Target form: a small number of high-value, verifiable tech-stack-specific skills.
- Why valuable:
  - Extends the general SOP into special-purpose workflows for high-frequency stacks.
- Why not adopted all at once:
  - Without stable boundaries, easily degrades into a large character library or fragmented trick collection.
- Re-evaluation conditions:
  - The same tech stack is reused across multiple projects with minimal process variation.

### EB-006 Curated Sub-Agent Sample Set

- Source: role organization approaches from `agency-agents`-type projects, plus the existing `SUBAGENT_TEMPLATE.md`.
- Status: `deferred`
- Priority: low
- Target form: a small number of evidence-driven samples, not a large-scale role library.
- Why valuable:
  - Helps ground the "template" in a few high-frequency collaboration role samples.
- Why deferred:
  - The sub-agent template and usage boundaries need to be solidified first.
  - Introducing too many roles too early would dilute this package's primary positioning as an "engineering takeover SOP."
- Re-evaluation conditions:
  - 2-3 stable sub-agent roles repeatedly appear in real projects with clear boundaries.

## Archived Candidates

The following candidates have been formally adopted and implemented. They are preserved here for historical reference:

### [Archived] EB-001 Workspace Initialization Script

- Original status: `adopted`
- Adopted version: 0.11.0
- Implementation: `scripts/init-agent-workspace.ps1`, `scripts/init-agent-workspace.sh`
- Notes: Independent workspace initialization scripts implemented in 0.11.0, with `workspace.config.json` and health checks added in 0.12.0.

### [Archived] EB-007 Generated Takeover Pack / Takeover Summarizer

- Original status: `adopted`
- Adopted version: 0.13.0
- Implementation: `specification/TAKEOVER_PACK.md`, `scripts/generate-takeover-pack.ps1/.sh`
- Notes: Outputs `TAKEOVER_BRIEF.md` and `TAKEOVER_MANIFEST.json`, supporting project-level, workspace-level, and focused modes.

### [Archived] EB-008 Takeover Pack Auto-Refresh and Closeout Hooks

- Original status: `adopted`
- Adopted version: 0.14.0
- Implementation: `scripts/refresh-takeover-pack.ps1`, `scripts/refresh-takeover-pack.sh`
- Notes: Supports four trigger modes: `task_closeout`, `model_switch`, `workspace_check`, `manual`.

### [Archived] EB-009 Takeover Pack Freshness / Git Tracking Strategy

- Original status: `done`
- Adopted version: 0.14.1
- Implementation: `specification/TAKEOVER_PACK.md` (updated), `scripts/generate-takeover-pack.ps1/.sh` (updated), `scripts/test-takeover-pack-freshness.ps1/.sh`
- Notes: Defines source-of-truth drift and Git drift as primary freshness checks, defaults `takeover-pack/` to gitignore, 7-day soft warning threshold.

## Usage Rules

When recording a new idea in this file, at minimum specify:

- Source project or reference material.
- Currently observed capability.
- Why it should not enter main specs now.
- Conditions for future re-evaluation.
- Expected landing area: `specification/`, `templates/`, `scripts/`, or `skills/`.

When a candidate is formally adopted:

1. Write the actual rule or implementation into main files first.
2. Update `CHANGELOG`, `VERSION`, `PACKAGE_MANIFEST.json`, and `PACKAGE_HASHES.json`.
3. Record the adoption rationale in `EVOLUTION_HISTORY.md`.
4. Then move the candidate from "Current Candidates" to the "Archived Candidates" section.
