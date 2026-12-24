# محفظة سكون الرائدة — Sukoon Wallet Flagship 💳

حزمة محفظة مالية فاخرة كاملة داخل Sukoon UI (منذ v6.1.0): شاشة
محفظة داكنة بروح الفينتك الراقي، لكن بهوية سكون الأصلية — بذرة
ذهبية، زوايا بتلة، حركة «إزهار البذرة»، وجزيرة حية. لا علامات
ولا أصول لأي طرف ثالث.

> ⚠️ **بيانات محاكاة فقط**: كل الأرصدة والأسعار والمعاملات في
> الحزمة والتطبيق التجريبي بيانات تجريبية للعرض. لا أموال حقيقية،
> ولا اتصال بأي بنك أو API مالي. اربط بياناتك وخدماتك أنت عند
> بناء تطبيق فعلي، وراعِ متطلبات الأمان والامتثال في بلدك.

> ⚠️ **Simulated data only**: every balance, price, and transaction
> in this kit and the demo is sample data for presentation. No real
> money moves and no financial API is called. Wire your own backend
> (and your own security/compliance) for a production app.

![المحفظة — داكن](assets/41-wallet-dark.png)

---

## البدء السريع — Quick start

أجمل تجربة للمحفظة مع الثيم الجديد **زيتوني ليلي**
`SukoonPreset.onyxOlive` في الوضع الداكن، والجزيرة مفعّلة
لتنبيهات المحفظة الحية:

```dart
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  runApp(
    const SukoonApp(
      preset: SukoonPreset.onyxOlive, // زيتوني ليلي
      themeMode: ThemeMode.dark,
      island: true, // لتنبيهات المحفظة عبر الجزيرة
      home: SukoonWalletScreen(),
    ),
  );
}
```

هذا كل شيء: شاشة محفظة كاملة بالرصيد والإجراءات والأصول
والمعاملات والتدفقات. جرّب أيضًا `ThemeMode.light` — للثيم
الزيتوني لوحة فاتحة كاملة — أو `SukoonAutoTheme` ليتبع الثيم
الوقت/النظام تلقائيًا.

That's it: a complete wallet screen with balance, actions, assets,
transactions, and flows. The onyx-olive preset ships a full light
palette too, and `SukoonAutoTheme` can follow time/system for you.

---

## المكوّنات — Components

| المكوّن | ماذا يفعل؟ / What it does |
|---|---|
| `SukoonWalletScreen` | الشاشة الكاملة جاهزة: هيدر + رصيد + إجراءات + أصول + معاملات. The full assembled screen. |
| `SukoonWalletHeader` | بطاقة بخامة مرسومة إجرائيًا (procedural texture)، شريحة حساب مقنّعة (masked account pill)، وزر عين للإخفاء/الإظهار. |
| `SukoonBalanceHero` | الرصيد بعدّ متحرك، مبدّل عملات USD/EGP/SAR/EUR، شريحة تغيّر ٢٤ ساعة + سباركلاين، وتفصيل قابل للتوسيع برسم دونات. Animated counting balance, currency switcher, 24h chip + sparkline, expandable donut breakdown. |
| `SukoonWalletActions` | صف الإجراءات: إضافة / إرسال / دعوة / تحويل / المزيد (Add / Send / Refer / Convert / More). |
| `SukoonEarnCard` | بطاقة «اكسب» لعروض العائد/الكسب. Earn/yield promo card. |
| `SukoonRewardsCard` | بطاقة مكافآت: المطالبة تطلق قصاصات احتفالية + صوت عملة + تنبيه جزيرة. Claim → confetti + coin sound + island. |
| `SukoonAssetTile` | صف أصل في القائمة (أيقونة، اسم، سعر، تغيّر، سباركلاين). |
| `SukoonAssetSheet` | ورقة تفاصيل الأصل: رسم بياني كبير وأزرار شراء/بيع. Big chart with buy/sell. |
| معاملات (transactions timeline) | خط زمني للمعاملات مع بحث وفلترة. Searchable, filterable timeline. |
| `SukoonSendSheet` | تدفق الإرسال: لوحة أرقام مخصصة، عرض الرسوم، تأكيد بفتح بالوجه. Custom keypad, fee, face-unlock confirm. |
| `SukoonConvertSheet` | تدفق التحويل بين العملات مع زر تبديل بقلبة (flip swap). |
| `SukoonAddSheet` | ورقة إضافة أموال. Add-money sheet. |
| `SukoonReferCard` | بطاقة دعوة الأصدقاء. Referral card. |
| `SukoonWalletIsland` | مساعدات جزيرة المحفظة: تنبيه سعر، نشاط حي لتحويل، مكافآت. Island helpers (below). |
| `SukoonCurrency` | نموذج العملة (رمز، كود، خانات عشرية). Currency model. |
| `SukoonMoneyFormatter` | تنسيق المبالغ بأرقام عربية أو إنجليزية. Arabic/English digit formatting. |
| `SukoonAnimatedMoney` | مبلغ يعدّ بسلاسة عند تغيّره. Smoothly counting money text. |
| `SukoonAmountKeypad` | لوحة أرقام إدخال المبالغ المخصصة. Amount-entry keypad. |
| `SukoonPrivacyBlur` | تمويه الأرقام الحساسة حتى تكشفها. Blur sensitive figures until revealed. |
| `SukoonAutoTheme` | ثيم يتبع الوقت/النظام تلقائيًا. Auto light/dark by time/system. |

