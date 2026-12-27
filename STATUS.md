# Project status

Last updated: 2026-12-27

## Verified in this repository

- [x] Public GitHub repository created; target fixed as Samsung Galaxy Ace **GT-S5830**, codename cooper (not GT-S5830i / cooperve).
- [x] Initial source provenance, architecture, build plan, release gates and non-destructive audit scripts added.
- [x] KestrelHome launcher source added with Android 2.3-era intents, a dynamic app drawer, foreground-only clock refresh and direct Notes/Torch shortcuts.
- [x] KestrelNotes offline notes app added; local SharedPreferences only, no network permission.
- [x] KestrelTorch API 10 system app added; platform-signed, system UID, and writes newline-terminated control commands to the Cooper /dev/ledflash node so the original atoi()-based driver stops at the second byte.
- [x] Lean Cooper product definition includes KestrelHome, KestrelNotes and KestrelTorch; removes the duplicate generic Torch app and unvalidated camera app/features.
- [x] Cooper LED-flash kernel hardening patch added; it copies the userspace command with copy_from_user, accepts only 0/1, resets both GPIOs, waits 1 ms, then enables continuous mode with FLEN low.
- [x] Cooper init permission patch added for root:system 0660 on /dev/ledflash.
- [x] Camera HAL route identified: Gingerbread CameraService supports BOARD_USE_FROYO_LIBCAMERA; MSM7K Qualcomm HAL exports HAL_openCameraHardware and loads liboemcamera.so.
- [x] Candidate Cooper BoardConfig patch and MSM7K HAL build patch added. They select the legacy camera service and enable the otherwise-disabled legacy HAL build.
- [x] Offline stock blob extractor operates on an extracted stock /system tree, never ADB or the live handset. It includes the AR6000 driver/firmware and WLAN tools plus radio, camera, audio, GPS, sensor and Adreno payloads. It preserves stock libcamera.so as an optional reference only, excludes framework-owned camera libraries, and omits duplicate hostapd/egl.cfg and unused lights.msm7k destinations.
- [x] CI checks app/product source, GNU Make package filtering, the pinned Cooper kernel/device tree, the pinned Gingerbread camera framework/MSM7K HAL, all four hardware patches and synthetic offline extraction.
- [x] New GitHub Actions job compiles all three Kestrel Java applications against the Android 2.3.3/API 10 stub library using JDK 8. Both the push run [51985620065](https://github.com/bryte6595-del/kestrel-mobile/actions/runs/51985620065) and PR run [51985627327](https://github.com/bryte6595-del/kestrel-mobile/actions/runs/51985627327) passed, including the static source/hardware checks. This validates Java/API symbol compilation only: it does **not** package APKs, link Android resources, compile against the complete Gingerbread tree, or build a ROM.
- [x] Standalone Cooper kernel build passed on GitHub Actions run [51987560419](https://github.com/bryte6595-del/kestrel-mobile/actions/runs/51987560419), commit `fc9b8e2de9e298968254d889cf95359ab1629de5`. The corrected LCD probe lifetime patch applied; the previous section-mismatch warning is absent from the successful link log. The artifact contains a 3,843,552-byte ARM little-endian zImage (SHA-256 `103bbe80b89cdb8b011ae4e116d9f45470646bf1045a1c785acaa50fd685f0cc`), ARM EABI5 vmlinux, config and eight `.ko` modules. All eight emitted modules report `2.6.35.7-androidarmv6+` vermagic. This is still not a boot.img or ROM and has not been tested on hardware. Artifact: [GitHub Actions run 51987560419](https://github.com/bryte6595-del/kestrel-mobile/actions/runs/51987560419).
- [x] Latest branch CI: [GitHub Actions run 143](https://github.com/bryte6595-del/kestrel-mobile/actions/runs/51983391283), commit `bc844bade8646549375479b3f23174e0e16a2ee5`, **passed**. It completed shell syntax, app/product audit, pinned hardware source checkouts, camera/torch patch applicability, idempotent patch application, Makefile filtering and synthetic offline blob extraction. This is source validation, not an Android/ROM compilation or device test.

- [x] Source-only optimization pass on branch `optimization/launcher-ux-and-audit`: KestrelHome shortcuts now scroll on small displays, clock refresh aligns to minute boundaries, and KestrelTorch keeps the display awake only while enabled and retries OFF after failed writes and preserves an explicit uncertain state rather than falsely claiming the LED is off. Regression checks and `docs/OPTIMIZATION_PASS_2026-12-26.md` added. These changes are not yet compiled or device-tested.
- [x] Corrected the Cooper repo manifest to pin `vendor/kestrel` to reviewed commit `56ed40d8ab05c84d9364d481740820be11a0f72c` (which contains the optimization changes), and added an audit assertion so a stale Kestrel source pin fails CI. The manifest pin intentionally targets the reviewed parent commit, avoiding a self-referential manifest SHA.
- [x] Replaced the minimal host probe with a read-only legacy build-host gate: checks 64-bit Linux, 16 GiB RAM, 150 GiB workspace headroom, Git, JDK 6, Python 2.6/2.7, GNU Make 3.81/3.82 and the `repo` tool. Added it to CI shell-syntax validation. This prevents an unsuitable host from proceeding to a costly source sync; it does not provision the host.
- [x] Corrected the local Gingerbread manifest collision: the base manifest already defines `frameworks/base` and `hardware/msm7k`, so the Cooper local manifest now explicitly removes those defaults before adding the reviewed camera-compatible revisions. Added static regression assertions.
- [x] Added `scripts/bootstrap-gingerbread.sh`: checks the legacy host before downloads, refuses a non-empty workspace, initializes the pinned Gingerbread manifest, installs the Cooper local manifest, syncs sources, applies reviewed patches and generates an immutable full-source lock. CI checks its shell syntax. The script has not yet been run on a suitable build host.

- [x] Added `docs/COOPER_HARDWARE_COMPATIBILITY_FINDINGS.md` after reviewing an independent GT-S5830 bring-up. It flags the legacy `ar6000.ko` panic risk, the matching `ath6kl` alternative, mandatory Samsung FSR/STL modules, and the unresolved real-camera sensor path. No third-party proprietary files were copied.

## GitHub-only build constraint

- The repository is currently under a personal GitHub account. The free standard GitHub-hosted runner used for CI has 16 GiB RAM but only about 14 GB of SSD workspace, while the legacy build preflight requires 150 GiB free.
- The current free runner is therefore suitable for source audits and smaller validation jobs, not the complete Gingerbread source sync and ROM build.
- No paid runner, external build service or other billable infrastructure has been enabled. The build workflow must wait for an explicitly authorized suitable runner; no work is assigned to the user's PC.

## Firmware research

- Preferred candidate: Kenya/AFR GT-S5830 S5830JVKP2, Android 2.3.3, reported MD5 39a8f927950567e5ac03ff9911e98570.
- Nigeria/ECT listings identify the same PDA/CSC build family, not a separate firmware version.
- Alternative: unbranded GT-S5830 S5830DDKQ8, Android 2.3.6.
- These are download-page findings only. No stock archive has yet been downloaded, checksum-verified or inspected.

## Hardware findings

- Cooper kernel source candidate has S5K4ECGX sensor support, the MSM camera stack, camera flash support and the ledflash character driver. Its Wi-Fi and storage module ABI still needs matching against the stock ar6000.ko and the device-tree fsr/sec_param modules.
- The reference kernel defconfig enables CONFIG_MSM_CAMERA, CONFIG_S5K4ECGX_COOPER and CONFIG_MSM_CAMERA_FLASH, but disables CONFIG_MSM_CAMERA_V4L2. A generic V4L2 camera HAL is the wrong path.
- The legacy Gingerbread camera service can use the old Qualcomm MSM7K HAL. The HAL expects liboemcamera.so from the matching stock firmware. This is a source-compatible route, not yet a compiled or hardware-verified camera.
- The Cooper ledflash driver accepts ASCII 1 to set CAM_FLASH_ENSET high and 0 to clear ENSET and FLEN. Its old write path dereferenced a userspace pointer directly; Kestrel's patch hardens that path.
- The /dev/ledflash node is assigned root:system in the original init script. Kestrel adds explicit group write permission for the system-UID torch app.
- Candidate board settings report 8 MiB boot/recovery limits and a 512 MiB system image size. The latter is not proof of physical partition capacity; the 2 GiB userdata setting is also not physical-partition evidence.
- BML/STL mapping is corroborated by a separate Cooper reference, but system/data/cache byte capacities remain unverified.

## Not yet verified

- [ ] Exact-model stock firmware archive downloaded, checksum-verified and inspected.
- [ ] Full Gingerbread platform source synced and all project revisions frozen in manifests/gingerbread-lock.xml.
- [ ] Actual physical partition map and usable system capacity.
- [ ] Complete device-tree dependency/source-history audit.
- [ ] Stock proprietary blobs extracted offline and checked for ABI/dependency compatibility, especially `fsr.ko`, `fsr_stl.ko`, `sec_param.ko`, AR6003 Wi-Fi and RIL.
- [ ] KestrelHome, KestrelNotes and KestrelTorch packaged as APKs and compiled/linked inside the exact Gingerbread tree (Java/API 10 source compilation alone has passed).
- [x] Cooper kernel LCD section-lifetime mismatch fixed and the standalone kernel plus eight modules compiled; [ ] exact stock FSR/STL/Wi-Fi module ABI and dependency compatibility verified.
- [ ] Legacy MSM7K camera HAL compiled and proven to deliver real S5K4ECGX sensor frames (not a stub/test pattern).
- [ ] Clean repeatable ROM build in a pinned legacy environment.
- [ ] Boot/recovery image sizes checked against verified physical limits.
- [ ] Torch LED physically tested for on/off, app pause, reboot, current draw and thermal safety.
- [ ] Camera preview, still capture, autofocus, flash and camera close/reopen tested on hardware.
- [ ] Telephony, SMS, Wi-Fi, Bluetooth, audio, GPS, sensors, storage, charging and sleep/wake tested.
- [ ] Idle and active memory measurements recorded.
- [ ] Recovery and rollback tested without risking the current phone installation.

## Current decision

**Do not package or flash a release image yet.** KestrelTorch sends newline-terminated commands, so the original atoi()-based driver has a definite command terminator; the init patch grants the system app access. The kernel patch adds safe userspace copying and a reset delay; a patched standalone zImage now builds, but the product still selects the device-tree prebuilt kernel until module ABI, FSR/STL, Wi-Fi and boot-image integration are proven. The legacy MSM7K camera HAL route remains uncompiled and real sensor output is unverified. CI does not compile Android, build a kernel, verify proprietary module ABIs or test the physical phone. The stock firmware archive is still missing, and the physical partition map remains unresolved. Keep the current phone installation untouched. The full ROM build requires a separate suitable 64-bit legacy build host; the Dell E6510 with 4 GB RAM is not suitable for a full build.
