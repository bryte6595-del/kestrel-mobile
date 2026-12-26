#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail() { echo "FAIL: $1" >&2; exit 1; }
pass() { echo "PASS: $1"; }

for path in \
  apps/KestrelHome/Android.mk \
  apps/KestrelHome/AndroidManifest.xml \
  apps/KestrelHome/src/org/kestrel/home/HomeActivity.java \
  apps/KestrelNotes/Android.mk \
  apps/KestrelNotes/AndroidManifest.xml \
  apps/KestrelNotes/src/org/kestrel/notes/NotesActivity.java \
  apps/KestrelTorch/Android.mk \
  apps/KestrelTorch/AndroidManifest.xml \
  apps/KestrelTorch/src/org/kestrel/torch/TorchActivity.java \
  products/AndroidProducts.mk \
  products/kestrel_cooper.mk \
  device/manifests/cooper.xml \
  device/vendor/patches/0001-preserve-inherited-product-values.patch \
  device/patches/0003-cooper-wlan-mac-on-driver-ready.patch \
  device/wifi/Android.mk \
  device/wifi/wlan_mac \
  scripts/apply-cooper-patches.sh \
  scripts/audit-cooper-vendor.sh \
  scripts/audit-cooper-module-abi.sh \
  scripts/audit-cooper-wifi-tools.sh \
  scripts/build-cooper-kernel.sh \
  scripts/install-legacy-build-tools.sh \
  device/kernel/patches/0004-match-cooper-module-vermagic.patch; do
  [[ -f "$ROOT/$path" ]] || fail "missing $path"
done
pass "required Kestrel apps, product, manifest and vendor integration files exist"

for app in KestrelHome KestrelNotes KestrelTorch; do
  grep -q 'android:minSdkVersion="10"' "$ROOT/apps/$app/AndroidManifest.xml" || fail "$app min SDK is not API 10"
done
pass "all three apps declare Android API 10 minimum"

grep -q 'android.intent.category.HOME' "$ROOT/apps/KestrelHome/AndroidManifest.xml" || fail "KestrelHome is not registered as HOME"
grep -q 'android.intent.category.LAUNCHER' "$ROOT/apps/KestrelNotes/AndroidManifest.xml" || fail "KestrelNotes is not registered in app launcher"
grep -q 'android.intent.category.LAUNCHER' "$ROOT/apps/KestrelTorch/AndroidManifest.xml" || fail "KestrelTorch is not registered in app launcher"
grep -q 'org.kestrel.notes.NotesActivity' "$ROOT/apps/KestrelHome/src/org/kestrel/home/HomeActivity.java" || fail "launcher does not expose the Notes shortcut"
grep -q 'org.kestrel.torch.TorchActivity' "$ROOT/apps/KestrelHome/src/org/kestrel/home/HomeActivity.java" || fail "launcher does not expose the Torch shortcut"
pass "launcher exposes direct Notes and Torch shortcuts"

grep -q 'android.widget.ScrollView' "$ROOT/apps/KestrelHome/src/org/kestrel/home/HomeActivity.java" || fail "launcher shortcuts are not scrollable"
grep -q 'untilNextMinute' "$ROOT/apps/KestrelHome/src/org/kestrel/home/HomeActivity.java" || fail "launcher clock is not aligned to minute boundaries"
pass "launcher supports small screens and avoids clock-timer drift"

if grep -Rqi 'android.permission.INTERNET' "$ROOT/apps/KestrelNotes/AndroidManifest.xml"; then
  fail "KestrelNotes unexpectedly requests internet permission"
fi
grep -q 'SharedPreferences' "$ROOT/apps/KestrelNotes/src/org/kestrel/notes/NotesActivity.java" || fail "Notes does not use local preferences storage"
pass "Notes has local storage and no internet permission"

grep -q 'android:sharedUserId="android.uid.system"' "$ROOT/apps/KestrelTorch/AndroidManifest.xml" || fail "KestrelTorch lacks system shared UID"
grep -q 'LOCAL_CERTIFICATE := platform' "$ROOT/apps/KestrelTorch/Android.mk" || fail "KestrelTorch is not platform-signed"
grep -q '/dev/ledflash' "$ROOT/apps/KestrelTorch/src/org/kestrel/torch/TorchActivity.java" || fail "KestrelTorch does not target the Cooper flash device"
grep -q 'output.write(new byte\[\]' "$ROOT/apps/KestrelTorch/src/org/kestrel/torch/TorchActivity.java" || fail "KestrelTorch command is not newline-terminated for the legacy driver"
grep -q 'copy_from_user' "$ROOT/device/kernel/patches/0001-ledflash-copy-user-buffer-safely.patch" || fail "LED flash write hardening patch is missing"
grep -q 'writeDevice(false)' "$ROOT/apps/KestrelTorch/src/org/kestrel/torch/TorchActivity.java" || fail "torch does not attempt a best-effort OFF after a failed write"
grep -q 'enabled = !offConfirmed' "$ROOT/apps/KestrelTorch/src/org/kestrel/torch/TorchActivity.java" || fail "torch incorrectly assumes OFF succeeded after an I/O failure"
grep -q 'Torch may still be on. Tap to retry OFF.' "$ROOT/apps/KestrelTorch/src/org/kestrel/torch/TorchActivity.java" || fail "torch does not expose an OFF retry when LED state is uncertain"
grep -q 'clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)' "$ROOT/apps/KestrelTorch/src/org/kestrel/torch/TorchActivity.java" || fail "torch does not release the screen-on flag when disabled"
pass "KestrelTorch uses the Cooper character device with safe failure cleanup"

