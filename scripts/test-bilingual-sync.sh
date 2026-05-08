#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  test-bilingual-sync.sh --package-root PATH [--json] [--fail-on-warning] [--strict-structure]

Aliases:
  -PackageRoot PATH
  -Json
  -FailOnWarning
  -StrictStructure

Description:
  Checks all .zh-CN.md files against their EN .md counterparts.
  Reports missing pairs, timestamp drift (>1h), and section structure mismatches.
  Also detects orphan EN files that lack zh-CN translations.
  Timestamp drift and non-strict structure drift are advisory info by default.
EOF
}

package_root=""
json_output=0
fail_on_warning=0
strict_structure=0
declare -A strict_structure_exceptions=()
declare -a records=()
pass_count=0
warning_count=0
error_count=0
info_count=0

json_escape() {
  local s="${1:-}"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/\\r}"
  s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}

add_result() {
  local level="${1:-info}"
  local area="${2:-}"
  local item="${3:-}"
  local message="${4:-}"
  local path="${5:-}"
  local recommendation="${6:-}"

  records+=("${level}|${area}|${item}|${message}|${path}|${recommendation}")

  case "$level" in
    pass) ((pass_count++)) ;;
    warning) ((warning_count++)) ;;
    error) ((error_count++)) ;;
    *) ((info_count++)) ;;
  esac
}

load_strict_structure_exceptions() {
  local manifest="$package_root/PACKAGE_MANIFEST.json"
  [[ -f "$manifest" ]] || return 0
  if command -v python3 >/dev/null 2>&1; then
    while IFS=$'\t' read -r rel reason; do
      [[ -z "$rel" ]] && continue
      strict_structure_exceptions["$rel"]="$reason"
    done < <(python3 - "$manifest" <<'PY'
import json
import pathlib
import sys

manifest = pathlib.Path(sys.argv[1])
data = json.loads(manifest.read_text(encoding="utf-8"))
entries = (
    data.get("qa", {})
        .get("bilingual_sync", {})
        .get("strict_structure_exceptions", {})
)
for key, value in entries.items():
    print(f"{key}\t{value}")
PY
)
  fi
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package-root|-PackageRoot) package_root="${2:-}"; shift 2 ;;
    --json|-Json) json_output=1; shift ;;
    --fail-on-warning|-FailOnWarning) fail_on_warning=1; shift ;;
    --strict-structure|-StrictStructure) strict_structure=1; shift ;;
    -h|--help) show_usage; exit 0 ;;
    *) echo "Unknown option: $1"; show_usage; exit 2 ;;
  esac
done

if [[ -z "$package_root" ]]; then
  echo "Error: --package-root is required." >&2
  show_usage
  exit 2
fi

if [[ ! -d "$package_root" ]]; then
  echo "Error: $package_root is not a directory." >&2
  exit 2
fi

# Resolve to absolute path
package_root="$(cd "$package_root" && pwd -P)"
load_strict_structure_exceptions

add_result "info" "bilingual" "start" "Bilingual sync check starting for $package_root" "$package_root" ""

# ── Step 1: Find all .zh-CN.md files ──
zh_cn_count=0
pair_count=0
orphan_zh_cn=()
orphan_en=()

# Use simple delimited strings instead of associative arrays for Bash 3.2 compatibility (macOS)
zh_cn_list=""

while IFS= read -r -d '' f; do
  ((zh_cn_count++))
  rel="${f#$package_root/}"
  base="$(basename "$f")"
  base_name="${base%.zh-CN.md}"
  mod_time="$(stat -c %Y "$f" 2>/dev/null || stat -f %m "$f" 2>/dev/null || echo 0)"
  # Store as delimited string: rel|base_name|mtime|path
  zh_cn_list="${zh_cn_list}${rel}|${base_name}|${mod_time}|${f};;"
done < <(find "$package_root" -type f -name '*.zh-CN.md' -print0 2>/dev/null)

add_result "info" "bilingual" "zh-cn-files" "Found $zh_cn_count .zh-CN.md file(s)." "" ""

