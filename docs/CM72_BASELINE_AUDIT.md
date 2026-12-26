# CM7.2 Cooper baseline and vendor recovery

## Why this baseline

Kestrel targets the Samsung Galaxy Ace GT-S5830 (cooper), not the GT-S5830i (cooperve). The historical CyanogenMod 7.2 Cooper tree is an exact-model Gingerbread/API 10 base. Its device tree is pinned at:

- Repository: https://github.com/CyanogenMod/android_device_samsung_cooper
- Branch: gb-release-7.2
- Commit: 8e91f78ab783e6eeb8c62e4fb83750a5032134b7

The tree includes Cooper-specific product configuration, init scripts, key layouts, audio, graphics, Bluetooth integration, camera shutter utility, recovery files and a device kernel prebuilt. Its BoardConfig uses MSM7K, ARMv6/VFP, Adreno 200, AR6000 Wi-Fi and Cooper partition definitions. The unmodified upstream BoardConfig sets USE_CAMERA_STUB := true. Kestrel's mandatory device patch changes this to false and selects the legacy Froyo-era Qualcomm camera service path, while a separate MSM7K patch builds the legacy camera HAL. That is a source integration candidate, not proof of working camera hardware.

## Vendor payload alternative found

A public historical GT-S5830 vendor repository is available:

- Repository: https://github.com/stu1705/android_samsung_vendor_cooper
- Branch: master
- Pinned commit: 9f923fef59aa3839f6ac21ceb8865b779f7c7344
- Vendor makefiles: cooper-vendor.mk and cooper-vendor-blobs.mk
- Payload directory: proprietary/

The checked tree contains non-empty payloads for:
- Samsung RIL: libsec-ril.so, libsecril-client.so, libril.so
- Camera stack: libcamera.so, libcamera_client.so, libcameraservice.so, liboemcamera.so, JPEG/ISP support libraries
- Qualcomm multimedia / OMX decoders and encoders
- Adreno 200 EGL/GLES libraries and firmware
- MSM7K GPS and lights HALs, sensors HAL
- Atheros AR6000 Wi-Fi kernel module and firmware
- Broadcom BCM2049 Bluetooth firmware and hostapd/GPS helper binaries

This removes the stock-firmware download as a hard blocker for the first source build. The vendor tree is already arranged at the path expected by the Cooper product makefiles: vendor/samsung/cooper. The new source audit checks the important files and makefile copy rules.

IMPORTANT: these are proprietary historical binaries in a third-party public repository. Kestrel references them as an external pinned dependency; it does not copy them into this repository or claim redistribution rights. Their presence is not proof that each binary matches every target ROM revision. Keep the source and blob provenance visible.

## Current integration issues

1. device_cooper.mk inherits the vendor makefile if present, so the pinned vendor project is now available at the expected path.
2. The upstream BoardConfig defaults to a camera stub. Kestrel's patch switches to the legacy Qualcomm camera path and builds the MSM7K HAL; both patches must apply and compile. The camera still needs physical preview, capture, autofocus and flash testing.
3. Kestrel now explicitly selects the separately built Cooper kernel at kernel/samsung/msm7x27/arch/arm/boot/zImage. The bootstrap builds it before the Android system build. A kernel patch changes CONFIG_LOCALVERSION to -perf-CL882825 to match the proprietary FSR, FSR-STL, sec_param and AR6000 module vermagic. The CIFS module is rebuilt from that same kernel; TUN is built in and the stale tun.ko is excluded. Ramdisk, partition-header and physical boot compatibility still require validation.
4. Kestrel now retains the Cooper autofocus/flash feature declarations and Camera app because the camera-stub switch is part of the mandatory patch set. If camera HAL compilation or device tests fail, those declarations must be removed again.
5. The historical vendor product makefile used PRODUCT_PACKAGES := and PRODUCT_COPY_FILES := mid-way through device inheritance, which erased accumulated CM7.2 packages and copy rules. Kestrel now applies a small vendor patch converting those assignments to append operations, then explicitly restores the essential Cooper packages. Device-tree Wi-Fi config expects /system/wifi/ar6000.ko; the vendor payload and makefile provide that path. This is a source-level consistency match, not a successful Wi-Fi test.
6. Four entries in the pinned vendor makefile (`qmuxd`, `wlan_mac`, `wlan_tool`, `wmiconfig`) are zero-byte placeholders. Kestrel filters those copy rules out. `qmuxd` is sourced from a second pinned Cooper vendor extraction; `wmiconfig` comes from a pinned Samsung GIO device tree built from AR6kSDK 3.0, the same SDK family identified in Cooper's AR6000 module. The unused `wlan_tool` service is removed because Cooper's Wi-Fi HAL loads AR6000 directly. Kestrel installs an original WLAN MAC helper, triggered only after `wlan.driver.status=ok`, using the RIL-provided `/data/.nvmac.info` address. The helper deliberately leaves the driver-provided address unchanged if no valid factory MAC is available.

## Next build gates

- Sync the pinned Gingerbread platform, Cooper device tree, vendor payload, kernel, and Kestrel source.
- Run scripts/audit-cooper-vendor.sh and scripts/audit-cooper-wifi-tools.sh against the pinned Cooper, qmuxd and GIO sources.
- Apply Cooper kernel/device/HAL/vendor/WLAN patches and run the idempotent patch applicability audit.
- Build the patched kernel first; the product points at its zImage and matching CIFS module.
- Resolve the camera stub and kernel substitution before producing a release image.
- Build baseline system and recovery images in a suitable large legacy build environment.
- Inspect image sizes against exact GT-S5830 partition capacities.
- Package a recovery ZIP only after update-script, file-list, signing, and recovery compatibility checks.
- Require a physical GT-S5830 boot test before describing the image as operational.

## What this does not claim

No complete Android ROM has been compiled, no recovery ZIP has been produced, and no physical phone has been tested. The kernel's module release string has been aligned with the proprietary modules, but the final kernel build and complete ROM still need to pass CI and a physical boot test. A successful Cooper kernel build is a prerequisite, not a substitute for those milestones.
