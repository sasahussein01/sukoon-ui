import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v28 demo (part A) — legacy sub-screens recomposed +
// dark archive.
//
// v27 rebuilt the sixteen legacy hubs; the sub-screens underneath
// (wallet send/earn/transactions/asset, agent thread/model/history/
// settings, music/health/travel/food kits) still had their era's
// equal tiles, glass bubbles and gradient squares. This hub links
// the twelve recompositions (light index, each screen in light and
// dark) and the dark archive index with its measured contrast table.
//
// Solid surfaces, glass only in the island pill, one sage accent,
// gold seed micro only, Arabic body line-height 1.8, no
// letter-spacing on Arabic. Demo is a catalog; the library is the
// product. Coordinator: export SukoonV28SubHubScreen from the demo
// hub and add the two v28 library files to lib/sukoon_ui.dart.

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

/// Demo entry for v28 part A: index of the twelve recomposed legacy
/// sub-screens, their dark variants, and the dark archive.
class SukoonV28SubHubScreen extends StatelessWidget {
  const SukoonV28SubHubScreen({super.key});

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
                  'v28 — شاشات فرعية قديمة اتعاد تكوينها، '
                  '${SukoonLegacySubScreensV28.totalBefore} ← '
                  '${SukoonLegacySubScreensV28.totalAfter}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٢٨ · ضد السلوب تحت المراكز',
              title: '١٢ شاشة فرعية: بطل برقم، ودفتر، وأرضية داكنة معايرة',
              lede:
                  'محفظة ووكيل وكيتس — اللي v27 سابه تحت المراكز. '
                  'كل شاشة بدرجتها قبل وبعد، فاتحة وداكنة.',
              numeral: '28',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'درجات الشاشات الـ١٢ قبل / بعد',
              value:
                  '${SukoonLegacySubScreensV28.totalBefore} ← '
                  '${SukoonLegacySubScreensV28.totalAfter}',
              caption:
                  'من ${sukoonLegacySubScreensV28.length * 30} — '
                  'أكبر إصلاح: موسيقى ١١ ← ٢',
              palette: palette,
              onTap: () => _push(
                context,
                'فهرس الشاشات الفرعية',
                _indexScreen(context, dark: false),
              ),
            ),
            const SizedBox(height: 28),
            _navRow(
              context,
              '01',
              'فهرس الشاشات الـ١٢ — فاتح',
              '١٢ شاشة',
              'محفظة ٤، وكيل ٤، كيتس ٤ — اضغط أي سطر',
              _indexScreen(context, dark: false),
            ),
            _navRow(
              context,
              '02',
              'فهرس الشاشات الـ١٢ — داكن',
              'أرضية صلبة',
              'نفس البيانات، sage مرفوع لدرجة تقرأ',
              _indexScreen(context, dark: true),
            ),
            _navRow(
              context,
              '03',
              'الأرشيف الداكن v11–v26',
              '${SukoonArchiveDarkV28.totalBefore} ← '
                  '${SukoonArchiveDarkV28.totalAfter}',
              '١٦ مركزًا من بيانات v27، وجدول تباين مقاس',
              SukoonArchiveDarkScreenV28(
                onOpen: (SukoonArchiveHubData hub) => _push(
                  context,
                  'أرشيف v${hub.version} داكن',
                  SukoonArchiveHubDarkV28(data: hub),
                ),
              ),
              last: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _indexScreen(BuildContext context, {required bool dark}) {
    return SukoonLegacySubIndexV28(
      dark: dark,
      onOpen: (SukoonLegacySubScreenDataV28 screen) => _push(
        context,
        screen.titleAr,
        SukoonLegacySubScreenV28(
          data: screen,
          dark: dark,
          onPrimaryAction: () => ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(screen.primaryActionAr))),
        ),
      ),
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
