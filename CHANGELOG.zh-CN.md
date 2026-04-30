# 变更记录

## 2026-04-30 (0.26.3)

- Fixed top-level docs that still showed older bootstrap wording or longer default commands after `start-takeover` became the primary operator path.
- Fixed generated `TAKEOVER_SETUP.md` to record the short `takeover.ps1` / `takeover.sh` command instead of the longer internal bootstrap script path.
- Updated manifest script examples so Windows and Bash defaults now align with the current short-alias entry flow.

## 2026-04-30 (0.26.2)

- Added Bash `start-takeover.sh` short flags `-P`, `-T`, `-D`, and `-C`.
- Added Bash preset aliases `existing`, `new`, and `docs` so the default Bash and PowerShell one-command takeover paths now match.
- Updated first-read and quick-start docs to show Bash and PowerShell entry examples side by side.

## 2026-04-30 (0.26.1)

- Added short `start-takeover.ps1` aliases: `-P`, `-T`, `-D`, plus preset values `existing`, `new`, and `docs`.
- Reworked the Chinese entry-manual chain so the short one-command path stays visible first and longer split-flow commands are now clearly advanced-only.
- Expanded `FIRST_README.zh-CN.md` with concrete placement and command examples for single-project, project-local, multi-project, source-doc, and mixed-workspace setups.

## 2026-04-30 (0.26.0)

- Added `FIRST_README.md` and `FIRST_README.zh-CN.md`.
- Made `start-takeover` the default visible operator path.
- Tightened the wizard around the 3-question flow.

## 2026-04-30 (0.25.0)

- Added `start-takeover.ps1` and `start-takeover.sh`.
- Added interactive wizard behavior for config generation.
- Promoted the one-command takeover bridge as the default visible operator path.

## 2026-04-30 (0.24.0)

- Added `new-takeover-config.ps1` and `new-takeover-config.sh`.
- Added takeover bridge guidance to the visible entry manuals.
- Reduced manual editing of `takeover.config.json`.
