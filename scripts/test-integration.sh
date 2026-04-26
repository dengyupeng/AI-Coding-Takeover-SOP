#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  test-integration.sh --target-path PATH [--json] [--fail-on-warning]
                      [--skip-readiness] [--skip-bilingual] [--skip-links]

Aliases:
  -TargetPath PATH
  -Json
  -FailOnWarning
  -SkipReadiness
  -SkipBilingual
  -SkipLinks

Description:
  Runs all Quality Assurance scripts sequentially and generates a unified
  integration test report. This is the one-command full validation suite.

  Suites executed:
    1. test-package-integrity.sh    -- Validates PACKAGE_HASHES.json
    2. test-bilingual-sync.sh       -- Checks EN/zh-CN file pair consistency
    3. test-link-validity.sh        -- Validates internal Markdown links
    4. test-takeover-readiness.sh   -- Full takeover readiness audit
EOF
}

target_path=""
json_output=0
fail_on_warning=0
skip_readiness=0
skip_bilingual=0
skip_links=0

json_escape() {
  local s="${1:-}"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/\\r}"
  s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target-path|-TargetPath) target_path="${2:-}"; shift 2 ;;
    --json|-Json) json_output=1; shift ;;
    --fail-on-warning|-FailOnWarning) fail_on_warning=1; shift ;;
    --skip-readiness|-SkipReadiness) skip_readiness=1; shift ;;
    --skip-bilingual|-SkipBilingual) skip_bilingual=1; shift ;;
    --skip-links|-SkipLinks) skip_links=1; shift ;;
    -h|--help) show_usage; exit 0 ;;
    *) echo "Unknown option: $1"; show_usage; exit 2 ;;
  esac
done

if [[ -z "$target_path" ]]; then
  echo "Error: --target-path is required." >&2
  show_usage
  exit 2
fi

if [[ ! -d "$target_path" ]]; then
  echo "Error: $target_path is not a directory." >&2
  exit 2
fi

target_path="$(cd "$target_path" && pwd -P)"
script_dir="$(cd "$(dirname "$0")" && pwd -P)"

generated_at="$(date -u +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date +"%Y-%m-%dT%H:%M:%SZ")"
total_pass=0; total_warn=0; total_error=0; total_info=0
global_failed=0
declare -a suites_json

