# حزمة الارتقاء — Elevation Pack (v6)

تجارب بمستوى الهواتف الرائدة، منفذة أصلًا بهوية سكون. كل عنصر
يقرأ ألوانه من `Theme.colorScheme`، يدعم RTL والعربية، يحترم
تقليل الحركة، وله تسميات وصول عربية.

## ويدجت الشاشة الرئيسية

```dart
SukoonWidgetStack(height: 186, children: [
  SukoonMusicWidget(size: SukoonWidgetSize.medium),
  SukoonWeatherWidget(size: SukoonWidgetSize.medium),
])
SukoonWidgetGrid(children: [
  SukoonWeatherWidget(), SukoonActivityWidget(),
  SukoonBatteryWidget(), SukoonClockWidget(),
]) // اضغط مطولًا: وضع تحرير مهتز + شارات حذف
```

الجاهز: طقس، تقويم، بطارية (حلقة شحن + أجهزة)، نشاط (حلقات)،
موسيقى (تشغيل/إيقاف)، صور، تذكيرات قابلة للإكمال، ساعة تناظرية.

## الانتظار والقفل ومركز التحكم

```dart
SukoonStandBy(mode: SukoonStandByMode.clock, nightTint: true)
SukoonLockScreen(liveActivities: [SukoonIslandClock(compact: true)])
SukoonControlCenter(onWifiChanged: (v) {}, onBrightnessChanged: (v) {})
```

## الدفع والمحفظة والكاميرا

```dart
SukoonPaySheet(amount: 84.50, onSuccess: () {})
SukoonPassStack(passes: [
  SukoonWalletPass(kind: SukoonPassKind.boarding, title: 'رحلة الرياض'),
])
SukoonCameraKit(onCapture: () {}, onModeChanged: (m) {})
```

## الصوت

```dart
SukoonLyricsView(lines: lines, activeIndex: 2, onLineTap: (i) {})
SukoonPodcastPlayer()
SukoonVoiceMemoRecorder(onStop: (d) {})
```

## رادار/بوصلة/ميزان واختصارات

```dart
SukoonRadarKit()
SukoonCompassKit()   // اسحب للتدوير
SukoonLevelKit()     // اسحب للميل
SukoonShortcutsBuilder(onRunComplete: () {})
```

## لوحات وحزم حياة

`SukoonScreenTimeDashboard`، `SukoonBatteryHealthDashboard`،
`SukoonFocusModesPicker`، `SukoonAppLibrary` (بحث + فئات)،
`SukoonMemoriesCarousel`، `SukoonNotesKit`، `SukoonRemindersKit`،
`SukoonMailKit` (سحب أرشفة/حذف)، `SukoonFilesKit`،
`SukoonTranslateKit`، `SukoonDialerKit`، `SukoonContactsKit`،
`SukoonMapsSheetKit`.

## الجزيرة ٣

```dart
SukoonIslandV3.showCastPicker(context);
SukoonIslandV3.showHotspot(context, connectedDevices: 3);
SukoonIslandV3.showShareReceive(context,
  from: 'سارة', item: '٣ صور', onAccept: () {}, onDecline: () {});
SukoonIslandV3.showWorkoutRings(context,
  move: 0.78, exercise: 0.55, stand: 0.9);
```

## الخامات والأيقونات

```dart
SukoonMaterialCard(material: SukoonMaterial.frosted, child: ...)
SukoonIcon(SukoonIconName.wallet, filled: true)
SukoonApp(preset: SukoonPreset.aurora, home: ...)
```
