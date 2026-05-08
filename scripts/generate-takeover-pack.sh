#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  generate-takeover-pack.sh --target-path PATH [--output-dir DIR] [--focus-repo NAME] [--focus-system NAME] [--dry-run]

Aliases:
  -TargetPath PATH
  -OutputDir DIR
  -FocusRepo NAME
  -FocusSystem NAME
  -DryRun

Notes:
  - This script requires python3.
EOF
}

target_path=""
output_dir="takeover-pack"
focus_repo=""
focus_system=""
dry_run=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-path|-TargetPath) target_path="${2:-}"; shift 2 ;;
    --output-dir|-OutputDir) output_dir="${2:-}"; shift 2 ;;
    --focus-repo|-FocusRepo) focus_repo="${2:-}"; shift 2 ;;
    --focus-system|-FocusSystem) focus_system="${2:-}"; shift 2 ;;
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

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required for generate-takeover-pack.sh" >&2
  exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
package_root="$(cd "$script_dir/.." && pwd)"

python3 - "$package_root" "$target_path" "$output_dir" "$focus_repo" "$focus_system" "$dry_run" <<'PY'
import json
import os
import re
import subprocess
import sys
from pathlib import Path


package_root = Path(sys.argv[1]).resolve()
target_arg = sys.argv[2]
output_dir = sys.argv[3]
focus_repo = sys.argv[4]
focus_system = sys.argv[5]
dry_run = sys.argv[6] == "1"

manifest_path = package_root / "PACKAGE_MANIFEST.json"
generator_version = "unknown"
if manifest_path.exists():
    try:
        generator_version = json.loads(manifest_path.read_text(encoding="utf-8")).get("version", "unknown")
    except Exception:
        pass


def resolve_absolute(base: Path, candidate: str) -> Path:
    path = Path(candidate)
    if path.is_absolute():
        return path.resolve()
    return (base / candidate).resolve()


def read_text(path: Path) -> str:
    if not path.exists():
        return ""
    return path.read_text(encoding="utf-8")


def file_timestamp(path: Path) -> str:
    if not path.exists():
        return ""
    return __import__("datetime").datetime.fromtimestamp(path.stat().st_mtime, tz=__import__("datetime").timezone.utc).isoformat()


def portable_path(root: Path, path: Path) -> str:
    try:
        return path.resolve().relative_to(root.resolve()).as_posix()
    except Exception:
        return path.resolve().as_posix()


def md_field_value(text: str, field_name: str) -> str:
    if not text:
        return ""
    match = re.search(rf"(?im)^-\s*{re.escape(field_name)}:\s*(.*)$", text)
    return match.group(1).strip() if match else ""


def md_section(text: str, heading: str) -> str:
    if not text:
        return ""
    match = re.search(rf"(?ims)^##\s+{re.escape(heading)}\s*\n(.*?)(?=^##\s+|\Z)", text)
    return match.group(1).strip() if match else ""


def meaningful_lines(text: str, limit: int = 0):
    lines = []
    for raw in text.splitlines():
        line = raw.strip()
        if not line or line.startswith("```") or line.startswith("|"):
            continue
        lines.append(line)
        if limit and len(lines) >= limit:
            break
    return lines


def bullets_from_section(text: str, heading: str, limit: int = 3):
    values = []
    for line in meaningful_lines(md_section(text, heading)):
        match = re.match(r"^-+\s*(.+)$", line)
        if match:
            value = match.group(1).strip()
            if value:
                values.append(value)
        if limit and len(values) >= limit:
            break
    return values


def first_line_from_section(text: str, heading: str) -> str:
    lines = meaningful_lines(md_section(text, heading), limit=1)
    return lines[0] if lines else ""


def run_git(path: Path, *args):
    try:
        result = subprocess.run(
            ["git", "-C", str(path), *args],
            capture_output=True,
            text=True,
            check=False,
        )
        return result.returncode, result.stdout.strip()
    except Exception:
        return 1, ""


def is_git_repo_root(path: Path) -> bool:
    code, top_level = run_git(path, "rev-parse", "--show-toplevel")
    if code == 0 and top_level:
        return Path(top_level).resolve() == path.resolve()
    return (path / ".git").exists()


