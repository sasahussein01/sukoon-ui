# Build notes — manual APK packaging

The demo APK is packaged by `tool/build_apk.py` (the sandbox blocks
Gradle/Java TCP, so `flutter build apk` cannot run here; on a normal
machine it works and none of this is needed).

## Hard requirements (learned from real-device failures)

1. **All AndroidX/coroutines runtime classes in dex** — v4 crashed on
   launch (`NoClassDefFoundError: StateFlowKt`) because transitive
   deps were missing. `tool/resolve_deps.py` resolves the full tree;
   `tool/check_apk_dex.py` verifies class *definitions*.
2. **`resources.arsc` STORED + 4-byte aligned** — v6 failed to install
   on Android 13 (SDK 33) with `-124: Targeting R+ requires the
   resources.arsc of installed APKs to be stored uncompressed and
   aligned on a 4-byte boundary`. Native `.so` files must also be
   STORED and page-aligned.

## Pipeline order (do not change)

1. Zip unsigned APK with `resources.arsc` and `lib/**/*.so` as
   `ZIP_STORED`, everything else deflated.
2. `zipalign -f -p 4 unsigned.apk aligned.apk` (`-p` page-aligns .so).
3. `apksigner sign` (debug key, same key across versions).
4. `apksigner verify --verbose` and `zipalign -c -v 4` must pass.
5. `python3 tool/check_apk_dex.py app.apk` must PASS — it now also
   checks arsc/.so compression method and data-offset alignment and
   fails loudly otherwise.
