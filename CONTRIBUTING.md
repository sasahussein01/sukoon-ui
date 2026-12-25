# المساهمة في Sukoon UI — Contributing

أهلًا بك! 🌿 Sukoon UI مشروع مفتوح، ومساهمتك — كودًا كانت أو توثيقًا أو
تصميمًا أو تقرير خطأ — مرحّب بها. هذا الدليل يشرح كيف تبدأ بسرعة وبدون تعقيد.

Welcome! Contributions of code, docs, design, and bug reports are all
appreciated. Arabic and English are both fine in issues and pull requests.

## قبل أن تبدأ

- **خطأ (Bug)؟** افتح Issue من قالب
  [تقرير خطأ](.github/ISSUE_TEMPLATE/bug_report.md) مع مثال صغير يعيد إنتاج
  المشكلة.
- **فكرة أو مكوّن جديد؟** افتح Issue من قالب
  [طلب ميزة](.github/ISSUE_TEMPLATE/feature_request.md) أولًا للنقاش، قبل كتابة
  كود كبير — حتى لا يضيع جهدك.
- **سؤال استخدام؟** راجع التوثيق في [`docs/`](docs/) أولًا، ثم افتح Issue إن
  لم تجد الجواب.

## إعداد بيئة التطوير

```bash
git clone https://github.com/sasahussein01/sukoon-ui.git
cd REPO
flutter pub get
cd example
flutter pub get
flutter run          # جرّب التطبيق التجريبي
```

متطلبات: Flutter (قناة stable) وDart المرافق لها. لا حاجة لأي مفاتيح أو
خدمات خارجية.

## أين يوجد ماذا؟

| المجلد | المحتوى |
|---|---|
| `lib/` | سورس المكتبة: Material 3 المطوَّرة + مكوّنات وثيمات Sukoon |
| `example/` | التطبيق التجريبي الذي يعرض كل المكوّنات والثيمات |
| `docs/` | أدلة الاستخدام (Markdown) ولقطات الشاشة في `docs/assets/` |
| `assets/` | الخطوط، رسوم Lottie الأصلية، وأصوات الواجهة |
| `test/` | الاختبارات |

## قواعد التصميم التي نحافظ عليها

«سكون» لها هوية واضحة؛ المساهمات التي تحترمها تُقبَل أسرع:

1. **الهدوء أولًا**: لا ألوان صاخبة ولا حركات مبالغ فيها. الحركة تتبع إيقاع
   «إزهار البذرة»: انكماش قصير ← تفتّح ← استقرار هادئ (راجع
   [docs/MOTION.md](docs/MOTION.md)).
2. **زاوية البتلة**: `28 / 28 / 28 / 10` عبر `SukoonRadius` — لا أرقام سحرية
   جديدة في المكوّنات.
3. **الرموز قبل القيم المباشرة**: استخدم `SukoonColors`، `SukoonSpacing`،
   `SukoonMotion`، `SukoonElevation`، `SukoonType`، و`context.colors` بدل
   الألوان والمسافات المكتوبة يدويًا، حتى تعمل كل الـ presets والوضع الليلي.
4. **عربي وRTL أولًا**: جرّب مكوّنك باتجاه RTL وبنص عربي طويل، وتأكد أن
   الزوايا والأيقونات الاتجاهية تنعكس صح.
5. **إمكانية الوصول**: تباين WCAG AA للنصوص، أهداف لمس مريحة، تسميات
   دلالية، واحترام تقليل الحركة.
6. **لا كسر للـ API**: ويدجت Material 3 يجب أن تبقى متوافقة مع واجهاتها
   الأصلية؛ أي تغيير كاسر يحتاج نقاشًا وإصدارًا رئيسيًا.

## سير العمل

1. اعمل Fork ثم فرعًا باسم واضح: `feature/otp-autofill` أو `fix/glass-nav-rtl`.
2. اكتب الكود مع اختبارات حيث يناسب، وحدّث التوثيق في `docs/` و
   `CHANGELOG.md` (قسم «غير مُصدَر» أو الإصدار القادم).
3. قبل الرفع، شغّل محليًا ما يشغّله CI:

   ```bash
   flutter analyze
   flutter test
   ```

4. افتح Pull Request يشرح: ماذا تغيّر؟ لماذا؟ ولقطات قبل/بعد لأي تغيير بصري
   (فاتح + داكن، وRTL إن كان ذا صلة).

## أسلوب الكود

- التزم بـ `analysis_options.yaml` الموجود في المشروع (`flutter_lints`).
- أسماء مكوّنات سكون تبدأ بـ `Sukoon`، والملفات بـ `snake_case`.
- وثّق الـ API العامة بتعليقات `///` قصيرة وواضحة، بالعربية أو الإنجليزية.
- لا تضف تبعيات جديدة دون نقاش في Issue أولًا.

## الأصول والتراخيص

- لا تضف خطوطًا أو رسومًا أو أصواتًا لا تملك حق توزيعها. أصول سكون الأصلية
  (Lottie والأصوات) صُنعت للمشروع؛ أي أصل جديد يجب أن يكون أصليًا أو برخصة
  حرة متوافقة مع إرفاق إشعارها.
- حافظ على ملفات الرخص والإشعارات (`LICENSE*`، `UPSTREAM.md`،
  `MODIFICATIONS.md`) كما هي، وحدّث `MODIFICATIONS.md` عند تعديل سورس
  Material المطوَّر.

## مدونة السلوك

كن لطيفًا ومحترمًا. نرحّب بالمبتدئين، ونقدّر النقد البنّاء للكود والتصميم —
لا للأشخاص. أي إساءة أو تمييز غير مقبولين.

شكرًا لأنك تجعل «سكون» أهدأ وأجمل. 🌿

## الاحترافية والأدوات — Professional workflow (v12)

- **Monorepo**: استخدم Melos — `dart pub global activate melos` ثم
  `melos bootstrap`، و`melos run analyze` / `melos run test` لكل الحزم
  (راجع `melos.yaml`). CI يشغّل نفس الفحوصات + `tsc` للويب/React Native.
- **حجم الحزمة**: `python3 tool/bundle_report.py` قبل أي PR يضيف assets؛
  الميزانية والحدود في [docs/PROFESSIONAL.md](docs/PROFESSIONAL.md).
- **قوالب تطوير**: device_preview / patrol / golden في
  [`templates/dev/`](templates/dev/README.md) — مقتطفات للنسخ، ليست تبعيات.
- **أمان**: ثغرات عبر الإبلاغ الخاص فقط ([SECURITY.md](SECURITY.md))،
  وقائمة OWASP في docs/PROFESSIONAL.md.
- **سلوك**: [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) يسري على كل المساحات.
- **إصدارات**: semver صارم؛ الحزم الفرعية تطابق إصدار core الرئيسي.
