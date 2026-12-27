#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-.}"
ROOT="$(cd "$ROOT" && pwd)"
ZIMAGE="$ROOT/arch/arm/boot/zImage"
VMLINUX="$ROOT/vmlinux"
CONFIG="$ROOT/kestrel.config"
BUILD_LOG="$ROOT/kestrel-kernel-build.log"

fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }
warn() { echo "WARN: $*"; }

for path in "$ZIMAGE" "$VMLINUX" "$CONFIG"; do
    [[ -s "$path" ]] || fail "required artifact missing or empty: $path"
done
command -v file >/dev/null
command -v strings >/dev/null
command -v readelf >/dev/null

file "$ZIMAGE" | grep -q 'ARM boot executable zImage' || fail "zImage is not identified as a 32-bit ARM Linux zImage"
readelf -h "$VMLINUX" | grep -q 'Class:.*ELF32' || fail "vmlinux is not ELF32"
readelf -h "$VMLINUX" | grep -q 'Machine:.*ARM' || fail "vmlinux is not ARM"
kernel_version="$(strings "$VMLINUX" | sed -n 's/^Linux version \([^ ]*\).*/\1/p' | head -n 1)"
[[ "$kernel_version" == "2.6.35.7-androidarmv6+" ]] || fail "unexpected kernel version: ${kernel_version:-not found}"
pass "ARM zImage and ARM EABI vmlinux identify kernel $kernel_version"

for option in CONFIG_MODULES CONFIG_WLAN CONFIG_MSM_CAMERA CONFIG_S5K4ECGX_COOPER CONFIG_MSM_CAMERA_FLASH; do
    grep -qx "$option=y" "$CONFIG" || fail "$option is not enabled in the retained config"
done
pass "required Cooper kernel configuration options are enabled"

mapfile -t modules < <(find "$ROOT" -type f -name '*.ko' -print | sort)
(( ${#modules[@]} > 0 )) || fail "no kernel modules were emitted"
for module in "${modules[@]}"; do
    vermagic="$(strings "$module" | sed -n 's/^vermagic=//p' | head -n 1)"
    [[ "$vermagic" == "$kernel_version "* ]] || fail "module vermagic mismatch: $module => ${vermagic:-missing}"
    readelf -h "$module" | grep -q 'Class:.*ELF32' || fail "module is not ELF32: $module"
    readelf -h "$module" | grep -q 'Machine:.*ARM' || fail "module is not ARM: $module"
done
pass "${#modules[@]} modules are ARM ELF32 and match kernel vermagic"

if [[ -s "$BUILD_LOG" ]]; then
    if grep -Eq 'Found [1-9][0-9]* section mismatch' "$BUILD_LOG"; then
        grep -n -B3 -A5 'section mismatch' "$BUILD_LOG" >&2 || true
        fail "kernel link reported section mismatches"
    fi
    pass "retained build log contains no section-mismatch report"
else
    warn "build log not supplied; section-mismatch status cannot be independently rechecked from this artifact"
fi

missing=()
for required in fsr.ko fsr_stl.ko sec_param.ko ath6kl.ko cfg80211.ko compat.ko; do
    if ! find "$ROOT" -type f -name "$required" -print -quit | grep -q .; then
        missing+=("$required")
    fi
done
if (( ${#missing[@]} > 0 )); then
    warn "device integration is incomplete; missing stock/backport modules: ${missing[*]}"
fi

sha256sum "$ZIMAGE"
echo "Kernel artifact audit passed. This is not a boot.img, ROM ZIP, or hardware certification."