يمكنك استخدام الشاشة كاملة، أو تركيب المكوّنات منفردة داخل
شاشاتك — كلها ترث ثيم سكون الحالي وتعمل مع أي preset، وإن كانت
مصممة لتتألق مع `onyxOlive`.

Use the whole screen, or compose the pieces into your own layouts.
Everything inherits the active Sukoon theme and works with any
preset, though it shines brightest on `onyxOlive`.

---

## العملات والتنسيق — Currency & formatting

- العملات المدعومة في مبدّل الرصيد: **USD / EGP / SAR / EUR**
  (دولار، جنيه مصري، ريال سعودي، يورو)، وتبديلها يعيد عدّ
  الرصيد بحركة سلسة عبر `SukoonAnimatedMoney`.
- `SukoonCurrency` يصف كل عملة (الكود والرمز وعدد الخانات)،
  و`SukoonMoneyFormatter` يحوّل القيمة إلى نص منسّق: فواصل
  آلاف، خانات عشرية صحيحة، وأرقام **عربية (٠١٢٣)** أو
  **إنجليزية (0123)** بحسب اللغة/الإعداد.
- أسعار الصرف في الحزمة **محاكاة** للعرض؛ في تطبيقك الحقيقي
  مرّر أسعارك من مصدرك الموثوق.

The balance switcher covers USD/EGP/SAR/EUR with an animated
re-count on switch. `SukoonCurrency` describes each currency and
`SukoonMoneyFormatter` renders amounts with grouping, correct
decimals, and Arabic (٠١٢٣) or Latin (0123) digits. Exchange rates
in the kit are simulated — supply real rates from your own source.

---

## التدفقات — Flows

- **إرسال (Send)** — `SukoonSendSheet`: إدخال المبلغ بلوحة
  `SukoonAmountKeypad`، مراجعة الرسوم والإجمالي، ثم تأكيد
  بفتح بالوجه، وينتهي بتنبيه نجاح/نشاط حي عبر الجزيرة.
- **تحويل (Convert)** — `SukoonConvertSheet`: اختيار عملتين
  ومبلغ، وزر تبديل يقلب الاتجاه بحركة flip.
- **إضافة (Add)** — `SukoonAddSheet`: ورقة إضافة أموال بخيارات
  جاهزة للربط بوسائل الدفع لديك.
- **دعوة (Refer)** — `SukoonReferCard`: بطاقة مشاركة/دعوة.
- **شراء/بيع (Buy/Sell)** — من `SukoonAssetSheet` بعد فتح أي
  أصل من `SukoonAssetTile`، مع رسم بياني كبير لحركة السعر.
- **مكافآت (Rewards)** — المطالبة من `SukoonRewardsCard`
  تحتفل بقصاصات وصوت عملة وتنبيه جزيرة.

كل تدفق واجهةٌ فقط: لا تنفيذ فعلي لأي عملية مالية. اربط
أزرار التأكيد بمنطقك الخلفي.

Every flow is UI only — no financial operation is executed. Hook
the confirm actions to your own backend.

---

## الجزيرة — Wallet island helpers

