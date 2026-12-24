#!/usr/bin/env python3
"""Regression guard for the v4 launch crash.

v4's manually packaged APK crashed on a real device with:
  NoClassDefFoundError: Failed resolution of:
  Lkotlinx/coroutines/flow/StateFlowKt;
  at androidx.lifecycle.LifecycleRegistry.<init>
  at io.flutter.embedding.android.FlutterActivity.<init>

because the dex was missing kotlinx-coroutines (and other transitive
AndroidX runtime classes). This script scans every classes*.dex in an
APK for the class descriptors that must be present for FlutterActivity
to construct, and exits nonzero if any is missing.

Usage: python3 tool/check_apk_dex.py path/to/app.apk
"""
import struct
import sys
import zipfile


def defined_classes(dex):
    """Parse a dex file's class_defs: the set of classes it DEFINES.

    A plain string scan is not enough: LifecycleRegistry's constant pool
    references StateFlowKt even when coroutines is absent (that is
    exactly how v4 crashed), so we check class definitions.
    """
    if dex[:4] != b"dex\n":
        return set()
    def u32(off):
        return struct.unpack_from("<I", dex, off)[0]
    string_count, string_off = u32(0x38), u32(0x3C)
    type_count, type_off = u32(0x40), u32(0x44)
    class_count, class_off = u32(0x60), u32(0x64)

    def read_string(idx):
        off = u32(string_off + idx * 4)
        # uleb128 length, then MUTF-8 bytes
        shift = 0
        while True:
            b = dex[off]
            off += 1
            if not (b & 0x80):
                break
            shift += 7
        end = dex.index(b"\x00", off)
        return dex[off:end].decode("utf-8", "replace")

    types = []
    for i in range(type_count):
        types.append(read_string(u32(type_off + i * 4)))
    defined = set()
    for i in range(class_count):
        class_idx = u32(class_off + i * 32)
        if class_idx < len(types):
            defined.add(types[class_idx])
    return defined


def packaging_problems(apk):
    """Android R+ install guard (error -124): resources.arsc must be
    STORED and 4-byte aligned; native .so must be STORED and
    page-aligned (4096). Returns list of problem strings."""
    problems = []
    with open(apk, "rb") as fh:
        raw = fh.read()
    with zipfile.ZipFile(apk) as z:
        for info in z.infolist():
            is_arsc = info.filename == "resources.arsc"
            is_so = info.filename.startswith("lib/") and info.filename.endswith(".so")
            if not (is_arsc or is_so):
                continue
            if info.compress_type != zipfile.ZIP_STORED:
                problems.append(
                    f"{info.filename}: compression={info.compress_type}, must be Stored")
                continue
            off = info.header_offset
            if raw[off:off + 4] != b"PK\x03\x04":
                problems.append(f"{info.filename}: bad local header")
                continue
            name_len, extra_len = struct.unpack_from("<HH", raw, off + 26)
            data_off = off + 30 + name_len + extra_len
            align = 4096 if is_so else 4
            status = "OK  " if data_off % align == 0 else "MISS"
            print(f"{status} {info.filename} Stored, data offset {data_off} "
                  f"(align {align})")
            if data_off % align != 0:
                problems.append(
                    f"{info.filename}: data offset {data_off} not {align}-aligned")
    return problems

REQUIRED = [
    # The exact class from the v4 crash, plus its coroutines family.
    "Lkotlinx/coroutines/flow/StateFlowKt;",
    "Lkotlinx/coroutines/flow/MutableStateFlow;",
    "Lkotlinx/coroutines/flow/StateFlow;",
    "Lkotlinx/coroutines/android/AndroidDispatcherFactory;",
    "Lkotlinx/coroutines/Dispatchers;",
    # Kotlin runtime.
    "Lkotlin/Unit;",
    "Lkotlin/jvm/internal/Intrinsics;",
    # Lifecycle (LifecycleRegistry is constructed by FlutterActivity).
    "Landroidx/lifecycle/LifecycleRegistry;",
    "Landroidx/lifecycle/LifecycleOwner;",
    "Landroidx/lifecycle/ViewModelStore;",
    "Landroidx/lifecycle/ProcessLifecycleInitializer;",
    # Activity / fragment / savedstate / core.
    "Landroidx/activity/ComponentActivity;",
    "Landroidx/fragment/app/FragmentActivity;",
    "Landroidx/savedstate/SavedStateRegistry;",
    "Landroidx/core/content/ContextCompat;",
    "Landroidx/startup/InitializationProvider;",
    "Landroidx/profileinstaller/ProfileInstallerInitializer;",
    # Flutter embedding + demo host.
    "Lio/flutter/embedding/android/FlutterActivity;",
    "Lio/flutter/embedding/engine/FlutterEngine;",
    "Lcom/sukoon/sukoon_demo/MainActivity;",
]

REQUIRED_ENTRIES = [
    "META-INF/services/kotlinx.coroutines.internal.MainDispatcherFactory",
    "lib/arm64-v8a/libflutter.so",
    "lib/arm64-v8a/libapp.so",
    "assets/flutter_assets/AssetManifest.bin",
]


def main():
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    apk = sys.argv[1]
    with zipfile.ZipFile(apk) as z:
        names = z.namelist()
        dex_names = [n for n in names
                     if n.startswith("classes") and n.endswith(".dex")]
        defined = set()
        total = 0
        for n in dex_names:
            data = z.read(n)
            total += len(data)
            defined |= defined_classes(data)
    print(f"dex bytes scanned: {total} ({len(dex_names)} dex files), "
          f"{len(defined)} classes defined")
    missing = []
    for cls in REQUIRED:
        found = cls in defined
        print(f"{'OK  ' if found else 'MISS'} {cls}")
        if not found:
            missing.append(cls)
    for entry in REQUIRED_ENTRIES:
        found = entry in names
        print(f"{'OK  ' if found else 'MISS'} entry {entry}")
        if not found:
            missing.append(entry)
    problems = packaging_problems(apk)
    for prob in problems:
        print(f"MISS packaging: {prob}")
    if missing or problems:
        print(f"\nFAIL: {len(missing)} missing item(s), "
              f"{len(problems)} packaging problem(s) — this APK would "
              "fail to install or crash on launch.")
        return 1
    print("\nPASS: runtime classes present; resources.arsc/.so Stored "
          "and aligned (R+ install-safe).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
