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
  scripts/apply-cooper-patches.sh; do
  [[ -f "$ROOT/$path" ]] || fail "missing $path"
done
pass "required Kestrel app, product and manifest files exist"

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
pass "KestrelTorch uses the Cooper character device with platform identity, failure cleanup and conditional screen-on behavior"

grep -q 'KestrelHome' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include KestrelHome"
grep -q 'KestrelNotes' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include KestrelNotes"
grep -q 'KestrelTorch' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include KestrelTorch"
grep -q 'device/samsung/cooper/device_cooper.mk' "$ROOT/products/kestrel_cooper.mk" || fail "product does not inherit cooper device configuration"
grep -q 'PRODUCT_PACKAGES := $(filter-out' "$ROOT/products/kestrel_cooper.mk" || fail "product package exclusions do not use valid GNU Make filter-out"
grep -q 'Camera Torch SamsungServiceMode toggleshutter' "$ROOT/products/kestrel_cooper.mk" || fail "unvalidated camera and old Torch apps are not excluded"
grep -q 'PRODUCT_COPY_FILES := $(filter-out' "$ROOT/products/kestrel_cooper.mk" || fail "camera feature declarations are not filtered"
pass "product includes KestrelTorch while keeping unverified camera stack gated"

grep -q 'LineageOS/android_device_samsung_cooper' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not reference cooper tree"
grep -q 'androidarmv6/android_kernel_samsung_msm7x27' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not include the Cooper kernel candidate"
grep -q 'CM-Archive/android_hardware_msm7k' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin MSM7K camera HAL source"
grep -q 'CM-Archive/android_frameworks_base' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin Gingerbread camera framework"
grep -q '<remove-project name="CM-Archive/android_frameworks_base" />' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not replace the default frameworks/base project before pinning its camera-compatible revision"
grep -q '<remove-project name="CM-Archive/android_hardware_msm7k" />' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not replace the default hardware/msm7k project before pinning its reviewed revision"
grep -q 'bryte6595-del/kestrel-mobile' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not reference Kestrel sources"
grep -q 'revision="56ed40d8ab05c84d9364d481740820be11a0f72c"' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not pin the reviewed Kestrel optimization source revision"
pass "local manifest pins Cooper device/kernel, legacy camera framework/HAL and reviewed Kestrel source"

echo
echo "Static source audit complete. This does not compile the apps or certify hardware compatibility."
