# Project status

Last updated: 2026-12-21

## Verified in this repository

- [x] Public GitHub repository created.
- [x] Target fixed as Samsung Galaxy Ace **GT-S5830**, codename `cooper`.
- [x] Initial project documentation and non-destructive scripts added.
- [x] Initial KestrelHome launcher source added.
- [x] Candidate historical device tree inspected at source-file level.
- [x] Candidate board configuration and recovery fstab inspected.
- [x] Static device-tree audit completed; blocking configuration anomalies recorded in [DEVICE_TREE_AUDIT.md](docs/DEVICE_TREE_AUDIT.md).
- [x] KestrelHome launcher source corrected for Android 2.3-era intent compatibility and unavailable-app handling.
- [x] Online stock-firmware candidates researched and recorded in [STOCK_FIRMWARE_RESEARCH.md](docs/STOCK_FIRMWARE_RESEARCH.md).
- [x] Core Gingerbread application source inventory completed in [CORE_APP_INVENTORY.md](docs/CORE_APP_INVENTORY.md).
- [x] KestrelNotes offline notes application source added (local SharedPreferences, no network permission).
- [x] KestrelHome updated with dynamic app drawer and minute-level clock refresh while foregrounded.
- [x] KestrelHome now exposes a direct Notes shortcut; Settings remains accessible through the app drawer.
- [x] Kestrel Cooper product definition added, including lean package exclusions and Kestrel app inclusion.
- [x] Local manifest pins the candidate device tree and Kestrel source snapshot to immutable commits.
- [x] Static Kestrel app/product integration audit script added at `scripts/audit-kestrel-apps.sh`.
- [x] Historical Gingerbread product discovery logic inspected; Kestrel product registration path verified at source level and documented in [PRODUCT_DISCOVERY.md](docs/PRODUCT_DISCOVERY.md).
- [x] Offline stock-firmware blob extraction script added at `scripts/extract-stock-blobs-offline.sh`; it does not use ADB or touch the phone.
- [x] Independent 2026 cooper hardware reference reviewed; BML/STL mapping and 8 MiB boot size corroborated, with warnings documented in [COOPER_REFERENCE_AUDIT.md](docs/COOPER_REFERENCE_AUDIT.md).
- [x] Historical product registration verified against Gingerbread build-system source; direct target is `lunch kestrel_cooper-eng`.
- [x] Full-source manifest lock generator added at `scripts/freeze-repo-manifest.sh`; it will generate and validate immutable revisions after the full Android tree is synced.
- [x] Offline extractor curated to avoid copying generic framework libraries and a duplicate OMX module.
- [x] GitHub Actions source-check workflow added.
- [x] CI run `ccc5b345` passed shell syntax checks, the Kestrel app/product static audit, GNU Make product-filter parsing, and a synthetic offline-extractor test. This validates source structure only, not Android compilation or device behavior.
- [x] Historical Gingerbread build-host requirements researched and recorded in [BUILD_ENVIRONMENT.md](docs/BUILD_ENVIRONMENT.md).

## Firmware research result

- First candidate: Kenya/AFR GT-S5830 S5830JVKP2, Android 2.3.3, 138.5 MB, reported MD5 `39a8f927950567e5ac03ff9911e98570`.
- Nigeria/ECT listings identify the same PDA/CSC build family (S5830JVKP2 / S5830OJVKP1); this is not a separate firmware version.
- Alternative: unbranded GT-S5830 S5830DDKQ8, Android 2.3.6, listed by LukTech.
- These are download-page findings only. Neither archive has yet been downloaded, checksum-verified or inspected.

## Audit findings

- Candidate tree identifies ARMv6/VFP, MSM7K, Adreno 200, BCM2049 FM and AR6000 Wi-Fi.
- Candidate board config sets boot/recovery image limits to 8 MiB.
- Candidate board config sets system image size to 512 MiB, but this is not verified physical capacity.
- Candidate board config also sets a 2 GiB userdata image size, which is not physical-partition evidence and is flagged as suspicious.
- Candidate board config enables a camera stub despite camera feature declarations in the product makefile; camera functionality is not established.
- Product makefile contains stale “sapphire hardware” comments, duplicate FM package declaration and conflicting repeated JPEG memory property values.
- Candidate recovery fstab maps system/data/cache to STL12/STL13/STL14 and boot/recovery to BML devices. A separate 2026 cooper port independently corroborates these device names and the 8 MiB boot partition, but does not verify system/data/cache byte capacities.
- Historical blob extraction script pulls from a running phone's `/system`; Kestrel will not use the current CyanogenMod installation as its source of truth. Kestrel's replacement extractor operates on an offline stock `/system` directory and excludes framework-owned libraries, but it has not yet been run.

## Not yet verified

- [ ] Stock firmware binary downloaded and checksum-verified.
- [x] GitHub Actions source-check workflow completed successfully (latest full pass: `96ca9cd`).
- [ ] Actual physical partition map and usable system partition capacity.
- [ ] Complete device-tree dependency and source-history audit.
- [ ] Sync the full Gingerbread source tree and generate `manifests/gingerbread-lock.xml`; platform manifest still references moving project branches until this is done.
- [ ] Kernel and recovery-kernel provenance and compatibility.
- [ ] Proprietary blob extraction from a matching stock firmware image.
- [x] Run `scripts/audit-kestrel-apps.sh` in CI against the checked-out Kestrel repository.
- [x] Direct Notes shortcut and camera feature gating passed the CI static audit and GNU Make product test.
- [ ] Run offline blob extraction against a verified stock GT-S5830 system image; verify checksums and required library compatibility.
- [ ] Compile KestrelHome and KestrelNotes in the Gingerbread build system.
- [ ] Provision a suitable 64-bit legacy build host (the recorded Dell E6510 has only 4 GB RAM and is unsuitable for a full ROM build).
- [ ] Reproducible clean ROM build in a pinned legacy build environment.
- [ ] Boot and recovery image sizes against verified device limits.
- [ ] First boot on physical hardware.
- [ ] Telephony, SMS, Wi-Fi, Bluetooth, audio, camera, GPS, sensors and battery tests.
- [ ] Idle and active memory measurements.
- [ ] Recovery and rollback procedure tested without risking the user's current installation.

## Current decision

**Do not package or flash a release image.** The 512 MiB system image setting is not a verified partition size, and the historical extraction script assumes access to a running ROM. Firmware research has identified exact-model candidates. Static device-tree review found unresolved camera, partition-size and configuration anomalies. Keep the tree as a reference until these are reconciled. Kestrel now has a source-level app inventory, a native offline Notes app, a dynamic launcher app list and a product makefile. These additions are not yet compiled or integrated into a built image. The full ROM build must run on a separate suitable host: historical Android requirements call for 64-bit Linux, JDK 6, Python 2.6–2.7, GNU Make 3.81–3.82, substantial disk space and around 16 GB RAM/swap for a VM. The recorded E6510 has 4 GB RAM and is not an appropriate full-build machine. The product makefile is within the historical Gingerbread build system's automatic `vendor/*/AndroidProducts.mk` discovery path. The documented direct build selection is `lunch kestrel_cooper-eng`; this has not yet been tested in a complete synced tree. An offline stock-firmware extractor now replaces the upstream ADB-based extraction method, but it remains unrun until a verified stock system image is available. Continue development without touching the phone's current installation.
