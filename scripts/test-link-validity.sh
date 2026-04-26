#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  test-link-validity.sh --package-root PATH [--json] [--fail-on-warning] [--verbose]

Aliases:
  -PackageRoot PATH
  -Json
  -FailOnWarning
  -Verbose

Description:
  Scans all .md files for Markdown internal links, resolves relative paths,
  and verifies that linked target files exist.
  Skips external URLs (http/https/ftp/mailto) and pure anchor-only links (#).
EOF
}

package_root=""
json_output=0
fail_on_warning=0
verbose=0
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

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package-root|-PackageRoot) package_root="${2:-}"; shift 2 ;;
    --json|-Json) json_output=1; shift ;;
    --fail-on-warning|-FailOnWarning) fail_on_warning=1; shift ;;
    --verbose|-Verbose) verbose=1; shift ;;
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

package_root="$(cd "$package_root" && pwd -P)"

total_files=0
total_links=0
valid_links=0
broken_links=0
skipped_external=0
skipped_anchors=0

add_result "info" "links" "scan-start" "Scanning .md files for internal links under $package_root" "" ""

# ── Scan all .md files ──
while IFS= read -r -d '' f; do
  ((total_files++))
  rel="${f#$package_root/}"
  file_dir="$(dirname "$f")"

  # Read file content
  content="$(cat "$f" 2>/dev/null || true)"
  if [[ -z "$content" ]]; then continue; fi

  # Extract inline links: [text](url) — cross-platform awk approach
  # awk match() works on both GNU and BSD (macOS), avoiding sed BRE pitfalls
  inline_links=$(echo "$content" | awk '{
      s = $0
      while (match(s, /\[([^]]*)\]\(([^)]+)\)/)) {
          m = substr(s, RSTART, RLENGTH)
          t = m; sub(/^\[/, "", t); sub(/\].*/, "", t)
          u = m; sub(/^.*\(/, "", u); sub(/\).*$/, "", u)
          print t "\t" u
          s = substr(s, RSTART + RLENGTH)
      }
  }')

  if [[ -n "$inline_links" ]]; then
    while IFS=$'\t' read -r link_text link_url; do
      link_url="$(echo "$link_url" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

      # Skip empty
      [[ -z "$link_url" ]] && continue

      # Skip external URLs
      if [[ "$link_url" =~ ^https?:// || "$link_url" =~ ^ftp:// || "$link_url" =~ ^mailto: ]]; then
        ((skipped_external++))
        continue
      fi

      # Skip anchor-only links
      if [[ "$link_url" =~ ^# ]]; then
        ((skipped_anchors++))
        continue
      fi

      ((total_links++))

      # Strip anchor
      cleaned_url="${link_url%%#*}"
      [[ -z "$cleaned_url" ]] && { ((skipped_anchors++)); continue; }

      # Resolve relative path (macOS-compatible; avoids realpath -m)
      resolved=""
      if [[ "$cleaned_url" = /* ]]; then
        resolved="$package_root/${cleaned_url#/}"
      else
        if [[ "$cleaned_url" = ./* ]]; then
          resolved="$file_dir/${cleaned_url#./}"
        elif [[ "$cleaned_url" = ../* ]]; then
          parent_dir="$(dirname "$file_dir")"
          tail="${cleaned_url#../}"
          while [[ "$tail" = ../* ]]; do
            parent_dir="$(dirname "$parent_dir")"
            tail="${tail#../}"
          done
          resolved="$parent_dir/$tail"
        else
          resolved="$file_dir/$cleaned_url"
        fi
        resolved="$(echo "$resolved" | sed 's|/\./|/|g; s|//\+|/|g')"
      fi

      if [[ -f "$resolved" ]]; then
        ((valid_links++))
        [[ "$verbose" -eq 1 ]] && add_result "pass" "links" "valid" "Valid link: $link_url" "$rel" ""
      else
        ((broken_links++))
        resolved_rel="${resolved#$package_root/}"
        add_result "error" "links" "broken" "Broken link: $link_url -> $resolved_rel (not found)" "$rel" "Fix path or create the target file."
      fi
    done <<< "$inline_links"
  fi

  # Extract reference definitions: [ref]: url
  # And reference links: [text][ref]
  # Use simple string list for Bash 3.2 compatibility (macOS)
  ref_defs=""
  while IFS= read -r def_line; do
    # macOS-compatible extraction without grep -oP
    ref_id=$(echo "$def_line" | sed -n 's/^[[:space:]]*\[\([^]]*\)\]:.*/\1/p' 2>/dev/null || true)
    ref_url=$(echo "$def_line" | sed -n 's/^[[:space:]]*\[[^]]*\]:[[:space:]]*\([^[:space:]]*\).*/\1/p' 2>/dev/null || true)
    if [[ -n "$ref_id" && -n "$ref_url" ]]; then
      ref_id_lower="$(echo "$ref_id" | tr '[:upper:]' '[:lower:]')"
      ref_defs="${ref_defs}${ref_id_lower}|${ref_url};;"
    fi
  done < <(echo "$content" | grep -E '^[[:space:]]*\[[^\]]+\]:[[:space:]]*\S+' 2>/dev/null || true)

  # Helper to look up ref_defs by id
  _lookup_ref() {
    local target_id="$1"
    local item
    IFS=';;' read -ra items <<< "$ref_defs"
    for item in "${items[@]}"; do
      [[ -z "$item" ]] && continue
      local iid="$(echo "$item" | cut -d'|' -f1)"
      if [[ "$iid" == "$target_id" ]]; then
        echo "$item" | cut -d'|' -f2
        return
      fi
    done
  }

  # Check reference links — cross-platform awk approach
  ref_links=$(echo "$content" | awk '{
      s = $0
      while (match(s, /\[[^]]*\]\[[^]]*\]/)) {
          m = substr(s, RSTART, RLENGTH)
          gsub(/.*\]\[/, "", m)
          gsub(/\].*/, "", m)
          print m
          s = substr(s, RSTART + RLENGTH)
      }
  }')
  if [[ -n "$ref_links" ]]; then
    while IFS= read -r ref_id; do
      ref_id_lower="$(echo "$ref_id" | tr '[:upper:]' '[:lower:]')"
      target_url="$(_lookup_ref "$ref_id_lower")"
      [[ -z "$target_url" ]] && continue

      # Skip external
      if [[ "$target_url" =~ ^https?:// || "$target_url" =~ ^ftp:// || "$target_url" =~ ^mailto: ]]; then
        ((skipped_external++))
        continue
      fi

      ((total_links++))
      cleaned_url="${target_url%%#*}"
      [[ -z "$cleaned_url" ]] && { ((skipped_anchors++)); continue; }

      resolved=""
      if [[ "$cleaned_url" = /* ]]; then
        resolved="$package_root/${cleaned_url#/}"
      else
        if [[ "$cleaned_url" = ./* ]]; then
          resolved="$file_dir/${cleaned_url#./}"
        elif [[ "$cleaned_url" = ../* ]]; then
          parent_dir="$(dirname "$file_dir")"
          tail="${cleaned_url#../}"
          while [[ "$tail" = ../* ]]; do
            parent_dir="$(dirname "$parent_dir")"
            tail="${tail#../}"
          done
          resolved="$parent_dir/$tail"
        else
          resolved="$file_dir/$cleaned_url"
        fi
        resolved="$(echo "$resolved" | sed 's|/\./|/|g; s|//\+|/|g')"
      fi

      if [[ -f "$resolved" ]]; then
        ((valid_links++))
      else
        ((broken_links++))
        resolved_rel="${resolved#$package_root/}"
        add_result "error" "links" "broken-ref" "Broken reference link: [$ref_id] -> $resolved_rel (not found)" "$rel" "Fix path or create the target file."
      fi
    done <<< "$ref_links"
  fi

  ref_defs=""
done < <(find "$package_root" -type f -name '*.md' -print0 2>/dev/null)

# ── Output ──
if [[ "$error_count" -gt 0 ]]; then status="fail"
elif [[ "$warning_count" -gt 0 ]]; then status="warning"
else status="pass"
fi

if [[ "$json_output" -eq 1 ]]; then
  printf '{"target":"%s","status":"%s","summary":{"pass":%s,"warning":%s,"error":%s,"info":%s},"details":{"total_files_scanned":%s,"total_internal_links":%s,"valid_links":%s,"broken_links":%s,"skipped_external":%s,"skipped_anchor_only":%s},"results":[' \
    "$(json_escape "$package_root")" "$status" "$pass_count" "$warning_count" "$error_count" "$info_count" \
    "$total_files" "$total_links" "$valid_links" "$broken_links" "$skipped_external" "$skipped_anchors"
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
  echo "=================================================="
  echo "  Internal Link Validity Check"
  echo "--------------------------------------------------"
  echo "  Target: $package_root"
  echo "  Status: $status"
  echo "  Summary: $pass_count pass, $warning_count warning, $error_count error, $info_count info"
  echo "  Files scanned: $total_files"
  echo "  Internal links: $total_links | Valid: $valid_links | Broken: $broken_links"
  echo "  Skipped: $skipped_external external, $skipped_anchors anchor-only"
  echo "=================================================="
  echo ""

  if [[ "$broken_links" -gt 0 ]]; then
    echo "--- Broken Links ---"
    for record in "${records[@]}"; do
      IFS='|' read -r level area item message path recommendation <<<"$record"
      if [[ "$level" != "error" ]]; then continue; fi
      echo "[${level^^}] $message"
      echo "  File: $path"
      [[ -n "$recommendation" ]] && echo "  Fix: $recommendation"
    done
  elif [[ "$broken_links" -eq 0 && "$total_links" -gt 0 ]]; then
    echo "All internal links are valid."
  else
    echo "No internal links found."
  fi
fi

[[ "$error_count" -gt 0 ]] && exit 1
[[ "$fail_on_warning" -eq 1 && "$warning_count" -gt 0 ]] && exit 1
exit 0
