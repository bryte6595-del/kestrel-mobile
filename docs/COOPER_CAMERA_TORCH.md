# Cooper camera and torch hardware integration

Target is Samsung Galaxy Ace **GT-S5830** (cooper). Do not apply this work
to GT-S5830i / cooperve.

## Verified kernel and sensor path

Reference kernel:
- Repository: https://github.com/androidarmv6/android_kernel_samsung_msm7x27
- Revision: e1efa8d7e72b8d980f94eff9c6e0376ac6178772
- Kernel version in its Cooper defconfig: Linux 2.6.35.7.

The Cooper kernel source contains:
- drivers/media/video/msm/s5k4ecgx_cooper.c and its register tables.
- drivers/media/video/msm/msm_camera.c and Qualcomm MSM camera support.
- drivers/media/video/msm/flash.c.
- drivers/media/video/msm/ledflash_cooper.c.
- The MSM camera Makefile builds both s5k4ecgx_cooper.o and
  ledflash_cooper.o when CONFIG_S5K4ECGX_COOPER=y.

The matching cyanogenmod_cooper_defconfig enables CONFIG_MSM_CAMERA=y,
CONFIG_S5K4ECGX_COOPER=y and CONFIG_MSM_CAMERA_FLASH=y. It disables
CONFIG_MSM_CAMERA_V4L2. A generic V4L2 HAL expecting /dev/video0 is therefore
not the correct camera integration for this kernel.

## Camera HAL route found

The pinned Gingerbread platform source provides the old MSM7K Qualcomm camera
HAL in hardware/msm7k/libcamera. Its QualcommCameraHardware.cpp exports
HAL_openCameraHardware and dynamically loads liboemcamera.so. The matching
Gingerbread frameworks/base CameraService.cpp calls HAL_openCameraHardware
when BOARD_USE_FROYO_LIBCAMERA is enabled, and its libcameraservice Android.mk
defines that compatibility flag.

The candidate Cooper device tree currently sets USE_CAMERA_STUB:= true and
comments out BOARD_USE_FROYO_LIBCAMERA. The platform MSM7K libcamera Android.mk
also sets BUILD_OLD_LIBCAMERA blank, so the HAL is not built by default.
Kestrel now carries two candidate patches:
- device/patches/0002-cooper-enable-legacy-camera-hal.patch changes the Cooper
  BoardConfig to use the non-stub service and the Froyo compatibility path.
- platform/patches/0001-msm7k-build-legacy-camera-hal.patch enables the
  Qualcomm MSM7K HAL build.

Together these select the legacy camera service path and build the HAL that
uses liboemcamera.so. The Cooper kernel source has the matching legacy MSM
camera ioctl stack and S5K4ECGX sensor driver. This is a technically coherent
source route, not yet a successful build or proof of camera capture.

The independent Cooper device tree's historical extraction script also lists
liboemcamera.so, libarccamera.so, libseccamera.so, libseccameraadaptor.so and
libcamera.so as device vendor payloads. Kestrel's offline stock extractor preserves libcamera.so as an optional
reference-only artifact for ABI comparison. It is deliberately not emitted as
a product copy rule because Kestrel's selected source build also produces
libcamera.so; installing both would create a collision. Framework-owned
libcamera_client.so and libcameraservice.so remain excluded. The
extractor still must be run against an exact-model, checksum-verified stock
firmware image; the current CyanogenMod installation is not used as a source.

An independent Cooper port confirms that its V4L2 test HAL only produces a
test pattern on its tested kernel; it does not receive live sensor frames.
Kestrel will use the legacy MSM camera interface instead of transplanting
that Donut V4L2 experiment.

## Torch hardware path

The original device init script assigns /dev/ledflash to root:system. The
kernel's Cooper LED-flash driver registers a character device named
ledflash (major 230, minor 0). Its write handler implements:
- ASCII 1: set CAM_FLASH_ENSET high.
- ASCII 0: set CAM_FLASH_ENSET low and CAM_FLASH_FLEN low.
- A read: set both flash GPIOs low and enter shutdown mode.

The old write handler dereferenced the userspace buffer directly. Kestrel
carries a patch that copies the value with copy_from_user and accepts only
1 or 0 (optionally followed by newline). The device init patch grants mode
0660 to root:system, matching the platform-signed android.uid.system
KestrelTorch app.

## Kestrel implementation added

- apps/KestrelTorch: small Android API 10 system app, no camera API
  dependency; writes newline-terminated two-byte control values to /dev/ledflash. This is accepted by the hardened driver and gives the original atoi()-based driver a definite terminator.
- KestrelHome has a direct Torch shortcut.
- device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch:
  hardens the old character driver write path.
- device/patches/0001-cooper-ledflash-permissions.patch: grants the
  system app access to the device node.
- Product definitions include KestrelTorch and exclude the older generic
  Torch app to avoid duplicate flashlight entries.
- CI checks that the kernel and device patches apply to pinned sources and
  that the product and app wiring remain consistent.

The app writes two bytes (ASCII 0 or 1 followed by newline). That newline is
important: the original driver calls atoi() directly on the userspace pointer,
so the terminator makes it stop at the end of the supplied command even when
the prebuilt kernel is still in use. The app also sends OFF on startup before
allowing the user to enable the light, and sends OFF when it leaves the
foreground. The kernel patch remains the preferred hardening: it uses
copy_from_user and resets ENSET/FLEN with the required delay before torch mode.
If the node is missing or access is denied, the app reports hardware
unavailable rather than claiming success.

## Release gates

These source findings do not prove that the physical LED turns on. Before
calling torch supported:
1. Build the patched kernel and verify the device node appears at boot.
2. Verify the stock flash IC and GPIO wiring on the exact GT-S5830 hardware.
3. Test on/off repeatedly, app pause, process death, and reboot.
4. Measure current draw and check for thermal or LED overcurrent issues.

Before enabling camera features in the product:
1. Obtain and checksum-verify exact-model stock firmware.
2. Extract liboemcamera.so and its dependencies offline from that stock image.
3. Build the patched MSM7K camera HAL and Gingerbread camera service.
4. Verify the final libcamera linkage and dynamic symbols against the stock
   vendor libraries.
5. Test camera preview, still capture, autofocus, flash and close/reopen on
   physical hardware.

No phone installation is modified during this work. The kernel and camera
patches are source-level candidates; neither app nor HAL has been compiled or
tested on physical hardware.
