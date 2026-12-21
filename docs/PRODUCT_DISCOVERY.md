# Product discovery and build invocation

The candidate Gingerbread build system's `build/core/product.mk` was inspected directly.

Its `_find-android-products-files` function searches:
- `device/` for `AndroidProducts.mk`
- `vendor/` for `AndroidProducts.mk`
- the platform's standard product directory

The Kestrel manifest checks out this repository at `vendor/kestrel`. Therefore `vendor/kestrel/products/AndroidProducts.mk` is within the historical discovery search and registers `kestrel_cooper.mk`. The product definition is discoverable without modifying the platform tree.

The Gingerbread CyanogenMod `envsetup.sh` does **not** automatically source arbitrary `vendor/*/vendorsetup.sh` files. It sources only the CyanogenMod vendor setup scripts. An earlier experiment adding a root-level Kestrel `vendorsetup.sh` was therefore removed rather than leaving a misleading, unused hook.

After source sync and environment setup, invoke the product directly:

```sh
lunch kestrel_cooper-eng
```

The product name is `kestrel_cooper`, and its product makefile is registered in `vendor/kestrel/products/AndroidProducts.mk`.

## Still unverified

This is a source-level compatibility finding based on the historical Makefiles. The product has not yet been evaluated by a real `lunch` command in a complete synced tree. That validation must confirm:
- the local manifest syncs both projects to their pinned revisions;
- product parsing succeeds;
- all inherited device makefiles and overlays exist;
- KestrelHome and KestrelNotes are recognized as build modules;
- the resulting package list excludes the intended applications;
- proprietary vendor makefiles and every required prebuilt file are available.

Do not treat source discovery as proof of a successful ROM build.
