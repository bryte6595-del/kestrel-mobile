#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ANDROID_TOP="${1:-}"
fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "PASS: $1"; }

[[ -n "$ANDROID_TOP" && -d "$ANDROID_TOP" ]] || fail "usage: $0 ANDROID_SOURCE_ROOT"
ANDROID_TOP="$(cd "$ANDROID_TOP" && pwd)"
KERNEL="$ANDROID_TOP/kernel/samsung/msm7x27"
[[ -d "$KERNEL" ]] || fail "missing pinned Cooper kernel source at $KERNEL"

TOOLCHAIN_BIN="${CROSS_COMPILE_BIN:-$ANDROID_TOP/prebuilt/linux-x86/toolchain/arm-eabi-4.4.3/bin}"
if [[ ! -x "$TOOLCHAIN_BIN/arm-eabi-gcc" ]]; then
    TOOLCHAIN_DIR="${RUNNER_TEMP:-${TMPDIR:-/tmp}}/kestrel-arm-eabi-4.4.3"
    TOOLCHAIN_BIN="$TOOLCHAIN_DIR/bin"
    if [[ ! -x "$TOOLCHAIN_BIN/arm-eabi-gcc" ]]; then
        url="https://android.googlesource.com/platform/prebuilt/+archive/6c89c6601a699707500003b782406482c4c3050b/linux-x86/toolchain/arm-eabi-4.4.3.tar.gz"
        mkdir -p "$TOOLCHAIN_DIR"
        archive="$TOOLCHAIN_DIR/toolchain.tar.gz"
        echo "Downloading pinned Android ARM EABI 4.4.3 toolchain..."
        curl --fail --location --retry 3 "$url" --output "$archive"
        tar -xzf "$archive" -C "$TOOLCHAIN_DIR"
        rm -f "$archive"
    fi
fi
[[ -x "$TOOLCHAIN_BIN/arm-eabi-gcc" ]] || fail "Android ARM EABI 4.4.3 compiler is unavailable"
export PATH="$TOOLCHAIN_BIN:$PATH"
export ARCH=arm
export SUBARCH=arm
export CROSS_COMPILE=arm-eabi-
# Suppress the dirty-tree plus suffix; proprietary modules require an exact release.
export LOCALVERSION=
pass "Android ARM EABI 4.4.3 toolchain"

apply_kernel_patch() {
    local patch="$1"
    [[ -f "$patch" ]] || fail "missing kernel patch $patch"
    if git -C "$KERNEL" apply --reverse --check "$patch" >/dev/null 2>&1; then
        pass "$(basename "$patch") already applied"
    else
        git -C "$KERNEL" apply --check "$patch" || fail "$(basename "$patch") does not apply"
        git -C "$KERNEL" apply "$patch"
        pass "$(basename "$patch") applied"
    fi
}

for patch in \
    "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" \
    "$ROOT/device/kernel/patches/0002-timeconst-modern-perl-compat.patch" \
    "$ROOT/device/kernel/patches/0003-fix-cooper-lcd-probe-section-mismatch.patch" \
    "$ROOT/device/kernel/patches/0004-match-cooper-module-vermagic.patch"; do
    apply_kernel_patch "$patch"
done

make -C "$KERNEL" ARCH=arm LOCALVERSION= cyanogenmod_cooper_defconfig
grep -q '^CONFIG_LOCALVERSION="-perf-CL882825"
pass "Cooper defconfig matches 2.6.35.7-perf-CL882825"

KERNEL_JOBS="${KERNEL_JOBS:-2}"
KERNEL_BUILD_LOG="${KERNEL_BUILD_LOG:-$ANDROID_TOP/.kestrel-cooper-kernel-zimage.log}"
set -o pipefail
make -C "$KERNEL" ARCH=arm LOCALVERSION= CROSS_COMPILE="$CROSS_COMPILE" CONFIG_DEBUG_SECTION_MISMATCH=y V=1 -j"$KERNEL_JOBS" zImage 2>&1 | tee "$KERNEL_BUILD_LOG"
if grep -Eq 'Found [1-9][0-9]* section mismatch' "$KERNEL_BUILD_LOG"; then
    echo "ERROR: Cooper kernel contains section mismatches; refusing to continue." >&2
    grep -n -B3 -A5 'section mismatch' "$KERNEL_BUILD_LOG" || true
    exit 1
fi
[[ -s "$KERNEL/arch/arm/boot/zImage" ]] || fail "kernel zImage was not produced"
grep -q '2.6.35.7-perf-CL882825' "$KERNEL/include/generated/utsrelease.h" || fail "kernel UTS release does not match Cooper proprietary modules"
file "$KERNEL/arch/arm/boot/zImage"
pass "Cooper zImage built without section mismatch warnings"

make -C "$KERNEL" ARCH=arm LOCALVERSION= CROSS_COMPILE="$CROSS_COMPILE" CONFIG_DEBUG_SECTION_MISMATCH=y -j"$KERNEL_JOBS" modules
cp "$KERNEL/.config" "$KERNEL/kestrel.config"
[[ -s "$KERNEL/fs/cifs/cifs.ko" ]] || fail "matching CIFS module was not built"
strings "$KERNEL/fs/cifs/cifs.ko" | grep -Fq 'vermagic=2.6.35.7-perf-CL882825 preempt mod_unload ARMv6' || fail "new CIFS module vermagic does not match the Cooper module ABI"
pass "CIFS module vermagic matches the stock Cooper FSR/AR6000 module ABI"

