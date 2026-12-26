#!/usr/bin/env python3
"""Real build check for a v27-generated project (docs/V27.md).

The library's SukoonProjectBuildCheck is structural (a library
cannot shell out). This tool does the real thing on a desktop:
generates the package through a small Dart program against the
local library, extracts the ZIP, rewrites the git dependency to a
path dependency on this repo, and runs `dart analyze` on the
generated `lib/main.dart` + test. It does not run `flutter create`
(platform folders) or build an APK — that limit is stated in the
report it prints.

Usage: python3 tool/check_generated_project.py [--keep]
Exit 0 only when analyze reports no errors.
"""
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FLUTTER = os.path.expanduser("~/workspace/toolchains/flutter/bin/flutter")
DART = os.path.expanduser("~/workspace/toolchains/flutter/bin/dart")

GEN_DART = """
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  test('generate v27 project zip', () {
  final pkg = SukoonProjectPackagerV27.generate(
    const SukoonProjectRecipeSpec(
      appNameAr: 'هدوء',
      appNameEn: 'Hedoo',
      packageId: 'com.example.hedoo',
      kits: [SukoonProjectKit.music, SukoonProjectKit.health],
    ),
  );
  File(Platform.environment['SUKOON_GEN_ZIP']!).writeAsBytesSync(pkg.zipBytes);
  final report = SukoonProjectBuildCheck.check(pkg);
  // ignore: avoid_print
  print(report.summaryAr);
  expect(report.passed, isTrue);
  });
}
"""


def run(cmd, cwd=None):
    print("+", " ".join(cmd))
    env = dict(os.environ)
    env.setdefault("TMPDIR", os.path.join(ROOT, ".tmp-check"))
    os.makedirs(env["TMPDIR"], exist_ok=True)
    result = subprocess.run(cmd, cwd=cwd, env=env,
                            capture_output=True, text=True, timeout=600)
    print(result.stdout[-4000:])
    if result.returncode != 0:
        print(result.stderr[-4000:], file=sys.stderr)
    return result


def main():
    keep = "--keep" in sys.argv
    work = tempfile.mkdtemp(prefix="sukoon-gen-check-",
                             dir=os.path.join(ROOT, ".tmp-check")
                             if os.path.isdir(os.path.join(ROOT, ".tmp-check"))
                             else None)
    print("workdir:", work)
    gen = os.path.join(ROOT, "test", "_gen_project_tmp_test.dart")
    try:
        with open(gen, "w", encoding="utf-8") as fh:
            fh.write(GEN_DART)
        zip_path = os.path.join(work, "hedoo-sukoon-v27.zip")
        os.environ["SUKOON_GEN_ZIP"] = zip_path
        result = run([FLUTTER, "test", "test/_gen_project_tmp_test.dart"],
                     cwd=ROOT)
        if result.returncode != 0:
            print("FAIL: generation / structural check")
            return 1
        with zipfile.ZipFile(zip_path) as zf:
            names = zf.namelist()
            zf.extractall(work)
        print(f"zip entries: {len(names)}")
        project = os.path.join(work, "hedoo")
        # Point the generated pubspec at this repo (path dep) so the
        # analyzer checks against the exact v27 code, offline.
        pubspec_path = os.path.join(project, "pubspec.yaml")
        with open(pubspec_path, encoding="utf-8") as fh:
            pubspec = fh.read()
        assert "ref: v27.0.0" in pubspec, "generated pubspec not pinned v27"
        import re
        pubspec = re.sub(
            r"sukoon_ui:\s*\n(?:\s+.*\n)*?\s+ref: v27\.0\.0\n",
            f"sukoon_ui:\n    path: {ROOT}\n", pubspec, count=1)
        with open(pubspec_path, "w", encoding="utf-8") as fh:
            fh.write(pubspec)
        result = run([FLUTTER, "pub", "get", "--offline"], cwd=project)
        if result.returncode != 0:
            result = run([FLUTTER, "pub", "get"], cwd=project)
        if result.returncode != 0:
            print("FAIL: pub get in generated project")
            return 1
        result = run([DART, "analyze", "lib/main.dart",
                      "test/widget_test.dart"], cwd=project)
        if result.returncode != 0:
            print("FAIL: dart analyze on generated project")
            return 1
        print("PASS: generated project analyzes clean against v27 "
              "(platform folders/APK not built — flutter create step "
              "is the user's, per BUILD_CHECK.md)")
        return 0
    finally:
        if os.path.exists(gen):
            os.unlink(gen)
        if not keep:
            shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    sys.exit(main())
