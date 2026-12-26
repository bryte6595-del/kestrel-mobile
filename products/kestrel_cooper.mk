# Kestrel Mobile product for Samsung Galaxy Ace GT-S5830 (cooper).
# The local manifest pins the CM7.2 device tree, kernel and external vendor payloads.
# Build scripts/build-cooper-kernel.sh before invoking the Android system build.
TARGET_PREBUILT_KERNEL := kernel/samsung/msm7x27/arch/arm/boot/zImage

$(call inherit-product, device/samsung/cooper/device_cooper.mk)

PRODUCT_NAME := kestrel_cooper
PRODUCT_DEVICE := cooper
PRODUCT_MODEL := Kestrel Mobile (GT-S5830)
PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := Samsung

# The legacy vendor makefile is patched to append rather than erase inherited
# CM7.2 product lists. Remove nonessential CM extras after inheritance.
PRODUCT_PACKAGES := $(filter-out \
    Email ADWLauncher Launcher2 CMWallpapers CMStats CMUpdateNotify \
    DSPManager QuickSearchBox Protips Pacman AndroidTerm Torch \
    LiveWallpapers LiveWallpapersPicker MagicSmokeWallpapers \
    VisualizationWallpapers librs_jni SamsungServiceMode, \
    $(PRODUCT_PACKAGES))

# Restore the essential Cooper device packages explicitly. This also protects
# the product from historical vendor makefile ordering and package-list changes.
PRODUCT_PACKAGES += \
    Phone \
    Contacts \
    ContactsProvider \
    Mms \
    TelephonyProvider \
    Settings \
    PackageInstaller \
    Browser \
    FileManager \
    Camera \
    Bluetooth \
    Calculator \
    Calendar \
    DeskClock \
    Gallery \
    SoundRecorder \
    Music \
    Stk \
    Superuser \
    libOmxCore \
    libOmxVidEnc \
    FM \
    make_ext4fs \
    rzscontrol \
    bdaddr_read \
    toggleshutter \
    dexpreopt \
    e2fsck \
    brcm_patchram_plus \
    copybit.cooper \
    lights.cooper \
    gralloc.cooper \
    setup_fs \
    screencap \
    sec_touchscreen.kcm \
    sec_jack.kcm \
    sec_key.kcm

# Kestrel-owned lightweight launcher and utilities.
PRODUCT_PACKAGES += \
    KestrelHome \
    KestrelNotes \
    KestrelTorch \
    wlan_mac

# Replace the device-tree CIFS module with the one built alongside the Kestrel kernel.
# TUN is built into this kernel config, so do not ship/load the stale tun.ko.
PRODUCT_COPY_FILES := $(filter-out \
    device/samsung/cooper/prebuilt/cifs.ko:system/lib/modules/cifs.ko \
    device/samsung/cooper/prebuilt/tun.ko:system/lib/modules/tun.ko \
    vendor/samsung/cooper/proprietary/bin/qmuxd:system/bin/qmuxd \
    vendor/samsung/cooper/proprietary/bin/wlan_mac:system/bin/wlan_mac \
    vendor/samsung/cooper/proprietary/bin/wlan_tool:system/bin/wlan_tool \
    vendor/samsung/cooper/proprietary/bin/wmiconfig:system/bin/wmiconfig, \
    $(PRODUCT_COPY_FILES))
PRODUCT_COPY_FILES += \
    kernel/samsung/msm7x27/fs/cifs/cifs.ko:system/lib/modules/cifs.ko \
    vendor/samsung/cooper-qmuxd/proprietary/qmuxd:system/bin/qmuxd \
    device/samsung/gio/prebuilt/wmiconfig:system/bin/wmiconfig

# The Cooper legacy camera HAL is enabled by the mandatory Kestrel device and
# framework patches. Keep the device tree's camera/autofocus/flash permissions.
# The vendor audit verifies blob presence; runtime camera behavior remains a
# physical-device release gate.

# Do not add Google Apps or cloud-dependent packages.
