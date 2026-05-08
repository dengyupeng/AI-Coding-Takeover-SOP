#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  bootstrap-project-takeover.sh [--config-path PATH] [--dry-run]

Aliases:
  -ConfigPath PATH
  -DryRun

Notes:
  - This script requires python3.
  - Default config path is ./takeover.config.json
  - Prepare the config from templates/takeover.config.example.json first.
EOF
}

config_path="./takeover.config.json"
dry_run=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --config-path|-ConfigPath) config_path="${2:-}"; shift 2 ;;
    --dry-run|-DryRun) dry_run=1; shift ;;
    --help|-h) show_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; show_usage >&2; exit 2 ;;
  esac
done

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required for bootstrap-project-takeover.sh" >&2
  exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

resolved_config="$(python3 - "$config_path" <<'PY'
import os
import sys
print(os.path.abspath(sys.argv[1]))
PY
)"

if [[ ! -f "$resolved_config" ]]; then
  echo "Config file does not exist: $config_path" >&2
  exit 1
fi

mapfile -t config_info < <(python3 - "$resolved_config" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as fh:
    cfg = json.load(fh)

scenario = cfg.get("scenario", "new_project")
target_path = cfg.get("target_path", "")
copy_package = bool(cfg.get("copy_package", True))
init_git = bool(cfg.get("init_git", True))
source_docs_path = cfg.get("source_docs_path", "")
source_docs_markdown_required = bool(cfg.get("source_docs_markdown_required", True))
project_docs_format = cfg.get("project_docs_format", "markdown")
git_cfg = cfg.get("git", {})
set_git_identity = bool(git_cfg.get("set_local_identity_if_missing", True))
git_user_name = git_cfg.get("user_name", "AI Assistant")
git_user_email = git_cfg.get("user_email", "ai-assistant@example.local")
bootstrap = cfg.get("bootstrap", {})
write_takeover_setup = bool(bootstrap.get("write_takeover_setup", True))
run_readiness = bool(bootstrap.get("run_readiness_check", True))
refresh_takeover_pack = bool(bootstrap.get("refresh_takeover_pack", True))
takeover_trigger = bootstrap.get("takeover_trigger", "model_switch")

values = [
    target_path,
    scenario,
    "true" if copy_package else "false",
    "true" if init_git else "false",
    source_docs_path,
    "true" if source_docs_markdown_required else "false",
    project_docs_format,
    "true" if set_git_identity else "false",
    git_user_name,
    git_user_email,
    "true" if write_takeover_setup else "false",
    "true" if run_readiness else "false",
    "true" if refresh_takeover_pack else "false",
    takeover_trigger,
]
for value in values:
    print(value)
PY
)

target_path="${config_info[0]:-}"
scenario="${config_info[1]:-new_project}"
copy_package="${config_info[2]:-true}"
init_git="${config_info[3]:-true}"
source_docs_path="${config_info[4]:-}"
source_docs_markdown_required="${config_info[5]:-true}"
project_docs_format="${config_info[6]:-markdown}"
set_git_identity_if_missing="${config_info[7]:-true}"
git_user_name="${config_info[8]:-AI Assistant}"
git_user_email="${config_info[9]:-ai-assistant@example.local}"
write_takeover_setup="${config_info[10]:-true}"
run_readiness_check="${config_info[11]:-true}"
refresh_takeover_pack="${config_info[12]:-true}"
takeover_trigger="${config_info[13]:-model_switch}"

if [[ -z "$target_path" ]]; then
  echo "Config missing required field: target_path" >&2
  exit 1
fi

case "$scenario" in
  new_project|existing_project|source_docs_project) ;;
  *)
    echo "Invalid scenario: $scenario" >&2
    exit 1
    ;;
esac

if [[ "$scenario" == "source_docs_project" && -z "$source_docs_path" ]]; then
  echo "source_docs_project requires source_docs_path in the config." >&2
  exit 1
fi

echo "Bootstrap scenario: $scenario"
echo "Config: $resolved_config"
echo "Target: $target_path"
echo ""

init_args=(--target-path "$target_path")
if [[ "$copy_package" == "true" ]]; then
  init_args+=(--copy-package)
fi
if [[ "$init_git" == "true" ]]; then
  init_args+=(--init-git)
fi
if [[ -n "$source_docs_path" ]]; then
  init_args+=(--source-docs "$source_docs_path")
fi
if [[ "$dry_run" -eq 1 ]]; then
  init_args+=(--dry-run)
fi

bash "$script_dir/init-agent-project.sh" "${init_args[@]}"

