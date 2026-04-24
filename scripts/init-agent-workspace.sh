#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  init-agent-workspace.sh --workspace-path PATH [--workspace-mode MODE] [--create-workspace-agents] [--create-systems-dir] [--init-git] [--dry-run]

Modes:
  single_project
  multi_project_independent
  multi_project_systems

Aliases:
  -WorkspacePath PATH
  -WorkspaceMode MODE
  -CreateWorkspaceAgents
  -CreateSystemsDir
  -InitGit
  -DryRun
EOF
}

workspace_path=""
workspace_mode="multi_project_independent"
create_workspace_agents=0
create_systems_dir=0
init_git=0
dry_run=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --workspace-path|-WorkspacePath) workspace_path="${2:-}"; shift 2 ;;
    --workspace-mode|-WorkspaceMode) workspace_mode="${2:-}"; shift 2 ;;
    --create-workspace-agents|-CreateWorkspaceAgents) create_workspace_agents=1; shift ;;
    --create-systems-dir|-CreateSystemsDir) create_systems_dir=1; shift ;;
    --init-git|-InitGit) init_git=1; shift ;;
    --dry-run|-DryRun) dry_run=1; shift ;;
    --help|-h) show_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; show_usage >&2; exit 2 ;;
  esac
done

if [[ -z "$workspace_path" ]]; then
  echo "Missing required --workspace-path PATH" >&2
  show_usage >&2
  exit 2
fi

case "$workspace_mode" in
  single_project|multi_project_independent|multi_project_systems) ;;
  *)
    echo "Invalid --workspace-mode: $workspace_mode" >&2
    show_usage >&2
    exit 2
    ;;
esac

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
package_root="$(cd "$script_dir/.." && pwd)"
templates="$package_root/templates"
workspace_templates="$templates/workspace"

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

workspace="$(abs_path "$workspace_path")"
workspace_name="$(basename "$workspace")"

should_create_workspace_agents="$create_workspace_agents"
should_create_systems_dir="$create_systems_dir"

if [[ "$workspace_mode" == "multi_project_systems" ]]; then
  should_create_workspace_agents=1
  should_create_systems_dir=1
fi

should_create_project_map=0
workspace_layer_enabled=0
if [[ "$workspace_mode" != "single_project" || "$should_create_workspace_agents" -eq 1 || "$should_create_systems_dir" -eq 1 ]]; then
  should_create_project_map=1
  workspace_layer_enabled=1
fi

if [[ "$workspace_mode" == "single_project" && ( "$create_workspace_agents" -eq 1 || "$create_systems_dir" -eq 1 ) ]]; then
  echo "single_project mode usually does not need workspace-layer files; creating explicitly requested files anyway."
fi

if [[ ! -e "$workspace" ]]; then
  if [[ "$dry_run" -eq 1 ]]; then
    echo "[dry-run] Would create workspace directory $workspace"
  else
    mkdir -p "$workspace"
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

preferred_git_name() {
  if command -v git >/dev/null 2>&1; then
    git config --global user.name 2>/dev/null || true
  fi
}

preferred_git_email() {
  if command -v git >/dev/null 2>&1; then
    git config --global user.email 2>/dev/null || true
  fi
}

default_git_name="$(preferred_git_name)"
default_git_email="$(preferred_git_email)"
[[ -z "$default_git_name" ]] && default_git_name="AI Assistant"
[[ -z "$default_git_email" ]] && default_git_email="ai-assistant@example.local"

config_path="$workspace/workspace.config.json"
if [[ ! -e "$config_path" ]]; then
  if [[ "$dry_run" -eq 1 ]]; then
    echo "[dry-run] Would create $config_path"
  else
    cat >"$config_path" <<EOF
{
  "schema_version": 1,
  "workspace_name": "$workspace_name",
  "root_path": "$workspace",
  "workspace_mode": "$workspace_mode",
  "workspace_layer": {
    "enabled": $([[ "$workspace_layer_enabled" -eq 1 ]] && echo true || echo false),
    "agents_required": $([[ "$should_create_workspace_agents" -eq 1 ]] && echo true || echo false),
    "project_map_required": $([[ "$should_create_project_map" -eq 1 ]] && echo true || echo false),
    "systems_dir_required": $([[ "$should_create_systems_dir" -eq 1 ]] && echo true || echo false),
    "git_repo": $([[ "$init_git" -eq 1 ]] && echo true || echo false)
  },
  "git_profiles": {
    "default": {
      "name": "$default_git_name",
      "email": "$default_git_email"
    }
  },
  "repos": []
}
EOF
    echo "Created $config_path"
  fi
else
  echo "Skipped existing $config_path"
fi

if [[ "$should_create_project_map" -eq 1 || "$should_create_systems_dir" -eq 1 ]]; then
  docs_target="$workspace/docs"
  ensure_dir "$docs_target"

  if [[ "$should_create_project_map" -eq 1 ]]; then
    copy_if_missing "$workspace_templates/docs/WORKSPACE_PROJECT_MAP.md" "$docs_target/WORKSPACE_PROJECT_MAP.md"
  fi

  if [[ "$should_create_systems_dir" -eq 1 ]]; then
    ensure_dir "$docs_target/systems"
  elif [[ -e "$docs_target/systems" ]]; then
    echo "Directory exists $docs_target/systems"
  else
    echo "Skipped docs/systems (use --create-systems-dir or multi_project_systems mode to create it)"
  fi
else
  echo "Skipped workspace docs (single_project mode does not require workspace-layer files by default)"
fi

if [[ "$should_create_workspace_agents" -eq 1 ]]; then
  copy_if_missing "$templates/WORKSPACE_AGENTS.md" "$workspace/AGENTS.md"
elif [[ -e "$workspace/AGENTS.md" ]]; then
  echo "Workspace AGENTS.md already exists"
else
  echo "Skipped workspace AGENTS.md (use --create-workspace-agents or multi_project_systems mode to create it)"
fi

if [[ "$init_git" -eq 1 ]]; then
  if [[ "$dry_run" -eq 1 ]]; then
    if [[ ! -e "$workspace/.git" ]]; then
      echo "[dry-run] Would run git init in $workspace"
    else
      echo "[dry-run] Git repository already exists at $workspace/.git"
    fi
    echo "[dry-run] Would ensure workspace-level git user.name and user.email are configured if missing"
    echo "[dry-run] Would run git status in $workspace"
  else
    if ! command -v git >/dev/null 2>&1; then
      echo "git command not found; cannot initialize Git" >&2
      exit 1
    fi
    if [[ ! -e "$workspace/.git" ]]; then
      git -C "$workspace" init
    fi
    if ! git -C "$workspace" config user.name >/dev/null; then
      git -C "$workspace" config user.name "$default_git_name"
    fi
    if ! git -C "$workspace" config user.email >/dev/null; then
      git -C "$workspace" config user.email "$default_git_email"
    fi
    git -C "$workspace" status
  fi
fi

echo ""
if [[ "$dry_run" -eq 1 ]]; then
  echo "[dry-run] Preview completed for workspace $workspace"
  echo "[dry-run] No files were changed."
  echo "Next: rerun without --dry-run to initialize workspace routing files and workspace.config.json."
else
  echo "Workspace takeover files initialized at $workspace"
  echo "Next: edit workspace.config.json, fill docs/WORKSPACE_PROJECT_MAP.md when created, add docs/systems/<system>.md when needed, then run test-workspace-readiness before entering project repos."
fi
