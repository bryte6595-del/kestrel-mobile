# Architecture

## Design principle

Kestrel Mobile is a minimal, feature-phone-style system layer on top of a historically supported Android platform. The first goal is a stable baseline, not a wholesale rewrite of Android.

## Layers

1. **Boot chain and kernel** — existing GT-S5830 bootloader expectations and a device-compatible kernel.
2. **Board support and HALs** — display, touchscreen, audio, camera, sensors, radio, Wi-Fi, Bluetooth, GPS and power interfaces.
3. **Android platform** — framework, system services, telephony, package manager and core providers.
4. **Core applications** — phone, contacts, SMS, clock, calendar, calculator, notes, file manager and media tools.
5. **KestrelHome** — a simple home screen with large touch targets, clear status and low animation overhead.

## Compatibility strategy

- Start from a known historical `cooper` configuration and its matching platform branch.
- Keep working telephony and hardware integration intact until each replacement has passed a test.
- Keep proprietary vendor files out of Git; document extraction from a legally obtained matching firmware package.
- Avoid importing `cooperve` files or binaries.
- Keep optional J2ME support separate from the base system until API and ARMv6 compatibility is demonstrated.

## Memory strategy

No permanent task killer or generic RAM-cleaner will be included. Establish a baseline first, record idle and workload PSS, then make one measured change at a time. The target has very limited RAM, so background process count and graphics allocation need particular attention.

## Build strategy

Use an isolated, pinned legacy build environment. Gingerbread-era Android build systems expect old Java and Python toolchains; modern host defaults are not assumed to work. Record exact tool versions and source revisions in every build report.
