# Release gates

A release is blocked unless every applicable gate is evidenced.

- [ ] Exact model is GT-S5830 / `cooper`.
- [ ] No GT-S5830i / `cooperve` components are present.
- [ ] Stock firmware provenance and checksum recorded.
- [ ] Actual partition map verified.
- [ ] Boot and recovery image sizes fit verified physical limits.
- [ ] Source revisions and build toolchain are pinned.
- [ ] Clean baseline build succeeds twice from documented inputs.
- [ ] Kernel and ramdisk compatibility inspected.
- [ ] Recovery/rollback method tested.
- [ ] First boot tested on physical device.
- [ ] Calling and emergency-call behavior checked appropriately.
- [ ] SMS, Wi-Fi, Bluetooth, audio, camera, torch, GPS and sensors tested.
- [ ] Storage, charging, sleep/wake and battery behavior tested.
- [ ] Idle and workload memory measurements recorded.
- [ ] No proprietary blobs or secrets accidentally published.
- [ ] Installation instructions reviewed for model-specific risk.

Passing a build is not the same as passing a boot test. Passing a boot test is not the same as passing a hardware test.
