#!/usr/bin/env python3
"""Resolve + download the full Android runtime dependency closure for the
Flutter embedding, the way Gradle would (highest version wins), using
Gradle module metadata (.module) when available and POMs otherwise.

Seeds = io.flutter:flutter_embedding_release POM for Flutter 3.50.4
(engine 6aa67838bbe1e919781ec2a6ce134be17d726f7e) plus the artifacts the
embedding/lifecycle classes reference at runtime but that arrive
transitively in a normal Gradle build (kotlinx-coroutines-android is the
one whose absence crashed v4: LifecycleRegistry -> StateFlowKt).
"""
import json
import os
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET

REPOS = [
    "https://dl.google.com/dl/android/maven2",
    "https://repo1.maven.org/maven2",
]

SEEDS = [
    # From flutter_embedding_release-1.0.0-<engine>.pom (Flutter 3.50.4)
    ("androidx.lifecycle", "lifecycle-common", "2.7.0"),
    ("androidx.lifecycle", "lifecycle-common-java8", "2.7.0"),
    ("androidx.lifecycle", "lifecycle-process", "2.7.0"),
    ("androidx.lifecycle", "lifecycle-runtime", "2.7.0"),
    ("androidx.fragment", "fragment", "1.7.1"),
    ("androidx.annotation", "annotation", "1.8.1"),
    ("androidx.tracing", "tracing", "1.2.0"),
    ("androidx.core", "core", "1.13.1"),
    ("androidx.window", "window-java", "1.2.0"),
    ("com.getkeepsafe.relinker", "relinker", "1.4.5"),
    ("androidx.exifinterface", "exifinterface", "1.4.1"),
    # Runtime-referenced by lifecycle/fragment/activity classes; in a
    # Gradle build these arrive transitively (ktx artifacts). Pinning
    # them explicitly is what fixes the v4 launch crash.
    ("org.jetbrains.kotlinx", "kotlinx-coroutines-android", "1.7.3"),
    ("org.jetbrains.kotlin", "kotlin-stdlib", "1.9.24"),
]

# Annotation-only / compile-only artifacts that must not be dexed.
SKIP = {
    ("org.jetbrains", "annotations"),
    ("org.jetbrains.kotlin", "kotlin-stdlib-common"),
    ("androidx.annotation", "annotation-experimental"),
    ("com.google.code.findbugs", "jsr305"),
    ("com.google.guava", "listenablefuture"),
    ("org.checkerframework", "checker-qual"),
    ("com.google.errorprone", "error_prone_annotations"),
    ("com.google.j2objc", "j2objc-annotations"),
}


CACHE = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".cache")


def fetch(url):
    import hashlib
    os.makedirs(CACHE, exist_ok=True)
    key = os.path.join(CACHE, hashlib.sha256(url.encode()).hexdigest())
    if os.path.exists(key):
        with open(key, "rb") as fh:
            data = fh.read()
        return data or None
    req = urllib.request.Request(url, headers={"User-Agent": "sukoon-resolver"})
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            data = r.read()
    except Exception:
        data = b""
    with open(key, "wb") as fh:
        fh.write(data)
    return data or None


def path_of(g, a, v, ext):
    return f"{g.replace('.', '/')}/{a}/{v}/{a}-{v}.{ext}"


def version_key(v):
    parts = re.split(r"[.\-]", v)
    key = []
    for p in parts:
        key.append((0, int(p), "") if p.isdigit() else (1, 0, p))
    return key


