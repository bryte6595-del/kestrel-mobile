#!/usr/bin/env bash
set -euo pipefail
VENDOR="${1:-}"
fail() { echo "FAIL: $1" >&2; exit 1; }
[[ -n "$VENDOR" && -d "$VENDOR" ]] || fail "usage: $0 PATH_TO_VENDOR_SAMSUNG_COOPER"
VENDOR="$(cd "$VENDOR" && pwd)"
required=(
  cooper-vendor.mk cooper-vendor-blobs.mk
  proprietary/lib/libsec-ril.so proprietary/lib/libsecril-client.so proprietary/lib/libril.so
  proprietary/lib/libcamera.so proprietary/lib/libcamera_client.so proprietary/lib/libcameraservice.so
  proprietary/lib/liboemcamera.so proprietary/lib/libOmxH264Dec.so
  proprietary/lib/egl/libEGL_adreno200.so proprietary/lib/egl/libGLESv1_CM_adreno200.so proprietary/lib/egl/libGLESv2_adreno200.so
  proprietary/lib/hw/gps.msm7k.so proprietary/lib/hw/lights.msm7k.so proprietary/lib/hw/sensors.default.so
  proprietary/wifi/ar6000.ko proprietary/ath6k/AR6003/hw2.0/athwlan.bin.z77
  proprietary/bin/BCM2049C0_003.001.031.0088.0094.hcd proprietary/bin/hostapd proprietary/bin/gpsd
  proprietary/etc/firmware/yamato_pfp.fw proprietary/etc/firmware/yamato_pm4.fw
)
for rel in "${required[@]}"; do
  [[ -s "$VENDOR/$rel" ]] || fail "missing or empty Cooper vendor payload: $rel"
done
grep -q 'cooper-vendor-blobs.mk' "$VENDOR/cooper-vendor.mk" || fail "vendor makefile does not inherit its blob list"
grep -q 'proprietary/lib/libcamera.so:system/lib/libcamera.so' "$VENDOR/cooper-vendor-blobs.mk" || fail "camera HAL blob copy rule missing"
grep -q 'proprietary/wifi/ar6000.ko:system/wifi/ar6000.ko' "$VENDOR/cooper-vendor-blobs.mk" || fail "AR6000 Wi-Fi module copy rule missing"
grep -q 'proprietary/lib/egl/libEGL_adreno200.so:system/lib/egl/libEGL_adreno200.so' "$VENDOR/cooper-vendor-blobs.mk" || fail "Adreno 200 EGL copy rule missing"
grep -q 'proprietary/lib/hw/gps.msm7k.so:system/lib/hw/gps.msm7k.so' "$VENDOR/cooper-vendor-blobs.mk" || fail "MSM7K GPS HAL copy rule missing"
while IFS= read -r rel; do
  case "$rel" in
    proprietary/bin/qmuxd|proprietary/bin/wlan_mac|proprietary/bin/wlan_tool|proprietary/bin/wmiconfig)
      # These are zero-byte placeholders in this vendor snapshot. Kestrel's
      # product filters them out and supplies audited alternatives or no copy.
      continue
      ;;
  esac
  [[ -s "$VENDOR/$rel" ]] || fail "vendor makefile references missing or empty payload: $rel"
done < <(grep -oE 'proprietary/[^:[:space:]\\]+' "$VENDOR/cooper-vendor-blobs.mk" | sort -u)
count="$(find "$VENDOR/proprietary" -type f -size +0c | wc -l)"
echo "PASS: $count non-empty proprietary payload files present."
echo "PASS: Cooper RIL, camera, OMX, Adreno 200, GPS, lights, sensors, AR6000 Wi-Fi and Bluetooth payloads found."
echo "NOTE: presence is not ABI or runtime compatibility proof; camera and radio require device tests."
