# Optimization pass: launcher and torch

Date: 2026-12-26
Branch: `optimization/launcher-ux-and-audit`

This pass deliberately changes only low-risk application behavior and static regression checks. It does not claim measured performance gains because no Cooper handset or runnable ROM is currently available for benchmarking.

## Changes

### KestrelHome

- Replaced the seven equally weighted shortcut buttons with a scrollable shortcut list. The brand and clock remain fixed at the top. This prevents the launcher from compressing controls on the GT-S5830's small display and makes the screen more resilient to larger font scales.
- Kept the clock foreground-only. Its next update is now aligned to the next wall-clock minute instead of repeating exactly 60 seconds after launch, avoiding visible minute-boundary drift.
- Kept the existing lightweight intent-based launch model and dynamic app discovery. No services, network access, animations or background polling were added.

### KestrelTorch

- Removed the unconditional keep-screen-on flag. The display is kept awake only while the torch is confirmed enabled, reducing unnecessary battery drain while the torch screen is idle/off.
- If an LED write reports an I/O failure, the app retries OFF before claiming the light is disabled. If OFF cannot be confirmed, it preserves an explicit uncertain/on state, keeps the display awake and makes the next tap retry OFF rather than accidentally issuing another ON command.
- Kept the existing behavior that switches the LED off when the activity leaves the foreground.

### Static regression audit

- Added checks that the launcher retains scrollable shortcuts and minute-aligned clock scheduling.
- Added checks for torch failure cleanup, explicit uncertain-state handling and conditional screen-on behavior.

## Validation status

- Source edits were committed to the isolated optimization branch, not directly to `main`.
- GitHub Actions must pass the updated static audit before the changes are proposed for merge.
- These edits have not been compiled against the exact Gingerbread/API 10 tree.
- No emulator or physical GT-S5830 test has been performed.
- No boot-time, RAM, CPU, battery or APK-size measurements were collected. Do not advertise numerical performance improvements from this source-only pass.

## Next engineering work

1. Obtain a reproducible Gingerbread build environment and compile all three APKs.
2. Run the launcher on the exact 320x480 display with default and enlarged font settings.
3. Verify the Cooper `/dev/ledflash` node permissions, driver behavior and LED shutdown on activity interruption.
4. Benchmark idle RAM, launcher cold start, app launch latency and torch-on battery behavior on physical hardware.
5. Retain or revert each change based on actual device results.
