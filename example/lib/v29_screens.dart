import 'package:sukoon_ui/sukoon_ui.dart';
// Direct src import so this demo compiles before the coordinator adds
// the v29 export to lib/sukoon_ui.dart; afterwards both paths name
// the same library, so there is no conflict, and the coordinator may
// drop this import (and the ignore) once the export lands.

// Sukoon UI v29 demo (part A) — remaining legacy sub-screens.
//
// v27 rebuilt the legacy hubs, v28 recomposed wallet/agent/kits
// sub-screens. This hub links the last fourteen demo-reachable
// legacy compositions — settings, profile, search, store — now
// recomposed to the same ledger standard (light index, dark index,
// one row per family, each screen in light and dark).
//
// Solid surfaces, glass only in the island pill, one sage accent,
// gold seed micro only, Arabic body line-height 1.8, no
// letter-spacing on Arabic. Demo is a catalog; the library is the
// product.
//
// Coordinator hook: V29HubScreen(extraTiles: [...]) appends your
// rows (other v29 features) under a «باقي إصدار ٢٩» rule, after the
// sub-screen rows built here. Pass SukoonLedgerRowV28 rows (or any
// widget) that push their own screens; with no extraTiles the hub
// shows only what this file builds — no placeholder rows.

void _push(BuildContext context, String title, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        extendBody: true,
        appBar: AppBar(title: Text(title)),
        body: screen,
      ),
    ),
  );
}

/// One recomposed remaining sub-screen as a demo page. The primary
/// action confirms itself in a snackbar, like the v28 demo.
class V29RemainingScreenPage extends StatelessWidget {
  const V29RemainingScreenPage({
    super.key,
    required this.data,
    this.dark = false,
  });

  final SukoonRemainingSubScreenDataV29 data;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SukoonRemainingSubScreenV29(
      data: data,
      dark: dark,
      onPrimaryAction: () =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(data.primaryActionAr))),
    );
  }
}

/// Index of the fourteen recomposed screens as a demo page; tapping
/// a row pushes that screen in the same light/dark variant. Pass
/// [group] for one family only.
class V29RemainingIndexScreen extends StatelessWidget {
  const V29RemainingIndexScreen({super.key, this.dark = false, this.group});

  final bool dark;
  final SukoonRemainingGroupV29? group;

  @override
  Widget build(BuildContext context) {
    return SukoonRemainingSubIndexV29(
      dark: dark,
      group: group,
      onOpen: (SukoonRemainingSubScreenDataV29 screen) => _push(
        context,
        screen.titleAr,
        V29RemainingScreenPage(data: screen, dark: dark),
      ),
    );
  }
}

/// Demo entry for v29 part A, and the v29 hub the coordinator
/// extends: index of the fourteen recomposed remaining sub-screens
/// (light and dark), one row per family, then [extraTiles].
class V29HubScreen extends StatelessWidget {
  const V29HubScreen({super.key, this.extraTiles = const <Widget>[]});

  /// Rows for other v29 features, appended after this file's
  /// sub-screen rows under a «باقي إصدار ٢٩» rule. Empty by default:
  /// the hub then links only screens that exist in this file.
  final List<Widget> extraTiles;

  @override
  Widget build(BuildContext context) {
    const SukoonV28Palette palette = SukoonV28Palette.light;
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr:
                  'v29 — آخر ١٤ شاشة قديمة اتعاد تكوينها، '
                  '${SukoonRemainingSubScreensV29.totalBefore} ← '
                  '${SukoonRemainingSubScreensV29.totalAfter}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٢٩ · الشاشات الباقية',
              title: '١٤ شاشة: إعدادات وملف وبحث ومتجر، دفتر مش كروت',
              lede:
                  'اللي فضل بعد مراكز v27 وشاشات v28 الفرعية. '
                  'كل شاشة بدرجتها قبل وبعد، فاتحة وداكنة.',
              numeral: '29',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'درجات الشاشات الـ١٤ قبل / بعد',
              value:
                  '${SukoonRemainingSubScreensV29.totalBefore} ← '
                  '${SukoonRemainingSubScreensV29.totalAfter}',
              caption:
                  'من ${sukoonRemainingSubScreensV29.length * 30} — '
                  'أكبر إصلاح: رئيسية المتجر ١١ ← ٢',
              palette: palette,
              onTap: () => _push(
                context,
                'فهرس الشاشات الباقية',
                const V29RemainingIndexScreen(),
              ),
            ),
            const SizedBox(height: 28),
            _navRow(
              context,
              '01',
              'فهرس الشاشات الـ١٤ — فاتح',
              '١٤ شاشة',
              'إعدادات ٤، ملف ٣، بحث ٣، متجر ٤ — اضغط أي سطر',
              const V29RemainingIndexScreen(),
            ),
            _navRow(
              context,
              '02',
              'فهرس الشاشات الـ١٤ — داكن',
              'أرضية صلبة',
              'نفس البيانات، sage مرفوع لدرجة تقرأ',
              const V29RemainingIndexScreen(dark: true),
            ),
            for (int i = 0; i < SukoonRemainingGroupV29.values.length; i++)
              _groupRow(context, i, SukoonRemainingGroupV29.values[i]),
            if (extraTiles.isNotEmpty) ...<Widget>[
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Text(
                    'باقي إصدار ٢٩',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(height: 1, color: palette.hairline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...extraTiles,
            ],
          ],
        ),
      ),
    );
  }

  Widget _groupRow(BuildContext context, int i, SukoonRemainingGroupV29 group) {
    final List<SukoonRemainingSubScreenDataV29> screens =
        SukoonRemainingSubScreensV29.byGroup(group);
    final int before = screens.fold<int>(
      0,
      (int sum, SukoonRemainingSubScreenDataV29 s) => sum + s.scoreBefore,
    );
    final int after = screens.fold<int>(
      0,
      (int sum, SukoonRemainingSubScreenDataV29 s) => sum + s.scoreAfter,
    );
    return _navRow(
      context,
      '${i + 3}'.padLeft(2, '0'),
      '${group.labelAr} — ${screens.length} شاشات',
      '$before ← $after /${screens.length * 30}',
      group.noteAr,
      V29RemainingIndexScreen(group: group),
      last: i == SukoonRemainingGroupV29.values.length - 1,
    );
  }

  Widget _navRow(
    BuildContext context,
    String index,
    String label,
    String value,
    String note,
    Widget screen, {
    bool last = false,
  }) {
    return SukoonLedgerRowV28(
      index: index,
      label: label,
      value: value,
      note: note,
      showHairline: !last,
      onTap: () => _push(context, label, screen),
    );
  }
}
