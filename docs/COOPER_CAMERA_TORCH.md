# Cooper camera and torch hardware integration

Target is Samsung Galaxy Ace **GT-S5830** (cooper). Do not apply this work
to GT-S5830i / cooperve.

## Verified source evidence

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

The matching cyanogenmod_cooper_defconfig enables:
- CONFIG_MSM_CAMERA=y
- CONFIG_S5K4ECGX_COOPER=y
- CONFIG_MSM_CAMERA_FLASH=y

It disables CONFIG_MSM_CAMERA_V4L2. Therefore a generic HAL that expects
/dev/video0 is not the correct camera integration for this kernel.
An independent Cooper port confirms that its V4L2 test HAL only produces a
test pattern on the tested kernel; it does not receive live sensor frames.
The historical Gingerbread device tree also selects USE_CAMERA_STUB=true.
The real camera path needs a compatible Gingerbread-era Qualcomm/Samsung
camera HAL and its exact stock vendor dependencies, not a V4L2 wrapper.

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
  dependency; writes the verified one-byte control values to /dev/ledflash.
- device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch:
  hardens the old character driver write path.
- device/patches/0001-cooper-ledflash-permissions.patch: grants the
  system app access to the device node.
- Product definitions include KestrelTorch.

The app switches the light off when it leaves the foreground. If the node is
missing or access is denied, it reports that hardware is unavailable rather
than claiming success.

## Release gates

These source findings do not prove that the physical LED turns on. Before
calling torch supported:
1. Build the patched kernel and verify the device node appears at boot.
2. Verify the stock flash IC and GPIO wiring on the exact GT-S5830 hardware.
3. Test on/off repeatedly, app pause, process death, and reboot.
4. Measure current draw and check for thermal or LED overcurrent issues.

Before enabling camera:
1. Obtain and checksum-verify exact-model stock firmware.
2. Extract the proprietary camera HAL and its complete linker dependencies
offline from that stock image.
3. Match the HAL ABI to the Gingerbread framework and the kernel's MSM camera
   ioctl interface.
4. Enable camera features only after preview, still capture, flash and
   camera-close/reopen tests pass on hardware.

No phone installation is modified during this work. The source patch is not
yet applied to a built kernel, and neither app nor HAL has been compiled or
tested on physical hardware.
