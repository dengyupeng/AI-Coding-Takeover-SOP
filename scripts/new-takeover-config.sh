#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  new-takeover-config.sh --preset PRESET --target-path PATH [options]

Required:
  --preset PRESET              new_project | existing_project | source_docs_project
  --target-path PATH

Optional:
  --output-path PATH           default: ./takeover.config.json
  --source-docs-path PATH
  --project-docs-format VALUE  default: markdown
  --git-user-name VALUE        default: AI Assistant
  --git-user-email VALUE       default: ai-assistant@example.local
  --copy-package | --no-copy-package
  --init-git | --no-init-git
  --set-git-identity | --no-set-git-identity
  --run-readiness | --skip-readiness
  --refresh-pack | --skip-refresh-pack
  --write-setup | --skip-write-setup
  --source-docs-markdown-optional
  --dry-run
EOF
}

preset=""
target_path=""
output_path="./takeover.config.json"
source_docs_path=""
project_docs_format="markdown"
git_user_name="AI Assistant"
git_user_email="ai-assistant@example.local"

copy_package=""
init_git=""
set_git_identity="true"
run_readiness="true"
refresh_pack="true"
write_setup="true"
source_docs_markdown_required="true"
dry_run=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --preset) preset="${2:-}"; shift 2 ;;
    --target-path) target_path="${2:-}"; shift 2 ;;
    --output-path) output_path="${2:-}"; shift 2 ;;
    --source-docs-path) source_docs_path="${2:-}"; shift 2 ;;
    --project-docs-format) project_docs_format="${2:-}"; shift 2 ;;
    --git-user-name) git_user_name="${2:-}"; shift 2 ;;
    --git-user-email) git_user_email="${2:-}"; shift 2 ;;
    --copy-package) copy_package="true"; shift ;;
    --no-copy-package) copy_package="false"; shift ;;
    --init-git) init_git="true"; shift ;;
    --no-init-git) init_git="false"; shift ;;
    --set-git-identity) set_git_identity="true"; shift ;;
    --no-set-git-identity) set_git_identity="false"; shift ;;
    --run-readiness) run_readiness="true"; shift ;;
    --skip-readiness) run_readiness="false"; shift ;;
    --refresh-pack) refresh_pack="true"; shift ;;
    --skip-refresh-pack) refresh_pack="false"; shift ;;
    --write-setup) write_setup="true"; shift ;;
    --skip-write-setup) write_setup="false"; shift ;;
    --source-docs-markdown-optional) source_docs_markdown_required="false"; shift ;;
    --dry-run) dry_run=1; shift ;;
    --help|-h) show_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; show_usage >&2; exit 2 ;;
  esac
done

if [[ -z "$preset" ]]; then
  printf "Takeover preset [new_project/existing_project/source_docs_project] (default: existing_project): "
  read -r preset
  [[ -n "$preset" ]] || preset="existing_project"
fi

if [[ -z "$target_path" ]]; then
  printf "Target project path: "
  read -r target_path
fi

if [[ -z "$target_path" ]]; then
  echo "target path is required" >&2
  exit 2
fi

case "$preset" in
  new_project)
    [[ -n "$copy_package" ]] || copy_package="true"
    [[ -n "$init_git" ]] || init_git="true"
    scenario="new_project"
    ;;
  existing_project)
    [[ -n "$copy_package" ]] || copy_package="false"
    [[ -n "$init_git" ]] || init_git="false"
    scenario="existing_project"
    ;;
  source_docs_project)
    [[ -n "$copy_package" ]] || copy_package="true"
    [[ -n "$init_git" ]] || init_git="true"
    scenario="source_docs_project"
    if [[ -z "$source_docs_path" ]]; then
      printf "Source docs path: "
      read -r source_docs_path
    fi
    if [[ -z "$source_docs_path" ]]; then
      echo "source_docs_project requires --source-docs-path PATH" >&2
      exit 2
    fi
    ;;
  *)
    echo "Invalid preset: $preset" >&2
    exit 2
    ;;
esac

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required for new-takeover-config.sh" >&2
  exit 1
fi

json="$(python3 - "$target_path" "$scenario" "$copy_package" "$init_git" "$source_docs_path" "$source_docs_markdown_required" "$project_docs_format" "$set_git_identity" "$git_user_name" "$git_user_email" "$write_setup" "$run_readiness" "$refresh_pack" <<'PY'
import json
import sys

target_path, scenario, copy_package, init_git, source_docs_path, source_docs_markdown_required, project_docs_format, set_git_identity, git_user_name, git_user_email, write_setup, run_readiness, refresh_pack = sys.argv[1:]

cfg = {
    "target_path": target_path,
    "scenario": scenario,
    "copy_package": copy_package == "true",
    "init_git": init_git == "true",
    "source_docs_path": source_docs_path,
    "source_docs_markdown_required": source_docs_markdown_required == "true",
    "project_docs_format": project_docs_format,
    "git": {
        "set_local_identity_if_missing": set_git_identity == "true",
        "user_name": git_user_name,
        "user_email": git_user_email,
    },
    "bootstrap": {
        "write_takeover_setup": write_setup == "true",
        "run_readiness_check": run_readiness == "true",
        "refresh_takeover_pack": refresh_pack == "true",
        "takeover_trigger": "model_switch",
    },
}

print(json.dumps(cfg, ensure_ascii=False, indent=2))
PY
)"

if [[ "$dry_run" -eq 1 ]]; then
  echo "[dry-run] Would write config to $output_path"
  printf '%s\n' "$json"
  exit 0
fi

mkdir -p "$(dirname "$output_path")"
printf '%s\n' "$json" > "$output_path"

echo "Generated takeover config: $output_path"
echo "Preset: $preset"
echo "Target: $target_path"
echo ""
echo "Next:"
echo "  bash ./AI-Coding-Takeover-SOP/takeover.sh \"$output_path\""
