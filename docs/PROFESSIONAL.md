# الاحترافية — Professional hardening guide

كيف تُبنى Sukoon UI وتُصان كمنتج احترافي: ميزانيات أداء، حجم، إمكانية
وصول، أمان (OWASP)، وإصدارات. هذا المستند مرجع المساهمين والمستخدمين
الجادّين معًا.

## 1) ميزانيات الأداء — Performance budgets

| المؤشر | الميزانية | كيف يُقاس |
|---|---|---|
| زمن أول إطار (demo، جهاز متوسط) | < 900ms | `flutter run --profile` + DevTools timeline |
| jank أثناء التمرير | < 1% إطارات > 16ms | DevTools Performance، قائمة ١٠٠ عنصر |
| إعادة بناء غير لازمة | صفر في الشاشات الثابتة | `debugRepaintRainbowEnabled` / rebuild profiler |
| حجم assets المشحونة | ≤ 18 MB (الحالي ~16.7) | `python3 tool/bundle_report.py --budget-mb 18` |
| خطوط | ≤ 8 MB | نفس التقرير (fonts) |
| اعتماديات core | خفيفة: لا plugins منصّات | `flutter pub deps` — الـ plugins في حزم المحوّلات فقط |

قواعد: `const` حيث أمكن، لا `setState` في جذر الشاشة، صور شبكية عبر
`SukoonNetworkImage` (cache + حجم مقيد)، وقوائم طويلة بـ builder دائمًا.
أي PR يزيد assets بأكثر من 200KB يحتاج مبررًا في الوصف.

## 2) تقرير الحجم — Bundle-size report

```bash
python3 tool/bundle_report.py              # جدول مقروء
python3 tool/bundle_report.py --markdown   # لملخص CI
python3 tool/bundle_report.py --json       # لأدوات خارجية
python3 tool/bundle_report.py --budget-mb 18   # يفشل CI عند التجاوز
```

يعرض: assets حسب النوع (emoji/fonts/sounds/brands/lottie)، حجم سورس كل
حزمة، وأكبر ١٥ ملفًا. يعمل تلقائيًا في CI (job: bundle-report) ويظهر في
ملخص التشغيل. ملاحظة: emoji (~8.9MB) وfonts (~7.5MB) هما الكتلة
الكبرى — أي تقليص مستقبلي يبدأ منهما (subset للخطوط، ضغط emoji).

## 3) تدقيق إمكانية الوصول — Accessibility audit checklist

قبل أي إصدار، مرّ على شاشات الـ demo الأساسية:

- [ ] تباين النص ≥ WCAG AA (4.5:1 عادي، 3:1 كبير) فاتحًا وداكنًا وكل preset
- [ ] أهداف لمس ≥ 48×48dp لكل عنصر تفاعلي
- [ ] كل زر أيقوني له `tooltip`/`Semantics(label)` بالعربية
- [ ] قارئ شاشة (TalkBack/VoiceOver): ترتيب قراءة منطقي، لا عناصر صامتة مهمة
- [ ] تكبير خط 200% بدون قص أو overflow
- [ ] تقليل الحركة (`disableAnimations`) يوقف Bloom والاحتفالات
- [ ] RTL كامل: أيقونات اتجاهية تنعكس، لا `left/right` صلبة في المكوّنات
- [ ] ألوان الحالة (نجاح/خطأ) لا تعتمد على اللون وحده — أيقونة أو نص معها
- [ ] حقول الإدخال: label واضح، خطأ مقروء صوتيًا، OTP يعمل مع autofill

## 4) أمان OWASP للجوال — OWASP MASVS checklist (للتطبيقات المضيفة)

Sukoon مكتبة واجهات؛ هذه القائمة لما تبنيه فوقها بحزم المحوّلات:

