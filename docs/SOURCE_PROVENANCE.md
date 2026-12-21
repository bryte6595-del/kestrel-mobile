# Source provenance and audit requirements

This document records candidate sources, not an assertion that they are already validated or safe to flash.

## Candidate device configuration

- Repository: https://github.com/LineageOS/android_device_samsung_cooper
- Candidate branch: `gb-release-7.2`
- Expected device identity: `cooper` / Samsung GT-S5830

Before use, inspect the branch history, manifest dependencies, build files, kernel references, proprietary file list and commit history. Confirm that the branch is genuinely for GT-S5830 and not a variant.

## Candidate platform source

- Repository: https://github.com/CM-Archive/android
- Candidate branch: `gingerbread`

This is a historical source candidate. Its exact manifest, repository revisions, build prerequisites and compatibility with the candidate device tree must be established before a build is attempted.

## Proprietary components

Some hardware support may depend on proprietary libraries and firmware extracted from a matching stock firmware package. Do not commit these files unless their redistribution rights are clear. Record:
- exact firmware package name and checksum;
- exact handset model/region compatibility;
- extraction tool and command;
- resulting file paths and checksums;
- license or redistribution status.

## Kernel

The historical device tree may refer to a prebuilt kernel. Do not substitute a kernel from a different Android release or device variant without a source-level compatibility audit. Confirm kernel configuration, modules, ramdisk expectations and image size constraints.

## Partition layout

Historical build configuration values are not proof of physical partition sizes. Obtain the actual partition map from matching stock firmware or a verified device report. Confirm boot, recovery, system, cache, data and radio-related partitions before defining image limits.

## Required provenance record

Every release candidate must include a machine-readable source revision list, toolchain versions, build logs, image checksums and test results.
