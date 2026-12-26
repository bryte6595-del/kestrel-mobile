#!/usr/bin/env bash
set -euo pipefail

DEVICE="${1:-}"
VENDOR="${2:-}"
fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "PASS: $1"; }
[[ -n "$DEVICE" && -d "$DEVICE" ]] || fail "usage: $0 COOPER_DEVICE_TREE COOPER_VENDOR_TREE"
[[ -n "$VENDOR" && -d "$VENDOR" ]] || fail "usage: $0 COOPER_DEVICE_TREE COOPER_VENDOR_TREE"

expected='vermagic=2.6.35.7-perf-CL882825 preempt mod_unload ARMv6'
modules=(
  "$DEVICE/prebuilt/modules/fsr.ko"
  "$DEVICE/prebuilt/modules/fsr_stl.ko"
  "$DEVICE/prebuilt/modules/sec_param.ko"
  "$VENDOR/proprietary/wifi/ar6000.ko"
)
for module in "${modules[@]}"; do
    [[ -s "$module" ]] || fail "missing Cooper boot-critical module: $module"
    strings "$module" | grep -Eq "^vermagic=2[.]6[.]35[.]7-perf-CL882825 preempt mod_unload ARMv6[[:space:]]*$" || fail "module vermagic mismatch: $module"
    echo "PASS: $(basename "$module") matches $expected"
done

echo "PASS: all retained proprietary Cooper kernel modules match the 2.6.35.7-perf-CL882825 ARMv6 ABI."
echo "NOTE: this validates vermagic only; runtime driver behavior still requires a physical GT-S5830."
