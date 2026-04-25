#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  refresh-takeover-pack.sh --target-path PATH [--trigger manual|task_closeout|model_switch|workspace_check] [--output-dir DIR] [--focus-repo NAME] [--focus-system NAME] [--skip-readiness-check] [--fail-on-readiness-warning] [--dry-run]

Aliases:
  -TargetPath PATH
  -Trigger VALUE
  -OutputDir DIR
  -FocusRepo NAME
  -FocusSystem NAME
  -SkipReadinessCheck
  -FailOnReadinessWarning
  -DryRun

Notes:
  - This script requires python3.
EOF
}

target_path=""
trigger="manual"
output_dir="takeover-pack"
focus_repo=""
focus_system=""
skip_readiness_check=0
fail_on_readiness_warning=0
dry_run=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-path|-TargetPath) target_path="${2:-}"; shift 2 ;;
    --trigger|-Trigger) trigger="${2:-}"; shift 2 ;;
    --output-dir|-OutputDir) output_dir="${2:-}"; shift 2 ;;
    --focus-repo|-FocusRepo) focus_repo="${2:-}"; shift 2 ;;
    --focus-system|-FocusSystem) focus_system="${2:-}"; shift 2 ;;
    --skip-readiness-check|-SkipReadinessCheck) skip_readiness_check=1; shift ;;
    --fail-on-readiness-warning|-FailOnReadinessWarning) fail_on_readiness_warning=1; shift ;;
    --dry-run|-DryRun) dry_run=1; shift ;;
    --help|-h) show_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; show_usage >&2; exit 2 ;;
  esac
done

if [[ -z "$target_path" ]]; then
  echo "Missing required --target-path PATH" >&2
  show_usage >&2
  exit 2
fi

if [[ -n "$focus_repo" && -n "$focus_system" ]]; then
  echo "Use either --focus-repo or --focus-system, not both." >&2
  exit 2
fi

case "$trigger" in
  manual|task_closeout|model_switch|workspace_check) ;;
  *)
    echo "Invalid --trigger value: $trigger" >&2
    show_usage >&2
    exit 2
    ;;
esac

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required for refresh-takeover-pack.sh" >&2
  exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
generate_script="$script_dir/generate-takeover-pack.sh"
freshness_script="$script_dir/test-takeover-pack-freshness.sh"
project_readiness_script="$script_dir/test-takeover-readiness.sh"
workspace_readiness_script="$script_dir/test-workspace-readiness.sh"

target_root="$(python3 - "$target_path" <<'PY'
import os
import sys
print(os.path.abspath(sys.argv[1]))
PY
)"

if [[ ! -e "$target_root" ]]; then
  echo "Target path does not exist: $target_path" >&2
  exit 1
fi

scope="project"
if [[ -f "$target_root/workspace.config.json" ]]; then
  scope="workspace"
fi

if [[ "$scope" == "project" && ( -n "$focus_repo" || -n "$focus_system" ) ]]; then
  echo "FocusRepo and FocusSystem are only valid when the target path is a workspace root." >&2
  exit 2
fi

if [[ "$skip_readiness_check" -eq 0 ]]; then
  readiness_output=""
  if [[ "$scope" == "workspace" ]]; then
    if ! readiness_output="$(bash "$workspace_readiness_script" --workspace-path "$target_root" --json)"; then
      :
    fi
  else
    if ! readiness_output="$(bash "$project_readiness_script" --target-path "$target_root" --json)"; then
      :
    fi
  fi

  if [[ -z "$readiness_output" ]]; then
    echo "Readiness check did not return JSON output." >&2
    exit 1
  fi

  mapfile -t readiness_info < <(READINESS_OUTPUT="$readiness_output" python3 - <<'PY'
import json
import os
import sys

payload = json.loads(os.environ["READINESS_OUTPUT"])
summary = payload.get("summary", {})
print(payload.get("status", "unknown"))
print(summary.get("pass", 0))
print(summary.get("warning", 0))
print(summary.get("error", 0))
PY
)

  readiness_status="${readiness_info[0]:-unknown}"
  readiness_pass="${readiness_info[1]:-0}"
  readiness_warning="${readiness_info[2]:-0}"
  readiness_error="${readiness_info[3]:-0}"

  echo "Readiness status: $readiness_status ($readiness_pass pass, $readiness_warning warning, $readiness_error error)"

  if [[ "$readiness_status" == "not_ready" ]]; then
    echo "Refresh stopped because the target is not ready for takeover." >&2
    exit 1
  fi

  if [[ "$fail_on_readiness_warning" -eq 1 && "$readiness_warning" -gt 0 ]]; then
    echo "Refresh stopped because readiness warnings were found and --fail-on-readiness-warning was set." >&2
    exit 1
  fi
else
  echo "Skipped readiness check."
fi

generate_args=(--target-path "$target_root" --output-dir "$output_dir")
if [[ -n "$focus_repo" ]]; then
  generate_args+=(--focus-repo "$focus_repo")
fi
if [[ -n "$focus_system" ]]; then
  generate_args+=(--focus-system "$focus_system")
fi
if [[ "$dry_run" -eq 1 ]]; then
  generate_args+=(--dry-run)
fi

bash "$generate_script" "${generate_args[@]}"

output_root="$(python3 - "$target_root" "$output_dir" <<'PY'
import os
import sys
base = os.path.abspath(sys.argv[1])
candidate = sys.argv[2]
if os.path.isabs(candidate):
    print(os.path.abspath(candidate))
else:
    print(os.path.abspath(os.path.join(base, candidate)))
PY
)"

brief_path="$output_root/TAKEOVER_BRIEF.md"
manifest_path="$output_root/TAKEOVER_MANIFEST.json"

echo ""
echo "Refresh trigger: $trigger"
echo "Scope: $scope"
if [[ "$dry_run" -eq 0 ]]; then
  echo "Refreshed takeover pack at $output_root"
  echo "- $brief_path"
  echo "- $manifest_path"
  freshness_output="$(bash "$freshness_script" --target-path "$target_root" --pack-dir "$output_dir" --json)" || true
  mapfile -t freshness_info < <(FRESHNESS_OUTPUT="$freshness_output" python3 - <<'PY'
import json
import os
payload = json.loads(os.environ["FRESHNESS_OUTPUT"])
summary = payload.get("summary", {})
print(payload.get("status", "unknown"))
print(summary.get("pass", 0))
print(summary.get("warning", 0))
print(summary.get("error", 0))
PY
)
  echo "Freshness status: ${freshness_info[0]:-unknown} (${freshness_info[1]:-0} pass, ${freshness_info[2]:-0} warning, ${freshness_info[3]:-0} error)"
fi

case "$trigger" in
  task_closeout)
    echo "Next: include the refreshed takeover pack in task closeout notes so the next agent can resume from TAKEOVER_BRIEF.md."
    echo "Next: before trusting an older pack later, run test-takeover-pack-freshness against it."
    ;;
  model_switch)
    echo "Next: tell the next model or editor to read TAKEOVER_BRIEF.md first, then follow TAKEOVER_MANIFEST.json."
    echo "Next: if the pack sits around after more edits or commits, rerun test-takeover-pack-freshness before reuse."
    ;;
  workspace_check)
    echo "Next: route the next agent through the refreshed pack instead of re-scanning the whole workspace."
    echo "Next: if repo state changes later, rerun test-takeover-pack-freshness before reusing this pack."
    ;;
  *)
    echo "Next: reuse the refreshed pack for the next handoff when needed."
    echo "Next: before trusting an existing pack after local changes, run test-takeover-pack-freshness."
    ;;
esac
