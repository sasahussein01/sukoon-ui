# Sukoon UI v7 — API Reference (Sukoon layer)

> **Generated from source** (`lib/src/sukoon/**`) and script-verified: every
> name below is a real public declaration. This file covers only the
> **Sukoon-specific** API. The full Material 3 widget set (Scaffold,
> FilledButton, Slider, Switch, TextField, NavigationBar, …) is also
> exported from the same import with Sukoon theming — see
> [AI_AGENT_GUIDE.md](../AI_AGENT_GUIDE.md) §4 and
> [COOKBOOK.md](COOKBOOK.md) for usage.
>
> Import: `import 'package:sukoon_ui/sukoon_ui.dart';` (only import needed).
>
> Column notes: **Required** = constructor parameters you must pass.
> **All params** = every named parameter of the primary constructor
> (`super.key` omitted). For `abstract final class` helpers, the useful
> **static** members are listed instead. Enum values are listed in full.



## `lib/src/sukoon/adaptive/sukoon_adaptive.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonCircadianPhase` |  enum | Time-of-day phase used by SukoonCircadian. | — | `dawn`, `morning`, `noon`, `golden`, `evening`, `night` |
| `SukoonCircadian` |  class | Circadian color shifting: a ColorScheme that breathes with the day. The shift is deliberately gentle: surfaces and brand colors are lerped a few percent toward a warm amber (dawn… | — | `clock`, `strength` · named ctors: `SukoonCircadian.at` |
| `SukoonCircadianScheme` |  extension | Convenience: `scheme.circadian()` shifts for the current time. | — | `circadian` |
| `SukoonCircadianTheme` |  class | Applies SukoonCircadian to the ambient theme and rebuilds as the day moves, so an app left open drifts from morning to golden hour on its own. The ambient ThemeData keeps… | — | `child`, `builder`, `enabled`, `interval`, `strength`, `clock` |
| `SukoonEffectBudget` |  enum | How much visual effect the device can currently afford. | — | `full`, `reduced`, `minimal` |
| `SukoonBatteryAwareness` |  class | Battery-aware effect budgeting. Reads the charge level through the platform channel `sukoon_ui/battery` (method `getLevel`, returning an int percent). The host app implements that… | — | `overrideLevel`, `channel` · methods: `setOverride`, `notifyListeners`, `budgetForLevel`, `refresh` |
| `SukoonAdaptiveController` |  class | Bundles every adaptive switch into one listenable controller. Widgets read it through SukoonAdaptiveScope.of; effect widgets consume effectIntensity (battery-driven today, the… | — | `battery`, `circadianEnabled`, `oneHandMode`, `precisionTouchEnabled` · methods: `circadianEnabled`, `notifyListeners`, `oneHandMode`, `precisionTouchEnabled`, `batteryOverride`, `refreshBattery` |
| `SukoonAdaptiveScope` |  class | Publishes a SukoonAdaptiveController to the subtree and rebuilds dependents when any adaptive switch changes. | `child` | `controller`, `child` |
| `SukoonOneHandMode` |  class | One-hand reach mode: slides content down into thumb range. When enabled, child is pushed down by shift with a calm animated padding, and a small drag handle appears at the top —… | `child` | `child`, `enabled`, `onChanged`, `shift`, `showHandle`, `duration` |
| `SukoonTouchScale` |  class | The current precision-touch target scale (1.0 … 1.25) for the subtree. Read it with SukoonTouchScale.of and multiply minimum touch sizes / padding by it — SukoonAdaptiveButton and… | `scale`, `child` | `scale`, `child` |
| `SukoonPrecisionTouch` |  class | Frustration-aware touch targets. Honest, simple signal: three or more rapid taps landing in the same small area usually means "I keep missing this" — so targets in the subtree… | `child` | `child`, `enabled`, `initialScale`, `maxScale`, `tapsToGrow`, `clusterRadius`, `clusterWindow`, `decayAfter`, `onScaleChanged` |
| `SukoonPrecisionTouchState` |  class | State of SukoonPrecisionTouch; reachable via a GlobalKey to reset the grown targets. | — | — |
| `SukoonAdaptiveButton` |  class | A FilledButton whose minimum size and padding grow with SukoonTouchScale — the drop-in way to honor precision touch. | `label`, `onPressed` | `label`, `onPressed`, `icon` |
| `SukoonTouchPadding` |  class | Padding that grows with SukoonTouchScale — wrap small custom targets so their comfortable area expands under frustration. | `child` | `child`, `base` |
| `SukoonQuickAction` |  class | One quick action that SukoonLearnedQuickActions can render and SukoonQuickActionsLearner can rank. | `id`, `label` | `id`, `label`, `icon` |
| `SukoonQuickActionsLearner` |  class | Learns which quick actions *this* user reaches for, so the row can reorder itself around their habits. Score is frequency × recency: every recorded use contributes `0.5 ^ (age /… | — | `clock`, `halfLife` · methods: `record`, `notifyListeners`, `countOf`, `lastUsed`, `score`, `sortedActions`, `reset`, `toJson` |
| `SukoonLearnedQuickActions` |  class | A row of quick-action chips in learned order. Tapping a chip records the use in learner (which reorders the row live, calmly) and reports through onSelected. Cold start — nothing… | `actions`, `learner` | `actions`, `learner`, `onSelected`, `maxVisible` |
| `SukoonAutoContent` |  enum | What the screen is mostly showing, for SukoonAutoTheme.pick. | — | `general`, `wallet`, `media`, `focus` |
| `SukoonAutoTheme` | abstract final class | Picks a SukoonPreset (and ThemeMode) from the moment, the battery, and what is on screen — the "auto" position of the theme switch. Pure and deterministic: the clock is injected,… | — | `pick`, `modeFor` |

## `lib/src/sukoon/app/sukoon_app.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonApp` |  class | The one-liner Sukoon app shell. Wraps MaterialApp with Sukoon light/dark themes, the chosen color preset, Arabic-first localization and RTL support: Everything is overridable:… | `home` | `home`, `title`, `preset`, `seedColor`, `themeMode`, `locale`, `supportedLocales`, `theme`, `darkTheme`, `debugShowCheckedModeBanner`, `builder`, `routes`, `navigatorKey`, `island` |
| `SukoonContext` |  extension | Convenience accessors so screens stay short and readable: | — | `theme`, `colors`, `sukoon`, `textTheme`, `isDark`, `screenSize`, `isPhone`, `isTablet`, `isDesktop`, `reduceMotion`, `isRtl` |
| `SukoonDestination` |  class | One destination for SukoonAdaptiveScaffold. | `icon`, `label` | `icon`, `label`, `selectedIcon` |
| `SukoonAdaptiveScaffold` |  class | Adaptive app scaffold: floating glass bottom navigation on phones, a navigation rail on tablets and desktop — same code, every size. | `destinations`, `selectedIndex`, `onDestinationSelected`, `body` | `destinations`, `selectedIndex`, `onDestinationSelected`, `body`, `floatingActionButton`, `useGlassNav` |
| `SukoonBloomRoute` |  class | Seed Bloom page transition: the new page grows from its seed corner while fading through — Sukoon's signature navigation motion. | — | `page`, `settings` |

## `lib/src/sukoon/app/sukoon_ios_pack.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonLargeTitleAppBar` |  class | Large-title collapsing app bar (sliver). Use inside a CustomScrollView: | `title` | `title`, `actions`, `leading`, `expandedHeight` |
| `SukoonMenuAction` |  class | One action in a SukoonContextMenu / SukoonActionSheet. | `icon`, `label`, `onTap` | `icon`, `label`, `onTap`, `destructive` |
| `SukoonContextMenu` |  class | Long-press context menu with a blooming preview card (iOS feel). | `child`, `actions` | `child`, `actions`, `preview` |
| `SukoonActionSheet` | abstract final class | iOS-style action sheet (bottom, grouped actions + cancel). | — | `show` |
| `SukoonShareSheet` | abstract final class | Share sheet with a row of share targets. | — | `show` |
| `SukoonAlert` | abstract final class | iOS-style centered alert with stacked/divided actions. | — | `show` |
| `SukoonSearchWithCancel` |  class | Search field with an animated cancel button (iOS pattern). | — | `hint`, `cancelLabel`, `onChanged`, `onCancel` |
| `SukoonSafeArea` | abstract final class | Safe-area / notch helpers. | — | `top`, `bottom`, `hasNotch`, `pagePadding` |

## `lib/src/sukoon/charts/sukoon_charts.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonValueFormatter` |  typedef | Formats a chart value for tooltips, labels, and semantics. | — | String Function(double value) |
| `SukoonChartPoint` |  class | One point of a SukoonLineChart. | `value` | `value`, `label` |
| `SukoonBarData` |  class | One bar of a SukoonBarChart. | `value` | `value`, `label`, `color` |
| `SukoonDonutSegment` |  class | One segment of a SukoonDonutChart. | `value` | `value`, `label`, `color` |
| `SukoonRingData` |  class | One ring of SukoonActivityRings (health-style progress rings). | `value` | `value`, `label`, `color`, `icon` |
| `SukoonLineChart` |  class | An animated line chart with a smooth petal curve, gradient area fill, and a touch/drag tooltip crowned by the golden seed dot. Dragging (or tapping) scrubs through the points; the… | `points` | `points`, `height`, `color`, `seedColor`, `showGrid`, `showArea`, `showDots`, `smooth`, `minValue`, `maxValue`, `formatter`, `onPointSelected`, `keepSelection`, `semanticLabel` |
| `SukoonBarChart` |  class | An animated bar chart with petal-top bars: generous rounded crowns and one small seed corner at the base, blooming upward in a gentle stagger. Tapping a bar highlights it (golden… | `bars` | `bars`, `height`, `color`, `seedColor`, `showGrid`, `showLabels`, `showValues`, `maxValue`, `formatter`, `onBarSelected`, `semanticLabel` |
| `SukoonDonutChart` |  class | An animated donut chart with rounded segment caps, a calm center label, and tap-to-select segments. Tapping a segment selects it: it thickens, the others soften, and the center… | `segments` | `segments`, `size`, `strokeWidth`, `centerLabel`, `centerValue`, `formatter`, `onSegmentSelected`, `semanticLabel` |
| `SukoonActivityRings` |  class | Health-style concentric progress rings — the classic triple ring for move / exercise / stand, in Sukoon colors with rounded caps and a soft track. Any number of rings works; three… | `rings` | `rings`, `size`, `strokeWidth`, `ringGap`, `center`, `centerLabel`, `semanticLabel` |
| `SukoonGauge` |  class | A semicircular gauge with a gradient value arc (primary blooming into the golden seed), a calm needle, and the value resting under the hub. Value changes animate smoothly; under… | `value` | `value`, `min`, `max`, `size`, `strokeWidth`, `color`, `seedColor`, `label`, `unit`, `showNeedle`, `showMinMax`, `formatter`, `semanticLabel` |
| `SukoonSparkline` |  class | A tiny inline trend line with gradient area fill and a golden seed dot at its end — upgraded with an animated draw-in and an optional gentle pulse on the seed dot (pulse, silenced… | `data` | `data`, `height`, `color`, `seedColor`, `showArea`, `showEndDot`, `pulse`, `semanticLabel` |
| `SukoonAnimatedCounter` |  class | A number that counts calmly to its value — Seed Bloom travel easing, thousands grouping, prefix/suffix, and decimals. Changing value animates from the currently displayed number… | `value` | `value`, `style`, `prefix`, `suffix`, `decimals`, `groupThousands`, `duration`, `formatter`, `textAlign` |

Top-level functions: `sukoonFormatValue()`.

## `lib/src/sukoon/feedback/sukoon_effects.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonConfetti` | abstract final class | Seed-particle confetti burst — Sukoon's celebration effect. Particles are golden seeds and petal shards in preset colors. Honors reduced-motion (no burst). | — | `burst` |
| `SukoonGradientMesh` |  class | Animated gradient-mesh background in preset colors — calm, luminous, slowly breathing. Honors reduced-motion (static mesh). | `child` | `child`, `intensity` |
| `SukoonShimmer` |  class | Shimmer sweep over any child (e.g. a hero card or button). | `child` | `child` |
| `SukoonPullRefresh` |  class | Pull-to-refresh with the sprouting-seed indicator. | `onRefresh`, `child` | `onRefresh`, `child` |
| `SukoonSwipeAction` |  class | Swipe-to-act row (archive / delete style) with petal action panels. | `child` | `child`, `onSwipeStart`, `onSwipeEnd`, `startIcon`, `endIcon`, `dismissKey` |
| `SukoonMarquee` |  class | Tasteful marquee ticker for announcements. | `text` | `text`, `style`, `speed` |
| `SukoonScrollPhysics` |  class | Rubber-band overscroll physics (iPhone-grade scroll feel) for lists. | — | `parent` |

## `lib/src/sukoon/feedback/sukoon_feedback.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonSkeleton` |  class | Shimmering skeleton placeholder with a soft seed-light sweep. Honors reduced-motion (static block). | — | `width`, `height`, `radius` |
| `SukoonSkeletonList` |  class | A ready-made skeleton list (avatar + two lines) for loading screens. | — | `count` |
| `SukoonEmptyState` |  class | Calm empty state: seed motif, title, message and optional action. Pair with `SukoonEmptyAnimation` (Lottie) for the illustrated variant. | `title` | `title`, `message`, `icon`, `actionLabel`, `onAction`, `illustration` |
| `SukoonProgressRing` |  class | Circular progress ring with a golden seed head and center label. | `value` | `value`, `size`, `strokeWidth`, `center` |
| `SukoonToast` | abstract final class | Toast helpers — one call, Sukoon-styled floating snackbar. | — | `show`, `success`, `error` |
| `SukoonDialogs` | abstract final class | Dialog helpers with Seed Bloom entrance. | — | `confirm`, `info` |
| `SukoonSheets` | abstract final class | Bottom-sheet helper with Sukoon shape, drag handle and safe padding. | — | `actions` |
| `SukoonAnimatedCounter` ⚠️ hidden from public export (name clash; use the other one) |  class | Animated number counter with tabular-feel easing. | `value` | `value`, `style`, `suffix`, `decimals`, `duration` |

## `lib/src/sukoon/feedback/sukoon_haptics.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonHapticBeat` |  class | One haptic beat: which HapticFeedback flavour fires, and how long to wait *before* it (relative to the previous beat). | — | `kind`, `delayBefore` |
| `SukoonHapticKind` |  enum | The flavours a SukoonHapticBeat can take, mapped onto HapticFeedback by the default executor. | — | `selection`, `light`, `medium`, `heavy`, `vibrate` |
| `SukoonHapticPattern` |  enum | Named haptic rhythms. Each pattern is a short sequence of beats — calm and legible, never a long buzz. | — | `success`, `warning`, `error`, `heartbeat`, `seedBloom`, `islandPop`, `tick` |
| `SukoonHapticExecutor` |  typedef | Executes one haptic beat. Injectable so tests (and hosts with their own haptic engine) can observe or replace the platform calls. | — | Future<void> Function(SukoonHapticKind kind) |
| `SukoonHaptics` | abstract final class | Plays haptic patterns. | — | `enabled`, `executorOverride`, `play`, `success`, `warning`, `error`, `heartbeat`, `seedBloom`, `islandPop`, `tick` |
| `SukoonSoundPackV2` |  enum | Sound Pack v2: five more original synthesized WAVs, bundled under `assets/sounds/` and played over the same channel as SukoonSound. | — | `islandPop`, `shutter`, `coin`, `levelUp`, `heartbeat` |
| `SukoonSoundCue` |  class | One scheduled sound in a SukoonSoundComposer chain. | — | `sound`, `delayBefore` |
| `SukoonSoundComposer` | abstract final class | Plays SukoonSoundPackV2 sounds and chains them into little sequences, respecting SukoonSounds.instance `enabled` / `volume` so the whole library shares one sound switch. | — | `levelUpSequence`, `islandSequence`, `play`, `chain` |

## `lib/src/sukoon/feedback/sukoon_notify.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonNotifyPriority` |  enum | How loudly a notification may interrupt. Higher priority breaks through quiet hours (see SukoonQuietHours.allowPriority) and jumps the Island queue. | — | `low`, `normal`, `high`, `critical` |
| `SukoonNotifyChannel` |  enum | Where SukoonNotify.show delivers a notification. | — | `island`, `banner`, `toast`, `silent` |
| `SukoonNotifyGrouping` |  enum | How SukoonNotificationCenter groups its rows. | — | `day`, `category`, `none` |
| `SukoonNotificationAction` |  class | One tappable action on a SukoonNotification (e.g. «رد», «أرشفة»). | `label` | `label`, `icon`, `onPressed`, `destructive` |
| `SukoonNotification` |  class | A single notification: the one model behind the Island, the banner, the toast and the notification center. | `id`, `title` | `id`, `title`, `body`, `icon`, `category`, `appName`, `time`, `read`, `actions`, `progress`, `imageColor`, `priority`, `onTap` |
| `SukoonQuietHours` |  class | Quiet hours / focus window: inside it, only notifications at or above allowPriority may interrupt; the rest are stored silently. Overnight windows wrap midnight (`start: 23:00,… | `start`, `end` | `start`, `end`, `allowPriority`, `enabled` |
| `SukoonNotifyCenter` |  class | The notification store: a ChangeNotifier holding every notification, newest first, with read state, removal (undo-friendly) and grouping for SukoonNotificationCenter. | — | `initial` · methods: `byId`, `indexOf`, `add`, `notifyListeners`, `addAll`, `insert`, `markRead`, `markUnread`, `markAllRead`, `remove`, `clear`, `groupedByCategory`, `groupedByDay`, `grouped` |
| `SukoonNotify` | abstract final class | Unified delivery: store in the center, respect quiet hours, then route to Island / banner / toast / silence. | — | `show`, `banner`, `dismissBanner` |
| `SukoonNotifyBanner` |  class | The floating top banner: petal card, auto-dismiss after duration, swipe up (or the close button) to dismiss, tap to act. | `notification` | `notification`, `duration`, `onTap`, `onDismissed` |
| `SukoonNotificationCenter` |  class | The notification center: grouped rich rows, working swipe-to-dismiss (start side = أرشفة, end side = حذف, both RTL-aware with undo), mark-all-read, clear-all, and a calm empty… | `controller` | `controller`, `grouping`, `title`, `showHeader`, `emptyTitle`, `emptyMessage`, `onTapNotification`, `padding` |

Top-level functions: `sukoonNotifyShouldDeliver()`, `sukoonRelativeTimeArabic()`.

## `lib/src/sukoon/forms/sukoon_forms.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonFieldType` |  enum | Kind of input a SukoonFormField renders. | — | `text`, `email`, `phone`, `password`, `otp`, `dropdown`, `chips`, `slider`, `toggle`, `date` |
| `SukoonFormField` |  class | One field in a SukoonFormSchema — pure data, JSON-round-trippable. | `id`, `label` | `id`, `label`, `type`, `required`, `hint`, `options`, `min`, `max`, `step`, `initialValue`, `validator` |
| `SukoonFormSchema` |  class | A whole form as data: ordered fields plus optional title. | `fields` | `fields`, `title`, `id` |
| `SukoonFormValidators` | abstract final class | Built-in Arabic validation. Pure and unit-testable; the form widget is a thin shell over validate. | — | `isEmpty`, `validate` |
| `SukoonSchemaForm` |  class | Renders a SukoonFormSchema as a multi-step, petal-styled form. Navigation validates the current step in Arabic before advancing; values are preserved across steps; the final step… | `schema`, `onSubmit` | `schema`, `onSubmit`, `onSuccess`, `showIslandSuccess`, `successMessage`, `fieldsPerStep`, `initialValues`, `submitLabel`, `nextLabel`, `backLabel` |

## `lib/src/sukoon/foundation/sukoon_guard.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonStack` |  class | عمود بمسافات مضبوطة من توكنز سكون — بديل آمن عن تكرار `SizedBox` يدويًا بين كل عنصرين (وهو أول ما يفسد إيقاع الشاشة عند المبتدئين). المسافة تُزرع **بين** العناصر فقط، فلا حاجة… | `children` | `children`, `gap`, `crossAxisAlignment`, `mainAxisAlignment`, `mainAxisSize` |
| `SukoonSection` |  class | قسم جاهز الإيقاع: نقطة بذرة ذهبية + عنوان (+ وصف اختياري) + زر إجراء اختياري في الطرف، ثم المحتوى بمسافة ثابتة تحت العنوان. لماذا؟ لأن كل شاشات الشركات الكبيرة مبنية من «أقسام»… | `title`, `child` | `title`, `child`, `subtitle`, `action`, `actionLabel`, `onAction`, `spacing` |
| `SukoonPage` |  class | غلاف صفحة «ضد الأخطاء» — بلا `Scaffold`: هوامش جانبية ثابتة 20، عرض محتوى أقصى 640 في المنتصف (فلا تتمدد الشاشة بشكل قبيح على التابلت/الديسكتوب)، منطقة آمنة SafeArea، وخلفية من… | `children` | `children`, `scrollable`, `gap`, `maxContentWidth`, `backgroundColor`, `topPadding`, `bottomPadding`, `safeArea`, `controller`, `physics` |
| `SukoonGuard` |  class | حارس التصميم: شارة عائمة صغيرة أسفل بداية الشاشة (bottom-start) تظهر **في وضع التطوير فقط** عندما يخالف الثيم قواعد سكون: - تباين `onSurface` على `surface` أقل من 4.5:1 (نص صعب… | `child` | `child`, `enabled` |

## `lib/src/sukoon/foundation/sukoon_icons.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonIconName` |  enum | Names of the original Sukoon seed icon set. Every glyph is drawn from simple geometric paths on a 24-unit grid with round caps and joins, and most carry the signature seed dot — a… | — | `home`, `music`, `wallet`, `heart`, `focus`, `island`, `palette`, `charts`, `chat`, `bag`, `gear`, `camera`, `mic`, `compass`, `radar`, `clock`, `calendar`, `battery`, `sun`, `moon`, `star`, `shield`, `bell`, `search`, `plus`, `check`, `arrow`, `play`, `pause`, `phone`, `mail`, `note`, `folder`, `mapPin`, `flashlight`, `wifi`, `bluetooth`, `airplane`, `lock`, `face`, `qr`, `timer` |
| `SukoonIcon` |  class | An original Sukoon seed icon. color defaults to the ambient IconTheme color, then the scheme's `onSurface`. The seed dot uses seedColor, defaulting to the scheme's tertiary; pass… | — | `name`, `size`, `color`, `seedColor`, `filled`, `strokeWidth`, `semanticLabel` |
| `SukoonIcons` | abstract final class | Convenience constructors for every SukoonIconName. | — | `icon`, `home`, `music`, `wallet`, `heart`, `focus`, `island`, `palette`, `charts`, `chat`, `bag`, `gear`, `camera`, `mic`, `compass`, `radar`, `clock`, `calendar`, `battery`, `sun`, `moon`, `star`, `shield`, `bell` … (+19) |

## `lib/src/sukoon/foundation/sukoon_materials.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonMaterial` |  enum | The four Sukoon surface materials. One coordinated family: every material shares the petal corner, the specular rim and the tinted shadow, so mixing them on one screen still reads… | — | `matte`, `frosted`, `pearl`, `glossy` |
| `SukoonGradients` | abstract final class | Signature Sukoon gradients. Each factory derives its stops from the active ColorScheme (blended with a fixed harmonious hue), so the same gradient stays coordinated across all… | — | `mesh`, `dawn`, `oceanDepth`, `goldHour`, `aurora`, `midnight`, `forMaterial` |
| `SukoonShadows` | abstract final class | Tinted, layered shadows — Sukoon surfaces cast light in their own hue instead of flat grey, which is what makes cards feel luminous. | — | `tinted`, `soft`, `lifted` |
| `SukoonSpecularBorder` |  class | Paints the Sukoon specular rim: a hairline gradient stroke that is bright where light catches the top edge and fades around the sides, with a faint warm bounce along the bottom.… | `radius`, `highlight` | `radius`, `highlight`, `strength`, `strokeWidth`, `textDirection` |
| `SukoonMaterialCard` |  class | A premium Sukoon surface in one of the four materials. Frosted applies a real backdrop blur, glossy switches the default text/icon color to `onPrimary`, and every material… | `child` | `child`, `material`, `padding`, `onTap`, `radius`, `margin`, `tint`, `elevation`, `semanticLabel` |
| `SukoonIconContainerVariant` |  enum | How a SukoonIconContainer fills its petal tile. | — | `gradient`, `solid`, `soft` |
| `SukoonIconContainer` |  class | The signature Sukoon icon tile: a petal-shaped container that gives any icon (SukoonIcon, Material icon, glyph) a coordinated home and sets its color automatically. | `child` | `child`, `variant`, `size`, `radius`, `color` |
| `SukoonTypeScale` | abstract final class | Sukoon typography tuning: tight display tracking, calm body rhythm and tabular figures wherever numbers must align (timers, prices, balances). Tracking helpers are meant for Latin… | — | `displayTracking`, `headlineTracking`, `titleTracking`, `labelTracking`, `display`, `headline`, `title`, `label`, `numeric`, `apply` |
| `SukoonTextStyleX` |  extension | Sukoon text-style conveniences. | — | `tabular`, `displayTracked` |

## `lib/src/sukoon/foundation/sukoon_presets.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonPreset` |  enum | Built-in Sukoon color presets. Switch the whole app identity in one line — every preset ships a complete, harmonious light + dark scheme: | — | `sukoon`, `ocean`, `sunset`, `violet`, `rose`, `mono`, `aurora`, `pearl`, `midnight`, `onyxOlive` |
| `SukoonPresetScheme` | abstract final class | Scheme construction for presets and SukoonTheme.fromSeed-style dynamic color. Generated schemes keep Sukoon's calm surfaces: warm tinted backgrounds, luminous cards, and the… | — | `flagshipLight`, `flagshipDark`, `onyxLight`, `onyxDark`, `fromSeed` |

## `lib/src/sukoon/inputs/sukoon_inputs.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonOtpInput` |  class | One-time-code input with petal cells, auto-advance and paste support. | — | `length`, `onChanged`, `onCompleted`, `autofocus` |
| `SukoonRatingStars` |  class | Star rating with golden-seed stars and a bloom pop on selection. | `value` | `value`, `onChanged`, `count`, `size` |
| `SukoonStepper` |  class | Quantity stepper with petal buttons. | `value`, `onChanged` | `value`, `onChanged`, `min`, `max`, `step` |
| `SukoonSearchField` |  class | Calm pill search field with a clear button. | — | `hint`, `onChanged`, `onSubmitted`, `controller` |
| `SukoonSegmentedControl` |  class | Polished segmented control (daily / weekly / monthly style choices). | `segments`, `selected`, `onChanged` | `segments`, `selected`, `onChanged` |
| `SukoonChipGroup` |  class | A wrap of selectable chips (single or multi select). | `labels`, `selected`, `onChanged` | `labels`, `selected`, `onChanged`, `multiSelect` |
| `SukoonColorSwatches` |  class | Color swatch picker — pair with `SukoonTheme.fromSeed`. | `colors`, `selected`, `onChanged` | `colors`, `selected`, `onChanged`, `size` |
| `SukoonPresetPicker` |  class | Live theme-preset picker: six identities, one tap each. | `selected`, `onChanged` | `selected`, `onChanged`, `arabic` |
| `SukoonWeekCalendarStrip` |  class | Horizontal week strip date picker with a seed-dot today marker. | `selected`, `onChanged` | `selected`, `onChanged`, `days`, `startFrom`, `weekdayLabels` |

## `lib/src/sukoon/inputs/sukoon_inputs_v4.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonCalendarMode` |  enum | Selection mode for SukoonMonthCalendar. | — | `single`, `range` |
| `SukoonMonthCalendar` |  class | Full month calendar in the Sukoon identity: petal selected day, golden seed dot on today, range band between two picked days, and a directional slide when paging months. Arabic… | — | `mode`, `initialMonth`, `selectedDate`, `rangeStart`, `rangeEnd`, `onDateSelected`, `onRangeSelected`, `arabicNames`, `arabicNumerals`, `firstDayOfWeek`, `minDate`, `maxDate` |
| `SukoonTimeDialMode` |  enum | Which hand the SukoonTimeDial is setting. | — | `hour`, `minute` |
| `SukoonTimeDial` |  class | Circular time picker: drag (or tap) around the dial to set the hour, it blooms into minute mode on release; toggle ص/م with the pill under the dial. The hand ends in a golden seed… | — | `initialTime`, `onChanged`, `minuteStep`, `size` |
| `SukoonRangeSlider` |  class | Sculpted dual-thumb range slider: a thick stone track, a sage-to-gold gradient between the thumbs, golden seed thumbs with value pills floating above them. RTL-aware (minimum sits… | `start`, `end` | `start`, `end`, `min`, `max`, `divisions`, `minGap`, `onChanged`, `onChangeEnd`, `labelFormatter`, `showLabels`, `semanticLabel` |
| `SukoonBeforeAfter` |  class | Before/after comparison: drag the golden divider to reveal the after child under the before child. Children are arbitrary widgets (images, cards, gradients) — nothing is fetched.… | `before`, `after` | `before`, `after`, `initialFraction`, `aspectRatio`, `beforeLabel`, `afterLabel`, `onChanged`, `radius` |
| `SukoonPaletteFromSeeds` |  class | Generates a harmonious palette from seed colors: for each seed a tonal scale (same hue, stepped lightness/saturation) plus an optional harmony row (analogous + complementary). Tap… | `seeds` | `seeds`, `steps`, `showHarmony`, `onCopy` |
| `SukoonGalleryViewer` |  class | Fullscreen gallery: swipe between children (images or any widgets), pinch or double-tap to zoom via InteractiveViewer, seed-dot page indicator, counter, optional captions and a… | `children` | `children`, `initialIndex`, `captions`, `onPageChanged`, `onClose` |

Top-level functions: `showSukoonDateSheet()`, `showSukoonDateRangeSheet()`, `showSukoonTimeSheet()`, `showSukoonGallery()`.

## `lib/src/sukoon/inputs/sukoon_slide_confirm.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonSlideToConfirmStyle` |  enum | Track material for SukoonSlideToConfirm. | — | `matte`, `glass` |
| `SukoonSlideToConfirmController` |  class | Controls a SukoonSlideToConfirm from outside: reset it back to the start (e.g. after the confirmed action finishes or fails), or complete it programmatically. | — | — · methods: `reset`, `complete` |
| `SukoonSlideToConfirm` |  class | Slide-to-confirm in the Sukoon material: petal track, golden seed waiting at the far end, a thumb that follows the finger pixel for pixel. Releasing below threshold (and without a… | `onConfirmed` | `onConfirmed`, `label`, `confirmedLabel`, `controller`, `height`, `thumbSize`, `style`, `enabled`, `threshold`, `icon`, `haptics`, `semanticLabel`, `onProgressChanged` |

## `lib/src/sukoon/island/sukoon_island.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonIslandPriority` |  enum | Priority of an island notification. Higher priority interrupts lower. | — | `low`, `normal`, `high`, `critical` |
| `SukoonIslandContent` |  class | Content shown inside SukoonIsland. | `compact` | `compact`, `expanded`, `minimal`, `expandedWidth`, `expandedHeight`, `duration`, `priority`, `persistent`, `onTap`, `id` |
| `SukoonLiveActivity` |  class | Handle for a live activity: update its content or dismiss it. | — | — |
| `SukoonIsland` | abstract final class | Sukoon Island API — floating morphing notifications and live activities at the top of the screen. Setup (once): wrap your app with SukoonIslandHost, or simply use… | — | `show`, `liveActivity`, `dismiss`, `expand`, `collapse`, `minimize`, `success`, `error`, `message`, `incomingCall`, `music`, `timer`, `charging`, `download`, `navigation`, `recording`, `unlock`, `share`, `silentMode` |
| `SukoonIslandHost` |  class | Host that renders the island above your app. Wrap your home (or use `SukoonApp(island: true)` which does it for you). | `child` | `child` |

## `lib/src/sukoon/island/sukoon_island_v2.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonSplitActivity` |  class | One side of a SukoonSplitIsland: an icon, a short label and an optional progress ring around the icon. | `icon`, `label` | `icon`, `label`, `progress`, `color`, `onTap`, `semanticLabel` |
| `SukoonSplitIsland` |  class | Two simultaneous live activities side by side in one stone-glass pill — for example a timer on the start side and music on the end side. Sides are *start/end* (reading direction),… | `start`, `end` | `start`, `end`, `onDismiss`, `width`, `height` |
| `SukoonSplitIslandHandle` |  class | Handle for a split island shown with SukoonIslandV2.showSplit: update either side in place, or dismiss it. | — | — |
| `SukoonIslandV2` | abstract final class | Island v2 entry points that need their own presentation layer. (Presets live in SukoonIslandPresetsV2 and reuse the v1 host.) | — | `showSplit` |
| `SukoonIslandPresetsV2` | abstract final class | Second wave of island presets. Each `xxxContent` builder returns a plain SukoonIslandContent for the existing SukoonIsland host; each `showXxx` is a one-call convenience on top of… | — | `faceUnlockContent`, `showFaceUnlock`, `shareProgressContent`, `showShareProgress`, `focusModeContent`, `showFocusMode`, `lowBatteryContent`, `showLowBattery`, `recordingWaveformContent`, `showRecordingWaveform` |
| `SukoonLiveActivityCard` |  class | Lock-screen style live-activity card: dark frosted glass, petal corners, icon tile, title/subtitle, an animated progress bar and a trailing value. Standalone — drop it in a list,… | `icon`, `title` | `icon`, `title`, `subtitle`, `progress`, `trailingText`, `trailing`, `accentColor`, `onTap`, `semanticLabel` |

## `lib/src/sukoon/island/sukoon_island_v3.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonIslandWidgetItem` |  class | One mini control in a SukoonIslandWidgetRow. | `icon`, `label` | `icon`, `label`, `onTap`, `active`, `badge` |
| `SukoonIslandWidgetRow` |  class | A row of mini widget controls — flashlight, camera, timer, notes — sized for the island's expanded card or a lock-screen widget stack. | `items` | `items`, `dark` |
| `SukoonIslandClock` |  class | Standby clock for the island / lock screen: big calm numerals, an Arabic weekday + date line, a golden seed dot and an optional battery chip. Updates itself every minute. | — | `initialTime`, `batteryPercent`, `showBackground`, `compact` |
| `SukoonCastDevice` |  class | One cast target in the cast-picker preset. | `id`, `name`, `icon` | `id`, `name`, `icon`, `detail` |
| `SukoonIslandV3` | abstract final class | Third wave of island presets. Each `xxxContent` builder returns a plain SukoonIslandContent for the existing SukoonIsland host; each `showXxx` is a one-call convenience on top of… | — | `defaultCastDevices`, `castPickerContent`, `showCastPicker`, `hotspotContent`, `showHotspot`, `vpnContent`, `showVpn`, `shareReceiveContent`, `showShareReceive`, `carNowPlayingContent`, `showCarNowPlaying`, `workoutRingsContent`, `showWorkoutRings`, `widgetRowContent`, `showWidgetRow` |

## `lib/src/sukoon/kits/sukoon_ai_chat.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonAIStyle` |  enum | AI surface style: airy calm light or warm charcoal dark. | — | `calmLight`, `warmDark` |
| `SukoonAIMode` |  enum | Composer modes. | — | `chat`, `search`, `deepThink`, `voice` |
| `SukoonAIModel` |  class | One selectable model in the picker. | `name`, `badge`, `description` | `name`, `badge`, `description` |
| `SukoonAIMessage` |  class | One chat message. | `text`, `isUser` | `text`, `isUser`, `code`, `codeLanguage` |
| `SukoonMarkdownText` |  class | Simple markdown-ish renderer: `#` headings, `-` lists, `**bold**`, and inline `code` chips. Enough for calm assistant prose. | `text` | `text`, `style`, `codeColor`, `codeBackground` |
| `SukoonCodeBlock` |  class | Code block card with language label + copy. | `code` | `code`, `language`, `dark` |
| `SukoonThinkingIndicator` |  class | Thinking indicator: pulsing seed + "يفكر...". | — | `dark` |
| `SukoonAIComposer` |  class | AI composer pill: attach, text field, voice/send morph, mode chips. | — | `style`, `modelName`, `onSend`, `onModelTap`, `onAttach`, `initialMode` |
| `SukoonModelPickerSheet` |  class | Model picker bottom sheet with badges + effort selector. | — | `style`, `selected`, `onSelected` |
| `SukoonAIHistoryDrawer` |  class | Chat history panel: search, grouped chats, account footer. | — | `style`, `userName`, `onChatTap` |
| `SukoonAISettingsScreen` |  class | AI settings screen: calm grouped inset lists. | — | `style`, `userName` |
| `SukoonAIChatScreen` |  class | Flagship AI chat screen: greeting hero or streaming thread, composer, model picker, history + settings entry points. Simulated replies by default; onSend receives user text so a… | — | `userName`, `style`, `initialMessages`, `credits`, `onSend`, `simulatedReply` |
| `SukoonAIChatApp` |  class | One-liner AI chat app — gorgeous by default, zero design decisions. | — | `userName`, `dark` |
| `SukoonWalletApp` |  class | One-liner wallet app in the Onyx Olive flagship preset. | — | `dark` |
| `SukoonTemplateGallery` |  class | Template gallery: pick a template, get an instant gorgeous screen. Built for beginners — every template is production-styled. | — | `onPick` |

Top-level constants: `sukoonAIModels`.

## `lib/src/sukoon/kits/sukoon_kits_flow.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonOnboardingPage` |  class | One page of SukoonOnboardingKit. | `title`, `body` | `title`, `body`, `icon`, `lottieAsset`, `lottiePackage`, `accentColor` |
| `SukoonOnboardingKit` |  class | Swipeable onboarding flow with seed-dot page indicator, skip and a next / get-started call to action. | `pages` | `pages`, `onFinished`, `onSkip`, `onPageChanged`, `initialPage`, `showSkip`, `skipLabel`, `nextLabel`, `getStartedLabel` |
| `SukoonPlan` |  class | One purchasable plan in SukoonPaywallKit (monthly, yearly, lifetime…). | `id`, `title`, `priceLabel` | `id`, `title`, `priceLabel`, `periodLabel`, `subtitle`, `badge`, `isRecommended` |
| `SukoonPaywallKit` |  class | Subscription paywall: feature checklist, selectable plan cards with a golden «الأفضل» badge, subscribe CTA and restore / terms links. Selection is uncontrolled by default; pass… | `plans` | `plans`, `features`, `title`, `subtitle`, `initialPlanId`, `selectedPlanId`, `onPlanSelected`, `onSubscribe`, `onRestore`, `onTerms`, `onPrivacy`, `ctaLabel`, `restoreLabel`, `termsLabel`, `privacyLabel`, `bestBadgeLabel`, `footnote` |
| `SukoonPinLockKit` |  class | PIN entry screen: seed dots that bloom as digits land, petal keypad, shake-and-clear on error and a biometric slot. Increment shakeSignal (or change errorMessage to a new non-null… | — | `length`, `onCompleted`, `onChanged`, `title`, `subtitle`, `errorMessage`, `shakeSignal`, `biometricButton`, `onBiometric`, `biometricLabel`, `deleteLabel` |
| `SukoonStory` |  class | One story in SukoonStoryViewer. | `authorName` | `authorName`, `avatarImage`, `timeLabel`, `caption`, `icon`, `gradientColors`, `duration` |
| `SukoonStoryContentBuilder` |  typedef | Builds custom content for one story in SukoonStoryViewer. | — | Widget Function( BuildContext context, int index, SukoonStory story, ) |
| `SukoonStoryViewer` |  class | Full-screen story viewer: animated progress segments, tap zones (reading-start = previous, reading-end = next, so RTL flips naturally), press-and-hold to pause, avatar header and… | `stories` | `stories`, `contentBuilder`, `initialIndex`, `autoPlay`, `onStoryChanged`, `onFinished`, `onClose`, `closeLabel`, `previousLabel`, `nextLabel` |

## `lib/src/sukoon/kits/sukoon_kits_life.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonBalanceCard` |  class | Gradient balance card with a hide/show eye toggle and a frosted masked-card-number chip. | `balanceLabel` | `balanceLabel`, `label`, `holderName`, `maskedCardNumber`, `initiallyHidden`, `onVisibilityChanged`, `onTap`, `gradientColors`, `showLabel`, `hideLabel`, `hiddenLabel` |
| `SukoonTransactionTile` |  class | One bank transaction row: petal icon medallion, title, date and a signed amount (income in sage-teal, expense calm ink / error tint). | `title`, `amountLabel` | `title`, `amountLabel`, `subtitle`, `icon`, `isIncome`, `onTap` |
| `SukoonTransferRecipient` |  class | A person money can be sent to in SukoonTransferSheet. | `id`, `name` | `id`, `name`, `avatarImage`, `subtitle` |
| `SukoonTransferSheet` |  class | Quick-transfer sheet content: recipient picker, amount field with quick-amount chips, optional note and a transfer CTA. Present it with showSukoonTransferSheet or embed it… | — | `recipients`, `onTransfer`, `title`, `amountHint`, `currencyLabel`, `quickAmounts`, `showNote`, `noteHint`, `ctaLabel`, `recipientsLabel` |
| `SukoonDeviceTile` |  class | Smart-device tile: glassy gradient when on, quiet stone when off, with icon, room, live value and a seed toggle pill. | `name`, `icon`, `isOn` | `name`, `icon`, `isOn`, `valueLabel`, `roomLabel`, `onChanged`, `onLabel`, `offLabel` |
| `SukoonThermostatDial` |  class | Circular thermostat dial: drag around the petal arc (or tap a point on it) to set the temperature; ticks, golden thumb and a big center readout. Exposed to accessibility as a… | `value`, `onChanged` | `value`, `onChanged`, `min`, `max`, `unitLabel`, `label`, `modeLabel`, `size`, `decimals` |
| `SukoonWeatherHeader` |  class | Gradient weather hero: city, huge temperature, condition and a frosted icon medallion. | `temperatureLabel`, `conditionLabel` | `temperatureLabel`, `conditionLabel`, `cityLabel`, `highLowLabel`, `icon`, `gradientColors`, `onTap` |
| `SukoonHourForecast` ⚠️ hidden from public export (name clash; use the other one) |  class | One hour in SukoonHourlyStrip. | `timeLabel`, `temperatureLabel` | `timeLabel`, `temperatureLabel`, `icon`, `precipitationLabel` |
| `SukoonHourlyStrip` |  class | Horizontally scrolling hourly forecast strip with petal hour cards. | `hours` | `hours`, `selectedIndex`, `onHourSelected`, `height` |
| `SukoonTempCurve` |  class | Smooth temperature curve with golden seed dots, value labels and a soft gradient fill — a calm Catmull-Rom spline, never jagged. | `temperatures` | `temperatures`, `labels`, `unitLabel`, `height`, `lineColor`, `semanticsLabel` |

Top-level functions: `showSukoonTransferSheet()`.

## `lib/src/sukoon/kits/sukoon_kits_social.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonMessageStatus` |  enum | Delivery state of an outgoing SukoonChatBubble (read ticks). | — | `sent`, `delivered`, `read` |
| `SukoonChatBubble` |  class | One chat message bubble with a petal tail, timestamp and read ticks. Outgoing (isMe) bubbles hug the reading-end edge in primary; incoming bubbles hug the reading-start edge on a… | `text` | `text`, `isMe`, `timeLabel`, `status`, `senderName`, `reaction`, `onTap`, `onLongPress` |
| `SukoonReactionBar` |  class | Floating glass emoji reaction bar with a Seed Bloom pop on tap. Typically shown above a long-pressed SukoonChatBubble. | — | `reactions`, `selectedReaction`, `onReactionSelected`, `onAddReaction`, `addLabel` |
| `SukoonVoiceNote` |  class | Voice-message bubble: petal play button, seed waveform bars and duration. Playback state is owned by the caller. | `duration` | `duration`, `progress`, `isPlaying`, `isMe`, `onPlayPause`, `waveform`, `timeLabel`, `playLabel`, `pauseLabel` |
| `SukoonTypingIndicator` |  class | "Typing…" indicator: three seed dots bouncing in a petal bubble. Static dots under reduced-motion. | — | `label`, `showLabel` |
| `SukoonChatComposer` |  class | Message composer: petal input field whose mic button blooms into a send button as soon as text is typed. | — | `controller`, `focusNode`, `hintText`, `onSend`, `onMicTap`, `onAttachTap`, `onChanged`, `enabled`, `sendLabel`, `micLabel`, `attachLabel` |
| `SukoonProductCard` |  class | Product card: petal image area (photo or calm gradient + icon), golden rating, price with optional strikethrough, add-to-cart button. | `title`, `priceLabel` | `title`, `priceLabel`, `oldPriceLabel`, `rating`, `ratingCount`, `image`, `icon`, `badgeLabel`, `onTap`, `onAdd`, `addLabel` |
| `SukoonQuantityStepper` |  class | Compact quantity stepper for cart rows and product pages, with a Seed Bloom number swap. | `value`, `onChanged` | `value`, `onChanged`, `min`, `max`, `decreaseLabel`, `increaseLabel` |
| `SukoonCheckoutSummary` |  class | Price breakdown card: subtotal, delivery, optional discount and a bold total, on a stone petal surface. | `totalValue` | `totalValue`, `subtotalValue`, `deliveryValue`, `discountValue`, `subtotalLabel`, `deliveryLabel`, `discountLabel`, `totalLabel`, `note` |
| `SukoonCartItem` |  class | One line in SukoonCartSheet. | `id`, `title`, `priceLabel` | `id`, `title`, `priceLabel`, `quantity`, `subtitle`, `image`, `icon` |
| `SukoonCartSheet` |  class | Cart sheet content: item rows with quantity steppers, checkout summary and a checkout CTA. Present it with showSukoonCartSheet or drop it into any sheet / page. | `items`, `totalValue` | `items`, `totalValue`, `subtotalValue`, `deliveryValue`, `discountValue`, `onQuantityChanged`, `onRemove`, `onCheckout`, `title`, `emptyLabel`, `checkoutLabel`, `removeLabel` |

Top-level functions: `showSukoonCartSheet()`.

## `lib/src/sukoon/kits/sukoon_kits_v5.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonXpBar` |  class | Animated XP progress bar with a level label and a golden seed dot riding the fill edge. | `level`, `xp`, `xpForNextLevel` | `level`, `xp`, `xpForNextLevel`, `levelLabel`, `xpLabel`, `height` |
| `SukoonLevelRing` |  class | Circular level ring: progress arc around the level number, with the golden seed dot at the arc tip. | `level`, `fraction` | `level`, `fraction`, `size`, `strokeWidth`, `levelLabel` |
| `SukoonStreakFlame` |  class | Streak flame: a gently pulsing flame with the day count. Goes quiet (muted, no pulse) at zero or under reduced motion. | `count` | `count`, `label`, `onTap` |
| `SukoonAchievement` |  class | One achievement/badge. Locked badges render muted with a lock. | `id`, `title` | `id`, `title`, `description`, `icon`, `unlocked`, `progress` |
| `SukoonBadgeChip` |  class | Pill chip for a single badge (unlocked = gold seed, locked = muted). | `achievement` | `achievement`, `onTap` |
| `SukoonAchievementsSheet` |  class | Achievements list (unlocked first, then locked with progress), as a plain widget or via SukoonAchievementsSheet.show as a bottom sheet. | `achievements` | `achievements`, `title`, `lockedLabel`, `onTap` |
| `SukoonHabit` |  class | One habit: a name, an icon, and the set of completed days (date-only DateTimes). Immutable — toggling returns a copy. | `id`, `title` | `id`, `title`, `icon`, `doneDays`, `color` |
| `SukoonHabitTracker` |  class | Weekly habit tracker: one petal row per habit with seven day dots (tap to toggle), plus the computed streak flame. The widget is controlled: it renders habits and reports taps via… | `habits`, `onToggle` | `habits`, `onToggle`, `weekStart`, `dayLabels`, `today` |
| `SukoonPomodoroPhase` |  enum | Pomodoro phase. | — | `focus`, `shortBreak`, `longBreak` |
| `SukoonPomodoroController` |  class | Pure, testable Pomodoro logic. Time only moves when you call advance with an elapsed Duration — the widget feeds it from a timer, tests feed it directly. No clocks, no timers in… | — | `focusDuration`, `shortBreakDuration`, `longBreakDuration`, `cyclesBeforeLongBreak`, `onPhaseComplete` · methods: `start`, `notifyListeners`, `pause`, `toggle`, `reset`, `skip`, `advance` |
| `SukoonFocusTimer` |  class | Focus timer: ring countdown, phase label, cycle dots and start/pause/reset controls. Owns a SukoonPomodoroController unless you pass one (then you own its disposal).… | — | `controller`, `focusDuration`, `shortBreakDuration`, `longBreakDuration`, `onPhaseComplete`, `onLiveActivity`, `focusLabel`, `shortBreakLabel`, `longBreakLabel`, `startLabel`, `pauseLabel`, `resetLabel`, `size` |
| `SukoonKanbanCard` |  class | One kanban card. | `id`, `title` | `id`, `title`, `subtitle`, `tagLabel`, `tagColor` |
| `SukoonKanbanColumn` |  class | One kanban column with its cards. | `id`, `title` | `id`, `title`, `cards`, `accent` |
| `SukoonKanbanBoard` |  class | Kanban board: horizontally scrolling petal columns; cards drag between columns (long-press or immediate drag via dragDelay). Controlled widget — on drop it calls onMove with the… | `columns`, `onMove` | `columns`, `onMove`, `onCardTap`, `columnWidth`, `height`, `emptyLabel` |
| `SukoonTableColumn` |  class | One column of a SukoonSortableTable. | `label` | `label`, `numeric`, `flex`, `sortable` |
| `SukoonSortableTable` |  class | Sortable data table in the Sukoon material: sticky petal header, zebra rows, tap a header to sort ascending, tap again for descending. Cell values are strings; numeric columns… | `columns`, `rows` | `columns`, `rows`, `onRowTap`, `initialSortColumn`, `initialAscending`, `maxHeight`, `ascendingLabel`, `descendingLabel` |
| `SukoonStroke` |  class | One drawn stroke: points plus the brush that made them. | `points`, `color`, `width` | `points`, `color`, `width` |
| `SukoonSignatureController` |  class | Controller for SukoonSignaturePad: read strokes / points, clear, undo, export with toJson. | — | — · methods: `addStroke`, `notifyListeners`, `replaceLast`, `undo`, `clear`, `toJson` |
| `SukoonSignaturePad` |  class | Signature pad: smooth ink on a petal card with a baseline, clear and undo buttons, and point/JSON export via SukoonSignatureController. | — | `controller`, `height`, `inkColor`, `strokeWidth`, `hintLabel`, `clearLabel`, `undoLabel`, `onChanged` |
| `SukoonDrawingCanvas` |  class | Mini drawing canvas: seed-color palette, three brush sizes, clear/undo. Shares the signature stroke engine. | — | `height`, `palette`, `onChanged`, `clearLabel`, `undoLabel` |
| `SukoonWaveformPlayer` |  class | Voice-note style waveform player UI: amplitude bars, play/pause, tap-to-scrub, elapsed/total labels. Playback is yours — drive progress/isPlaying from your audio engine and listen… | `amplitudes`, `duration` | `amplitudes`, `duration`, `progress`, `isPlaying`, `onPlayPause`, `onSeek`, `playLabel`, `pauseLabel`, `height` |
| `SukoonSyncStatus` |  enum | Sync state for SukoonOfflineBanner and sukoonShowSyncIsland. | — | `synced`, `syncing`, `offline`, `failed` |
| `SukoonOfflineBanner` |  class | Animated offline/sync banner: slides + fades in when status is not SukoonSyncStatus.synced, shows the queued-change count and a retry button while offline/failed. | `status` | `status`, `queuedCount`, `onRetry`, `offlineLabel`, `syncingLabel`, `failedLabel`, `queuedLabel`, `retryLabel` |

Top-level functions: `sukoonFormatClock()`.

## `lib/src/sukoon/kits/sukoon_kits_v6a.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonWidgetSize` |  enum | Home-screen widget footprint. | — | `small`, `medium`, `large` |
| `(unnamed) on SukoonWidgetSize` |  extension | — | — | — |
| `on` |  extension | — | — | `height` |
| `SukoonHomeWidget` |  class | The Sukoon home-widget shell: petal corners, optional gradient wash with a seed-glow orb, title row, and press feedback. Width comes from the parent (a grid cell, a row, a stack);… | `child` | `child`, `size`, `title`, `icon`, `gradientColors`, `backgroundColor`, `foregroundColor`, `onTap`, `semanticLabel`, `padding` |
| `SukoonHourForecast` |  class | One hour in SukoonWeatherWidget's forecast strip. | `hourLabel`, `temp` | `hourLabel`, `temp`, `icon` |
| `SukoonWeatherWidget` |  class | Weather home widget: big temperature, condition, high/low, and an hourly strip on medium/large. | — | `size`, `city`, `temp`, `condition`, `high`, `low`, `icon`, `hourly`, `onTap` |
| `SukoonCalendarEvent` |  class | One event row in SukoonCalendarWidget. | `time`, `title` | `time`, `title`, `color` |
| `SukoonCalendarWidget` |  class | Calendar home widget: weekday, big day number, upcoming events. | — | `size`, `date`, `events`, `onTap` |
| `SukoonBatteryDevice` |  class | One device row in SukoonBatteryWidget. | `name`, `percent` | `name`, `percent`, `icon` |
| `SukoonBatteryWidget` |  class | Battery home widget: a charge ring for the phone plus device rows. | — | `size`, `percent`, `charging`, `devices`, `onTap` |
| `SukoonActivityWidget` |  class | Activity home widget: the three Sukoon rings with Arabic labels. | — | `size`, `move`, `exercise`, `stand`, `moveText`, `exerciseText`, `standText`, `onTap` |
| `SukoonMusicWidget` |  class | Music home widget: artwork, track, progress and transport controls. | — | `size`, `title`, `artist`, `progress`, `initiallyPlaying`, `onPlayPause`, `onNext`, `onPrevious`, `onTap` |
| `SukoonPhotosWidget` |  class | Photos home widget: a mosaic of gradient memory tiles with a caption. | — | `size`, `caption`, `subtitle`, `tileGradients`, `onTap` |
| `SukoonReminderItem` |  class | One reminder row in SukoonRemindersWidget. | `title` | `title`, `done`, `due` |
| `SukoonRemindersWidget` |  class | Reminders home widget with tappable completion circles. | — | `size`, `items`, `onToggle`, `onTap` |
| `SukoonAnalogClockPainter` |  class | Analog clock face painter — petal ticks, seed second hand. | `time`, `faceColor`, `handColor`, `accentColor` | `time`, `faceColor`, `handColor`, `accentColor`, `showSeconds` |
| `SukoonClockWidget` |  class | Clock home widget: analog face + city + digital time. | — | `size`, `time`, `city`, `onTap` |
| `SukoonWidgetStack` |  class | A swipeable stack of home widgets (vertical by default) with dots — flick through weather, calendar, music in one cell. | `children` | `children`, `axis`, `height`, `initialPage`, `onPageChanged` |
| `SukoonWidgetGrid` |  class | Home-screen grid with a jiggle edit mode: long-press any cell (or flip editMode) and the widgets wobble with minus badges, exactly the affordance people already know.… | `children` | `children`, `crossAxisCount`, `spacing`, `childAspectRatio`, `editMode`, `onEditModeChanged`, `onRemove` |
| `SukoonStandByMode` |  enum | What SukoonStandBy shows while the phone rests sideways. | — | `clock`, `calendar`, `photos` |
| `SukoonStandBy` |  class | Full-screen standby surface: huge calm time, Arabic date, and an optional deep-red night tint that spares dark-adapted eyes. | — | `mode`, `time`, `nightTint`, `height`, `photoGradients`, `caption` |
| `SukoonVerticalSlider` |  class | Tall pill slider (brightness / volume style): drag or tap anywhere, fill rises from the bottom, icon rides inside. | `value`, `onChanged`, `icon`, `label` | `value`, `onChanged`, `icon`, `label`, `height`, `width`, `activeColor` |
| `SukoonControlCenter` |  class | Sukoon control center: one blurred panel of connectivity toggles, tall brightness/volume sliders and quick-action tiles. Long-press a tile to expand its detail strip. All state is… | — | `initialWifi`, `initialBluetooth`, `initialAirplane`, `initialCellular`, `initialBrightness`, `initialVolume`, `initialFocus`, `initialFlashlight`, `onWifiChanged`, `onBluetoothChanged`, `onAirplaneChanged`, `onCellularChanged`, `onBrightnessChanged`, `onVolumeChanged`, `onFocusChanged`, `onFlashlightChanged`, `onCameraTap`, `onQrTap`, `onRecordTap` |
| `SukoonNotificationItem` |  class | One notification in SukoonNotificationStack. | `app`, `title`, `body` | `app`, `title`, `body`, `timeLabel`, `icon`, `color` |
| `SukoonNotificationStack` |  class | Grouped notification stack: collapsed it peeks like a deck of glass cards with a count; tap to bloom open into the full list. | `items` | `items`, `initiallyExpanded`, `onItemTap` |
| `SukoonLockScreen` |  class | Sukoon lock screen: wallpaper wash, giant time, Arabic date, a widget row, live-activity cards, the notification stack, and the two round shortcut buttons resting at the bottom… | — | `time`, `height`, `wallpaperColors`, `widgets`, `liveActivities`, `notifications`, `onFlashlight`, `onCamera`, `onNotificationTap` |
| `SukoonPayState` |  enum | Lifecycle of SukoonPaySheet. | — | `idle`, `verifying`, `success` |
| `SukoonFaceMarkPainter` |  class | Face-mark painter: rounded-corner frame, two seed eyes, a calm smile. progress sweeps a scan line and then draws the smile in. | `progress`, `color` | `progress`, `color`, `done` |
| `SukoonPaySheet` |  class | Pay sheet: a fanned card stack, the amount, and a confirm button that runs a face-unlock style verification into a bloom check. | `amount` | `amount`, `currency`, `merchant`, `cardLabel`, `cardLast4`, `verifyDuration`, `onSuccess`, `onStateChanged` |
| `SukoonPassKind` |  enum | Kind of wallet pass. | — | `boarding`, `ticket`, `loyalty` |
| `SukoonPassField` |  class | One labelled field on a SukoonWalletPass (gate, seat, points…). | `label`, `value` | `label`, `value` |
| `SukoonBarcodePainter` |  class | Deterministic barcode painter: the same seed always draws the same bars, so a pass looks identical on every rebuild / device. | `seed`, `color` | `seed`, `color`, `barCount` |
| `SukoonWalletPass` |  class | Wallet pass: boarding pass / ticket / loyalty card with a perforated stub and a seeded barcode. | `title` | `kind`, `title`, `subtitle`, `holder`, `fields`, `seed`, `gradientColors`, `onTap` |
| `SukoonPassStack` |  class | A fanned stack of wallet passes — tap to bring the next pass to the front, with a position counter. | `passes` | `passes`, `onFrontChanged` |
| `SukoonCameraMode` |  enum | Capture modes in SukoonCameraKit. | — | `pano`, `portrait`, `photo`, `video` |
| `SukoonCameraKit` |  class | Sukoon camera kit: painted viewfinder with rule-of-thirds grid, tap-to-focus reticle, mode carousel, zoom dial and an animated shutter with capture flash. Simulated capture — wire… | — | `height`, `initialMode`, `onModeChanged`, `onCapture`, `onZoomChanged` |
| `SukoonLyricsView` |  class | Karaoke lyrics: the active line blooms in gradient type while its neighbours soften away (opacity + scale + a whisper of blur), and the list glides to keep the current line… | `lines`, `activeIndex` | `lines`, `activeIndex`, `height`, `autoScroll`, `onLineTap` |
| `SukoonPodcastPlayer` |  class | Podcast player: artwork, seekable progress, ±skip, speed chip. | — | `title`, `show`, `episode`, `duration`, `initialPosition`, `initiallyPlaying`, `onPlayPause`, `onSpeedChanged`, `onSeek` |
| `SukoonVoiceMemoRecorder` |  class | Voice-memo recorder: live simulated waveform, elapsed timer and a big record/stop button. Wire onStop to real audio in production. | — | `title`, `onStop`, `onRecordingChanged` |

## `lib/src/sukoon/kits/sukoon_kits_v6b.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonRadarDevice` |  class | One nearby device on SukoonRadarKit. | `name`, `icon`, `distanceMeters`, `angleDegrees` | `name`, `icon`, `distanceMeters`, `angleDegrees`, `detail` |
| `SukoonRadarKit` |  class | Nearby-device radar: a sweeping seed-gold beam over concentric distance rings, device pins that bloom as the beam passes, and a tappable device list underneath. Reduced-motion… | — | `devices`, `maxRangeMeters`, `title`, `subtitle`, `onDeviceSelected` |
| `SukoonCompassKit` |  class | Compass kit: drag sideways to rotate the heading; the dial turns under a fixed seed needle, with a degrees + Arabic cardinal readout. | — | `initialHeading`, `title`, `onHeadingChanged` |
| `SukoonLevelKit` |  class | Bubble level: drag to tilt; the golden bubble drifts inside the rings and the readout shows the tilt angle. Within 1.5° the kit declares the surface level (مستوٍ) and the bubble… | — | `title`, `onTiltChanged` |
| `SukoonShortcutKind` |  enum | What a SukoonShortcutBlock does. | — | `openApp`, `sendMessage`, `focusMode`, `playMedia`, `timer`, `smartHome`, `condition`, `wait` |
| `SukoonShortcutBlock` |  class | One step in a SukoonShortcutsBuilder automation. | `kind`, `label`, `icon` | `kind`, `label`, `icon`, `detail` |
| `SukoonShortcutsBuilder` |  class | Automation builder: a fixed trigger block on top, then action blocks you can add from the palette, remove, and drag to reorder. The run button walks the steps with a seed-gold… | — | `title`, `triggerLabel`, `triggerIcon`, `initialBlocks`, `palette`, `onChanged`, `onRunComplete` |
| `SukoonUsageCategory` |  class | One app category row in SukoonScreenTimeDashboard. | `name`, `icon`, `minutes` | `name`, `icon`, `minutes` |
| `SukoonScreenTimeDashboard` |  class | Screen-time dashboard: today's total, pickups and notifications, and animated usage bars per app category. | — | `categories`, `pickups`, `notifications`, `title`, `subtitle` |
| `SukoonBatteryHealthDashboard` |  class | Battery-health dashboard: maximum-capacity percentage with a ring, charge cycles, and a monthly capacity bar chart (reuses SukoonBarChart from the charts pack). | — | `healthPercent`, `cycles`, `monthlyCapacity`, `title`, `subtitle` |
| `SukoonFocusMode` |  class | One focus mode in SukoonFocusModesPicker. | `id`, `name`, `icon`, `allowedApps` | `id`, `name`, `icon`, `allowedApps`, `schedule` |
| `SukoonFocusModesPicker` |  class | Focus-modes picker: work / sleep / personal / driving cards, an on-off toggle for the selected mode, and allowed-app chips you can add or remove per mode. | — | `modes`, `title`, `onModeChanged` |
| `SukoonLibraryApp` |  class | One app in SukoonAppLibrary. | `name`, `icon` | `name`, `icon` |
| `SukoonAppCategory` |  class | One category folder in SukoonAppLibrary. | `name`, `apps` | `name`, `apps` |
| `SukoonAppLibrary` |  class | App library: category folders in a grid (tap one to unfold its apps) plus a search field that filters every app across folders. | — | `categories`, `title`, `searchHint`, `onAppSelected` |
| `SukoonMemory` |  class | One memory card in SukoonMemoriesCarousel. | `title`, `dateLabel`, `icon` | `title`, `dateLabel`, `icon`, `place` |
| `SukoonMemoriesCarousel` |  class | Memories carousel: swipeable gradient photo cards (no network images — layered Sukoon gradients with a seed sun) with title, date and page dots. | — | `memories`, `title`, `onMemorySelected` |
| `SukoonNote` |  class | One note in SukoonNotesKit. | `title`, `body`, `folder` | `title`, `body`, `folder`, `pinned`, `checklist`, `dateLabel` |
| `SukoonNotesKit` |  class | Notes kit: folder chips filter the list, pinned notes get their own section, and a checklist note toggles its items in place. | — | `notes`, `title`, `onNoteSelected` |
| `SukoonReminder` |  class | One reminder in SukoonRemindersKit. | `title` | `title`, `dueLabel`, `flagged`, `completed`, `list` |
| `SukoonRemindersKit` |  class | Reminders kit: smart-list counts (today / scheduled / flagged / completed) over reminder rows with complete + flag toggles. | — | `reminders`, `title`, `onReminderToggled` |
| `SukoonMailAction` |  enum | What happened to a swiped SukoonMailMessage. | — | `archive`, `delete` |
| `SukoonMailMessage` |  class | One message in SukoonMailKit. | `id`, `sender`, `subject`, `preview`, `timeLabel` | `id`, `sender`, `subject`, `preview`, `timeLabel`, `unread`, `vip` |
| `SukoonMailKit` |  class | Mail kit: message rows with unread seed dots and VIP badges; swipe one way to archive, the other to delete (Dismissible). | — | `messages`, `title`, `onMailAction`, `onMessageSelected` |
| `SukoonFileItem` |  class | One file in SukoonFilesKit. | `name`, `icon`, `sizeLabel`, `dateLabel` | `name`, `icon`, `sizeLabel`, `dateLabel`, `tagColor` |
| `SukoonFilesKit` |  class | Files kit: grid/list toggle over files with colour-tag dots. | — | `files`, `title`, `onFileSelected` |
| `SukoonTranslateKit` |  class | Translate kit: two language panes with a swap button between them, an editable source, a pulsing mic button, and a small built-in phrase dictionary (bring your own engine via… | — | `fromLanguage`, `toLanguage`, `initialText`, `title`, `onTranslate`, `onMicTap` |
| `SukoonDialerKit` |  class | Dialer kit: number display with backspace, a 3×4 keypad with Arabic letter hints, and a big call button. | — | `initialNumber`, `title`, `onCall`, `onNumberChanged` |
| `SukoonContact` |  class | One contact in SukoonContactsKit. | `name`, `phone` | `name`, `phone`, `favorite` |
| `SukoonContactsKit` |  class | Contacts kit: search field over an alphabetically grouped list. | — | `contacts`, `title`, `searchHint`, `onContactSelected` |
| `SukoonMapPlace` |  class | One place pin in SukoonMapsSheetKit. | `name`, `icon`, `x`, `y`, `distanceLabel`, `etaLabel` | `name`, `icon`, `x`, `y`, `distanceLabel`, `etaLabel`, `ratingLabel` |
| `SukoonMapsSheetKit` |  class | Maps sheet kit: a hand-drawn map canvas (roads, a river, park blobs and place pins — pure CustomPainter, no map tiles), a floating search bar, a selected-place card and direction… | — | `places`, `steps`, `title`, `searchHint`, `onPlaceSelected`, `onDirections` |

Top-level functions: `sukoonCompassCardinal()`.

## `lib/src/sukoon/kits/sukoon_v62_pack.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonStateKind` |  enum | Which illustrated state SukoonStates shows. | — | `empty`, `error`, `offline`, `noResults` |
| `SukoonStates` |  class | Illustrated empty / error / offline state with painted seed art — petals around a golden seed, no image assets needed. | — | `kind`, `title`, `message`, `actionLabel`, `onAction`, `compact` · named ctors: `SukoonStates.empty`, `SukoonStates.error`, `SukoonStates.offline`, `SukoonStates.noResults` |
| `SukoonSmartSearch` |  class | Search field with a recent + suggestions dropdown: typing filters suggestions, an empty focused field offers recent searches, clear button, submit remembers the query in recents. | — | `controller`, `hint`, `suggestions`, `recent`, `onChanged`, `onSubmitted`, `onSelected`, `autofocus`, `maxSuggestions`, `recentLabel`, `suggestionsLabel` |
| `SukoonSortOption` |  class | One sort choice for SukoonFilterSortBar. | `id`, `label` | `id`, `label`, `icon` |
| `SukoonFilterSortBar` |  class | Multi-select filter chips (petal pills) + a sort menu, one row, horizontally scrollable so it never overflows a phone. | `filters`, `selectedFilters`, `onFiltersChanged` | `filters`, `selectedFilters`, `onFiltersChanged`, `sortOptions`, `selectedSortId`, `onSortChanged`, `sortLabel` |
| `SukoonProgressSteps` |  class | Seed-track progress steps: completed steps bloom into a check, the current step is an expanded petal pill with its label. | `labels`, `currentIndex` | `labels`, `currentIndex`, `onStepTap` |
| `SukoonWizardStep` |  class | One wizard step: heading + content. | `title`, `content` | `title`, `content`, `subtitle`, `icon` |
| `SukoonWizard` |  class | Stepper wizard with seed progress, next/back, per-step validation and a finish action. Content slides in the reading direction (RTL-aware); reduced-motion swaps instantly. | `steps` | `steps`, `onFinish`, `onStepChanged`, `validateStep`, `initialStep`, `nextLabel`, `backLabel`, `finishLabel`, `invalidMessage` |
| `SukoonEmojiRating` |  class | Five-face rating (icon faces, no emoji — goldens stay clean) with Arabic labels and a Seed Bloom selection pop. | `value`, `onChanged` | `value`, `onChanged`, `labels`, `size` |
| `SukoonPresence` |  enum | Presence state for SukoonPresenceAvatar. | — | `online`, `away`, `busy`, `offline` |
| `SukoonPresenceAvatar` |  class | Petal avatar with a presence dot; online pulses softly (static under reduced-motion). Initials fallback when no image. | `name` | `name`, `image`, `size`, `presence`, `showPulse` |
| `SukoonAnimatedCheck` |  class | Draw-on success check inside a petal ring; the stroke blooms in with a golden seed head. Instant under reduced-motion. | — | `size`, `color`, `animate`, `duration`, `semanticLabel` |
| `SukoonCopyButton` |  class | Copy-to-clipboard button with built-in feedback: icon morphs to a check, haptic tick, and (unless onCopied handles it) an Island / toast confirmation. | `text` | `text`, `label`, `copiedLabel`, `onCopied`, `showFeedback`, `iconOnly` |
| `SukoonSheetDetents` | abstract final class | Half / full detent bottom sheet with a petal drag handle, built on DraggableScrollableSheet with snap points. | — | `halfFull` |
| `SukoonConfettiShapes` | abstract final class | Seed/petal confetti. Delegates to the existing SukoonConfetti burst (golden seeds + petal shards, reduced-motion aware) instead of duplicating a particle system, and adds a… | — | `burst`, `celebration` |
| `SukoonPullToRefresh` |  class | Pull-to-refresh with a sprouting-seed bloom indicator. Unlike the plain SukoonPullRefresh (Material spinner), this tracks the overscroll itself so the seed grows with the pull,… | `onRefresh`, `child` | `onRefresh`, `child`, `threshold`, `pullLabel`, `releaseLabel`, `refreshingLabel` |

## `lib/src/sukoon/kits/sukoon_wallet.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonCurrency` |  enum | Currencies the wallet kit can display. Rates are indicative demo rates (units per 1 USD); pass real rates in production. | — | `usd`, `egp`, `sar`, `eur` |
| `SukoonMoneyFormatter` | abstract final class | Money formatting with Arabic-Indic or Western digits, thousands separators, and privacy masking. | — | `arabizeDigits`, `group`, `format` |
| `SukoonAnimatedMoney` |  class | Animated money amount: counts toward amountUsd with tabular numerals, blurring into dots when hidden (privacy morph). | `amountUsd` | `amountUsd`, `currency`, `hidden`, `arabicDigits`, `style`, `signed` |
| `SukoonPrivacyBlur` |  class | Privacy blur wrapper: blurs child when hidden is true, with a soft morph. Long-press toggles via onToggle when provided. | `hidden`, `child` | `hidden`, `child`, `onToggle` |
| `SukoonWalletAsset` |  class | One asset row in the wallet (simulated market data). | `symbol`, `name`, `priceUsd`, `change24h`, `holdings`, `spark` | `symbol`, `name`, `priceUsd`, `change24h`, `holdings`, `spark`, `color` |
| `SukoonWalletTx` |  class | One transaction in the wallet timeline. | `title`, `subtitle`, `amountUsd`, `dayLabel`, `incoming` | `title`, `subtitle`, `amountUsd`, `dayLabel`, `incoming`, `icon` |
| `SukoonKeypadLogic` |  class | Pure keypad logic for amount entry (unit-testable). | — | `maxDecimals`, `maxLength` · methods: `press`, `setValue` |
| `SukoonWovenTexturePainter` |  class | Procedural woven/ribbed texture painter for the wallet card header. Original Sukoon pattern: vertical seed ribs with a soft sheen sweep. | `base`, `rib`, `sheen` | `base`, `rib`, `sheen` |
| `SukoonSeedEmblem` |  class | Seed emblem: a golden seed in a petal ring, drawn originally. | — | `size`, `color` |
| `SukoonWalletHeader` |  class | Textured premium wallet header: woven dark card, seed emblem, masked account pill, and eye privacy toggle. | — | `accountLast4`, `hidden`, `onToggleHidden`, `title`, `height` |
| `SukoonBalanceHero` |  class | Balance hero card: animated counting balance, currency switcher, 24h change chip with sparkline, expandable breakdown donut. | `balanceUsd` | `balanceUsd`, `change24h`, `spark`, `currency`, `onCurrencyChanged`, `hidden`, `arabicDigits`, `breakdown` |
| `SukoonWalletActions` |  class | Wallet action tiles: Add / Send / Refer / Convert / More. | — | `onAdd`, `onSend`, `onRefer`, `onConvert`, `onMore` |
| `SukoonEarnCard` |  class | Earn card with gold subtext and tier progress. | — | `earnedUsd`, `apy`, `currency`, `hidden`, `arabicDigits`, `onTap` |
| `SukoonRewardsCard` |  class | Rewards card with claim button (confetti + coin sound + island). | — | `rewardsUsd`, `thisMonthUsd`, `tierProgress`, `currency`, `hidden`, `arabicDigits`, `onClaim` |
| `SukoonSeedCoin` |  class | Original seed-coin icon: petal ring + symbol letter. | `symbol` | `symbol`, `color`, `size` |
| `SukoonAssetTile` |  class | Asset row: seed-coin, price, colored 24h change, mini sparkline. | `asset` | `asset`, `currency`, `hidden`, `arabicDigits`, `onTap` |
| `SukoonAssetSheet` |  class | Asset detail sheet content: big chart + buy/sell. | `asset` | `asset`, `currency`, `arabicDigits` |
| `SukoonAmountKeypad` |  class | Custom amount keypad (Arabic/Western digit aware). | `logic`, `onChanged` | `logic`, `onChanged`, `arabicDigits` |
| `SukoonSendSheet` |  class | Send flow sheet: recipient, custom keypad, fee, face-unlock confirm. | — | `recipient`, `currency`, `arabicDigits`, `feeRate` |
| `SukoonConvertSheet` |  class | Convert flow sheet: flip swap card + live rate. | — | `arabicDigits` |
| `SukoonAddSheet` |  class | Add-money sheet: funding methods. | — | — |
| `SukoonReferCard` |  class | Referral card: invite code, copy, friend progress, reward tiers. | — | `code`, `friendsJoined`, `friendsGoal`, `rewardPerFriendUsd` |
| `SukoonWalletIsland` | abstract final class | Wallet live-island helpers: price alerts, transfer progress, rewards claimed — all through the Sukoon Island. | — | `priceAlert`, `transfer`, `rewardsClaimed` |
| `SukoonWalletScreen` |  class | The Wallet Flagship screen: textured header, balance hero, action tiles, earn + rewards, portfolio chart, assets, referral, and a searchable transactions timeline — all wired with… | — | `balanceUsd`, `assets`, `transactions`, `accountLast4`, `initialCurrency`, `arabicDigits`, `showPortfolioChart` |

Top-level constants: `sukoonWalletDemoAssets`, `sukoonWalletDemoTxs`.

## `lib/src/sukoon/layout/sukoon_layout.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonSectionHeader` |  class | Section header with the golden seed dot and optional action. | `title` | `title`, `actionLabel`, `onAction` |
| `SukoonAvatar` |  class | Avatar with initials fallback, petal shape and optional status dot. | — | `name`, `image`, `size`, `online`, `badgeCount` |
| `SukoonAvatarStack` |  class | Overlapping avatar stack with a "+N" overflow chip. | `names` | `names`, `size`, `maxVisible` |
| `SukoonSettingsTile` |  class | Settings row with a tinted petal icon medallion. | `icon`, `title` | `icon`, `title`, `subtitle`, `trailing`, `onTap`, `iconColor` |
| `SukoonToggleTile` |  class | Settings row with a switch — the droplet toggle. | `icon`, `title`, `value`, `onChanged` | `icon`, `title`, `value`, `onChanged`, `subtitle`, `iconColor` |
| `SukoonSliderTile` |  class | Settings row with a sculpted gold-thumb slider. | `icon`, `title`, `value`, `onChanged` | `icon`, `title`, `value`, `onChanged`, `min`, `max`, `valueLabel` |
| `SukoonGroupedList` |  class | iOS-style inset grouped list: rounded group card, hairline separators, optional group header/footer. Sukoon petal corners, calm surfaces. | `children` | `children`, `header`, `footer` |
| `SukoonStatCard` |  class | Stat card with animated counter, delta chip and optional sparkline. | `label`, `value` | `label`, `value`, `suffix`, `delta`, `icon`, `sparkline`, `onTap` |
| `SukoonSparkline` ⚠️ hidden from public export (name clash; use the other one) |  class | Tiny inline chart with a soft area fill and seed-dot endpoint. | `data` | `data`, `height`, `color` |
| `SukoonTimeline` |  class | Vertical timeline with seed nodes. | `items` | `items` |
| `SukoonAccordion` |  class | Accordion group (FAQ style) with petal cards. | `items` | `items` |
| `SukoonSpeedDialFab` |  class | Speed-dial FAB: petal main button, blooming mini actions. | `actions` | `actions`, `icon` |
| `SukoonPageDots` |  class | Page indicator dots with a stretching seed pill for the active page. | `count`, `index` | `count`, `index` |
| `SukoonCarousel` |  class | Swipeable carousel with page dots. | `children` | `children`, `height`, `onPageChanged` |

## `lib/src/sukoon/media/sukoon_media.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonLottieController` |  class | Controls a SukoonLottie animation: play, pause, reverse, loop. | — | — · methods: `play`, `notifyListeners`, `pause`, `reverse`, `seek` |
| `SukoonLottie` |  class | Lottie animation with Sukoon defaults: package assets, reduced-motion fallback (static final frame), and optional SukoonLottieController. Bundled animations (all original,… | `asset` | `asset`, `size`, `repeat`, `autoPlay`, `controller`, `onCompleted`, `package` · named ctors: `SukoonLottie.bundled` |
| `SukoonSuccessAnimation` |  class | Success check that blooms open — for confirmations and completions. | — | `size`, `onCompleted`, `controller` |
| `SukoonLoadingAnimation` |  class | Sprouting-seed loading animation (loops). | — | `size` |
| `SukoonEmptyAnimation` |  class | Gentle seed-and-sprout illustration for empty states. | — | `size` |
| `SukoonHeartBurst` |  class | Heart burst — play on like/favorite. | — | `size`, `controller`, `onCompleted` |
| `SukoonOnboardingAnimation` |  class | Concentric bloom for onboarding / welcome screens. | — | `size` |
| `SukoonSound` |  enum | The built-in Sukoon UI sounds (original synthesized WAVs). | — | `tap`, `toggleOn`, `toggleOff`, `success`, `error`, `bloom`, `tick` |
| `SukoonSounds` |  class | Subtle UI sound design for Sukoon apps. Sounds are **off by default** — opt in after asking the user, and give them a toggle in settings: Playback goes through the… | — | — |

## `lib/src/sukoon/media/sukoon_shaders.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonShaderKind` |  enum | The bundled Sukoon fragment shaders. | — | `auroraSilk`, `liquidMetal`, `grainGradient`, `seedConstellation` |
| `SukoonShaderBackground` |  class | An animated Sukoon shader background with a static-gradient fallback. Sizes itself to its child (or to the available space when childless), clips to borderRadius, and pauses… | — | `kind`, `child`, `colors`, `intensity`, `speed`, `effectIntensity`, `borderRadius` |
| `SukoonShaderRadius` | abstract final class | Petal-radius convenience so shader cards match Sukoon surfaces: `SukoonShaderBackground(borderRadius: SukoonShaderRadius.petal)`. | — | `petal`, `petalSmall` |

## `lib/src/sukoon/motion/sukoon_motion_pack.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonTiltCard` |  class | A card that tilts in 3D toward the pointer (drag or hover) with a specular shine gradient that follows the light, then springs back with Seed Bloom settle on release. The child… | `child` | `child`, `onTap`, `maxTiltDegrees`, `radius`, `enableShine`, `semanticLabel` |
| `SukoonSwipeDirection` |  enum | Direction a SukoonSwipeDeck card was flung. Physical directions: in RTL, SukoonSwipeDirection.start is still the reading-start side — use SukoonSwipeDeck.onSwipe with the index… | — | `start`, `end` |
| `SukoonSwipeDeckController` |  class | Controls a SukoonSwipeDeck from outside (buttons, keyboard…). | — | — · methods: `swipe`, `undo`, `reset` |
| `SukoonSwipeDeck` |  class | Physics card stack: drag the top card (it rotates as it travels), fling or drag past threshold to dismiss it, and the next card blooms up into place. Dragging short of the… | `itemCount`, `itemBuilder` | `itemCount`, `itemBuilder`, `onSwipe`, `onEmpty`, `emptyBuilder`, `controller`, `threshold`, `visibleCount`, `height` |
| `SukoonParallaxHeader` |  class | Parallax collapsing header for a CustomScrollView. The background drifts at half scroll speed and scales gently on overscroll; the title settles from hero size into the collapsed… | `title`, `background` | `title`, `background`, `subtitle`, `expandedHeight`, `collapsedHeight`, `pinned`, `leading`, `actions` |
| `SukoonParallaxHeaderDelegate` |  class | Delegate behind SukoonParallaxHeader; public so it can be used with a bare SliverPersistentHeader when needed. | `title`, `background` | `title`, `background`, `subtitle`, `expandedHeight`, `collapsedHeight`, `topPadding`, `leading`, `actions`, `reduceMotion` |
| `SukoonStaggeredEntrance` |  class | Index-based Seed Bloom entrance: the child fades, rises and unfolds from its seed corner, delayed by index × step (capped so long lists never feel stuck). Reduced-motion shows it… | `index`, `child` | `index`, `child`, `step`, `maxDelay` |
| `SukoonStaggeredListView` |  class | A ListView whose items bloom in staggered by index. | `itemCount`, `itemBuilder` | `itemCount`, `itemBuilder`, `padding`, `physics`, `shrinkWrap`, `separatorBuilder` |
| `SukoonStaggeredGridView` |  class | A GridView whose tiles bloom in staggered by index. | `itemCount`, `itemBuilder`, `gridDelegate` | `itemCount`, `itemBuilder`, `gridDelegate`, `padding`, `physics`, `shrinkWrap` |
| `SukoonSharedAxis` |  enum | Axis for SukoonSharedAxisRoute. | — | `horizontal`, `vertical` |
| `SukoonSharedAxisRoute` |  class | Shared-axis page transition: the incoming page slides a short way along axis while fading through, and the outgoing page drifts the opposite way. Horizontal is RTL-aware (forward… | — | `page`, `axis`, `settings` |
| `SukoonPetalMorphRoute` |  class | Petal-morph page transition: the new page unfolds from its seed corner (bottom-start, mirrored in RTL) inside an expanding petal clip, fading in as it blooms. Sukoon's signature… | — | `page`, `settings` |
| `SukoonMagneticButton` |  class | A button that leans toward the pointer: within radius the child translates a fraction of the way to the cursor/finger (hover on desktop, press-drag on touch) and springs back with… | `child` | `child`, `onTap`, `radius`, `strength`, `maxOffset`, `semanticLabel` |

## `lib/src/sukoon/studio/sukoon_exports.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonStudioExports` |  extension | Sukoon Studio design-token exports: take a theme tuned in the Studio (or built as a SukoonStudioConfig in code) and hand the exact same identity to design tools and other… | — | `channel`, `toFigmaTokensJson`, `colorToken`, `dimensionToken`, `numberToken`, `for`, `toCssVariables`, `toComposeKotlin`, `toSwiftUI`, `component`, `toReactNativeTs` |

## `lib/src/sukoon/studio/sukoon_studio.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonStudioConfig` |  class | Immutable theme-builder configuration produced by SukoonStudio. | — | `preset`, `seedColor`, `radiusScale`, `motionSpeed`, `fontScale`, `glassIntensity`, `darkMode` |
| `SukoonContrastRating` |  enum | WCAG 2.x contrast grades. | — | `aaa`, `aa`, `aaLarge`, `fail` |
| `SukoonContrast` | abstract final class | Pure WCAG contrast math — no widgets, fully unit-testable. | — | `relativeLuminance`, `ratio`, `rating`, `ratingOf`, `describe` |
| `SukoonStudio` |  class | The Sukoon Studio theme builder: controls, live preview, WCAG contrast checker, and copyable export code in one scrollable surface. Self-contained — drop it into any screen… | — | `initialConfig`, `onChanged`, `showExport`, `showContrast` |

## `lib/src/sukoon/sukoon_glass.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonGlassSurface` |  class | A Sukoon glass surface: real shader blur + specular rim from liquid_glass_widgets, shaped with Sukoon's generous radius. | `child` | `child`, `radius`, `padding`, `blur` |
| `SukoonGlassNavBar` |  class | Floating glass bottom navigation with jelly indicator physics, tuned to Sukoon colors and typography. This is Sukoon's signature navigation chrome for Android apps. | `tabs`, `selectedIndex`, `onTabSelected` | `tabs`, `selectedIndex`, `onTabSelected`, `bottomAccessory`, `bottomAccessoryHeight` |
| `SukoonGlassIconButton` |  class | Round glass icon button with a calm press dent. The liquid stretch is kept tiny and un-anchored, and the button is locked into a fixed size slot with its paint clipped to that… | `icon`, `onTap` | `icon`, `onTap`, `size`, `label` |
| `SukoonGlassCard` |  class | A floating liquid-glass card — for hero panels, media overlays and floating summaries above colorful content. | `child` | `child`, `padding`, `radius`, `onTap` |
| `SukoonGlassButton` |  class | A pill liquid-glass button with jelly press physics. | `label`, `onTap` | `label`, `onTap`, `icon`, `height` |

## `lib/src/sukoon/sukoon_shapes.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonPetalBorder` |  class | The Sukoon petal shape: three generous corners and one small seed corner. Direction-aware, so the seed corner sits at the reading-start bottom corner in both LTR and RTL. | — | `radius`, `seedRadius`, `side` |
| `SukoonSeedDot` |  class | A small golden seed dot — the recurring Sukoon motif. | — | `size`, `color` |
| `SukoonPressable` |  class | Seed Bloom press feedback: the surface dents like soft clay toward its seed point, then blooms back with a gentle shape overshoot. Includes a light haptic tick. Honors… | `child` | `child`, `onTap`, `haptics`, `pressedScale`, `magnetic` |
| `SukoonBloomIn` |  class | Entrance choreography: content grows from its seed point and unfolds, staggered by index. Honors reduced-motion. | `child` | `child`, `index`, `delay` |
| `SukoonSeedLoader` |  class | Sprouting-seed loading indicator — Sukoon's replacement for a spinner. A seed dot breathes and a petal arc blooms around it. | — | `size`, `color` |

## `lib/src/sukoon/sukoon_theme.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonTheme` | abstract final class | SukoonTheme: the complete Sukoon identity applied to the upgraded Material 3 component set. Quick start — one line per brightness, optional preset: Or use SukoonApp for a full… | — | `light`, `dark`, `fromSeed`, `colorScheme`, `textTheme` |

## `lib/src/sukoon/sukoon_tokens.dart`

| Name | Kind | Purpose (from doc comment) | Required | All params / values / statics |
|---|---|---|---|---|
| `SukoonColors` | abstract final class | Sukoon design tokens: one coordinated system for color, shape, spacing, typography and motion. Every Sukoon component reads from these values so the whole interface feels like one… | — | `lightBackground`, `lightSurface`, `lightSurfaceLow`, `lightSurfaceContainer`, `lightSurfaceHigh`, `lightInk`, `lightMuted`, `lightPrimary`, `lightPrimaryDeep`, `lightPrimaryContainer`, `lightOnPrimaryContainer`, `lightSecondary`, `lightSecondaryContainer`, `lightSeed`, `lightSeedContainer`, `lightOutline`, `lightOutlineVariant`, `lightError`, `lightErrorContainer`, `darkBackground`, `darkSurface`, `darkSurfaceLow`, `darkSurfaceContainer`, `darkSurfaceHigh` … (+14) |
| `SukoonRadius` | abstract final class | — | — | `xs`, `sm`, `md`, `lg`, `xl`, `pill`, `petal`, `petalLarge`, `petalSmall`, `petalSmallFixed`, `petalFixed` |
| `SukoonSpacing` | abstract final class | — | — | `xxs`, `xs`, `sm`, `md`, `lg`, `xl`, `xxl`, `page`, `touch` |
| `SukoonMotion` | abstract final class | Seed Bloom motion: anticipation → bloom → settle. Elements contract toward their seed point, unfold like a petal, then settle elastically in shape only — never bouncing position. | — | `anticipation`, `bloom`, `settle`, `travel`, `quick`, `bloomCurve`, `travelCurve`, `pressCurve` |
| `SukoonType` | abstract final class | — | — | `latinFamily`, `arabicFamily`, `fallback` |
| `SukoonElevation` | abstract final class | Elevation tokens — Sukoon prefers tonal layering and hairline outlines over heavy shadows; elevation stays whisper-soft. | — | `flat`, `card`, `raised`, `floating`, `overlay` |
| `SukoonBreakpoints` | abstract final class | Responsive breakpoints (logical pixels). | — | `compact`, `medium`, `expanded` |

---

*376 public Sukoon declarations across 38 files. Regenerate/verify with the script described in AI_AGENT_GUIDE.md §13.*



## Sukoon UI v7 mega modules (`lib/src/sukoon/modules/**`)

> 258 new public types across 14 modules: commerce, social, food, travel,
> health, education, finance, productivity, media_pro, auth, dataviz,
> motion_lib, a11y_i18n, smart. All exported from the single import.


### `lib/src/sukoon/modules/a11y_i18n/sukoon_a11y_i18n.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonDigits` | class | تحويل الأرقام العربية/الإنجليزية — Arabic ↔ Latin digit conversion. |
| `SukoonFormatters` | class | منسّقات عربية: أعداد، عملة، تواريخ، زمن نسبي. |
| `SukoonTextScalePreset` | enum | إعدادات حجم الخط — font scale presets. |
| `SukoonTextScale` | class | غلاف مقياس خط — applies a [SukoonTextScalePreset] (or raw factor) to |
| `SukoonTextScalePicker` | class | منتقي حجم الخط — font-size preset picker with live preview line. |
| `SukoonHighContrast` | class | ألوان تباين عالٍ — high-contrast colour preset (WCAG-AAA leaning). |
| `SukoonColorVisionKind` | enum | أنواع عمى الألوان — colour-vision deficiency kinds. |
| `SukoonColorBlindPalette` | class | لوحة آمنة لعمى الألوان — colour-blind-safe categorical palette. |
| `SukoonColorVisionPreview` | class | معاينة لوحات عمى الألوان — palette preview + vision-kind picker. |
| `SukoonRtlSeverity` | enum | خطورة مشكلة RTL — RTL issue severity. |
| `SukoonRtlIssue` | class | مشكلة واحدة من تدقيق RTL — one RTL audit finding. |
| `SukoonRtlAuditResult` | class | نتيجة تدقيق RTL — RTL audit result. |
| `SukoonRtlAudit` | class | مدقّق RTL — RTL audit helper. |
| `SukoonRtlAuditCard` | class | بطاقة عرض نتيجة تدقيق RTL — visual RTL audit report card. |

### `lib/src/sukoon/modules/auth/sukoon_auth_screens.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonAuthValidators` | class | مدقّقات عربية لحقول المصادقة — Arabic validators for auth fields. |
| `SukoonPasswordStrength` | enum | مستوى قوة كلمة المرور — password strength level. |
| `SukoonPasswordRule` | class | قاعدة واحدة من قواعد كلمة المرور — one password rule + whether it passes. |
| `SukoonPasswordEvaluation` | class | نتيجة تقييم كلمة مرور — result of evaluating a password. |
| `SukoonPasswordEvaluator` | class | مقيّم قوة كلمات المرور — pure password-strength evaluator. |
| `SukoonPasswordStrengthMeter` | class | مقياس قوة كلمة المرور مع قائمة القواعد. |
| `SukoonSocialProvider` | enum | مزوّد تسجيل اجتماعي — social sign-in provider. |
| `SukoonSocialAuthButton` | class | زر تسجيل دخول اجتماعي — social sign-in button (glyph, no brand assets). |
| `SukoonAuthDivider` | class | فاصل «أو» — "or" divider between form and social buttons. |
| `SukoonAuthField` | class | حقل مصادقة بملصق وخطأ عربي — labelled auth text field with error line. |
| `SukoonPasswordField` | class | زر كلمة مرور بإظهار/إخفاء — password field with visibility toggle. |
| `SukoonAuthPrimaryButton` | class | زر الإجراء الرئيسي في شاشات المصادقة — primary auth CTA with loading. |
| `SukoonLoginScreen` | class | شاشة تسجيل الدخول — login flow screen. |
| `SukoonRegisterScreen` | class | شاشة إنشاء حساب — register flow screen with strength meter + terms. |
| `SukoonForgotPasswordScreen` | class | شاشة استعادة كلمة المرور — forgot-password screen with sent state. |
| `SukoonAuthFlow` | class | تدفق مصادقة متعدد الخطوات — auth flow shell switching login/register/ |

### `lib/src/sukoon/modules/auth/sukoon_auth_security.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonBiometricState` | enum | حالة البصمة — biometric prompt state. |
| `SukoonBiometricSheet` | class | ورقة طلب البصمة بحلقة بصمة متحركة وحالات نجاح/فشل. |
| `SukoonPinPadV2` | class | لوحة رقم سري: نقاط، اهتزاز عند الخطأ، ومفتاح بصمة. |
| `SukoonSessionDevice` | class | جهاز جلسة مسجّلة — one signed-in session device. |
| `SukoonSessionDevicesList` | class | قائمة أجهزة الجلسات مع إلغاء — session devices list with revoke. |
| `SukoonTwoFactorSetup` | class | إعداد التحقق بخطوتين: رمز مرسوم وإدخال رمز التأكيد. |

### `lib/src/sukoon/modules/commerce/sukoon_commerce_cart.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonCommerceTotals` | class |  |
| `SukoonCommerceFreeShippingProgress` | class | Free-shipping progress nudge. مؤشر التقدّم نحو الشحن المجاني. |
| `SukoonCommerceCouponField` | class | Coupon entry with idle/checking/valid/invalid/below-minimum states. |
| `SukoonCommerceCartLineTile` | class | One cart line row (thumb, variants, stepper, line total). |
| `SukoonCommerceCartView` | class | Full cart: swipe-to-remove lines, free-shipping progress, coupon, |
| `SukoonCommerceCheckoutStep` | enum | Checkout step. خطوة إتمام الشراء. |
| `SukoonCommerceCheckout` | class | Calm 3-step checkout: address → payment → review, with a seed-dot |
| `SukoonCommerceOrderTracking` | class | Order-tracking timeline with a pulsing seed at the current stage. |
| `SukoonCommerceWishlistGrid` | class | Wishlist grid with move-to-cart. شبكة المفضلة. |
| `SukoonCommerceRatingDistribution` | class | Rating distribution bars (5★ → 1★). أشرطة توزيع التقييمات. |
| `SukoonCommerceReviews` | class | Reviews section: distribution summary + review cards with photo |

### `lib/src/sukoon/modules/commerce/sukoon_commerce_models.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonCommerceVariant` | class |  |
| `SukoonCommerceProduct` | class |  |
| `SukoonCommerceCartLine` | class |  |
| `SukoonCommerceCouponStatus` | enum | Coupon validation outcome. نتيجة التحقق من كوبون الخصم. |
| `SukoonCommerceCouponResult` | class |  |
| `SukoonCommerceReview` | class |  |
| `SukoonCommerceOrderStage` | enum | Order lifecycle stage. مرحلة دورة حياة الطلب. |
| `SukoonCommerceOrderStep` | class |  |
| `SukoonCommercePriceOffer` | class |  |
| `SukoonCommerceAddress` | class |  |
| `SukoonCommercePaymentKind` | enum | Payment method kind. نوع وسيلة الدفع. |
| `SukoonCommercePaymentMethod` | class |  |
| `SukoonCommerceSamples` | class | Simulated catalogue + helpers so commerce surfaces work out of the box. |

### `lib/src/sukoon/modules/commerce/sukoon_commerce_product.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonCommerceGallery` | class | Swipeable product gallery with seed-dot indicators and badges. |
| `SukoonCommerceColorPicker` | class | Colour swatch picker with a blooming selection ring. منتقي ألوان. |
| `SukoonCommerceSizePicker` | class | Size / text variant picker. منتقي مقاسات. |
| `SukoonCommerceFlashSaleTimer` | class | Flash-sale countdown with flip-ish digit boxes. عدّاد عرض خاطف. |
| `SukoonCommercePriceComparison` | class | Price-comparison table across sellers, cheapest total highlighted. |
| `SukoonCommerceStickyBuyBar` | class | Sticky bottom buy bar: price, quantity summary and add-to-cart. |
| `SukoonCommerceProductPage` | class | Full product page: gallery, rating, price, variants, quantity, |
| `SukoonCommerceProductCard` | class | Compact product card for grids / wishlist / related rails. |

### `lib/src/sukoon/modules/dataviz/sukoon_dataviz.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonHeatmapDay` | class | يوم في خريطة حرارية — one heatmap day cell. |
| `SukoonHeatmapCalendar` | class | خريطة حرارية تقويمية — contribution-style heatmap calendar. |
| `SukoonFunnelStage` | class | مرحلة قمع — one funnel stage. |
| `SukoonFunnelChart` | class | رسم قمعي — funnel chart with conversion percentages between stages. |
| `SukoonRadarAxis` | class | محور رادار — one radar axis with a 0…1 value. |
| `SukoonRadarChart` | class | رسم راداري — radar / spider chart with petal-soft polygon + seed dots. |
| `SukoonTreemapItem` | class | عنصر خريطة شجرية — one treemap item. |
| `SukoonTreemapBars` | class | أشرطة خريطة شجرية — squarified-lite treemap (proportional tiles). |
| `SukoonCandle` | class | شمعة سعر — one OHLC candle. |
| `SukoonCandlestickChart` | class | رسم شموع أسعار — candlestick chart with grid + last-price seed line. |
| `SukoonWaterfallStep` | class | خطوة شلال — one waterfall step (delta; first is usually the total base). |
| `SukoonWaterfallChart` | class | رسم شلالي — waterfall chart with connector lines. |
| `SukoonBulletDatum` | class | بيان رصاصة — one bullet datum (value vs target over qualitative bands). |
| `SukoonBulletChart` | class | رسم رصاصة — bullet chart rows (value bar, target tick, band backdrop). |

### `lib/src/sukoon/modules/education/sukoon_edu_courses.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonEduLevel` | enum | مستوى الدورة — course difficulty level. |
| `SukoonEduCourse` | class | دورة تعليمية — one course in the catalogue / my learning. |
| `SukoonEduStars` | class | نجوم التقييم — five-star rating row (full / half / empty, RTL safe). |
| `SukoonEduCourseCard` | class | بطاقة دورة — course card: petal cover art with seed motif, category |
| `SukoonEduChapter` | class | فصل داخل درس — one chapter / segment of a lesson. |
| `SukoonEduLessonPlayer` | class | مشغّل الدرس — lesson player UI chrome: painted video area with |
| `SukoonEduCertificate` | class | بطاقة شهادة — certificate card with a painted double petal border, |
| `SukoonEduStudyDay` | class | يوم مذاكرة — one day of study activity (minutes) for the streak. |
| `SukoonEduStreakStrip` | class | شريط سلسلة المذاكرة — study streak heat strip: GitHub-style cells |

### `lib/src/sukoon/modules/education/sukoon_edu_quiz.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonEduQuestion` | class | سؤال اختيار من متعدد — one multiple-choice question. |
| `SukoonEduQuizResult` | class | نتيجة اختبار — the finished quiz result handed to the host. |
| `SukoonEduQuiz` | class | محرك الاختبارات — quiz engine: one question at a time, progress bar |
| `SukoonEduFlashcardData` | class | بطاقة تعليمية — one flashcard (front question, back answer). |
| `SukoonEduFlashcards` | class | بطاقات تعليمية قابلة للقلب — flashcard deck with 3D-ish flip, |

### `lib/src/sukoon/modules/finance/sukoon_finance_budget.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonFinanceBudgetCategory` | class | فئة ميزانية — one budget category: limit vs spent. |
| `SukoonFinanceBudgetPlanner` | class | مخطط الميزانية — budget planner: monthly summary ring, then a row |
| `SukoonFinanceExpenseSlice` | class | شريحة مصروفات — one slice of the expense donut. |
| `SukoonFinanceExpenseDonut` | class | دونات المصروفات — expense donut with animated arcs, centre total, |
| `SukoonFinanceSavingsGoal` | class | هدف ادخار — one savings goal. |
| `SukoonFinanceSavingsGoalCard` | class | بطاقة هدف ادخار — savings goal card with ring, amounts, quick |
| `SukoonFinanceSavingsGoals` | class | قائمة أهداف الادخار — savings goals list with an overall summary. |

### `lib/src/sukoon/modules/finance/sukoon_finance_tools.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonFinanceLoan` | class | حسابات القروض — pure loan math, exposed for reuse and tests. |
| `SukoonFinanceLoanCalculator` | class | حاسبة القروض — loan calculator: amount / rate / years sliders, |
| `SukoonFinanceStock` | class | سهم في قائمة المتابعة — one watchlist stock. |
| `SukoonFinanceWatchlist` | class | قائمة متابعة الأسهم — stock watchlist rows with sparkline, price |
| `SukoonFinanceInvoiceStatus` | enum | حالة الفاتورة — invoice status with Arabic label. |
| `SukoonFinanceInvoiceItem` | class | بند في فاتورة — one invoice line item. |
| `SukoonFinanceInvoiceCard` | class | بطاقة فاتورة — invoice card: parties, items table, subtotal / tax / |

### `lib/src/sukoon/modules/food/sukoon_food.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonFoodRestaurant` | class |  |
| `SukoonFoodExtra` | class |  |
| `SukoonFoodSpice` | enum | Spice level. مستوى الحار. |
| `SukoonFoodDish` | class |  |
| `SukoonFoodCartLine` | class |  |
| `SukoonFoodRestaurantCard` | class | Restaurant card with cover, rating, ETA and offer badge. |
| `SukoonFoodDishTile` | class | One dish row with add button / in-cart quantity. صف طبق واحد. |
| `SukoonFoodMenuView` | class | Menu view: sticky category rail + grouped dish list. قائمة المطعم. |
| `SukoonFoodDishCustomizer` | class | Dish customizer sheet: extras checkboxes, spice level, quantity and |
| `SukoonFoodFloatingCartBar` | class | Floating cart bar that blooms in when the cart has items. |
| `SukoonFoodRatingSummary` | class | Restaurant rating summary with aspect bars. ملخص تقييم المطعم. |
| `SukoonFoodDeliveryStage` | enum | Delivery stage. مرحلة التوصيل. |
| `SukoonFoodCourier` | class |  |
| `SukoonFoodRoutePainter` | class | Painted map-like route: streets grid, dashed path, restaurant pin, |
| `SukoonFoodDeliveryTracking` | class | Delivery tracking: painted route, ETA, stage steps, courier card |
| `SukoonFoodSamples` | class | Simulated food content. محتوى أكل تجريبي. |

### `lib/src/sukoon/modules/health/sukoon_health_activity.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonHealthMetric` | class | مقياس نشاط واحد — one activity metric feeding a ring and a stat tile. |
| `SukoonHealthActivityDashboard` | class | لوحة نشاط اليوم — activity dashboard: three concentric rings |
| `SukoonHealthDaySteps` | class | خطوات الأسبوع — one day of step history for the weekly strip. |
| `SukoonHealthStepsGoal` | class | حلقة هدف الخطوات — steps goal ring with distance / calories / |
| `SukoonHealthScorePart` | class | مكوّن في نقاط الصحة — one contributor to the health score. |
| `SukoonHealthScoreCard` | class | بطاقة نقاط الصحة — health score ring (weighted average of parts) |

### `lib/src/sukoon/modules/health/sukoon_health_body.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonHealthSleepStage` | enum | مراحل النوم — sleep stages, deepest last in the legend order. |
| `SukoonHealthNight` | class | ليلة نوم واحدة — one night: total minutes per stage. |
| `SukoonHealthSleepChart` | class | مخطط النوم — sleep chart: stacked stage bars per night, stage |
| `SukoonHealthHeartCard` | class | بطاقة نبض القلب — heart-rate card with a painted, gently scrolling |
| `SukoonHealthWaterTracker` | class | متعقّب الماء — water tracker: tap a glass to fill/unfill, goal ring |
| `SukoonHealthMedication` | class | دواء مجدول — one scheduled medication dose. |
| `SukoonHealthMedicationList` | class | تذكيرات الأدوية — medication reminders list with taken toggles, |
| `SukoonHealthBmiCategory` | enum | تصنيف مؤشر كتلة الجسم — BMI category with Arabic label and advice. |
| `SukoonHealthBmi` | class | حساب مؤشر كتلة الجسم — pure BMI math, exposed for reuse and tests. |
| `SukoonHealthBmiCalculator` | class | حاسبة مؤشر كتلة الجسم — height/weight sliders, live BMI value, |

### `lib/src/sukoon/modules/media_pro/sukoon_audio_photo_gallery.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonEqPreset` | enum | إعدادات معادل صوتي جاهزة — named equalizer presets. |
| `SukoonEqualizerVisualizer` | class | معادل صوتي مرئي بأعمدة متحركة وإعدادات جاهزة قابلة للسحب. |
| `SukoonPhotoFilter` | class | فلتر صورة جاهز بمصفوفة ألوان — a named photo filter (color matrix). |
| `SukoonPhotoAdjustments` | class | تعديلات يدوية على الصورة — manual photo adjustments (−1…+1 each). |
| `SukoonPhotoEditorToolbar` | class | شريط أدوات تحرير صورة: فلاتر مرسومة ومنزلقات سطوع/تباين/تشبع. |
| `SukoonMediaTextButton` | class | زر نصي بسيط بأسلوب سكون — small Sukoon text/pill button (module-local). |
| `SukoonFilteredPhoto` | class | صورة مع تطبيق فلتر وتعديلات — photo with filter + adjustments applied. |
| `SukoonGalleryPhoto` | class | عنصر في معرض الصور — one gallery photo (painted placeholder or child). |
| `SukoonMasonryGallery` | class | معرض صور بأعمدة متداخلة الارتفاعات — masonry (staggered) photo grid. |
| `SukoonGalleryViewerStub` | class | عارض صور مبسّط — minimal full-screen viewer stub with prev/next. |
| `SukoonMediaIconButton` | class | زر أيقونة دائري بسيط — small round icon button (module-local). |

### `lib/src/sukoon/modules/media_pro/sukoon_video_chrome.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonVideoPlaybackState` | enum | حالة التشغيل المعروضة في واجهة الفيديو. |
| `SukoonVideoChrome` | class | واجهة تحكّم فيديو كاملة: تشغيل/إيقاف، شريط تقدّم مع التخزين المؤقت، |

### `lib/src/sukoon/modules/motion_lib/sukoon_effects.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonEffect` | enum | تأثيرات سكون المسماة — the named Sukoon effect catalog (32 effects). |
| `SukoonAnimate` | class | غلاف تأثير واحد لأي عنصر — apply any [SukoonEffect] to a child. |
| `SukoonStaggerIn` | class | دخول متدرّج لقائمة — staggered entrance for a list of children. |
| `SukoonEffectPlayground` | class | ساحة تجربة التأثيرات — playground grid; tap a tile to replay its effect. |

### `lib/src/sukoon/modules/motion_lib/sukoon_page_transitions.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonPageTransitionKind` | enum | أنواع انتقالات الصفحات — page transition kinds. |
| `SukoonTransitions` | class | واجهة انتقالات الصفحات — facade building routes for every kind. |
| `SukoonFadePageRoute` | class | انتقال تلاشي — fade page route. |
| `SukoonSlidePageRoute` | class | انتقال انزلاق من حافة النهاية — slide-from-end page route (RTL-safe). |
| `SukoonScalePageRoute` | class | انتقال تكبير هادئ — scale + fade page route. |
| `SukoonPetalPageRoute` | class | انتقال تحوّل البتلة — petal-morph page route. |
| `SukoonSharedAxisPageRoute` | class | انتقال المحور المشترك — shared-axis page route. |
| `SukoonCircularRevealPageRoute` | class | انتقال الكشف الدائري — circular-reveal page route from [origin]. |

### `lib/src/sukoon/modules/productivity/sukoon_prod_tasks.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonProdPriority` | enum | أولوية المهمة — task priority with Arabic label. |
| `SukoonProdTask` | class | مهمة — one task in the manager. |
| `SukoonProdTaskManager` | class | مدير المهام — task manager: project filter chips with counts, |
| `SukoonProdEvent` | class | حدث في الأجندة — one agenda event. |
| `SukoonProdCalendarAgenda` | class | تقويم الشهر والأجندة — month calendar with event dots, month |

### `lib/src/sukoon/modules/productivity/sukoon_prod_tools.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonProdNoteFormat` | enum | أنماط تنسيق الملاحظة — note formatting toggles. |
| `SukoonProdNotesEditor` | class | محرر الملاحظات — notes editor: title + body fields, a formatting |
| `SukoonProdFocusSession` | class | جلسة تركيز — one completed pomodoro session. |
| `SukoonProdPomodoroStats` | class | إحصائيات البومودورو — pomodoro v2 stats: sessions bar chart per |
| `SukoonProdFileKind` | enum | نوع الملف — file kind with icon. |
| `SukoonProdFile` | class | ملف أو مجلد — one entry in the file browser. |
| `SukoonProdFileBrowser` | class | متصفح الملفات الاحترافي — file browser pro: storage bar, kind |

### `lib/src/sukoon/modules/smart/sukoon_smart_inputs.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonAutocompleteField` | class | حقل إكمال تلقائي باقتراحات مرتبة — autocomplete with ranked suggestions. |
| `SukoonTagInput` | class | حقل وسوم بشرائح — tag input with removable chips. |
| `SukoonColorWheelPicker` | class | منتقي ألوان بعجلة صبغة ومنزلقات — painted hue wheel + HSL sliders. |
| `SukoonIconChoice` | class | خيار أيقونة — one pickable icon with an Arabic name. |
| `SukoonIconPickerGrid` | class | شبكة اختيار أيقونات مع بحث — searchable icon picker grid. |
| `SukoonEmojiCategory` | class | فئة رموز تعبيرية — emoji category. |
| `SukoonEmojiPickerGrid` | class | منتقي رموز تعبيرية بفئات وأخيرة — emoji picker with categories + recents. |

### `lib/src/sukoon/modules/smart/sukoon_smart_lists.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonDateTimeRange` | class | نطاق تاريخ ووقت — a date-time range value. |
| `SukoonDateTimeRangeSheet` | class | ورقة اختيار نطاق تاريخ ووقت — date-time range picker sheet. |
| `SukoonMultiSelectOption` | class | خيار قابل للتحديد المتعدد — one multi-select option. |
| `SukoonMultiSelectList` | class | قائمة تحديد متعدد — multi-select list with select-all + count header. |
| `SukoonTreeNode` | class | عقدة شجرة — one tree node. |
| `SukoonTreeView` | class | عرض شجري قابل للطي — expandable tree view with indent guides. |
| `SukoonBreadcrumbItem` | class | عنصر مسار تنقّل — one breadcrumb item. |
| `SukoonBreadcrumbs` | class | مسار تنقّل — breadcrumbs with seed separators and overflow collapse. |
| `SukoonPaginationBar` | class | شريط ترقيم صفحات — pagination bar with ellipsis windowing. |
| `SukoonPresenceStatus` | enum | حالة الحضور — presence status. |
| `SukoonStackPerson` | class | شخص في مكدّس الصور — one person in the avatar stack. |
| `SukoonAvatarStackPro` | class | مكدّس صور بحضور — avatar stack Pro with presence rings + overflow. |

### `lib/src/sukoon/modules/social/sukoon_social_feed.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonSocialPost` | class |  |
| `SukoonSocialReaction` | enum | Reaction kinds with Arabic labels. أنواع التفاعل. |
| `SukoonSocialVerifiedBadge` | class | Painted verified badge: a petal-seal with a check. شارة توثيق مرسومة. |
| `SukoonSocialVerifiedPainter` | class | Painter for [SukoonSocialVerifiedBadge]. رسّام شارة التوثيق. |
| `SukoonSocialLiveBadge` | class | Pulsing LIVE badge. شارة بث مباشر نابضة. |
| `SukoonSocialLikeBurst` | class | Seed-burst like animation: a heart blooms while golden seeds scatter. |
| `SukoonSocialReactionsPicker` | class | Reactions picker popup row (long-press the like button to reveal). |
| `SukoonSocialShareTarget` | class |  |
| `SukoonSocialShareSheet` | class | Share sheet v2: people rail + destination grid + copy-link row. |
| `SukoonSocialPostCard` | class | Feed post card: header, media (double-tap to like), actions with |
| `SukoonSocialSamples` | class | Simulated feed content. محتوى خلاصة تجريبي. |

### `lib/src/sukoon/modules/social/sukoon_social_stories.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonSocialStoryFrame` | class |  |
| `SukoonSocialStoryItem` | class |  |
| `SukoonSocialStoriesTray` | class | Stories tray: gradient-ring avatars, live + add-story entries. |
| `SukoonSocialStoryViewer` | class | Full-screen story viewer: segmented progress bars, tap zones |
| `SukoonSocialComment` | class |  |
| `SukoonSocialCommentsThread` | class | Comments thread: nested replies, like, reply targeting, composer. |
| `SukoonSocialFollowState` | enum | Follow relationship state. حالة علاقة المتابعة. |
| `SukoonSocialFollowButton` | class | Follow button with state morphing. زر متابعة متحوّل الحالات. |
| `SukoonSocialProfile` | class |  |
| `SukoonSocialProfileHeader` | class | Profile header: cover, avatar, stats, follow/message actions, |
| `SukoonSocialStorySamples` | class | Simulated social content. محتوى اجتماعي تجريبي. |

### `lib/src/sukoon/modules/sukoon_life_common.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonLifeFormat` | class | Arabic-Indic digit + money formatting shared by the life modules. |
| `SukoonLifeCard` | class | The calm petal card every life module sits on: tonal surface, hairline |
| `SukoonLifeSectionTitle` | class | Section heading with the golden seed dot. عنوان قسم مع نقطة البذرة. |
| `SukoonLifeQtyStepper` | class | Plus/minus quantity stepper with a blooming number. عدّاد كمية. |
| `SukoonLifeStarRating` | class | Five-star rating row (supports halves), seed-gold by default. |
| `SukoonLifeThumb` | class | Painted media placeholder: a calm two-tone gradient with a soft icon |
| `SukoonLifeAvatar` | class | Initial-letter avatar with a deterministic tonal wash. |
| `SukoonLifeChip` | class | Small tonal chip with optional leading icon. شريحة صغيرة هادئة. |
| `SukoonLifeProgressBar` | class | Calm determinate progress bar with a seed dot riding the fill edge. |
| `SukoonLifePrice` | class | Price text with optional struck-through original + discount badge. |

### `lib/src/sukoon/modules/sukoon_module_kit.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonModuleCard` | class | بطاقة سكون الأساسية للوحدات — the petal-corner card shell every v7 |
| `SukoonModuleHeader` | class | عنوان قسم داخل بطاقة — icon medallion + title + subtitle + trailing. |
| `SukoonModuleRing` | class | حلقة تقدّم متحركة — animated progress ring with a seed-dot cap; the |
| `SukoonModuleBar` | class | شريط تقدّم بتلة — animated petal progress bar with a seed tip. |
| `SukoonModuleStat` | class | بلاطة إحصائية — one stat: icon, big value, small label, optional delta. |
| `SukoonModuleChip` | class | شريحة اختيار — selectable filter chip with seed dot when active. |
| `SukoonModuleSliderRow` | class | صف منزلق بقيمة — labelled slider row used by calculators. |
| `SukoonModuleSparkline` | class | خط مصغّر — tiny sparkline with soft area fill and seed end-dot. |
| `SukoonModuleAction` | class | زر إجراء أساسي للوحدات — full-width calm primary action with seed dot. |
| `SukoonModuleInfoRow` | class | صف معلومة: تسمية وقيمة — label/value row with dotted leader feel. |
| `SukoonModuleEmpty` | class | حالة فارغة هادئة داخل وحدة — calm inline empty line with seed art. |

### `lib/src/sukoon/modules/travel/sukoon_travel.dart`

| Name | Kind | Purpose |
|---|---|---|
| `SukoonTravelFlight` | class |  |
| `SukoonTravelFlightCard` | class | Flight card with route arc, times, stops and price. بطاقة رحلة. |
| `SukoonTravelSeatKind` | enum | Seat kind. نوع المقعد. |
| `SukoonTravelSeat` | class |  |
| `SukoonTravelSeatPicker` | class | Seat picker grid with aisle, legend and fee summary. |
| `SukoonTravelHotel` | class |  |
| `SukoonTravelHotelCard` | class | Hotel card with stars, amenities and per-night/total price. |
| `SukoonTravelItineraryItem` | class |  |
| `SukoonTravelItineraryDay` | class |  |
| `SukoonTravelItinerary` | class | Itinerary timeline grouped by day. خط سير الرحلة مجمّع بالأيام. |
| `SukoonTravelBarcodePainter` | class | Painted Code-39-ish barcode from a string seed. باركود مرسوم. |
| `SukoonTravelBoardingPass` | class | Boarding pass v2: route hero, perforation line with punched |
| `SukoonTravelDestinationSpot` | class |  |
| `SukoonTravelDestinationCard` | class | Destination card with overlay name/rating/price. بطاقة وجهة. |
| `SukoonTravelCurrencyRate` | class |  |
| `SukoonTravelCurrencyConverter` | class | Currency converter: two amount fields, currency pickers, swap |
| `SukoonTravelSamples` | class | Simulated travel content. محتوى سفر تجريبي. |


## v9 additions (129 declarations)

- `SukoonAgentApp`
- `SukoonAgentContextChip`
- `SukoonAgentErrorCard`
- `SukoonAgentLiveActivityCard`
- `SukoonAgentMessage`
- `SukoonAgentModel`
- `SukoonAgentPulseDot`
- `SukoonAgentRole`
- `SukoonAgentScreen`
- `SukoonAgentSession`
- `SukoonAgentShimmerText`
- `SukoonAgentState`
- `SukoonAgentStateX`
- `SukoonAgentStep`
- `SukoonAgentThread`
- `SukoonAgentUserBubble`
- `SukoonArtifact`
- `SukoonArtifactCard`
- `SukoonArtifactKind`
- `SukoonBoardChips`
- `SukoonBrand`
- `SukoonBrandGallery`
- `SukoonBrandIcon`
- `SukoonBrandVariant`
- `SukoonCodeBlockPro`
- `SukoonComposerPro`
- `SukoonConnectButton`
- `SukoonConnectButtonStyle`
- `SukoonCreatePrButton`
- `SukoonDiffKind`
- `SukoonDiffLine`
- `SukoonDiffPill`
- `SukoonDiffPills`
- `SukoonDiffView`
- `SukoonDiscoveryFeed`
- `SukoonExecutedCard`
- `SukoonFileChange`
- `SukoonFileWrittenCard`
- `SukoonFilesChangedBar`
- `SukoonFloatingPillNav`
- `SukoonForkDivider`
- `SukoonGuardIssue`
- `SukoonGuardSeverity`
- `SukoonGuardV2Overlay`
- `SukoonIslandLogoGallery`
- `SukoonIslandPro`
- `SukoonIslandProController`
- `SukoonIslandProData`
- `SukoonIslandProMode`
- `SukoonIslandProScope`
- `SukoonLanguageChip`
- `SukoonLanguageInfo`
- `SukoonLogoIsland`
- `SukoonLogoIslandAction`
- `SukoonLogoIslandConfig`
- `SukoonLogoIslandController`
- `SukoonLogoIslandScope`
- `SukoonLuxuryDivider`
- `SukoonLuxuryPage`
- `SukoonLuxuryTokens`
- `SukoonMasonryGrid`
- `SukoonNotchSafe`
- `SukoonPillNavItem`
- `SukoonPinCard`
- `SukoonPinData`
- `SukoonPinScene`
- `SukoonQueueAction`
- `SukoonQueueMenu`
- `SukoonReasoningBlock`
- `SukoonReviewBadge`
- `SukoonReviewState`
- `SukoonScrollToBottomFab`
- `SukoonSeedLogo`
- `SukoonStepStatus`
- `SukoonStillWorking`
- `SukoonSummarySheet`
- `SukoonToolCall`
- `SukoonToolCallRow`
- `SukoonToolKind`
- `SukoonToolStatus`
- `_AgentCard`
- `_BrandPainter`
- `_CompactContent`
- `_CompactLogoContent`
- `_ComposerIconButton`
- `_DocPainter`
- `_ExpandedContent`
- `_ExpandedLogoContent`
- `_GlassBadge`
- `_GlassCircleButton`
- `_HeaderIconButton`
- `_IslandProSurface`
- `_IslandProgressBar`
- `_IslandProgressBarState`
- `_LogoLeading`
- `_LogoSpecularPainter`
- `_ModelOption`
- `_MorphSendButton`
- `_MorphState`
- `_Palette`
- `_PinScenePainter`
- `_ProgressRingPainter`
- `_PulseSeed`
- `_PulseSeedState`
- `_SeededRandom`
- `_SpecularEdgePainter`
- `_SpinnerPainter`
- `_StreamingText`
- `_StreamingTextState`
- `_SukoonAgentAppState`
- `_SukoonAgentPulseDotState`
- `_SukoonAgentScreenState`
- `_SukoonAgentShimmerTextState`
- `_SukoonCodeBlockProState`
- `_SukoonComposerProState`
- `_SukoonConnectButtonState`
- `_SukoonDiscoveryFeedState`
- `_SukoonExecutedCardState`
- `_SukoonGuardV2OverlayState`
- `_SukoonLogoIslandState`
- `_SukoonPinCardState`
- `_SukoonReasoningBlockState`
- `_SukoonStillWorkingState`
- `_SukoonToolCallRowState`
- `_SummaryStepRow`
- `_ThreadMessage`
- `_ToolStatusIcon`
- `_VoiceWaveform`
- `_VoiceWaveformState`


## v11 — مكتبة فاخرة للهاتف والموقع

الأنظمة في `lib/src/sukoon/v11/` (استوديو، أدوات مطوّر، لوحة أوامر، تعاون، تكيّف، نمو، محتوى، مكانية، صوت/وصول، مزامنة، إيموجي فاخر، أصداف فاخرة). الأنواع العامة:

- `SukoonA11yScope`
- `SukoonA11ySettings`
- `SukoonABTestSwitcher`
- `SukoonABVariant`
- `SukoonActivityFeed`
- `SukoonActivityItem`
- `SukoonActivityKind`
- `SukoonAdaptiveBreakpoints`
- `SukoonAdaptiveShell`
- `SukoonAgentAppV2`
- `SukoonAnalyticsDashboard`
- `SukoonAnimationStudio`
- `SukoonAnnouncementToast`
- `SukoonAnnouncer`
- `SukoonArticleData`
- `SukoonArticleReader`
- `SukoonAuditEntry`
- `SukoonAuditSeverity`
- `SukoonAuroraV2`
- `SukoonBackupCard`
- `SukoonBigEmojiBubble`
- `SukoonBlobShape`
- `SukoonBookData`
- `SukoonBookPage`
- `SukoonBookReader`
- `SukoonCertificateData`
- `SukoonCertificateDoc`
- `SukoonChangelogEntry`
- `SukoonCoachStep`
- `SukoonCoachTour`
- `SukoonCodePanel`
- `SukoonCohortRow`
- `SukoonCollabShareSheet`
- `SukoonCollaborator`
- `SukoonCollaboratorAvatar`
- `SukoonCommand`
- `SukoonCommandPalette`
- `SukoonCommandPaletteShortcut`
- `SukoonCommandPaletteTrigger`
- `SukoonCommandRecents`
- `SukoonCommandResult`
- `SukoonComment`
- `SukoonCommentLayer`
- `SukoonCommentPin`
- `SukoonCommentThread`
- `SukoonCommentThreadSheet`
- `SukoonComponentPlayground`
- `SukoonConflictChoice`
- `SukoonConflictField`
- `SukoonConflictMerger`
- `SukoonConflictResolution`
- `SukoonConflictSheet`
- `SukoonContentSamples`
- `SukoonCoverFlow`
- `SukoonCoverFlowItem`
- `SukoonCrashReport`
- `SukoonCrashReportCard`
- `SukoonDashboardShell`
- `SukoonDesignAudit`
- `SukoonDevToolsController`
- `SukoonDevToolsOverlay`
- `SukoonDevToolsTab`
- `SukoonDeviceFrame`
- `SukoonDocFormat`
- `SukoonDockItem`
- `SukoonDocumentSeal`
- `SukoonEmailData`
- `SukoonEmailKind`
- `SukoonEmailLine`
- `SukoonEmailTemplateKit`
- `SukoonEmoji`
- `SukoonEmojiButton`
- `SukoonEmojiImage`
- `SukoonEmojiPicker`
- `SukoonEmojiPickerTab`
- `SukoonEmojiReactionBar`
- `SukoonEmojiRegistry`
- `SukoonEmojiText`
- `SukoonFaqItem`
- `SukoonFeatureFlag`
- `SukoonFeatureFlagsPanel`
- `SukoonFeedbackResult`
- `SukoonFeedbackSheet`
- `SukoonFocusOrderVisualizer`
- `SukoonFocusRect`
- `SukoonFocusRing`
- `SukoonFormFactor`
- `SukoonFrameGraphPainter`
- `SukoonFrameStats`
- `SukoonFuzzy`
- `SukoonFuzzyMatch`
- `SukoonGlassRefractionCard`
- `SukoonGlobalSearch`
- `SukoonGridOverlay`
- `SukoonGridPainter`
- `SukoonGrowthFunnelStage`
- `SukoonGrowthSamples`
- `SukoonHapticRhythm`
- `SukoonHapticRhythmBeat`
- `SukoonHapticRhythmComposer`
- `SukoonHapticStrength`
- `SukoonHighlightedText`
- `SukoonIconStudio`
- `SukoonInvoiceData`
- `SukoonInvoiceDoc`
- `SukoonInvoiceItem`
- `SukoonIslandSyncState`
- `SukoonKbdChip`
- `SukoonKpi`
- `SukoonLandingFaq`
- `SukoonLandingFeature`
- `SukoonLandingFeatures`
- `SukoonLandingFooter`
- `SukoonLandingHero`
- `SukoonLandingKit`
- `SukoonLandingPage`
- `SukoonLandingPricing`
- `SukoonLandingSectionTitle`
- `SukoonLandingTestimonials`
- `SukoonLargeTarget`
- `SukoonLargeTargetMode`
- `SukoonLayoutStudio`
- `SukoonLiquidMorph`
- `SukoonLiveCursorData`
- `SukoonLiveCursors`
- `SukoonLiveRegion`
- `SukoonLuxuryApp`
- `SukoonMagneticDock`
- `SukoonMatchKind`
- `SukoonNetworkLogEntry`
- `SukoonOrbitItem`
- `SukoonOrbitMenu`
- `SukoonParallaxLayer`
- `SukoonParallaxLayers`
- `SukoonParticleField`
- `SukoonParticleMath`
- `SukoonParticleMode`
- `SukoonParticlePainter`
- `SukoonPlaygroundCodeGen`
- `SukoonPlaygroundComponent`
- `SukoonPlaygroundSize`
- `SukoonPlaygroundSpec`
- `SukoonPlaygroundVariant`
- `SukoonPremiumEmojiCategory`
- `SukoonPresenceStack`
- `SukoonPresenceState`
- `SukoonPricingPlan`
- `SukoonQrPatternPainter`
- `SukoonQrPlaceholder`
- `SukoonRatingPrompt`
- `SukoonReachSide`
- `SukoonReachabilityV2`
- `SukoonReaction`
- `SukoonReactionBurst`
- `SukoonReadablePreset`
- `SukoonReadableToggleTile`
- `SukoonRebuildCounter`
- `SukoonRebuildRegistry`
- `SukoonReportData`
- `SukoonReportDoc`
- `SukoonReportMetric`
- `SukoonReportSection`
- `SukoonRestorePoint`
- `SukoonSearchGroup`
- `SukoonSearchItem`
- `SukoonSearchKind`
- `SukoonSettingsShell`
- `SukoonSharePerson`
- `SukoonShareRole`
- `SukoonShellDestination`
- `SukoonShortcutEntry`
- `SukoonShortcutsHelp`
- `SukoonSkinTone`
- `SukoonSoundStudio`
- `SukoonSpatialSamples`
- `SukoonSticker`
- `SukoonStickerPack`
- `SukoonStickerPacks`
- `SukoonStorageCategory`
- `SukoonStorageManager`
- `SukoonStoreProduct`
- `SukoonStoreProductArt`
- `SukoonStoreProductCard`
- `SukoonStoreProductGrid`
- `SukoonStorefront`
- `SukoonStudioCurve`
- `SukoonStudioEffect`
- `SukoonStudioPro`
- `SukoonStudioSection`
- `SukoonStudioSound`
- `SukoonSyncFormat`
- `SukoonSyncIslandPill`
- `SukoonSyncItem`
- `SukoonSyncItemStatus`
- `SukoonSyncKind`
- `SukoonSyncQueueController`
- `SukoonSyncQueueManager`
- `SukoonTestimonial`
- `SukoonTextRange`
- `SukoonThemeMarketplace`
- `SukoonTiltCardV2`
- `SukoonTiltLayer`
- `SukoonTiltMath`
- `SukoonTwoPane`
- `SukoonVersionEntry`
- `SukoonVersionHistory`
- `SukoonVoiceCommand`
- `SukoonVoiceCommandSheet`
- `SukoonVoiceMatch`
- `SukoonVoiceMatcher`
- `SukoonVoiceOrb`
- `SukoonVoiceState`
- `SukoonWhatsNewSheet`

## v12 — Fonts
- `SukoonFonts` — registry: `all`, `byId`, `pairings`, `luxury`,
  `editorial`, `tech`, `soft`, `royal`, `iphoneLike`, `iphoneId`.
- `SukoonFontInfo`, `SukoonFontPairing`, `SukoonFontCategory`.
- `SukoonFontPicker(selectedId, onChanged)` — بحث وتصنيفات ومعاينة.
- `SukoonFontTheme.apply/applyPairing/monoStyle`, `SukoonFontExport`.
- Adapters: `packages/sukoon_maps`, `sukoon_docs`, `sukoon_store`
  (راجع README كل حزمة لواجهاتها).

## v13 additions
Identity: SukoonPetal, SukoonSigStone, SukoonSigBackdrop, SukoonSigSeed,
SukoonSigIcon, SukoonSigButton, SukoonSigToggle, SukoonSigSlider,
SukoonSigChip, SukoonSigInput, SukoonSigCheckbox, SukoonSigRadio,
SukoonSigProgress, SukoonSigLoader, SukoonSigCard, SukoonSigTile,
SukoonSigSegmented, SukoonSigDock, SukoonSigFab, SukoonSigSectionHeader,
SukoonSigPetalRoute, SukoonSigIslandMorph.
Lottie: SukoonLottie, SukoonLottieGallery, SukoonLottieControls,
SukoonLottieGalleryGrid, SukoonLottiePlaybackController.
Smooth: SukoonSmooth, SukoonRepaintBoundary, SukoonBounceScrollPhysics,
SukoonCalmScrollPhysics, SukoonPageTransitions, SukoonSkeletonMorph,
SukoonDeferred, SukoonVirtualList, SukoonJankOverlay.
Studio v2: SukoonColorHarmony, SukoonHarmonyStudio, SukoonGradientStudio,
SukoonShadowStudio, SukoonShapeStudio, SukoonSpacingRhythm, SukoonOptical,
SukoonStudioV2.
Packages: sukoon_motion_plus, sukoon_ml, sukoon_backend_plus,
sukoon_maps_plus (see each README).

## v15 additions

SukoonGlassRefraction, SukoonGlassRefractionTokens, SukoonIslandV5,
SukoonIslandV5Controller, SukoonIslandV5Data, SukoonIslandV5Kind,
SukoonIslandRecipes, SukoonGlassSearchField, SukoonGlassSegmented,
SukoonGlassProgress, SukoonGlassAvatar, SukoonGlassListTile,
SukoonGlassBadge, SukoonGlassDivider, SukoonGlassFab,
SukoonGlassBottomSheetContent, SukoonGlassAlertDialogContent,
SukoonGlassDateChip, SukoonGlassStepper, SukoonGlassMotion,
SukoonGlassShared, SukoonGlassPageRoute, SukoonGlassStagger,
SukoonGlassMagnifyDock, SukoonGlassPressable, SukoonGlassA11yContrast,
SukoonGlassPerfRegistry, SukoonGlassTouchTarget, SukoonGlassMusicKit,
SukoonGlassHealthKit, SukoonGlassHomeKit, SukoonGlassBankingKit,
SukoonGlassSocialKit, SukoonGlassLearningKit.

## v16 additions
Identity: SukoonCalmBackdropV16, SukoonCalmBackdropPresetV16,
SukoonSeedGlassSurface, SukoonSeedGlassTokensV16,
SukoonIslandScrollReactor, SukoonIslandScrollLogicV16,
SukoonLightGlassAuto, SukoonLightGlassPolicyV16,
SukoonAdaptiveGlassSurfaceV16.
Kits: SukoonGlassTravelKit/App, SukoonGlassFoodKit/App,
SukoonGlassCameraKit/App, SukoonGlassMapsKit/App (+ models).
Studio: SukoonIslandStudioV5, SukoonIslandRecipe,
SukoonRefractionPreview, SukoonRefractionRecipe, SukoonStudioV16.


## v24 additions
Delivery/evening: SukoonDeliveryPredictor, SukoonDeliveryWindowV24,
SukoonDeliveryDecisionV24, SukoonIncomingNotificationV24,
SukoonQuietHoursV24, SukoonEveningSummary, SukoonEveningSummaryCard,
SukoonUnlockReadSession, SukoonUnlockReadIslandV24,
SukoonQuickReply, SukoonQuickReplyLearner, SukoonIslandQuickReplyBar.
Music: SukoonLyricTranslation, SukoonBilingualLyricsView,
SukoonDuetLine, SukoonDuetLyricsView, SukoonDuetScorer,
SukoonSkipLearner, SukoonSkipLearningPanel.
Live/bundle: SukoonDeliveryLive, SukoonWorkoutLive,
SukoonCookingTimerLive (+ Pill/IslandCard widgets),
SukoonLiveShareLink, SukoonPngIconGenerator, SukoonPngIconManifest,
SukoonPngIconPreview, SukoonManifestMergeChecker,
SukoonManifestCheckCard. See docs/V24.md (ref: v26.0.0).

## v25
Delivery: SukoonDeliveryExplanation, SukoonDeliveryFactorV25,
SukoonDeliveryExplainCard, SukoonDeliveryCorrectionLearner,
SukoonCorrectedDecisionV25. Night: SukoonNightContinuity,
SukoonSleepLive, SukoonSleepLivePill, SukoonSleepLiveIslandCard.
Replies: SukoonConversationReplyEngine, SukoonReplyTemplateStore,
SukoonConversationReplyIslandBar. Music: SukoonLyricsAlignmentEditor,
SukoonLyricsAlignmentEditorView, SukoonRemoteDuetSession,
SukoonRemoteDuetCard, SukoonWeeklyTasteProfile, SukoonWeeklyTasteCard.
Live: SukoonMapEtaLive, SukoonHeartRateLive, SukoonCookingVoiceLive
(+ Pill/Card widgets). Bundle: SukoonProjectPackageBuilder,
SukoonProjectPackage, SukoonZipWriter, SukoonManifestPatcher,
SukoonBundleStudioCard. See docs/V25.md (ref: v26.0.0).