# Helper to look up zh_cn_list by rel
_lookup_zh() {
  local target_rel="$1"
  local field="$2"
  local item
  IFS=';;' read -ra items <<< "$zh_cn_list"
  for item in "${items[@]}"; do
    [[ -z "$item" ]] && continue
    local irel="$(echo "$item" | cut -d'|' -f1)"
    if [[ "$irel" == "$target_rel" ]]; then
      case "$field" in
        base_name) echo "$item" | cut -d'|' -f2 ;;
        mtime) echo "$item" | cut -d'|' -f3 ;;
        path) echo "$item" | cut -d'|' -f4 ;;
      esac
      return
    fi
  done
}

# ── Step 2: Check each .zh-CN.md for corresponding EN .md ──
while IFS= read -r -d '' f; do
  rel="${f#$package_root/}"
  en_rel="${rel%.zh-CN.md}.md"

  if [[ -f "$en_rel" ]] || [[ -f "$package_root/$en_rel" ]]; then
    ((pair_count++))
    base_name="$(_lookup_zh "$rel" base_name)"
    zh_mtime="$(_lookup_zh "$rel" mtime)"
    en_path="${f%.zh-CN.md}.md"
    en_mtime="$(stat -c %Y "$en_path" 2>/dev/null || stat -f %m "$en_path" 2>/dev/null || echo 0)"

    # Timestamp drift check (>3600 seconds)
    time_diff=$((zh_mtime - en_mtime))
    abs_diff=${time_diff#-}

    if [[ "$abs_diff" -gt 3600 ]]; then
      if [[ "$time_diff" -gt 0 ]]; then newer="zh-CN"; else newer="EN"; fi
      add_result "info" "bilingual" "timestamp-drift" "File pair has timestamp drift >1h ($base_name): $newer is ${abs_diff}s more recent." "$en_rel" "Timestamp drift is advisory only because checkout/copy tools rewrite file times."
    else
      add_result "pass" "bilingual" "timestamp-ok" "File pair ($base_name) timestamps are within 1h." "$en_rel" ""
    fi
  else
    orphan_zh_cn+=("$rel")
    add_result "warning" "bilingual" "missing-en" "zh-CN file has no EN counterpart: $rel" "$rel" "Create $en_rel or mark as zh-CN-only."
  fi
done < <(find "$package_root" -type f -name '*.zh-CN.md' -print0 2>/dev/null)

add_result "info" "bilingual" "pairs-ok" "$pair_count file pair(s) with both EN and zh-CN versions." "" ""

# ── Step 3: Check orphan EN files ──
while IFS= read -r -d '' f; do
  if [[ "$f" == *.zh-CN.md ]]; then continue; fi
  zh_candidate="${f%.md}.zh-CN.md"
  if [[ ! -f "$zh_candidate" ]]; then
    rel="${f#$package_root/}"
    # Only root-level files are checked; sub-directory files are expected EN-only
    if [[ "$rel" != */* ]]; then
      orphan_en+=("$rel")
      add_result "warning" "bilingual" "missing-zh-cn" "EN file has no zh-CN counterpart: $rel" "$rel" "Create ${rel}.zh-CN.md or mark as EN-only in FILES.zh-CN.md."
    fi
  fi
done < <(find "$package_root" -maxdepth 1 -type f -name '*.md' -print0 2>/dev/null)

# ── Step 4: Section structure comparison ──
while IFS= read -r -d '' f; do
  en_path="${f%.zh-CN.md}.md"
  if [[ ! -f "$en_path" ]]; then continue; fi

  rel="${f#$package_root/}"
  en_rel="${rel%.zh-CN.md}.md"
  base_name="$(_lookup_zh "$rel" base_name)"

  # Count headings
  en_h1=$(grep -c '^# ' "$en_path" 2>/dev/null || echo 0)
  zh_h1=$(grep -c '^# ' "$f" 2>/dev/null || echo 0)
  en_h2=$(grep -c '^## ' "$en_path" 2>/dev/null || echo 0)
  zh_h2=$(grep -c '^## ' "$f" 2>/dev/null || echo 0)
  en_h3=$(grep -c '^### ' "$en_path" 2>/dev/null || echo 0)
  zh_h3=$(grep -c '^### ' "$f" 2>/dev/null || echo 0)

  issues=()
  [[ "$en_h1" -ne "$zh_h1" ]] && issues+=("H1: EN=$en_h1 vs ZH=$zh_h1")
  [[ "$en_h2" -ne "$zh_h2" ]] && issues+=("H2: EN=$en_h2 vs ZH=$zh_h2")
  [[ "$en_h3" -ne "$zh_h3" ]] && issues+=("H3: EN=$en_h3 vs ZH=$zh_h3")

  if [[ ${#issues[@]} -gt 0 ]]; then
    joined=$(printf '%s; ' "${issues[@]}")
    if [[ -n "${strict_structure_exceptions[$en_rel]:-}" ]]; then
      add_result "info" "bilingual" "structure-exception" "Section count mismatch in $base_name is allowlisted: ${joined%, }" "$en_rel" "${strict_structure_exceptions[$en_rel]}"
    else
      if [[ "$strict_structure" -eq 1 ]]; then level="warning"; else level="info"; fi
      add_result "$level" "bilingual" "structure-drift" "Section count mismatch in $base_name: ${joined%, }" "$en_rel" "Align section structure between EN and zh-CN versions, or run without --strict-structure when the divergence is intentional."
    fi
  else
    add_result "pass" "bilingual" "structure-ok" "Section structure matches for $base_name (H1=$en_h1, H2=$en_h2, H3=$en_h3)." "$en_rel" ""
  fi
done < <(find "$package_root" -type f -name '*.zh-CN.md' -print0 2>/dev/null)

# ── Step 5: Output ──
if [[ "$error_count" -gt 0 ]]; then status="fail"
elif [[ "$warning_count" -gt 0 ]]; then status="warning"
else status="pass"
fi

if [[ "$json_output" -eq 1 ]]; then
  printf '{"target":"%s","status":"%s","summary":{"pass":%s,"warning":%s,"error":%s,"info":%s},"details":{"total_zh_cn_files":%s,"paired_files":%s,"orphan_zh_cn":%s,"orphan_en":%s},"results":[' \
    "$(json_escape "$package_root")" "$status" "$pass_count" "$warning_count" "$error_count" "$info_count" \
    "$zh_cn_count" "$pair_count" "${#orphan_zh_cn[@]}" "${#orphan_en[@]}"
  first=1
  for record in "${records[@]}"; do
    IFS='|' read -r level area item message path recommendation <<<"$record"
    [[ "$first" -eq 0 ]] && printf ','
    first=0
    printf '{"level":"%s","area":"%s","item":"%s","message":"%s","path":"%s","recommendation":"%s"}' \
      "$(json_escape "$level")" "$(json_escape "$area")" "$(json_escape "$item")" \
      "$(json_escape "$message")" "$(json_escape "$path")" "$(json_escape "$recommendation")"
  done
  printf ']}\n'
else
  echo "╔══════════════════════════════════════════════════╗"
  echo "║   Bilingual Sync Check                           ║"
  echo "╠══════════════════════════════════════════════════╣"
  echo "║ Target: $package_root"
  echo "║ Status: $status"
  echo "║ Summary: $pass_count pass, $warning_count warning, $error_count error, $info_count info"
  echo "║"
  echo "║ zh-CN files: $zh_cn_count | Paired: $pair_count | Orphan zh-CN: ${#orphan_zh_cn[@]} | Orphan EN: ${#orphan_en[@]}"
  echo "╚══════════════════════════════════════════════════╝"
  echo ""

  if [[ "$warning_count" -gt 0 || "$error_count" -gt 0 ]]; then
    echo "--- Issues ---"
    for record in "${records[@]}"; do
      IFS='|' read -r level area item message path recommendation <<<"$record"
      if [[ "$level" == "pass" || "$level" == "info" ]]; then continue; fi
      echo "[${level^^}] $area - $item: $message"
      [[ -n "$path" ]] && echo "  Path: $path"
      [[ -n "$recommendation" ]] && echo "  Recommendation: $recommendation"
    done
  fi

  if [[ ${#orphan_zh_cn[@]} -gt 0 ]]; then
    echo ""
    echo "--- Orphan zh-CN files (missing EN counterpart) ---"
    for o in "${orphan_zh_cn[@]}"; do
      echo "  $o"
    done
  fi

  if [[ ${#orphan_en[@]} -gt 0 ]]; then
    echo ""
    echo "--- Orphan EN files (missing zh-CN counterpart) ---"
    for o in "${orphan_en[@]}"; do
      echo "  $o"
    done
  fi
fi

[[ "$error_count" -gt 0 ]] && exit 1
[[ "$fail_on_warning" -eq 1 && "$warning_count" -gt 0 ]] && exit 1
exit 0
