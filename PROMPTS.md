# Prompts

Reusable prompts for AI project takeover. **This is the canonical prompt library for this package.** All prompts in `QUICK_REFERENCE.zh-CN.md`, `USAGE.md`, `USAGE.zh-CN.md`, `PLAYBOOK.md`, and `PLAYBOOK.zh-CN.md` are derived from this file. When updating prompts, update here first, then propagate to other files.

## Usage Rules

- Do not rely on conversation memory; require AI to restore context from files and Git.
- Do not let AI modify application code before producing a takeover summary.
- Do not write keys, private URLs, customer data, or production credentials into prompts.
- For daily development, prioritize reading the project root's `AGENTS.md`, `docs/00_AI_WORKBOOK.md`, `HANDOFF.md`, `WORK_REPORT.md`.
- Only read `AI-Coding-Takeover-SOP/` internal docs as needed: for initialization, recovery, package maintenance, or specific skill invocation.

## Prompt Selection Table

| Scenario | Use |
| --- | --- |
| New or freshly initialized project | New Project Takeover |
| Product/design documents present, auto-generate plan and tasks | Source Document Analysis |
| Existing project, mid-stream takeover | Existing Project Takeover |
| Normal development session | Daily Task Start |
| Model amnesia, session break, tool switch | Session / Model Recovery |
| Long-running autonomous work across sessions | Long-Running Mode |
| Current task is complete | Task Closeout |
| Preparing to end current session | End of Session Handoff |
| Initialization, Git, dependencies, tests, browser failure | Failure Handling |
| Git state is abnormal (detached HEAD, uncommitted changes, etc.) | Git State Anomaly |
| Dependencies fail to install | Dependency Install Failure |
| Tests or build fail | Test or Build Failure |
| Browser verification needed or failed | Browser Verification |
| Need accounts, keys, permissions, or human judgment | Human Intervention Request |
| Real project exposed reusable lessons | SOP Package Evolution |
| Bug fix needed | Bug Fix Flow |
| Pre-launch checklist needed | Pre-Launch Checklist |
| Requirements change mid-development | Requirements Change Handling |
| SOP package already in project root, missing takeover files | SOP Package in Project |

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

## Model Switch Handoff

```text
Prepare for model/tool switch handoff.
Update HANDOFF.md, WORK_REPORT.md, and progress.md if present.
Record the current task, last verification, uncommitted changes, blockers,
risks, and suggested next step.
Check git status and state whether a commit has been made.
Then run refresh-takeover-pack to generate a fresh takeover pack for the next model.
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

## Git State Anomaly

```text
Git state is abnormal. Do not run reset, clean, force push, or overwrite uncommitted changes.
Check git status, current branch, latest 5 commits, user.name, user.email.
Then explain: whether a safe commit is possible, what requires user confirmation,
and the smallest recoverable next step.
```

## Dependency Install Failure

```text
Dependency installation failed. First identify the project's package manager,
lockfile, runtime version, and failed command.
Do not delete lockfiles. Do not arbitrarily upgrade major-version dependencies.
Propose the smallest fix. If network, proxy, system library, or private registry
permissions are needed, pause and explain what the human needs to do.
```

## Test or Build Failure

```text
Test or build failure. Do not delete tests, weaken assertions, or skip failures.
Determine whether the failure was introduced by the current change. Apply the
smallest fix, and rerun the same verification command.
If unfixable, update HANDOFF.md, WORK_REPORT.md, docs/08_TECH_NOTES.md,
and mark the task as blocked.
```

## Browser Verification

```text
Perform browser verification.
Start the project, then execute real user paths in the browser.
Check page display, interactions, console errors, network requests, and key states.
If failing, record URL, operation steps, screenshots/behavior, console errors,
and network requests.
Classify the problem as frontend, backend, database, third-party API, or environment variable.
Apply only the smallest fix, retest with the same path, and record verification evidence in WORK_REPORT.md.
```

## Bug Fix Flow

```text
Process this as a bug fix. Reproduce the issue first; do not guess.
State: reproduction steps, observed error, initial location, minimum fix plan, verification method.
After fixing, add regression verification and update HANDOFF.md, WORK_REPORT.md,
and relevant technical notes.
Follow: Reproduce -> Localize -> Minimize -> Verify -> Guard -> Record -> Commit.
```

## Pre-Launch Checklist

```text
Perform a pre-launch / pre-release check.
Read AGENTS.md, docs/09_DEPLOY_GUIDE.md, docs/10_GIT_WORKFLOW.md,
HANDOFF.md, and WORK_REPORT.md.
Check tests, build, environment variables, database migrations, rollback plan,
and known risks.
Output a GO / NO-GO conclusion and list blockers.
```

Checked items:

- Test results.
- Build results.
- Environment variables.
- Database migrations.
- Rollback plan.
- Monitoring or smoke check.
- Unresolved risks.

## Requirements Change Handling

```text
The requirements have changed. Do not start editing code immediately, and do not discard existing work.
Follow this process:
1. Understand the change: restate the old vs. new requirements as you understand them.
2. Impact assessment: list which completed tasks/files are affected, what can be reused, what needs rollback.
   - If the change touches core logic, APIs, data models, or more than 3 files, refer to AI-Coding-Takeover-SOP/specification/CHANGE_IMPACT_ANALYSIS.md and perform a change impact analysis.
