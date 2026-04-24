#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  test-workspace-readiness.sh --workspace-path PATH [--fail-on-warning] [--json]

Aliases:
  -WorkspacePath PATH
  -FailOnWarning
  -Json

Notes:
  - This script requires python3 to parse workspace.config.json.
EOF
}

workspace_path=""
fail_on_warning=0
json_output=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --workspace-path|-WorkspacePath) workspace_path="${2:-}"; shift 2 ;;
    --fail-on-warning|-FailOnWarning) fail_on_warning=1; shift ;;
    --json|-Json) json_output=1; shift ;;
    --help|-h) show_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; show_usage >&2; exit 2 ;;
  esac
done

if [[ -z "$workspace_path" ]]; then
  echo "Missing required --workspace-path PATH" >&2
  show_usage >&2
  exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
  if [[ "$json_output" -eq 1 ]]; then
    printf '{"workspace":"%s","status":"not_ready","summary":{"pass":0,"warning":0,"error":1},"results":[{"level":"error","area":"runtime","item":"python3","message":"python3 is required to parse workspace.config.json.","path":"","recommendation":"Install python3, then rerun test-workspace-readiness.sh."}]}\n' "$workspace_path"
  else
    echo "Workspace takeover readiness check"
    echo "Workspace: $workspace_path"
    echo "Status: not_ready"
    echo "Summary: 0 pass, 0 warning, 1 error"
    echo ""
    echo "[ERROR] runtime - python3: python3 is required to parse workspace.config.json."
    echo "  Next: Install python3, then rerun test-workspace-readiness.sh."
  fi
  exit 1
fi

python3 - "$workspace_path" "$json_output" "$fail_on_warning" <<'PY'
import json
import os
import shutil
import subprocess
import sys

workspace_arg = sys.argv[1]
json_output = sys.argv[2] == "1"
fail_on_warning = sys.argv[3] == "1"

results = []


def add_result(level, area, item, message, path="", recommendation=""):
    results.append({
        "level": level,
        "area": area,
        "item": item,
        "message": message,
        "path": path,
        "recommendation": recommendation,
    })


def trimmed(value):
    if value is None:
        return ""
    return str(value).strip()


def resolve_configured_path(base, configured):
    if os.path.isabs(configured):
        return os.path.abspath(configured)
    return os.path.abspath(os.path.join(base, configured))


def run_git(path, *args):
    try:
        completed = subprocess.run(
            ["git", "-C", path, *args],
            capture_output=True,
            text=True,
            check=False,
        )
        return completed.returncode, completed.stdout.strip()
    except Exception:
        return 1, ""


def is_git_repo(path):
    code, top_level = run_git(path, "rev-parse", "--show-toplevel")
    if code == 0 and top_level:
        return os.path.normcase(os.path.abspath(top_level)) == os.path.normcase(os.path.abspath(path))
    return os.path.exists(os.path.join(path, ".git"))


def finalize(workspace_resolved):
    pass_count = sum(1 for item in results if item["level"] == "pass")
    warning_count = sum(1 for item in results if item["level"] == "warning")
    error_count = sum(1 for item in results if item["level"] == "error")

    if error_count > 0:
        status = "not_ready"
    elif warning_count > 0:
        status = "ready_with_warnings"
    else:
        status = "ready"

    payload = {
        "workspace": workspace_resolved,
        "status": status,
        "summary": {
            "pass": pass_count,
            "warning": warning_count,
            "error": error_count,
        },
        "results": results,
    }

    if json_output:
        print(json.dumps(payload, ensure_ascii=False))
    else:
        print("Workspace takeover readiness check")
        print(f"Workspace: {workspace_resolved}")
        print(f"Status: {status}")
        print(f"Summary: {pass_count} pass, {warning_count} warning, {error_count} error")
        print("")
        for item in results:
            print(f"[{item['level'].upper()}] {item['area']} - {item['item']}: {item['message']}")
            if item["path"]:
                print(f"  Path: {item['path']}")
            if item["recommendation"]:
                print(f"  Next: {item['recommendation']}")

    if error_count > 0:
        raise SystemExit(1)
    if fail_on_warning and warning_count > 0:
        raise SystemExit(1)
    raise SystemExit(0)


