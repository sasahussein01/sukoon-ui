# Sukoon ML — ذكاء سكون على الجهاز

Optional on-device ML adapters for [Sukoon UI](https://github.com/sasahussein01/sukoon-ui).
The core `sukoon_ui` package stays dependency-light; add this package only when
your app needs ML Kit / palette / BlurHash. Every bridge is **guarded**:
try/catch, platform checks, calm Arabic error messages, and a deterministic
**mock mode** for previews and tests — calls return `SukoonMlResult` and never
throw across the API.

| Adapter | Plugin | What you get |
|---|---|---|
| `SukoonTextRecognizer` | google_mlkit_text_recognition 1.0 | OCR text + blocks + lines |
| `SukoonFaceDetector` | google_mlkit_face_detection 1.0 | faces, smile/eyes probabilities, Arabic mood label |
| `SukoonBarcodeScanner` | google_mlkit_barcode_scanning 1.0 | still-image barcode/QR values with Arabic type labels |
| `SukoonImageLabeler` | google_mlkit_image_labeling 1.0 | labels sorted by confidence with percent |
| `SukoonPaletteFromPhoto` / `SukoonPaletteSwatches` | palette_generator 0.3 | theme-from-photo: seed + accent + full Sukoon `ColorScheme`, nearest preset |
| `SukoonBlurHash` / `SukoonBlurHashPlaceholder` | flutter_blurhash 0.9 + own encoder | BlurHash encode (pure Dart here) + decode/placeholder widget, petal-clipped |

> **Dropped:** `blurhash_dart` 1.2.1 requires Dart SDK `<3.0.0` (verified on
> pub.dev) and `flutter_blurhash` is decode-only — so encoding is a small
> pure-Dart standard BlurHash encoder in this package, round-trip tested
> against the decoder.

## Install

```yaml
dependencies:
  sukoon_ui:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v13.0.0
  sukoon_ml:
    git:
      url: https://github.com/sasahussein01/sukoon-ui.git
      ref: v13.0.0
      path: packages/sukoon_ml
```

Inside the monorepo: `sukoon_ml: { path: packages/sukoon_ml }`
(this package depends on `sukoon_ui` by `path: ../../`).

## Quick start

```dart
import 'package:sukoon_ml/sukoon_ml.dart';

final recognizer = SukoonTextRecognizer(); // live on Android/iOS
final result = await recognizer.processFile(photoPath);
await recognizer.close();
switch (result) {
  case SukoonMlSuccess(:final value): showText(value.text);
  case SukoonMlFailure(:final message): showSeed(message); // عربي وهادئ
}

// معاينة/اختبار بدون جهاز — deterministic Arabic mock data:
final faces = await SukoonFaceDetector(mode: SukoonMlMode.mock)
    .processFile('photo.jpg');

// سمة من صورة — theme from photo:
final palette = await SukoonPaletteFromPhoto.extract(NetworkImage(url));
final scheme = palette.valueOrNull?.colorScheme(Brightness.light);

// بديل BlurHash أثناء تحميل الصورة:
SukoonBlurHashPlaceholder(hash: hash, child: Image.network(url))
```

See `example/main.dart` (mock mode by default, runs anywhere).

## Platform setup (ML Kit)

ML Kit runs **on Android and iOS devices only** (not web/desktop/tests) and
models may **download on first use** — the first call can be slow or fail
offline; this package surfaces that as the Arabic
«نموذج الذكاء لم يجهز بعد» message instead of crashing.

### Android

- `minSdk` 21+ (ML Kit requirement; current Flutter default is fine).
- Camera/gallery access is your app's job (e.g. sukoon_media pickers); add
  `CAMERA` permission only if you capture photos yourself.
- Optional but recommended — bundle models with the app / declare for
  Play-services download in `android/app/src/main/AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.mlkit.vision.DEPENDENCIES"
    android:value="ocr,face,barcode,label" />
```

Without this, models download on first use (needs network once).

### iOS

- iOS 15.5+ deployment target (ML Kit requirement) in `ios/Podfile`:
  `platform :ios, '15.5'`.
- Add `NSCameraUsageDescription` / `NSPhotoLibraryUsageDescription` to
  `ios/Runner/Info.plist` if you capture/pick photos.
- Models are bundled via CocoaPods (`GoogleMLKit/...` pods pulled in by the
  plugins); first `pod install` is large — that's expected.

## Honest limits

- **Arabic OCR is not supported by ML Kit** (scripts: Latin, Chinese,
  Devanagari, Japanese, Korean). The UI/errors here are Arabic, but extracted
  text is in the image's script — good for receipts/cards with Latin text and
  digits, not for Arabic documents.
- Image labels come back in **English** from the model; map the labels you
  care about to Arabic in your app.
- Barcode bridge analyzes **still images**; for live camera scanning use
  sukoon_media's `SukoonScannerScreen` (mobile_scanner).
- Live ML paths are **not device-verified here** — tests cover mock/fallback
  paths only, by design. Verify on a real Android/iOS device before shipping.
- Palette/BlurHash work everywhere (pure Dart + image decoding).
