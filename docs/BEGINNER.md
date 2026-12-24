# صمّم زي الشركات العالمية في ٣ خطوات — دليل المبتدئين

مش لازم تكون مصمم عشان تطبيقك يطلع شكله احترافي. الشركات الكبيرة
لا «ترسم» كل شاشة من الصفر؛ هي عندها **قوالب جاهزة + هوية ألوان
واحدة + قواعد مسافات صارمة**، والمبرمج يركّب فوقها. Sukoon UI
يعطيك الثلاثة جاهزين:

1. **اختر قالبًا** — شاشة كاملة بسطر واحد.
2. **اختر preset** — هوية ألوان متناسقة فاتح/داكن بضغطة واحدة.
3. **خصّص بأمان** — ابنِ شاشاتك بـ `SukoonPage` و`SukoonSection`
   و`SukoonStack`، وخلّي `SukoonGuard` ينبّهك لو كسرت قاعدة.

> ⚠️ **بيانات محاكاة فقط**: ردود الذكاء الاصطناعي وأرصدة المحفظة
> وأسعارها في القوالب بيانات تجريبية للعرض — لا اتصال بأي نموذج AI
> ولا بنك ولا API مالي. عند بناء تطبيق فعلي اربط خدمتك أنت
> (مثلًا عبر `onSend` في شاشة المحادثة) وراعِ الأمان والامتثال.

> **استيراد واحد فقط** في كل ملف:
> `import 'package:sukoon_ui/sukoon_ui.dart';`
> لا تستورد `material.dart` بجانبه حتى لا تتعارض الأسماء.
> التثبيت نفسه مشروح في [GETTING_STARTED.md](GETTING_STARTED.md).

---

## الخطوة ١ — اختر قالبًا بسطر واحد

### محادثة ذكاء اصطناعي

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  runApp(const SukoonAIChatApp(userName: 'سارة'));
}
```

هذا كل شيء: شاشة محادثة كاملة — ترحيب هادئ باسم المستخدم، اقتراحات،
مؤلّف رسائل، وردود محاكاة. جرّب `dark: true` للوضع الداكن الدافئ:

```dart
runApp(const SukoonAIChatApp(userName: 'سارة', dark: true));
```

### محفظة مالية

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  runApp(const SukoonWalletApp()); // داكن افتراضيًا — جرّب dark: false
}
```

شاشة محفظة كاملة: رصيد بعدّ متحرك، أصول، معاملات، إجراءات
إضافة/إرسال/تحويل، مكافآت، وجزيرة حية للتنبيهات.

### معرض القوالب — شوف كل الاختيارات مرة واحدة

`SukoonTemplateGallery` يعرض القوالب الخمسة، ويخبرك أيّها اختار
المستخدم بمعرّف نصي (`ai`، `wallet`، `shop`، `music`، `settings`):

```dart
SukoonApp(
  home: Scaffold(
    body: SukoonTemplateGallery(
      onPick: (String id) {
        // id واحدة من: ai / wallet / shop / music / settings
      },
    ),
  ),
)
```

| المعرّف | القالب | نقطة البداية |
|---|---|---|
| `ai` | محادثة ذكاء اصطناعي | `SukoonAIChatApp` / `SukoonAIChatScreen` |
| `wallet` | محفظة مالية | `SukoonWalletApp` / `SukoonWalletScreen` |
| `shop` | متجر | `SukoonProductCard` + `SukoonCartSheet` + `SukoonCheckoutSummary` |
| `music` | موسيقى | `SukoonMusicWidget` |
| `settings` | إعدادات | `SukoonGroupedList` + `SukoonSettingsTile` + `SukoonToggleTile` |

القاعدة الذهبية: **ابدأ من قالب يعمل، ثم غيّر شيئًا واحدًا في كل
مرة.** لا تبدأ من شاشة بيضاء.

---

## الخطوة ٢ — اختر preset واحدًا (والتزم به)

الـ preset هو هوية ألوان كاملة متناسقة — فاتح وداكن — صُممت ألوانها
معًا. اختيارك الوحيد هو أيّ هوية تناسب تطبيقك؛ لا تخلط ألوانًا
يدوية فوقها، فهذا أول ما يفسد التناسق.

