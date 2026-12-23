# وصفات شاشات جاهزة — Recipes

شاشات كاملة قابلة للنسخ واللصق، مبنية بويدجت Material 3 ومكوّنات سكون من
استيراد واحد. عدّل النصوص والبيانات لتناسب تطبيقك.

```dart
import 'package:sukoon_ui/sukoon_ui.dart';
```

المحتوى: [تسجيل الدخول](#١-تسجيل-الدخول) · [الإعدادات](#٢-الإعدادات) ·
[مشغّل الموسيقى](#٣-مشغّل-الموسيقى) · [المحادثة](#٤-المحادثة) ·
[المحفظة](#٥-المحفظة) · [التعريف بالتطبيق](#٦-التعريف-بالتطبيق-onboarding)

---

## ١) تسجيل الدخول

```dart
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 1)); // نداء API هنا
    if (!mounted) return;
    setState(() => _loading = false);
    SukoonIsland.success(context, title: 'أهلًا بعودتك 🌿');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: SukoonGradientMesh()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(SukoonSpacing.lg),
              children: [
                const SizedBox(height: SukoonSpacing.xl),
                const SukoonSeedDot(size: 18, pulsing: true),
                const SizedBox(height: SukoonSpacing.md),
                Text('أهلًا بك في سكون',
                    style: context.textTheme.headlineMedium),
                const SizedBox(height: SukoonSpacing.sm),
                Text('سجّل الدخول لمتابعة يومك بهدوء.',
                    style: context.textTheme.bodyLarge),
                const SizedBox(height: SukoonSpacing.xl),
                const TextField(
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    prefixIcon: Icon(Icons.mail_rounded),
                  ),
                ),
                const SizedBox(height: SukoonSpacing.md),
                const TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'كلمة المرور',
                    prefixIcon: Icon(Icons.lock_rounded),
                  ),
                ),
                const SizedBox(height: SukoonSpacing.lg),
                FilledButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SukoonSeedLoader(size: 22)
                      : const Text('تسجيل الدخول'),
                ),
                const SizedBox(height: SukoonSpacing.md),
                SukoonGlassButton(
                  onPressed: () {},
                  child: const Text('إنشاء حساب جديد'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

## ٢) الإعدادات

![الإعدادات](assets/07-settings.png)

```dart
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  SukoonPreset _preset = SukoonPreset.sukoon;
  bool _dark = false;
  bool _notifications = true;
  bool _sounds = false;
  double _volume = 0.6;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const SukoonScrollPhysics(),
        slivers: [
          const SukoonLargeTitleAppBar(title: 'الإعدادات'),
          SliverList.list(
            children: [
              SukoonGroupedList(
                header: 'المظهر',
                children: [
                  SukoonPresetPicker(
                    value: _preset,
                    onChanged: (p) => setState(() => _preset = p),
                  ),
                  SukoonToggleTile(
                    title: 'الوضع الليلي',
                    value: _dark,
                    onChanged: (v) => setState(() => _dark = v),
                  ),
                ],
              ),
              SukoonGroupedList(
                header: 'التنبيهات والصوت',
                children: [
                  SukoonToggleTile(
                    title: 'الإشعارات',
                    subtitle: 'تنبيهات فورية عند وصول جديد',
                    value: _notifications,
                    onChanged: (v) => setState(() => _notifications = v),
                  ),
                  SukoonToggleTile(
                    title: 'أصوات الواجهة',
                    value: _sounds,
                    onChanged: (v) {
                      setState(() => _sounds = v);
                      SukoonSounds.instance.enabled = v;
                    },
                  ),
                  SukoonSliderTile(
                    title: 'مستوى الصوت',
                    value: _volume,
                    onChanged: (v) {
                      setState(() => _volume = v);
                      SukoonSounds.instance.volume = v;
                    },
                  ),
                ],
              ),
              SukoonGroupedList(
                header: 'عام',
                children: [
                  SukoonSettingsTile(
                    icon: Icons.language_rounded,
                    title: 'اللغة',
                    trailing: Text('العربية'),
                    onTap: () {},
                  ),
                  SukoonSettingsTile(
                    icon: Icons.info_rounded,
                    title: 'عن التطبيق',
                    trailing: Text('3.0.0'),
                    onTap: () {},
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

> اربط `_preset` و`_dark` بحالة التطبيق العليا ومرّرهما إلى `SukoonApp`
> ليتبدل التطبيق كله فورًا (راجع [GETTING_STARTED.md](GETTING_STARTED.md)).

## ٣) مشغّل الموسيقى

![الموسيقى](assets/05-music.png)

```dart
class MusicScreen extends StatefulWidget {
  const MusicScreen({super.key});
  @override
  State<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends State<MusicScreen> {
  bool _playing = true;
  double _progress = 0.35;
  double _volume = 0.7;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الآن يُشغَّل')),
      body: Stack(
        children: [
          const Positioned.fill(child: SukoonGradientMesh()),
          Padding(
            padding: const EdgeInsets.all(SukoonSpacing.lg),
            child: Column(
              children: [
                const Spacer(),
                SukoonGlassCard(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Icon(
                      Icons.album_rounded,
                      size: 120,
                      color: context.colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: SukoonSpacing.lg),
                Text('ليلة هادئة', style: context.textTheme.headlineSmall),
                Text('فرقة سكون', style: context.textTheme.bodyMedium),
                const SizedBox(height: SukoonSpacing.lg),
                Slider(
                  value: _progress,
                  onChanged: (v) => setState(() => _progress = v),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SukoonGlassIconButton(
                      icon: Icons.skip_previous_rounded,
                      onPressed: () {},
                    ),
                    const SizedBox(width: SukoonSpacing.md),
                    FilledButton(
                      onPressed: () {
                        setState(() => _playing = !_playing);
                        SukoonIsland.music(
                          context,
                          title: 'ليلة هادئة',
                          artist: 'فرقة سكون',
                          isPlaying: _playing,
                          onPlayPause: () {},
                          onNext: () {},
                        );
                      },
                      child: Icon(_playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded),
                    ),
                    const SizedBox(width: SukoonSpacing.md),
                    SukoonGlassIconButton(
                      icon: Icons.skip_next_rounded,
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: SukoonSpacing.md),
                SukoonSliderTile(
                  title: 'الصوت',
                  value: _volume,
                  onChanged: (v) => setState(() => _volume = v),
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

## ٤) المحادثة

```dart
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final messages = <(String, bool)>[
      ('أهلًا! جرّبت تطبيق سكون الجديد؟', false),
      ('نعم! الجزيرة العائمة رائعة 🌿', true),
      ('والثيمات؟ أنا على ocean الآن', false),
      ('أنا مخلص للأخضر الجوهري', true),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: SukoonAvatar(name: 'سارة', online: true),
          title: Text('سارة'),
          subtitle: Text('متصلة الآن'),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              physics: const SukoonScrollPhysics(),
              padding: const EdgeInsets.all(SukoonSpacing.md),
              itemCount: messages.length,
              itemBuilder: (context, i) {
                final (text, mine) = messages[i];
                return Align(
                  alignment:
                      mine ? Alignment.centerLeft : Alignment.centerRight,
                  child: SukoonContextMenu(
                    actions: [
                      SukoonContextAction(
                        icon: Icons.reply_rounded,
                        label: 'رد',
                        onPressed: () {},
                      ),
                      SukoonContextAction(
                        icon: Icons.favorite_rounded,
                        label: 'إعجاب',
                        onPressed: () => SukoonIsland.show(
                          context,
                          icon: Icons.favorite_rounded,
                          title: 'أعجبتك الرسالة',
                        ),
                      ),
                    ],
                    child: Container(
                      margin: const EdgeInsets.only(bottom: SukoonSpacing.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.md,
                        vertical: SukoonSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: mine
                            ? context.colors.primary
                            : context.colors.surfaceContainer,
                        borderRadius: SukoonRadius.petal,
                      ),
                      child: Text(
                        text,
                        style: TextStyle(
                          color: mine
                              ? context.colors.onPrimary
                              : context.colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(SukoonSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'اكتب رسالة…',
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.mic_rounded),
                          onPressed: () =>
                              SukoonIsland.recording(context),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: SukoonSpacing.sm),
                  SukoonGlassIconButton(
                    icon: Icons.send_rounded,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

## ٥) المحفظة

```dart
class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المحفظة')),
      body: SukoonPullRefresh(
        onRefresh: () async =>
            Future<void>.delayed(const Duration(seconds: 1)),
        child: ListView(
          physics: const SukoonScrollPhysics(),
          padding: const EdgeInsets.all(SukoonSpacing.lg),
          children: [
            SukoonGlassCard(
              child: Padding(
                padding: const EdgeInsets.all(SukoonSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('الرصيد الحالي'),
                    SukoonAnimatedCounter(
                      value: 48200,
                      suffix: ' ج.م',
                    ),
                    const SizedBox(height: SukoonSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.arrow_upward_rounded),
                            label: const Text('إرسال'),
                          ),
                        ),
                        const SizedBox(width: SukoonSpacing.sm),
                        Expanded(
                          child: SukoonGlassButton(
                            onPressed: () {},
                            child: const Text('طلب'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: SukoonSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: SukoonStatCard(
                    title: 'دخل هذا الشهر',
                    value: '١٢٬٤٠٠',
                    delta: '+٨٪',
                    sparkline: const [3, 5, 4, 8, 7, 11],
                  ),
                ),
                const SizedBox(width: SukoonSpacing.md),
                Expanded(
                  child: SukoonStatCard(
                    title: 'المصروفات',
                    value: '٥٬٩٠٠',
                    delta: '-٣٪',
                    sparkline: const [8, 7, 9, 6, 5, 4],
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.lg),
            const SukoonSectionHeader(title: 'آخر العمليات'),
            SukoonSwipeAction(
              actions: [
                SukoonSwipeActionItem(
                  icon: Icons.receipt_long_rounded,
                  label: 'إيصال',
                  onPressed: () {},
                ),
              ],
              child: const ListTile(
                leading: SukoonAvatar(name: 'أحمد'),
                title: Text('تحويل إلى أحمد'),
                subtitle: Text('اليوم ٩:٤١ ص'),
                trailing: Text('-٥٠٠ ج.م'),
              ),
            ),
            const ListTile(
              leading: Icon(Icons.shopping_bag_rounded),
              title: Text('متجر سكون'),
              subtitle: Text('أمس ٦:١٢ م'),
              trailing: Text('-١٬٢٥٠ ج.م'),
            ),
          ],
        ),
      ),
    );
  }
}
```

## ٦) التعريف بالتطبيق (Onboarding)

```dart
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _page = 0;
  final _pages = const [
    ('هدوء يُرى ويُلمَس', 'واجهات حجرية دافئة بزاوية بتلة مميزة.'),
    ('جزيرة حية', 'تنبيهاتك وأنشطتك في كبسولة زجاجية عائمة.'),
    ('عربي أولًا', 'RTL كامل وخط عربي جميل من أول سطر.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: SukoonGradientMesh()),
          SafeArea(
            child: Column(
              children: [
                const Spacer(),
                const SukoonOnboardingAnimation(size: 220),
                const SizedBox(height: SukoonSpacing.lg),
                SizedBox(
                  height: 140,
                  child: SukoonCarousel(
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SukoonSpacing.lg,
                      ),
                      child: Column(
                        children: [
                          Text(_pages[i].$1,
                              style: context.textTheme.headlineSmall,
                              textAlign: TextAlign.center),
                          const SizedBox(height: SukoonSpacing.sm),
                          Text(_pages[i].$2,
                              style: context.textTheme.bodyLarge,
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  ),
                ),
                SukoonPageDots(count: _pages.length, currentIndex: _page),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(SukoonSpacing.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (_page == _pages.length - 1) {
                          SukoonConfetti.burst(context);
                          // انتقل إلى الشاشة الرئيسية هنا
                        }
                      },
                      child: Text(
                          _page == _pages.length - 1 ? 'ابدأ الآن' : 'التالي'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```
