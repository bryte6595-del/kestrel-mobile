#!/usr/bin/env bash
set -euo pipefail

DEVICE="${1:-}"
VENDOR="${2:-}"
QMUXD_VENDOR="${3:-}"
GIO_DEVICE="${4:-}"
ROOT="${5:-}"
fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "PASS: $1"; }

[[ -d "$DEVICE" && -d "$VENDOR" && -d "$QMUXD_VENDOR" && -d "$GIO_DEVICE" && -d "$ROOT" ]] || fail "usage: $0 COOPER_DEVICE COOPER_VENDOR QMUXD_VENDOR GIO_DEVICE KESTREL_ROOT"

QMUXD="$QMUXD_VENDOR/proprietary/qmuxd"
WMICONFIG="$GIO_DEVICE/prebuilt/wmiconfig"
WLAN_MAC="$ROOT/device/wifi/wlan_mac"

[[ -s "$QMUXD" ]] || fail "alternate Cooper qmuxd payload is missing"
file "$QMUXD" | grep -Eq 'ELF 32-bit LSB.*ARM' || fail "alternate qmuxd is not a 32-bit ARM executable"
[[ -s "$VENDOR/proprietary/lib/libdiag.so" ]] || fail "qmuxd runtime dependency libdiag.so is missing from Cooper vendor payloads"
strings "$QMUXD" | grep -Fq "libdiag.so" || fail "qmuxd does not match the expected Cooper diagnostic library dependency"
strings "$QMUXD" | grep -Fq "/data/radio/qmux_connect_socket" || fail "qmuxd socket contract differs from Cooper init"
grep -q "mkdir /data/radio 0770 radio radio" "$DEVICE/init.gt-s5830.rc" || fail "Cooper init does not prepare the QMUX socket directory"
pass "qmuxd alternative is ARM and its diagnostic/socket dependencies are present"

[[ -s "$WMICONFIG" ]] || fail "AR6kSDK 3.0 wmiconfig payload is missing"
file "$WMICONFIG" | grep -Eq 'ELF 32-bit LSB.*ARM' || fail "wmiconfig is not a 32-bit ARM executable"
strings "$VENDOR/proprietary/wifi/ar6000.ko" | grep -Fq 'AR6kSDK.3.0' || fail "Cooper AR6000 module is not from AR6kSDK 3.0"
strings "$WMICONFIG" | grep -Fq 'AR6kSDK.3.0' || fail "wmiconfig is not from AR6kSDK 3.0"
pass "wmiconfig matches the AR6kSDK 3.0 family used by Cooper AR6000"

[[ -s "$WLAN_MAC" ]] || fail "Kestrel WLAN MAC helper is missing"
sh -n "$WLAN_MAC" || fail "Kestrel WLAN MAC helper has invalid shell syntax"
grep -q '/data/.nvmac.info' "$WLAN_MAC" || fail "WLAN MAC helper does not use the Samsung RIL MAC handoff"
grep -q 'ifconfig wlan0 hw ether' "$WLAN_MAC" || fail "WLAN MAC helper does not configure wlan0"
grep -q 'LOCAL_MODULE := wlan_mac' "$ROOT/device/wifi/Android.mk" || fail "wlan_mac is not declared as an Android executable module"
grep -q 'LOCAL_MODULE_CLASS := EXECUTABLES' "$ROOT/device/wifi/Android.mk" || fail "wlan_mac module is not installed as an executable"
grep -q 'on property:wlan.driver.status=ok' "$ROOT/device/patches/0003-cooper-wlan-mac-on-driver-ready.patch" || fail "init does not trigger the MAC helper after AR6000 is ready"
grep -q '^-service wlan_tool' "$ROOT/device/patches/0003-cooper-wlan-mac-on-driver-ready.patch" || fail "unused empty wlan_tool init service is not removed"
! grep -q '^+service wlan_tool' "$ROOT/device/patches/0003-cooper-wlan-mac-on-driver-ready.patch" || fail "empty wlan_tool init service was reintroduced"
pass "Kestrel WLAN MAC helper and init trigger are present"

PRODUCT="$ROOT/products/kestrel_cooper.mk"
for placeholder in qmuxd wlan_mac wlan_tool wmiconfig; do
    grep -q "vendor/samsung/cooper/proprietary/bin/$placeholder:system/bin/$placeholder" "$PRODUCT" || fail "product does not filter the empty vendor $placeholder placeholder"
done
grep -q 'vendor/samsung/cooper-qmuxd/proprietary/qmuxd:system/bin/qmuxd' "$PRODUCT" || fail "product does not use alternate qmuxd"
grep -q 'device/samsung/gio/prebuilt/wmiconfig:system/bin/wmiconfig' "$PRODUCT" || fail "product does not use compatible wmiconfig"
grep -q 'PRODUCT_PACKAGES.*wlan_mac\|    wlan_mac' "$PRODUCT" || fail "product does not install Kestrel wlan_mac helper"
copy_rules="$(sed -n '/^PRODUCT_COPY_FILES +=/,$p' "$PRODUCT")"
! printf '%s\\n' "$copy_rules" | grep -q 'wlan_tool:system/bin/wlan_tool' || fail "product still packages the empty wlan_tool placeholder"
pass "Kestrel product replaces empty Cooper Wi-Fi/radio placeholders"

echo "PASS: alternate Cooper radio/Wi-Fi payload audit complete."
