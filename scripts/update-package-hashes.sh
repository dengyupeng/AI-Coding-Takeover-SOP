#!/usr/bin/env bash
set -euo pipefail

show_usage() {
  cat <<'EOF'
Usage:
  update-package-hashes.sh [--package-path PATH]

Aliases:
  -PackagePath PATH
EOF
}

package_path=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --package-path|-PackagePath) package_path="${2:-}"; shift 2 ;;
    --help|-h) show_usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; show_usage >&2; exit 2 ;;
  esac
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[[ -z "$package_path" ]] && package_path="$(cd "$script_dir/.." && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required to update PACKAGE_HASHES.json" >&2
  exit 1
fi

python3 - "$package_path" <<'PY'
import datetime
import hashlib
import json
import pathlib
import sys

package_root = pathlib.Path(sys.argv[1]).resolve()
manifest_path = package_root / "PACKAGE_MANIFEST.json"
hashes_path = package_root / "PACKAGE_HASHES.json"

if not manifest_path.exists():
    raise SystemExit(f"PACKAGE_MANIFEST.json not found at {manifest_path}")

manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
excluded = {"PACKAGE_HASHES.json"}
files = {}

for rel in manifest.get("required_files", []):
    if rel in excluded:
        continue
    path = package_root / rel
    if path.exists() and path.is_file():
        files[rel] = hashlib.sha256(path.read_bytes()).hexdigest()

payload = {
    "schema_version": 1,
    "package": manifest.get("name"),
    "version": manifest.get("version"),
    "algorithm": "SHA256",
    "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "hash_source": "PACKAGE_MANIFEST.json required_files excluding PACKAGE_HASHES.json",
    "excluded_files": sorted(excluded),
    "files": files,
}

hashes_path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Updated {hashes_path}")
print(f"Hashed {len(files)} file(s).")
PY
