#!/usr/bin/env python3
"""Manual APK packaging with FULL AndroidX dependency closure.

Why: sandbox blocks Java TCP, so Gradle cannot run. Unlike v2-v4 (which
dexed only a hand-picked jar subset and crashed on device with
NoClassDefFoundError: kotlinx/coroutines/flow/StateFlowKt), this script:
  1. uses deps resolved by resolve_deps.py (Gradle-metadata transitive
     closure of the Flutter embedding POM),
  2. merges every AAR's AndroidManifest entries + resources (aapt2
     --extra-packages so library R classes get correct IDs),
  3. dexes flutter.jar + app classes + ALL dependency jars (multidex),
  4. copies META-INF/services (coroutines MainDispatcherFactory etc.),
  5. zipaligns + debug-signs + verifies.
"""
import os
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
import zipfile

HOME = os.path.expanduser("~")
SDK = f"{HOME}/workspace/toolchains/android-sdk"
BT = f"{SDK}/build-tools/36.0.0"
ANDROID_JAR = f"{SDK}/platforms/android-36/android.jar"
FLUTTER_JAR = (f"{HOME}/workspace/toolchains/flutter/bin/cache/artifacts/"
               "engine/android-arm64-release/flutter.jar")
JAVA_HOME = f"{HOME}/workspace/toolchains/jdk"
ANDROID_NS = "http://schemas.android.com/apk/res/android"
TOOLS_NS = "http://schemas.android.com/tools"
ET.register_namespace("android", ANDROID_NS)
ET.register_namespace("tools", TOOLS_NS)


def run(cmd, **kw):
    print("+", " ".join(cmd[:6]), "..." if len(cmd) > 6 else "")
    env = dict(os.environ, JAVA_HOME=JAVA_HOME,
               PATH=f"{JAVA_HOME}/bin:" + os.environ["PATH"])
    subprocess.run(cmd, check=True, env=env, **kw)


