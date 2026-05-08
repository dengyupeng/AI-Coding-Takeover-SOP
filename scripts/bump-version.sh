#!/usr/bin/env bash
set -euo pipefail

NEW_VERSION=""
RELEASE_DATE=$(date +%Y-%m-%d)
DRY_RUN=false
PACKAGE_PATH="."
CHANGELOG_ENTRY=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --new-version)   NEW_VERSION="$2"; shift 2 ;;
        -v)             NEW_VERSION="$2"; shift 2 ;;
        --release-date)  RELEASE_DATE="$2"; shift 2 ;;
        --changelog-entry) CHANGELOG_ENTRY+=("$2"); shift 2 ;;
        --dry-run)       DRY_RUN=true; shift ;;
        --package-path)  PACKAGE_PATH="$2"; shift 2 ;;
        -h|--help)
            echo "Usage: bash bump-version.sh --new-version X.Y.Z [options]"
            echo "  --new-version X.Y.Z      Version (required)"
            echo "  --release-date YYYY-MM-DD  Release date (default: today)"
            echo "  --changelog-entry TEXT    Changelog entry (repeatable)"
            echo "  --dry-run                Preview only, no writes"
            echo "  --package-path PATH       SOP package root (default: .)"
            exit 0 ;;
        *) echo "Unknown arg: $1" >&2; exit 1 ;;
    esac
done

# --- Validate ---
[[ -z "$NEW_VERSION" ]] && { echo "ERROR: --new-version is required." >&2; exit 1; }
[[ ! "$NEW_VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] && { echo "ERROR: Version must be X.Y.Z. Got: $NEW_VERSION" >&2; exit 1; }

# Resolve package path
[[ "$PACKAGE_PATH" != /* ]] && PACKAGE_PATH="$(cd "$(dirname "$0")/.." && pwd)/$PACKAGE_PATH"
PACKAGE_PATH="$(cd "$PACKAGE_PATH" && pwd)"

MANIFEST="$PACKAGE_PATH/PACKAGE_MANIFEST.json"
CHANGELOG="$PACKAGE_PATH/CHANGELOG.md"
HASH_SCRIPT="$PACKAGE_PATH/scripts/update-package-hashes.sh"

[[ ! -f "$MANIFEST" ]]   && { echo "ERROR: PACKAGE_MANIFEST.json not found: $MANIFEST" >&2; exit 1; }
[[ ! -f "$CHANGELOG" ]]   && { echo "ERROR: CHANGELOG.md not found: $CHANGELOG" >&2; exit 1; }
[[ ! -f "$HASH_SCRIPT" ]] && { echo "ERROR: update-package-hashes.sh not found: $HASH_SCRIPT" >&2; exit 1; }

# Read current version (use sys.argv to avoid quote injection)
OLD_VERSION=$(python3 -c "import json, sys; d=json.load(open(sys.argv[1])); print(d['version'])" "$MANIFEST")
echo "Current version : $OLD_VERSION"
echo "New version     : $NEW_VERSION"
echo "Release date    : $RELEASE_DATE"
$DRY_RUN && echo "[DRY-RUN] No files will be modified."

# --- 1. Update PACKAGE_MANIFEST.json ---
echo ""
echo "[1/3] Updating PACKAGE_MANIFEST.json..."
if $DRY_RUN; then
    echo "  [DRY-RUN] Would update version: $OLD_VERSION -> $NEW_VERSION"
else
    # Use env vars to avoid quote injection
    export MANIFEST_PATH="$MANIFEST"
    export NEW_VER="$NEW_VERSION"
    export REL_DATE="$RELEASE_DATE"
    python3 -c "
import json, os
path = os.environ['MANIFEST_PATH']
new_ver = os.environ['NEW_VER']
rel_date = os.environ['REL_DATE']
d = json.load(open(path))
d['version'] = new_ver
d['release_date'] = rel_date
json.dump(d, open(path, 'w'), indent=2, ensure_ascii=False)
print('  OK - version updated to', new_ver)
"
fi

# --- 2. Update CHANGELOG.md ---
echo ""
echo "[2/3] Updating CHANGELOG.md..."
VERSION_HEADER="## $RELEASE_DATE ($NEW_VERSION)"

if grep -qF "$VERSION_HEADER" "$CHANGELOG"; then
    echo "  SKIP - Version block already exists: $VERSION_HEADER"
else
    # Build new block
    NEW_BLOCK="## $RELEASE_DATE ($NEW_VERSION)

"
    if [[ ${#CHANGELOG_ENTRY[@]} -gt 0 ]]; then
        for entry in "${CHANGELOG_ENTRY[@]}"; do
            NEW_BLOCK+="- $entry
"
        done
    else
        NEW_BLOCK+="- (fill in changelog entries here)
"
    fi
    NEW_BLOCK+="
"

    if $DRY_RUN; then
        echo "  [DRY-RUN] Would insert version block: $VERSION_HEADER"
    else
        # Use python3 with env var + stdin to avoid quote injection
        export CHANGELOG_PATH="$CHANGELOG"
        printf '%s' "$NEW_BLOCK" | python3 -c "
import sys, os, re
path = os.environ['CHANGELOG_PATH']
text = open(path).read()
block = sys.stdin.read()
replaced = re.sub(r'(# Changelog\s*)(\r?\n)', lambda m: m.group(1) + m.group(2) + block, text)
open(path,'w').write(replaced)
print('  OK - inserted version block')
"
    fi
fi

# --- 3. Rehash all files ---
echo ""
echo "[3/3] Rehashing package files..."
if $DRY_RUN; then
    echo "  [DRY-RUN] Would run: update-package-hashes.sh"
else
    bash "$HASH_SCRIPT" --package-path "$PACKAGE_PATH"
    echo "  OK - PACKAGE_HASHES.json updated."
fi

# --- Summary ---
echo ""
echo "========================================"
if $DRY_RUN; then
    echo "DRY-RUN COMPLETE - no files modified."
else
    echo "VERSION BUMP COMPLETE: $OLD_VERSION -> $NEW_VERSION"
    echo "Files modified:"
    echo "  - PACKAGE_MANIFEST.json (version + release_date)"
    echo "  - CHANGELOG.md (new version block inserted)"
    echo "  - PACKAGE_HASHES.json (all files rehashed)"
fi
echo "========================================"
