# Android source manifest locking

The candidate platform manifest is an archive of a Gingerbread-era CyanogenMod source tree. Its default project revision is the branch name `gingerbread`, and several individual projects explicitly override that with moving names such as `master`. Pinning only the manifest repository commit does not freeze the revisions of every Android source project.

The local Cooper manifest now pins:
- the Cooper GT-S5830 device tree;
- a Cooper 2.6.35.7 kernel-source candidate;
- the Gingerbread frameworks/base camera service;
- the MSM7K legacy Qualcomm camera HAL source;
- Kestrel's product and app repository.

The kernel is explicitly a candidate. The product still selects the device-tree prebuilt kernel until the source kernel is built and its proprietary Wi-Fi/storage module ABI is verified. The source patches must be applied with `scripts/apply-cooper-patches.sh`; that script verifies exact source revisions and is safe to run repeatedly.

The full Android platform checkout is **not yet fully locked**.

## Lock generation

After the complete platform source has been synced on a suitable build host, run:

```sh
bash vendor/kestrel/scripts/freeze-repo-manifest.sh
```

The script runs `repo manifest -r` and writes:

`vendor/kestrel/manifests/gingerbread-lock.xml`

It then checks that every project in the generated manifest has a 40-character commit SHA. If any project is still represented by a branch or tag, the script fails and lists the unpinned projects.

The resulting lock file should be reviewed and committed to the Kestrel repository. Future clean checkouts should use that frozen manifest rather than syncing moving branches. Keep the original source manifest and this lock file together for provenance.

## Current limitation

The platform source has not yet been synced as a complete repo client, so no full project lock file exists. The current branch and manifest commit are research references only. A reproducible build cannot be claimed until the lock-generation script passes on the full checkout and a clean build from that lock succeeds.

## Local manifest overrides

The upstream Gingerbread `default.xml` already defines `frameworks/base` and `hardware/msm7k`. The Cooper local manifest must remove those exact default projects before adding the reviewed camera-compatible revisions at the same checkout paths. Without the two `remove-project` entries, the repo manifest can contain duplicate checkout paths and fail during manifest parsing/sync. The static app audit asserts both replacements are present. The full `repo init` and `repo sync` still need to be run on the dedicated legacy build host.
