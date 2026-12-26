// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// Sukoon UI v28 (part A) — the v27 archive hubs, in the dark.
///
/// v27 rebuilt all sixteen legacy hubs (v11–v26) as editorial ledgers,
/// but only on the light ground: `SukoonArchiveHubScreenV27` paints no
/// background of its own and its rows/tiles take the host's surface.
/// On a dark host that meant cream text assumptions meeting whatever
/// the host happened to paint — exactly the contrast failure the
/// anti-slop audit item 13 exists to catch.
///
/// This file is the dark variant, done as calibration rather than
/// inversion:
///
///  * It reuses the v27 data verbatim ([sukoonArchiveHubsV27]) — same
///    heroes, same ledger rows, same before/after scores. Nothing is
///    re-authored, so light and dark can never drift apart.
///  * It paints its own solid dark ground
///    ([SukoonV28Palette.darkPalette]) and composes with the v28
///    header/hero/ledger widgets, so the contrast ratios in
///    [sukoonArchiveDarkContrastV28] describe the exact colours on
///    screen: ink, muted, and the lifted sage accent all clear 4.5:1
///    on both the background and the hero surface; the island stays
///    near-black, a separate functional surface, with cream text.
///  * Identity holds in the dark: solid surfaces, glass only in the
///    island pill, one sage accent, gold seed as a micro shape, no
///    glow to "make dark mode pop", Arabic body line-height 1.8 and
///    no letter-spacing on Arabic.
library;

import 'package:flutter/widgets.dart';

import '../v26/sukoon_anti_slop_v26.dart';
import '../v27/sukoon_archive_hub_v27.dart';
import 'sukoon_legacy_subscreens_v28.dart';

/// Version stamp for the v28 dark archive.
const String sukoonArchiveDarkV28Version = '28.0.0';

/// The dark archive's data: the v27 hubs, unchanged and in v27 order
/// (newest first). Exposed under a v28 name so callers do not need to
/// know the dark screen is a re-grounding of v27 data — but it is the
/// same list object, not a copy.
const List<SukoonArchiveHubData> sukoonArchiveDarkHubsV28 =
    sukoonArchiveHubsV27;

/// The palette the dark archive paints with.
const SukoonV28Palette sukoonArchiveDarkPaletteV28 =
    SukoonV28Palette.darkPalette;

/// Totals and lookup over the dark archive (same numbers as v27:
/// 127 ← 33 of 480 at the time of writing, computed live here).
abstract final class SukoonArchiveDarkV28 {
  static List<SukoonArchiveHubData> get hubs => sukoonArchiveDarkHubsV28;

  static SukoonArchiveHubData? byVersion(int version) =>
      sukoonArchiveHubV27(version);

  static int get totalBefore => sukoonArchiveDarkHubsV28.fold<int>(
    0,
    (int sum, SukoonArchiveHubData h) => sum + h.scoreBefore,
  );

  static int get totalAfter => sukoonArchiveDarkHubsV28.fold<int>(
    0,
    (int sum, SukoonArchiveHubData h) => sum + h.scoreAfter,
  );

  /// Ship gate across the archive: every hub after ≤ 5.
  static bool get allPassShipGate => sukoonArchiveDarkHubsV28.every(
    (SukoonArchiveHubData h) => h.scoreAfter <= 5,
  );
}

/// One measured text pairing of the dark palette.
@immutable
class SukoonContrastCheckV28 {
  const SukoonContrastCheckV28({
    required this.labelAr,
    required this.foreground,
    required this.background,
    required this.ratio,
  });

  final String labelAr;
  final Color foreground;
  final Color background;

  /// WCAG contrast ratio, computed from the two colours.
  final double ratio;

  /// Body-text gate from docs/ANTI_SLOP.md: ≥ 4.5:1.
  bool get passes => ratio >= 4.5;

  /// e.g. «حبر على خلفية — ١٤٫٢:١» with Latin digits for the ratio so
  /// it can be compared against tooling output.
  String get summaryAr =>
      '$labelAr — ${ratio.toStringAsFixed(1)}:1 ${passes ? 'ناجح' : 'ساقط'}';
}

/// Every text pairing the dark archive actually paints, measured.
/// Built from the palette (not hand-typed numbers) so a palette change
/// that breaks contrast breaks this list — and the tests reading it.
final List<SukoonContrastCheckV28> sukoonArchiveDarkContrastV28 =
    <SukoonContrastCheckV28>[
      _check(
        'حبر على خلفية داكنة',
        sukoonArchiveDarkPaletteV28.ink,
        sukoonArchiveDarkPaletteV28.background,
      ),
      _check(
        'نص ثانوي على خلفية داكنة',
        sukoonArchiveDarkPaletteV28.muted,
        sukoonArchiveDarkPaletteV28.background,
      ),
      _check(
        'مميز sage على خلفية داكنة',
        sukoonArchiveDarkPaletteV28.accent,
        sukoonArchiveDarkPaletteV28.background,
      ),
      _check(
        'حبر على سطح البطل',
        sukoonArchiveDarkPaletteV28.ink,
        sukoonArchiveDarkPaletteV28.surface,
      ),
      _check(
        'نص ثانوي على سطح البطل',
        sukoonArchiveDarkPaletteV28.muted,
        sukoonArchiveDarkPaletteV28.surface,
      ),
      _check(
        'نص الجزيرة على أسودها',
        sukoonArchiveDarkPaletteV28.onIsland,
        sukoonArchiveDarkPaletteV28.island,
      ),
      _check(
        'نص الزر الأساسي',
        sukoonArchiveDarkPaletteV28.buttonForeground,
        sukoonArchiveDarkPaletteV28.buttonBackground,
      ),
    ];