3. Diff display: update the affected SPEC.md or PLAN.md draft, marking the changed sections.
4. Wait for confirmation: present the impact assessment and updated doc drafts; wait for my confirmation before executing.
5. Execute the change:
   - First, roll back or deprecate code explicitly superseded by the new requirements (record the reason).
   - Preserve reusable parts.
   - Implement the new requirements in small, verifiable tasks.
6. Update records: update tasks.json, HANDOFF.md, WORK_REPORT.md, docs/06_PROGRESS.md, and docs/07_CHANGELOG.md.
Prohibited: editing code without impact assessment, discarding existing work without explanation, mixing in unrelated changes.
```

## SOP Package in Project Root

```text
The project root already contains AI-Coding-Takeover-SOP.
Read AI-Coding-Takeover-SOP/USAGE.md and AI-Coding-Takeover-SOP/README.md first.
Do not edit application code.
Check whether the current project already has AGENTS.md, HANDOFF.md,
WORK_REPORT.md, tasks.json, progress.md, and docs/00-10 documents.
Then tell me which takeover files are missing and propose an initialization plan.
```

If files are missing:

```text
Using templates from AI-Coding-Takeover-SOP/templates/, fill in the missing
AI takeover files for this project:
AGENTS.md, HANDOFF.md, WORK_REPORT.md, tasks.json, progress.md, and docs/00-10.
Do not overwrite existing files. If a file already exists, describe differences
first and ask whether to merge.
After completion, check git status and report which files were created.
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

## SOP Package Evolution

```text
Review this project outcome for reusable AI takeover lessons.
Do not copy project-specific details, customer data, secrets, private URLs, or production credentials.
If a lesson is generally useful, propose the smallest update to AI-Coding-Takeover-SOP:
specification rule, template change, script change, prompt, or new skill.
After updating, sync CHANGELOG, VERSION, PACKAGE_MANIFEST, and PACKAGE_HASHES,
then run the package integrity check.
```

## Universal Default Prompt

When unsure which scenario to use:

```text
Enter AI Coding Takeover mode.
Do not edit code yet.
Read AGENTS.md, docs/00_AI_WORKBOOK.md if present, HANDOFF.md if present,
WORK_REPORT.md if present, docs/06_PROGRESS.md, docs/08_TECH_NOTES.md,
and check git status and the latest 5 commits.
Then tell me: current phase, risks, blockers, uncommitted changes,
and the safest next task.
```
