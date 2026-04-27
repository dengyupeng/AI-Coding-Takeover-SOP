# SOP Evolution History

This document records the key evolution process, trade-off rationale, and accumulated engineering judgment of `AI-Coding-Takeover-SOP`.

It differs from `CHANGELOG.md`:

- `CHANGELOG.md` records "what changed."
- `VERSION.md` records "what capabilities each version released."
- This file records "why it evolved this way, which approaches were adopted, which were discarded, and how to continue evolving."

## Why Record Evolution History

It's useful.

The AI Takeover Coding SOP itself changes continuously. Looking only at the final files, later AIs or humans might not know why a certain rule exists, or which approaches have already been discussed and discarded. Recording evolution history avoids repeated debates and reinventing the wheel, and helps new models understand the package's design intent after session amnesia.

## Current Evolution Mainline

### 0.21.0: First Tech-Stack-Specific Takeover Skill

The package had already accumulated general takeover skills, but repeated Laravel + Filament work showed that startup recovery and safe change paths benefit from one framework-aware layer.

Adopted:

- Added `skills/laravel-filament-takeover`.
- Focused the skill on reading order, framework entrypoints, migration safety, policy/auth checks, and Filament resource tracing.
- Cleaned high-visibility English entry docs where encoding noise was lowering actual usability.

Key judgments:

- A stack-specific skill should narrow recovery and verification, not become a framework encyclopedia.
- The first specialized skill should prove that package-neutral guidance can still be concrete enough to save takeover time.
- Documentation quality is part of package quality; a manual with visible encoding noise is functionally incomplete even if the file exists.

### 0.1.0: Forming a Reusable Package

The initial goal was to organize scattered specs into an AI coding takeover package copiable into project roots.

Core structure formed:

- `README` / `USAGE` / `PLAYBOOK`: entry points, usage, scenario-based workflows.
- `specification/`: engineering rules, Git, long-running, continuity recovery, safety, review.
- `templates/`: `AGENTS.md`, `HANDOFF.md`, `WORK_REPORT.md`, `tasks.json`, `docs/` for target projects.
- `scripts/init-agent-project.ps1`: initialize target project.
- `skills/`: future reusable skill accumulation.

Key judgments:

- Do not rely on conversation memory; state must land in files.
- Each task: small-step execution, verification, recording, committing.
- SOP package must be project-agnostic; no business-private info.

### 0.2.0: Safety, Permissions, Verification Enhancement

External feedback pointed out missing permission boundaries, safety checks, acceptance criteria, human intervention, and environment isolation. Judged these suggestions as valid.

Adopted:

- Added `PERMISSIONS_AND_SAFETY.md`.
- Enhanced `AGENTS.md`, `00_AI_WORKBOOK.md`, `tasks.json`, `WORK_REPORT.md`.
- Added permission level, runtime environment, human intervention, verification evidence, commit requirements to tasks.

Discarded:

- Did not scatter safety rules across multiple files.

Rationale:

- The biggest risk in long-running autonomous AI development is not inability to code, but exceeding authority, skipping verification, forgetting handoffs, accidentally touching production or secrets.

### 0.2.1: Unified Safety Authority Entry

Another suggestion proposed adding `SECURITY_BOUNDS.md`. Judged not to replicate.

Adopted:

- Made `PERMISSIONS_AND_SAFETY.md` the single safety authority entry.
- Referenced it in engineering, Git, long-running, and review specs.
- Added preflight check before takeover.

Discarded:

- Did not add a duplicate `SECURITY_BOUNDS.md`.

Rationale:

- Dual safety documents create conflicts. When AI switches models or loses session memory, multiple similar authority entries increase execution ambiguity.

### 0.3.0: Project Takeover Readiness Checks

To address "can the project actually be taken over after copying the SOP," added read-only check scripts.

Added:

- `scripts/test-takeover-readiness.ps1`

Checks: required file existence, `AGENTS.md` / `00_AI_WORKBOOK.md` containing key entries and safety rules, `tasks.json` required fields, Git state takover-readiness, sensitive file risks.

Key judgment:

