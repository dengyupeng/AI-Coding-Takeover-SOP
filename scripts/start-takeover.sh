#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

preset=""
target_path=""
config_path="./takeover.config.json"
source_docs_path=""
dry_run_args=()
generator_args=()

resolve_preset_alias() {
  local value="${1:-}"
  case "${value,,}" in
    "") printf '%s' "" ;;
    new|new_project) printf '%s' "new_project" ;;
    existing|existing_project) printf '%s' "existing_project" ;;
    docs|source_docs|source_docs_project) printf '%s' "source_docs_project" ;;
    *)
      echo "Unsupported preset: $value. Use existing, new, docs, existing_project, new_project, or source_docs_project." >&2
      exit 2
      ;;
  esac
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -P|--preset) preset="${2:-}"; shift 2 ;;
    -T|--target-path) target_path="${2:-}"; shift 2 ;;
    -D|--source-docs-path) source_docs_path="${2:-}"; shift 2 ;;
    -C|--config-path) config_path="${2:-}"; shift 2 ;;
    --preset) preset="${2:-}"; shift 2 ;;
    --target-path) target_path="${2:-}"; shift 2 ;;
    --config-path) config_path="${2:-}"; shift 2 ;;
    --source-docs-path) source_docs_path="${2:-}"; shift 2 ;;
    --dry-run) dry_run_args+=(--dry-run); shift ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

preset="$(resolve_preset_alias "$preset")"

[[ -n "$preset" ]] && generator_args+=(--preset "$preset")
[[ -n "$target_path" ]] && generator_args+=(--target-path "$target_path")
[[ -n "$source_docs_path" ]] && generator_args+=(--source-docs-path "$source_docs_path")
generator_args+=(--output-path "$config_path")

bash "$script_dir/new-takeover-config.sh" "${generator_args[@]}" "${dry_run_args[@]}"

if [[ " ${dry_run_args[*]} " == *" --dry-run "* ]]; then
  exit 0
fi

exec bash "$script_dir/../takeover.sh" "$config_path"
