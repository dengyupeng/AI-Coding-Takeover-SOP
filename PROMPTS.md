# Prompts

Reusable prompts for AI project takeover.

`QUICK_REFERENCE.zh-CN.md` contains the shortest Chinese copy-paste entries. This file keeps the fuller reusable prompt library aligned with `USAGE.zh-CN.md` and `PLAYBOOK.zh-CN.md`.

## New Project Takeover

```text
Read AGENTS.md and docs/00_AI_WORKBOOK.md. Do not edit application code yet.
Check HANDOFF.md, WORK_REPORT.md, docs/06_PROGRESS.md, docs/08_TECH_NOTES.md,
git status, and the latest 5 commits.
Then produce a takeover summary: project type, tech stack, current phase,
uncommitted changes, risks, blockers, and the safest next task.
```

## Source Document Analysis

```text
This is a new project with product/design documents in docs/source/.
Read AGENTS.md and docs/00_AI_WORKBOOK.md first. Do not edit application code yet.
Then read all files in docs/source/.
If AI-Coding-Takeover-SOP/skills/spec-plan-from-source-docs/SKILL.md exists, read it and follow its process.
If not, follow this flow:
1. Analyze all source documents and produce docs/source/ANALYSIS_SUMMARY.md.
2. Draft SPEC.md from the analysis. Mark insufficient sections with [NEEDS CLARIFICATION].
3. Present the draft SPEC, assumptions, and open questions. Wait for my confirmation.
4. After confirmation, break the spec into PLAN.md (small, verifiable, single-session tasks).
5. Present the draft PLAN. Wait for my confirmation.
6. After confirmation, generate tasks.json, fill docs/01-03, update HANDOFF.md and WORK_REPORT.md, commit.
Wait for my confirmation before proceeding to each next step.
```

## Existing Project Takeover

```text
You are taking over an existing project. Do not edit code yet.
Read AGENTS.md, docs/00_AI_WORKBOOK.md if present, HANDOFF.md if present,
docs/06_PROGRESS.md, docs/08_TECH_NOTES.md, then check git status and the latest 5 commits.
Report project type, tech stack, current phase, uncommitted changes,
known risks, blockers, and the safest next step.
```

## Daily Task Start

```text
Read AGENTS.md, HANDOFF.md, WORK_REPORT.md, tasks.json if present,
docs/06_PROGRESS.md, and docs/08_TECH_NOTES.md.
Select one small, low-risk, verifiable task.
Before changing files, state the goal, files involved, out-of-scope items,
verification method, and rollback method.
Do not expand scope without confirmation.
```

## Session / Model Recovery

```text
You are recovering from an interrupted AI coding session. Do not continue from memory.
Read AGENTS.md, docs/00_AI_WORKBOOK.md if present, HANDOFF.md if present,
progress.md if present, docs/06_PROGRESS.md, docs/08_TECH_NOTES.md,
then check git status and the latest 5 commits.
Summarize current state, uncommitted changes, last verified result, risks, and next step.
```

## Long-Running Mode

```text
Read AGENTS.md, HANDOFF.md, tasks.json, progress.md, and docs/06_PROGRESS.md.
Pick the next pending unblocked task.
Implement only that task, verify it, update records, commit the work,
and report the commit hash.
```

## Task Closeout

```text
Close out the current task.
Run relevant verification, update HANDOFF.md, WORK_REPORT.md, required docs,
and tasks.json/progress.md if used.
Then check git status and git diff --stat, commit the work,
and report the change scope, verification result, commit hash, unverified areas, and next steps.
```

## End Of Session Handoff

```text
Before ending this session, update HANDOFF.md and WORK_REPORT.md.
If long-running mode is used, also update progress.md and tasks.json.
Record current branch, last commit, verification results, in-progress work,
blockers, risks, and the next recommended step.
Check git status and state whether there are uncommitted changes.
Do not leave ambiguous state for the next model.
```

## Failure Handling

```text
The current task failed. Do not bypass the failure or mark the task done.
Handle it in this order:
1. Record the failed command, logs, screenshots, or observed behavior.
2. Classify the problem: initialization, Git, dependencies, tests, build,
runtime, third-party service, permissions, or unclear requirements.
3. Propose the smallest fix and explicitly state what will not be changed.
4. If safe, apply the smallest fix and rerun verification.
5. If not safe, stop and update HANDOFF.md, WORK_REPORT.md, and docs/08_TECH_NOTES.md if needed.
Report the failure reason, attempted actions, current state, required human input, and next step.
```

## Human Intervention Request

```text
This task requires human intervention. Stop high-risk actions and report:

Human intervention request:
- Blocker:
- Current state:
- Already tried:
- Why the agent cannot continue:
- What the human needs to provide:
- Risk:
- Next agent step after human action:

Also update HANDOFF.md, WORK_REPORT.md, progress.md if used,
tasks.json if used by marking the current task blocked,
and docs/08_TECH_NOTES.md if a technical decision or failure mode was involved.
```

## Package Evolution

```text
Review this project outcome for reusable AI takeover lessons.
Do not copy project-specific details, customer data, secrets, private URLs, or production credentials.
If a lesson is generally useful, propose the smallest update to AI-Coding-Takeover-SOP:
specification rule, template change, script change, prompt, or new skill.
After updating, sync CHANGELOG, VERSION, PACKAGE_MANIFEST, and PACKAGE_HASHES,
then run the package integrity check.
```

