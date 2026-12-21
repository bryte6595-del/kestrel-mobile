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
  products/AndroidProducts.mk \
  products/kestrel_cooper.mk \
  device/manifests/cooper.xml; do
  [[ -f "$ROOT/$path" ]] || fail "missing $path"
done
pass "required Kestrel app, product and manifest files exist"

grep -q 'android:minSdkVersion="10"' "$ROOT/apps/KestrelHome/AndroidManifest.xml" || fail "KestrelHome min SDK is not API 10"
grep -q 'android:minSdkVersion="10"' "$ROOT/apps/KestrelNotes/AndroidManifest.xml" || fail "KestrelNotes min SDK is not API 10"
pass "both apps declare Android API 10 minimum"

grep -q 'android.intent.category.HOME' "$ROOT/apps/KestrelHome/AndroidManifest.xml" || fail "KestrelHome is not registered as HOME"
grep -q 'android.intent.category.LAUNCHER' "$ROOT/apps/KestrelNotes/AndroidManifest.xml" || fail "KestrelNotes is not registered in app launcher"
pass "launcher intent filters are present"
grep -q 'org.kestrel.notes.NotesActivity' "$ROOT/apps/KestrelHome/src/org/kestrel/home/HomeActivity.java" || fail "launcher does not expose the Notes shortcut"
pass "Kestrel Notes is directly reachable from the home screen"

if grep -Rqi 'android.permission.INTERNET' "$ROOT/apps/KestrelNotes/AndroidManifest.xml"; then
  fail "KestrelNotes unexpectedly requests internet permission"
fi
grep -q 'SharedPreferences' "$ROOT/apps/KestrelNotes/src/org/kestrel/notes/NotesActivity.java" || fail "Notes does not use local preferences storage"
pass "Notes has local storage and no internet permission"

grep -q 'KestrelHome' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include KestrelHome"
grep -q 'KestrelNotes' "$ROOT/products/kestrel_cooper.mk" || fail "product does not include KestrelNotes"
grep -q 'device/samsung/cooper/device_cooper.mk' "$ROOT/products/kestrel_cooper.mk" || fail "product does not inherit cooper device configuration"
grep -q 'PRODUCT_PACKAGES := $(filter-out' "$ROOT/products/kestrel_cooper.mk" || fail "product package exclusions do not use valid GNU Make filter-out"
grep -q 'Camera,' "$ROOT/products/kestrel_cooper.mk" || fail "unvalidated camera app is not excluded"
grep -q 'PRODUCT_COPY_FILES := $(filter-out' "$ROOT/products/kestrel_cooper.mk" || fail "camera feature declarations are not filtered"
pass "camera app and feature declarations stay disabled until HAL validation"

grep -q 'LineageOS/android_device_samsung_cooper' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not reference cooper tree"
grep -q 'bryte6595-del/kestrel-mobile' "$ROOT/device/manifests/cooper.xml" || fail "device manifest does not reference Kestrel sources"
pass "local manifest references both pinned source projects"

echo
echo "Static source audit complete. This does not compile the apps or certify hardware compatibility."
