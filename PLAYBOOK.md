# AI Coding Takeover Playbook

This Playbook is for execution. It answers: when a project arrives, what should AI do, in what order, for different phases and scenarios.

Principles:

- Take over first, then develop.
- Restore context first, then decide the next step.
- Verify in small steps first, then expand scope.
- All state written to files and Git, not relying on conversation memory.
- All documents evolve; reusable lessons from real projects feed back into the SOP and skills.

> **Prompt reference**: All prompts in this file are derived from `PROMPTS.md` and `PROMPTS.zh-CN.md` — the canonical prompt library. For the complete set of prompts, consult those files.

## Scenario 0: Multiple Projects in One Workspace

Applies to: directories like `Code/` that contain multiple independent projects, or frontend/backend split-repo systems.

### Human Executes

Initialize the workspace layer first, not treating the workspace root as a project root:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir
```

Linux/macOS:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir
```

To preview first:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-workspace.ps1 -WorkspacePath E:\2026\Code -WorkspaceMode multi_project_systems -CreateWorkspaceAgents -CreateSystemsDir -DryRun
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-workspace.sh --workspace-path ./Code --workspace-mode multi_project_systems --create-workspace-agents --create-systems-dir --dry-run
```

### Completion Criteria

- [ ] Workspace has `workspace.config.json`
- [ ] Workspace has `docs/WORKSPACE_PROJECT_MAP.md`
- [ ] `AGENTS.md` present if needed
- [ ] `docs/systems/` present if needed
- [ ] `workspace.config.json` edited with mode, repos, git profiles, and `takeover_enabled`
- [ ] `test-workspace-readiness` has been run
- [ ] No project-level `docs/00-10` generated at workspace root
- [ ] Follow up with project-level initialization per real repo

## Scenario 1: New Project — First Steps

Applies to: empty project, new repo, freshly created business directory.

### Human Executes

From parent workspace:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git
```

If the SOP package is already copied into the project root, from the project root:

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath . -InitGit
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path . --init-git
```

### First Prompt for AI

See `PROMPTS.md` — New Project Takeover.

### AI Must Output

```text
Project Takeover Summary:
- Project type:
- Tech stack:
- Current phase:
- Git status:
- Missing docs:
- Risks / Blockers:
- Safest next step:
```

### Completion Criteria

- [ ] Project root has `AGENTS.md`.
- [ ] `HANDOFF.md`, `WORK_REPORT.md` present.
- [ ] `docs/00-10` present.
- [ ] Git initialized or status explained.
- [ ] AI did not modify application code before takeover summary.

## Scenario 1b: New Project with Product/Design Docs

Applies to: new project initialization with existing product docs, feature design docs (PRD, product specs, feature designs, API contracts, user stories). AI analyzes the documents, auto-plans tasks, and executes one by one after human confirmation.

### Human Executes

From parent workspace (add `-SourceDocs` to specify doc path):

```powershell
.\AI-Coding-Takeover-SOP\scripts\init-agent-project.ps1 -TargetPath E:\2026\Code\your-project -CopyPackage -InitGit -SourceDocs C:\path\to\design-docs
```

Linux/macOS:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/init-agent-project.sh --target-path ./your-project --copy-package --init-git --source-docs /path/to/design-docs
```

### First Prompt for AI

See `PROMPTS.md` — Source Document Analysis.

### AI Execution Order

1. Read project entry-point docs.
2. Read all files in `docs/source/`.
3. Generate `docs/source/ANALYSIS_SUMMARY.md`.
4. Draft SPEC.md; mark insufficient areas `[NEEDS CLARIFICATION]`.
5. **GATE 1**: Present SPEC draft + assumptions + open questions; wait for human confirmation.
6. Draft PLAN.md following engineering rules.
7. **GATE 2**: Present PLAN draft; wait for human confirmation.
8. Generate tasks.json, fill docs/01-03, update state files, commit.

### Completion Criteria

- [ ] All files in `docs/source/` have been read and appear in ANALYSIS_SUMMARY.md.
- [ ] Every requirement in SPEC.md references a source document.
- [ ] Human confirmed SPEC before PLAN began (GATE 1 passed).
- [ ] Human confirmed PLAN before tasks.json was generated (GATE 2 passed).
- [ ] Tasks in tasks.json are small enough for a single session.
- [ ] No requirements were invented beyond the source documents.

