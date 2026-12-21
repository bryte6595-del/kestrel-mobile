# Project status

Last updated: 2026-12-21

## Verified in this repository

- [x] Public GitHub repository created.
- [x] Target fixed as Samsung Galaxy Ace **GT-S5830**, codename `cooper`.
- [x] Initial project documentation and non-destructive scripts added.
- [x] Initial KestrelHome launcher source added.

## Not yet verified

- [ ] Exact stock firmware and bootloader provenance for the target handset.
- [ ] Exact physical partition map and usable system partition capacity.
- [ ] Device-tree source history and compatibility audit.
- [ ] Vendor blob provenance and licensing.
- [ ] Reproducible clean build in a pinned legacy build environment.
- [ ] Boot and recovery image sizes against the actual device limits.
- [ ] First boot on physical hardware.
- [ ] Telephony, SMS, Wi-Fi, Bluetooth, audio, camera, GPS, sensors and battery tests.
- [ ] Idle and active memory measurements.
- [ ] Recovery and rollback procedure tested without risking the user's current installation.

## Current decision

Do not package or flash a release image yet. The next engineering task is to audit the historical `cooper` device tree, source manifest, proprietary dependency list and stock partition layout. A successful source sync alone is not proof that a ROM will boot.
