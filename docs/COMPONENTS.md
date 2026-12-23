# كتالوج المكوّنات — Components

![المكوّنات](assets/02-components.png)

كل مكوّنات سكون تبدأ بـ `Sukoon` وتأتي من استيراد واحد:

```dart
import 'package:sukoon_ui/sukoon_ui.dart';
```

وإلى جانبها تعمل **كل ويدجت Material 3** (`FilledButton`، `Switch`،
`Slider`، `Card`، `TextField`، `NavigationBar`…) بهوية سكون من الاستيراد
نفسه — هذا الدليل يغطي مكوّنات سكون الخاصة.

---

## الزجاج السائل

### `SukoonGlassSurface`
السطح الزجاجي الأساسي: ضبابية حقيقية، لمعة حافة، وفيزياء هلامية خفيفة عند
اللمس. أساس بقية مكوّنات الزجاج.

```dart
SukoonGlassSurface(
  padding: const EdgeInsets.all(SukoonSpacing.lg),
  child: const Text('سطح زجاجي فوق أي خلفية'),
)
```

### `SukoonGlassNavBar`
شريط تنقّل سفلي زجاجي عائم بمؤشر بذرة ينزلق بين التبويبات.

```dart
Scaffold(
  body: pages[index],
  bottomNavigationBar: SukoonGlassNavBar(
    currentIndex: index,
    onTap: (i) => setState(() => index = i),
    items: const [
      GlassTab(icon: Icons.home_rounded, label: 'الرئيسية'),
      GlassTab(icon: Icons.explore_rounded, label: 'اكتشف'),
      GlassTab(icon: Icons.person_rounded, label: 'حسابي'),
    ],
  ),
)
```

### `SukoonGlassIconButton`
```dart
SukoonGlassIconButton(
  icon: Icons.favorite_rounded,
  onPressed: () {},
)
```

### `SukoonGlassCard`
```dart
SukoonGlassCard(
  onTap: () {},
  child: ListTile(
    leading: const SukoonAvatar(name: 'سارة'),
    title: const Text('بطاقة زجاجية'),
    subtitle: const Text('اضغط لفتح التفاصيل'),
  ),
)
```

### `SukoonGlassButton`
```dart
SukoonGlassButton(
  onPressed: () {},
  child: const Text('إلغاء'),
)
```

---

## جزيرة سكون واللمسات الآيفونية

### `SukoonIsland`
كبسولة عائمة حية للتنبيهات والأنشطة الحية (مكالمة، موسيقى، مؤقّت، تنزيل…).
الدليل الكامل في [ISLAND.md](ISLAND.md).

```dart
SukoonIsland.success(context, title: 'تم الحفظ');
final music = SukoonIsland.music(
  context, title: 'ليلة هادئة', artist: 'فرقة سكون',
  isPlaying: true, onPlayPause: () {}, onNext: () {},
);
```

### `SukoonGroupedList`
قائمة إعدادات مجمّعة بحواف داخلية (inset grouped) على طراز آيفون، بزوايا
بتلة وفواصل هادئة.

```dart
SukoonGroupedList(
  header: 'عام',
  children: [
    SukoonSettingsTile(
      icon: Icons.wifi_rounded,
      title: 'الواي فاي',
      trailing: Text('المنزل'),
      onTap: () {},
    ),
    SukoonToggleTile(
      title: 'الوضع الصامت',
      value: silent,
      onChanged: (v) => setState(() => silent = v),
    ),
  ],
)
```

### `SukoonLargeTitleAppBar`
شريط عنوان كبير ينهار بسلاسة عند التمرير إلى عنوان مدمج.

```dart
CustomScrollView(
  physics: const SukoonScrollPhysics(),
  slivers: [
    const SukoonLargeTitleAppBar(title: 'الإعدادات'),
    SliverList.list(children: [/* ... */]),
  ],
)
```

### `SukoonContextMenu`
قائمة سياقية عند الضغط المطوّل، مع معاينة للعنصر وإجراءات.

```dart
SukoonContextMenu(
  actions: [
    SukoonContextAction(icon: Icons.reply_rounded, label: 'رد', onPressed: () {}),
    SukoonContextAction(icon: Icons.delete_rounded, label: 'حذف', destructive: true, onPressed: () {}),
  ],
  child: MessageBubble(text: 'أهلًا!'),
)
```