def git_summary(path: Path):
    summary = {
        "is_repo": False,
        "branch": "",
        "working_tree": "not_repo",
        "dirty": False,
        "last_commit": "",
    }
    if not is_git_repo_root(path):
        return summary
    summary["is_repo"] = True
    code, branch = run_git(path, "branch", "--show-current")
    if code == 0 and branch:
        summary["branch"] = branch
    code, status = run_git(path, "status", "--short")
    if code == 0:
        if status:
            summary["working_tree"] = "dirty"
            summary["dirty"] = True
        else:
            summary["working_tree"] = "clean"
    else:
        summary["working_tree"] = "unknown"
    code, commit = run_git(path, "log", "-1", "--pretty=format:%h %s")
    if code == 0 and commit:
        summary["last_commit"] = commit
    return summary


def tasks_summary(tasks_path: Path):
    summary = {
        "total": 0,
        "pending": 0,
        "in_progress": 0,
        "completed": 0,
        "blocked": 0,
        "other": 0,
    }
    if not tasks_path.exists():
        return summary
    try:
        payload = json.loads(tasks_path.read_text(encoding="utf-8"))
    except Exception:
        summary["other"] = -1
        return summary
    tasks = payload.get("tasks", [])
    summary["total"] = len(tasks)
    for task in tasks:
        status = str(task.get("status", "")).strip().lower()
        if status == "pending":
            summary["pending"] += 1
        elif status in {"in_progress", "in-progress"}:
            summary["in_progress"] += 1
        elif status in {"completed", "done"}:
            summary["completed"] += 1
        elif status == "blocked":
            summary["blocked"] += 1
        else:
            summary["other"] += 1
    return summary


def read_item(path: str, reason: str):
    return {"path": path, "reason": reason}


def tracked_source_item(root: Path, path: Path, role: str):
    return {
        "path": portable_path(root, path),
        "role": role,
        "last_modified_at": file_timestamp(path),
    }


def latest_timestamp(tracked_sources):
    timestamps = sorted(item["last_modified_at"] for item in tracked_sources if item.get("last_modified_at"))
    return timestamps[-1] if timestamps else ""


