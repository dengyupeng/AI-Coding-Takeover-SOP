---
name: command-allowlist-safety
description: Design, review, and test a command allowlist for AI coding agents. Use when an agent can run shell commands, long-running automation, browser/computer-use tooling, dependency installs, process management, or project initialization scripts.
---

# Command Allowlist Safety

## Overview

Use this skill to prevent autonomous agents from executing unsafe shell commands. The goal is not just a list of allowed command names; risky commands need argument-level validation and tests.

## When To Use

- An AI agent can run shell commands.
- Long-running coding automation is enabled.
- Browser/computer-use tooling can start services or kill processes.
- A project needs dependency installation, build/test commands, or setup scripts.
- A command was blocked or a user wants to expand the command allowlist.

## When Not To Use

- Pure documentation tasks with no command execution.
- Manual-only workflows where the AI cannot run commands.

## Inputs

- `specification/PERMISSIONS_AND_SAFETY.md`
- Project test/build/start commands.
- Shell environment: PowerShell, Bash, CI, container, or sandbox.
- Allowed command list and blocked command examples.
- Risk level for dependency, process, filesystem, Git, database, and deployment actions.

## Process

1. Inventory commands the agent genuinely needs.
2. Classify commands:
   - Read-only inspection.
   - Test/build/lint.
   - Dependency installation.
   - Git.
   - Process management.
   - File mutation.
   - Database or infrastructure.
3. Use deny-by-default:
   - Commands not explicitly allowed are blocked.
   - Production, destructive, network, credential, and deployment commands require human approval.
4. Add argument-level validation for risky allowed commands:
   - `chmod`: only allow executable bit changes for expected scripts.
   - process kill commands: only allow known dev server processes.
   - setup scripts: only allow known local scripts.
   - Git: block reset/clean/force-push unless explicitly approved.
   - database: block destructive operations by default.
5. Split compound shell commands into segments before validation.
6. Treat malformed commands as blocked.
7. Add tests:
   - Safe commands should pass.
   - Dangerous commands should block.
   - Command injection attempts should block.
   - Risky allowed commands should fail with bad arguments.
8. Record allowlist changes and rationale in `docs/08_TECH_NOTES.md` or equivalent.

## Outputs

- Command allowlist policy.
- Risky-command argument validation rules.
- Test cases for allowed, blocked, and injection commands.
- Handoff note describing command risk and remaining gaps.

## Verification

- [ ] Deny-by-default behavior exists.
- [ ] Risky commands have argument validation.
- [ ] Compound commands are validated by segment.
- [ ] Injection attempts are tested.
- [ ] Destructive Git/filesystem/database commands are blocked by default.
- [ ] Human approval path is documented for high-risk commands.

## Common Failure Modes

| Failure | Prevention |
| --- | --- |
| Allowing `git` means allowing `git reset --hard` | Validate subcommands and arguments. |
| Allowing `chmod` means broad permission changes | Only allow specific executable-bit changes. |
| Allowing process kill commands terminates unrelated processes | Restrict to dev server process names. |
| Shell chaining bypasses validation | Split and validate every segment. |
| Bad quoting crashes parser open | Treat malformed commands as blocked. |
| Allowlist expands silently | Record rationale and tests for every new command. |

## Handoff Notes

- Include allowed commands, blocked high-risk commands, validation gaps, test results, and commands needing human approval.
