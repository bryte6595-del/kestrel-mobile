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

## Source revision pinning and historical evidence

The candidate source references have now been resolved to immutable Git commits for repeatable investigation:

- Platform manifest repository: `CM-Archive/android`
- Platform manifest branch: `gingerbread`
- Platform manifest commit observed: `190a9db7d6675f29e50e81b2640a0c805c0f42c6`
- Device tree repository: `LineageOS/android_device_samsung_cooper`
- Device tree branch: `gb-release-7.2`
- Device tree commit pinned in `device/manifests/cooper.xml`: `8e91f78ab783e6eeb8c62e4fb83750a5032134b7`

The platform repository describes itself as an archive of older CyanogenMod source and explicitly does not provide build instructions. Its `default.xml` is a multi-project manifest, not a single Android source repository. The branch is therefore a plausible historical source base, not a validated build recipe.

### Device-tree history evidence

The pinned device-tree commit history includes specific maintenance changes relevant to this handset:
- 2012-05-20: kernel and prebuilt-module update addressing sleep/wakeup problems reported when Wi-Fi was enabled.
- 2012-05-14: FM audio routing adjustment.
- 2012-05-04: Bluetooth power-on/off fix; accompanying kernel upgrade notes off-mode charging, sleep-of-death and USB tethering fixes, and removal of periodic page-cache dropping.

These commit messages are useful evidence that the tree evolved to address real device issues. They do not prove that the current checked-in kernel/modules work with the selected stock firmware or that all fixes are present in a reproducible source build.

### Reproducibility decision

The local cooper manifest fragment now pins the device-tree project to the immutable commit above instead of a moving branch name. The platform manifest commit is recorded here for provenance; the full platform manifest and all child project revisions still need to be frozen into a generated lock report before a release build.

## Kestrel application and product integration

The Kestrel source repository is pinned as a second project in `device/manifests/cooper.xml`:
- Repository: `bryte6595-del/kestrel-mobile`
- Checkout path: `vendor/kestrel`
- Pinned source commit: `8bb336c538aedd84ce29bbf6b976357959a5a4de`

This snapshot contains:
- `apps/KestrelHome`: Android 2.3/API 10 launcher source with a dynamic app list and a foreground-only clock refresh.
- `apps/KestrelNotes`: offline notes scratchpad using app-private SharedPreferences; it requests no network permission.
- `products/kestrel_cooper.mk`: product definition inheriting the candidate cooper device configuration, adding KestrelHome and KestrelNotes, and excluding selected nonessential applications.
- `products/AndroidProducts.mk`: product registration.

The Gingerbread platform manifest lists source projects for Phone, Contacts, Mms, DeskClock, Calendar, Calculator, FileManager, Music, Gallery, SoundRecorder, FM, Camera, Bluetooth and Settings. Kestrel's app inventory and inclusion policy are in `docs/CORE_APP_INVENTORY.md`.

These are source-level integrations only. The apps have not yet been compiled, the product makefile has not been exercised by the historical build system, and no ROM image has been generated. The product configuration inherits the candidate device tree, including its unresolved camera and partition configuration anomalies. Do not treat this as a validated product build.

## Offline stock-firmware blob extraction

The upstream cooper `extract-files.sh` uses `adb pull` from a running handset. Kestrel must not use that method because the project is being developed independently of the phone's current installation.

Kestrel now includes `scripts/extract-stock-blobs-offline.sh`. It accepts an already extracted stock `/system` directory, validates the complete file list from the historical cooper extraction script, copies the files into a private `vendor/samsung/cooper/proprietary` workspace and generates `cooper-vendor-blobs.mk`. It does not use ADB and does not flash or modify a handset.

The generated proprietary binaries are intentionally not stored in this public repository. They must be sourced from a verified, exact-model GT-S5830 stock firmware package and reviewed for redistribution restrictions. The script has not yet been run because no stock system image has been downloaded and verified.

## Additional device and firmware research

- Independent cooper hardware notes are recorded in `docs/COOPER_REFERENCE_AUDIT.md`. The external Donut port is used only as corroborating hardware evidence; its kernel, modules and Donut-specific patches are not adopted as Kestrel's Gingerbread base.
- The stock firmware research record now includes the Nigeria ECT listing for the same S5830JVKP2/S5830OJVKP1 build family as Kenya AFR/KEN. Neither archive has been downloaded or verified.
- The offline blob extractor excludes generic framework libraries and the duplicate `libOmxVidEnc.so` module from the upstream historical pull list. The remaining proprietary list is provisional pending inspection of a verified stock system image.

## Full platform manifest locking

The CM-Archive Gingerbread manifest uses a moving default branch name and several project-specific `master` overrides. The Kestrel device and product source pins are immutable, but the complete platform source set is not yet frozen.

Kestrel now includes `scripts/freeze-repo-manifest.sh` and `docs/SOURCE_LOCKING.md`. After a full repo sync, the script generates `manifests/gingerbread-lock.xml` using `repo manifest -r` and rejects projects that do not resolve to 40-character commit SHAs. No full lock file has been generated because the complete Android tree has not yet been synced.
