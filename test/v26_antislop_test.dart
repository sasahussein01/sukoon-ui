import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/src/sukoon/v26/sukoon_anti_slop_v26.dart';

void main() {
  group('SukoonSlopAudit fixtures', () {
    test('v14 home pattern fails with equal-cards critical', () {
      final SukoonSlopAuditResult r = SukoonSlopAudit.check(
        SukoonSlopAudit.slopFixtureV14Home,
      );
      expect(r.passed, isFalse);
      expect(r.needsRedesign, isTrue);
      expect(r.totalPoints, greaterThanOrEqualTo(6));
      expect(r.items, hasLength(15));
      expect(
        r.items.every((SukoonSlopItem i) => i.points >= 0 && i.points <= 2),
        isTrue,
      );
      expect(
        r.findings.map((SukoonSlopFinding f) => f.ruleId),
        containsAll(<String>[
          'R1-uniform-spacing',
          'R3-equal-cards',
          'R4-identical-radius',
          'R2-flat-type',
          'R6-vague-copy',
          'R8-centered-everything',
          'R9-gradient-blobs',
          'R7-default-shadows',
        ]),
      );
      expect(r.summaryAr, contains('${r.totalPoints}'));
    });

    test('v26 flagship fixture passes clean', () {
      final SukoonSlopAuditResult r = SukoonSlopAudit.check(
        SukoonSlopAudit.flagshipFixtureV26,
      );
      expect(r.totalPoints, 0);
      expect(r.score, 100);
      expect(r.findings, isEmpty);
      expect(r.passed, isTrue);
      expect(r.gradeAr, contains('نظيفة'));
    });
  });

  group('uniformity detection', () {
    test('identical values are uniform, varied rhythm is not', () {
      expect(SukoonSlopAudit.isUniform(<double>[16, 16, 16, 16]), isTrue);
      expect(SukoonSlopAudit.isUniform(<double>[28, 10, 18, 8, 24]), isFalse);
      expect(
        SukoonSlopAudit.isUniform(<double>[16, 16]),
        isFalse,
        reason: 'two equal gaps are a system, not a template',
      );
      expect(SukoonSlopAudit.isUniform(<double>[100, 102, 98]), isTrue);
    });
  });

  group('emoji detection', () {
    test('flags pictographs, never Arabic copy or digits', () {
      expect(SukoonSlopAudit.containsEmoji('محفظتك 🔥'), isTrue);
      expect(SukoonSlopAudit.containsEmoji('✨ تجربة'), isTrue);
      expect(SukoonSlopAudit.containsEmoji('٤٨٬٢٥٠ ج.م — ٩٪'), isFalse);
      expect(SukoonSlopAudit.containsEmoji('الإيجار الخميس ٩ صباحًا'), isFalse);
    });

    test('emoji in copy is a critical finding', () {
      final SukoonSlopAuditResult r = SukoonSlopAudit.check(
        const SukoonSlopAuditInput(
          copyLines: <String>['رصيدك 💰 اليوم', 'حوّل 🚀 الآن'],
        ),
      );
      expect(r.items[3].points, 2, reason: 'pervasive emoji icons');
      expect(r.findings.single.ruleId, 'R5-emoji-icons');
      expect(r.findings.single.severity, SukoonSlopSeverity.critical);
    });
  });

  group('vague copy', () {
    test('generic Arabic phrases are flagged with the phrase as evidence', () {
      final SukoonSlopAuditResult r = SukoonSlopAudit.check(
        const SukoonSlopAuditInput(
          copyLines: <String>[
            'مرحبًا بك في محفظتك',
            'كل ما تحتاجه في مكان واحد',
          ],
        ),
      );
      final SukoonSlopFinding f = r.findings.firstWhere(
        (SukoonSlopFinding f) => f.ruleId == 'R6-vague-copy',
      );
      expect(f.evidence, contains('مرحبًا بك'));
    });

    test('specific copy with numbers is not flagged', () {
      final SukoonSlopAuditResult r = SukoonSlopAudit.check(
        const SukoonSlopAuditInput(
          copyLines: <String>[
            '٤٨٬٢٥٠ ج.م — منها ٩٬٠٠٠ إيجار الخميس',
            'راتب الشهر وصل اليوم ٩ صباحًا',
            'متجر النور −٨٤٠ ج.م',
            'عمر خالد +٢٬٥٠٠ ج.م',
          ],
        ),
      );
      expect(r.findings, isEmpty);
    });

    test('every vague phrase has a specific replacement example', () {
      expect(SukoonSlopAudit.copyFixesAr.length, greaterThanOrEqualTo(4));
      for (final String fix in SukoonSlopAudit.copyFixesAr.values) {
        expect(fix.contains(RegExp(r'[0-9٠-٩]')), isTrue, reason: fix);
        expect(SukoonSlopAudit.containsEmoji(fix), isFalse, reason: fix);
      }
    });
  });

  group('15-item model (design-director-pro audit.md)', () {
    test('functional glass is exempt, decorative glass is not', () {
      final SukoonSlopAuditResult functional = SukoonSlopAudit.check(
        const SukoonSlopAuditInput(functionalGlassCount: 3),
      );
      expect(functional.items[2].points, 0);
      final SukoonSlopAuditResult decorative = SukoonSlopAudit.check(
        const SukoonSlopAuditInput(decorativeGlassCount: 3),
      );
      expect(decorative.items[2].points, 2);
    });

    test('letter-spaced Arabic + cramped line-height = RTL item 2', () {
      final SukoonSlopAuditResult r = SukoonSlopAudit.check(
        const SukoonSlopAuditInput(
          arabicLetterSpaced: true,
          bodyLineHeight: 1.4,
        ),
      );
      expect(r.items[14].number, 15);
      expect(r.items[14].points, 2);
    });

    test('off-grid spacing scores item 11; 4px rhythm does not', () {
      expect(
        SukoonSlopAudit.check(
          const SukoonSlopAuditInput(spacings: <double>[13, 27, 9]),
        ).items[10].points,
        greaterThan(0),
      );
      expect(
        SukoonSlopAudit.check(
          const SukoonSlopAuditInput(spacings: <double>[28, 12, 20, 8]),
        ).items[10].points,
        0,
      );
    });

    test('total >= 6 needs redesign, <= 5 passes the gate', () {
      final SukoonSlopAuditResult r = SukoonSlopAudit.check(
        const SukoonSlopAuditInput(
          purpleGradientCount: 2,
          gradientTextCount: 2,
          decorativeGlassCount: 2,
        ),
      );
      expect(r.totalPoints, 6);
      expect(r.needsRedesign, isTrue);
      expect(r.passed, isFalse);
      expect(SukoonSlopAudit.fixOrderAr, hasLength(6));
    });
  });

  group('type scale', () {
    test('has real contrast: display/eyebrow span at least 3.5x', () {
      expect(SukoonTypeScaleV26.spanRatio, greaterThanOrEqualTo(3.5));
      final List<double> s = SukoonTypeScaleV26.sizes;
      for (int i = 1; i < s.length; i++) {
        expect(s[i], lessThan(s[i - 1]), reason: 'strictly descending');
      }
    });
  });

  group('widgets render (RTL, no emoji)', () {
    testWidgets('editorial header + asymmetric tiles + ledger row', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: Column(
              children: <Widget>[
                SukoonEditorialHeader(
                  eyebrow: 'المحفظة · الثلاثاء ٢٦',
                  title: '٤٨٬٢٥٠ ج.م، منها ٩٬٠٠٠ للإيجار',
                  lede: 'راتب الشهر وصل اليوم ٩ صباحًا.',
                  numeral: '٠١',
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 5,
                      child: SukoonAsymmetricTile(
                        span: SukoonTileSpan.wide,
                        label: 'متاح للتحويل الآن',
                        value: '٣٩٬٢٥٠',
                        dark: true,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: SukoonAsymmetricTile(
                        span: SukoonTileSpan.compact,
                        label: 'خطوات اليوم',
                        value: '٨٬٤٢٠',
                      ),
                    ),
                  ],
                ),
                SukoonSpecimenRow(
                  index: '٠١',
                  label: 'متجر النور',
                  note: 'اليوم · تسوق',
                  value: '−٨٤٠',
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.text('٤٨٬٢٥٠ ج.م، منها ٩٬٠٠٠ للإيجار'), findsOneWidget);
      expect(find.text('−٨٤٠'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('before/after card toggles', (WidgetTester tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: MediaQuery(
            data: MediaQueryData(size: Size(390, 844)),
            child: SukoonBeforeAfterCard(
              before: Text('قبل'),
              after: Text('بعد'),
              rationaleAr: 'سبب محدد واحد.',
            ),
          ),
        ),
      );
      expect(find.text('بعد'), findsWidgets);
      await tester.tap(find.text('قبل — قالب عام'));
      await tester.pumpAndSettle();
      expect(find.text('قبل'), findsWidgets);
    });
  });
}