SukoonContrastCheckV28 _check(String labelAr, Color fg, Color bg) =>
    SukoonContrastCheckV28(
      labelAr: labelAr,
      foreground: fg,
      background: bg,
      ratio: SukoonV28Palette.contrastRatio(fg, bg),
    );

/// True when every measured dark pairing clears 4.5:1.
bool get sukoonArchiveDarkContrastPassesV28 =>
    sukoonArchiveDarkContrastV28.every((SukoonContrastCheckV28 c) => c.passes);

/// One archive hub on the dark ground: island pill with the hub's
/// score movement, editorial header, one hero tile, ledger rows, and
/// the audit line — the v27 composition, re-grounded and painted.
class SukoonArchiveHubDarkV28 extends StatelessWidget {
  const SukoonArchiveHubDarkV28({super.key, required this.data});

  final SukoonArchiveHubData data;

  @override
  Widget build(BuildContext context) {
    const SukoonV28Palette palette = sukoonArchiveDarkPaletteV28;
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr:
                  'أرشيف v${data.version} داكن — سلوب '
                  '${data.scoreBefore} ← ${data.scoreAfter} من ٣٠',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonEditorialHeaderV28(
              eyebrow: data.eyebrowAr,
              title: data.titleAr,
              lede: data.heroAr,
              numeral: '${data.version}',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'الرقم اللي يهم',
              value: data.heroValue,
              caption: data.heroCaptionAr,
              palette: palette,
            ),
            const SizedBox(height: 28),
            for (int i = 0; i < data.rows.length; i++)
              SukoonLedgerRowV28(
                index: '${i + 1}'.padLeft(2, '0'),
                label: data.rows[i].label,
                value: data.rows[i].value,
                note: data.rows[i].note,
                palette: palette,
              ),
            const SizedBox(height: 20),
            SukoonLedgerRowV28(
              index: '00',
              label: 'درجة السلوب قبل / بعد',
              value: '${data.scoreBefore} ← ${data.scoreAfter} /30',
              note: data.mainFixAr,
              palette: palette,
              showHairline: false,
            ),
          ],
        ),
      ),
    );
  }
}

/// The dark archive index: all sixteen hubs as ledger rows on the dark
/// ground, hero is the archive's total score movement, and the
/// measured contrast table closes the screen — calibration shown, not
/// claimed. Tapping a hub row calls [onOpen] with its v27 data.
class SukoonArchiveDarkScreenV28 extends StatelessWidget {
  const SukoonArchiveDarkScreenV28({super.key, this.onOpen});

  /// Called with the tapped hub's data. Null = read-only index.
  final ValueChanged<SukoonArchiveHubData>? onOpen;

  @override
  Widget build(BuildContext context) {
    const SukoonV28Palette palette = sukoonArchiveDarkPaletteV28;
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr: 'الأرشيف الداكن — ١٦ مركزًا، تباين مقاس مش مدّعى',
              palette: palette,
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'أرشيف سكون · الوضع الداكن',
              title: '١٦ مركزًا على أرضية داكنة صلبة، بنفس دفتر v27',
              lede:
                  'نفس بيانات v27 حرفيًا — اللي اتغير الأرضية: '
                  'sage مرفوع لدرجة تقرأ، وثانوي باهت محسوب، '
                  'والجزيرة سوداء لوحدها.',
              numeral: '16',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'مجموع درجات السلوب قبل / بعد',
              value:
                  '${SukoonArchiveDarkV28.totalBefore} ← '
                  '${SukoonArchiveDarkV28.totalAfter}',
              caption:
                  'من ${sukoonArchiveDarkHubsV28.length * 30} — '
                  'وكل مركز بعد الإصلاح ٥ أو أقل من ٣٠',
              palette: palette,
            ),
            const SizedBox(height: 28),
            Row(
              children: <Widget>[
                Text('المراكز', style: SukoonTypeScaleV26.title(palette.ink)),
                const SizedBox(width: 12),
                Expanded(child: Container(height: 1, color: palette.hairline)),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'v26 لحد v11',
                    textAlign: TextAlign.end,
                    style: SukoonTypeScaleV26.caption(palette.muted)
                        .copyWith(height: 1.8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final SukoonArchiveHubData hub in sukoonArchiveDarkHubsV28)
              SukoonLedgerRowV28(
                index: '${hub.version}',
                label: hub.titleAr,
                value: '${hub.scoreBefore} ← ${hub.scoreAfter} /30',
                note: '${hub.heroValue} · ${hub.mainFixAr}',
                palette: palette,
                onTap: onOpen == null ? null : () => onOpen!(hub),
              ),
            const SizedBox(height: 28),
            Row(
              children: <Widget>[
                Text(
                  'تباين مقاس',
                  style: SukoonTypeScaleV26.title(palette.ink),
                ),
                const SizedBox(width: 12),
                Expanded(child: Container(height: 1, color: palette.hairline)),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'بوابة الجسم ٤٫٥:١',
                    textAlign: TextAlign.end,
                    style: SukoonTypeScaleV26.caption(palette.muted)
                        .copyWith(height: 1.8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < sukoonArchiveDarkContrastV28.length; i++)
              SukoonLedgerRowV28(
                index: '${i + 1}'.padLeft(2, '0'),
                label: sukoonArchiveDarkContrastV28[i].labelAr,
                value:
                    '${sukoonArchiveDarkContrastV28[i].ratio.toStringAsFixed(1)}:1',
                note: sukoonArchiveDarkContrastV28[i].passes
                    ? 'يعدي بوابة ٤٫٥:١'
                    : 'ساقط — لازم معايرة',
                palette: palette,
                showHairline: i != sukoonArchiveDarkContrastV28.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}
