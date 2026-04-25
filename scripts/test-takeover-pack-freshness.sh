#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  test-takeover-pack-freshness.sh --target-path PATH [--pack-dir DIR] [--fail-on-warning] [--json]

Aliases:
  -TargetPath PATH
  -PackDir DIR
  -FailOnWarning
  -Json

Notes:
  - This script requires python3.
EOF
}

target_path=""
pack_dir="takeover-pack"
fail_on_warning=0
json_output=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-path|-TargetPath) target_path="${2:-}"; shift 2 ;;
    --pack-dir|-PackDir) pack_dir="${2:-}"; shift 2 ;;
    --fail-on-warning|-FailOnWarning) fail_on_warning=1; shift ;;
    --json|-Json) json_output=1; shift ;;
    --help|-h) show_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; show_usage >&2; exit 2 ;;
  esac
done

if [[ -z "$target_path" ]]; then
  echo "Missing required --target-path PATH" >&2
  show_usage >&2
  exit 2
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required for test-takeover-pack-freshness.sh" >&2
  exit 1
fi

python3 - "$target_path" "$pack_dir" "$fail_on_warning" "$json_output" <<'PY'
import json
import os
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path


target_arg = sys.argv[1]
pack_dir = sys.argv[2]
fail_on_warning = sys.argv[3] == "1"
json_output = sys.argv[4] == "1"

results = []


def add_result(level, area, item, message, path="", recommendation=""):
    results.append(
        {
            "level": level,
            "area": area,
            "item": item,
            "message": message,
            "path": path,
            "recommendation": recommendation,
        }
    )


def finish(target_root: str):
    pass_count = sum(1 for item in results if item["level"] == "pass")
    warning_count = sum(1 for item in results if item["level"] == "warning")
    error_count = sum(1 for item in results if item["level"] == "error")
    if error_count:
        status = "stale"
    elif warning_count:
        status = "fresh_with_warnings"
    else:
        status = "fresh"
    payload = {
        "target": target_root,
        "status": status,
        "summary": {
            "pass": pass_count,
            "warning": warning_count,
            "error": error_count,
        },
        "results": results,
    }
    if json_output:
        print(json.dumps(payload, ensure_ascii=False, indent=2))
    else:
        print("Takeover pack freshness check")
        print(f"Target: {target_root}")
        print(f"Status: {status}")
        print(f"Summary: {pass_count} pass, {warning_count} warning, {error_count} error")
        print("")
        for item in results:
            print(f"[{item['level'].upper()}] {item['area']} - {item['item']}: {item['message']}")
            if item["path"]:
                print(f"  Path: {item['path']}")
            if item["recommendation"]:
                print(f"  Next: {item['recommendation']}")
    if error_count:
        raise SystemExit(1)
    if fail_on_warning and warning_count:
        raise SystemExit(1)
    raise SystemExit(0)


def resolve_absolute(base: Path, candidate: str) -> Path:
    path = Path(candidate)
    if path.is_absolute():
        return path.resolve()
    return (base / candidate).resolve()


def file_timestamp(path: Path) -> str:
    return datetime.fromtimestamp(path.stat().st_mtime, tz=timezone.utc).isoformat()


def git_summary(path: Path):
    try:
        top_level = subprocess.run(
            ["git", "-C", str(path), "rev-parse", "--show-toplevel"],
            capture_output=True,
            text=True,
            check=False,
        )
    except Exception:
        return {"is_repo": False, "branch": "", "working_tree": "not_repo", "last_commit": ""}
    if top_level.returncode != 0 or not top_level.stdout.strip():
        return {"is_repo": False, "branch": "", "working_tree": "not_repo", "last_commit": ""}
    if Path(top_level.stdout.strip()).resolve() != path.resolve():
        return {"is_repo": False, "branch": "", "working_tree": "not_repo", "last_commit": ""}
    branch = subprocess.run(
        ["git", "-C", str(path), "branch", "--show-current"],
        capture_output=True,
        text=True,
        check=False,
    ).stdout.strip()
    status_run = subprocess.run(
        ["git", "-C", str(path), "status", "--short"],
        capture_output=True,
        text=True,
        check=False,
    )
    if status_run.returncode == 0:
        working_tree = "dirty" if status_run.stdout.strip() else "clean"
    else:
        working_tree = "unknown"
    commit = subprocess.run(
        ["git", "-C", str(path), "log", "-1", "--pretty=format:%h %s"],
        capture_output=True,
        text=True,
        check=False,
    ).stdout.strip()
    return {
        "is_repo": True,
        "branch": branch,
        "working_tree": working_tree,
        "last_commit": commit,
    }


target_root = Path(target_arg).resolve()
if not target_root.exists():
    add_result("error", "target", "path", "Target path does not exist.", str(target_root), "Pass the correct --target-path.")
    finish(str(target_root))

pack_root = resolve_absolute(target_root, pack_dir)
brief_path = pack_root / "TAKEOVER_BRIEF.md"
manifest_path = pack_root / "TAKEOVER_MANIFEST.json"

if not pack_root.exists():
    add_result("error", "pack", "directory", "takeover-pack directory is missing.", str(pack_root), "Run refresh-takeover-pack before relying on takeover-pack freshness.")
    finish(str(target_root))

if brief_path.exists():
    add_result("pass", "pack", "brief", "TAKEOVER_BRIEF.md exists.", str(brief_path))
else:
    add_result("error", "pack", "brief", "TAKEOVER_BRIEF.md is missing.", str(brief_path), "Regenerate the takeover pack.")