def project_snapshot(project_path: Path, root_path: Path):
    project_root = project_path.resolve()
    project_name = project_root.name
    warnings = []
    read_order = []
    optional_reads = []
    tracked_sources = []

    agents = project_root / "AGENTS.md"
    workbook = project_root / "docs" / "00_AI_WORKBOOK.md"
    handoff = project_root / "HANDOFF.md"
    report = project_root / "WORK_REPORT.md"
    progress_doc = project_root / "docs" / "06_PROGRESS.md"
    tech_notes = project_root / "docs" / "08_TECH_NOTES.md"
    tasks = project_root / "tasks.json"
    progress_log = project_root / "progress.md"
    changelog = project_root / "docs" / "07_CHANGELOG.md"
    tech_design = project_root / "docs" / "03_TECH_DESIGN.md"
    api_spec = project_root / "docs" / "04_API_SPEC.md"
    data_model = project_root / "docs" / "05_DATA_MODEL.md"

    if not project_root.exists():
        warnings.append(f"Project path '{project_root}' does not exist.")

    docs_dir = project_root / "docs"
    if not docs_dir.exists():
        warnings.append(f"Project '{project_name}' is missing docs/ directory. Most project documentation will be unavailable.")

    for path, reason in (
        (agents, "project entrypoint"),
        (workbook, "project startup workflow"),
        (handoff, "current project state and next step"),
        (progress_doc, "human-readable project progress"),
        (tech_notes, "confirmed technical decisions and risks"),
        (tasks, "machine-readable task state"),
        (progress_log, "agent turn-by-turn handoff log"),
    ):
        if path.exists():
            read_order.append(read_item(portable_path(root_path, path), reason))

    for path, reason in (
        (report, "human-facing summary and verification history"),
        (changelog, "recent project change history"),
        (tech_design, "deeper technical design background"),
        (api_spec, "API contract details"),
        (data_model, "data model details"),
    ):
        if path.exists():
            optional_reads.append(read_item(portable_path(root_path, path), reason))

    for path, role in (
        (agents, "project_entrypoint"),
        (workbook, "project_workbook"),
        (handoff, "project_handoff"),
        (report, "project_work_report"),
        (progress_doc, "project_progress_doc"),
        (tech_notes, "project_tech_notes"),
        (tasks, "project_tasks_state"),
        (progress_log, "project_progress_log"),
    ):
        if path.exists():
            tracked_sources.append(tracked_source_item(root_path, path, role))

    if not agents.exists():
        warnings.append(f"Project '{project_name}' is missing AGENTS.md.")
    if not workbook.exists():
        warnings.append(f"Project '{project_name}' is missing docs/00_AI_WORKBOOK.md.")
    if not handoff.exists():
        warnings.append(f"Project '{project_name}' is missing HANDOFF.md.")

    handoff_text = read_text(handoff)
    current_phase = md_field_value(handoff_text, "Current phase")
    current_task = md_field_value(handoff_text, "Current task")
    last_verified = md_field_value(handoff_text, "Last verified")
    next_step = first_line_from_section(handoff_text, "Next Recommended Step")
    blockers = [
        item
        for item in bullets_from_section(handoff_text, "Blockers / Risks")
        if not item.lower().startswith("required human input:")
    ]

    if not current_phase:
        warnings.append(f"Project '{project_name}' handoff does not clearly state Current phase.")
    if not current_task:
        warnings.append(f"Project '{project_name}' handoff does not clearly state Current task.")

    tasks_state = tasks_summary(tasks)
    if tasks_state["other"] == -1:
        warnings.append(f"Project '{project_name}' tasks.json could not be parsed.")

    git = git_summary(project_root)
    if not git["is_repo"]:
        warnings.append(f"Project '{project_name}' is not a Git repository.")
    if git["dirty"]:
        warnings.append(f"Project '{project_name}' has uncommitted changes.")

    return {
        "name": project_name,
        "root_path": str(project_root),
        "display_path": portable_path(root_path, project_root),
        "current_phase": current_phase,
        "current_task": current_task,
        "last_verified": last_verified,
        "next_step": next_step,
        "blockers": blockers,
        "git": git,
        "tasks": tasks_state,
        "read_order": read_order,
        "optional_reads": optional_reads,
        "tracked_sources": tracked_sources,
        "latest_source_update_at": latest_timestamp(tracked_sources),
        "warnings": warnings,
    }


def build_brief(manifest):
    lines = [
        "# Takeover Brief",
        "",
        f"- Generated at: {manifest['generated_at']}",
        f"- Generator version: {manifest['generator_version']}",
        f"- Scope: {manifest['scope']}",
        f"- Focus: {manifest['focus']['type']} {manifest['focus']['name']}",
        f"- Root path: {manifest['root_path']}",
        "",
        "## Current State",
        "",
    ]
    for key, value in manifest["summary"].items():
        value = str(value).strip()
        if value:
            label = key.replace("_", " ").title()
            lines.append(f"- {label}: {value}")
    freshness = manifest.get("freshness")
    if freshness:
        lines.extend([
            "",
            "## Freshness",
            "",
            f"- Latest source update at generation: {freshness.get('latest_source_update_at', '')}",
            f"- Soft review warning after: {freshness.get('warning_if_older_than_hours', '')} hours",
        ])
        lines.extend(f"- Stale if: {rule}" for rule in freshness.get("stale_if", []))
    git_tracking = manifest.get("git_tracking")
    if git_tracking:
        lines.extend([
            "",
            "## Git Tracking",
            "",
            f"- Default mode: {git_tracking.get('default_mode', '')}",
        ])
        lines.extend(
            f"- Recommended .gitignore entry: `{entry}`"
            for entry in git_tracking.get("recommended_gitignore_entries", [])
        )
        lines.extend(f"- Track only when: {rule}" for rule in git_tracking.get("track_when", []))
        if git_tracking.get("commit_rule_if_tracked"):
            lines.append(f"- If tracked: {git_tracking['commit_rule_if_tracked']}")
    lines.extend(["", "## Minimal Read Order", ""])
    for index, item in enumerate(manifest["read_order"], start=1):
        lines.append(f"{index}. `{item['path']}` - {item['reason']}")
    if manifest["optional_reads"]:
        lines.extend(["", "## Optional Deep Reads", ""])
        for item in manifest["optional_reads"]:
            lines.append(f"- `{item['path']}` - {item['reason']}")
    lines.extend(["", "## Known Risks", ""])
    if manifest.get("known_risks"):
        lines.extend(f"- {risk}" for risk in manifest["known_risks"])
    else:
        lines.append("- No project-reported risks.")
    if manifest["warnings"]:
        lines.extend(["", "## Generated Warnings", ""])
        lines.extend(f"- {warning}" for warning in manifest["warnings"])
    lines.extend([
        "",
        "## Safe Next Step",
        "",
        f"- {manifest['next_step']}",
        "",
        "## Notes",
        "",
        "- This pack is generated. Source of truth remains the original files and Git.",
    ])
    return "\n".join(lines) + "\n"