- Real project takeover should check first, not let AI modify code directly.

### 0.4.0: Initialization Dry Run

To reduce old-project takeover risk, added `-DryRun` to initialization scripts.

Adopted:

- Preview what directories, files, and Git operations would be created before actual initialization.
- `-DryRun` writes no files, initializes no Git, modifies no Git config.

Rationale:

- When taking over an old project, directly writing template files may overwrite existing conventions. Preview first is safer.

### 0.5.0: Cross-Platform Support and Machine-Readable Manifest

User asked about Linux support. Judged to complete Bash scripts and add manifest.

Added:

- `PACKAGE_MANIFEST.json`
- `init-agent-project.sh`
- `test-takeover-readiness.sh`
- `test-package-integrity.ps1`
- `test-package-integrity.sh`

Key judgments:

- Windows uses PowerShell.
- Linux/macOS should not depend on PowerShell; should have native Bash entry points.
- The package itself needs integrity checks to avoid missing files after copy, backup, or evolution.

### 0.6.0: Package Hash Verification

To further prevent copy corruption, missed changes, and manifest-file inconsistency, added SHA256 hash manifest.

Added:

- `PACKAGE_HASHES.json`
- `update-package-hashes.ps1`
- `update-package-hashes.sh`

Enhanced:

- `test-package-integrity` now validates hashes.
- `SOP_AGENTS` added maintenance requirement: after modifying package, update manifest, recompute hashes, run integrity check.

Key judgments:

- Hashes should not be maintained manually; must be generated by scripts.
- `PACKAGE_HASHES.json` itself is excluded from hashing to avoid self-reference.

### 0.7.0: First Batch of Local Skills

Selected the highest-frequency, highest-cross-project-value directions from `agent-skills-main` and localized them as own skills.

Added skills:

- `browser-runtime-verification`
- `debugging-error-recovery`
- `security-hardening`
- `git-versioning-discipline`
- `documentation-and-decision-records`
- `frontend-ui-quality`

Key judgments:

- Do not directly copy the entire external skill repo.
- Only accumulate workflows that best support the AI takeover project loop.
- Local skills must serve the `AI-Coding-Takeover-SOP` file system: `AGENTS.md`, `HANDOFF.md`, `WORK_REPORT.md`, `tasks.json`, `docs/`.

### 0.7.1: Lower Entry Barrier, Complete Failure Handling

During usage, found `USAGE.zh-CN.md` fairly comprehensive but first-time users needed shorter copy-paste entries; also the Playbook's failure scenario handling was not centralized enough.

Added:

- `QUICK_REFERENCE.zh-CN.md` one-page quick reference.
- `USAGE.zh-CN.md` five-category high-frequency prompt index.
- `PLAYBOOK.zh-CN.md` failure scenario handling.

Key judgments:

- Long docs handle completeness; quick-reference files handle startup efficiency.
- Failure is not an exceptional path; it is the normal path for AI taking over projects and must have fixed handling.
- When encountering initialization, Git, dependency, test, browser verification, or human intervention issues, AI should pause, record, hand off — not brute-force or pretend completion.

### 0.7.2: Unified Prompt Library

After 0.7.1 added quick reference, usage high-frequency entries, and Playbook failure handling, `PROMPTS.zh-CN.md` had fallen behind with prompts appearing in multiple sources.

Adopted:

- Expanded `PROMPTS.zh-CN.md` into a unified Chinese prompt library.
- Aligned with the five high-frequency entries in `QUICK_REFERENCE.zh-CN.md` and `USAGE.zh-CN.md`.
- Completed task closeout, failure handling, Git anomaly, dependency failure, test/build failure, browser verification, human intervention, and SOP self-evolution prompts.
- Lightly synced English `PROMPTS.md` to avoid long-term Chinese/English prompt structure divergence.

Key judgments:

- `QUICK_REFERENCE.zh-CN.md` handles fastest copy-paste.
- `PROMPTS.zh-CN.md` handles complete prompt library.
- `PLAYBOOK.zh-CN.md` handles scenario workflows and failure paths.
- The three should reference each other but not independently evolve into three conflicting prompt sets.