## Scenario 2: Taking Over an Existing Project

Applies to: existing code, existing commit history, partially completed by someone else, discontinuous context.

### Prompt for AI

See `PROMPTS.md` — Existing Project Takeover.

### AI Execution Order

1. Read project entry-point docs.
2. Check Git status.
3. View recent commits.
4. Identify tech stack and startup commands.
5. Identify missing takeover files.
6. Output takeover summary.
7. Wait for user confirmation before editing code.

### Prohibited

- Editing code without reading context first.
- Large-scale refactoring immediately.
- Overwriting uncommitted changes.
- Deleting old docs or historical code.
- Overriding confirmed decisions in `docs/08_TECH_NOTES.md`.

## Scenario 3: SOP Package Already Copied into Project Root

Applies to:

```text
your-project/
  AI-Coding-Takeover-SOP/
```

### First Prompt

See `PROMPTS.md` — SOP Package in Project Root.

### If Files Are Missing

See `PROMPTS.md` — SOP Package in Project Root (file-filling variant).

### Next Step

After takeover files are filled in, return to "Scenario 2: Taking Over an Existing Project."

## Scenario 4: Starting a Task

Applies to: implementing a feature, fixing a bug, changing a page, adding an API.

### Prompt for AI

See `PROMPTS.md` — Daily Task Start.

### AI Must State Before Starting

```text
Task Plan:
- Goal:
- Files involved:
- Out of scope:
- Verification method:
- Rollback method:
- Risks:
```

### Task Granularity Standard

A task should satisfy:

- Completable in a single session.
- Independently verifiable.
- Not mixed with unrelated refactoring.
- Ideally does not modify more than 5 core files.

## Scenario 5: Completing a Task

Applies to: implementation complete, bug fixed, docs migrated.

### AI Must Execute

1. Run relevant verification.
2. Update `HANDOFF.md`.
3. Update `WORK_REPORT.md`.
4. Update `tasks.json` and `progress.md` if using long-running mode.
5. Update `docs/06_PROGRESS.md` and `docs/07_CHANGELOG.md`.
6. If there are technical decisions, risks, or pitfalls, update `docs/08_TECH_NOTES.md`.
7. Check `git status` and `git diff --stat`.
8. Create a Git commit.
9. If handing off to another model, editor, or session, run `refresh-takeover-pack`.
10. If reusing an old takeover pack that wasn't just refreshed, run `test-takeover-pack-freshness` first.
11. Report commit hash, verification result, and next step.

### Closeout Prompt

See `PROMPTS.md` — Task Closeout.

### Not Allowed

- Saying only "done."
- Not updating handoff records.
- Marking done without verification.
- Combining multiple unrelated tasks into one commit.

## Scenario 6: Iterating on an Existing Project

Applies to: a project already taken over, continuing development.

### Per Iteration

```text
READ -> SELECT -> PLAN -> IMPLEMENT -> VERIFY -> RECORD -> COMMIT -> NEXT
```

### Prompt for AI

See `PROMPTS.md` — Daily Task Start.

### Iteration Priority

Prioritize:

1. Issues blocking the main flow.
2. Verifiable small features.
3. Missing tests and docs.
4. Convergence of known risks.

Be cautious with:

- Large refactors.
- Database schema changes.
- auth/payment/security-related logic.
- Production deployment config.

## Scenario 7: Bug Fix

Applies to: malfunction, test failure, build failure, online/local errors.

### Prompt for AI

See `PROMPTS.md` — Bug Fix Flow.

### AI Process

1. Reproduce: replicate the issue.
2. Localize: find the cause.
3. Minimize: smallest fix.
4. Verify: confirm it works.
5. Guard: add test or regression guard.
6. Record: update records.
7. Commit: create commit.

## Scenario 8: Browser / UI Verification

Applies to: frontend pages, login/registration, forms, admin panels, end-to-end flows.

### Prompt for AI

See `PROMPTS.md` — Browser Verification.

### Verification Record Must Include

- Visited URL.
- Operation path.
- Observed behavior.
- Console/network errors.
- Fix applied.
- Retest result.

## Scenario 9: Model / Tool Switch

Applies to: Codex -> Gemini, Gemini -> Claude Code, session disconnected and reopened.

### Before Current Model Ends

