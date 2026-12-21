# Candidate device-tree audit: GT-S5830 / cooper

Audit date: 2026-12-21

Repository: https://github.com/LineageOS/android_device_samsung_cooper
Branch: `gb-release-7.2`

**Disposition: candidate only. Do not build a release or flash using this tree unchanged.** This review found several configuration anomalies that require resolution against matching stock firmware and a known-working historical build.

## Identity and architecture

The tree's `BoardConfig.mk` declares:
- `TARGET_BOOTLOADER_BOARD_NAME := cooper`
- OTA assert devices `cooper,GT-S5830`
- `TARGET_BOARD_PLATFORM := msm7k`
- `TARGET_ARCH_VARIANT := armv6-vfp`
- `TARGET_CPU_ABI := armeabi-v6l`, secondary ABI `armeabi`
- Adreno 200 GPU
- AR6000 Wi-Fi driver
- BCM2049 FM radio
- BML boot/recovery devices and STL system/data/cache devices

These declarations match the expected family of the GT-S5830, but source declarations alone do not prove binary compatibility.

## Blocking anomalies found

### 1. Camera stub enabled

`BoardConfig.mk` sets `USE_CAMERA_STUB := true`. This is a major warning for a target expected to support its camera. It may be overridden by a vendor variant elsewhere, but that has not been demonstrated. Trace the complete make-variable inheritance and test camera service/HAL before treating camera support as present.

### 2. Implausible userdata image size

`BoardConfig.mk` sets `BOARD_USERDATAIMAGE_PARTITION_SIZE := 2147483648` (2 GiB). This is a build-time image-size setting, not evidence of a physical 2 GiB userdata partition. It is inconsistent enough with this generation of handset that it must be treated as a likely stale or generic value until proven otherwise. Do not use it to size or flash userdata.

### 3. Stale device comments and suspicious Bluetooth defines

`device_cooper.mk` describes itself as a build configuration for “sapphire hardware”, despite setting `PRODUCT_DEVICE := cooper` and `PRODUCT_MODEL := GT-S5830`. `BoardConfig.mk` also defines `HAS_BCM20780` while the same file separately declares BCM2049 FM. These may be inherited historical quirks, but they need source-history and hardware validation.

### 4. Repeated and potentially conflicting product configuration

The product makefile lists `FM` twice and assigns `ro.media.dec.jpeg.memcap` twice (10,000,000 and 20,000,000). The later property may override the earlier one. Remove duplicates only after determining the intended values from a known-good baseline.

### 5. Camera feature declarations do not settle implementation

The product makefile copies camera autofocus and flash-autofocus feature declarations while the board config enables a camera stub. Feature XML can advertise hardware capabilities without proving the camera HAL works. Validate the actual HAL and camera service, not just permission XML.

### 6. Wi-Fi is a proprietary AR6000/AR6003 stack

The historical Cooper extraction list identifies:
- system/wifi/ar6000.ko
- AR6003 firmware and calibration payloads under wifi/ath6k/AR6003/hw2.0
- wlan_mac, wlan_tool and wmiconfig userspace tools

The device init script defines wlan_tool and wlan_mac services. The reference
kernel defconfigs inspected so far disable CONFIG_ATH6K_LEGACY, so do not
replace this stack with an unrelated in-tree ath6kl driver. The exact
ar6000.ko module ABI must be checked against the selected kernel using the
stock module's vermagic and symbol dependencies. Kestrel's offline extractor
includes the proprietary driver, firmware and tools, but they have not yet
been extracted from a verified stock archive.

The historical tree also copies hostapd and egl.cfg from vendor payloads,
while device_cooper.mk already supplies its own hostapd and egl.cfg. Kestrel's
extractor intentionally omits those duplicate destinations. It also omits
the unused lights.msm7k HAL because the product builds lights.cooper.

## Partition information: do not over-interpret

The candidate `recovery.fstab` maps:
- system: `/dev/block/stl12`
- data: `/dev/block/stl13`
- cache: `/dev/block/stl14`
- boot/recovery: BML aliases

The board config specifies 8 MiB boot and recovery image sizes and a 512 MiB system image size. These are build values, not verified physical partition capacities. The 2 GiB userdata value is especially unsuitable as a physical-partition assumption. Obtain actual sizes from a verified PIT/partition table or a documented stock-device map before any image is packaged for installation.

## Kestrel engineering decision

- Keep this tree as a source reference, not a trusted release base.
- Audit the complete branch history and all inherited makefiles.
- Cross-check all partition sizes against a GT-S5830 PIT or equivalent verified stock layout.
- Resolve the camera-stub setting and Bluetooth chipset defines.
- Compare kernel, modules, init scripts and proprietary library expectations with the exact stock firmware.
- Do not copy proprietary blobs from a different model or from the user's currently installed CyanogenMod ROM.
- Do not flash any image based on these unverified values.

## Files inspected

- `BoardConfig.mk`
- `device_cooper.mk`
- `AndroidProducts.mk`
- `recovery.fstab`
- `ReadMe`
- `Android.mk`

This audit is static source inspection only. No compilation or physical-device test has been performed.