| الحالة | الاختيار الموصى به |
|---|---|
| محفظة / فينتك | `SukoonPreset.onyxOlive` (زيتوني ليلي) في الوضع الداكن — وهو ما يستخدمه `SukoonWalletApp` |
| محادثة AI فاتحة | أسلوب `SukoonAIStyle.calmLight` (هادئ فاتح) — وهو `SukoonAIChatApp(dark: false)` |
| محادثة AI داكنة | أسلوب `SukoonAIStyle.warmDark` (داكن دافئ) — وهو `SukoonAIChatApp(dark: true)` |
| تطبيق عام | `SukoonPreset.sukoon` (الهوية الرائدة) أو أي preset آخر |

الـ presets العشرة: `sukoon`، `ocean`، `sunset`، `violet`، `rose`،
`mono`، `aurora`، `pearl`، `midnight`، `onyxOlive`.

عندما تبني تطبيقك بنفسك بدل قالب التطبيق الجاهز، مرّر الـ preset
إلى `SukoonApp` وضع شاشة القالب في `home`:

```dart
SukoonApp(
  preset: SukoonPreset.onyxOlive, // زيتوني ليلي
  themeMode: ThemeMode.dark,
  island: true, // جزيرة سكون للتنبيهات الحية
  home: const Scaffold(body: SukoonWalletScreen()),
)
```

```dart
SukoonApp(
  preset: SukoonPreset.sukoon,
  themeMode: ThemeMode.light, // أو dark مع warmDark تحت
  island: true,
  home: const Scaffold(
    body: SukoonAIChatScreen(
      userName: 'سارة',
      style: SukoonAIStyle.calmLight, // أو SukoonAIStyle.warmDark
    ),
  ),
)
```

لاحظ الفرق: الـ **preset** يلوّن التطبيق كله، بينما
**`SukoonAIStyle`** يضبط مزاج شاشة المحادثة نفسها (فاتح هادئ أو
داكن دافئ). اجعلهما متفقين في الإضاءة: فاتح مع فاتح، وداكن مع داكن.

---

## الخطوة ٣ — خصّص بأمان: صفحة + أقسام + حارس

عندما تبني شاشة من عندك، لا ترتّب الهوامش والمسافات بيدك. ثلاث
أدوات تفرض الإيقاع الصحيح تلقائيًا:

### `SukoonPage` — غلاف الصفحة