target_root = Path(target_arg).resolve()
if not target_root.exists():
    raise SystemExit(f"Target path does not exist: {target_arg}")

workspace_config = target_root / "workspace.config.json"
scope = "workspace" if workspace_config.exists() else "project"

if scope == "project":
    project = project_snapshot(target_root, target_root)
    next_step = project["next_step"] or "Read AGENTS.md, docs/00_AI_WORKBOOK.md, and HANDOFF.md, then confirm git status before coding."
    generation_time = __import__("datetime").datetime.now().astimezone().isoformat()
    manifest = {
        "schema_version": 1,
        "generated_at": generation_time,
        "generator_version": generator_version,
        "scope": "project",
        "focus": {
            "type": "project",
            "name": project["name"],
            "path": project["display_path"],
        },
        "root_path": target_root.as_posix(),
        "summary": {
            "current_phase": project["current_phase"],
            "current_task": project["current_task"],
            "git_branch": project["git"]["branch"],
            "last_commit": project["git"]["last_commit"],
            "working_tree": project["git"]["working_tree"],
            "last_verified": project["last_verified"],
            "task_counts": f"total={project['tasks']['total']}, pending={project['tasks']['pending']}, in_progress={project['tasks']['in_progress']}, completed={project['tasks']['completed']}, blocked={project['tasks']['blocked']}",
        },
        "read_order": project["read_order"],
        "optional_reads": project["optional_reads"],
        "known_risks": list(dict.fromkeys(project["blockers"])),
        "warnings": list(dict.fromkeys(project["warnings"])),
        "next_step": next_step,
        "freshness": {
            "generated_at": generation_time,
            "latest_source_update_at": project["latest_source_update_at"],
            "tracked_sources": project["tracked_sources"],
            "git_snapshots": [
                {
                    "name": project["name"],
                    "path": project["display_path"],
                    "branch": project["git"]["branch"],
                    "last_commit": project["git"]["last_commit"],
                    "working_tree": project["git"]["working_tree"],
                }
            ],
            "stale_if": [
                "Any listed source-of-truth file changes after generation.",
                "The focused Git branch, HEAD commit, or working tree state changes after generation.",
            ],
            "warning_if_older_than_hours": 168,
        },
        "git_tracking": {
            "default_mode": "ignore",
            "recommended_gitignore_entries": ["takeover-pack/"],
            "track_when": [
                "A committed handoff artifact is explicitly required for cross-machine or remote review workflows.",
                "Downstream automation or another IDE must read the generated pack directly from Git.",
            ],
            "commit_rule_if_tracked": "Refresh at explicit handoff boundaries and commit it together with updated source-of-truth files.",
        },
        "source_of_truth": [
            "AGENTS.md",
            "docs/00_AI_WORKBOOK.md",
            "HANDOFF.md",
            "WORK_REPORT.md",
            "docs/06_PROGRESS.md",
            "docs/08_TECH_NOTES.md",
            "tasks.json",
            "progress.md",
            "git",
        ],
    }