مع `SukoonApp(island: true)` تستخدم المحفظة جزيرة سكون
لأحداثها الحية عبر `SukoonWalletIsland`:

- **تنبيه سعر (price alert)**: كبسولة حية عند بلوغ أصل سعرًا
  مستهدفًا.
- **نشاط تحويل حي (transfer live activity)**: حالة التحويل
  الجاري تبقى ظاهرة في الجزيرة أثناء تنقّلك.
- **مكافآت (rewards)**: إعلان المطالبة بالمكافأة في الجزيرة.

With the island enabled, `SukoonWalletIsland` surfaces price
alerts, in-progress transfer live activity, and reward claims in
the Sukoon Island pill. See also [ISLAND.md](ISLAND.md).

---

## الخصوصية — Privacy

- زر **العين** في `SukoonWalletHeader` يخفي/يظهر الأرصدة
  فورًا — مفيد في الأماكن العامة.
- `SukoonPrivacyBlur` يموّه أي رقم حساس (رصيد، رقم حساب)
  حتى يكشفه المستخدم، ويمكن تغليف أي ويدجت به.
- شريحة الحساب في الهيدر **مقنّعة** افتراضيًا (تظهر آخر
  أرقام فقط).

The eye toggle hides balances instantly, `SukoonPrivacyBlur` can
wrap any sensitive figure, and the account pill is masked by
default. Note: this is presentation privacy, not security — real
authentication and encryption are your app's job.

---

## التخصيص — Customization

- **الثيم**: `SukoonPreset.onyxOlive` هو الزيتوني الليلي
  المصمم للمحفظة (داكن فحمي-زيتوني + فاتح كامل)، لكن كل
  المكوّنات تعمل مع الـ presets العشرة كلها أو ثيم من لون
  بذرة خاص — راجع [THEMING.md](THEMING.md).
- **الثيم التلقائي**: `SukoonAutoTheme` يبدّل بين الفاتح
  والداكن بحسب الوقت/النظام، فيفتح التطبيق داكنًا ليلًا
  وفاتحًا نهارًا دون تدخّل.
- **اللغة والأرقام**: عربي RTL أولًا مع أرقام عربية أو
  إنجليزية عبر `SukoonMoneyFormatter`، وإنجليزي LTR كامل.
- **الصوت**: صوت العملة عند المطالبة بالمكافأة يتبع إعداد
  أصوات الواجهة العام (معطّل افتراضيًا) — راجع
  [EFFECTS_AND_SOUND.md](EFFECTS_AND_SOUND.md).
- **الحركة**: العدّ والقلبات والقصاصات تحترم إعداد تقليل
  الحركة في النظام.

---

## لقطات — Screenshots

رندرات ذهبية من شاشات التطبيق التجريبي الفعلية (تبويب
«المحفظة»)، في `docs/assets/`:

| اللقطة | المحتوى |
|---|---|
| `41-wallet-dark.png` | المحفظة بالزيتوني الليلي (داكن) |
| `42-wallet-light.png` | المحفظة فاتحة |
| `43-asset-sheet.png` | ورقة تفاصيل أصل ورسمها الكبير |
| `44-send-flow.png` | تدفق الإرسال ولوحة الأرقام |
| `45-earn-rewards.png` | الكسب والمكافآت |
| `46-transactions.png` | خط المعاملات الزمني والبحث/الفلترة |

![المحفظة — فاتح](assets/42-wallet-light.png)

---

## القيود — Limitations

- **محاكاة كاملة**: لا بنوك، لا APIs، لا أسعار حقيقية، لا
  تنفيذ لعمليات شراء/بيع/تحويل. الحزمة واجهة وتجربة فقط.
- تأكيد «الفتح بالوجه» في تدفق الإرسال واجهة عرض؛ المصادقة
  البيومترية الحقيقية مسؤولية تطبيقك (منصّة الجهاز).
- الخصوصية هنا بصرية (إخفاء/تمويه) وليست تشفيرًا أو حماية
  بيانات.
- أسعار الصرف والرسوم المعروضة أمثلة؛ استبدلها بقيمك
  الحقيقية قبل أي إطلاق.

Fully simulated: no banks, APIs, live prices, or executed trades.
Face-unlock confirm and privacy blur are presentation-layer only;
real biometrics, encryption, rates, and fees are yours to provide.
