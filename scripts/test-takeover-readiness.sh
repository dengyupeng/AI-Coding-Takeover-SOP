#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  test-takeover-readiness.sh --target-path PATH [--require-package] [--fail-on-warning] [--json]

Aliases:
  -TargetPath PATH
  -RequirePackage
  -FailOnWarning
  -Json
EOF
}

target_path=""
require_package=0
fail_on_warning=0
json_output=0
declare -a records=()
pass_count=0
warning_count=0
error_count=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-path|-TargetPath) target_path="${2:-}"; shift 2 ;;
    --require-package|-RequirePackage) require_package=1; shift ;;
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

target="$(abs_path "$target_path")"

if [[ ! -d "$target" ]]; then
  add_result "error" "target" "path" "Target path does not exist." "$target" "Create the project directory or pass the correct --target-path."
else
  required_files=(AGENTS.md HANDOFF.md WORK_REPORT.md tasks.json progress.md docs/00_AI_WORKBOOK.md docs/06_PROGRESS.md docs/07_CHANGELOG.md docs/08_TECH_NOTES.md)
  recommended_files=(docs/01_PRODUCT_SPEC.md docs/02_REQUIREMENTS.md docs/03_TECH_DESIGN.md docs/04_API_SPEC.md docs/05_DATA_MODEL.md docs/09_DEPLOY_GUIDE.md docs/10_GIT_WORKFLOW.md .env.example)

  for file in "${required_files[@]}"; do
    if [[ -e "$target/$file" ]]; then
      add_result "pass" "files" "$file" "Required takeover file exists." "$file"
    else
      add_result "error" "files" "$file" "Required takeover file is missing." "$file" "Run init-agent-project.sh or copy the missing file from templates."
    fi
  done

  for file in "${recommended_files[@]}"; do
    if [[ -e "$target/$file" ]]; then
      add_result "pass" "files" "$file" "Recommended project document exists." "$file"
    else
      add_result "warning" "files" "$file" "Recommended project document is missing." "$file" "Create it when this topic becomes relevant."
    fi
  done

  if [[ -f "$target/AGENTS.md" ]]; then
    grep -Eq 'docs/00_AI_WORKBOOK\.md|docs\\00_AI_WORKBOOK\.md' "$target/AGENTS.md" && add_result "pass" "agents" "workbook-reference" "AGENTS.md points agents to the AI workbook." "AGENTS.md" || add_result "warning" "agents" "workbook-reference" "AGENTS.md does not clearly reference docs/00_AI_WORKBOOK.md." "AGENTS.md" "Add the workbook to Required Reading."
    grep -q 'HANDOFF.md' "$target/AGENTS.md" && add_result "pass" "agents" "handoff-reference" "AGENTS.md references HANDOFF.md." "AGENTS.md" || add_result "warning" "agents" "handoff-reference" "AGENTS.md does not clearly reference HANDOFF.md." "AGENTS.md" "Add HANDOFF.md to project state files."
    grep -q 'WORK_REPORT.md' "$target/AGENTS.md" && add_result "pass" "agents" "report-reference" "AGENTS.md references WORK_REPORT.md." "AGENTS.md" || add_result "warning" "agents" "report-reference" "AGENTS.md does not clearly reference WORK_REPORT.md." "AGENTS.md" "Add WORK_REPORT.md to task completion requirements."
    grep -Eq 'PERMISSIONS_AND_SAFETY\.md|Permission And Safety|Permission Boundaries' "$target/AGENTS.md" && add_result "pass" "agents" "safety-reference" "AGENTS.md contains safety or permission boundary entry." "AGENTS.md" || add_result "warning" "agents" "safety-reference" "AGENTS.md does not clearly reference safety and permission boundaries." "AGENTS.md" "Add PERMISSIONS_AND_SAFETY.md or Permission Boundaries."
  fi

  if [[ -f "$target/docs/00_AI_WORKBOOK.md" ]]; then
    workbook="$target/docs/00_AI_WORKBOOK.md"
    grep -Eq 'Takeover Preflight|接管前' "$workbook" && add_result "pass" "workbook" "takeover-preflight" "AI workbook contains takeover preflight." "docs/00_AI_WORKBOOK.md" || add_result "warning" "workbook" "takeover-preflight" "AI workbook is missing takeover preflight." "docs/00_AI_WORKBOOK.md" "Update from templates/docs/00_AI_WORKBOOK.md."
    grep -Eq 'Permission Boundaries|权限边界' "$workbook" && add_result "pass" "workbook" "permission-boundaries" "AI workbook contains permission boundaries." "docs/00_AI_WORKBOOK.md" || add_result "warning" "workbook" "permission-boundaries" "AI workbook is missing permission boundaries." "docs/00_AI_WORKBOOK.md" "Update from templates/docs/00_AI_WORKBOOK.md."
    grep -Eq 'Safety And Acceptance Gate|验收门禁' "$workbook" && add_result "pass" "workbook" "acceptance-gate" "AI workbook contains acceptance gate." "docs/00_AI_WORKBOOK.md" || add_result "warning" "workbook" "acceptance-gate" "AI workbook is missing acceptance gate." "docs/00_AI_WORKBOOK.md" "Update from templates/docs/00_AI_WORKBOOK.md."
    grep -Eq 'Human Intervention|人工介入' "$workbook" && add_result "pass" "workbook" "human-intervention" "AI workbook contains human intervention triggers." "docs/00_AI_WORKBOOK.md" || add_result "warning" "workbook" "human-intervention" "AI workbook is missing human intervention triggers." "docs/00_AI_WORKBOOK.md" "Update from templates/docs/00_AI_WORKBOOK.md."
    grep -Eq 'Environment Isolation|环境隔离' "$workbook" && add_result "pass" "workbook" "environment-isolation" "AI workbook contains environment isolation." "docs/00_AI_WORKBOOK.md" || add_result "warning" "workbook" "environment-isolation" "AI workbook is missing environment isolation." "docs/00_AI_WORKBOOK.md" "Update from templates/docs/00_AI_WORKBOOK.md."
  fi

  if [[ -f "$target/tasks.json" ]]; then
    if command -v python3 >/dev/null 2>&1; then
      python3 -m json.tool "$target/tasks.json" >/dev/null 2>&1 && add_result "pass" "tasks" "json" "tasks.json is valid JSON." "tasks.json" || add_result "error" "tasks" "json" "tasks.json is not valid JSON." "tasks.json" "Fix JSON syntax before AI takeover."
    else
      add_result "warning" "tasks" "json" "python3 is unavailable; could not validate tasks.json syntax." "tasks.json" "Install python3 or validate JSON with another tool."
    fi
    for field in permission_level environment human_intervention verification_evidence acceptance_gate commit; do
      grep -q "\"$field\"" "$target/tasks.json" && add_result "pass" "tasks" "$field" "tasks.json includes this field somewhere." "tasks.json" || add_result "warning" "tasks" "$field" "tasks.json does not include this field." "tasks.json" "Update task entries from specification/TASKS_TEMPLATE.json."
    done

    # Check runtime fields format if present
    if grep -q "\"completed_at\"" "$target/tasks.json"; then
      if grep -qE '"completed_at":\s*"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}' "$target/tasks.json"; then
        add_result "pass" "tasks" "completed_at" "completed_at has valid ISO 8601 format." "tasks.json"
      else
        add_result "warning" "tasks" "completed_at" "completed_at does not match ISO 8601 format." "tasks.json" "Use ISO 8601 format: YYYY-MM-DDTHH:MM:SS."
      fi
    fi

    # Optional: Full JSON Schema validation if external tool is available
    schema_path="$target/AI-Coding-Takeover-SOP/specification/tasks.schema.json"
    if [[ -f "$schema_path" ]]; then
      add_result "info" "tasks" "schema" "tasks.schema.json found. For full schema validation, use an external JSON Schema validator (e.g., ajv, jsonschema)." "tasks.json" "Run: npx ajv validate -s specification/tasks.schema.json -d tasks.json"
    fi
  fi

  if [[ -d "$target/.git" ]]; then
    add_result "pass" "git" "repository" "Target project has a .git directory." ".git"
    if command -v git >/dev/null 2>&1; then
      [[ -n "$(git -C "$target" status --short 2>/dev/null || true)" ]] && add_result "warning" "git" "working-tree" "Working tree has uncommitted changes." "" "Review git status before editing." || add_result "pass" "git" "working-tree" "Working tree is clean." ""
      git -C "$target" rev-parse --verify HEAD >/dev/null 2>&1 && add_result "pass" "git" "head" "Repository has at least one commit." "" || add_result "warning" "git" "head" "Repository has no commit yet." "" "Create an initial commit after reviewing generated files."
      [[ -n "$(git -C "$target" ls-files 2>/dev/null | grep -E '(^|/)\.env($|\.)|\.pem$|\.key$|(^|/)id_rsa$' || true)" ]] && add_result "error" "security" "tracked-sensitive-files" "Potential sensitive files are tracked by Git." "" "Remove secrets from Git and rotate exposed credentials." || add_result "pass" "security" "tracked-sensitive-files" "No common sensitive root patterns were found in tracked Git files." ""
    else
      add_result "warning" "git" "command" "git command is unavailable; Git state could not be checked." "" "Install git or inspect repository state manually."
    fi
  else
    add_result "warning" "git" "repository" "Target project is not a Git repository." ".git" "Run init-agent-project.sh --init-git or initialize Git before long-running AI work."
  fi

  if [[ -d "$target/AI-Coding-Takeover-SOP" ]]; then
    add_result "pass" "package" "package-root" "Full SOP package exists in target project." "AI-Coding-Takeover-SOP"
  elif [[ "$require_package" -eq 1 ]]; then
    add_result "error" "package" "package-root" "Full SOP package is required but missing." "AI-Coding-Takeover-SOP" "Re-run init-agent-project.sh with --copy-package."
  else
    add_result "warning" "package" "package-root" "Full SOP package is not copied into the target project." "AI-Coding-Takeover-SOP" "Acceptable if parent workspace keeps the SOP package available."
  fi

  [[ -f "$target/AI-Coding-Takeover-SOP/specification/PERMISSIONS_AND_SAFETY.md" || -f "$target/specification/PERMISSIONS_AND_SAFETY.md" ]] && add_result "pass" "package" "safety-spec" "Permissions and safety specification is available." "PERMISSIONS_AND_SAFETY.md" || add_result "warning" "package" "safety-spec" "Permissions and safety specification is not available inside the target project." "PERMISSIONS_AND_SAFETY.md" "Copy the full SOP package or add a local specification reference."
  [[ -f "$target/.env" ]] && add_result "warning" "security" ".env" "Root .env file exists." ".env" "Ensure it is untracked and not exposed to prompts or logs." || add_result "pass" "security" ".env" "No root .env file found." ".env"
fi

if [[ "$error_count" -gt 0 ]]; then status="not_ready"; elif [[ "$warning_count" -gt 0 ]]; then status="ready_with_warnings"; else status="ready"; fi

if [[ "$json_output" -eq 1 ]]; then
  printf '{"target":"%s","status":"%s","summary":{"pass":%s,"warning":%s,"error":%s},"results":[' "$(json_escape "$target")" "$status" "$pass_count" "$warning_count" "$error_count"
  for i in "${!records[@]}"; do
    IFS='|' read -r level area item message path recommendation <<<"${records[$i]}"
    [[ "$i" -gt 0 ]] && printf ','
    printf '{"level":"%s","area":"%s","item":"%s","message":"%s","path":"%s","recommendation":"%s"}' "$(json_escape "$level")" "$(json_escape "$area")" "$(json_escape "$item")" "$(json_escape "$message")" "$(json_escape "$path")" "$(json_escape "$recommendation")"
  done
  printf ']}\n'
else
  echo "AI takeover readiness check"
  echo "Target: $target"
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