هوامش جانبية ثابتة **20**، أقصى عرض للمحتوى **640** في المنتصف
(فلا تتمدد الشاشة بشكل قبيح على التابلت)، منطقة آمنة للنوتش،
وخلفية من الثيم — وبدون ما تحتاج `Scaffold` حوله:

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SukoonPage(
      children: [
        Text(
          'أهلًا بك',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        SukoonSection(
          title: 'أصولي',
          subtitle: 'آخر تحديث الآن',
          actionLabel: 'عرض الكل',
          onAction: () {},
          child: SukoonStack(
            children: [
              // بطاقاتك هنا — المسافة بينها مضبوطة تلقائيًا
            ],
          ),
        ),
        SukoonSection(
          title: 'الإعدادات',
          child: SukoonGroupedList(
            children: [
              SukoonSettingsTile(
                icon: Icons.notifications_rounded,
                title: 'الإشعارات',
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}
```

افتراضيًا الصفحة قائمة قابلة للتمرير بمسافة 32 بين الأقسام. لشاشة
قصيرة ثابتة (تسجيل دخول مثلًا) مرّر `scrollable: false` — لكن لو
المحتوى أطول من الشاشة سيفيض، فاترك التمرير مفعّلًا عند الشك.

### `SukoonSection` — قسم بإيقاع ثابت

نقطة بذرة ذهبية + عنوان (+ وصف اختياري) + زر إجراء اختياري في
الطرف، ثم المحتوى بمسافة ثابتة. كل شاشات الشركات الكبيرة مبنية من
أقسام بهذا الإيقاع؛ `SukoonSection` يجعله تلقائيًا عندك أيضًا.

### `SukoonStack` — مسافات من التوكنز فقط

عمود يزرع المسافة **بين** العناصر فقط، فلا تكتب `SizedBox` يدويًا
أبدًا. اختر المسافة من التوكنز فقط — الأرقام العشوائية (13، 27…)
هي ما يجعل الشاشة تبدو «مش مظبوطة»:

| التوكن | القيمة | متى؟ |
|---|---|---|
| `SukoonSpacing.xs` | 8 | عناصر متلاصقة (عنوان ووصفه) |
| `SukoonSpacing.sm` | 12 | داخل مجموعة واحدة |
| `SukoonSpacing.md` | 16 | بين البطاقات — الافتراضي |
| `SukoonSpacing.lg` | 20 | هامش الصفحة الجانبي |
| `SukoonSpacing.xl` | 24 | قبل قسم مهم |
| `SukoonSpacing.xxl` | 32 | بين الأقسام الكبيرة |

### `SukoonGuard` — حارس ينبّهك قبل ما يشتكي المستخدم

لفّ شاشتك (أو تطبيقك) بالحارس أثناء التطوير:

```dart
SukoonApp(
  home: SukoonGuard(child: HomeScreen()),
)
```

لو خالف الثيم قاعدة تصميم، تظهر شارة عائمة صغيرة أسفل الشاشة بعدد
التنبيهات؛ اضغطها لترى الشرح بالعربية. يفحص الحارس:

- **تباين النص الأساسي** `onSurface` على `surface` — أقل من
  **4.5:1** (WCAG AA) يعني نصًا صعب القراءة.
- **تباين نص الزر الأساسي** `onPrimary` على `primary` — بنفس الحد.
- **حجم خط نظام الجهاز** أكبر من **×1.3** — جرّب شاشتك بهذا الحجم
  وتأكد أنها لا تفيض.

الحارس يعمل في وضع التطوير فقط (`enabled` افتراضيًا `kDebugMode`)،
وعند سلامة التصميم يعرض شاشتك كما هي تمامًا — بلا أي طبقة إضافية،
ولا يصل للمستخدم في نسخة الإصدار أبدًا.

وللاختبارات، الدالتان نقيّتان وتعملان دون أي ويدجت:

```dart
test('الثيم يجتاز تباين WCAG', () {
  final warnings = SukoonGuard.checkTheme(
    SukoonPreset.onyxOlive.colorScheme(Brightness.dark),
  );
  expect(warnings, isEmpty);
  expect(
    SukoonGuard.contrastRatio(Colors.black, Colors.white),
    closeTo(21, 0.1),
  );
});
```

---

## وصفات نسخ ولصق

### وصفة محادثة AI داخل تطبيقك

```dart
SukoonApp(
  preset: SukoonPreset.sukoon,
  themeMode: ThemeMode.dark,
  island: true,
  home: Scaffold(
    body: SukoonAIChatScreen(
      userName: 'سارة',
      style: SukoonAIStyle.warmDark,
      onSend: (String text) {
        // اربط نموذجك/خدمتك الحقيقية هنا — الردود الافتراضية محاكاة
      },
    ),
  ),
)
```

### وصفة محفظة داخل تطبيقك

```dart
SukoonApp(
  preset: SukoonPreset.onyxOlive,
  themeMode: ThemeMode.dark,
  island: true,
  home: const Scaffold(body: SukoonWalletScreen()),
)
```

تفاصيل المحفظة ومكوّناتها في [WALLET.md](WALLET.md).

### وصفة متجر (`shop`)

```dart
SukoonPage(
  children: [
    SukoonSection(
      title: 'وصل حديثًا',
      actionLabel: 'عرض الكل',
      onAction: () {},
      child: SukoonStack(
        children: [
          SukoonProductCard(
            title: 'حقيبة جلد طبيعي',
            priceLabel: '١٬٢٥٠ ج.م',
            rating: 4.8,
            onTap: () {},
            onAdd: () {},
          ),
          // مزيد من المنتجات… والسلة: SukoonCartSheet
          // وملخص الدفع: SukoonCheckoutSummary
        ],
      ),
    ),
  ],
)
```

### وصفة موسيقى (`music`)

```dart
SukoonPage(
  children: [
    SukoonSection(
      title: 'يُعزف الآن',
      child: SukoonMusicWidget(
        title: 'ليالي السكون',
        artist: 'فرقة النور',
        onPlayPause: () {},
        onNext: () {},
        onPrevious: () {},
      ),
    ),
  ],
)
```

### وصفة إعدادات (`settings`)

```dart
SukoonPage(
  children: [
    SukoonSection(
      title: 'الحساب',
      child: SukoonGroupedList(
        children: [
          SukoonSettingsTile(
            icon: Icons.person_rounded,
            title: 'الملف الشخصي',
            subtitle: 'الاسم والصورة',
            onTap: () {},
          ),
          SukoonToggleTile(
            icon: Icons.notifications_rounded,
            title: 'الإشعارات',
            value: true,
            onChanged: (bool v) {},
          ),
        ],
      ),
    ),
  ],
)
```

---

## أخطاء مبتدئين شائعة — والبديل الصحيح

| الخطأ | لماذا يفسد التصميم؟ | اعمل بدلًا منه |
|---|---|---|
| لون يدوي مختلف في كل شاشة (`Color(0xFF...)` متناثرة) | تنكسر الهوية ولا يتناسق الفاتح مع الداكن | preset واحد من `SukoonPreset`، وألوان من `Theme.of(context).colorScheme` |
| `SizedBox(height: 13)` وأرقام عشوائية | إيقاع مسافات مهتز يبدو «مش مظبوط» | `SukoonStack` بمسافات `SukoonSpacing` فقط |
| هوامش جانبية مختلفة كل شاشة (12 هنا، 24 هناك) | المحتوى «يقفز» عند التنقل بين الشاشات | `SukoonPage` — هامش 20 ثابت دائمًا |
| نص رمادي فاتح على خلفية فاتحة | تباين ضعيف، قراءة متعبة، فشل WCAG | اترك `onSurface`/`onSurfaceVariant` من الثيم، وفعّل `SukoonGuard` |
| `Column` طويلة داخل شاشة ثابتة | فيض أصفر/أسود (overflow) على الشاشات الصغيرة | `SukoonPage` بالتمرير الافتراضي |
| إلغاء تكبير خط النظام عشان «الشكل ما يبوظش» | يحرم ضعاف البصر ويكسر إمكانية الوصول | صمّم ليتّسع الخط الكبير؛ الحارس ينبّهك عند ×1.3 |
| `left`/`right` بدل `start`/`end` | ينعكس التخطيط خطأً في العربية RTL | `EdgeInsetsDirectional` و`AlignmentDirectional` دائمًا |
| أزرار لمس صغيرة أقل من 48 | صعبة الضغط، خاصة لكبار السن | حد أدنى `SukoonSpacing.touch` ‏(48) لأي عنصر يُضغط |
| خلط preset فاتح مع أسلوب داكن (أو العكس) | شاشة نصفها فاتح ونصفها داكن | وحّد الإضاءة: `calmLight` مع فاتح، `warmDark` مع داكن |
| استيراد `material.dart` بجانب `sukoon_ui.dart` | تعارض أسماء وأخطاء محيّرة | استيراد واحد: `package:sukoon_ui/sukoon_ui.dart` |
| اعتبار بيانات القالب حقيقية | أرصدة وردود وهمية تصل للمستخدم | اربط خدمتك (`onSend`، API المحفظة) قبل الإصدار |
| تغيير كل شيء مرة واحدة | لا تعرف أي تغيير كسر الشكل | ابدأ من قالب يعمل وغيّر شيئًا واحدًا كل مرة |

---

## English summary

Design like a big company in 3 steps:

1. **Pick a template, one line** — `runApp(const SukoonAIChatApp(userName: 'Sara'))`
   for a full AI chat (add `dark: true` for the warm-dark style), or
   `runApp(const SukoonWalletApp())` for the flagship wallet.
   `SukoonTemplateGallery` previews all five templates and reports the
   pick as an id: `ai`, `wallet`, `shop`, `music`, `settings`.
2. **Pick one preset and stick to it** — `SukoonPreset.onyxOlive`
   (dark) for fintech/wallet, `SukoonAIStyle.calmLight` /
   `SukoonAIStyle.warmDark` for AI chat light/dark, or any of the ten
   `SukoonPreset` values for a general app. Never scatter hand-picked
   colors over a preset.
3. **Customize safely** — build your own screens with `SukoonPage`
   (20px margins, 640px max content width, safe area, theme
   background, scroll or column mode), `SukoonSection` (seed dot +
   title + optional action, fixed rhythm), and `SukoonStack`
   (token gaps, default 16). Wrap screens in `SukoonGuard` during
   development: it floats a small badge when `onSurface`/`surface` or
   `onPrimary`/`primary` contrast drops below WCAG AA 4.5:1, or when
   the system text scale exceeds ×1.3. It is debug-only by default
   and renders your child unchanged when everything passes.
   `SukoonGuard.contrastRatio` and `SukoonGuard.checkTheme` are pure
   and unit-testable.

Copy-paste recipes above cover AI chat (`SukoonAIChatScreen`),
wallet (`SukoonWalletScreen`), shop (`SukoonProductCard`,
`SukoonCartSheet`, `SukoonCheckoutSummary`), music
(`SukoonMusicWidget`), and settings (`SukoonGroupedList`,
`SukoonSettingsTile`, `SukoonToggleTile`).

> Simulated data only: AI replies, balances, and prices in the
> templates are demo data. Wire your own AI/backend (e.g.
> `SukoonAIChatScreen.onSend`) and financial services before shipping.
