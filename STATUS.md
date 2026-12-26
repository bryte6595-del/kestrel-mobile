# Project status

Last updated: 2026-12-26

## Verified engineering results

- [x] Exact target fixed as Samsung Galaxy Ace GT-S5830, codename cooper. GT-S5830i / cooperve is a different hardware platform and is excluded.
- [x] KestrelHome, KestrelNotes and KestrelTorch source exists and compiles against Android 2.3.3/API 10 stubs using JDK 8. This is Java/API compilation, not a complete APK/resource build.
- [x] KestrelTorch is a platform-signed API 10 system app targeting /dev/ledflash. Its driver patch safely copies userspace input, accepts only 0/1, resets both GPIOs and sequences continuous mode.
- [x] Cooper init permissions patch grants the system UID controlled access to /dev/ledflash.
- [x] A fresh Cooper kernel build completed on GitHub Actions using the pinned Android ARM EABI GCC 4.4.3 toolchain. The workflow built zImage, System.map, vmlinux and 8 kernel modules. The verbose link log passed the explicit section-mismatch rejection check. Artifact: https://github.com/bryte6595-del/kestrel-mobile/actions/runs/51993247624/artifacts/17929902544 (48,912,719 bytes; expires 2027-01-09). This is a kernel artifact, not a boot image or ROM.
- [x] API 10 app compilation, static checks and Cooper kernel build all passed in workflow run 51993247624.
- [x] Canonical CM7.2 device source located and pinned: CyanogenMod/android_device_samsung_cooper, branch gb-release-7.2, commit 8e91f78ab783e6eeb8c62e4fb83750a5032134b7.
- [x] Public historical Cooper vendor tree located and pinned: stu1705/android_samsung_vendor_cooper, commit 9f923fef59aa3839f6ac21ceb8865b779f7c7344. Its source tree contains RIL, camera, OMX, Adreno 200, GPS, lights, sensors, AR6000 Wi-Fi, Bluetooth firmware and helper binaries. This removes the stock-firmware download as a blocker for the first source build; the blobs remain proprietary and are referenced as an external dependency, not copied into Kestrel.
- [x] Vendor makefile ordering bug identified: its PRODUCT_PACKAGES :=, PRODUCT_COPY_FILES := and DEVICE_PACKAGE_OVERLAYS := assignments erased inherited Gingerbread/device configuration. Kestrel now patches these to append operations.
- [x] Kestrel product now explicitly retains essential phone, contacts, SMS, settings, browser, file manager, camera, Bluetooth, FM, Cooper graphics/audio/sensor modules and Kestrel apps, while removing the duplicate generic Torch and nonessential CM extras.
- [x] Legacy camera source route is now selected by the mandatory Cooper BoardConfig patch, with the MSM7K HAL build patch and pinned vendor camera libraries. This is a source integration candidate only; it has not been compiled inside a complete Android tree or tested on the phone.
- [x] Local repo manifest pins the CM7.2 platform base, canonical Cooper device tree, kernel source, MSM7K HAL, Gingerbread camera framework, external Cooper vendor payloads and Kestrel source. It uses a separate kestrel-github remote to avoid colliding with the base manifest's github remote.
- [x] A draft PR containing the CM7.2/vendor rebuild integration is open: https://github.com/bryte6595-del/kestrel-mobile/pull/2. New CI runs are validating the vendor audit, product list and idempotent patch orchestration.

## Remaining build and device gates

- [ ] Complete CI validation of the new vendor audit and product/patch integration.
- [ ] Sync the complete pinned Gingerbread source tree in a suitable legacy build environment and freeze every project SHA.
- [ ] Build/link all Kestrel APKs inside the exact Gingerbread tree and compile the legacy MSM7K camera HAL.
- [ ] Verify proprietary binary dependencies and ABI against the chosen framework/HAL/kernel revisions.
- [ ] Explicitly substitute the new Cooper kernel only after checking ramdisk, module ABI, Wi-Fi and storage modules.
- [ ] Verify exact physical GT-S5830 partition sizes and boot/recovery constraints.
- [ ] Produce clean system and recovery images, inspect sizes and contents, then create and sign a recovery ZIP.
- [ ] Test boot, recovery/rollback, telephony, SMS, Wi-Fi, Bluetooth, audio, camera, torch, GPS, sensors, charging, storage and sleep/wake on a physical GT-S5830.
- [ ] Record idle/load memory and battery behavior.

## Build-host constraint

The free standard GitHub-hosted runner has about 14 GB of workspace, while the full legacy Android source sync/build requires roughly 150 GB free space plus a compatible 64-bit Linux/JDK/Python/Make environment. GitHub Actions is being used for source audits, API 10 app compilation and standalone kernel builds, not for pretending a full ROM fits on the runner. No paid runner, external build service or user's PC has been enabled.

## Firmware and vendor provenance

A verified Ghana-specific GT-S5830 stock firmware package has not been found. The Kenya AFR S5830JVKP2 and Nigeria ECT listings are regional candidates from the same PDA/CSC family, not confirmed matches for a particular handset. They have not been downloaded, checksum-verified or inspected.

The pinned third-party Cooper vendor project supplies the initial proprietary payload set, so stock firmware extraction is no longer required for the first baseline build. Stock firmware remains useful for independently checking blob versions and physical partition metadata. Vendor blob presence is not proof of runtime compatibility or redistribution rights.

## Safety decision

**Do not package or flash a release image yet.** The kernel is built, but it is not integrated into a complete ROM. The CM7.2 source base, vendor payloads and camera route are now assembled in the manifest; full source compilation, image packaging, partition verification and physical device tests remain. Keep the existing phone installation untouched until all release gates pass.