def main():
    demo = sys.argv[1]          # example/ dir
    deps_dir = sys.argv[2]      # resolved deps
    work = sys.argv[3]          # scratch
    out_apk = sys.argv[4]
    version_name = sys.argv[5] if len(sys.argv) > 5 else "6.0.0"
    version_code = sys.argv[6] if len(sys.argv) > 6 else "6"
    package = "com.sukoon.sukoon_demo"

    if os.path.exists(work):
        shutil.rmtree(work)
    for d in ("jars", "gen", "classes", "dex", "apk", "aar", "res"):
        os.makedirs(os.path.join(work, d))

    # ---- unpack AARs / collect jars, res, manifests, jni, services ----
    jars = []
    res_dirs = []
    lib_packages = []
    manifest_fragments = []
    services = {}
    jni_libs = []
    for fname in sorted(os.listdir(deps_dir)):
        path = os.path.join(deps_dir, fname)
        if fname.endswith(".jar"):
            jars.append(path)
            with zipfile.ZipFile(path) as z:
                for name in z.namelist():
                    if name.startswith("META-INF/services/") and \
                            not name.endswith("/"):
                        services.setdefault(name, set()).update(
                            z.read(name).decode().split())
        elif fname.endswith(".aar"):
            dest = os.path.join(work, "aar", fname[:-4])
            os.makedirs(dest)
            with zipfile.ZipFile(path) as z:
                z.extractall(dest)
                for name in z.namelist():
                    if name.startswith("META-INF/services/") and \
                            not name.endswith("/"):
                        services.setdefault(name, set()).update(
                            z.read(name).decode().split())
            cj = os.path.join(dest, "classes.jar")
            if os.path.exists(cj):
                jars.append(cj)
            # nested libs/*.jar inside AAR
            libs = os.path.join(dest, "libs")
            if os.path.isdir(libs):
                for f in os.listdir(libs):
                    if f.endswith(".jar"):
                        jars.append(os.path.join(libs, f))
            res = os.path.join(dest, "res")
            if os.path.isdir(res) and os.listdir(res):
                res_dirs.append(res)
            jni = os.path.join(dest, "jni", "arm64-v8a")
            if os.path.isdir(jni):
                for f in os.listdir(jni):
                    if f.endswith(".so"):
                        jni_libs.append(os.path.join(jni, f))
            mf = os.path.join(dest, "AndroidManifest.xml")
            if os.path.exists(mf):
                try:
                    root = ET.parse(mf).getroot()
                except ET.ParseError:
                    root = None
                if root is not None:
                    pkg = root.get("package")
                    if pkg:
                        lib_packages.append(pkg)
                    manifest_fragments.append(root)
    print(f"jars={len(jars)} res_dirs={len(res_dirs)} "
          f"lib_packages={len(lib_packages)} services={list(services)}")

    # ---- merged manifest ----
    app_mf = os.path.join(demo, "android/app/src/main/AndroidManifest.xml")
    tree = ET.parse(app_mf)
    root = tree.getroot()
    root.set("package", package)
    app_el = root.find("application")
    app_el.set(f"{{{ANDROID_NS}}}name", "android.app.Application")
    seen = set()
    for el in list(app_el):
        seen.add((el.tag, el.get(f"{{{ANDROID_NS}}}name")))
    for frag in manifest_fragments:
        for child in frag:
            if child.tag in ("uses-permission", "uses-feature",
                             "uses-sdk", "queries"):
                if child.tag == "uses-sdk":
                    continue
                key = (child.tag, child.get(f"{{{ANDROID_NS}}}name"))
                if key not in seen:
                    seen.add(key)
                    root.append(child)
            elif child.tag == "application":
                for el in child:
                    if el.get(f"{{{TOOLS_NS}}}node") == "remove":
                        continue
                    key = (el.tag, el.get(f"{{{ANDROID_NS}}}name"))
                    if key in seen:
                        continue
                    seen.add(key)
                    # resolve placeholders
                    for node in el.iter():
                        for k, v in list(node.attrib.items()):
                            node.set(k, v.replace("${applicationId}",
                                                  package)
                                     .replace("${applicationName}",
                                              "android.app.Application"))
                    app_el.append(el)
    merged_mf = os.path.join(work, "AndroidManifest.xml")
    tree.write(merged_mf, encoding="utf-8", xml_declaration=True)
    print("merged manifest entries:", len(seen))

    # ---- resources ----
    compiled = []
    app_res = os.path.join(demo, "android/app/src/main/res")
    for i, res in enumerate([app_res] + res_dirs):
        out = os.path.join(work, "res", f"res{i}.zip")
        run([f"{BT}/aapt2", "compile", "--dir", res, "-o", out])
        compiled.append(out)
    base_apk = os.path.join(work, "base.apk")
    link = [f"{BT}/aapt2", "link", "-I", ANDROID_JAR,
            "--manifest", merged_mf, "--java", os.path.join(work, "gen"),
            "--min-sdk-version", "24", "--target-sdk-version", "36",
            "--version-code", version_code, "--version-name", version_name,
            "--auto-add-overlay", "-o", base_apk]
    if lib_packages:
        link += ["--extra-packages", ":".join(sorted(set(lib_packages)))]
    link += compiled
    run(link)

    # ---- compile Java ----
    sources = []
    for dirpath, _, files in os.walk(os.path.join(work, "gen")):
        for f in files:
            if f.endswith(".java"):
                sources.append(os.path.join(dirpath, f))
    java_root = os.path.join(demo, "android/app/src/main/java")
    for dirpath, _, files in os.walk(java_root):
        for f in files:
            if f.endswith(".java"):
                sources.append(os.path.join(dirpath, f))
    cp = ":".join([ANDROID_JAR, FLUTTER_JAR] + jars)
    src_list = os.path.join(work, "sources.txt")
    open(src_list, "w").write("\n".join(sources))
    run([f"{JAVA_HOME}/bin/javac", "-source", "17", "-target", "17",
         "-cp", cp, "-d", os.path.join(work, "classes"), f"@{src_list}"])

    # flutter.jar classes without native libs
    flutter_classes = os.path.join(work, "flutter_classes")
    with zipfile.ZipFile(FLUTTER_JAR) as z:
        for name in z.namelist():
            if not name.startswith("lib/"):
                z.extract(name, flutter_classes)
    flutter_jar = os.path.join(work, "jars", "flutter.jar")
    run([f"{JAVA_HOME}/bin/jar", "cf", flutter_jar, "-C", flutter_classes, "."])
    app_jar = os.path.join(work, "jars", "app-classes.jar")
    run([f"{JAVA_HOME}/bin/jar", "cf", app_jar, "-C",
         os.path.join(work, "classes"), "."])

    # ---- dex everything (multidex) ----
    run([f"{BT}/d8", "--release", "--min-api", "24", "--lib", ANDROID_JAR,
         "--output", os.path.join(work, "dex"),
         flutter_jar, app_jar] + jars)
    dex_files = sorted(f for f in os.listdir(os.path.join(work, "dex"))
                       if f.endswith(".dex"))
    print("dex files:", dex_files)

    # ---- assemble ----
    apk_dir = os.path.join(work, "apk")
    with zipfile.ZipFile(base_apk) as z:
        z.extractall(apk_dir)
    for d in dex_files:
        shutil.copy(os.path.join(work, "dex", d), apk_dir)
    os.makedirs(os.path.join(apk_dir, "lib/arm64-v8a"), exist_ok=True)
    with zipfile.ZipFile(FLUTTER_JAR) as z:
        z.extract("lib/arm64-v8a/libflutter.so", apk_dir)
    for so in jni_libs:
        shutil.copy(so, os.path.join(apk_dir, "lib/arm64-v8a"))
    # AOT + assets from flutter assemble output
    build_dir = os.path.join(demo, ".dart_tool/flutter_build")
    app_so = assets = None
    for dirpath, dirnames, files in os.walk(build_dir):
        if "app.so" in files and "arm64" in dirpath or \
                ("app.so" in files and app_so is None):
            app_so = os.path.join(dirpath, "app.so")
        if os.path.basename(dirpath) == "flutter_assets":
            assets = dirpath
    # flutter assemble --output=build/flutter_assemble layout (v5):
    assemble_out = os.path.join(demo, "build/flutter_assemble")
    if os.path.exists(os.path.join(assemble_out, "flutter_assets",
                                   "AssetManifest.bin")):
        assets = os.path.join(assemble_out, "flutter_assets")
        cand = os.path.join(assemble_out, "arm64-v8a/app.so")
        if os.path.exists(cand):
            app_so = cand
    elif os.path.exists(os.path.join(assemble_out, "AssetManifest.bin")):
        assets = assemble_out
        cand = os.path.join(assemble_out, "arm64-v8a/app.so")
        if os.path.exists(cand):
            app_so = cand
    assert app_so and assets, f"assemble output missing: {app_so} {assets}"
    shutil.copy(app_so, os.path.join(apk_dir, "lib/arm64-v8a/libapp.so"))
    shutil.copytree(
        assets, os.path.join(apk_dir, "assets/flutter_assets"),
        ignore=shutil.ignore_patterns("arm64-v8a", "app.so"))
    # services
    for name, providers in services.items():
        dest = os.path.join(apk_dir, name)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        open(dest, "w").write("\n".join(sorted(providers)) + "\n")
    # strip native libs
    objcopy = None
    for dirpath, _, files in os.walk(f"{SDK}/ndk"):
        if "llvm-objcopy" in files:
            objcopy = os.path.join(dirpath, "llvm-objcopy")
            break
    if objcopy:
        for f in os.listdir(os.path.join(apk_dir, "lib/arm64-v8a")):
            run([objcopy, "--strip-all",
                 os.path.join(apk_dir, "lib/arm64-v8a", f)])
    unsigned = os.path.join(work, "unsigned.apk")
    with zipfile.ZipFile(unsigned, "w") as z:
        for dirpath, _, files in os.walk(apk_dir):
            for f in files:
                full = os.path.join(dirpath, f)
                rel = os.path.relpath(full, apk_dir)
                # Android R+ (targetSdk>=30) install fails with -124 unless
                # resources.arsc is STORED and 4-byte aligned; native libs
                # must be STORED + page-aligned (zipalign -p below).
                compress = zipfile.ZIP_STORED if (
                    rel.startswith("lib/") or rel == "resources.arsc"
                ) else zipfile.ZIP_DEFLATED
                z.write(full, rel, compress_type=compress)
    aligned = os.path.join(work, "aligned.apk")
    run([f"{BT}/zipalign", "-f", "-p", "4", unsigned, aligned])
    keystore = os.path.join(work, "debug.keystore")
    # reuse v4 keystore if present so updates install over v4
    old_ks = f"{HOME}/workspace/sukoon-v4-work/manual-apk/debug.keystore"
    if os.path.exists(old_ks):
        shutil.copy(old_ks, keystore)
    if not os.path.exists(keystore):
        run([f"{JAVA_HOME}/bin/keytool", "-genkeypair", "-keystore", keystore,
             "-storepass", "android", "-alias", "androiddebugkey",
             "-keypass", "android", "-keyalg", "RSA", "-keysize", "2048",
             "-validity", "10000", "-dname", "CN=Android Debug,O=Android,C=US"])
    run([f"{BT}/apksigner", "sign", "--ks", keystore, "--ks-pass",
         "pass:android", "--key-pass", "pass:android",
         "--out", out_apk, aligned])
    run([f"{BT}/apksigner", "verify", "--verbose", out_apk])
    run([f"{BT}/zipalign", "-c", "-v", "4", out_apk])
    run([f"{BT}/aapt2", "dump", "badging", out_apk])
    print("APK:", out_apk, os.path.getsize(out_apk), "bytes")


if __name__ == "__main__":
    main()
