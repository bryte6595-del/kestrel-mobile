# Release gates

A release is blocked unless every applicable gate is evidenced.

- [ ] Exact model is GT-S5830 / cooper.
- [ ] No GT-S5830i / cooperve components are present.
- [ ] All source revisions and build toolchain are pinned to immutable commits.
- [ ] Vendor payload provenance, file inventory, checksums, ABI dependencies and redistribution status are documented.
- [ ] Actual physical partition map is verified from a trusted exact-model source.
- [ ] Boot and recovery image sizes fit verified physical limits.
- [ ] Clean baseline build succeeds twice from documented inputs.
- [ ] Kernel, ramdisk, Wi-Fi and storage module compatibility is inspected.
- [ ] Recovery/rollback method is tested.
- [ ] First boot is tested on a physical GT-S5830.
- [ ] Calling and emergency-call behavior are checked appropriately.
- [ ] SMS, Wi-Fi, Bluetooth, audio, camera, torch, GPS and sensors are tested.
- [ ] Storage, charging, sleep/wake and battery behavior are tested.
- [ ] Idle and workload memory measurements are recorded.
- [ ] No proprietary blobs or secrets are accidentally copied into the Kestrel source repository.
- [ ] Installation instructions are reviewed for model-specific risk.

A stock firmware archive is useful for independent blob and partition verification, but it is not a prerequisite for the initial source build now that a pinned Cooper vendor payload project exists.

Passing a build is not the same as passing a boot test. Passing a boot test is not the same as passing a hardware test.
