# Build notes

Normal build (any regular dev machine):

    flutter pub get
    flutter build apk --release

The APK delivered with Sukoon UI v4 was packaged manually in a sandbox where
Java TCP connections are blocked (Gradle could not download dependencies):
`flutter assemble` produced the release AOT snapshot (android-arm64) and
flutter_assets, then aapt2 + javac + d8 + zipalign + apksigner assembled and
debug-signed the APK. It is a real, installable arm64 release APK
(minSdk 24, targetSdk 36, version 4.0.0), signed with a debug key.
UI sounds play through the `sukoon_ui/sounds` platform channel implemented
in MainActivity (SoundPool).

Screenshots: `flutter test --update-goldens test/screenshots_test.dart`
renders the actual app screens at 390x844 @3x into `test/goldens/`
(golden renders of the APK's code; no emulator was available).