### `SukoonActionSheet`
ورقة إجراءات سفلية على طراز آيفون.

```dart
SukoonActionSheet.show(
  context,
  title: 'صورة الملف الشخصي',
  actions: [
    SukoonSheetAction(label: 'التقاط صورة', onPressed: () {}),
    SukoonSheetAction(label: 'اختيار من المعرض', onPressed: () {}),
    SukoonSheetAction(label: 'حذف الصورة', destructive: true, onPressed: () {}),
  ],
);
```

### `SukoonShareSheet`
ورقة مشاركة بجهات اتصال وخيارات سريعة.

```dart
SukoonShareSheet.show(
  context,
  title: 'مشاركة المقال',
  onShare: (target) {},
);
```

### `SukoonAlert`
تنبيه مركزي على طراز آيفون بأزرار مكدّسة أو جنبًا إلى جنب.

```dart
final confirmed = await SukoonAlert.show(
  context,
  title: 'حذف المحادثة؟',
  message: 'لن تتمكن من التراجع عن هذا الإجراء.',
  confirmLabel: 'حذف',
  destructive: true,
);
```

### `SukoonSearchField` (مع زر إلغاء)
حقل بحث بزوايا بتلة وزر «إلغاء» يظهر عند التركيز على طراز آيفون.

```dart
SukoonSearchField(
  hintText: 'ابحث عن محادثة…',
  onChanged: (query) => setState(() => this.query = query),
  onCancel: () => setState(() => query = ''),
)
```

### `SukoonScrollPhysics`
فيزياء تمرير بارتداد مطاطي (rubber-band) عند الحواف.

```dart
ListView(
  physics: const SukoonScrollPhysics(),
  children: [/* ... */],
)
```

---

## الهوية والحركة

### `SukoonPetalBorder`
حدّ بزوايا البتلة `28/28/28/10` لأي سطح أو زر.

```dart
Container(
  decoration: ShapeDecoration(
    color: context.colors.surfaceContainer,
    shape: const SukoonPetalBorder(),
  ),
  child: /* ... */,
)
```

### `SukoonSeedDot`
نقطة البذرة الذهبية — مؤشر حالة أو زخرفة هوية، تنبض اختياريًا.

```dart
const SukoonSeedDot(size: 10, pulsing: true)
```

### `SukoonPressable`
غلاف ضغط بـ«طين» حيّ: انكماش نحو البذرة + اهتزاز لمسي، وانجذاب مغناطيسي
اختياري.

```dart
SukoonPressable(
  magnetic: true,
  onPressed: () {},
  child: MyCard(),
)
```

### `SukoonBloomIn`
دخول بتفتّح البذرة، مع تأخير اختياري للتدرج.

```dart
SukoonBloomIn(
  delay: const Duration(milliseconds: 80),
  child: SukoonGlassCard(child: /* ... */),
)
```

### `SukoonSeedLoader`
مؤشر تحميل على شكل بذرة تنبض وتتفتّح.

```dart
const Center(child: SukoonSeedLoader(size: 48))
```

---

## الإدخال

### `SukoonOtpInput`
إدخال رمز تحقق بخانات بتلة، تنقّل تلقائي، ودعم لصق الرمز كاملًا.

```dart
SukoonOtpInput(
  length: 6,
  onCompleted: (code) => verify(code),
)
```

### `SukoonRatingStars`
```dart
SukoonRatingStars(
  value: rating,
  onChanged: (v) => setState(() => rating = v),
)
```

### `SukoonStepper`
خطوات أفقية/رأسية بمؤشر بذرة للخطوة الحالية.

```dart
SukoonStepper(
  currentStep: step,
  steps: const ['البيانات', 'العنوان', 'الدفع', 'التأكيد'],
  onStepTapped: (i) => setState(() => step = i),
)
```

### `SukoonSegmentedControl`
```dart
SukoonSegmentedControl<String>(
  segments: const {'day': 'يوم', 'week': 'أسبوع', 'month': 'شهر'},
  value: range,
  onChanged: (v) => setState(() => range = v),
)
```

