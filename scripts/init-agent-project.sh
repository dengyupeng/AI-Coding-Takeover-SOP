#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  init-agent-project.sh --target-path PATH [--source-docs PATH] [--copy-package] [--init-git] [--dry-run]

Aliases:
  -TargetPath PATH
  -SourceDocs PATH
  -CopyPackage
  -InitGit
  -DryRun
EOF
}

target_path=""
source_docs=""
copy_package=0
init_git=0
dry_run=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-path|-TargetPath) target_path="${2:-}"; shift 2 ;;
    --source-docs|-SourceDocs) source_docs="${2:-}"; shift 2 ;;
    --copy-package|-CopyPackage) copy_package=1; shift ;;
    --init-git|-InitGit) init_git=1; shift ;;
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

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
package_root="$(cd "$script_dir/.." && pwd)"
templates="$package_root/templates"

abs_path() {
  local path="$1"
  if command -v python3 >/dev/null 2>&1; then
    python3 -c 'import os, sys; print(os.path.abspath(sys.argv[1]))' "$path"
  elif [[ "$path" = /* ]]; then
    printf '%s\n' "$path"
  else
    printf '%s/%s\n' "$(pwd)" "$path"
  fi
}

target="$(abs_path "$target_path")"

if [[ ! -e "$target" ]]; then
  if [[ "$dry_run" -eq 1 ]]; then
    echo "[dry-run] Would create target directory $target"
  else
    mkdir -p "$target"
  fi
fi

if [[ "$dry_run" -eq 1 ]]; then
  echo "[dry-run] Preview mode. No files, directories, or Git config will be changed."
fi

ensure_dir() {
  local path="$1"
  if [[ ! -e "$path" ]]; then
    if [[ "$dry_run" -eq 1 ]]; then
      echo "[dry-run] Would create directory $path"
    else
      mkdir -p "$path"
      echo "Created directory $path"
    fi
  else
    echo "Directory exists $path"
  fi
}

copy_if_missing() {
  local source="$1"
  local destination="$2"
  if [[ ! -e "$destination" ]]; then
    if [[ "$dry_run" -eq 1 ]]; then
      echo "[dry-run] Would create $destination from $source"
    else
      cp -R "$source" "$destination"
      echo "Created $destination"
    fi
  else
    echo "Skipped existing $destination"
  fi
}

copy_if_missing "$templates/AGENTS.md" "$target/AGENTS.md"
copy_if_missing "$templates/HANDOFF.md" "$target/HANDOFF.md"
copy_if_missing "$templates/WORK_REPORT.md" "$target/WORK_REPORT.md"
copy_if_missing "$templates/tasks.json" "$target/tasks.json"
copy_if_missing "$templates/progress.md" "$target/progress.md"
copy_if_missing "$templates/.gitignore" "$target/.gitignore"
copy_if_missing "$templates/.env.example" "$target/.env.example"

docs_target="$target/docs"
ensure_dir "$docs_target"

for source in "$templates/docs"/*; do
  if [[ -f "$source" ]]; then
    copy_if_missing "$source" "$docs_target/$(basename "$source")"
  fi
done

if [[ -n "$source_docs" ]]; then
  source_docs_abs="$(abs_path "$source_docs")"
  if [[ ! -d "$source_docs_abs" ]]; then
    echo "Source docs path does not exist or is not a directory: $source_docs" >&2
    exit 1
  fi
  source_target="$docs_target/source"
  ensure_dir "$source_target"
  for src_file in "$source_docs_abs"/*; do
    if [[ -f "$src_file" ]]; then
      dest_file="$source_target/$(basename "$src_file")"
      if [[ ! -e "$dest_file" ]]; then
        if [[ "$dry_run" -eq 1 ]]; then
          echo "[dry-run] Would copy source doc $src_file to $dest_file"
        else
          cp "$src_file" "$dest_file"
          echo "Copied source doc $(basename "$src_file")"
        fi
      else
        echo "Skipped existing source doc $(basename "$src_file")"
      fi
    fi
  done
fi

if [[ "$copy_package" -eq 1 ]]; then
  package_target="$target/AI-Coding-Takeover-SOP"
  if [[ ! -e "$package_target" ]]; then
    if [[ "$dry_run" -eq 1 ]]; then
      echo "[dry-run] Would copy AI-Coding-Takeover-SOP package to $package_target"
    else
      cp -R "$package_root" "$package_target"
      echo "Copied AI-Coding-Takeover-SOP package into project"
    fi
  else
    echo "Skipped existing AI-Coding-Takeover-SOP package"
  fi
fi

if [[ "$init_git" -eq 1 ]]; then
  if [[ "$dry_run" -eq 1 ]]; then
    if [[ ! -e "$target/.git" ]]; then
      echo "[dry-run] Would run git init in $target"
    else
      echo "[dry-run] Git repository already exists at $target/.git"
    fi
    echo "[dry-run] Would ensure project-level git user.name and user.email are configured if missing"
    echo "[dry-run] Would run git status in $target"
  else
    if ! command -v git >/dev/null 2>&1; then
      echo "git command not found; cannot initialize Git" >&2
      exit 1
    fi
    if [[ ! -e "$target/.git" ]]; then
      git -C "$target" init
    fi
    if ! git -C "$target" config user.name >/dev/null; then
      git -C "$target" config user.name "AI Assistant"
    fi
    if ! git -C "$target" config user.email >/dev/null; then
      git -C "$target" config user.email "ai-assistant@example.local"
    fi
    git -C "$target" status
  fi
fi

echo ""
if [[ "$dry_run" -eq 1 ]]; then
  echo "[dry-run] Preview completed for $target"
  echo "[dry-run] No files were changed."
  echo "Next: rerun without --dry-run to initialize takeover files."
else
  echo "AI takeover files initialized at $target"
  echo "Optional readiness check: run this package's scripts/test-takeover-readiness.sh with --target-path $target before first takeover."
  if [[ -n "$source_docs" ]]; then
    echo "Source documents copied to $target/docs/source/"
    echo "Next: start an AI session and use the Source Document Analysis prompt to analyze docs/source/ and generate SPEC, PLAN, and tasks."
  else
    echo "Next: start an AI session in the target project and ask it to read AGENTS.md and docs/00_AI_WORKBOOK.md."
  fi
fi