grep -q 'KestrelHome' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include KestrelHome"
grep -q 'KestrelNotes' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include KestrelNotes"
grep -q 'KestrelTorch' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include KestrelTorch"
grep -q 'wlan_mac' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include Kestrel WLAN MAC helper"
grep -q 'vendor/samsung/cooper-qmuxd/proprietary/qmuxd:system/bin/qmuxd' "$ROOT/products/kestrel_cooper.mk" || fail "product does not use alternate Cooper qmuxd"
grep -q 'device/samsung/gio/prebuilt/wmiconfig:system/bin/wmiconfig' "$ROOT/products/kestrel_cooper.mk" || fail "product does not use AR6kSDK 3.0 wmiconfig"
grep -q 'vendor/samsung/cooper/proprietary/bin/wlan_tool:system/bin/wlan_tool' "$ROOT/products/kestrel_cooper.mk" || fail "product does not filter the empty wlan_tool placeholder"
grep -q 'device/samsung/cooper/device_cooper.mk' "$ROOT/products/kestrel_cooper.mk" || fail "product does not inherit Cooper device configuration"
grep -q 'PRODUCT_PACKAGES := $(filter-out' "$ROOT/products/kestrel_cooper.mk" || fail "product exclusions do not use GNU Make filter-out"
grep -q 'Phone' "$ROOT/products/kestrel_cooper.mk" || fail "product omits Phone"
grep -q 'Browser' "$ROOT/products/kestrel_cooper.mk" || fail "product omits Browser"
grep -q 'Camera' "$ROOT/products/kestrel_cooper.mk" || fail "product omits Camera"
grep -q 'toggleshutter' "$ROOT/products/kestrel_cooper.mk" || fail "product omits Cooper camera shutter helper"
grep -q 'Torch \\' "$ROOT/products/kestrel_cooper.mk" || fail "legacy Torch package is not excluded"
grep -q 'TARGET_PREBUILT_KERNEL := kernel/samsung/msm7x27/arch/arm/boot/zImage' "$ROOT/products/kestrel_cooper.mk" || fail "product does not select the patched Cooper kernel"
grep -q 'kernel/samsung/msm7x27/fs/cifs/cifs.ko:system/lib/modules/cifs.ko' "$ROOT/products/kestrel_cooper.mk" || fail "product does not select the matching built CIFS module"
grep -q '0004-match-cooper-module-vermagic.patch' "$ROOT/scripts/apply-cooper-patches.sh" || fail "kernel module vermagic patch is not applied by bootstrap"
grep -q '^export LOCALVERSION=
grep -q '0003-cooper-wlan-mac-on-driver-ready.patch' "$ROOT/scripts/apply-cooper-patches.sh" || fail "WLAN MAC helper init patch is not applied by bootstrap"
grep -q 'audit-cooper-wifi-tools.sh' "$ROOT/scripts/bootstrap-gingerbread.sh" || fail "bootstrap does not audit alternate Cooper Wi-Fi tools"
grep -qi 'camera' "$ROOT/device/patches/0002-cooper-enable-legacy-camera-hal.patch" || fail "legacy camera HAL selection patch is missing"
grep -q 'BOARD_USE_FROYO_LIBCAMERA := true' "$ROOT/device/patches/0002-cooper-enable-legacy-camera-hal.patch" || fail "legacy camera framework path is not selected"
pass "product retains Cooper phone, browser, camera and hardware packages while using KestrelTorch"