### 0.7.3 / 0.8.0 / 0.8.1: Solidify Long-Running Harness and Command Safety

After studying `claude-quickstarts-main`, judged the most valuable takeaways were not its Claude example apps, but two engineering patterns:

1. Long-running agents need stronger harnesses.
2. Command allowlists need more than a one-line rule; they need templates and test thinking.

Adopted:

- Added regression sentinel and task fact-source rules in `LONG_RUNNING_AGENT.md`.
- Added `skills/autonomous-coding-loop`.
- Added `specification/COMMAND_ALLOWLIST_TEMPLATE.md`.
- Added `skills/command-allowlist-safety`.

Key judgments:

- Before each new task, long-running agents must verify 1-2 previously-passed core paths.
- The task list is the cross-session fact source; tasks must not be arbitrarily deleted or have acceptance lowered.
- Allowing a command name ≠ allowing all its parameters; parameter-level validation needed for `chmod`, process termination, init scripts, high-risk Git subcommands, etc.
- Allowlists must include tests; otherwise easily bypassed by command chaining or injection.

### 0.9.0: Adding the Multi-Project Workspace Layer

As real workspaces began containing "multiple projects under one `Code/` directory," project-level takeover alone was insufficient.

Typical problems:

- Workspace root not a Git repo, but mistakenly treated as project root.
- Frontend/backend split-repo projects like `toedit-ai` and `yiwensanzhiapi` often treated as completely unrelated repos by AI.
- Cross-repo tasks recorded in only one repo's docs, losing context on the other side.

Adopted:

- Added `MULTI_PROJECT_WORKSPACE.md`.
- Added `WORKSPACE_PROJECT_MAP_TEMPLATE.md`.
- Added `SYSTEM_RELATION_TEMPLATE.md`.
- Formally defined the workspace / project / system three-layer model.

Key judgments:

- Workspace layer handles navigation, not Git commits on behalf of project repos.
- Project layer remains the main battlefield for actual development, verification, recording, and committing.
- System layer describes "multiple repos forming one business system" contracts and integration relationships.
- Frontend/backend split repos should neither forcibly merge contexts nor be completely isolated; a system relationship doc layer is needed in between.

### 0.9.1: Upgrading Handoffs from "One File" to "Pattern Library"

As workspace, multi-project, and long-running layers matured, a single `HANDOFF.md` could no longer cover all handoff scenarios.

Typical gaps:

- QA rejection lacked structured problem description; evidence and impact scope easily missed.
- Continuous failures lacked a unified escalation format; risked continued brute-force.
- Phase gates and incident response lacked standardized handoff text.

Adopted:

- Added `HANDOFF_PATTERNS.md`.
- Split handoffs into: standard task handoff, QA pass/fail, escalation, phase gate, sprint handoff, incident handoff.
- Clarified that `HANDOFF.md` remains the total state entry and does not carry all event-level detail.

Key judgments:

- Total state and event records must be layered; otherwise `HANDOFF.md` bloats into an unrecoverable log.
- In multi-agent / multi-model collaboration, the core of handoff is not "writing a lot" but fixed fields, sufficient evidence, and clear next steps.
- "Escalate after 3 consecutive failures on the same issue" must be written as a rule, not left as verbal experience.

### 0.9.2 / 0.9.3: Absorbing Memory System Methodology, Not the Memory System Itself

The truly valuable parts learned from `claude-mem` were not its worker, database, or viewer, but two methodological points:

1. Context retrieval should be layered; don't dump everything at once.
2. Long-term memory must have privacy boundaries; not everything should be recorded.

Also confirmed from `awesome-devbuddy`'s organization: when accumulating sub-agents later, start with a lightweight template, not a large-scale role library.

Adopted:

- Added `CONTEXT_RETRIEVAL.md`.
- Added `SUBAGENT_TEMPLATE.md`.
- Reinforced corresponding rules in `AGENT_CONTINUITY.md`, `PROJECT_DOCS_SYSTEM.md`, `PERMISSIONS_AND_SAFETY.md`.

Key judgments:

- The SOP can absorb "persistent memory methodology" but must not become a usage manual for a specific memory plugin.
- Project takeover systems fear not reading too little, but unbound reading, recording, and disk writing.
- Sub-agent templates must first emphasize narrow responsibility and evidence-driven work, to prevent future evolution into hard-to-maintain persona files.

### 0.10.0: Landing Future Candidates and Workspace Init Boundaries

As multi-project workspace real usage increased, two recurring problems emerged:

1. Whether workspace-level `docs/WORKSPACE_PROJECT_MAP.md` and `docs/systems/*.md` should be auto-created when SOP is introduced.
2. Whether "future advanced capabilities" should go directly into main specs.

Adopted:

- Added `EVOLUTION_BACKLOG.zh-CN.md`, separately recording future capability candidates.
- Added `specification/WORKSPACE_INITIALIZATION.md`, specifically defining workspace-layer initialization boundaries.
- Clarified that future workspace initialization scripts should be independent capabilities, not piled into `init-agent-project`.

Key judgments:

- "Record first, adopt later" is more stable than "stuff an idea into main specs immediately."
- Workspace layer is an optional navigation layer, not equal to project layer; should not default to generating project-level `docs/00-10`.
- For single projects or unrelated projects, direct project-level initialization suffices; no need to force a workspace layer.
- Workspace init and project init must be separate; otherwise AI easily mistakes workspace root for project root.

### 0.11.0: Turning Workspace Init from Rules into Scripts

After 0.10.0 defined boundaries, the next step was making workspace initialization an executable capability.

Adopted:

- Added `templates/WORKSPACE_AGENTS.md`.
- Added `templates/workspace/docs/WORKSPACE_PROJECT_MAP.md`.
- Added `scripts/init-agent-workspace.ps1` and `scripts/init-agent-workspace.sh`.
- Updated `WORKSPACE_INITIALIZATION.md` to align spec with script defaults.
- Fixed old-version hardcodes in Bash package integrity check script.

Key judgments:

- Workspace init scripts should default to minimal, creating only `docs/WORKSPACE_PROJECT_MAP.md`.
- `AGENTS.md` and `docs/systems/` are not needed by every workspace, so made them explicit flags.
- `init-agent-project` should not continue bloating into a "project + workspace universal" script.
- If Bash is used long-term for package integrity checks, it must align with manifest; otherwise future releases will silently drift.

### 0.12.0: Connecting Workspace Config and Health Checks

After 0.11.0 provided workspace init scripts, new real problems emerged:

- How should the workspace layer declare "I am single-project, multiple independent projects, or multi-repo system."
- Where should multi-repo Git identity be placed in a unified entry.
- How can other models or editors know workspace boundaries and repo routing without rescanning all Markdown.

Adopted:

- Added `WORKSPACE_CONFIG.md`, formally defining `workspace.config.json`.
- Made `init-agent-workspace` always create `workspace.config.json`, supporting `WorkspaceMode`.
- Added `test-workspace-readiness.ps1` and `.sh`, read-only checks on workspace mode, workspace files, repo paths, Git profiles, repo-local Git identity, system docs, and misplaced project docs.
- Made `workspace.config.json` the definitive machine fact source for future takeover pack generators.

Key judgments:

- Markdown alone is hard to reliably drive workspace scripts, Git account mappings, and future takeover generators.
- Workspace health checks must be read-only; not auto-fix sub-repos during checks.
- Git repo detection cannot just check "are we in a work tree"; otherwise normal directories in parent repos are misidentified as independent repos; repo root paths must be compared precisely.
- First gather workspace mode, repo list, and Git profiles into one machine fact source, then the generated takeover pack generator has stable input.

### 0.13.0: Making the "Takeover Pack" a Formal Artifact

After 0.12.0 clarified `workspace.config.json` as the machine fact source, the need for "other models / IDEs don't rescan all docs on takeover" finally had stable input.

Adopted:

