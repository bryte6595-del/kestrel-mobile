#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ANDROID_TOP="${1:-}"
MODE="${2:-apply}"
fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "PASS: $1"; }

[[ -n "$ANDROID_TOP" && -d "$ANDROID_TOP" ]] || fail "usage: $0 ANDROID_TREE_ROOT [--check]"
if [[ "$MODE" == "--check" ]]; then
    CHECK_ONLY=1
elif [[ "$MODE" == "apply" ]]; then
    CHECK_ONLY=0
else
    fail "second argument must be --check or apply"
fi

DEVICE="$ANDROID_TOP/device/samsung/cooper"
KERNEL="$ANDROID_TOP/kernel/samsung/msm7x27"
PLATFORM="$ANDROID_TOP/hardware/msm7k"
FRAMEWORKS="$ANDROID_TOP/frameworks/base"
VENDOR="$ANDROID_TOP/vendor/samsung/cooper"
QMUXD_VENDOR="$ANDROID_TOP/vendor/samsung/cooper-qmuxd"
GIO_DEVICE="$ANDROID_TOP/device/samsung/gio"

require_revision() {
    local repo="$1" expected="$2" label="$3"
    [[ -d "$repo" ]] || fail "missing $label at $repo"
    local actual
    actual="$(git -C "$repo" rev-parse HEAD)"
    [[ "$actual" == "$expected" ]] || fail "$label revision mismatch: expected $expected, found $actual"
    pass "$label pinned revision"
}

apply_patch() {
    local repo="$1" patch="$2" label="$3"
    [[ -f "$patch" ]] || fail "missing patch $patch"
    if git -C "$repo" apply --reverse --check "$patch" >/dev/null 2>&1; then
        pass "$label already applied"
        return
    fi
    git -C "$repo" apply --check "$patch" || fail "$label does not apply cleanly"
    if [[ "$CHECK_ONLY" == "1" ]]; then
        pass "$label is applicable"
    else
        git -C "$repo" apply "$patch"
        pass "$label applied"
    fi
}

require_revision "$DEVICE" "8e91f78ab783e6eeb8c62e4fb83750a5032134b7" "Cooper device tree"
require_revision "$KERNEL" "e1efa8d7e72b8d980f94eff9c6e0376ac6178772" "Cooper kernel candidate"
require_revision "$PLATFORM" "3010bea5857a9b31bdf367e079c6ff00ce137158" "MSM7K hardware"
require_revision "$FRAMEWORKS" "aa02ad1445e33fd3c5c7dd7715d78c27f73f63fb" "Gingerbread frameworks"
require_revision "$VENDOR" "9f923fef59aa3839f6ac21ceb8865b779f7c7344" "Cooper proprietary vendor payloads"
require_revision "$QMUXD_VENDOR" "6b4e8db9ff2df1e551cabca962da8ac359e81bae" "alternate Cooper qmuxd payload"
require_revision "$GIO_DEVICE" "a1bd84a3f2b315780c7cf947d888ddbfd2b113e2" "AR6kSDK 3.0 wmiconfig payload"

grep -q 'BOARD_USE_FROYO_LIBCAMERA' "$FRAMEWORKS/services/camera/libcameraservice/Android.mk" || fail "framework camera compatibility flag is missing"
grep -q 'HAL_openCameraHardware(cameraId)' "$FRAMEWORKS/services/camera/libcameraservice/CameraService.cpp" || fail "framework legacy camera entry point is missing"
pass "Gingerbread framework supports the legacy Qualcomm camera HAL"

apply_patch "$DEVICE" "$ROOT/device/patches/0001-cooper-ledflash-permissions.patch" "Cooper LED-flash permissions"
apply_patch "$DEVICE" "$ROOT/device/patches/0002-cooper-enable-legacy-camera-hal.patch" "Cooper legacy camera BoardConfig"
apply_patch "$DEVICE" "$ROOT/device/patches/0003-cooper-wlan-mac-on-driver-ready.patch" "Cooper WLAN MAC helper trigger"

apply_patch "$KERNEL" "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" "Cooper LED-flash kernel hardening"
apply_patch "$KERNEL" "$ROOT/device/kernel/patches/0002-timeconst-modern-perl-compat.patch" "Legacy kernel Perl compatibility"
apply_patch "$KERNEL" "$ROOT/device/kernel/patches/0003-fix-cooper-lcd-probe-section-mismatch.patch" "Cooper LCD probe section lifetime fix"
apply_patch "$KERNEL" "$ROOT/device/kernel/patches/0004-match-cooper-module-vermagic.patch" "Cooper proprietary module vermagic match"

apply_patch "$PLATFORM" "$ROOT/platform/patches/0001-msm7k-build-legacy-camera-hal.patch" "MSM7K legacy camera HAL build"
apply_patch "$VENDOR" "$ROOT/device/vendor/patches/0001-preserve-inherited-product-values.patch" "Cooper vendor makefile inheritance fix"

echo
if [[ "$CHECK_ONLY" == "1" ]]; then
    echo "Patch preflight complete; no source files were changed."
else
    echo "All Kestrel Cooper device, kernel, camera HAL and vendor patches applied."
fi
echo "The Kestrel product selects the patched zImage and the matching freshly built CIFS module."
echo "The retained FSR/FSR-STL/sec_param/AR6000 modules are vermagic-matched; TUN is built in."
echo "No ROM was built and no phone was modified."