grep -q 'CyanogenMod/android_device_samsung_cooper' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not reference canonical CM7.2 Cooper tree"
grep -q 'androidarmv6/android_kernel_samsung_msm7x27' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include Cooper kernel candidate"
grep -q 'CM-Archive/android_hardware_msm7k' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin MSM7K camera HAL source"
grep -q 'CM-Archive/android_frameworks_base' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin Gingerbread camera framework"
grep -q 'stu1705/android_samsung_vendor_cooper' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include Cooper vendor payload project"
grep -q 'vo-1/android_vendor_samsung_cooper' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include alternate Cooper qmuxd project"
grep -q 'phiexz/android_device_samsung_gio' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include AR6kSDK 3.0 wmiconfig project"
grep -q 'revision="6b4e8db9ff2df1e551cabca962da8ac359e81bae"' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin alternate qmuxd source"
grep -q 'revision="a1bd84a3f2b315780c7cf947d888ddbfd2b113e2"' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin AR6kSDK 3.0 wmiconfig source"
grep -q 'revision="9f923fef59aa3839f6ac21ceb8865b779f7c7344"' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin the Cooper vendor payload revision"
grep -q 'kestrel-github' "$ROOT/device/manifests/cooper.xml" || fail "local manifest does not isolate its GitHub remote from the base manifest"
grep -q '<remove-project name="CM-Archive/android_frameworks_base" />' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not replace default frameworks/base before pinning"
grep -q '<remove-project name="CM-Archive/android_hardware_msm7k" />' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not replace default hardware/msm7k before pinning"
grep -q 'bryte6595-del/kestrel-mobile' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not reference Kestrel sources"
grep -A3 '<project name="bryte6595-del/kestrel-mobile"' "$ROOT/device/manifests/cooper.xml" | grep -Eq 'revision="[0-9a-f]{40}"' || fail "device manifest does not pin Kestrel source to an immutable commit SHA"
grep -q '0001-preserve-inherited-product-values.patch' "$ROOT/scripts/apply-cooper-patches.sh" || fail "vendor inheritance fix is not applied by bootstrap"
pass "local manifest pins CM7.2 Cooper device, kernel, vendor, framework and Kestrel sources"

echo
echo "Static source audit complete. This does not compile the apps or certify hardware compatibility."
 "$ROOT/scripts/build-cooper-kernel.sh" || fail "kernel build does not suppress the dirty-tree plus suffix"
grep -q '0003-cooper-wlan-mac-on-driver-ready.patch' "$ROOT/scripts/apply-cooper-patches.sh" || fail "WLAN MAC helper init patch is not applied by bootstrap"
grep -q 'audit-cooper-wifi-tools.sh' "$ROOT/scripts/bootstrap-gingerbread.sh" || fail "bootstrap does not audit alternate Cooper Wi-Fi tools"
grep -qi 'camera' "$ROOT/device/patches/0002-cooper-enable-legacy-camera-hal.patch" || fail "legacy camera HAL selection patch is missing"
grep -q 'BOARD_USE_FROYO_LIBCAMERA := true' "$ROOT/device/patches/0002-cooper-enable-legacy-camera-hal.patch" || fail "legacy camera framework path is not selected"
pass "product retains Cooper phone, browser, camera and hardware packages while using KestrelTorch"

grep -q 'CyanogenMod/android_device_samsung_cooper' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not reference canonical CM7.2 Cooper tree"
grep -q 'androidarmv6/android_kernel_samsung_msm7x27' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include Cooper kernel candidate"
grep -q 'CM-Archive/android_hardware_msm7k' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin MSM7K camera HAL source"
grep -q 'CM-Archive/android_frameworks_base' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin Gingerbread camera framework"
grep -q 'stu1705/android_samsung_vendor_cooper' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include Cooper vendor payload project"
grep -q 'vo-1/android_vendor_samsung_cooper' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include alternate Cooper qmuxd project"
grep -q 'phiexz/android_device_samsung_gio' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include AR6kSDK 3.0 wmiconfig project"
grep -q 'revision="6b4e8db9ff2df1e551cabca962da8ac359e81bae"' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin alternate qmuxd source"
grep -q 'revision="a1bd84a3f2b315780c7cf947d888ddbfd2b113e2"' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin AR6kSDK 3.0 wmiconfig source"
grep -q 'revision="9f923fef59aa3839f6ac21ceb8865b779f7c7344"' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin the Cooper vendor payload revision"
grep -q 'kestrel-github' "$ROOT/device/manifests/cooper.xml" || fail "local manifest does not isolate its GitHub remote from the base manifest"
grep -q '<remove-project name="CM-Archive/android_frameworks_base" />' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not replace default frameworks/base before pinning"
grep -q '<remove-project name="CM-Archive/android_hardware_msm7k" />' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not replace default hardware/msm7k before pinning"
grep -q 'bryte6595-del/kestrel-mobile' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not reference Kestrel sources"
grep -A3 '<project name="bryte6595-del/kestrel-mobile"' "$ROOT/device/manifests/cooper.xml" | grep -Eq 'revision="[0-9a-f]{40}"' || fail "device manifest does not pin Kestrel source to an immutable commit SHA"
grep -q '0001-preserve-inherited-product-values.patch' "$ROOT/scripts/apply-cooper-patches.sh" || fail "vendor inheritance fix is not applied by bootstrap"
pass "local manifest pins CM7.2 Cooper device, kernel, vendor, framework and Kestrel sources"

echo
echo "Static source audit complete. This does not compile the apps or certify hardware compatibility."
