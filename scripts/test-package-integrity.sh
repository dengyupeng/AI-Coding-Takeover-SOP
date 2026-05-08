#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  test-package-integrity.sh [--package-path PATH] [--fail-on-warning] [--json]

Aliases:
  -PackagePath PATH
  -FailOnWarning
  -Json
EOF
}

package_path=""
fail_on_warning=0
json_output=0
declare -a records=()
pass_count=0
warning_count=0
error_count=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package-path|-PackagePath) package_path="${2:-}"; shift 2 ;;
    --fail-on-warning|-FailOnWarning) fail_on_warning=1; shift ;;
    --json|-Json) json_output=1; shift ;;
    --help|-h) show_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; show_usage >&2; exit 2 ;;
  esac
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[[ -z "$package_path" ]] && package_path="$(cd "$script_dir/.." && pwd)"

json_escape() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//\"/\\\"}"
  value="${value//$'\n'/\\n}"
  printf '%s' "$value"
}

add_result() {
  local level="$1" area="$2" item="$3" message="$4" path="${5:-}" recommendation="${6:-}"
  records+=("$level|$area|$item|$message|$path|$recommendation")
  case "$level" in
    pass) pass_count=$((pass_count + 1)) ;;
    warning) warning_count=$((warning_count + 1)) ;;
    error) error_count=$((error_count + 1)) ;;
  esac
}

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

package_root="$(abs_path "$package_path")"
required_dirs=()
required_files=()
manifest_version=""

if [[ ! -d "$package_root" ]]; then
  add_result "error" "package" "path" "Package path does not exist." "$package_root" "Pass the correct --package-path."
