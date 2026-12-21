# Kestrel Mobile product for Samsung Galaxy Ace GT-S5830 (cooper).
# The upstream device tree remains a dependency until its audit blockers are resolved.

$(call inherit-product, device/samsung/cooper/device_cooper.mk)

PRODUCT_NAME := kestrel_cooper
PRODUCT_DEVICE := cooper
PRODUCT_MODEL := Kestrel Mobile (GT-S5830)

# Kestrel-owned applications. The Kestrel repository is checked out at vendor/kestrel.
PRODUCT_PACKAGES += \
    KestrelHome \
    KestrelNotes

# Keep the default image lean. Core phone utilities remain in the platform.
# GNU Make has no "-=" variable assignment operator; use filter-out.
PRODUCT_PACKAGES := $(filter-out \
    Browser Email ADWLauncher Launcher2 CMWallpapers CMStats \
    CMUpdateNotify DSPManager QuickSearchBox Protips Pacman AndroidTerm Camera, \
    $(PRODUCT_PACKAGES))

# The audited upstream BoardConfig still selects USE_CAMERA_STUB=true.
# Do not advertise autofocus/flash camera features until a real cooper
# camera HAL has been integrated and tested.
PRODUCT_COPY_FILES := $(filter-out \
    frameworks/base/data/etc/android.hardware.camera.autofocus.xml:system/etc/permissions/android.hardware.camera.autofocus.xml \
    frameworks/base/data/etc/android.hardware.camera.flash-autofocus.xml:system/etc/permissions/android.hardware.camera.flash-autofocus.xml, \
    $(PRODUCT_COPY_FILES))

# Do not add Google Apps or cloud-dependent packages.

# The audited upstream BoardConfig still selects USE_CAMERA_STUB=true.
# Do not advertise autofocus/flash camera features or ship the Camera app
# until a real cooper camera HAL has been integrated and tested.
PRODUCT_PACKAGES -= Camera
PRODUCT_COPY_FILES -= \
    frameworks/base/data/etc/android.hardware.camera.autofocus.xml:system/etc/permissions/android.hardware.camera.autofocus.xml \
    frameworks/base/data/etc/android.hardware.camera.flash-autofocus.xml:system/etc/permissions/android.hardware.camera.flash-autofocus.xml