if not os.path.exists(workspace_arg):
    add_result("error", "workspace", "path", "Workspace path does not exist.", workspace_arg, "Create the workspace directory or pass the correct --workspace-path.")
    finalize(workspace_arg)

workspace_root = os.path.abspath(workspace_arg)
config_path = os.path.join(workspace_root, "workspace.config.json")

if not os.path.exists(config_path):
    add_result("error", "config", "exists", "workspace.config.json is missing.", "workspace.config.json", "Run init-agent-workspace.sh first, then edit workspace.config.json.")
    finalize(workspace_root)

try:
    with open(config_path, "r", encoding="utf-8") as handle:
        config = json.load(handle)
    add_result("pass", "config", "json", "workspace.config.json is valid JSON.", "workspace.config.json")
except Exception as exc:
    add_result("error", "config", "json", f"workspace.config.json is invalid JSON: {exc}", "workspace.config.json", "Fix JSON syntax before running workspace takeover.")
    finalize(workspace_root)

supported_modes = {"single_project", "multi_project_independent", "multi_project_systems"}

schema_version = config.get("schema_version")
if schema_version == 1:
    add_result("pass", "config", "schema_version", "Config schema version is 1.", "workspace.config.json")
elif schema_version is None:
    add_result("error", "config", "schema_version", "workspace.config.json is missing schema_version.", "workspace.config.json", "Add schema_version to the config root.")
else:
    add_result("warning", "config", "schema_version", f"Unsupported schema_version '{schema_version}'.", "workspace.config.json", "Update the package or migrate workspace.config.json to schema version 1.")

workspace_name = trimmed(config.get("workspace_name"))
if workspace_name:
    add_result("pass", "config", "workspace_name", f"Workspace name is '{workspace_name}'.", "workspace.config.json")
else:
    add_result("warning", "config", "workspace_name", "workspace_name is empty.", "workspace.config.json", "Fill workspace_name so future agents can identify the workspace quickly.")

configured_root = trimmed(config.get("root_path"))
if configured_root:
    resolved_root = resolve_configured_path(workspace_root, configured_root)
    if resolved_root == workspace_root:
        add_result("pass", "config", "root_path", "root_path matches the current workspace path.", "workspace.config.json")
    else:
        add_result("warning", "config", "root_path", "root_path does not match the current workspace path.", "workspace.config.json", "Update root_path after moving or copying the workspace.")
else:
    add_result("warning", "config", "root_path", "root_path is empty.", "workspace.config.json", "Set root_path to the current workspace root.")

workspace_mode = trimmed(config.get("workspace_mode"))
if workspace_mode in supported_modes:
    add_result("pass", "config", "workspace_mode", f"workspace_mode is '{workspace_mode}'.", "workspace.config.json")
else:
    add_result("error", "config", "workspace_mode", "workspace_mode must be one of: single_project, multi_project_independent, multi_project_systems.", "workspace.config.json", "Set workspace_mode before running workspace takeover.")

workspace_layer = config.get("workspace_layer")
workspace_layer_enabled = False
agents_required = False
project_map_required = False
systems_dir_required = False
workspace_git_required = False

