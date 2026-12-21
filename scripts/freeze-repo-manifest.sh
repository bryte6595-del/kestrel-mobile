#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KESTREL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
ANDROID_ROOT="$(cd "$KESTREL_DIR/../.." && pwd)"
OUT_DIR="$KESTREL_DIR/manifests"
OUT_FILE="$OUT_DIR/gingerbread-lock.xml"

command -v repo >/dev/null 2>&1 || {
    echo "ERROR: repo tool is not installed or not on PATH." >&2
    exit 1
}
[[ -d "$ANDROID_ROOT/.repo" ]] || {
    echo "ERROR: this is not the root of a synced Android repo client: $ANDROID_ROOT" >&2
    exit 1
}

mkdir -p "$OUT_DIR"
cd "$ANDROID_ROOT"
repo manifest -r -o "$OUT_FILE"

python3 - "$OUT_FILE" <<'PY'
import re
import sys
import xml.etree.ElementTree as ET

path = sys.argv[1]
root = ET.parse(path).getroot()
projects = root.findall("project")
bad = []
for project in projects:
    name = project.get("name", "<unnamed>")
    revision = project.get("revision", "")
    if not re.match(r"^[0-9a-fA-F]{40}$", revision):
        bad.append((name, revision))

if not projects:
    sys.stderr.write("ERROR: lock manifest contains no projects.\n")
    sys.exit(1)
if bad:
    for name, revision in bad:
        sys.stderr.write("UNPINNED: %s revision=%s\n" % (name, revision))
    sys.stderr.write("ERROR: not every project is pinned to a commit SHA.\n")
    sys.exit(1)

print("PASS: %d projects pinned to immutable commit SHAs." % len(projects))
print("Lock manifest: %s" % path)
PY