### `SukoonChipGroup`
```dart
SukoonChipGroup(
  options: const ['الكل', 'المفضلة', 'الأخيرة', 'المؤرشفة'],
  selected: filter,
  onSelected: (v) => setState(() => filter = v),
)
```

---

## العرض والمحتوى

### `SukoonTimeline`
```dart
SukoonTimeline(
  items: const [
    SukoonTimelineItem(title: 'تم استلام الطلب', subtitle: '٩:٤١ ص', done: true),
    SukoonTimelineItem(title: 'قيد التحضير', subtitle: '١٠:٠٥ ص', done: true),
    SukoonTimelineItem(title: 'في الطريق إليك', done: false),
  ],
)
```

### `SukoonSkeleton` / `SukoonSkeletonList`
هياكل تحميل بلمعة هادئة بدل فراغ أبيض.

```dart
const SukoonSkeletonList(itemCount: 5)
SukoonSkeleton(width: 180, height: 20)
```

### `SukoonEmptyState`
```dart
SukoonEmptyState(
  title: 'لا توجد نتائج',
  message: 'جرّب كلمة بحث مختلفة أو امسح عوامل التصفية.',
  actionLabel: 'مسح التصفية',
  onAction: () {},
)
```

### `SukoonAccordion`
```dart
SukoonAccordion(
  items: const [
    SukoonAccordionItem(title: 'كيف أبدّل الثيم؟', body: 'من الإعدادات ← المظهر.'),
    SukoonAccordionItem(title: 'هل يعمل دون إنترنت؟', body: 'نعم، كل شيء محلي.'),
  ],
)
```

### `SukoonAvatar` / `SukoonAvatarStack`
صورة أو أحرف أولى بألوان هوية، مع مؤشر حضور اختياري.

```dart
const SukoonAvatar(name: 'سارة محمد', online: true)
SukoonAvatarStack(names: const ['سارة', 'أحمد', 'ليلى', 'عمر'], maxVisible: 3)
```

### `SukoonCarousel` + `SukoonPageDots`
```dart
Column(
  children: [
    SukoonCarousel(
      itemCount: banners.length,
      onPageChanged: (i) => setState(() => page = i),
      itemBuilder: (context, i) => BannerCard(banners[i]),
    ),
    SukoonPageDots(count: banners.length, currentIndex: page),
  ],
)
```

### `SukoonWeekCalendarStrip`
شريط أيام أسبوع قابل للاختيار.

```dart
SukoonWeekCalendarStrip(
  selectedDate: selected,
  onDateSelected: (date) => setState(() => selected = date),
)
```


---

## البيانات والإحصاءات

### `SukoonProgressRing`
حلقة تقدم ببذرة عند الطرف.

```dart
SukoonProgressRing(value: 0.72, size: 96, label: '٧٢٪')
```

### `SukoonSparkline`
رسم خطي مصغّر للاتجاهات.

```dart
SukoonSparkline(values: const [3, 5, 4, 8, 7, 11, 10], height: 40)
```

### `SukoonStatCard`
```dart
SukoonStatCard(
  title: 'إجمالي المبيعات',
  value: '٤٨٬٢٠٠ ج.م',
  delta: '+١٢٪',
  sparkline: const [3, 5, 4, 8, 7, 11],
)
```

### `SukoonAnimatedCounter`
راجع [EFFECTS_AND_SOUND.md](EFFECTS_AND_SOUND.md).

```dart
SukoonAnimatedCounter(value: 12840, suffix: ' نقطة')
```

---

## التنقّل والتخطيط

### `SukoonAdaptiveScaffold`
هيكل تكيّفي: شريط زجاجي سفلي على الهاتف (`< 600`)، وسكة تنقّل على التابلت
والديسكتوب.

```dart
SukoonAdaptiveScaffold(
  currentIndex: index,
  onDestinationSelected: (i) => setState(() => index = i),
  destinations: const [
    SukoonDestination(icon: Icons.home_rounded, label: 'الرئيسية'),
    SukoonDestination(icon: Icons.explore_rounded, label: 'اكتشف'),
    SukoonDestination(icon: Icons.settings_rounded, label: 'الإعدادات'),
  ],
  body: pages[index],
)
```

