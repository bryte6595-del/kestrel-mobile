#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_TREE="${1:-}"
DEVICE_TREE="${2:-}"
PLATFORM_TREE="${3:-}"
FRAMEWORKS_TREE="${4:-}"
fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "PASS: $1"; }

[[ -n "$KERNEL_TREE" && -d "$KERNEL_TREE" ]] || fail "usage: $0 KERNEL_TREE DEVICE_TREE PLATFORM_TREE FRAMEWORKS_TREE"
[[ -n "$DEVICE_TREE" && -d "$DEVICE_TREE" ]] || fail "missing pinned Cooper device tree"
[[ -n "$PLATFORM_TREE" && -d "$PLATFORM_TREE" ]] || fail "missing pinned MSM7K hardware tree"
[[ -n "$FRAMEWORKS_TREE" && -d "$FRAMEWORKS_TREE" ]] || fail "missing pinned Gingerbread frameworks tree"

CONFIG="$KERNEL_TREE/arch/arm/configs/cyanogenmod_cooper_defconfig"
DRIVER="$KERNEL_TREE/drivers/media/video/msm/ledflash_cooper.c"
MAKEFILE="$KERNEL_TREE/drivers/media/video/msm/Makefile"

[[ -f "$CONFIG" && -f "$DRIVER" && -f "$MAKEFILE" ]] || fail "not the pinned Cooper kernel source layout"

grep -qx 'CONFIG_MSM_CAMERA=y' "$CONFIG" || fail "MSM camera framework is not enabled"
grep -qx 'CONFIG_S5K4ECGX_COOPER=y' "$CONFIG" || fail "Cooper S5K4ECGX sensor driver is not enabled"
grep -qx 'CONFIG_MSM_CAMERA_FLASH=y' "$CONFIG" || fail "MSM camera flash support is not enabled"
grep -qx '# CONFIG_MSM_CAMERA_V4L2 is not set' "$CONFIG" || fail "expected legacy non-V4L2 camera stack differs"
grep -q 'obj-$(CONFIG_S5K4ECGX_COOPER) += s5k4ecgx_cooper.o ledflash_cooper.o' "$MAKEFILE" || fail "Cooper sensor and LED flash objects are not wired into the kernel build"
grep -q 'CAM_FLASH_ENSET 1' "$DRIVER" || fail "LED flash enable GPIO definition changed"
grep -q 'CAM_FLASH_FLEN 2' "$DRIVER" || fail "LED flash strobe GPIO definition changed"
grep -q 'copy_from_user' "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" || fail "safe userspace-copy patch is missing"
grep -q 'mdelay(1)' "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" || fail "torch mode does not enforce the flash IC shutdown interval"
grep -q 'gpio_set_value(CAM_FLASH_FLEN, 0)' "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" || fail "torch mode does not force strobe enable low"
git -C "$KERNEL_TREE" apply --check "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" || fail "LED flash hardening patch does not apply cleanly"
git -C "$KERNEL_TREE" apply --check "$ROOT/device/kernel/patches/0003-fix-cooper-lcd-probe-section-mismatch.patch" || fail "Cooper LCD probe section-lifetime patch does not apply cleanly"
pass "Cooper sensor, flash driver and safe-write patch match the pinned kernel"

grep -q 'USE_CAMERA_STUB:= true' "$DEVICE_TREE/BoardConfig.mk" || fail "pinned Cooper BoardConfig baseline changed"
grep -q '#BOARD_USE_FROYO_LIBCAMERA := true' "$DEVICE_TREE/BoardConfig.mk" || fail "pinned Cooper camera flag baseline changed"
git -C "$DEVICE_TREE" apply --check "$ROOT/device/patches/0001-cooper-ledflash-permissions.patch" || fail "LED flash permission patch does not apply cleanly"
git -C "$DEVICE_TREE" apply --check "$ROOT/device/patches/0002-cooper-enable-legacy-camera-hal.patch" || fail "legacy camera BoardConfig patch does not apply cleanly"
pass "Cooper init permissions and legacy-camera BoardConfig patches match the pinned device tree"

CAMERA_MK="$PLATFORM_TREE/libcamera/Android.mk"
CAMERA_SRC="$PLATFORM_TREE/libcamera/QualcommCameraHardware.cpp"
FRAMEWORK_MK="$FRAMEWORKS_TREE/services/camera/libcameraservice/Android.mk"
CAMERA_SERVICE="$FRAMEWORKS_TREE/services/camera/libcameraservice/CameraService.cpp"
[[ -f "$CAMERA_MK" && -f "$CAMERA_SRC" && -f "$FRAMEWORK_MK" && -f "$CAMERA_SERVICE" ]] || fail "pinned Gingerbread camera HAL/framework source files are missing"
grep -q '^BUILD_OLD_LIBCAMERA:=' "$CAMERA_MK" || fail "expected legacy camera build switch changed"
grep -q 'liboemcamera.so' "$CAMERA_SRC" || fail "legacy Qualcomm HAL no longer loads liboemcamera.so"
grep -q 'HAL_openCameraHardware' "$CAMERA_SRC" || fail "legacy Qualcomm HAL entry point is missing"
grep -q 'BOARD_USE_FROYO_LIBCAMERA' "$FRAMEWORK_MK" || fail "Gingerbread framework lacks Froyo camera compatibility build flag"
grep -q 'HAL_openCameraHardware(cameraId)' "$CAMERA_SERVICE" || fail "Gingerbread camera service does not call the legacy HAL entry point"
git -C "$PLATFORM_TREE" apply --check "$ROOT/platform/patches/0001-msm7k-build-legacy-camera-hal.patch" || fail "legacy MSM7K camera HAL build patch does not apply cleanly"
pass "Gingerbread framework and MSM7K Qualcomm HAL provide a matching legacy camera route"

echo
echo "Cooper hardware source audit complete. This does not compile the kernel/HAL or test the physical camera or LED."
