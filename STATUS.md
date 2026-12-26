# Project status

Last updated: 2026-12-26

## Verified source and component work

- [x] Exact target is Samsung Galaxy Ace GT-S5830 (cooper). GT-S5830i / cooperve is a different platform and is excluded.
- [x] KestrelHome, KestrelNotes and KestrelTorch Java sources compile against Android 2.3.3/API 10 stubs using JDK 8. This is Java/API compilation, not a complete APK/resource build.
- [x] KestrelTorch is a platform-signed API 10 system app targeting /dev/ledflash. The kernel driver hardening patch validates input and safely copies the userspace buffer.
- [x] Canonical CM7.2 Cooper device source is pinned: CyanogenMod/android_device_samsung_cooper, commit 8e91f78ab783e6eeb8c62e4fb83750a5032134b7.
- [x] Public historical Cooper vendor source is pinned: stu1705/android_samsung_vendor_cooper, commit 9f923fef59aa3839f6ac21ceb8865b779f7c7344. Its payload tree includes RIL, camera, OMX, Adreno 200, GPS, lights, sensors, AR6000 Wi-Fi and Bluetooth components. Stock firmware extraction is no longer a prerequisite for the first source build.
- [x] The vendor makefile's destructive PRODUCT_PACKAGES :=, PRODUCT_COPY_FILES := and DEVICE_PACKAGE_OVERLAYS := assignments are patched to append instead of erasing inherited CM7.2/device values.
- [x] Kestrel product explicitly retains Phone, Contacts, Mms, Settings, Browser, FileManager, Camera, Bluetooth, FM and Cooper hardware packages; the generic Torch app is replaced by KestrelTorch.
- [x] Legacy Qualcomm camera route is selected through the mandatory Cooper BoardConfig and MSM7K framework/HAL patches. The source path is assembled, but camera compilation and physical preview/capture/flash tests are still outstanding.
- [x] Cooper proprietary module ABI was inspected directly. FSR, FSR-STL, sec_param and AR6000 report vermagic: 2.6.35.7-perf-CL882825 preempt mod_unload ARMv6.
- [x] The kernel source candidate is 2.6.35.7 but its default localversion was -androidarmv6, which would reject those proprietary modules. Kestrel now patches CONFIG_LOCALVERSION to -perf-CL882825, rebuilds CIFS from the same kernel source, and excludes tun.ko because TUN is built into the selected config.
- [x] Kestrel product selects the newly built Cooper zImage and matching cifs.ko. The bootstrap now applies patches, builds the kernel/modules, audits vendor files and module vermagic, and freezes the source manifest before the Android build.
- [x] The local repo manifest pins the CM7.2 platform base, Cooper device tree, kernel, MSM7K HAL, Gingerbread camera framework, external vendor payloads and Kestrel integration source. It uses a separate kestrel-github remote to avoid colliding with the base manifest's github remote.

## CI state

- [x] Previous standalone Cooper kernel build produced a valid ARM zImage and 8 modules with no section mismatch warning. That first artifact used the kernel source's default localversion and is **not** the kernel selected for the current integrated product because its vermagic did not match the proprietary modules.
- [x] API 10 app compilation passed again in workflow run 51995512542.
- [x] Static source, vendor payload, camera patch applicability, idempotent patch orchestration and product Makefile tests passed in workflow run 51995512542.
- [ ] New shared kernel build script is being wired into CI. It must prove the patched module release string, zImage build, section-mismatch check and freshly built CIFS module before it is accepted.
- [ ] Draft integration PR: https://github.com/bryte6595-del/kestrel-mobile/pull/2

## Remaining ROM and device gates

- [ ] Complete the new kernel/module-compatible CI build.
- [ ] Sync the full pinned Gingerbread source tree in a suitable legacy build environment and freeze all project SHAs.
- [ ] Build APKs inside the exact Gingerbread tree and compile the MSM7K camera HAL.
- [ ] Verify proprietary binary dependencies against the selected framework/HAL/kernel revisions.
- [ ] Build system, recovery and OTA images; inspect contents and exact image sizes.
- [ ] Verify physical GT-S5830 partition sizes and recovery/rollback behavior.
- [ ] Test boot, telephony, SMS, Wi-Fi, Bluetooth, audio, camera, torch, GPS, sensors, charging, storage and sleep/wake on a physical GT-S5830.
- [ ] Record idle/load memory and battery behavior.

## Build-host constraint

The free standard GitHub-hosted runner has about 14 GB of workspace, while the full legacy Android source sync/build requires roughly 150 GB free space and a compatible Linux/JDK/Python/Make environment. GitHub Actions is used for source audits, API 10 compilation and standalone kernel builds, not for claiming a complete ROM build. No paid runner, external billable service or user's PC has been enabled.

## Firmware and vendor provenance

A verified Ghana-specific GT-S5830 stock firmware package has not been found. Regional firmware listings have not been downloaded, checksum-verified or inspected.

The pinned third-party Cooper vendor project supplies the initial proprietary payload set. These files remain an external dependency; Kestrel does not copy them into its repository or claim redistribution rights. Their vermagic has been checked, but their runtime compatibility and legal redistribution status are not established by that check.

## Safety decision

**Do not flash a release image yet.** No complete Android ROM or recovery ZIP has been produced, and no physical GT-S5830 has been tested. The kernel, module ABI, device product and vendor dependencies are now wired together, but the new integrated kernel build and full ROM build must pass before a release can be considered.
