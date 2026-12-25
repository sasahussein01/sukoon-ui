# Lottie في Sukoon UI — نعم، لها مكتبة رسمية ومدمجة منذ v3

**السؤال: هل Lottie لها مكتبة/API؟** نعم. Lottie (من Airbnb) لها مكتبة
Flutter رسمية على pub.dev اسمها [`lottie`](https://pub.dev/packages/lottie)،
وهي مدمجة في Sukoon UI **منذ v3** (أنيميشن النجاح/التحميل/القلب/الترحيب).
في v13 تحققنا من أحدث إصدار على pub.dev: **`lottie` 3.8.2** (2026-12-24)،
وهو نفس الإصدار المثبّت في `pubspec.yaml` (`lottie: ^3.8.2`) — لا حاجة
لتحديث. وv13 وسّعت النظام: 7 أنيميشن أصلية جديدة، واجهة كاملة
(`SukoonLottie`)، سجلّ معرض، ومحرّر تفاعلي.

> Yes — Lottie has an official Flutter library (`package:lottie`,
> latest verified 3.8.2 on pub.dev, 2026-12-24) and it has been
> integrated in Sukoon UI since v3. v13 expands it to 12 bundled
> original animations plus a full-featured widget, gallery registry
> and an in-app editor.

## الأنيميشن المدمجة (12 — كلها أعمال أصلية لسكون)

| id | العربية | English | الفئة | يكرر؟ |
|---|---|---|---|---|
| `success_bloom` | تفتّح النجاح | Success Bloom | تغذية راجعة | لا |
| `check_draw` | رسم علامة الصح | Check Draw | تغذية راجعة | لا |
| `error_shake` | اهتزاز الخطأ | Error Shake | تغذية راجعة | لا |
| `seed_loader` | بذرة التحميل | Seed Loader | تحميل | نعم |
| `loading_dots` | نقاط التحميل | Loading Dots | تحميل | نعم |
| `heart_burst` | انفجار القلب | Heart Burst | احتفال | لا |
| `confetti_burst` | انفجار الاحتفال | Confetti Burst | احتفال | لا |
| `empty_seed` | البذرة الفارغة | Empty Seed | حالة فارغة | نعم |
| `seed_growth` | نموّ البذرة | Seed Growth | حالة فارغة | لا |
| `onboarding_bloom` | تفتّح الترحيب | Onboarding Bloom | ترحيب | لا |
| `island_pulse` | نبض الجزيرة | Island Pulse | الجزيرة | نعم |
| `bell_ring` | رنين الجرس | Bell Ring | تنبيه | لا |

كلها JSON مرسومة يدويًا من أشكال بدائية بألوان سكون (بذرة/بتلة/جزيرة)،
حرة للاستخدام في تطبيقك. السبعة الجديدة مولّدة بـ
`tool/generate_lottie_v13.py` (قابل لإعادة التوليد والتعديل).

## الاستخدام

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

// أنيميشن مدمج بالاسم
SukoonLottie.bundled('confetti_burst', size: 200)

// سرعة + تكرار + عكس (ذهاب وإياب)
SukoonLottie.bundled('island_pulse', repeat: true, reverse: true, speed: 1.5)

// مقطع من الخط الزمني فقط (25% إلى 75%)
SukoonLottie.bundled('onboarding_bloom',
    segment: SukoonLottieSegment(0.25, 0.75), repeat: true)

// تلوين كل الأشكال بلون واحد
SukoonLottie.bundled('check_draw', tint: SukoonColors.lightSeed)

// عند الانتهاء
SukoonLottie.bundled('error_shake', onComplete: () => shakeForm())

// مصادر أخرى: أصل خاص بك / شبكة / ملف / ذاكرة
SukoonLottie.asset('assets/animations/welcome.json', repeat: true)
SukoonLottie.network('https://example.com/anim.json', speed: 1.5)
SukoonLottie.file(File('/path/anim.json'))
SukoonLottie.memory(bytes)

// اختصارات جاهزة
SukoonLottiePresets.confetti()
SukoonLottiePresets.error()
SukoonLottiePresets.loadingDots()
```

التحكم الإلزامي (تشغيل/إيقاف/إعادة):

```dart
final SukoonLottiePlaybackController c = SukoonLottiePlaybackController();
SukoonLottie.bundled('heart_burst', controller: c, autoPlay: false);
// عند الضغط على الإعجاب:
c.replay();
```

**تقليل الحركة:** إذا فعّل المستخدم تقليل الحركة في النظام
(`MediaQuery.disableAnimations`) يعرض `SukoonLottie` إطارًا أخيرًا ثابتًا
بدل التشغيل — تلقائيًا، ويمكن إيقافه بـ `respectReducedMotion: false`.

## المعرض والمحرّر

```dart
// سجلّ البيانات (اسم عربي/إنجليزي، فئة، مسار، عدد إطارات)
for (final SukoonLottieInfo info in SukoonLottieGallery.all) { ... }
SukoonLottieGallery.byCategory(SukoonLottieCategory.celebration);

// شبكة معرض جاهزة
SukoonLottieGalleryGrid(onTap: (info) => openEditor(info))

// محرّر تفاعلي: معاينة حية + سرعة/عكس/تكرار/مقطع/تلوين + كود جاهز للنسخ
SukoonLottieControls(
  initialId: 'confetti_burst',
  onChanged: (SukoonLottieSettings s) => print(s.toCode('confetti_burst')),
)
```

## dotLottie (`.lottie`)

مدعوم أصلًا: حزمة `lottie` تفكّ أرشيف `.lottie` (zip) تلقائيًا، فيعمل
مع أي مصدر مثل JSON تمامًا:

```dart
SukoonLottie.asset('assets/animations/cat.lottie')
SukoonLottie.network('https://example.com/cat.lottie')
```

لاختيار أنيميشن معيّن داخل أرشيف متعدد، مرّر `decoder` مخصصًا
(`LottieComposition.decodeZip` مع `filePicker`). وملفات Telegram
`.tgs` تعمل بـ `decoder: LottieComposition.decodeGZip`.

## إضافة أنيميشن من LottieFiles أو خاص بك

1. نزّل ملف JSON (أو `.lottie`) من [LottieFiles](https://lottiefiles.com)
   أو صدّره من After Effects بـ Bodymovin.
2. ضعه في `assets/animations/` في تطبيقك وسجّله في `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/animations/
   ```
3. اعرضه: `SukoonLottie.asset('assets/animations/my.json', repeat: true)`.

**ملاحظة ترخيص مهمة:** أنيميشن LottieFiles ليست كلها حرة — لكل أنيميشن
ترخيصه الخاص (بعضها مجاني مع نسبة العمل لصاحبه، وبعضها مدفوع). راجع
صفحة الأنيميشن وترخيصه قبل النشر التجاري، واحتفظ بإثبات الترخيص.
الأنيميشن المدمجة في Sukoon UI أصلية بالكامل ولا تحتاج نسبة.

## أداء

- `SukoonLottie` يعزل إعادة رسمه تلقائيًا (RepaintBoundary داخلي في
  الحزمة) — آمن داخل قوائم وصفحات مزدحمة.
- للأنيميشن المكرر الصغير (أيقونات) فضّل `size` صغيرًا؛ الرسم متجهي
  ويتدرج مع الحجم.
- أوقف التشغيل خارج الشاشة (`autoPlay: false` + متحكّم) في القوائم
  الطويلة. انظر `docs/PERFORMANCE.md`.
