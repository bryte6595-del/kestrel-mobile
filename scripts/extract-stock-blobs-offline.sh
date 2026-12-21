#!/bin/sh
# Extract proprietary GT-S5830 files from an OFFLINE stock system partition.
# This script never uses adb and never accesses the connected/running phone.
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <extracted-stock-system-directory>" >&2
    exit 2
fi

SYSTEM_DIR=$(CDPATH= cd -- "$1" && pwd)
OUT_DIR=vendor/samsung/cooper
mkdir -p "$OUT_DIR"
OUT_DIR=$(CDPATH= cd -- "$OUT_DIR" && pwd)
PROP_DIR="$OUT_DIR/proprietary"

# Files listed by the historical cooper extraction script.
# Keep this list local: proprietary binaries must not be committed publicly.
# The device tree already supplies hostapd, egl.cfg and lights.cooper;
# do not generate duplicate destinations or ship an unused lights.msm7k HAL.
FILES='
lib/libril.so
lib/libsecril-client.so
lib/libsec-ril.so
lib/libdiag.so
bin/qmuxd
bin/rild
lib/libmm-adspsvc.so
lib/libOmxAacDec.so
lib/libOmxAacEnc.so
lib/libOmxAdpcmDec.so
lib/libOmxAmrDec.so
lib/libOmxAmrEnc.so
lib/libOmxAmrRtpDec.so
lib/libOmxAmrwbDec.so
lib/libOmxEvrcEnc.so
lib/libOmxEvrcDec.so
lib/libOmxEvrcHwDec.so
lib/libOmxH264Dec.so
lib/libOmxMp3Dec.so
lib/libOmxMpeg4Dec.so
lib/libOmxOn2Dec.so
lib/libOmxQcelp13Enc.so
lib/libOmxQcelpDec.so
lib/libOmxQcelpHwDec.so
lib/libOmxWmaDec.so
lib/libOmxWmvDec.so
lib/libomx_aacdec_sharedlibrary.so
lib/libomx_amrdec_sharedlibrary.so
lib/libomx_amrenc_sharedlibrary.so
lib/libomx_avcdec_sharedlibrary.so
lib/libomx_m4vdec_sharedlibrary.so
lib/libomx_mp3dec_sharedlibrary.so
lib/libomx_sharedlibrary.so
lib/liboemcamera.so
lib/libmmjpeg.so
lib/libmmipl.so
lib/libs3cjpeg.so
lib/libActionShot.so
lib/libarccamera.so
lib/libCaMotion.so
lib/libcaps.so
lib/libPanoraMax1.so
lib/libPlusMe.so
lib/libseccamera.so
lib/libseccameraadaptor.so
wifi/ar6000.ko
wifi/ath6k/AR6003/hw2.0/athtcmd_ram.bin
wifi/ath6k/AR6003/hw2.0/athwlan.bin.z77
wifi/ath6k/AR6003/hw2.0/bdata.SD31.bin
wifi/ath6k/AR6003/hw2.0/bdata.SD31.bin.04
wifi/ath6k/AR6003/hw2.0/data.patch.bin
wifi/ath6k/AR6003/hw2.0/otp.bin.z77
bin/wlan_mac
bin/wlan_tool
bin/wmiconfig
bin/BCM2049C0_003.001.031.0088.0094.hcd
lib/liba2dp.so
lib/libaudioeq.so
lib/hw/gps.msm7k.so
bin/gpsd
lib/hw/sensors.default.so
bin/memsicd
lib/libacc.so
lib/libaccelcal.so
lib/libaccsensorcal.so
lib/libaccsensorcaltest.so
lib/egl/libGLESv1_CM_adreno200.so
lib/egl/libq3dtools_adreno200.so
lib/egl/libEGL_adreno200.so
lib/egl/libGLESv2_adreno200.so
etc/firmware/yamato_pfp.fw
etc/firmware/yamato_pm4.fw
lib/libgsl.so
'

# Keep the stock HAL as an optional reference for comparison only. Kestrel builds
# the open MSM7K HAL, so do not install this file over the generated libcamera.so.
REFERENCE_FILES='
lib/libcamera.so
'

# Fail before copying anything if the supplied firmware is incomplete.
for rel in $FILES; do
    if [ ! -f "$SYSTEM_DIR/$rel" ]; then
        echo "MISSING: /system/$rel" >&2
        exit 1
    fi
done

# Copy into a private vendor workspace, preserving Android system paths.
for rel in $FILES; do
    mkdir -p "$PROP_DIR/$(dirname "$rel")"
    cp -p "$SYSTEM_DIR/$rel" "$PROP_DIR/$rel"
done

# Preserve optional stock HAL reference outside the installable copy list.
for rel in $REFERENCE_FILES; do
    if [ -f "$SYSTEM_DIR/$rel" ]; then
        mkdir -p "$PROP_DIR/reference"
        cp -p "$SYSTEM_DIR/$rel" "$PROP_DIR/reference/$(basename "$rel")"
        echo "REFERENCE ONLY: /system/$rel"
    fi
done

# Generate the proprietary copy rules consumed by device_cooper.mk.
MAKEFILE="$OUT_DIR/cooper-vendor-blobs.mk"
COUNT=$(printf '%s\n' "$FILES" | awk 'NF { n++ } END { print n+0 }')
{
    echo "# Generated from an offline stock GT-S5830 system image."
    echo "# Do not commit proprietary payloads without redistribution rights."
    echo "PRODUCT_COPY_FILES += \\"
    printf '%s\n' "$FILES" | awk -v count="$COUNT" '
        NF {
            n++
            line = "    vendor/samsung/cooper/proprietary/" $0 ":system/" $0
            if (n < count) print line " \\"
            else print line
        }'
} > "$MAKEFILE"

echo "Extracted $COUNT stock files into: $PROP_DIR"
echo "Generated vendor makefile: $MAKEFILE"
echo "Optional stock camera HAL reference is not installed by the generated makefile."
echo "No device was accessed and no firmware was flashed."