echo "Cooper kernel build complete:"
echo "  zImage: $KERNEL/arch/arm/boot/zImage"
echo "  cifs.ko: $KERNEL/fs/cifs/cifs.ko"
echo "  build log: $KERNEL_BUILD_LOG"
echo "Use the Kestrel product definition to package this zImage and matching CIFS module."
 "$KERNEL/.config" || fail "Cooper config does not match the proprietary module release suffix"
grep -q '^# CONFIG_LOCALVERSION_AUTO is not set
pass "Cooper defconfig matches 2.6.35.7-perf-CL882825"

KERNEL_JOBS="${KERNEL_JOBS:-2}"
KERNEL_BUILD_LOG="${KERNEL_BUILD_LOG:-$ANDROID_TOP/.kestrel-cooper-kernel-zimage.log}"
set -o pipefail
make -C "$KERNEL" ARCH=arm CROSS_COMPILE="$CROSS_COMPILE" CONFIG_DEBUG_SECTION_MISMATCH=y V=1 -j"$KERNEL_JOBS" zImage 2>&1 | tee "$KERNEL_BUILD_LOG"
if grep -Eq 'Found [1-9][0-9]* section mismatch' "$KERNEL_BUILD_LOG"; then
    echo "ERROR: Cooper kernel contains section mismatches; refusing to continue." >&2
    grep -n -B3 -A5 'section mismatch' "$KERNEL_BUILD_LOG" || true
    exit 1
fi
[[ -s "$KERNEL/arch/arm/boot/zImage" ]] || fail "kernel zImage was not produced"
grep -q '2.6.35.7-perf-CL882825' "$KERNEL/include/generated/utsrelease.h" || fail "kernel UTS release does not match Cooper proprietary modules"
file "$KERNEL/arch/arm/boot/zImage"
pass "Cooper zImage built without section mismatch warnings"

make -C "$KERNEL" ARCH=arm CROSS_COMPILE="$CROSS_COMPILE" CONFIG_DEBUG_SECTION_MISMATCH=y -j"$KERNEL_JOBS" modules
cp "$KERNEL/.config" "$KERNEL/kestrel.config"
[[ -s "$KERNEL/fs/cifs/cifs.ko" ]] || fail "matching CIFS module was not built"
strings "$KERNEL/fs/cifs/cifs.ko" | grep -Fq 'vermagic=2.6.35.7-perf-CL882825 preempt mod_unload ARMv6' || fail "new CIFS module vermagic does not match the Cooper module ABI"
pass "CIFS module vermagic matches the stock Cooper FSR/AR6000 module ABI"

echo "Cooper kernel build complete:"
echo "  zImage: $KERNEL/arch/arm/boot/zImage"
echo "  cifs.ko: $KERNEL/fs/cifs/cifs.ko"
echo "  build log: $KERNEL_BUILD_LOG"
echo "Use the Kestrel product definition to package this zImage and matching CIFS module."
 "$KERNEL/.config" || fail "Cooper config enables automatic SCM version suffixes"
pass "Cooper defconfig matches 2.6.35.7-perf-CL882825"

KERNEL_JOBS="${KERNEL_JOBS:-2}"
KERNEL_BUILD_LOG="${KERNEL_BUILD_LOG:-$ANDROID_TOP/.kestrel-cooper-kernel-zimage.log}"
set -o pipefail
make -C "$KERNEL" ARCH=arm CROSS_COMPILE="$CROSS_COMPILE" CONFIG_DEBUG_SECTION_MISMATCH=y V=1 -j"$KERNEL_JOBS" zImage 2>&1 | tee "$KERNEL_BUILD_LOG"
if grep -Eq 'Found [1-9][0-9]* section mismatch' "$KERNEL_BUILD_LOG"; then
    echo "ERROR: Cooper kernel contains section mismatches; refusing to continue." >&2
    grep -n -B3 -A5 'section mismatch' "$KERNEL_BUILD_LOG" || true
    exit 1
fi
[[ -s "$KERNEL/arch/arm/boot/zImage" ]] || fail "kernel zImage was not produced"
grep -q '2.6.35.7-perf-CL882825' "$KERNEL/include/generated/utsrelease.h" || fail "kernel UTS release does not match Cooper proprietary modules"
file "$KERNEL/arch/arm/boot/zImage"
pass "Cooper zImage built without section mismatch warnings"

make -C "$KERNEL" ARCH=arm CROSS_COMPILE="$CROSS_COMPILE" CONFIG_DEBUG_SECTION_MISMATCH=y -j"$KERNEL_JOBS" modules
cp "$KERNEL/.config" "$KERNEL/kestrel.config"
[[ -s "$KERNEL/fs/cifs/cifs.ko" ]] || fail "matching CIFS module was not built"
strings "$KERNEL/fs/cifs/cifs.ko" | grep -Fq 'vermagic=2.6.35.7-perf-CL882825 preempt mod_unload ARMv6' || fail "new CIFS module vermagic does not match the Cooper module ABI"
pass "CIFS module vermagic matches the stock Cooper FSR/AR6000 module ABI"

echo "Cooper kernel build complete:"
echo "  zImage: $KERNEL/arch/arm/boot/zImage"
echo "  cifs.ko: $KERNEL/fs/cifs/cifs.ko"
echo "  build log: $KERNEL_BUILD_LOG"
echo "Use the Kestrel product definition to package this zImage and matching CIFS module."
