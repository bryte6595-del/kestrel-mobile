# Additional cooper reference audit

Research date: 2026-12-21

A separate 2026 project, `pukikiko/retro-android-ports`, documents a boot-verified AOSP Donut 1.6 port for Samsung Galaxy Ace GT-S5830/L/T. It is not a Kestrel base and its Donut-specific patches must not be copied into the Gingerbread build without analysis. It is useful as independent, recent evidence about the physical device.

Reference links:
- Project: https://github.com/pukikiko/retro-android-ports
- Cooper quirks / hardware notes: https://github.com/pukikiko/retro-android-ports/blob/main/docs/devices/cooper/quirks.md
- Cooper Donut device configuration: https://github.com/pukikiko/retro-android-ports/tree/main/devices/cooper/donut
- Donut build guide: https://github.com/pukikiko/retro-android-ports/blob/main/docs/advanced/build/donut.md

## Findings useful to Kestrel

1. The project identifies GT-S5830/L/T as `cooper` and explicitly excludes GT-S5830i/`cooperve`. This independently supports keeping the device target exact.
2. It reports Samsung BML/STL storage, with boot and recovery on BML and system/data/cache on STL. Its documentation identifies `bml8` as the 8 MiB boot partition and `bml9` as recovery; `stl12`, `stl13`, and `stl14` map to system, data, and cache.
3. It reports that raw writes to BML did not persist in its live tests and uses an erase-then-flash method followed by readback verification. Kestrel must not write or package raw BML operations until its own recovery compatibility and exact commands are independently validated.
4. It reports that proprietary FSR/STL modules are required to expose the NAND BML/STL devices, and that kernel modules must match the exact kernel build. This reinforces that Kestrel cannot mix arbitrary kernel and module prebuilts.
5. Its tested Donut kernel and storage bring-up differ from Kestrel's Gingerbread baseline. The project reports hardware-specific issues with the legacy `ar6000.ko` Wi-Fi stack and instead experiments with a different ath6kl/cfg80211 stack. This is a warning, not a validated Gingerbread Wi-Fi replacement.

## Partition-size status

This reference confirms partition device names and the 8 MiB boot size, but it does not provide verified byte sizes for system/data/cache in the material inspected. Kestrel's inherited `BOARD_SYSTEMIMAGE_PARTITION_SIZE := 536870912` and `BOARD_USERDATAIMAGE_PARTITION_SIZE := 2147483648` remain unverified build parameters, not confirmed physical partition sizes.

No partition size should be treated as release-safe until the exact stock GT-S5830 PIT / partition table or equivalent trusted raw partition metadata is obtained and checked.

## Blob extraction correction

The historical Gingerbread device-tree extraction list includes generic Android framework libraries (`libcamera.so`, `libcamera_client.so`, `libcameraservice.so`) and `libOmxVidEnc.so`, which is also named as a platform build package in the device product makefile. Kestrel's offline extractor deliberately excludes these entries to avoid replacing platform-owned libraries or creating a duplicate package destination. The remaining proprietary list is still provisional and must be checked against the exact extracted stock image and actual linker dependencies.