# ── Helper: run a suite and capture JSON output ──
run_suite() {
  local name="$1"
  local script_name="$2"
  shift 2
  local script_path="$script_dir/$script_name"

  if [[ ! -f "$script_path" ]]; then
    suites_json+=("{\"name\":\"${name}\",\"status\":\"skipped\",\"summary\":{\"pass\":0,\"warning\":0,\"error\":0,\"info\":0},\"exit_code\":-1}")
    echo "[integration] $name: SKIPPED (script not found)"
    return
  fi

  echo -n "[integration] Running $name ... "

  local out
  local exit_code=0

  if ! out=$(bash "$script_path" "$@" --json 2>/dev/null); then
    exit_code=$?
  fi

  # Try to parse summary from JSON output
  local sp=0 sw=0 se=0 si=0
  local status="unknown"

  if command -v python3 >/dev/null 2>&1; then
    local parsed
    if parsed=$(echo "$out" | python3 -c "
import sys, json
try:
    d = json.load(sys.stdin)
    s = d.get('summary', {})
    print(json.dumps([d.get('status','unknown'), s.get('pass',0), s.get('warning',0), s.get('error',0), s.get('info',0)]))
except:
    print(json.dumps(['unknown',0,0,0,0]))
" 2>/dev/null); then
      status=$(echo "$parsed" | python3 -c "import sys,json;print(json.load(sys.stdin)[0])" 2>/dev/null || echo "unknown")
      sp=$(echo "$parsed" | python3 -c "import sys,json;print(json.load(sys.stdin)[1])" 2>/dev/null || echo 0)
      sw=$(echo "$parsed" | python3 -c "import sys,json;print(json.load(sys.stdin)[2])" 2>/dev/null || echo 0)
      se=$(echo "$parsed" | python3 -c "import sys,json;print(json.load(sys.stdin)[3])" 2>/dev/null || echo 0)
      si=$(echo "$parsed" | python3 -c "import sys,json;print(json.load(sys.stdin)[4])" 2>/dev/null || echo 0)
    fi
  fi

  total_pass=$((total_pass + sp))
  total_warn=$((total_warn + sw))
  total_error=$((total_error + se))
  total_info=$((total_info + si))

  if [[ "$exit_code" -ne 0 ]]; then global_failed=1; fi

  suites_json+=("{\"name\":\"${name}\",\"status\":\"${status}\",\"summary\":{\"pass\":${sp},\"warning\":${sw},\"error\":${se},\"info\":${si}},\"exit_code\":${exit_code}}")

  echo "OK (pass=$sp, warn=$sw, err=$se)"
}

# ── Run suites ──

# 1. Package Integrity (uses --package-path, not --package-root)
run_suite "package-integrity" "test-package-integrity.sh" --package-path "$target_path"

# 2. Bilingual Sync
if [[ "$skip_bilingual" -eq 0 ]]; then
  run_suite "bilingual-sync" "test-bilingual-sync.sh" --package-root "$target_path"
fi

# 3. Link Validity
if [[ "$skip_links" -eq 0 ]]; then
  run_suite "link-validity" "test-link-validity.sh" --package-root "$target_path"
fi

# 4. Takeover Readiness
if [[ "$skip_readiness" -eq 0 ]]; then
  run_suite "takeover-readiness" "test-takeover-readiness.sh" --target-path "$target_path"
fi

# ── Overall status ──
if [[ "$total_error" -gt 0 ]]; then overall_status="fail"
elif [[ "$total_warn" -gt 0 ]]; then overall_status="warning"
else overall_status="pass"
fi

# ── Output ──
if [[ "$json_output" -eq 1 ]]; then
  printf '{"generated_at":"%s","target":"%s","overall":{"status":"%s","summary":{"pass":%s,"warning":%s,"error":%s,"info":%s}},"suites":[' \
    "$(json_escape "$generated_at")" "$(json_escape "$target_path")" "$overall_status" "$total_pass" "$total_warn" "$total_error" "$total_info"
  first=1
  for s in "${suites_json[@]}"; do
    [[ "$first" -eq 0 ]] && printf ','
    first=0
    printf '%s' "$s"
  done
  printf ']}\n'
else
  echo ""
  echo "=================================================="
  echo "  Integration Test Suite Report"
  echo "--------------------------------------------------"
  echo "  Target: $target_path"
  echo "  Overall: $overall_status"
  echo "  Total: $total_pass pass | $total_warn warning | $total_error error | $total_info info"
  echo "=================================================="
  echo ""

  for s in "${suites_json[@]}"; do
    name=$(echo "$s" | python3 -c "import sys,json;print(json.load(sys.stdin)['name'])" 2>/dev/null || echo "?")
    st=$(echo "$s" | python3 -c "import sys,json;print(json.load(sys.stdin)['status'])" 2>/dev/null || echo "?")
    sp=$(echo "$s" | python3 -c "import sys,json;print(json.load(sys.stdin)['summary']['pass'])" 2>/dev/null || echo 0)
    sw=$(echo "$s" | python3 -c "import sys,json;print(json.load(sys.stdin)['summary']['warning'])" 2>/dev/null || echo 0)
    se=$(echo "$s" | python3 -c "import sys,json;print(json.load(sys.stdin)['summary']['error'])" 2>/dev/null || echo 0)

    case "$st" in
      pass) ico="[PASS]" ;;
      warning) ico="[WARN]" ;;
      fail) ico="[FAIL]" ;;
      unknown) ico="[????]" ;;
      *) ico="[SKIP]" ;;
    esac
    echo "  $ico $name: pass=$sp warn=$sw err=$se"
  done
  echo ""
fi

[[ "$global_failed" -eq 1 ]] && exit 1
[[ "$fail_on_warning" -eq 1 && "$total_warn" -gt 0 ]] && exit 1
exit 0