if isinstance(workspace_layer, dict):
    add_result("pass", "config", "workspace_layer", "workspace_layer section exists.", "workspace.config.json")
    for field in ("enabled", "agents_required", "project_map_required", "systems_dir_required", "git_repo"):
        if field in workspace_layer:
            add_result("pass", "config", f"workspace_layer.{field}", f"workspace_layer.{field} is set.", "workspace.config.json")
        else:
            add_result("error", "config", f"workspace_layer.{field}", f"workspace_layer.{field} is missing.", "workspace.config.json", "Add this boolean field to workspace_layer.")

    workspace_layer_enabled = bool(workspace_layer.get("enabled", False))
    agents_required = bool(workspace_layer.get("agents_required", False))
    project_map_required = bool(workspace_layer.get("project_map_required", False))
    systems_dir_required = bool(workspace_layer.get("systems_dir_required", False))
    workspace_git_required = bool(workspace_layer.get("git_repo", False))

    if not workspace_layer_enabled and (agents_required or project_map_required or systems_dir_required):
        add_result("error", "config", "workspace_layer.enabled", "workspace_layer.enabled is false while required workspace files are enabled.", "workspace.config.json", "Set workspace_layer.enabled to true or turn off the required workspace-layer flags.")

    if workspace_mode == "single_project" and systems_dir_required:
        add_result("warning", "config", "workspace_mode.single_project", "single_project mode usually does not require docs/systems/.", "workspace.config.json", "Turn off systems_dir_required unless this root is acting as a true workspace.")
    if workspace_mode == "multi_project_independent":
        if not workspace_layer_enabled:
            add_result("error", "config", "workspace_mode.multi_project_independent", "multi_project_independent mode requires workspace_layer.enabled = true.", "workspace.config.json", "Enable workspace_layer for multi-project routing.")
        if not project_map_required:
            add_result("error", "config", "workspace_mode.multi_project_independent", "multi_project_independent mode requires project_map_required = true.", "workspace.config.json", "Require docs/WORKSPACE_PROJECT_MAP.md for multi-project routing.")
    if workspace_mode == "multi_project_systems":
        if not workspace_layer_enabled:
            add_result("error", "config", "workspace_mode.multi_project_systems", "multi_project_systems mode requires workspace_layer.enabled = true.", "workspace.config.json", "Enable workspace_layer for system-level routing.")
        if not agents_required:
            add_result("error", "config", "workspace_mode.multi_project_systems", "multi_project_systems mode requires agents_required = true.", "workspace.config.json", "Require a workspace AGENTS.md entrypoint.")
        if not project_map_required:
            add_result("error", "config", "workspace_mode.multi_project_systems", "multi_project_systems mode requires project_map_required = true.", "workspace.config.json", "Require docs/WORKSPACE_PROJECT_MAP.md for system routing.")
        if not systems_dir_required:
            add_result("error", "config", "workspace_mode.multi_project_systems", "multi_project_systems mode requires systems_dir_required = true.", "workspace.config.json", "Require docs/systems/ when repos declare shared systems.")
else:
    add_result("error", "config", "workspace_layer", "workspace_layer section is missing.", "workspace.config.json", "Add workspace_layer settings to the config.")

workspace_agents_path = os.path.join(workspace_root, "AGENTS.md")
project_map_path = os.path.join(workspace_root, "docs", "WORKSPACE_PROJECT_MAP.md")
systems_dir_path = os.path.join(workspace_root, "docs", "systems")

if agents_required:
    if os.path.exists(workspace_agents_path):
        add_result("pass", "workspace", "AGENTS.md", "Required workspace AGENTS.md exists.", "AGENTS.md")
    else:
        add_result("error", "workspace", "AGENTS.md", "Required workspace AGENTS.md is missing.", "AGENTS.md", "Create it from templates/WORKSPACE_AGENTS.md or rerun init-agent-workspace.")
elif os.path.exists(workspace_agents_path):
    add_result("pass", "workspace", "AGENTS.md", "Workspace AGENTS.md exists.", "AGENTS.md")

if project_map_required:
    if os.path.exists(project_map_path):
        add_result("pass", "workspace", "WORKSPACE_PROJECT_MAP.md", "Required workspace project map exists.", "docs/WORKSPACE_PROJECT_MAP.md")
    else:
        add_result("error", "workspace", "WORKSPACE_PROJECT_MAP.md", "Required workspace project map is missing.", "docs/WORKSPACE_PROJECT_MAP.md", "Create it from templates/workspace/docs/WORKSPACE_PROJECT_MAP.md or rerun init-agent-workspace.")
