# Changelog — سجل التغييرات

كل التغييرات المهمة في Sukoon UI موثقة هنا.
يتبع المشروع [Semantic Versioning](https://semver.org/lang/ar/).

## [11.0.0] — 2026-12-24

إصدار «المكتبة الفاخرة»: مكتبة أقوى لهاتف وموقع، لا تطبيق جديد.

### أُضيف
- أصداف بسطر واحد: `SukoonLuxuryApp`، `SukoonAgentAppV2`،
  `SukoonLandingPage`، `SukoonStorefront`، `SukoonDashboardShell`.
- أنظمة مكتبة: Studio Pro، DevTools، لوحة أوامر ⌘K، تعاون حي،
  تكيّف ساعة→تلفاز، نمو/تحليلات، محتوى/مستندات/بريد/قرّاء،
  مكانية/جسيمات، صوت/وصول، مزامنة/عدم اتصال.
- إيموجي فاخر حقيقي: 334 Microsoft Fluent Emoji 3D (MIT) + 24
  متحركة APNG + منتقي بروح تيليجرام وملصقات واستيراد حزم خاصة.
- ويب بتماثل فاخر: CSS 266 صنفًا، مكونات React جديدة، 6 قوالب
  مواقع HTML+React في `templates/web/`، منتقي إيموجي ويب.
- قوالب هاتف جديدة: اجتماعي، صحة، لوحة تحكم.
- توثيق: `docs/V11.md`، `docs/EMOJI.md`، دليل وكيل §18 (بناء
  تطبيق هاتف فاخر / موقع فاخر خطوة بخطوة).

## [10.0.0] — 2026-12-24

إصدار «التكاملات»: كل مكتبات API القوية حزم اختيارية أنيقة، والقلب
خفيف كما هو.

### أُضيف
- **`packages/sukoon_device`**: battery_plus، connectivity_plus
  (7.3.1 لتعارض dbus)، sensors_plus، vibration، local_auth،
  permission_handler، geolocator، share_plus، app_links،
  in_app_review، workmanager، flutter_local_notifications — مربوطة
  بالجزيرة والتكيّف والدفع ومركز الإشعارات.
- **`packages/sukoon_media`**: rive، flutter_animate (Seed Bloom)،
  confetti بذور، cached_network_image، just_audio، video_player،
  image/file picker، mobile_scanner، qr_flutter (QR دفع/2FA حقيقي).
- **`packages/sukoon_data`**: dio (إعادة/كاش/أخطاء عربية)،
  web_socket_channel (بث وكيل)، go_router، Riverpod، Markdown.
- **`packages/sukoon_backend`**: Supabase + Firebase كاملة
  (auth/firestore/messaging) بوضع تجريبي آمن ودفع للجزيرة بشعار.
- تطبيق تجريبي: شاشتا «التكاملات» و«تكاملات حية» (كتالوج ومحاكاة؛
  الإضافات الأصلية غير مضمّنة في APK التجميع اليدوي).
- توثيق: `docs/INTEGRATIONS.md` ووصفات في دليل الوكلاء.

## [9.1.0] — 2026-12-24

إصدار «الشعارات الحقيقية»: استبدال أيقونات العلامات المرسومة يدويًا
في v9.0.0 بالشعارات الحقيقية الجاهزة كاملة الألوان.

### تغيّر
- **Brand icons**: ٤٤ شعارًا حقيقيًا (Gmail وGitHub وPython وHTML5…)
  كملفات SVG في `assets/brands/` من مجموعة Iconify Logos
  (CC0-1.0) وSimple Icons (CC0-1.0 لأمازون)، تُعرض بـ
  `flutter_svg` (تبعية جديدة). الواجهة كما هي:
  `SukoonBrandIcon`/`SukoonConnectButton`/`SukoonLanguageChip`
  وجزيرة الشعارات تظهر بالشعارات الحقيقية تلقائيًا. المصادر
  والتراخيص في `docs/BRAND_ICONS.md`.
- **Web/RN**: نفس بيانات SVG الحقيقية في `brand-svg-data.ts`.
- مثال التطبيق: إصدار 9.1.0 (code 12).

## [9.0.0] — 2026-12-24

إصدار «الوكيل الفاخر»: أي وكيل أو مبتدئ يبني تطبيق وكيل ذكاء
اصطناعي بسكون فيخرج بمستوى الشركات العالمية وأهدى.

### أُضيف
- **Agent Kit Pro**: `SukoonAgentApp` بسطر واحد، خيط وكيل كامل
  (تفكير، أدوات بحبوب فروق، تنفيذ، كتابة ملفات، كود ملوّن،
  Diff، Artifact، ملخص، ملفات معدّلة/Apply، طابور، تفرّع،
  خطأ/إعادة) و`SukoonComposerPro` وقالب `templates/agent_app.dart`.
- **Brand & Language Icons**: ٤٤ علامة/لغة متجهية أصلية مبسطة،
  `SukoonBrandIcon`، `SukoonConnectButton`، `SukoonLanguageChip`،
  معرض علامات — في Flutter والويب (SVG/React). العلامات ملك
  أصحابها والاستخدام اسمي.
- **Island Pro + Logo Islands**: حالات وكيل، حافة لامعة،
  `SukoonLogoNotify` بأي شعار/أيقونة/صورة وأزرار وتقدم،
  وحالات Gmail/GitHub/WhatsApp/Spotify/وكيل، ومعرض جزيرة شعارات.
- **Discovery Masonry**: شبكة اكتشاف وبطاقات فن إجرائي وشريط
  تنقّل زجاجي عائم.
- **Foolproof Luxury**: `SukoonLuxury` و`SukoonGuardV2` ووصفات
  تصميم دقيقة في دليل الوكلاء.

## [8.0.0] — 2026-12-24

إصدار «تعدد المنصات»: هوية سكون الواحدة خارج Flutter، بلا كسر
لواجهة Flutter الرائدة (تبقى في جذر المستودع، `ref: v8.0.0`).

### أُضيف
- **SwiftUI** `packages/sukoon-swiftui`: iOS 17+/macOS 14+، عشر
  هويات، PetalShape، جزيرة، مكوّنات أساس، أمثلة واختبارات
  (مراجعة كود فقط في بيئة البناء — لا Swift toolchain).
- **React Native** `packages/sukoon-react-native`
  (`@sukoon/ui-react-native`): Provider + 22 مكوّنًا، بلا تبعيات
  أصلية، TypeScript strict (`tsc` ناجح)، `dist/` مبني.
- **Web** `packages/sukoon-web` (`@sukoon/ui-web`): CSS بلا إطار
  + مكوّنات React وdemo ثابت (`tsc --noEmit` ناجح).
- **Tokens** `packages/sukoon-tokens`: `tokens.json` مصدر حقيقة
  يولّد CSS/TS/Swift/Kotlin/Dart؛ فحص اتساق 2603 فحصًا ناجحًا.
- **Jetpack Compose** `packages/sukoon-compose`: أندرويد أصلي —
  عشر هويات فاتح/داكن، PetalShape RTL، Seed Bloom، 22 مكوّنًا
  وجزيرة بقائمة أولويات ومثال معرض؛ فحص صياغة kotlinc ناجح،
  بلا بناء Gradle في بيئة البناء (التنزيلات محجوبة).
- الديمو: شاشة «المنصات» (بطاقات + مقتطفات + نقاط الهويات العشر)
  ولقطة golden جديدة `65-platforms` (المجموع 65).
- توثيق: `docs/PLATFORMS.md` (مصفوفة منصات)، `docs/V8.md`، قسم
  متعدد المنصات في README، قسم اختيار منصة في AI_AGENT_GUIDE.md،
  تحديث llms.txt.
- الديمو 8.0.0 (versionCode 10) بنفس مفتاح debug السابق.

## [7.0.0] — 2026-12-24

إصدار «التوسعة الضخمة»: 14 موديولًا جديدًا كاملًا تحت
`lib/src/sukoon/modules/` — أكثر من 33 ألف سطر جديد و258 نوعًا عامًا
جديدًا (المجموع 629 نوع سكون)، بلا كسر لأي واجهة سابقة.

### أُضيف
- **تجارة**: صفحة منتج، سلة، كوبون، إتمام شراء، تتبع طلب، مفضلة،
  تقييمات، فلاش سيل، مقارنة أسعار.
- **اجتماعي**: منشورات، قصص وعارض، تعليقات، بروفايل، LIVE، تفاعلات،
  مشاركة v2، شارة موثقة. **طعام**: مطاعم، قائمة، مخصّص طبق، تتبع توصيل.
  **سفر**: رحلات، مقاعد، فنادق، بطاقة صعود v2، محوّل عملات.
- **صحة**: نشاط، نوم، نبض، ماء، أدوية، BMI، نقاط صحة.
  **تعليم**: كورسات، مشغّل دروس، كويز، فلاش كاردز، شهادة، سلسلة.
  **مالية**: ميزانية، دونات مصروفات، ادخار، قروض، أسهم، فواتير.
  **إنتاجية**: مهام، تقويم وأجندة، ملاحظات، بومودورو، ملفات.
- **وسائط برو**: واجهة فيديو، معادل صوتي، محرر صور، معرض masonry.
  **مصادقة وأمان**: دخول/تسجيل، بصمة، PIN v2، أجهزة، 2FA، قوة كلمة مرور.
- **تصور بيانات**: heatmap/funnel/radar/treemap/شموع/waterfall/bullet.
  **مكتبة حركة**: 32 تأثيرًا + ملعب + 6 انتقالات صفحات.
  **إمكانية وصول وتدويل**: مقياس خط، تباين عالٍ، عمى ألوان، منسّقات، تدقيق RTL.
  **مكونات ذكية**: إكمال تلقائي عربي، وسوم، عجلة ألوان، منتقيا أيقونات/إيموجي،
  نطاق تاريخ، شجرة، ترقيم، فتات خبز، تعدد اختيار.
- توثيق: `docs/V7.md`، `docs/ARCHITECTURE.md` (خريطة ملفات)، تحديث
  README/COOKBOOK/API_REFERENCE/AI_AGENT_GUIDE/llms.txt.
- الديمو: مركز «وحدات v7» بمعرض لكل موديول + لقطات جديدة.

## [6.2.0] — 2026-12-24

إصدار «الإصلاح والسلاسة»: إصلاحات تفاعل من تجربة جهاز حقيقي
(SM-A725F) + نظام إشعارات v2 + حزمة ميزات + دليل وكلاء ذكاء.

### أُصلح
- **زر السحب لا يسحب**: لم يكن هناك زر سحب حقيقي أصلًا؛ أُضيف
  `SukoonSlideToConfirm` بسحب حقيقي يتبع الإصبع 1:1، واعٍ بـ RTL،
  عتبة تأكيد ونابض رجوع وحالة نجاح واهتزاز.
- **الأزرار تخرج من مكانها عند الضغط**: تمدد الزجاج السائل
  (stretch 0.25) خُفّض واحتُوي داخل حجمه؛ `SukoonPressable`
  المغناطيسي أُصلح (إزاحة بالبكسل، لا يسرق تمرير القائمة).
- **زر «شحن» مقصوص** أسفل بطاقة المحفظة: بطاقة أطول وزر حقيقي
  بحشوة كاملة داخل البطاقة.
- تدقيق سحب شامل: `SukoonSwipeAction` (مفتاح ثابت)، جزيرة مقسومة
  تتبع الإصبع، `SukoonSwipeDeck`/`SukoonRangeSlider` لا يسرقان
  التمرير العمودي، `SukoonMagneticButton` بلا اهتزاز حلقي.

### أُضيف
- **إشعارات v2**: `SukoonNotify` موحّد (جزيرة/بانر/توست/صامت)،
  `SukoonNotificationCenter` مجمّع بسحب أرشفة/حذف يعمل مع تراجع،
  إشعارات غنية (إجراءات/تقدم)، `SukoonQuietHours` وضع هدوء.
- **حزمة v6.2**: حالات فارغة/خطأ/انقطاع، بحث ذكي باقتراحات،
  شريط تصفية وفرز، معالج خطوات، تقييم وجوه، خطوات تقدم،
  أفاتار حضور، علامة صح متحركة، زر نسخ، لوحة بمستويين،
  قصاصات أشكال، سحب للتحديث بإزهار البذرة.
- **للوكلاء**: `AI_AGENT_GUIDE.md` + `llms.txt` + `docs/COOKBOOK.md`
  + `docs/API_REFERENCE.md` + `templates/` تطبيقات بداية كاملة.
- الديمو: شريط سفلي ٦ تبويبات (إشعارات بدل الازدحام) وشبكة
  «المزيد من سكون» في الرئيسية.

## [6.1.0] — 2026-12-24

إصدار «المحفظة الرائدة» Wallet Flagship: تجربة محفظة مالية فاخرة
داكنة بهوية سكون الأصلية — مستوحاة من روح واجهات الفينتك
الراقية دون أي علامات أو أصول لطرف ثالث. كل البيانات **محاكاة**
للعرض فقط؛ لا أموال حقيقية ولا اتصال بأي API مالي.

### أُضيف
- **ثيم `SukoonPreset.onyxOlive` (زيتوني ليلي)**: فحم زيتوني داكن
  بروح فينتك فاخرة، مع لوحة فاتحة كاملة — يصبح عدد الـ presets
  عشرة.
- **حزمة المحفظة** `lib/src/sukoon/kits/sukoon_wallet.dart`:
  `SukoonWalletScreen` شاشة كاملة، و`SukoonWalletHeader` ببطاقة
  ذات خامة مرسومة إجرائيًا وشريحة حساب مقنّعة وزر عين
  للإخفاء/الإظهار.
- **بطل الرصيد** `SukoonBalanceHero`: عدّ متحرك للأرقام، مبدّل
  عملات (USD/EGP/SAR/EUR)، شريحة تغيّر ٢٤ ساعة مع سباركلاين،
  وتفصيل قابل للتوسيع برسم دونات.
- **إجراءات المحفظة** `SukoonWalletActions`
  (إضافة/إرسال/دعوة/تحويل/المزيد)، وبطاقتا `SukoonEarnCard`
  و`SukoonRewardsCard` (مطالبة بالمكافأة مع قصاصات وصوت عملة
  وتنبيه عبر الجزيرة).
- **الأصول**: `SukoonAssetTile` و`SukoonAssetSheet` برسم بياني
  كبير وأزرار شراء/بيع، وخط زمني للمعاملات مع بحث وفلترة.
- **تدفقات كاملة**: `SukoonSendSheet` (لوحة أرقام مخصصة، رسوم،
  تأكيد بفتح بالوجه)، `SukoonConvertSheet` (تبديل بقلبة)،
  `SukoonAddSheet`، وبطاقة الدعوة `SukoonReferCard`.
- **تكامل الجزيرة** `SukoonWalletIsland`: تنبيه سعر، نشاط حي
  لتحويل جارٍ، ومكافآت — عبر جزيرة سكون.
- **أدوات مالية**: `SukoonCurrency` و`SukoonMoneyFormatter`
  (أرقام عربية/إنجليزية)، `SukoonAnimatedMoney`،
  `SukoonAmountKeypad`، `SukoonPrivacyBlur` لإخفاء الأرقام
  الحساسة، و`SukoonAutoTheme` لثيم يتبع الوقت/النظام.
- **حزمة محادثة الذكاء الاصطناعي** `sukoon_ai_chat.dart`:
  `SukoonAIChatScreen` (ترحيب، مؤلّف بأوضاع، منتقي نماذج، بثّ
  كتابي، كتل كود، درج سجل، إعدادات)، أسلوبا Calm Light وWarm
  Dark، وتطبيقا السطر الواحد `SukoonAIChatApp`/`SukoonWalletApp`
  ومعرض قوالب — الردود محاكاة، الربط عبر `onSend`.
- **حماية المبتدئين**: `SukoonPage`/`SukoonSection`/`SukoonStack`
  و`SukoonGuard` (فحص تباين WCAG في التطوير) ودليل
  `docs/BEGINNER.md`.
- تبويبا «المحفظة» و«سكون AI» في التطبيق التجريبي، ولقطات جديدة
  41–51 (محفظة داكنة/فاتحة، ورقة أصل، تدفق إرسال، كسب
  ومكافآت، معاملات) — رندرات ذهبية من شاشات التطبيق الفعلية.

الدليل الكامل في [docs/WALLET.md](docs/WALLET.md).

## [6.0.0] — 2026-12-24

إصدار الارتقاء البصري: ألوان أغنى وتنسيق أدق وحزمة تجارب بمستوى
الهواتف الرائدة، كلها أصلية بهوية سكون.

### أُضيف
- ٣ ثيمات جديدة (أورورا/لؤلؤي/منتصف الليل) فوق الستة، نظام
  تدرّجات، ٤ خامات (مطفي/مصنفر/لؤلؤي/لامع)، حواف مضيئة، ظلال
  ملوّنة، مقياس خط بأرقام جدولية.
- ٤٢ أيقونة بذرة أصلية `SukoonIcons` مرسومة بـ CustomPainter.
- ويدجت شاشة رئيسية (٨ أنواع + مكدس + شبكة تحرير مهتزة)، وضع
  انتظار بصبغة ليلية، مركز تحكم، شاشة قفل بإشعارات مكدسة.
- دفع بتأكيد بالوجه ومحفظة بطاقات مرور بباركود مرسوم، كاميرا
  كاملة الواجهة، كلمات كاريوكي وبودكاست ومذكرات صوتية.
- رادار وبوصلة وميزان، منشئ اختصارات، لوحات وقت شاشة وبطارية
  وتركيز ومكتبة تطبيقات.
- ذكريات وملاحظات وتذكيرات وبريد وملفات وترجمة ولوحة اتصال
  وجهات وخرائط مرسومة.
- الجزيرة ٣: بث/نقطة اتصال/VPN/مشاركة/سيارة/تمرين + صف ويدجت.
- تبويب «الارتقاء» في التطبيق التجريبي و٤٠ لقطة.

### حُدّث
- فحص pub.dev 2026-12-24: `liquid_glass_widgets` 1.33.0 و
  `material_ui` 1.14.0 و`lottie` 3.8.2 ما زالت الأحدث.

## [5.0.0] — 2026-12-24

### أُصلح
- **كراش إطلاق الـ APK التجريبي** (`NoClassDefFoundError:
  kotlinx/coroutines/flow/StateFlowKt`): التجميع اليدوي كان يفتقد
  تبعيات AndroidX الانتقالية. الآن تُحل الشجرة كاملة (37 مكتبة)
  وتُدمج وتُدكس معًا، مع فحص `tool/check_apk_dex.py` قبل كل إصدار.

### أُضيف
- **ذكاء تكيّفي**: إيقاع اليوم، وعي البطارية، وضع اليد الواحدة،
  لمس دقيق متكيّف، إجراءات سريعة تتعلم محليًا.
- **تصدير الاستوديو**: Figma Tokens JSON، CSS، Compose Kotlin،
  SwiftUI، React Native TS.
- **نماذج من مخطط** Dart/JSON متعددة الخطوات بتحقق عربي.
- **أربع خلفيات شيدر** GLSL أصلية مع سقوط آمن عند البطارية المنخفضة.
- **حزم v5**: تحفيز، عادات، تركيز/بومودورو، كانبان، جدول قابل للفرز،
  توقيع، كانفس رسم، موجة صوتية، بانر مزامنة/عدم اتصال.
- أنماط اهتزاز مسماة، حزمة أصوات v2 (5 أصوات أصلية)، ملحّن أصوات.
- مولّد شاشات CLI: `tool/sukoon_gen.dart` (login/home/settings/shop/chat).
- تبويبا «تكيّف» و«الحزم» محدّثان في التطبيق التجريبي، 29 لقطة.

## [4.0.0] — 2026-12-24

تحديث ضخم: من نظام تصميم إلى **منصة واجهات متكاملة**.

### أُضيف
- **استوديو سكون** `SukoonStudio`: مصمم ثيمات حي (preset/بذرة/نصف قطر/حركة/
  خط/زجاج/ليلي) مع معاينة حية وفحص تباين WCAG وتصدير كود Dart جاهز للنسخ.
- **رسوم بيانية** أصلية: خطي بتلميح، أعمدة، دونات، حلقات نشاط، مقياس،
  سباركلاين وعدّاد متحرك — CustomPainter بدون تبعيات.
- **حزم تطبيقات جاهزة**: ترحيب، اشتراك، قفل PIN، قصص، محادثة كاملة، متجر
  وسلة، بنك وتحويل، منزل ذكي وثرموستات، طقس.
- **جزيرة سكون 2**: جزيرة منقسمة لنشاطين معًا، 5 حالات جديدة (فتح بالوجه،
  مشاركة، تركيز، بطارية، تسجيل)، بطاقة نشاط مباشر.
- **حزمة حركة وفيزياء**: بطاقة مائلة ثلاثية، كومة بطاقات قابلة للسحب،
  هيدر بارالاكس، دخول متدرج، انتقالات صفحات جديدة، زر مغناطيسي.
- **عناصر جديدة**: تقويم شهري عربي، قرص وقت، سلايدر نطاق، قبل/بعد،
  لوحة ألوان من بذور، معرض صور بملء الشاشة.
- صفحة هبوط GitHub Pages في `docs/index.html`، وكتالوج عناصر قابل للبحث
  في التطبيق التجريبي.

### حُدّث
- `liquid_glass_widgets` من 1.32.1 إلى **1.33.0** (أحدث إصدار 2026-12-24).
- `material_ui` 1.14.0 و`lottie` 3.8.2 ما زالا الأحدث.

## [3.0.0] — 2026-12-24

إصدار رئيسي: من «ثيم جميل» إلى **نظام تصميم متكامل** سهل الاستخدام في أي تطبيق.

### أُضيف

- **`SukoonApp`** — غلاف جاهز حول `MaterialApp` يضبط الثيمين الفاتح والداكن،
  واتجاه RTL، ومفوّضات الترجمة، بسطر واحد:
  `SukoonApp(title: 'تطبيقي', preset: SukoonPreset.sukoon, themeMode: ThemeMode.system, locale: Locale('ar'), home: ...)`.
- **٦ ثيمات جاهزة** (`SukoonPreset`): `sukoon` (أخضر مريمية جوهري + بذرة
  ذهبية)، `ocean`، `sunset`، `violet`، `rose`، `mono` — كلٌّ منها بلوحة فاتحة
  وداكنة كاملة.
- **`SukoonTheme.light/dark(preset:)`** للإعداد اليدوي، و
  **`SukoonTheme.fromSeed(seedColor, brightness)`** لتوليد ثيم كامل من لون واحد.
- **`SukoonPresetPicker`** للتبديل الحيّ بين الثيمات، و**`SukoonColorSwatches`**
  كمنتقي ألوان بهوية سكون.
- **اختصارات `context`**: `context.colors`، `context.textTheme`،
  `context.isDark`، `context.isTablet`، `context.isDesktop`، مع
  `SukoonBreakpoints` (مدمج `< 600`، متوسط `< 1024`، موسّع).
- **`SukoonAdaptiveScaffold`** — تنقّل زجاجي سفلي على الهاتف وسكة تنقّل على
  التابلت والديسكتوب تلقائيًا.
- **مكوّنات جديدة**: `SukoonOtpInput`، `SukoonRatingStars`، `SukoonStepper`،
  `SukoonTimeline`، `SukoonSkeleton`/`SukoonSkeletonList`، `SukoonEmptyState`،
  `SukoonSearchField`، `SukoonAccordion`، `SukoonAvatar`/`SukoonAvatarStack`،
  `SukoonSpeedDialFab`، `SukoonSegmentedControl`، `SukoonChipGroup`،
  `SukoonProgressRing`، `SukoonSparkline`، `SukoonStatCard`،
  `SukoonSectionHeader`، `SukoonSettingsTile`، `SukoonToggleTile`،
  `SukoonSliderTile`، `SukoonCarousel` + `SukoonPageDots`،
  `SukoonWeekCalendarStrip`، ومساعدات `SukoonToast.show`،
  `SukoonDialogs.confirm`، `SukoonSheets.show`.
- **Lottie** (`lottie ^3.8.2`): خمس رسوم أصلية صُنعت لسكون
  (`seed_loader`، `success_bloom`، `heart_burst`، `empty_seed`،
  `onboarding_bloom`) مع ويدجت `SukoonLottie`، `SukoonSuccessAnimation`،
  `SukoonEmptyAnimation`، `SukoonLoadingAnimation`، `SukoonHeartBurst`،
  `SukoonOnboardingAnimation`، وتحكم كامل عبر `SukoonLottieController`
  (تشغيل/إيقاف/عكس/تكرار)، وإطار ثابت عند تقليل الحركة.
- **أصوات واجهة أصلية** عبر `SukoonSounds.instance` (معطّلة افتراضيًا):
  `tap`، `toggleOn`، `toggleOff`، `success`، `error`، `bloom`، `tick` —
  ملفات WAV مُركّبة خصيصًا، تُشغَّل عبر قناة المنصّة `sukoon_ui/sounds`
  (SoundPool على أندرويد، وصمت آمن في غيرها).
- **جزيرة سكون `SukoonIsland`** — كبسولة زجاجية عائمة مستوحاة من Dynamic
  Island بهوية سكون الأصلية (نقطة بذرة، زوايا بتلة، تحوّل نابضي بين مدمجة/
  مصغّرة/موسّعة/نشاط حي)، مع طابور وأولوية واختفاء تلقائي ولمس للتوسيع وسحب
  للإخفاء. أنواع جاهزة: مكالمة واردة، موسيقى بموجة صوتية حية، مؤقّت، شحن،
  تقدم تنزيل، نجاح/خطأ، رسالة، ملاحة، تسجيل، فتح قفل، مشاركة، وضع صامت.
  التفعيل عبر `SukoonApp(island: true)` أو `SukoonIslandHost`.
- **حزمة لمسات آيفونية**: `SukoonGroupedList` (إعدادات مجمّعة داخلية)،
  `SukoonLargeTitleAppBar` (عنوان كبير منهار)، `SukoonContextMenu` (ضغط
  مطوّل)، `SukoonActionSheet`، `SukoonShareSheet`، `SukoonAlert`، حقل بحث
  بزر إلغاء، وفيزياء تمرير مطاطية `SukoonScrollPhysics`.
- **تأثيرات**: `SukoonConfetti` (انفجار جزيئات بذور)،
  `SukoonAnimatedCounter`، `SukoonGradientMesh`، `SukoonShimmer`،
  `SukoonPullRefresh`، `SukoonSwipeAction`، `SukoonMarquee`، وضغط مغناطيسي
  عبر `SukoonPressable(magnetic: true)`.
- **توثيق كامل**: README بالعربية أولًا ثم الإنجليزية، وأدلة في `docs/`
  (البدء، المكوّنات، الثيمات، الحركة، التأثيرات والصوت، وصفات شاشات،
  الهجرة من Material)، مع قوالب Issues وCI على GitHub Actions.

### حُسّن

- ألوان أكثر نضجًا وتناسقًا عبر كل الـ presets، ووضع ليلي أعمق وأريح للعين.
- تباين النصوص الأساسية عند مستوى WCAG AA (الحبر على العاجي ≈ 13:1،
  والأبيض على الأخضر الجوهري ≈ 6.5:1 تقريبًا).
- تنظيم المكتبة لتسهيل الاستخدام في أي تطبيق: استيراد واحد
  `package:sukoon_ui/sukoon_ui.dart` يصدّر Material 3 كاملة + مكوّنات سكون.

### الأساس التقني

- تطوير لسورس `material_ui 1.14.0` (Material 3) — لا بناء من الصفر.
- دمج `liquid_glass_widgets 1.32.1` لعناصر الزجاج السائل.
- خطوط Inter + IBM Plex Sans Arabic (OFL). خط SF Pro ملكية Apple ولا يُوزَّع.

## [2.0.0] — 2026-12-23

الإصدار الأول من هوية «الحجر الحي»:

- تطوير سورس Material 3 (`material_ui 1.14.0`) بزوايا «بتلة» `28/28/28/10`
  وحركة «إزهار البذرة» Seed Bloom داخل قلب المكتبة.
- دمج عناصر الزجاج السائل من `liquid_glass_widgets 1.32.1`: شريط تنقّل زجاجي
  عائم، أسطح وبطاقات وأزرار زجاجية.
- لوحة ألوان أساسية (عاجي دافئ، أخضر مريمية عميق، بذرة ذهبية) بوضعين فاتح
  وداكن، ودعم عربي/RTL كامل بخط IBM Plex Sans Arabic وInter.
- مكوّنات أولى: `SukoonGlassSurface`، `SukoonGlassNavBar`،
  `SukoonGlassCard`، `SukoonGlassButton`، `SukoonPressable`، `SukoonBloomIn`،
  `SukoonSeedLoader` وغيرها.
- تطبيق تجريبي (example) يعرض الهوية والمكوّنات على أندرويد.
