# SOP_AGENTS.md

This is the package-level instruction file for AI-Coding-Takeover-SOP.

## Purpose

AI-Coding-Takeover-SOP is a reusable AI coding project takeover kit. It should remain project-neutral.

Do not add project-specific product requirements, credentials, customer names, production URLs, or private business logic to the package-level specifications.

## Required Reading

Before modifying this package, read:

1. `README.md`
2. `EVOLUTION.md`
3. `PACKAGE_MANIFEST.json`
4. `specification/ENGINEERING_RULES.md`
5. `specification/AGENT_CONTINUITY.md`
6. `specification/PROJECT_DOCS_SYSTEM.md`
7. `specification/GIT_PROJECT_SETUP.md`

## Package Rules

- Keep reusable rules in `specification/`.
- Keep target-project starter files in `templates/`.
- Keep automation in `scripts/`.
- Keep reusable project-independent workflows in `skills/`.
- Update `CHANGELOG.md` whenever package behavior changes.
- Update `PACKAGE_MANIFEST.json` when files, scripts, directories, entrypoints, or capabilities change.
- Run `scripts/update-package-hashes.ps1` after intentional package changes.
- Run `scripts/test-package-integrity.ps1` before treating the package as stable.
- Add or update skills only when the workflow has repeated value across projects.

## Self-Evolution Rule

When a real project exposes a reusable lesson:

1. Record the project-specific detail in that project, not here.
2. Extract the general rule.
3. Add or update the smallest relevant file in this package.
4. Add a `CHANGELOG.md` entry.
5. If it is a reusable workflow, add a skill under `skills/`.

## Verification

After package changes:

- Confirm `scripts/init-agent-project.ps1` still creates a valid target structure.
- Confirm templates do not contain real secrets or project-specific facts.
- Confirm package docs point to current filenames.
- Confirm `PACKAGE_HASHES.json` is current.
- Confirm package integrity check has no errors.

