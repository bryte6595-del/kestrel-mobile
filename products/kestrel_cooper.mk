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
PRODUCT_PACKAGES -= \
    Browser \
    Email \
    ADWLauncher \
    Launcher2 \
    CMWallpapers \
    CMStats \
    CMUpdateNotify \
    DSPManager \
    QuickSearchBox \
    Protips \
    Pacman \
    AndroidTerm

# Do not add Google Apps or cloud-dependent packages.