if [[ "$dry_run" -eq 1 ]]; then
  echo "[dry-run] Would generate TAKEOVER_SETUP.md in the target project root."
  if [[ "$run_readiness_check" == "true" ]]; then
    echo "[dry-run] Would run test-takeover-readiness.sh."
  fi
  if [[ "$refresh_takeover_pack" == "true" ]]; then
    echo "[dry-run] Would run refresh-takeover-pack.sh."
  fi
  exit 0
fi

resolved_target="$(python3 - "$target_path" <<'PY'
import os
import sys
print(os.path.abspath(sys.argv[1]))
PY
)"

if [[ "$set_git_identity_if_missing" == "true" && -d "$resolved_target/.git" ]]; then
  if ! git -C "$resolved_target" config user.name >/dev/null; then
    git -C "$resolved_target" config user.name "$git_user_name"
  fi
  if ! git -C "$resolved_target" config user.email >/dev/null; then
    git -C "$resolved_target" config user.email "$git_user_email"
  fi
fi

if [[ "$write_takeover_setup" == "true" ]]; then
  takeover_setup_path="$resolved_target/TAKEOVER_SETUP.md"
  if [[ -n "$source_docs_path" ]]; then
    source_docs_mode="Configured"
    source_docs_input="$source_docs_path"
  else
    source_docs_mode="Not configured"
    source_docs_input="(none)"
  fi

  if [[ "$source_docs_markdown_required" == "true" ]]; then
    source_docs_rule="Prefer Markdown source documents. Put PRD, feature design, API contracts, and user stories in \`.md\` or \`.mdx\` when possible. If the original file is not Markdown, add a Markdown summary before asking AI to plan from it."
  else
    source_docs_rule="Source documents may be copied as-is, but Markdown is still the preferred durable format for analysis, review, and diffs."
  fi

  case "$scenario" in
    new_project) scenario_desc="New project takeover" ;;
    existing_project) scenario_desc="Existing project takeover" ;;
    source_docs_project) scenario_desc="Source-document-driven takeover" ;;
    *) scenario_desc="Project takeover" ;;
  esac

  case "$scenario" in
    source_docs_project) next_action="AI must read \`docs/source/\` first and stay in source-document analysis mode until SPEC and PLAN are confirmed." ;;
    existing_project) next_action="AI must produce a takeover summary first and must not edit application code before context recovery is complete." ;;
    *) next_action="AI must produce a takeover summary first and then select the smallest safe next task." ;;
  esac

bootstrap_command="bash ./AI-Coding-Takeover-SOP/takeover.sh \"$resolved_config\""

  cat > "$takeover_setup_path" <<EOF
# TAKEOVER_SETUP

This file is the first scenario/config document for AI takeover in this project.

If you are an AI agent starting in this repository:

1. Read \`AGENTS.md\`.
2. Read this file.
3. Read \`docs/00_AI_WORKBOOK.md\`.
4. Read \`HANDOFF.md\`, \`docs/06_PROGRESS.md\`, and \`docs/08_TECH_NOTES.md\`.
5. Check \`git status\`.
6. Follow the scenario-specific next action below before editing code.

## Scenario

- Takeover type: $scenario_desc
- Canonical scenario key: \`$scenario\`

## Bootstrap Source

- Config file: \`$resolved_config\`
- Bootstrap command: \`$bootstrap_command\`
- Target path: \`$resolved_target\`

## Initialization Choices

- Copy full SOP package into project: \`$copy_package\`
- Initialize Git if missing: \`$init_git\`
- Project docs format: \`$project_docs_format\`

## Git Configuration

- Set local Git identity if missing: \`$set_git_identity_if_missing\`
- Preferred \`user.name\`: \`$git_user_name\`
- Preferred \`user.email\`: \`$git_user_email\`

## Product / Requirement Documents

- Source-doc mode: $source_docs_mode
- Human source-doc path before bootstrap: \`$source_docs_input\`
- Canonical copied location inside project: \`docs/source/\`
- Source-doc rule: $source_docs_rule

## Scenario-Specific Next Action

$next_action

## Operator Rule

When this file exists, the operator does not need to type an extra takeover prompt just to explain the scenario.
The agent must infer startup mode from \`AGENTS.md\`, this file, the workbook, the state files, and Git.
EOF

  echo "Generated $takeover_setup_path"
fi

if [[ "$run_readiness_check" == "true" ]]; then
  bash "$script_dir/test-takeover-readiness.sh" --target-path "$resolved_target"
fi

if [[ "$refresh_takeover_pack" == "true" ]]; then
  bash "$script_dir/refresh-takeover-pack.sh" --target-path "$resolved_target" --trigger "$takeover_trigger" --skip-readiness-check
fi

echo ""
echo "Bootstrap takeover completed for $resolved_target"
echo "Next: open the target project in your AI coding tool. No extra takeover prompt should be required when the tool respects AGENTS-style startup reading."
