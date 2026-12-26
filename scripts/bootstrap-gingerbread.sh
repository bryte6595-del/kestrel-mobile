#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KESTREL_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ANDROID_ROOT="${1:-}"
JOBS="${JOBS:-4}"

fail() { echo "ERROR: $1" >&2; exit 1; }

[[ -n "$ANDROID_ROOT" ]] || fail "usage: $0 EMPTY_ANDROID_WORKSPACE"
[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || fail "JOBS must be a positive integer"
mkdir -p "$ANDROID_ROOT"
ANDROID_ROOT="$(cd "$ANDROID_ROOT" && pwd)"

[[ ! -e "$ANDROID_ROOT/.repo" ]] || fail "workspace already contains .repo; use a fresh empty directory"
if find "$ANDROID_ROOT" -mindepth 1 -maxdepth 1 -print -quit | grep -q .; then
    fail "workspace is not empty; refusing to overwrite existing files"
fi

# Stop before a large source download if the legacy build host is unsuitable.
bash "$SCRIPT_DIR/preflight.sh" "$ANDROID_ROOT"

command -v repo >/dev/null 2>&1 || fail "repo tool is missing"
command -v git >/dev/null 2>&1 || fail "git is missing"
command -v python3 >/dev/null 2>&1 || fail "python3 is required by the source-lock verification step"

PLATFORM_MANIFEST_URL="https://github.com/CM-Archive/android"
PLATFORM_MANIFEST_REVISION="190a9db7d6675f29e50e81b2640a0c805c0f42c6"
LOCAL_MANIFEST="$KESTREL_ROOT/device/manifests/cooper.xml"

[[ -s "$LOCAL_MANIFEST" ]] || fail "Cooper local manifest is missing"

cd "$ANDROID_ROOT"
echo "Initializing pinned Gingerbread platform manifest..."
repo init -u "$PLATFORM_MANIFEST_URL" -b "$PLATFORM_MANIFEST_REVISION"

# repo reads local manifests from .repo/local_manifests before syncing projects.
mkdir -p .repo/local_manifests
install -m 0644 "$LOCAL_MANIFEST" .repo/local_manifests/cooper.xml

echo "Syncing Gingerbread and pinned Cooper/Kestrel projects with $JOBS jobs..."
repo sync -c -j"$JOBS"

echo "Applying the reviewed Cooper kernel/device/HAL patches..."
bash "$ANDROID_ROOT/vendor/kestrel/scripts/apply-cooper-patches.sh" "$ANDROID_ROOT"

echo "Freezing every synced project to an immutable commit..."
bash "$ANDROID_ROOT/vendor/kestrel/scripts/freeze-repo-manifest.sh"

cat <<'EOF'

SOURCE CHECKOUT COMPLETE.
Next engineering gates:
  1. Audit the pinned vendor payloads: bash vendor/kestrel/scripts/audit-cooper-vendor.sh vendor/samsung/cooper
  2. Resolve the camera-stub integration and verify the selected kernel/module ABI.
  3. Confirm exact GT-S5830 partition sizes from a trusted device/firmware source.
  4. Run: source build/envsetup.sh && lunch kestrel_cooper-eng
  5. Build and inspect system/recovery images before packaging any recovery ZIP.

The pinned vendor project supplies historical Cooper RIL, camera, Adreno, OMX,
GPS, sensor, Bluetooth and AR6000 Wi-Fi payloads, so stock firmware extraction
is no longer a prerequisite for the first baseline source build. Stock firmware
remains useful for independent blob/partition verification.

This script does not compile Android, create a flashable image, or touch a phone.
EOF