if not manifest_path.exists():
    add_result("error", "pack", "manifest", "TAKEOVER_MANIFEST.json is missing.", str(manifest_path), "Regenerate the takeover pack.")
    finish(str(target_root))

try:
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    add_result("pass", "pack", "manifest-json", "TAKEOVER_MANIFEST.json is valid JSON.", str(manifest_path))
except Exception as exc:
    add_result("error", "pack", "manifest-json", f"TAKEOVER_MANIFEST.json is invalid JSON: {exc}", str(manifest_path), "Regenerate the takeover pack.")
    finish(str(target_root))

freshness = manifest.get("freshness")
if not isinstance(freshness, dict):
    add_result("error", "freshness", "metadata", "Manifest does not contain freshness metadata.", str(manifest_path), "Regenerate the takeover pack with a package version that supports freshness metadata.")
    finish(str(target_root))

tracked_sources = freshness.get("tracked_sources") or []
if tracked_sources:
    add_result("pass", "freshness", "tracked-sources", f"Manifest tracks {len(tracked_sources)} source file(s).", str(manifest_path))
else:
    add_result("warning", "freshness", "tracked-sources", "Manifest tracks no source files, so freshness can only be judged by Git snapshot and age.", str(manifest_path), "Regenerate after source-of-truth files exist.")

for tracked_source in tracked_sources:
    source_path = resolve_absolute(target_root, str(tracked_source.get("path", "")))
    stored_timestamp = str(tracked_source.get("last_modified_at", "")).strip()
    label = str(tracked_source.get("role") or tracked_source.get("path") or "source")
    if not source_path.exists():
        add_result("error", "freshness", f"source:{label}", "Tracked source file is missing.", str(source_path), "Regenerate the takeover pack after restoring or replacing the missing source file.")
        continue
    current_timestamp = file_timestamp(source_path)
    if stored_timestamp and current_timestamp == stored_timestamp:
        add_result("pass", "freshness", f"source:{label}", "Tracked source file matches the stored timestamp.", str(source_path))
    elif stored_timestamp and current_timestamp > stored_timestamp:
        add_result("error", "freshness", f"source:{label}", "Tracked source file changed after the pack was generated.", str(source_path), "Run refresh-takeover-pack to rebuild the pack from current source-of-truth files.")
    else:
        add_result("warning", "freshness", f"source:{label}", "Tracked source file timestamp could not be compared cleanly.", str(source_path), "Regenerate the takeover pack to refresh stored source metadata.")

git_snapshots = freshness.get("git_snapshots") or []
if not git_snapshots:
    add_result("warning", "freshness", "git-snapshots", "Manifest contains no Git snapshots.", str(manifest_path), "Regenerate the takeover pack from a Git-aware target.")

for git_snapshot in git_snapshots:
    snapshot_path_value = str(git_snapshot.get("path", "")).strip()
    snapshot_path = resolve_absolute(target_root, snapshot_path_value)
    snapshot_name = str(git_snapshot.get("name", "")).strip() or snapshot_path_value or "repo"
    if not snapshot_path.exists():
        add_result("error", "git", snapshot_name, "Tracked Git path no longer exists.", str(snapshot_path), "Restore the repo path or regenerate the takeover pack.")
        continue
    current_git = git_summary(snapshot_path)
    if not current_git["is_repo"]:
        add_result("error", "git", snapshot_name, "Tracked path is no longer a Git repository root.", str(snapshot_path), "Restore Git state or regenerate the takeover pack.")
        continue
    stored_branch = str(git_snapshot.get("branch", "")).strip()
    stored_commit = str(git_snapshot.get("last_commit", "")).strip()
    stored_tree = str(git_snapshot.get("working_tree", "")).strip()
    if (
        stored_branch == current_git["branch"]
        and stored_commit == current_git["last_commit"]
        and stored_tree == current_git["working_tree"]
    ):
        add_result("pass", "git", snapshot_name, "Git branch, last commit, and working tree match the stored snapshot.", str(snapshot_path))
    else:
        add_result("error", "git", snapshot_name, "Git snapshot changed after pack generation.", str(snapshot_path), "Run refresh-takeover-pack after Git state and handoff files are stable.")

generated_at = str(manifest.get("generated_at", "")).strip()
warning_hours = int(freshness.get("warning_if_older_than_hours") or 0)
if generated_at:
    try:
        generated_at_dt = datetime.fromisoformat(generated_at.replace("Z", "+00:00"))
        add_result("pass", "freshness", "generated-at", "Manifest generation timestamp is valid.", str(manifest_path))
        if warning_hours > 0:
            age_hours = int((datetime.now(timezone.utc) - generated_at_dt.astimezone(timezone.utc)).total_seconds() // 3600)
            if age_hours > warning_hours:
                add_result("warning", "freshness", "age", f"Pack is {age_hours} hour(s) old, above the soft warning threshold of {warning_hours}.", str(manifest_path), "Review whether a fresh handoff snapshot is needed.")
            else:
                add_result("pass", "freshness", "age", f"Pack age ({age_hours} hour(s)) is within the soft warning threshold.", str(manifest_path))
    except Exception:
        add_result("warning", "freshness", "generated-at", "Manifest generation timestamp could not be parsed.", str(manifest_path), "Regenerate the takeover pack to refresh timestamp metadata.")
else:
    add_result("warning", "freshness", "generated-at", "Manifest does not expose generated_at.", str(manifest_path), "Regenerate the takeover pack.")

finish(str(target_root))
PY