- [ ] **التخزين**: توكنات في secure storage (Keychain/Keystore) لا SharedPreferences صريحة
- [ ] **النقل**: HTTPS فقط، certificate pinning للخدمات الحساسة، لا مفاتيح API في الكود/الريبو
- [ ] **المصادقة**: refresh token rotation، قفل بيومتري للعمليات المالية، OTP بمهلة وحد محاولات
- [ ] **الإدخال**: تحقق خادمي دائمًا؛ تحقق العميل تجربة استخدام فقط
- [ ] **الخصوصية**: أقل صلاحيات ممكنة (كاميرا/موقع عند الحاجة فقط)، شرح عربي قبل طلب الصلاحية
- [ ] **البناء**: R8/ProGuard + obfuscation للإصدار، لا debug flags، توقيع آمن
- [ ] **السجلات**: لا توكنات/بيانات شخصية في logs (حتى في BlocObserver — عطّله في release، وهو الافتراضي)
- [ ] **التبعيات**: Dependabot أسبوعيًا، مراجعة أي dependency جديدة قبل إضافتها
- [ ] **WebView/روابط عميقة**: تحقق من النطاقات، لا تنفيذ JS من مصادر غير موثوقة

راجع [SECURITY.md](../SECURITY.md) للإبلاغ عن الثغرات.

## 5) قائمة الإصدار — Release checklist

1. [ ] تحديث `version` في core وكل الحزم المتأثرة (semver أدناه)
2. [ ] CHANGELOG لكل حزمة + ملاحظات ترحيل لأي breaking
3. [ ] `melos run analyze && melos run test` (أو CI أخضر بالكامل)
4. [ ] `python3 tool/bundle_report.py --budget-mb 18`
5. [ ] بناء demo APK وتجربته على جهاز حقيقي (تثبيت + إقلاع + شاشات أساسية)
6. [ ] لقطات محدثة فاتح/داكن/RTL في `docs/assets`
7. [ ] تدقيق a11y سريع (القسم ٣) على الشاشات المتغيرة
8. [ ] وسم Git `vX.Y.Z` + GitHub Release بملخص عربي/إنجليزي
9. [ ] تحقق أن روابط التوثيق وAI_AGENT_GUIDE محدثة بالإصدار الجديد

## 6) سياسة الإصدارات — Semver policy

- **MAJOR** (12.0.0): كسر API عام، حذف مكوّن، تغيير سلوك بصري جذري، رفع حد Flutter الأدنى.
- **MINOR** (12.1.0): مكوّنات/محولات جديدة، إضافات متوافقة، presets جديدة.
- **PATCH** (12.0.1): إصلاحات فقط، بدون تغيير API أو مظهر مقصود.
- الحزم الفرعية (data/media/backend/device) تتحرك مع إصدار core الرئيسي
  نفسه لسهولة المطابقة (`sukoon_data 12.x` ↔ `sukoon_ui 12.x`)، وتستقل
  في minor/patch عند الحاجة.
- الإهمال (deprecation) قبل الحذف بإصدار رئيسي واحد على الأقل، مع بديل موثق.

## 7) تحليل صارم اختياري — very_good_analysis (optional)

الافتراضي `flutter_lints` (في `analysis_options.yaml`). من يريد صرامة
أعلى في تطبيقه أو في مساهمة محلية:

```yaml
# pubspec.yaml (dev فقط — لا يُفرض على المستهلكين)
dev_dependencies:
  very_good_analysis: ^11.1.0
```

```yaml
# analysis_options.yaml
include: package:very_good_analysis/analysis_options.yaml
analyzer:
  errors:
    deprecated_member_use: ignore  # توافق Material المطوَّرة
```

لم يُفعَّل في الريبو نفسه لأن سورس Material المطوَّر يخالف قواعد VGA
كثيرة عمدًا (توافق upstream)؛ تفعيله على core يغرق الإشارة بالضجيج.
فعّله في تطبيقك بحرية — مكوّنات Sukoon العامة مصممة لتمر بهدوء.

## 8) أدوات تطوير — Dev templates

قوالب جاهزة للنسخ (device_preview، patrol، golden tests) في
[`templates/dev/`](../templates/dev/README.md) — مقتطفات موثقة، ليست
تبعيات مُجمَّعة في المكتبة.
