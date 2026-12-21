# Source provenance and audit requirements

This document records candidate sources and findings, not an assertion that they are safe to flash.

## Candidate device configuration

- Repository: https://github.com/LineageOS/android_device_samsung_cooper
- Branch: `gb-release-7.2`
- Expected device identity: `cooper` / Samsung GT-S5830
- Repository root visibly contains `BoardConfig.mk`, `device_cooper.mk`, `AndroidProducts.mk`, `recovery.fstab`, `extract-files.sh`, kernel and recovery-kernel prebuilts, hardware-specific libraries and firmware directories.

### Findings from source inspection

- `BoardConfig.mk` specifies `TARGET_BOARD_PLATFORM := msm7k`, `TARGET_ARCH_VARIANT := armv6-vfp`, `TARGET_CPU_ABI := armeabi-v6l`, Adreno 200, BCM2049 FM and AR6000 Wi-Fi.
- It sets boot and recovery image partition sizes to 8 MiB each.
- It sets `BOARD_SYSTEMIMAGE_PARTITION_SIZE := 536870912` (512 MiB). This is a build configuration value, **not proof** that the phone's physical system partition is 512 MiB.
- `recovery.fstab` maps system to `/dev/block/stl12`, data to `/dev/block/stl13`, cache to `/dev/block/stl14`, boot to BML boot and recovery to BML recovery.
- `device_cooper.mk` copies numerous device-specific modules and files and expects a device kernel prebuilt.
- The device product makefile contains a stale comment referring to "sapphire hardware"; this is a documentation defect to investigate, not proof of a wrong target.
- The historical `extract-files.sh` uses `adb pull` against `/system` on a connected running phone. It is **not acceptable as the Kestrel extraction procedure**, because Kestrel must not depend on the currently installed CyanogenMod ROM.

Source pages inspected:
- https://github.com/LineageOS/android_device_samsung_cooper/tree/gb-release-7.2
- https://github.com/LineageOS/android_device_samsung_cooper/blob/gb-release-7.2/BoardConfig.mk
- https://github.com/LineageOS/android_device_samsung_cooper/blob/gb-release-7.2/device_cooper.mk
- https://github.com/LineageOS/android_device_samsung_cooper/blob/gb-release-7.2/recovery.fstab
- https://github.com/LineageOS/android_device_samsung_cooper/blob/gb-release-7.2/extract-files.sh

## Candidate platform source

- Repository: https://github.com/CM-Archive/android
- Candidate branch: `gingerbread`

This is a historical source candidate. Its exact manifest, repository revisions, build prerequisites and compatibility with the candidate device tree must be established before a build is attempted.

## Proprietary components

The device tree references proprietary radio, camera, graphics, GPS, sensor, Wi-Fi, Bluetooth and media components. Some are pulled by the historical extraction script from a running phone's `/system`.

**Kestrel policy:** do not use the current CyanogenMod installation as the source of truth. Obtain a legally sourced, exact-model GT-S5830 stock firmware package; identify its region/build and checksum; inspect its system image and extract only required files from that image. If a needed component is absent from the stock package, record that gap and research a verified matching source. Do not substitute files from GT-S5830i / `cooperve`.

Do not commit proprietary files unless redistribution rights are clear. Record:
- exact firmware package name, region/build and checksum;
- exact handset model compatibility;
- extraction tool and command;
- resulting file paths and checksums;
- license or redistribution status.

## Kernel

The historical device tree may refer to a prebuilt kernel and recovery kernel. Do not substitute a kernel from a different Android release or device variant without a source-level compatibility audit. Confirm kernel configuration, modules, ramdisk expectations and image size constraints.

## Partition layout

The historical 512 MiB system image setting must not be trusted as the physical partition size. The recovery fstab identifies BML/STL partition devices, but physical capacities still need verification from matching stock firmware or a verified device report. Confirm boot, recovery, system, cache, data and radio-related partitions before defining image limits.

## Required provenance record

Every release candidate must include a machine-readable source revision list, toolchain versions, build logs, image checksums and test results.
