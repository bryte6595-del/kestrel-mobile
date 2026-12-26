# Kestrel Mobile

A lightweight, feature-phone-style Android system project for the **Samsung Galaxy Ace GT-S5830** (codename `cooper`).

> This repository is an engineering workspace, not a ready-to-flash ROM. No firmware image has been built or validated yet.

## Goals

- Keep the existing phone installation untouched during development.
- Build against the correct GT-S5830 hardware; **GT-S5830i / `cooperve` is a different device and is not supported**.
- Preserve essential calling, SMS, contacts, Wi-Fi, Bluetooth, audio and other hardware functions.
- Provide a simple, keypad-friendly interface on the original touchscreen hardware.
- Avoid Google Apps, unnecessary background services and heavyweight visual effects.
- Measure memory use and boot reliability before making optimization changes.
- Treat packaging and flashing as final release stages, after independent build and recovery checks.

## Current status

**Stage: CM7.2 baseline reconstruction.** The exact-model Cooper device tree and a pinned public vendor payload tree are now wired into the local source manifest. The vendor audit checks RIL, camera, Adreno 200, OMX, GPS, sensors, Bluetooth and AR6000 Wi-Fi payloads. The kernel also builds independently in CI. KestrelHome, KestrelNotes, KestrelTorch and a lean product definition now exist in source form. Cooper camera/torch kernel and HAL integration patches are under source-level CI validation. No application or ROM build has yet been completed, and no hardware or installation test has passed. See [docs/CM72_BASELINE_AUDIT.md](docs/CM72_BASELINE_AUDIT.md), [STATUS.md](STATUS.md), [docs/CORE_APP_INVENTORY.md](docs/CORE_APP_INVENTORY.md) and [docs/RELEASE_GATES.md](docs/RELEASE_GATES.md).

## Project layout

- `device/`: device configuration, local source manifest and Cooper hardware patches.
- `platform/patches/`: MSM7K legacy camera HAL build patch.
- `apps/KestrelHome/`: lightweight launcher with a dynamic app list.
- `apps/KestrelNotes/`: offline notes scratchpad.
- `apps/KestrelTorch/`: Cooper LED-flash device-node controller (requires the matching kernel/init patches).
- `products/`: Kestrel Cooper product definition and package selection.
- `docs/`: architecture, provenance, core app inventory, Cooper camera/torch findings, build and validation notes.
- `scripts/`: non-destructive preflight and source audit helpers.

## Hardware target

| Item | Target |
|---|---|
| Device | Samsung Galaxy Ace GT-S5830 |
| Codename | `cooper` |
| SoC | Qualcomm MSM7227 |
| CPU | ARM11, ARMv6 with VFP |
| GPU | Adreno 200 |
| Historical Android baseline | Android 2.3 / Gingerbread |

Do not flash anything intended for GT-S5830i, GT-S5830M, GT-S5830L or another variant without a separate hardware and partition audit.

## Safety

Development scripts do not flash devices or modify phone partitions. Do not run flashing commands based on this repository until the exact handset variant, partition map, boot/recovery image limits, firmware provenance and recovery route have been independently verified.

## License

Project-authored code and documentation are licensed under Apache-2.0 unless a file says otherwise. Android, device-tree and vendor components retain their respective upstream licenses. See [LICENSE](LICENSE).
