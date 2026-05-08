# AI-Coding-Takeover-SOP Introduction

`AI-Coding-Takeover-SOP` is a reusable SOP package for **AI takeover of coding projects**.

Its goal is not just to make AI "write code," but to enable AI to take over a project in an engineering manner: restore context first, assess risks, break down tasks, then implement in small steps with verification, recording, and committing — and continue working after model switches or session failures.

## What Problem Does It Solve

The most common AI coding problems are not about writing a specific piece of code, but rather:

- New sessions have no context.
- Project state is lost after switching models.
- Unsure where to start when taking over an existing project mid-stream.
- Code is written but docs aren't updated and risks aren't recorded.
- Process drift during long-running work.
- Multiple AI tools overwrite each other during handoff.
- No unified format for tasks, progress, handoffs, and reporting.

`AI-Coding-Takeover-SOP` solves these with file-based specifications.

## Core Philosophy

```text
Do not rely on conversation memory.
All critical state must be written to files and Git.
```

AI should restore state from project files every time it starts work, not from previous conversation:

- `AGENTS.md`: project-level AI entry rules.
- `docs/00_AI_WORKBOOK.md`: project-level startup workflow.
- `HANDOFF.md`: model/tool switching handoff state.
- `WORK_REPORT.md`: human-facing work report.
- `tasks.json`: machine-readable task queue.
- `progress.md`: long-running agent turn-by-turn log.
- `docs/06_PROGRESS.md`: project progress.
- `docs/07_CHANGELOG.md`: change history.
- `docs/08_TECH_NOTES.md`: technical decisions and known issues.
- Git commits: traceable, rollback-able code history.

## When Is It Suitable

Suitable for:

- Initializing AI collaboration standards for new projects.
- Taking over existing codebases.
- Multi-model / multi-tool collaboration, e.g., switching between Codex, Gemini, Claude Code.
- Long-running autonomous AI development tasks.
- AI that needs to test, fix, commit, and hand off autonomously.
- Teams that want to accumulate their own AI coding skills.

Not suitable for:

- One-off small scripts.
- Temporary experiments that need no records or handoffs.
- High-risk production operations without Git, file persistence, or audit trails.

## What's Inside

```text
AI-Coding-Takeover-SOP/
  README.md                 -> quick start
  README.zh-CN.md           -> Chinese quick start
  FILES.zh-CN.md            -> file index
  INTRO.zh-CN.md            -> Chinese introduction
  INTRO.md                  -> this file
  USAGE.zh-CN.md            -> Chinese usage manual
  USAGE.md                  -> English usage manual
  PLAYBOOK.zh-CN.md         -> Chinese scene-based playbook
  PLAYBOOK.md               -> English scene-based playbook
  SOP_AGENTS.md             -> SOP package maintenance rules
  SOP_AGENTS.zh-CN.md       -> Chinese maintenance rules
  EVOLUTION.md              -> SOP self-evolution rules
  EVOLUTION.zh-CN.md        -> Chinese evolution rules
  EVOLUTION_HISTORY.zh-CN.md -> Chinese evolution history
  EVOLUTION_HISTORY.md      -> English evolution history
  EVOLUTION_BACKLOG.zh-CN.md -> Chinese evolution backlog
  EVOLUTION_BACKLOG.md      -> English evolution backlog
  PROMPTS.md                -> English prompt library (canonical)
  PROMPTS.zh-CN.md          -> Chinese prompt library (canonical)
  VERSION.md                -> version record
  VERSION.zh-CN.md          -> Chinese version record
  CHANGELOG.md              -> SOP change log
  CHANGELOG.zh-CN.md        -> Chinese change log
  specification/            -> general specifications
  templates/                -> templates for project initialization
  scripts/                  -> initialization and validation scripts
  skills/                   -> accumulatable general-purpose skills
```

## The Workflow

Standard flow:

```text
TAKEOVER -> RESTORE CONTEXT -> PLAN -> IMPLEMENT -> VERIFY -> RECORD -> COMMIT -> HANDOFF
```

Corresponding actions:

1. **Takeover**: Read project entry points, confirm current state.
2. **Restore Context**: Restore context from docs, Git, handoff files.
3. **Plan**: Select the smallest, lowest-risk, verifiable task.
4. **Implement**: Only implement the current task; no unrelated refactoring.
5. **Verify**: Run tests, builds, browser/API verification.
6. **Record**: Update `HANDOFF.md`, `WORK_REPORT.md`, docs.
7. **Commit**: Create a Git commit for traceability and rollback.
8. **Handoff**: Leave clear state for the next session or model.

## How to Use

From the parent workspace:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

Then tell the AI in the target project:

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md. Do not edit code yet.
Produce a project takeover summary and suggest the safest next task.
```

For more scenarios see:

- `USAGE.md` / `USAGE.zh-CN.md`
- `PLAYBOOK.md` / `PLAYBOOK.zh-CN.md`

## How to Continuously Evolve

This SOP is not static documentation.

Every time reusable lessons emerge from real projects, they should feed back:

```text
Project experience -> Abstract general rules -> Update SOP/templates/prompts -> Add new skill if needed -> Update CHANGELOG
```

Principles:

- Keep project-private details in the project.
- General lessons go into the SOP.
- Repeated workflows become `skills/`.
- All documents can evolve, but must remain reusable, auditable, and secret-free.

## One-Sentence Summary

`AI-Coding-Takeover-SOP` upgrades AI from "can write code" to "can take over, hand off,
verify, and continuously evolve" a coding project with engineering-grade SOPs.
