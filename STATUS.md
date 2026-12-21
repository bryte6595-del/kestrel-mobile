# Project status

Last updated: 2026-12-21

## Verified in this repository

- [x] Public GitHub repository created.
- [x] Target fixed as Samsung Galaxy Ace **GT-S5830**, codename `cooper`.
- [x] Initial project documentation and non-destructive scripts added.
- [x] Initial KestrelHome launcher source added.
- [x] Candidate historical device tree inspected at source-file level.
- [x] Candidate board configuration and recovery fstab inspected.
- [x] Online stock-firmware candidates researched and recorded in [STOCK_FIRMWARE_RESEARCH.md](docs/STOCK_FIRMWARE_RESEARCH.md).

## Firmware research result

- First candidate: Kenya/Africa GT-S5830 S5830JVKP2, Android 2.3.3, 138.5 MB, reported MD5 `39a8f927950567e5ac03ff9911e98570`.
- Alternative: unbranded GT-S5830 S5830DDKQ8, Android 2.3.6, listed by LukTech.
- These are download-page findings only. Neither archive has yet been downloaded, checksum-verified or inspected.

## Audit findings

- Candidate tree identifies ARMv6/VFP, MSM7K, Adreno 200, BCM2049 FM and AR6000 Wi-Fi.
- Candidate board config sets boot/recovery image limits to 8 MiB.
- Candidate board config sets system image size to 512 MiB, but this is not verified physical capacity.
- Candidate recovery fstab maps system/data/cache to STL12/STL13/STL14 and boot/recovery to BML devices.
- Historical blob extraction script pulls from a running phone's `/system`; Kestrel will not use the current CyanogenMod installation as its source of truth.

## Not yet verified

- [ ] Stock firmware binary downloaded and checksum-verified.
- [ ] Actual physical partition map and usable system partition capacity.
- [ ] Complete device-tree dependency and source-history audit.
- [ ] Kernel and recovery-kernel provenance and compatibility.
- [ ] Proprietary blob extraction from a matching stock firmware image.
- [ ] Reproducible clean build in a pinned legacy build environment.
- [ ] Boot and recovery image sizes against verified device limits.
- [ ] First boot on physical hardware.
- [ ] Telephony, SMS, Wi-Fi, Bluetooth, audio, camera, GPS, sensors and battery tests.
- [ ] Idle and active memory measurements.
- [ ] Recovery and rollback procedure tested without risking the user's current installation.

## Current decision

**Do not package or flash a release image.** The 512 MiB system image setting is not a verified partition size, and the historical extraction script assumes access to a running ROM. Firmware research has identified exact-model candidates; the next engineering step is to acquire and inspect the binary offline, without touching the phone's current installation.
