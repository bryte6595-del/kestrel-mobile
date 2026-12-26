# Gingerbread build environment requirements

Research date: 2026-12-21

Kestrel's candidate platform is the Gingerbread-era CyanogenMod source tree. It must be built with a period-compatible host toolchain, not the default modern Android toolchain.

## Documented requirements

The historical Android build documentation states:
- 64-bit Linux is required for Gingerbread 2.3.x and newer.
- Python 2.6–2.7.
- JDK 6 for Gingerbread through KitKat.
- GNU Make 3.81–3.82.
- Git 1.7 or newer.
- At least 50 GB free for source checkout, 100 GB for one build, and 150 GB or more for multiple builds.
- The historical VM guidance calls for at least 16 GB RAM/swap.

References:
- Android Gingerbread-era environment setup: https://android.googlesource.com/platform/docs/source.android.com/+/refs/heads/ics-mr0-release/src/source/initializing.md
- Android build requirements history: https://android.googlesource.com/platform/docs/source.android.com/+/475379402e52a4d89a51bb14689c641994b5ec34/src/source/requirements.md

## Kestrel host decision

The Dell Latitude E6510 configuration previously recorded for this project has 4 GB RAM. It is not a sensible primary host for a full Gingerbread ROM build. Even if swap is added, a complete build would be exceptionally slow and memory-starved.

Do not ask the user to run repeated package-install commands or attempt the full build on that laptop. Use a separate 64-bit Linux build host or a suitably provisioned remote machine with the legacy toolchain isolated from the host OS.

Recommended provisioning target:
- 64-bit Linux.
- 16 GB RAM minimum, with swap available.
- 150 GB free workspace for source, build output and retained logs.
- Pinned JDK 6, Python 2.7 and GNU Make 3.81/3.82.
- Toolchain and host image recorded before syncing source.

These are planning requirements from historical Android documentation, not evidence that a build has been run. A suitable host still needs to be provisioned and tested.

Before syncing the full platform, run the read-only host gate:

```sh
bash vendor/kestrel/scripts/preflight.sh /path/to/android-workspace
```

It checks 64-bit Linux, physical RAM, workspace free space, and the historical Git/JDK 6/Python 2.6–2.7/GNU Make 3.81–3.82 prerequisites. It exits nonzero when a blocking prerequisite is missing. It does not install anything or start a build.
