#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KERNEL_TREE="${1:-}"
DEVICE_TREE="${2:-}"
fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "PASS: $1"; }

[[ -n "$KERNEL_TREE" && -d "$KERNEL_TREE" ]] || fail "usage: $0 KERNEL_TREE [DEVICE_TREE]"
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
grep -q 'copy_from_user' "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" || fail "kernel hardening patch is missing"
git -C "$KERNEL_TREE" apply --check "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" || fail "LED flash hardening patch does not apply cleanly"
pass "Cooper sensor, flash driver and safe-write patch match the pinned kernel"

if [[ -n "$DEVICE_TREE" ]]; then
  [[ -d "$DEVICE_TREE" && -f "$DEVICE_TREE/init.gt-s5830.rc" ]] || fail "invalid Cooper device tree path"
  grep -q 'chown root system /dev/ledflash' "$DEVICE_TREE/init.gt-s5830.rc" || fail "device init no longer assigns the LED flash node to system group"
  git -C "$DEVICE_TREE" apply --check "$ROOT/device/patches/0001-cooper-ledflash-permissions.patch" || fail "LED flash permission patch does not apply cleanly"
  pass "system-group LED flash permission patch matches the pinned device tree"
fi

echo
echo "Cooper hardware source audit complete. This does not compile the kernel or test the physical LED."