- Added `TAKEOVER_PACK.md`, clarifying that takeover packs are artifacts, not new fact sources.
- Added `generate-takeover-pack.ps1` and `.sh`.
- Unified output as `TAKEOVER_BRIEF.md` and `TAKEOVER_MANIFEST.json`.
- Supported project-level, workspace-level, `repo` focused, and `system` focused modes.
- Explicitly tied reading order to `CONTEXT_RETRIEVAL.md` to avoid regressing to "read everything" old problems.

Key judgments:

- What really needs to be handed to the next model is not another large hand-written doc, but "minimal summary + incremental reading order."
- Takeover packs must be discardable and rebuildable; they must not become new long-term fact sources.
- Risk information should prioritize `HANDOFF.md`'s `Blockers / Risks` rather than purely script-generated alerts.
- First solidify the PowerShell path, then align the Bash path via the same spec; more stable than pursuing complex parity on both ends from the start.

### 0.14.0: Connecting Takeover Pack Refresh to Closeout and Switch Flows

After 0.13.0 provided a stable generator, the new problem was not "can it generate" but "when to refresh, and whether to validate state before refreshing."

Adopted:

- Added `refresh-takeover-pack.ps1` and `.sh`.
- Separated refresh as an independent wrapper rather than piling trigger logic into `generate-takeover-pack`.
- Refresh first calls `test-takeover-readiness` or `test-workspace-readiness`.
- Formally supported four trigger values: `task_closeout`, `model_switch`, `workspace_check`, `manual`.
- Updated README, usage manual, quick reference, and Playbook to promote refresh scripts as recommended entry points.

Key judgments:

- What really needs to be fixed for "auto-refresh" is not a timer, but trigger points and pre-checks.
- Generator and wrapper must be layered: one produces artifacts, one attaches to workflows.
- When readiness fails, stop refreshing; don't continue generating a deceptively fresh-looking stale summary.
- Takeover pack refresh still must not escalate into an auto-committer; original fact source and Git commit boundaries unchanged.

## External Material Absorption

### `agent-skills-main`

Absorbed:

- Skill directory structure and triggering approach.
- Spec -> plan -> build -> test -> review -> ship engineering flow.
- Security, debugging, browser testing, Git, documentation, frontend quality high-frequency skill ideas.

Not directly adopted:

- Did not copy all skills wholesale.
- Did not retain external repo's tool/plugin structure.

Rationale:

- Current package goal is "AI Coding Takeover SOP," not a general skill repository mirror.

### `claude-quickstarts-main`

Absorbed:

- Autonomous coding task queue, progress log, small-step tasks, verification, commit, long-running approach.
- Browser/computer use isolation and safety boundaries.
- Engineering flow for tool calls, external systems, human intervention.

Not directly adopted:

- Did not copy specific Claude API demos, RAG demos, customer service agents, or finance agent implementations.

Rationale:

- Those are example applications, not core to this SOP.

## Directions Explicitly Discarded or Avoided

- Do not add duplicate safety authority files.
- Do not write project-private information into the general SOP.
- Do not copy all external skills wholesale.
- Do not let init scripts default to overwriting existing files.
- Do not let long-running depend on single-session conversation context.
- Do not make production operations a default capability.

## Future Evolution Principles

1. Problems recurring 3+ times across real projects should be prioritized for skill accumulation.
2. Only reusable principles enter the SOP; project details stay in the project.
3. On every package structure change, synchronously update:
   - `PACKAGE_MANIFEST.json`
   - `FILES.zh-CN.md`
   - `VERSION.md`
   - `VERSION.zh-CN.md`
   - `CHANGELOG.md`
   - `CHANGELOG.zh-CN.md`
   - `PACKAGE_HASHES.json`
4. Before considering a version stable, run:

```powershell
.\AI-Coding-Takeover-SOP\scripts\update-package-hashes.ps1 -PackagePath .\AI-Coding-Takeover-SOP
.\AI-Coding-Takeover-SOP\scripts\test-package-integrity.ps1 -PackagePath .\AI-Coding-Takeover-SOP
```

5. If Linux/macOS is available, also run:

```bash
bash ./AI-Coding-Takeover-SOP/scripts/test-package-integrity.sh --package-path ./AI-Coding-Takeover-SOP
```