elif os.path.exists(project_map_path):
    add_result("pass", "workspace", "WORKSPACE_PROJECT_MAP.md", "Workspace project map exists.", "docs/WORKSPACE_PROJECT_MAP.md")

if systems_dir_required:
    if os.path.exists(systems_dir_path):
        add_result("pass", "workspace", "docs/systems", "Required docs/systems directory exists.", "docs/systems")
    else:
        add_result("error", "workspace", "docs/systems", "Required docs/systems directory is missing.", "docs/systems", "Create docs/systems or rerun init-agent-workspace with systems enabled.")
elif os.path.exists(systems_dir_path):
    add_result("pass", "workspace", "docs/systems", "docs/systems directory exists.", "docs/systems")

if workspace_git_required:
    if is_git_repo(workspace_root):
        add_result("pass", "workspace", "git", "Workspace root is a Git repository as required.", ".git")
    else:
        add_result("error", "workspace", "git", "Workspace root is expected to be a Git repository but is not.", ".git", "Run init-agent-workspace --init-git or initialize Git manually.")
elif is_git_repo(workspace_root):
    add_result("warning", "workspace", "git", "Workspace root is a Git repository even though git_repo is false.", ".git", "Keep this only if you intentionally track workspace-level routing docs.")

project_like_docs = [
    name
    for name in (
        "00_AI_WORKBOOK.md",
        "01_PRODUCT_SPEC.md",
        "02_REQUIREMENTS.md",
        "03_TECH_DESIGN.md",
        "04_API_SPEC.md",
        "05_DATA_MODEL.md",
        "06_PROGRESS.md",
        "07_CHANGELOG.md",
        "08_TECH_NOTES.md",
        "09_DEPLOY_GUIDE.md",
        "10_GIT_WORKFLOW.md",
    )
    if os.path.exists(os.path.join(workspace_root, "docs", name))
]

if workspace_mode != "single_project" and project_like_docs:
    joined = ", ".join(f"docs/{name}" for name in project_like_docs)
    add_result("warning", "workspace", "project-docs-at-root", "Project-level docs/00-10 files exist at the workspace root.", joined, "Move project-level docs into the correct repo if this root is only a workspace.")
else:
    add_result("pass", "workspace", "project-docs-at-root", "No unexpected project-level docs were found at the workspace root for this mode.", "docs")

git_profiles = config.get("git_profiles")
git_profile_names = []
if isinstance(git_profiles, dict):
    git_profile_names = list(git_profiles.keys())
    if git_profile_names:
        add_result("pass", "config", "git_profiles", f"git_profiles contains {len(git_profile_names)} profile(s).", "workspace.config.json")
    else:
        add_result("warning", "config", "git_profiles", "git_profiles is empty.", "workspace.config.json", "Add reusable repo-local Git identities before onboarding multiple repos.")
else:
    add_result("warning", "config", "git_profiles", "git_profiles section is missing or empty.", "workspace.config.json", "Add reusable repo-local Git identities before onboarding multiple repos.")
    git_profiles = {}

for profile_name in git_profile_names:
    profile = git_profiles.get(profile_name, {})
    profile_user = trimmed(profile.get("name"))
    profile_email = trimmed(profile.get("email"))
    if profile_user and profile_email:
        add_result("pass", "git_profiles", profile_name, f"Git profile '{profile_name}' has name and email.", "workspace.config.json")
    else:
        add_result("warning", "git_profiles", profile_name, f"Git profile '{profile_name}' is missing name or email.", "workspace.config.json", "Fill both name and email for each reusable Git profile.")

repos = config.get("repos")
if isinstance(repos, list):
    add_result("pass", "config", "repos", "repos array is present.", "workspace.config.json")
else:
    add_result("error", "config", "repos", "repos array is missing.", "workspace.config.json", "Add repos, even if the array is empty for now.")
    repos = []

if workspace_mode.startswith("multi_project_") and not repos:
    add_result("warning", "repos", "count", "No repos are configured for a multi-project workspace.", "workspace.config.json", "Add repo entries before relying on workspace-level routing.")
