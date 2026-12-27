# Cooper hardware compatibility findings

Research date: 2026-12-27

Target: Samsung Galaxy Ace **GT-S5830 / cooper**. Do not apply these findings to the GT-S5830i / cooperve.

## Latest Kestrel kernel build

GitHub Actions run [51987560419](https://github.com/bryte6595-del/kestrel-mobile/actions/runs/51987560419) completed successfully on commit `fc9b8e2de9e298968254d889cf95359ab1629de5`.

The uploaded artifact `kestrel-cooper-kernel-fc9b8e2` was downloaded and inspected:
- `zImage`: ARM little-endian Linux boot image, 3,843,552 bytes.
- `vmlinux`: ELF32 ARM EABI5, kernel version `2.6.35.7-androidarmv6+`, built with GCC 4.4.3.
- Eight modules were emitted: `cpaccess`, `dma_test`, `reset_modem`, `oprofile`, `evbug`, `librasdioif`, `scsi_wait_scan`, and `cifs`.
- All eight emitted modules report vermagic `2.6.35.7-androidarmv6+ preempt mod_unload ARMv6`.
- zImage SHA-256: `103bbe80b89cdb8b011ae4e116d9f45470646bf1045a1c785acaa50fd685f0cc`.
- The LCD probe callback patch applied and the kernel link completed without the previous section-mismatch warning.

This is a standalone kernel build, not a boot.img, recovery image, ROM ZIP, or device test. The eight emitted modules are not the phone's complete hardware module set.

## Independent Cooper port research

A separate public project, [pukikiko/retro-android-ports](https://github.com/pukikiko/retro-android-ports/tree/233013be331ce1b889e81f5610e2935b3ef9872a), contains a detailed Cooper bring-up report for GT-S5830/L/T. Its device port targets Android Donut, not Kestrel's Gingerbread platform, so it is a research reference rather than a drop-in base.

The report identifies several release-critical issues:

### Wi-Fi: do not blindly ship ar6000.ko

- The legacy Atheros `ar6000.ko` cited by the report has vermagic `2.6.35.7-perf-CL882825`.
- The report says force-loading that module against its `2.6.35.7-androidarmv6+` kernel caused a panic when Wi-Fi was toggled.
- Its alternative is a mainline/backported `ath6kl` stack with `compat.ko` and `cfg80211.ko`, all reported with exact `2.6.35.7-androidarmv6+` vermagic and observed to probe the AR6003 SDIO device in recovery.
- The report also documents firmware/calibration requirements under `ath6k/AR6003/hw2.0`, including Samsung-specific variants.

**Kestrel action:** keep the existing legacy `ar6000.ko` extraction candidate disabled until exact ABI and runtime compatibility are proven. Investigate building the ath6kl/compat/cfg80211 stack against Kestrel's exact kernel source and config. Do not copy third-party proprietary firmware or modules into Kestrel without verifying provenance, redistribution rights, and exact hashes.

### Internal flash: FSR/STL modules are essential

The report identifies Samsung modules `fsr.ko`, `fsr_stl.ko`, and `sec_param.ko` as necessary for the BML/STL flash stack. Without the matching modules, the kernel may expose only the MMC device and no BML/STL partitions. It also stresses that module sets differ by kernel build and that vermagic must be checked.

**Kestrel action:** obtain the exact GT-S5830 stock/recovery module set, record hashes and vermagic, inspect dependencies and exported symbols, then prove it matches the selected kernel. The current Kestrel kernel artifact does not contain these three modules. Do not infer system/data/cache sizes from BoardConfig values.

### Camera: a HAL switch alone may not be enough

The independent port reports that the Cooper sensor is attached to the MSM_CAMERA stack while its tested kernel had `CONFIG_MSM_CAMERA_V4L2` disabled and exposed no `/dev/video*` nodes. It found that a simple V4L2 HAL could show a test pattern but did not provide live sensor frames; its report says the real sensor path requires kernel-side work.

Kestrel currently targets the Gingerbread Qualcomm MSM7K camera-service/HAL route, which is not identical to that Donut port. This finding therefore does not prove Kestrel's camera route is impossible, but it makes a real sensor-to-preview test a mandatory gate. The presence of `msm_camera.o` and `s5k4ecgx_cooper.o` in a kernel build does not prove the complete camera pipeline works.

### Other device constraints

The report documents the Cooper's Samsung BML/STL layout, 8 MiB boot/recovery partitions, and risks around raw BML writes. Those details are useful cross-checks, not a substitute for the exact handset's partition map and verified recovery procedure. It also reports that its Donut port lacked cellular service because a compatible RIL library was unavailable. Kestrel must independently validate its Gingerbread RIL and modem interface.

## Required compatibility gate

Before Kestrel selects or packages a patched kernel:
1. Obtain a verified GT-S5830 firmware/recovery source and record provenance plus cryptographic hashes.
2. Inventory `fsr.ko`, `fsr_stl.ko`, `sec_param.ko`, Wi-Fi modules, firmware/calibration files, RIL, camera, audio, GPS and sensor blobs.
3. For every kernel module, record vermagic, ELF architecture, undefined symbols and dependencies. Compare against the exact built kernel's `Module.symvers` and exported symbol table; vermagic alone is not sufficient.
4. Build or port the correct AR6003 driver stack for this exact kernel. Keep Wi-Fi disabled in the product until the matching stack is proven.
5. Resolve the sensor pipeline and prove camera preview/capture using the real S5K4ECGX sensor, not a stub or test pattern.
6. Verify physical partition capacities and a safe BML-aware recovery/rollback procedure.
7. Build the full Gingerbread platform and test all hardware on the GT-S5830.

No proprietary files were copied from the independent project. No phone was flashed. No release image is authorized by these findings.
