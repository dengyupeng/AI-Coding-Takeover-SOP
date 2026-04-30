#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
config_path="./takeover.config.json"
dry_run_args=()

if [[ $# -ge 1 ]]; then
  case "$1" in
    --dry-run)
      dry_run_args+=(--dry-run)
      ;;
    *)
      config_path="$1"
      ;;
  esac
fi

if [[ $# -ge 2 && "$2" == "--dry-run" ]]; then
  dry_run_args+=(--dry-run)
fi

bash "$script_dir/scripts/bootstrap-project-takeover.sh" --config-path "$config_path" "${dry_run_args[@]}"
