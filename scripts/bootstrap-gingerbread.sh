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
repo init --depth=1 -u "$PLATFORM_MANIFEST_URL" -b "$PLATFORM_MANIFEST_REVISION"

# repo reads local manifests from .repo/local_manifests before syncing projects.
mkdir -p .repo/local_manifests
install -m 0644 "$LOCAL_MANIFEST" .repo/local_manifests/cooper.xml

echo "Syncing Gingerbread and pinned Cooper/Kestrel projects with $JOBS jobs..."
repo sync -c --no-tags --no-clone-bundle -j"$JOBS"

echo "Applying the reviewed Cooper kernel/device/HAL/vendor patches..."
bash "$ANDROID_ROOT/vendor/kestrel/scripts/apply-cooper-patches.sh" "$ANDROID_ROOT"

echo "Building the patched Cooper kernel and ABI-matched CIFS module..."
bash "$ANDROID_ROOT/vendor/kestrel/scripts/build-cooper-kernel.sh" "$ANDROID_ROOT"

echo "Auditing the pinned proprietary Cooper modules..."
bash "$ANDROID_ROOT/vendor/kestrel/scripts/audit-cooper-vendor.sh" "$ANDROID_ROOT/vendor/samsung/cooper"
bash "$ANDROID_ROOT/vendor/kestrel/scripts/audit-cooper-module-abi.sh" "$ANDROID_ROOT/device/samsung/cooper" "$ANDROID_ROOT/vendor/samsung/cooper"
bash "$ANDROID_ROOT/vendor/kestrel/scripts/audit-cooper-wifi-tools.sh" "$ANDROID_ROOT/device/samsung/cooper" "$ANDROID_ROOT/vendor/samsung/cooper" "$ANDROID_ROOT/vendor/samsung/cooper-qmuxd" "$ANDROID_ROOT/device/samsung/gio" "$ANDROID_ROOT/vendor/kestrel"

echo "Freezing every synced project to an immutable commit..."
bash "$ANDROID_ROOT/vendor/kestrel/scripts/freeze-repo-manifest.sh"

cat <<'EOF'

SOURCE CHECKOUT AND COOPER KERNEL BUILD COMPLETE.
Next steps on this same legacy build host:
  1. cd to the Android source root.
  2. Run: source build/envsetup.sh
  3. Run: lunch kestrel_cooper-eng
  4. Run: make -j4 otapackage
  5. Inspect the target-files package, system/recovery image sizes and updater-script before any release packaging.

The build script selects the patched Cooper zImage and the matching freshly built
CIFS module. The FSR/FSR-STL/sec_param and AR6000 modules are retained only
because their vermagic matches 2.6.35.7-perf-CL882825. TUN is built into this
kernel config, so the stale tun.ko is excluded.

Stock firmware extraction is not required for the initial source build because
the pinned Cooper vendor project supplies the historical proprietary payloads.
Stock firmware remains useful for independent blob-version and partition-map
verification.

This script does not flash or modify a phone. A generated OTA ZIP is not
considered release-ready until image sizes, recovery behavior and physical
GT-S5830 hardware tests pass.
EOF