else:
    config = json.loads(workspace_config.read_text(encoding="utf-8"))
    workspace_name = str(config.get("workspace_name", "")).strip() or target_root.name
    repos = config.get("repos", []) or []
    systems = sorted({str(repo.get("system", "")).strip() for repo in repos if str(repo.get("system", "")).strip()})
    focus_type = "workspace"
    focus_name = workspace_name
    focus_path = "."
    focused_repos = []
    warnings = []
    tracked_sources = []
    git_snapshots = []

    if focus_repo:
        selected = None
        for repo in repos:
            repo_name = str(repo.get("name", "")).strip()
            repo_path = str(repo.get("path", "")).strip()
            repo_leaf = resolve_absolute(target_root, repo_path).name if repo_path else ""
            if focus_repo in {repo_name, repo_path, repo_leaf}:
                selected = repo
                break
        if selected is None:
            raise SystemExit(f"Focus repo '{focus_repo}' was not found in workspace.config.json.")
        focus_type = "repo"
        focus_name = str(selected.get("name", "")).strip()
        focus_path = str(selected.get("path", "")).strip()
        focused_repos = [selected]
    elif focus_system:
        matching = [repo for repo in repos if str(repo.get("system", "")).strip() == focus_system]
        if not matching:
            raise SystemExit(f"Focus system '{focus_system}' was not found in workspace.config.json.")
        focus_type = "system"
        focus_name = focus_system
        focus_path = f"docs/systems/{focus_name}.md"
        focused_repos = matching
    elif str(config.get("workspace_mode", "")).strip() == "single_project" and len(repos) == 1:
        focus_type = "repo"
        focus_name = str(repos[0].get("name", "")).strip()
        focus_path = str(repos[0].get("path", "")).strip()
        focused_repos = [repos[0]]
    elif str(config.get("workspace_mode", "")).strip() == "multi_project_systems" and len(systems) == 1:
        focus_type = "system"
        focus_name = systems[0]
        focus_path = f"docs/systems/{focus_name}.md"
        focused_repos = [repo for repo in repos if str(repo.get("system", "")).strip() == focus_name]

    read_order = []
    optional_reads = []
    known_risks = []
    workspace_agents = target_root / "AGENTS.md"
    project_map = target_root / "docs" / "WORKSPACE_PROJECT_MAP.md"
    if workspace_agents.exists():
        read_order.append(read_item("AGENTS.md", "workspace entrypoint"))
        tracked_sources.append(tracked_source_item(target_root, workspace_agents, "workspace_entrypoint"))
    read_order.append(read_item("workspace.config.json", "machine-readable workspace mode, repo map, and git profiles"))
    tracked_sources.append(tracked_source_item(target_root, workspace_config, "workspace_config"))
    if project_map.exists():
        read_order.append(read_item("docs/WORKSPACE_PROJECT_MAP.md", "human-readable workspace routing map"))
        tracked_sources.append(tracked_source_item(target_root, project_map, "workspace_project_map"))
    if focus_type == "system":
        system_doc = target_root / "docs" / "systems" / f"{focus_name}.md"
        if system_doc.exists():
            read_order.append(read_item(portable_path(target_root, system_doc), "cross-repo system contract and integration order"))
            tracked_sources.append(tracked_source_item(target_root, system_doc, "workspace_system_doc"))
        else:
            warnings.append(f"System '{focus_name}' is missing docs/systems/{focus_name}.md.")

    snapshots = []
    for repo in focused_repos:
        repo_path = resolve_absolute(target_root, str(repo.get("path", "")).strip())
        snapshot = project_snapshot(repo_path, target_root)
        snapshots.append(snapshot)
        read_order.extend(snapshot["read_order"])
        optional_reads.extend(snapshot["optional_reads"])
        tracked_sources.extend(snapshot["tracked_sources"])
        known_risks.extend(snapshot["blockers"])
        warnings.extend(snapshot["warnings"])
        git_snapshots.append(
            {
                "name": snapshot["name"],
                "path": snapshot["display_path"],
                "branch": snapshot["git"]["branch"],
                "last_commit": snapshot["git"]["last_commit"],
                "working_tree": snapshot["git"]["working_tree"],
            }
        )
        if "takeover_enabled" in repo and not bool(repo.get("takeover_enabled")):
            warnings.append(f"Repo '{snapshot['name']}' is listed in workspace.config.json but takeover_enabled is false.")

    if focus_type == "workspace":
        warnings.append("No focused repo or system was selected; the pack stops at workspace routing.")
    if not repos:
        warnings.append("workspace.config.json has no repo entries.")

    takeover_enabled_count = sum(1 for repo in repos if bool(repo.get("takeover_enabled", False)))
    focused_phase = snapshots[0]["current_phase"] if snapshots else ""
    focused_task = snapshots[0]["current_task"] if snapshots else ""
    focused_branch = snapshots[0]["git"]["branch"] if snapshots else ""
    focused_last_commit = snapshots[0]["git"]["last_commit"] if snapshots else ""
    focused_working_tree = snapshots[0]["git"]["working_tree"] if snapshots else ""

    if focus_type == "repo":
        next_step = f"Enter `{focus_path}`, read the first project files in the manifest, then confirm git status before coding."
    elif focus_type == "system":
        next_step = f"Read `{focus_path}`, then restore context repo by repo using the listed project entry files."
    else:
        next_step = "Pick a target repo or system, regenerate the pack with --focus-repo or --focus-system if needed, then follow the listed read order."

    unique_optional = []
    seen_optional = set()
    for item in optional_reads:
        key = (item["path"], item["reason"])
        if key not in seen_optional:
            seen_optional.add(key)
            unique_optional.append(item)

    unique_sources = []
    seen_sources = set()
    for item in tracked_sources:
        key = (item["path"], item["role"], item["last_modified_at"])
        if key not in seen_sources:
            seen_sources.add(key)
            unique_sources.append(item)

    generation_time = __import__("datetime").datetime.now().astimezone().isoformat()
    manifest = {
        "schema_version": 1,
        "generated_at": generation_time,
        "generator_version": generator_version,
        "scope": "workspace",
        "focus": {
            "type": focus_type,
            "name": focus_name,
            "path": focus_path,
        },
        "root_path": target_root.as_posix(),
        "summary": {
            "workspace_mode": str(config.get("workspace_mode", "")).strip(),
            "tracked_repos": len(repos),
            "tracked_systems": len(systems),
            "takeover_enabled_repos": takeover_enabled_count,
            "focused_phase": focused_phase,
            "focused_task": focused_task,
            "focused_branch": focused_branch,
            "focused_last_commit": focused_last_commit,
            "focused_working_tree": focused_working_tree,
        },
        "read_order": read_order,
        "optional_reads": unique_optional,
        "known_risks": list(dict.fromkeys(known_risks)),
        "warnings": list(dict.fromkeys(warnings)),
        "next_step": next_step,
        "freshness": {
            "generated_at": generation_time,
            "latest_source_update_at": latest_timestamp(unique_sources),
            "tracked_sources": unique_sources,
            "git_snapshots": git_snapshots,
            "stale_if": [
                "Any listed source-of-truth file changes after generation.",
                "Any focused repo Git branch, HEAD commit, or working tree state changes after generation.",
            ],
            "warning_if_older_than_hours": 168,
        },
        "git_tracking": {
            "default_mode": "ignore",
            "recommended_gitignore_entries": ["takeover-pack/"],
            "track_when": [
                "A committed handoff artifact is explicitly required for cross-machine or remote review workflows.",
                "Downstream automation or another IDE must read the generated pack directly from Git.",
            ],
            "commit_rule_if_tracked": "Refresh at explicit handoff boundaries and commit it together with updated source-of-truth files.",
        },
        "source_of_truth": [
            "workspace.config.json",
            "docs/WORKSPACE_PROJECT_MAP.md",
            "docs/systems/*.md",
            "project AGENTS.md",
            "project HANDOFF.md",
            "project WORK_REPORT.md",
            "project docs/06_PROGRESS.md",
            "project docs/08_TECH_NOTES.md",
            "tasks.json",
            "progress.md",
            "git",
        ],
    }

brief_text = build_brief(manifest)
output_root = resolve_absolute(target_root, output_dir)
brief_path = output_root / "TAKEOVER_BRIEF.md"
manifest_output = output_root / "TAKEOVER_MANIFEST.json"

if dry_run:
    print(f"[dry-run] Would create directory {output_root}")
    print(f"[dry-run] Would write {brief_path}")
    print(f"[dry-run] Would write {manifest_output}")
    print("")
    print("[dry-run] Generated takeover summary")
    print(brief_text, end="")
    raise SystemExit(0)

output_root.mkdir(parents=True, exist_ok=True)
brief_path.write_text(brief_text, encoding="utf-8")
manifest_output.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

print(f"Generated takeover pack at {output_root}")
print(f"- {brief_path}")
print(f"- {manifest_output}")
PY
