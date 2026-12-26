# Build plan

## Phase 0 — source and hardware audit

A guarded source bootstrap is available for a dedicated legacy build host:

```sh
bash scripts/bootstrap-gingerbread.sh /path/to/empty/android-workspace
```

It runs the host preflight before downloading anything, initializes the Gingerbread manifest at the recorded immutable commit, installs the Cooper local manifest in `.repo/local_manifests`, syncs the platform/device/Kestrel projects, applies the reviewed source patches and generates a full immutable project lock. It refuses a non-empty workspace. It does not download stock firmware, compile Android or flash a phone.


1. Confirm exact model from handset Download/Recovery mode and stock firmware metadata.
2. Obtain and verify the stock firmware package for GT-S5830.
3. Audit the candidate device tree and all referenced repositories.
4. Resolve source manifest revisions and proprietary dependency list.
5. Verify the physical partition map and boot/recovery size limits.
6. Pin a legacy build environment in an isolated VM or container.

**Exit condition:** all sources and dependencies have traceable provenance; no unresolved model or partition ambiguity.

## Phase 1 — untouched baseline build

1. Sync the exact platform and device sources using the pinned Cooper manifest.
2. Run scripts/apply-cooper-patches.sh to apply the device, kernel and MSM7K HAL changes idempotently.
3. Extract only required proprietary files from matching firmware, including the AR6000 driver/firmware, RIL, camera, audio, GPS, sensors and Adreno payloads.
4. Build the historical baseline without Kestrel customizations.
5. Save logs, tool versions, source revisions and artifact checksums.
6. Inspect image contents and sizes.

**Exit condition:** clean, repeatable build. This still does not prove the image boots.

## Phase 2 — baseline hardware validation

Test boot/recovery, display/touch, calls, SMS, mobile data, Wi-Fi, Bluetooth, audio, camera, sensors, GPS, storage and charging on hardware with a verified recovery route.

**Exit condition:** documented test results and no critical regression.

## Phase 3 — Kestrel experience

Source-level work now in place:
- KestrelHome launcher with a dynamic app list, foreground-only clock refresh, and direct Notes/Torch shortcuts.
- KestrelNotes local-only notes app using private SharedPreferences.
- KestrelTorch system app using the Cooper ledflash character device, plus kernel and init patches.
- Candidate legacy MSM7K camera HAL and Gingerbread camera-service patches.
- Kestrel Cooper product makefile that includes the three Kestrel apps and removes selected nonessential packages.
- Core app inventory identifying Gingerbread-era projects already present for Phone, Contacts, SMS/MMS, Clock, Calendar, Calculator, File Manager, Music, Gallery, Recorder, FM and Camera.

Remaining work:
1. Build the patched kernel separately and verify its module ABI before selecting it as TARGET_PREBUILT_KERNEL; the device-tree prebuilt kernel remains active by default.
2. Compile KestrelHome, KestrelNotes and KestrelTorch against the exact Gingerbread tree.
3. Resolve any API/build-system incompatibilities.
4. Confirm product makefile discovery and package selection.
5. Audit the final package list and estimated system image size.
6. Keep Camera and FM out of release claims until their HALs and hardware are validated.

Do not replace proven platform applications merely for branding. Customize only where it improves the feature-phone experience without increasing background load.

## Phase 4 — measured optimization

Collect idle and workload memory, boot time, battery drain and app launch measurements. Change one setting at a time and retain before/after evidence.

## Phase 5 — release packaging

Only after the previous gates pass: produce signed/unsigned package as appropriate, verify checksums, test recovery/rollback, and document exact installation steps. Never use a generic flash recipe.