### `SukoonSpeedDialFab`
زر عائم يتفتّح إلى إجراءات فرعية.

```dart
Scaffold(
  floatingActionButton: SukoonSpeedDialFab(
    actions: [
      SukoonSpeedDialAction(icon: Icons.edit_rounded, label: 'منشور', onPressed: () {}),
      SukoonSpeedDialAction(icon: Icons.photo_rounded, label: 'صورة', onPressed: () {}),
      SukoonSpeedDialAction(icon: Icons.mic_rounded, label: 'صوت', onPressed: () {}),
    ],
  ),
)
```

---

## الإعدادات

![الإعدادات](assets/07-settings.png)

### `SukoonSectionHeader`
```dart
const SukoonSectionHeader(title: 'المظهر', subtitle: 'الثيم والوضع الليلي')
```

### `SukoonSettingsTile`
```dart
SukoonSettingsTile(
  icon: Icons.palette_rounded,
  title: 'الثيم',
  subtitle: 'سكون — أخضر جوهري',
  onTap: () {},
)
```

### `SukoonToggleTile`
```dart
SukoonToggleTile(
  title: 'الإشعارات',
  subtitle: 'تنبيهات فورية عند وصول جديد',
  value: notifications,
  onChanged: (v) => setState(() => notifications = v),
)
```

### `SukoonSliderTile`
```dart
SukoonSliderTile(
  title: 'مستوى الصوت',
  value: volume,
  onChanged: (v) => setState(() => volume = v),
)
```

### `SukoonPresetPicker` / `SukoonColorSwatches`
راجع [THEMING.md](THEMING.md).

```dart
SukoonPresetPicker(
  value: preset,
  onChanged: (p) => setState(() => preset = p),
)
```

---

## الطبقات العائمة والمساعدات

### `SukoonToast.show`
رسالة عابرة هادئة أسفل الشاشة (أو الجزيرة للتنبيهات الأهم).

```dart
SukoonToast.show(context, message: 'تم النسخ إلى الحافظة');
SukoonToast.show(
  context,
  message: 'حُذف العنصر',
  actionLabel: 'تراجع',
  onAction: () => undo(),
);
```

### `SukoonDialogs.confirm`
```dart
final ok = await SukoonDialogs.confirm(
  context,
  title: 'تسجيل الخروج؟',
  message: 'ستحتاج إلى تسجيل الدخول مجددًا.',
  confirmLabel: 'خروج',
);
if (ok == true) signOut();
```

### `SukoonSheets.show`
ورقة سفلية بزوايا بتلة ومقبض سحب.

```dart
SukoonSheets.show(
  context,
  builder: (context) => Padding(
    padding: const EdgeInsets.all(SukoonSpacing.lg),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [/* محتوى الورقة */],
    ),
  ),
);
```

---

## التأثيرات وLottie والصوت

`SukoonConfetti`، `SukoonGradientMesh`، `SukoonShimmer`،
`SukoonPullRefresh`، `SukoonSwipeAction`، `SukoonMarquee`، وويدجت Lottie
(`SukoonLottie`، `SukoonSuccessAnimation`، `SukoonEmptyAnimation`،
`SukoonLoadingAnimation`، `SukoonHeartBurst`، `SukoonOnboardingAnimation`)
و`SukoonSounds` — كلها موثقة بأمثلة في
[EFFECTS_AND_SOUND.md](EFFECTS_AND_SOUND.md).

## ويدجت Material 3

كل ويدجت Material 3 متاحة من الاستيراد نفسه وترتدي هوية سكون تلقائيًا:
الأزرار، `Switch`، `Slider`، `Checkbox`، `Radio`، `TextField`، `Card`،
`Chip`، `AppBar`، `NavigationBar`، `NavigationRail`، الحوارات، الأوراق
السفلية، منتقيا التاريخ والوقت، وغيرها — بنفس واجهاتها الأصلية دون كسر.
إن كنت قادمًا من تطبيق Material قائم، راجع
[MIGRATION_FROM_MATERIAL.md](MIGRATION_FROM_MATERIAL.md).
