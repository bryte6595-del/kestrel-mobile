# Gingerbread build environment

## Historical requirements

This is an Android 2.3.x / Gingerbread source build, not a current AOSP master build. The archived Android build documentation gives these historical requirements:

- 64-bit Linux for Gingerbread and newer.
- Approximately 6 GB source download.
- 25 GB free to complete one build; around 30 GB or more is recommended for a VM.
- 16 GB combined RAM/swap for a VM.
- Python 2.5–2.7.
- GNU Make 3.81–3.82.
- JDK 6.
- Git 1.7 or newer.

References:
- Azul Zulu JDK 6.0.119 archive and filename: https://cdn.azul.com/zulu/bin/zulu6.22.0.3-jdk6.0.119-linux_x64.tar.gz
- Published archive MD5: https://www.slackbuilds.org/repository/15.0/development/zulu-openjdk6/
- Android Open Source Project, Gingerbread-era “Initializing a Build Environment”: https://android.googlesource.com/platform/docs/source.android.com/+/jb-dev/src/source/initializing.md
- Android Open Source Project, older “Initializing a Build Environment”: https://android.googlesource.com/platform/docs/source.android.com/+/refs/heads/ics-plus-aosp/src/source/initializing.md

Kestrel's preflight is set to 30 GiB free and 16 GiB combined RAM/swap to leave a modest margin for the Cooper device tree, proprietary payloads and kernel artifacts. The 150–250 GB requirement quoted in some modern Android build guides applies to much newer source trees and should not be used as the Gingerbread minimum.

## Automated legacy toolchain

scripts/install-legacy-build-tools.sh provisions:
- Azul Zulu JDK 6.0.119 from the official Azul CDN, validating the published MD5 checksum listed by SlackBuilds; the installer also records the downloaded archive's SHA-256 for reproducibility. MD5 is used here as an integrity cross-check, not as a cryptographic authenticity guarantee.
- Python 2.7 from the Ubuntu package repository.
- GNU Make 3.81 from the GNU archive, with the documented glibc glob compatibility patch.
- Google's Repo launcher, signature-verified with the published Android Repo signing key.
- The 32-bit compatibility libraries and host packages used by old Android build tools.

The full ROM workflow first removes large preinstalled runner SDK/tool caches, measures free space, installs this toolchain, and then runs the same bootstrap used for a manual legacy build.

## Build sequence

From the Kestrel repository checkout:

```bash
bash scripts/install-legacy-build-tools.sh
bash scripts/bootstrap-gingerbread.sh /path/to/android-workspace 4
cd /path/to/android-workspace
source build/envsetup.sh
lunch kestrel_cooper-eng
make -j4 otapackage
```

The bootstrap initializes the pinned CM7.2 manifest with a shallow checkout, syncs source, applies the Cooper device/kernel/camera/vendor patches, builds the ABI-matched Cooper kernel and CIFS module, audits proprietary module vermagic, and freezes the manifest.

A successful OTA build is still only a candidate. Image sizes must be compared with verified physical GT-S5830 partition sizes, and the package must pass recovery and physical-device testing before release.