First, refresh a takeover pack to give the next model or editor minimal reading order. The refresh script runs readiness checks first, then generates the latest takeover pack:

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code\your-project -Trigger model_switch
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./your-project --trigger model_switch
```

If at workspace layer and explicitly handing off to a specific repo or system:

```powershell
.\AI-Coding-Takeover-SOP\scripts\refresh-takeover-pack.ps1 -TargetPath E:\2026\Code -FocusRepo your-project -Trigger workspace_check
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/refresh-takeover-pack.sh --target-path ./Code --focus-repo your-project --trigger workspace_check
```

Output:

```text
takeover-pack/TAKEOVER_BRIEF.md
takeover-pack/TAKEOVER_MANIFEST.json
```

### Model Switch Prompt

See `PROMPTS.md` — Model Switch Handoff.

### When New Model Takes Over

If the takeover pack is not freshly generated (e.g., previous model didn't refresh), check freshness first:

```powershell
.\AI-Coding-Takeover-SOP\scripts\test-takeover-pack-freshness.ps1 -TargetPath E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-takeover-pack-freshness.sh --target-path ./your-project
```

If freshness check passes, then let the new model read:

```text
You are taking over project state left by another model. Do not edit code yet.
First read takeover-pack/TAKEOVER_BRIEF.md.
Then incrementally read the original files in the read_order from takeover-pack/TAKEOVER_MANIFEST.json.
If needed, supplement with optional_reads.
Finally, check git status and the latest 5 commits, and restate: current state,
risks, uncommitted changes, and next step suggestion.
```

## Scenario 10: Session Failure or Model Amnesia

Applies to: context lost, AI clearly forgot the project, conversation history unavailable.

### Recovery Prompt

See `PROMPTS.md` — Session / Model Recovery.

Recovery must finish before resuming the original task.

## Scenario 11: Long-Running Autonomous Mode

Applies to: AI running continuously across multiple sessions, auto-picking tasks, verifying, committing.

### Prerequisites

- Tasks in `tasks.json` are small enough.
- Each task has acceptance criteria.
- Each task has a verification method.
- `progress.md` used for per-turn handoff.
- Git can commit.

### Per-Turn Prompt

See `PROMPTS.md` — Long-Running Mode.

### Per-Turn End Conditions

- Current task is done or blocked.
- State files updated.
- Commit created or reason for not committing explained.
- Next turn can recover from files.

## Scenario 12: Pre-Launch Checklist

Applies to: preparing to release, deploy, merge into main branch.

### Prompt for AI

See `PROMPTS.md` — Pre-Launch Checklist.

### Must Check

- Test results.
- Build results.
- Environment variables.
- Database migrations.
- Rollback plan.
- Monitoring or smoke check.
- Unresolved risks.

## Scenario 13: SOP Self-Evolution

Applies to: real projects expose process flaws, prompts that don't work well, missing template fields, or workflows that could be reusable.

### Prompt for AI

See `PROMPTS.md` — SOP Package Evolution.

### Evolution Rules

- Project details stay in the project.
- General rules enter the SOP.
- Repeated workflows become `skills/`.
- Prompt improvements go into `PROMPTS.md` or the Playbook.
- Every evolution must update `CHANGELOG.md`.

### Version Bump Procedure (mandatory on every release)

To prevent version mismatch between `PACKAGE_MANIFEST.json`, `CHANGELOG.md`, and `PACKAGE_HASHES.json`:

1. **Prepare CHANGELOG entries** (optional). The script auto-inserts the version block. To pre-fill entries, pass `-ChangelogEntry` (PowerShell) or `--changelog-entry` (Bash) one or more times. If omitted, a placeholder line is inserted for manual editing later.
2. **Run the bump-version script** (Windows: `.ps1`, Linux/macOS: `.sh`):
   ```powershell
   # Windows
   powershell -ExecutionPolicy Bypass -File scripts/bump-version.ps1 -NewVersion "0.21.0" -ReleaseDate "2026-04-27"
   ```
   ```bash
   # Linux/macOS
   bash scripts/bump-version.sh --new-version "0.21.0" --release-date "2026-04-27"
   ```
   This atomically updates:
   - `PACKAGE_MANIFEST.json` (`version` + `release_date`)
   - `CHANGELOG.md` (inserts version block if not present)
   - `PACKAGE_HASHES.json` (rehashes all files)
3. **Verify**: check that all three files show the same version.
4. **Commit**: version bump + changelog + manifest sync must be in the same commit.

**Do NOT manually edit version numbers in individual files.** Always use the version bump script:
- Windows: `powershell -ExecutionPolicy Bypass -File scripts/bump-version.ps1 -NewVersion "X.Y.Z"`
- Linux/macOS: `bash scripts/bump-version.sh --new-version "X.Y.Z"`
- Or use `-DryRun` / `--dry-run` to preview before applying.

## Scenario 14: Failure Scenario Handling

Applies to: initialization failure, Git not configured, dependency install failure, test failure, build failure, browser verification failure, AI needs human intervention.

Core principles:

- Do not bypass failures.
- Do not mark failed tasks as complete.
- Do not delete tests or lower acceptance criteria to pass.
- First classify the problem type, then apply the smallest fix.
- When unable to safely fix, pause and request human intervention.

### General Failure Handling Prompt

See `PROMPTS.md` — Failure Handling.

### Initialization Failure

Common causes:

- Target path does not exist or insufficient permissions.
- Existing files conflict with templates.
- Script execution policy restrictions.
- SOP package incomplete or hash mismatched.

AI should:

1. Run `-DryRun` or equivalent preview first.
2. Do not overwrite existing `AGENTS.md`, `docs/`, `HANDOFF.md`, `WORK_REPORT.md`.
3. List conflicting files and suggested merge approaches.
4. Run package integrity check.
5. If permission or execution policy issues, provide manual guidance; do not elevate permissions.

Recommended Prompt:

See `PROMPTS.md` — Failure Handling (with initialization-specific guidance).

### Git Not Configured or Git State Abnormal

Common causes:

- Current directory is not a Git repository.
- `user.name` / `user.email` not configured.
- Uncommitted changes present.
- Current branch unsuitable for committing.
- Remote not configured or has divergent history.

AI should:

1. Run `git status`, `git branch --show-current`, `git log --oneline -5`.
2. Check `git config user.name` and `git config user.email`.
3. If not a Git repo, ask user whether to initialize first.
4. If uncommitted changes exist, explain source and impact; do not overwrite or roll back.
5. For push, remote change, or force operations, must request human confirmation.

Recommended Prompt:

See `PROMPTS.md` — Git State Anomaly.

### Dependency Install Failure

Common causes:

- Network or registry unavailable.
- Lockfile and package manager mismatch.
- Node/Python/PHP/Java version mismatch.
- Native dependencies missing system libraries.
- Permission, cache, or proxy issues.

AI should:

1. Identify project package manager and lockfile.
2. Do not arbitrarily delete lockfiles.
3. Do not directly upgrade major-version dependencies.
4. Record failed command and complete error summary.
5. Prioritize using project's existing install commands.
6. If source switch, proxy, system library, or credentials are needed, pause and request human intervention.

Recommended Prompt:

See `PROMPTS.md` — Dependency Install Failure.

### Test or Build Failure

Common causes:

- Real bug.
- Test environment missing configuration.
- Snapshot or mock expired.
- Type, lint, formatting failure.
- Change scope affected public interfaces.

AI should:

1. Save failed command and key errors.
2. Determine if failure was introduced by current change.
3. Only fix issues related to the current task.
4. Do not delete tests, lower assertions, or skip failing tests unless user confirms.
5. Rerun same command after fixing.
6. If unfixable, mark task as blocked and record next step.

Recommended Prompt:

See `PROMPTS.md` — Test or Build Failure.

### Browser Verification Failure

Common causes:

- Frontend rendering error.
- API request failure.
- Login/session state abnormal.
- Database or third-party service returned abnormal response.
- Mobile layout overflow or interaction broken.

AI should:

1. Record accessed URL, operation path, failed page, and console/network errors.
2. Distinguish frontend, backend, database, third-party API, environment variable issues.
3. Prioritize smallest end-to-end fix.
4. Retest with same user path after fix.
5. If involving real accounts, payments, production data, or external submission actions, request human confirmation first.

Recommended Prompt:

See `PROMPTS.md` — Browser Verification.

### Source Document Analysis Failure

Possible failures:

- AI invented requirements not mentioned in source documents.
- AI skipped confirmation gate (SPEC gate or PLAN gate).
- `ANALYSIS_SUMMARY.md` missed some source documents.
- SPEC contains unmarked assumptions (should be marked `[NEEDS CLARIFICATION]`).

Handling:

```text
Source document analysis problem. Do not proceed to generate tasks.json.
Check:
1. Whether ANALYSIS_SUMMARY.md covers all files in docs/source/.
2. Whether every requirement in SPEC.md references a source document.
3. Whether there are unmarked [NEEDS CLARIFICATION] assumptions.
4. Whether SPEC confirmation or PLAN confirmation was skipped.
If problems found, roll back to the corresponding gate, present again, and wait for my confirmation.
```

### AI Requests Human Intervention

Situations requiring mandatory human intervention:

- Real keys, accounts, verification codes, payments, production permissions needed.
- Production config, CI/CD, infrastructure, or database migration strategy changes needed.
- Unsure files need to be deleted or overwritten.
- Multiple consecutive verification failures.
- Requirements, acceptance criteria, or security boundaries unclear.

AI must output:

```text
Human Intervention Request:
- Blocker:
- Current state:
- Already tried:
- Why agent cannot continue:
- What human needs to provide:
- Risks:
- Next agent step after human action:
```

Also update:

- `HANDOFF.md`
- `WORK_REPORT.md`
- `progress.md`, if using long-running mode
- `tasks.json`, marking current task as `blocked`
- `docs/08_TECH_NOTES.md`, if technical decisions or pitfalls involved

## Scenario 15: Requirements Change

Applies to: mid-development requirement adjustments, scope changes, product direction tweaks, or user feedback causing requirement modifications.

Core principles:

- Do not assume a change is small and jump straight to editing code.
- Assess impact first, present the change plan, wait for confirmation, then execute.
- Do not discard existing work unless explicitly superseded by new requirements and the reason is recorded.

### Prompt for AI

See `PROMPTS.md` — Requirements Change Handling.

### AI Execution Order

1. **Understand**: restate the old vs. new requirements as you understand them.
2. **Assess** (impact): list affected tasks, files, reusable parts, and parts needing rollback.
   - If touching core logic, APIs, data models, or more than 3 files, execute the `CHANGE_IMPACT_ANALYSIS.md` workflow.
3. **Diff**: update affected SPEC.md / PLAN.md drafts, marking changed sections.
4. **GATE**: present impact assessment and updated doc drafts; wait for human confirmation.
5. **Execute** the change:
   - Roll back or deprecate code explicitly superseded by new requirements; record the reason.
   - Preserve reusable parts.
   - Implement the new requirements in small, verifiable tasks.
6. **Record**: update tasks.json, HANDOFF.md, WORK_REPORT.md, docs/06_PROGRESS.md, docs/07_CHANGELOG.md.

### AI Must Output

```text
Requirements Change Impact Assessment:
- Old vs. new requirement diff:
- Affected completed tasks:
- Affected files:
- Reusable parts:
- Parts to rollback/deprecate:
- Overall risk:
- Proposed change plan (small task list):
- Questions requiring human confirmation:
```

### Prohibited

- Editing code without impact assessment.
- Discarding completed code without recording the reason.
- Mixing unrelated requirements or refactoring into the change.
- Skipping SPEC/PLAN document updates.
- Executing large-scale changes without waiting for human confirmation.

## Phase Overview

| Phase | Goal | Key Files | What AI Must Not Do |
| --- | --- | --- | --- |
| Init | Establish takeover files | `AGENTS.md`, `docs/00-10` | Must not modify application code |
| Takeover | Restore context | `HANDOFF.md`, `docs/06`, `docs/08` | Must not guess current state |
| Plan | Select small task | `tasks.json`, `docs/06` | Must not expand scope |
| Implement | Small-step development | Source + tests | Must not do unrelated refactoring |
| Verify | Prove it works | Tests/build/browser | Must not just say "looks OK" |
| Record | Handoff-ready | `HANDOFF.md`, `WORK_REPORT.md` | Must not omit records |
| Commit | Rollback-able | Git commit | Must not commit secrets |
| Evolve | Accumulate SOP/skills | `CHANGELOG.md`, `skills/` | Must not write project secrets |

## Most Important Default Prompt

When unsure which scenario to use:

See `PROMPTS.md` — Universal Default Prompt.