def module_deps(g, a, v):
    """(deps, redirect) from Gradle module metadata, or None if unavailable.

    Variant selection mimics an Android runtime classpath: library
    category, java-runtime usage, jvm/androidJvm Kotlin platform.
    """
    for repo in REPOS:
        raw = fetch(f"{repo}/{path_of(g, a, v, 'module')}")
        if not raw:
            continue
        try:
            data = json.loads(raw)
        except Exception:
            continue
        def score(var):
            attrs = var.get("attributes", {})
            if attrs.get("org.gradle.category") not in (None, "library"):
                return -1
            platform = attrs.get("org.jetbrains.kotlin.platform.type")
            if platform not in (None, "jvm", "androidJvm"):
                return -1
            usage = attrs.get("org.gradle.usage", "")
            if usage and usage not in ("java-runtime", "java-api"):
                return -1
            n = var["name"].lower()
            if any(x in n for x in ("sources", "javadoc", "test", "metadata")):
                return -1
            s = 0
            if usage == "java-runtime" or "runtime" in n:
                s += 4
            if "release" in n:
                s += 2
            if usage == "java-api" or "api" in n:
                s += 1
            return s
        variants = [x for x in data.get("variants", []) if score(x) >= 0]
        if not variants:
            return ([], None)
        best = max(variants, key=score)
        avail = best.get("available-at")
        if avail:
            return ([], (avail["group"], avail["module"], avail["version"]))
        deps = []
        for d in best.get("dependencies", []):
            if d.get("attributes", {}).get("org.gradle.category") == "platform":
                continue
            ver = (d.get("version") or {}).get("requires") or \
                  (d.get("version") or {}).get("prefers")
            if ver:
                deps.append((d["group"], d["module"], ver))
        return (deps, None)
    return None


NS = {"m": "http://maven.apache.org/POM/4.0.0"}


def pom_deps(g, a, v, depth=0):
    for repo in REPOS:
        raw = fetch(f"{repo}/{path_of(g, a, v, 'pom')}")
        if not raw:
            continue
        try:
            root = ET.fromstring(raw)
        except Exception:
            continue
        props = {}
        pel = root.find("m:properties", NS)
        if pel is not None:
            for child in pel:
                props[child.tag.split("}")[-1]] = child.text or ""
        props["project.version"] = v
        props["pom.version"] = v

        def sub(text):
            if not text:
                return text
            return re.sub(r"\$\{([^}]+)\}",
                          lambda m: props.get(m.group(1), m.group(0)), text)

        deps = []
        deps_el = root.find("m:dependencies", NS)
        if deps_el is None:
            return deps
        for d in deps_el.findall("m:dependency", NS):
            def txt(tag):
                el = d.find(f"m:{tag}", NS)
                return sub(el.text.strip()) if el is not None and el.text else None
            scope = txt("scope") or "compile"
            optional = txt("optional") == "true"
            if scope in ("test", "provided") or optional:
                continue
            dg, da, dv = txt("groupId"), txt("artifactId"), txt("version")
            if dg and da and dv and "${" not in dv:
                # version ranges: take lower bound
                dv = dv.strip("[]()").split(",")[0]
                deps.append((dg, da, dv))
        return deps
    return []


def resolve():
    selected = {}
    seen = {}
    queue = list(SEEDS)
    while queue:
        g, a, v = queue.pop()
        if (g, a) in SKIP:
            continue
        cur = seen.get((g, a))
        if cur and version_key(cur) >= version_key(v):
            continue
        seen[(g, a)] = v
        result = module_deps(g, a, v)
        if result is None:
            deps, redirect = pom_deps(g, a, v), None
        else:
            deps, redirect = result
        if redirect:
            # Metadata-only artifact; the real jar lives at the redirect.
            queue.append(redirect)
            continue
        selected[(g, a)] = v
        for d in deps:
            queue.append(d)
    return selected


def download(selected, outdir):
    os.makedirs(outdir, exist_ok=True)
    manifest = []
    for (g, a), v in sorted(selected.items()):
        got = None
        for ext in ("aar", "jar"):
            for repo in REPOS:
                url = f"{repo}/{path_of(g, a, v, ext)}"
                raw = fetch(url)
                if raw and len(raw) > 100:
                    fname = f"{a}-{v}.{ext}"
                    with open(os.path.join(outdir, fname), "wb") as fh:
                        fh.write(raw)
                    got = (fname, url, len(raw))
                    break
            if got:
                break
        if not got:
            print(f"!! FAILED {g}:{a}:{v}")
            continue
        manifest.append({"group": g, "artifact": a, "version": v,
                         "file": got[0], "url": got[1], "bytes": got[2]})
        print(f"{g}:{a}:{v} -> {got[0]} ({got[2]} bytes)")
    with open(os.path.join(outdir, "resolved-deps.json"), "w") as fh:
        json.dump(manifest, fh, indent=2)
    return manifest


if __name__ == "__main__":
    outdir = sys.argv[1] if len(sys.argv) > 1 else "deps"
    sel = resolve()
    print(f"resolved {len(sel)} artifacts")
    download(sel, outdir)