else
  add_result "pass" "package" "path" "Package path exists." "$package_root"

  if [[ -f "$package_root/PACKAGE_MANIFEST.json" ]]; then
    if command -v python3 >/dev/null 2>&1; then
      if python3 -m json.tool "$package_root/PACKAGE_MANIFEST.json" >/dev/null 2>&1; then
        add_result "pass" "manifest" "json" "PACKAGE_MANIFEST.json is valid JSON." "PACKAGE_MANIFEST.json"
        while IFS= read -r line; do
          case "$line" in
            VERSION:*) manifest_version="${line#VERSION:}" ;;
            DIR:*) required_dirs+=("${line#DIR:}") ;;
            FILE:*) required_files+=("${line#FILE:}") ;;
          esac
        done < <(python3 - "$package_root/PACKAGE_MANIFEST.json" <<'PY'
import json
import pathlib
import sys

manifest = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
print(f"VERSION:{manifest.get('version', '')}")
for item in manifest.get("required_directories", []):
    print(f"DIR:{item}")
for item in manifest.get("required_files", []):
    print(f"FILE:{item}")
PY
)
      else
        add_result "error" "manifest" "json" "PACKAGE_MANIFEST.json is invalid JSON." "PACKAGE_MANIFEST.json" "Fix manifest JSON syntax."
      fi
    else
      add_result "warning" "manifest" "json" "python3 is unavailable; skipped manifest JSON validation and dynamic manifest loading." "PACKAGE_MANIFEST.json" "Validate JSON with another tool."
    fi
  else
    add_result "error" "manifest" "exists" "PACKAGE_MANIFEST.json is missing." "PACKAGE_MANIFEST.json" "Restore the manifest from the latest package version."
  fi

  if [[ ${#required_dirs[@]} -eq 0 ]]; then
    required_dirs=(
      specification templates templates/docs templates/workspace templates/workspace/docs scripts skills skills/_template
      skills/autonomous-coding-loop skills/command-allowlist-safety
      skills/browser-runtime-verification skills/debugging-error-recovery
      skills/documentation-and-decision-records skills/frontend-ui-quality
      skills/git-versioning-discipline skills/security-hardening
    )
  fi

  if [[ ${#required_files[@]} -eq 0 ]]; then
    required_files=(
      README.md README.zh-CN.md QUICK_REFERENCE.zh-CN.md INTRO.zh-CN.md USAGE.md USAGE.zh-CN.md PLAYBOOK.zh-CN.md FILES.zh-CN.md EVOLUTION_HISTORY.zh-CN.md EVOLUTION_BACKLOG.zh-CN.md
      SOP_AGENTS.md SOP_AGENTS.zh-CN.md EVOLUTION.md EVOLUTION.zh-CN.md PROMPTS.md PROMPTS.zh-CN.md
      VERSION.md VERSION.zh-CN.md CHANGELOG.md CHANGELOG.zh-CN.md PACKAGE_MANIFEST.json PACKAGE_HASHES.json
      specification/PERMISSIONS_AND_SAFETY.md specification/TASKS_TEMPLATE.json specification/ENGINEERING_RULES.md
      specification/COMMAND_ALLOWLIST_TEMPLATE.md specification/WORKSPACE_CONFIG.md specification/WORKSPACE_INITIALIZATION.md specification/CONTEXT_RETRIEVAL.md specification/TAKEOVER_PACK.md specification/HANDOFF_PATTERNS.md specification/SUBAGENT_TEMPLATE.md
      templates/AGENTS.md templates/WORKSPACE_AGENTS.md templates/HANDOFF.md templates/WORK_REPORT.md templates/tasks.json templates/docs/00_AI_WORKBOOK.md templates/workspace/docs/WORKSPACE_PROJECT_MAP.md
      scripts/init-agent-project.ps1 scripts/init-agent-workspace.ps1 scripts/test-workspace-readiness.ps1 scripts/generate-takeover-pack.ps1 scripts/refresh-takeover-pack.ps1 scripts/test-takeover-pack-freshness.ps1 scripts/test-takeover-readiness.ps1 scripts/test-package-integrity.ps1
      scripts/update-package-hashes.ps1
      scripts/init-agent-project.sh scripts/init-agent-workspace.sh scripts/test-workspace-readiness.sh scripts/generate-takeover-pack.sh scripts/refresh-takeover-pack.sh scripts/test-takeover-pack-freshness.sh scripts/test-takeover-readiness.sh scripts/test-package-integrity.sh
      scripts/update-package-hashes.sh
      skills/README.md skills/_template/SKILL.md
      skills/autonomous-coding-loop/SKILL.md skills/command-allowlist-safety/SKILL.md
      skills/browser-runtime-verification/SKILL.md skills/debugging-error-recovery/SKILL.md
      skills/documentation-and-decision-records/SKILL.md skills/frontend-ui-quality/SKILL.md
      skills/git-versioning-discipline/SKILL.md skills/security-hardening/SKILL.md
    )
    if [[ -z "$manifest_version" ]]; then
      add_result "warning" "version" "manifest-sync" "Manifest version could not be loaded dynamically." "PACKAGE_MANIFEST.json" "Run integrity checks in an environment with python3."
    fi
  else
    add_result "pass" "version" "manifest" "Manifest version is $manifest_version." "PACKAGE_MANIFEST.json"
  fi

  for dir in "${required_dirs[@]}"; do
    [[ -d "$package_root/$dir" ]] && add_result "pass" "directories" "$dir" "Required directory exists." "$dir" || add_result "error" "directories" "$dir" "Required directory is missing." "$dir" "Restore this directory before distributing the package."
  done

  for file in "${required_files[@]}"; do
    [[ -f "$package_root/$file" ]] && add_result "pass" "files" "$file" "Required file exists." "$file" || add_result "error" "files" "$file" "Required file is missing." "$file" "Restore this file before distributing the package."
  done

  if [[ -n "$manifest_version" ]]; then
    grep -q "$manifest_version" "$package_root/VERSION.md" 2>/dev/null && add_result "pass" "version" "VERSION.md" "VERSION.md contains $manifest_version." "VERSION.md" || add_result "error" "version" "VERSION.md" "VERSION.md does not contain $manifest_version." "VERSION.md" "Keep VERSION.md and PACKAGE_MANIFEST.json in sync."
    grep -q "$manifest_version" "$package_root/VERSION.zh-CN.md" 2>/dev/null && add_result "pass" "version" "VERSION.zh-CN.md" "VERSION.zh-CN.md contains $manifest_version." "VERSION.zh-CN.md" || add_result "error" "version" "VERSION.zh-CN.md" "VERSION.zh-CN.md does not contain $manifest_version." "VERSION.zh-CN.md" "Keep VERSION.zh-CN.md and PACKAGE_MANIFEST.json in sync."
  fi

  for file in PACKAGE_HASHES.json templates/tasks.json specification/TASKS_TEMPLATE.json; do
    if [[ -f "$package_root/$file" ]]; then
      if command -v python3 >/dev/null 2>&1; then
        python3 -m json.tool "$package_root/$file" >/dev/null 2>&1 && add_result "pass" "json" "$file" "JSON parses successfully." "$file" || add_result "error" "json" "$file" "JSON parse failed." "$file" "Fix JSON syntax."
      else
        add_result "warning" "json" "$file" "python3 is unavailable; skipped JSON validation." "$file" "Validate JSON with another tool."
      fi
    fi
  done

  if [[ -f "$package_root/PACKAGE_HASHES.json" ]]; then
    if command -v python3 >/dev/null 2>&1; then
      if python3 - "$package_root" <<'PY'
import hashlib
import json
import pathlib
import sys

root = pathlib.Path(sys.argv[1]).resolve()
manifest = json.loads((root / "PACKAGE_MANIFEST.json").read_text(encoding="utf-8"))
hashes = json.loads((root / "PACKAGE_HASHES.json").read_text(encoding="utf-8"))
errors = []

if hashes.get("algorithm") != "SHA256":
    errors.append("PACKAGE_HASHES.json algorithm must be SHA256")
if hashes.get("version") != manifest.get("version"):
    errors.append("PACKAGE_HASHES.json version does not match PACKAGE_MANIFEST.json")

excluded = set(hashes.get("excluded_files", []))
entries = hashes.get("files", {})

for rel in manifest.get("required_files", []):
    if rel in excluded:
        continue
    if rel not in entries:
        errors.append(f"missing hash entry: {rel}")

for rel, expected in entries.items():
    path = root / rel
    if not path.exists():
        errors.append(f"hashed file missing: {rel}")
        continue
    actual = hashlib.sha256(path.read_bytes()).hexdigest()
    if actual.lower() != str(expected).lower():
        errors.append(f"hash mismatch: {rel}")

if errors:
    for error in errors:
        print(error)
    raise SystemExit(1)
PY
      then
        add_result "pass" "hashes" "sha256" "PACKAGE_HASHES.json matches current package files." "PACKAGE_HASHES.json"
      else
        add_result "error" "hashes" "sha256" "PACKAGE_HASHES.json does not match current package files." "PACKAGE_HASHES.json" "Review changes. If intentional, run update-package-hashes.sh."
      fi
    else
      add_result "warning" "hashes" "sha256" "python3 is unavailable; skipped SHA256 hash validation." "PACKAGE_HASHES.json" "Run hash validation in an environment with python3."
    fi
  fi

  for script in scripts/init-agent-project.sh scripts/init-agent-workspace.sh scripts/test-workspace-readiness.sh scripts/generate-takeover-pack.sh scripts/refresh-takeover-pack.sh scripts/test-takeover-pack-freshness.sh scripts/test-takeover-readiness.sh scripts/test-package-integrity.sh scripts/update-package-hashes.sh scripts/bump-version.sh scripts/test-bilingual-sync.sh scripts/test-link-validity.sh scripts/test-integration.sh; do
    [[ -f "$package_root/$script" ]] && { bash -n "$package_root/$script" && add_result "pass" "bash" "$script" "Bash script parses successfully." "$script" || add_result "error" "bash" "$script" "Bash syntax check failed." "$script" "Run bash -n and fix syntax."; }
  done

  [[ -f "$package_root/specification/SECURITY_BOUNDS.md" ]] && add_result "warning" "safety" "duplicate-security-bounds" "SECURITY_BOUNDS.md exists and may duplicate PERMISSIONS_AND_SAFETY.md." "specification/SECURITY_BOUNDS.md" "Keep PERMISSIONS_AND_SAFETY.md as the single authority." || add_result "pass" "safety" "single-authority" "No duplicate SECURITY_BOUNDS.md file found." "specification/PERMISSIONS_AND_SAFETY.md"
fi

if [[ "$error_count" -gt 0 ]]; then status="invalid"; elif [[ "$warning_count" -gt 0 ]]; then status="valid_with_warnings"; else status="valid"; fi

if [[ "$json_output" -eq 1 ]]; then
  printf '{"package":"%s","status":"%s","summary":{"pass":%s,"warning":%s,"error":%s},"results":[' "$(json_escape "$package_root")" "$status" "$pass_count" "$warning_count" "$error_count"
  for i in "${!records[@]}"; do
    IFS='|' read -r level area item message path recommendation <<<"${records[$i]}"
    [[ "$i" -gt 0 ]] && printf ','
    printf '{"level":"%s","area":"%s","item":"%s","message":"%s","path":"%s","recommendation":"%s"}' "$(json_escape "$level")" "$(json_escape "$area")" "$(json_escape "$item")" "$(json_escape "$message")" "$(json_escape "$path")" "$(json_escape "$recommendation")"
  done
  printf ']}\n'
else
  echo "AI-Coding-Takeover-SOP package integrity check"
  echo "Package: $package_root"
  echo "Status: $status"
  echo "Summary: $pass_count pass, $warning_count warning, $error_count error"
  echo ""
  for record in "${records[@]}"; do
    IFS='|' read -r level area item message path recommendation <<<"$record"
    echo "[${level^^}] $area - $item: $message"
    [[ -n "$path" ]] && echo "  Path: $path"
    [[ -n "$recommendation" ]] && echo "  Next: $recommendation"
  done
fi

[[ "$error_count" -gt 0 ]] && exit 1
[[ "$fail_on_warning" -eq 1 && "$warning_count" -gt 0 ]] && exit 1
exit 0