elif workspace_mode == "single_project" and not repos:
    add_result("warning", "repos", "count", "No repo entries are configured.", "workspace.config.json", "Add the single target repo if you want config-driven readiness and future takeover packs.")
else:
    add_result("pass", "repos", "count", f"workspace.config.json contains {len(repos)} repo entry(s).", "workspace.config.json")

referenced_systems = set()
git_is_available = shutil.which("git") is not None

for index, repo in enumerate(repos):
    if not isinstance(repo, dict):
        add_result("error", "repos", f"repo[{index}]", "Repo entry must be an object.", "workspace.config.json", "Fix this repos entry.")
        continue

    repo_name = trimmed(repo.get("name"))
    repo_path = trimmed(repo.get("path"))
    repo_system = trimmed(repo.get("system"))
    repo_git_repo = bool(repo.get("git_repo", False)) if "git_repo" in repo else False
    repo_git_profile = trimmed(repo.get("git_profile"))
    repo_takeover_enabled = bool(repo.get("takeover_enabled", False)) if "takeover_enabled" in repo else False
    repo_label = repo_name if repo_name else f"repo[{index}]"

    if repo_name:
        add_result("pass", "repos", f"{repo_label}.name", "Repo entry has a name.", "workspace.config.json")
    else:
        add_result("error", "repos", f"{repo_label}.name", "Repo entry is missing name.", "workspace.config.json", f"Fill repos[{index}].name.")

    if repo_path:
        add_result("pass", "repos", f"{repo_label}.path", "Repo entry has a path.", "workspace.config.json")
    else:
        add_result("error", "repos", f"{repo_label}.path", "Repo entry is missing path.", "workspace.config.json", f"Fill repos[{index}].path.")
        continue

    resolved_repo_path = resolve_configured_path(workspace_root, repo_path)
    if os.path.exists(resolved_repo_path):
        add_result("pass", "repos", f"{repo_label}.exists", "Repo path exists.", resolved_repo_path)
    else:
        add_result("error", "repos", f"{repo_label}.exists", "Repo path does not exist.", resolved_repo_path, f"Fix repos[{index}].path or create the missing repo directory.")
        continue

    common_root = os.path.commonpath([workspace_root, resolved_repo_path])
    if common_root.lower() != workspace_root.lower():
        add_result("warning", "repos", f"{repo_label}.scope", "Repo path points outside the workspace root.", resolved_repo_path, "Keep this only if the workspace intentionally routes to an external repo.")

    if "git_repo" not in repo:
        add_result("warning", "repos", f"{repo_label}.git_repo", "git_repo is missing.", "workspace.config.json", "Set git_repo to true or false for each repo.")

    if repo_git_repo:
        if is_git_repo(resolved_repo_path):
            add_result("pass", "repos", f"{repo_label}.git", "Repo is a Git repository.", resolved_repo_path)
        else:
            add_result("error", "repos", f"{repo_label}.git", "Repo is expected to be a Git repository but is not.", resolved_repo_path, "Initialize Git or set git_repo to false.")

        if repo_git_profile:
            if repo_git_profile in git_profile_names:
                add_result("pass", "repos", f"{repo_label}.git_profile", f"Repo references known Git profile '{repo_git_profile}'.", "workspace.config.json")
            else:
                add_result("error", "repos", f"{repo_label}.git_profile", f"Repo references unknown Git profile '{repo_git_profile}'.", "workspace.config.json", f"Add the missing profile to git_profiles or change repos[{index}].git_profile.")
        else:
            add_result("warning", "repos", f"{repo_label}.git_profile", "Repo does not declare a git_profile.", "workspace.config.json", "Assign a Git profile so repo-local identity can be checked before commit.")

        if repo_git_profile and repo_git_profile in git_profile_names and git_is_available and is_git_repo(resolved_repo_path):
            expected = git_profiles.get(repo_git_profile, {})
            expected_name = trimmed(expected.get("name"))
            expected_email = trimmed(expected.get("email"))
            _, local_name = run_git(resolved_repo_path, "config", "--local", "user.name")
            _, local_email = run_git(resolved_repo_path, "config", "--local", "user.email")
            if not local_name and not local_email:
                add_result("warning", "repos", f"{repo_label}.git_identity", "Repo-local Git identity is not configured.", resolved_repo_path, "Run git config user.name/user.email in the repo to match workspace.config.json.")
            elif (expected_name and local_name != expected_name) or (expected_email and local_email != expected_email):
                add_result("warning", "repos", f"{repo_label}.git_identity", "Repo-local Git identity does not match the configured profile.", resolved_repo_path, "Align repo-local git config with workspace.config.json before commit.")
            else:
                add_result("pass", "repos", f"{repo_label}.git_identity", "Repo-local Git identity matches the configured profile.", resolved_repo_path)
        elif repo_git_profile and repo_git_profile in git_profile_names and not git_is_available:
            add_result("warning", "repos", f"{repo_label}.git_identity", "git command is unavailable; skipped repo-local identity check.", resolved_repo_path, "Run this check in an environment with git installed.")
    elif repo_git_profile:
        add_result("warning", "repos", f"{repo_label}.git_profile", f"Repo declares git_profile '{repo_git_profile}' while git_repo is false.", "workspace.config.json", "Either turn git_repo on or remove the unused git_profile.")

    if "takeover_enabled" not in repo:
        add_result("warning", "repos", f"{repo_label}.takeover_enabled", "takeover_enabled is missing.", "workspace.config.json", "Set takeover_enabled so future agents know whether this repo is already onboarded.")
    elif repo_takeover_enabled:
        repo_agents_path = os.path.join(resolved_repo_path, "AGENTS.md")
        repo_workbook_path = os.path.join(resolved_repo_path, "docs", "00_AI_WORKBOOK.md")
        if os.path.exists(repo_agents_path):
            add_result("pass", "repos", f"{repo_label}.takeover_agents", "Takeover-enabled repo has AGENTS.md.", repo_agents_path)
        else:
            add_result("warning", "repos", f"{repo_label}.takeover_agents", "Takeover-enabled repo is missing AGENTS.md.", repo_agents_path, "Initialize takeover files inside this repo before delegating project work.")
        if os.path.exists(repo_workbook_path):
            add_result("pass", "repos", f"{repo_label}.takeover_workbook", "Takeover-enabled repo has docs/00_AI_WORKBOOK.md.", repo_workbook_path)
        else:
            add_result("warning", "repos", f"{repo_label}.takeover_workbook", "Takeover-enabled repo is missing docs/00_AI_WORKBOOK.md.", repo_workbook_path, "Initialize project docs or copy the workbook template into this repo.")

    if repo_system:
        referenced_systems.add(repo_system)
        add_result("pass", "repos", f"{repo_label}.system", f"Repo is linked to system '{repo_system}'.", "workspace.config.json")

if workspace_mode == "multi_project_systems" and len(repos) < 2:
    add_result("warning", "repos", "count", "multi_project_systems mode usually expects at least two repos.", "workspace.config.json", "Confirm that this workspace really needs system-level routing.")

if referenced_systems:
    if not systems_dir_required:
        add_result("error", "systems", "config", "Repos reference system names but workspace_layer.systems_dir_required is false.", "workspace.config.json", "Turn on systems_dir_required when any repo belongs to a shared system.")
    for system_name in sorted(referenced_systems):
        system_doc_path = os.path.join(workspace_root, "docs", "systems", f"{system_name}.md")
        if os.path.exists(system_doc_path):
            add_result("pass", "systems", system_name, "System relation doc exists.", system_doc_path)
        else:
            add_result("error", "systems", system_name, "System relation doc is missing.", system_doc_path, f"Create docs/systems/{system_name}.md from SYSTEM_RELATION_TEMPLATE.md.")
else:
    add_result("pass", "systems", "references", "No cross-repo systems are declared in workspace.config.json.", "workspace.config.json")

finalize(workspace_root)
PY
