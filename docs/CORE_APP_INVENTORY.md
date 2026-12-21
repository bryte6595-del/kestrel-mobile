# Core application inventory

Research date: 2026-12-21
Platform candidate: CM-Archive Android / `gingerbread` manifest, commit `190a9db7d6675f29e50e81b2640a0c805c0f42c6`.

The historical platform manifest already declares projects for these applications:

| User function | Existing source project | Kestrel decision |
|---|---|---|
| Phone / dialer | `packages/apps/Phone` | Keep |
| Contacts | `packages/apps/Contacts` | Keep |
| SMS / MMS | `packages/apps/Mms` | Keep |
| Alarms / clock | `packages/apps/DeskClock` | Keep |
| Calendar | `packages/apps/Calendar` | Keep |
| Calculator | `packages/apps/Calculator` | Keep |
| File manager | `packages/apps/FileManager` | Keep |
| Music player | `packages/apps/Music` | Keep |
| Gallery | `packages/apps/Gallery` | Keep |
| Sound recorder | `packages/apps/SoundRecorder` | Keep |
| FM radio | `packages/apps/FM` | Keep, subject to radio HAL validation |
| Torch | KestrelTorch | Add a small system app using the Cooper /dev/ledflash interface; kernel/init patches and physical LED validation required |
| Camera | `packages/apps/Camera` | Keep only if camera HAL works |
| Settings | `packages/apps/Settings` | Keep, simplify exposed options later |
| Bluetooth | `packages/apps/Bluetooth` | Keep |
| Browser | `packages/apps/Browser` | Exclude from default Kestrel build unless later requested |
| Email | `packages/apps/Email` | Exclude by default |
| ADW / Launcher2 | `packages/apps/ADWLauncher`, `packages/apps/Launcher2` | Exclude; use KestrelHome |

## What this means

Kestrel does not need to recreate every basic phone application from scratch. The Gingerbread source manifest already includes the source projects for almost all requested core functions. Reusing these era-matched applications is lower risk and lighter than introducing modern replacements that cannot run on ARMv6/API 10.

This is a source-manifest inventory, not proof that every app compiles, fits the phone's system partition, or works with the device's hardware. Camera and FM are especially dependent on working proprietary libraries, kernel interfaces and HALs.

## Missing Kestrel-specific application

A lightweight Notes app is not listed among the platform manifest's standard application projects. Kestrel provides a small native notes app with local-only storage and no account, network or background service requirement. The historical device tree includes a generic Torch app and a Cooper-specific ledflash node; Kestrel replaces the generic app with KestrelTorch, but the physical LED still requires kernel and hardware testing.

## Default app policy

- No Google Apps or account-dependent services.
- No default web browser, email client, live wallpapers, social apps, cloud sync or analytics.
- Keep phone, contacts, SMS, alarms, calendar, calculator, file manager, music, gallery, recorder and settings.
- Include camera and FM only after hardware validation.
- Keep optional apps removable from the product package list.
