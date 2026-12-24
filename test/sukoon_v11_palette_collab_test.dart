// Sukoon UI v11 — command palette / smart search + collaboration tests.
// Imports the new libraries directly (coordinator wires the exports).

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: SukoonLuxury.calmLight(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: child),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// Timed settle: presence typing pulse / simulated cursors repeat by
/// design, so pumpAndSettle would never return.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

const SukoonCollaborator _sara = SukoonCollaborator(
  id: 'sara',
  name: 'سارة الحربي',
  email: 'sara@example.com',
  role: SukoonShareRole.owner,
);
const SukoonCollaborator _omar = SukoonCollaborator(
  id: 'omar',
  name: 'عمر خالد',
  email: 'omar@example.com',
  status: SukoonPresenceState.typing,
  role: SukoonShareRole.editor,
);
const SukoonCollaborator _me = SukoonCollaborator(id: 'me', name: 'أنا');

void main() {
  group('fuzzy engine', () {
    test('Arabic normalization folds variants and strips diacritics', () {
      expect(SukoonFuzzy.normalize('مدرسة'), 'مدرسه');
      expect(SukoonFuzzy.normalize('على'), 'علي');
      expect(SukoonFuzzy.normalize('أحمد إبراهيم'), 'احمد ابراهيم');
      expect(SukoonFuzzy.normalize('مَدْرَسَةٌ'), 'مدرسه');
      expect(SukoonFuzzy.normalize('مــرحبا'), 'مرحبا');
      expect(SukoonFuzzy.normalize('  New   Doc '), 'new doc');
    });

    test('ة/ه, ي/ى and hamza variants match each other', () {
      expect(SukoonFuzzy.match('مدرسه', 'المدرسة الكبيرة'), isNotNull);
      expect(SukoonFuzzy.match('علي', 'على السطح'), isNotNull);
      expect(SukoonFuzzy.match('احمد', 'أحمد'), isNotNull);
      expect(SukoonFuzzy.match('ابراهيم', 'إبراهيم'), isNotNull);
    });

    test('scoring ranks prefix > word-start > substring > subsequence', () {
      final double prefix = SukoonFuzzy.match('بحث', 'بحث سريع')!.score;
      final double wordStart = SukoonFuzzy.match('بحث', 'أداة بحث')!.score;
      final double substring = SukoonFuzzy.match('بحث', 'البحثي')!.score;
      final double subsequence = SukoonFuzzy.match('بحث', 'باحث')!.score;
      expect(prefix, greaterThan(wordStart));
      expect(wordStart, greaterThan(substring));
      expect(substring, greaterThan(subsequence));
      expect(
        SukoonFuzzy.match('بحث', 'بحث سريع')!.kind,
        SukoonMatchKind.prefix,
      );
      expect(
        SukoonFuzzy.match('بحث', 'أداة بحث')!.kind,
        SukoonMatchKind.wordStart,
      );
      expect(
        SukoonFuzzy.match('بحث', 'باحث')!.kind,
        SukoonMatchKind.subsequence,
      );
    });

    test('highlight ranges map back to the original string', () {
      const String title = 'مَدْرَسَة النور';
      final SukoonFuzzyMatch m = SukoonFuzzy.match('مدرسه', title)!;
      expect(m.ranges, hasLength(1));
      final String highlighted = title.substring(
        m.ranges.first.start,
        m.ranges.first.end,
      );
      // The range covers the diacritic-bearing original letters.
      expect(SukoonFuzzy.normalize(highlighted), 'مدرسه');
    });

    test('no match returns null; empty query matches all', () {
      expect(SukoonFuzzy.match('xyz', 'بحث'), isNull);
      expect(SukoonFuzzy.match('', 'أي شيء')!.score, 0);
    });

    test('searchCommands sorts best-first and matches keywords', () {
      final List<SukoonCommand> commands = <SukoonCommand>[
        const SukoonCommand(id: 'a', titleAr: 'فتح المدرسة'),
        const SukoonCommand(id: 'b', titleAr: 'مدرسة جديدة'),
        const SukoonCommand(
          id: 'c',
          titleAr: 'الإعدادات',
          keywords: <String>['مدرسة', 'ضبط'],
        ),
        const SukoonCommand(id: 'd', titleAr: 'الحذف'),
      ];
      final List<SukoonCommandResult> results = SukoonFuzzy.searchCommands(
        commands,
        'مدرسه',
      );
      expect(results.map((SukoonCommandResult r) => r.command.id), <String>[
        'b',
        'a',
        'c',
      ]);
      // Keyword-only match carries no title highlight.
      expect(results.last.titleRanges, isEmpty);
      expect(results.first.titleRanges, isNotEmpty);
    });

    test('multi-word query requires every word somewhere', () {
      final List<SukoonCommand> commands = <SukoonCommand>[
        const SukoonCommand(
          id: 'a',
          titleAr: 'مستند جديد',
          categoryAr: 'إنشاء',
        ),
        const SukoonCommand(id: 'b', titleAr: 'مستند قديم'),
      ];
      final List<SukoonCommandResult> results = SukoonFuzzy.searchCommands(
        commands,
        'مستند إنشاء',
      );
      expect(results.map((SukoonCommandResult r) => r.command.id), <String>[
        'a',
      ]);
    });
  });

  group('command palette widget', () {
    List<SukoonCommand> commands(List<String> ran) => <SukoonCommand>[
      SukoonCommand(
        id: 'new-doc',
        titleAr: 'مستند جديد',
        categoryAr: 'إنشاء',
        shortcut: '⌘N',
        action: () => ran.add('new-doc'),
      ),
      SukoonCommand(
        id: 'open-school',
        titleAr: 'فتح المدرسة',
        categoryAr: 'تنقّل',
        action: () => ran.add('open-school'),
      ),
      SukoonCommand(
        id: 'settings',
        titleAr: 'الإعدادات',
        categoryAr: 'تنقّل',
        action: () => ran.add('settings'),
      ),
    ];

    testWidgets('filters with Arabic folding; tap runs action + recents', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> ran = <String>[];
      final SukoonCommandRecents recents = SukoonCommandRecents();
      await tester.pumpWidget(
        _wrap(SukoonCommandPalette(commands: commands(ran), recents: recents)),
      );
      await _settle(tester);
      expect(find.text('إنشاء'), findsOneWidget);
      expect(find.text('تنقّل'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'مدرسه');
      await _settle(tester);
      // Only the school command survives the filter.
      expect(find.byType(SukoonHighlightedText), findsOneWidget);

      await tester.tap(find.byType(SukoonHighlightedText));
      await _settle(tester);
      expect(ran, <String>['open-school']);
      expect(recents.ids, <String>['open-school']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('recents section appears and empty state shows', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final SukoonCommandRecents recents = SukoonCommandRecents()
        ..record('settings');
      await tester.pumpWidget(
        _wrap(
          SukoonCommandPalette(
            commands: commands(<String>[]),
            recents: recents,
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('الأخيرة'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'زززز');
      await _settle(tester);
      expect(find.textContaining('لا نتائج'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('arrow keys + enter pick the second command', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> ran = <String>[];
      final List<SukoonCommand> sameCategory = <SukoonCommand>[
        SukoonCommand(
          id: 'one',
          titleAr: 'الأول',
          categoryAr: 'عام',
          action: () => ran.add('one'),
        ),
        SukoonCommand(
          id: 'two',
          titleAr: 'الثاني',
          categoryAr: 'عام',
          action: () => ran.add('two'),
        ),
      ];
      await tester.pumpWidget(
        _wrap(
          SukoonCommandPalette(
            commands: sameCategory,
            recents: SukoonCommandRecents(),
          ),
        ),
      );
      await _settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settle(tester);
      expect(ran, <String>['two']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('trigger opens the sheet and returns the pick', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> ran = <String>[];
      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(16),
            child: SukoonCommandPaletteTrigger(
              commands: commands(ran),
              recents: SukoonCommandRecents(),
            ),
          ),
        ),
      );
      await _settle(tester);
      await tester.tap(find.byType(SukoonCommandPaletteTrigger));
      await _settle(tester);
      expect(find.byType(SukoonCommandPalette), findsOneWidget);
      await tester.tap(find.text('مستند جديد'));
      await _settle(tester);
      expect(ran, <String>['new-doc']);
      expect(find.byType(SukoonCommandPalette), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('global search groups by kind with highlighting', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      const List<SukoonSearchItem> items = <SukoonSearchItem>[
        SukoonSearchItem(
          id: 's1',
          titleAr: 'شاشة المدرسة',
          kind: SukoonSearchKind.screen,
        ),
        SukoonSearchItem(
          id: 'p1',
          titleAr: 'سارة المدرسة',
          kind: SukoonSearchKind.person,
        ),
        SukoonSearchItem(
          id: 'a1',
          titleAr: 'حذف الكل',
          kind: SukoonSearchKind.action,
        ),
      ];
      final List<SukoonSearchGroup> groups = searchSukoonItems(items, 'مدرسه');
      expect(groups.map((SukoonSearchGroup g) => g.kind), <SukoonSearchKind>[
        SukoonSearchKind.screen,
        SukoonSearchKind.person,
      ]);

      await tester.pumpWidget(_wrap(const SukoonGlobalSearch(items: items)));
      await _settle(tester);
      await tester.enterText(find.byType(TextField), 'مدرسه');
      await _settle(tester);
      expect(find.text('شاشات'), findsOneWidget);
      expect(find.text('أشخاص'), findsOneWidget);
      expect(find.text('إجراءات'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shortcuts help derives entries from commands', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(SukoonShortcutsHelp.fromCommands(commands(<String>[]))),
      );
      await _settle(tester);
      expect(find.text('اختصارات لوحة المفاتيح'), findsOneWidget);
      expect(find.text('فتح لوحة الأوامر'), findsOneWidget);
      expect(find.text('مستند جديد'), findsOneWidget);
      expect(find.byType(SukoonKbdChip), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('collaboration', () {
    test('Arabic relative time plural forms', () {
      final DateTime now = DateTime(2026, 12, 24, 12);
      String ago(Duration d) => sukoonRelativeTimeAr(now.subtract(d), now: now);
      expect(ago(const Duration(seconds: 10)), 'الآن');
      expect(ago(const Duration(minutes: 1)), 'قبل دقيقة');
      expect(ago(const Duration(minutes: 2)), 'قبل دقيقتين');
      expect(ago(const Duration(minutes: 5)), 'قبل 5 دقائق');
      expect(ago(const Duration(minutes: 20)), 'قبل 20 دقيقة');
      expect(ago(const Duration(hours: 1)), 'قبل ساعة');
      expect(ago(const Duration(hours: 3)), 'قبل 3 ساعات');
      expect(ago(const Duration(days: 1)), 'قبل يوم');
      expect(ago(const Duration(days: 14)), 'قبل أسبوعين');
    });

    test('identity color is deterministic; email validation', () {
      expect(sukoonIdentityColor('sara'), sukoonIdentityColor('sara'));
      expect(sukoonIsValidEmail('a@b.co'), isTrue);
      expect(sukoonIsValidEmail('a@b'), isFalse);
      expect(sukoonIsValidEmail('ليس بريدًا'), isFalse);
      expect(_sara.initials, 'سا');
    });

    testWidgets('presence stack shows overflow bubble', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<SukoonCollaborator> team = <SukoonCollaborator>[
        for (int i = 0; i < 7; i++)
          SukoonCollaborator(id: 'u$i', name: 'مستخدم $i'),
      ];
      await tester.pumpWidget(
        _wrap(
          Align(
            alignment: Alignment.topCenter,
            child: SukoonPresenceStack(collaborators: team, maxVisible: 4),
          ),
        ),
      );
      await _settle(tester);
      expect(find.byType(SukoonCollaboratorAvatar), findsNWidgets(4));
      expect(find.text('+3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('live cursors render named flags (simulated + stream data)', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            height: 320,
            child: SukoonLiveCursors.simulated(
              collaborators: const <SukoonCollaborator>[_sara, _omar],
              child: const ColoredBox(color: Color(0xFFEEEEEE)),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('سارة الحربي'), findsOneWidget);
      expect(find.text('عمر خالد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('comment pin opens thread; reply + resolve work', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<String> replies = <String>[];
      final List<bool> resolves = <bool>[];
      final SukoonCommentThread thread = SukoonCommentThread(
        id: 't1',
        anchor: const Offset(0.5, 0.4),
        title: 'عنوان الخيط',
        comments: <SukoonComment>[
          SukoonComment(
            id: 'c1',
            author: _sara,
            text: 'هل نغيّر اللون هنا؟',
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
        ],
      );
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            height: 360,
            child: SukoonCommentLayer(
              threads: <SukoonCommentThread>[thread],
              currentUser: _me,
              onReply: (SukoonCommentThread t, SukoonComment c) =>
                  replies.add(c.text),
              onResolveChanged: (SukoonCommentThread t, bool r) =>
                  resolves.add(r),
              child: const ColoredBox(color: Color(0xFFEEEEEE)),
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(find.byType(SukoonCommentPin), findsOneWidget);

      await tester.tap(find.byType(SukoonCommentPin));
      await _settle(tester);
      expect(find.byType(SukoonCommentThreadSheet), findsOneWidget);
      expect(find.text('هل نغيّر اللون هنا؟'), findsOneWidget);
      expect(find.text('قبل 5 دقائق'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'نعم، للأخضر المريمي');
      await tester.pump();
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await _settle(tester);
      expect(replies, <String>['نعم، للأخضر المريمي']);
      expect(find.text('نعم، للأخضر المريمي'), findsOneWidget);

      await tester.tap(find.text('حل'));
      await _settle(tester);
      expect(resolves, <bool>[true]);
      expect(find.text('محلول'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('activity feed and version history render + restore', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final DateTime now = DateTime(2026, 12, 24, 12);
      String? restored;
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: Column(
              children: <Widget>[
                SukoonActivityFeed(
                  now: now,
                  items: <SukoonActivityItem>[
                    SukoonActivityItem(
                      id: 'e1',
                      actor: _sara,
                      kind: SukoonActivityKind.edit,
                      at: now.subtract(const Duration(minutes: 3)),
                      target: 'الصفحة الرئيسية',
                    ),
                    SukoonActivityItem(
                      id: 'e2',
                      actor: _omar,
                      kind: SukoonActivityKind.join,
                      at: now.subtract(const Duration(hours: 2)),
                    ),
                  ],
                ),
                SukoonVersionHistory(
                  now: now,
                  onRestore: (SukoonVersionEntry e) => restored = e.id,
                  entries: <SukoonVersionEntry>[
                    SukoonVersionEntry(
                      id: 'v3',
                      labelAr: 'الإصدار 3',
                      author: _sara,
                      at: now.subtract(const Duration(minutes: 10)),
                      additions: 12,
                      deletions: 4,
                      isCurrent: true,
                    ),
                    SukoonVersionEntry(
                      id: 'v2',
                      labelAr: 'الإصدار 2',
                      author: _omar,
                      at: now.subtract(const Duration(days: 1)),
                      additions: 3,
                      deletions: 9,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('سارة الحربي عدّل الصفحة الرئيسية'), findsOneWidget);
      expect(find.text('الحالي'), findsOneWidget);
      expect(find.text('+12'), findsOneWidget);
      expect(find.text('−4'), findsOneWidget);

      await tester.tap(find.text('استعادة'));
      await _settle(tester);
      expect(restored, 'v2');
      expect(tester.takeException(), isNull);
    });

    testWidgets('share sheet: invite, copy row, role change', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      final List<(String, SukoonShareRole)> invites =
          <(String, SukoonShareRole)>[];
      final List<(String, SukoonShareRole)> roleChanges =
          <(String, SukoonShareRole)>[];
      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            child: SukoonCollabShareSheet(
              link: 'https://sukoon.example/d/abc',
              people: const <SukoonSharePerson>[
                SukoonSharePerson(
                  collaborator: _sara,
                  role: SukoonShareRole.owner,
                  isYou: true,
                ),
                SukoonSharePerson(
                  collaborator: SukoonCollaborator(
                    id: 'layla',
                    name: 'ليلى حسن',
                    email: 'layla@example.com',
                  ),
                  role: SukoonShareRole.viewer,
                ),
              ],
              onInvite: (String email, SukoonShareRole role) =>
                  invites.add((email, role)),
              onRoleChanged: (SukoonSharePerson p, SukoonShareRole role) =>
                  roleChanges.add((p.id, role)),
            ),
          ),
        ),
      );
      await _settle(tester);
      expect(find.text('من لديه حق الوصول'), findsOneWidget);
      expect(find.text('نسخ'), findsOneWidget);

      // Invite by email with the default editor role.
      await tester.enterText(find.byType(TextField), 'new@example.com');
      await tester.pump();
      await tester.tap(find.text('دعوة'));
      await _settle(tester);
      expect(invites, <(String, SukoonShareRole)>[
        ('new@example.com', SukoonShareRole.editor),
      ]);
      expect(find.text('new@example.com'), findsOneWidget);

      // Change Layla from viewer to editor via her role dropdown.
      await tester.tap(
        find.descendant(
          of: find.byType(PopupMenuButton<SukoonShareRole>).first,
          matching: find.text('مشاهد'),
        ),
      );
      await _settle(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(PopupMenuItem<SukoonShareRole>),
          matching: find.text('محرر'),
        ),
      );
      await _settle(tester);
      expect(roleChanges, <(String, SukoonShareRole)>[
        ('layla', SukoonShareRole.editor),
      ]);
      expect(tester.takeException(), isNull);
    });
  });
}
