// Sukoon v9 Agent Kit Pro tests: diff pills, tool-row expansion,
// reasoning collapse, composer send/stop states, error retry, files
// bar apply, queue menu, diff parsing — at a 390dp phone width with
// Arabic RTL + mixed English, no overflow.
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child, {bool dark = true, bool scroll = false}) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: scroll ? SingleChildScrollView(child: child) : child),
  );
}

void _phoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(780, 1688); // 390 x 844 @2x
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

void main() {
  group('diff pills', () {
    testWidgets('added is green +N, removed is red -N (dark)', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          const Row(
            children: <Widget>[
              SukoonDiffPill(value: 128, kind: SukoonDiffKind.added),
              SukoonDiffPill(value: 24, kind: SukoonDiffKind.removed),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.text('+128'), findsOneWidget);
      expect(find.text('-24'), findsOneWidget);
      final Text added = tester.widget<Text>(find.text('+128'));
      final Text removed = tester.widget<Text>(find.text('-24'));
      expect(added.style?.color, SukoonAgentColors.addedDark);
      expect(removed.style?.color, SukoonAgentColors.removedDark);
      expect(tester.takeException(), isNull);
    });

    testWidgets('zero sides are hidden', (WidgetTester tester) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(const SukoonDiffPills(added: 5, removed: 0)),
      );
      await tester.pump();
      expect(find.text('+5'), findsOneWidget);
      expect(find.byType(SukoonDiffPill), findsOneWidget);
    });
  });

  group('tool call row', () {
    testWidgets('shows title, mono path, diff pills; expands on tap', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonToolCallRow(
            call: SukoonToolCall(
              kind: SukoonToolKind.edit,
              title: 'عدّل شاشة الدفع',
              path: 'lib/features/checkout/checkout_screen.dart',
              added: 86,
              removed: 24,
              detail: 'أضاف تأكيدًا بالبصمة قبل الدفع.',
              output: 'patch applied cleanly',
            ),
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('عدّل شاشة الدفع'), findsOneWidget);
      expect(
        find.text('lib/features/checkout/checkout_screen.dart'),
        findsOneWidget,
      );
      expect(find.text('+86'), findsOneWidget);
      expect(find.text('-24'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      // Detail starts collapsed (cross-fade keeps it out of view).
      final Finder detail = find.text('أضاف تأكيدًا بالبصمة قبل الدفع.');
      expect(
        tester.getSize(detail).height,
        lessThanOrEqualTo(
          tester.getSize(find.byType(SukoonToolCallRow)).height,
        ),
      );
      await tester.tap(find.text('عدّل شاشة الدفع'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(detail, findsOneWidget);
      expect(find.text('patch applied cleanly'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('running shows spinner, error shows error mark', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: <Widget>[
              SukoonToolCallRow(
                call: SukoonToolCall(
                  kind: SukoonToolKind.run,
                  title: 'ينفّذ الاختبارات',
                  path: 'flutter test',
                  status: SukoonToolStatus.running,
                ),
              ),
              SukoonToolCallRow(
                call: SukoonToolCall(
                  kind: SukoonToolKind.run,
                  title: 'فشل البناء',
                  path: 'flutter build apk',
                  status: SukoonToolStatus.error,
                ),
              ),
            ],
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    });
  });

  group('reasoning block', () {
    testWidgets('thinking shimmers يفكّر, done collapses with duration', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonReasoningBlock(
            thinking: true,
            reasoning: 'بفكّر في أنسب طريقة…',
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('يفكّر…'), findsOneWidget);
      expect(find.byType(SukoonAgentShimmerText), findsOneWidget);

      await tester.pumpWidget(
        _wrap(
          const SukoonReasoningBlock(
            reasoning: 'الخطة: قراءة ثم تعديل ثم تحقق.',
            duration: Duration(seconds: 12),
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('فكّر لمدة 12 ثانية'), findsOneWidget);
      // Tap header to expand the trace.
      await tester.tap(find.text('فكّر لمدة 12 ثانية'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('الخطة: قراءة ثم تعديل ثم تحقق.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('composer pro', () {
    testWidgets('waveform morphs to send with text; send fires + clears', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      String? sent;
      await tester.pumpWidget(
        _wrap(
          Align(
            alignment: Alignment.bottomCenter,
            child: SukoonComposerPro(
              modelName: 'Sukoon Pro',
              effort: 'عميق',
              onSend: (String text) => sent = text,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Sukoon Pro · عميق'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_upward_rounded), findsNothing);
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);
      expect(find.byIcon(Icons.add_rounded), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'ابنِ لي شاشة دفع');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.arrow_upward_rounded), findsOneWidget);
      // Token/char counter appears while typing.
      expect(find.textContaining('tok'), findsOneWidget);

      await tester.tap(
        find.byIcon(Icons.arrow_upward_rounded),
        warnIfMissed: false,
      );
      for (int i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(sent, 'ابنِ لي شاشة دفع');
      expect(find.byIcon(Icons.arrow_upward_rounded), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('generating + empty shows stop; stop fires', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      bool stopped = false;
      await tester.pumpWidget(
        _wrap(
          Align(
            alignment: Alignment.bottomCenter,
            child: SukoonComposerPro(
              generating: true,
              queuedCount: 2,
              onStop: () => stopped = true,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
      expect(find.text('2'), findsOneWidget); // queue badge
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pump();
      expect(stopped, isTrue);
    });

    testWidgets('context chips render and remove', (WidgetTester tester) async {
      _phoneSurface(tester);
      String? removed;
      await tester.pumpWidget(
        _wrap(
          Align(
            alignment: Alignment.bottomCenter,
            child: SukoonComposerPro(
              contextChips: const <String>['lib/main.dart'],
              onRemoveChip: (String chip) => removed = chip,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('lib/main.dart'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(removed, 'lib/main.dart');
    });
  });

  group('error card + files bar', () {
    testWidgets('try again fires retry', (WidgetTester tester) async {
      _phoneSurface(tester);
      bool retried = false;
      await tester.pumpWidget(
        _wrap(
          SukoonAgentErrorCard(
            message: 'انقطع الاتصال بالخادم أثناء التنفيذ.',
            onRetry: () => retried = true,
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('حصلت مشكلة'), findsOneWidget);
      await tester.tap(find.text('حاول تاني'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('files bar totals + apply fires', (WidgetTester tester) async {
      _phoneSurface(tester);
      bool applied = false;
      await tester.pumpWidget(
        _wrap(
          SukoonFilesChangedBar(
            files: const <SukoonFileChange>[
              SukoonFileChange(
                path: 'lib/features/home/home_screen.dart',
                added: 86,
                removed: 24,
              ),
              SukoonFileChange(
                path: 'lib/features/home/home_theme.dart',
                added: 32,
                removed: 6,
              ),
            ],
            onApply: () => applied = true,
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('2 ملفات تغيّرت'), findsOneWidget);
      expect(find.text('+118'), findsOneWidget);
      expect(find.text('-30'), findsOneWidget);
      expect(find.text('home_screen.dart'), findsOneWidget);
      await tester.tap(find.text('تطبيق التغييرات'));
      await tester.pump();
      expect(applied, isTrue);
      expect(tester.takeException(), isNull);
    });
  });

  group('queue menu, summary, diff, code', () {
    testWidgets('queue menu returns chosen action', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      SukoonQueueAction? chosen;
      await tester.pumpWidget(
        _wrap(
          SukoonQueueMenu(onSelected: (SukoonQueueAction a) => chosen = a),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('إضافة للطابور'), findsOneWidget);
      expect(find.text('توجيه الآن'), findsOneWidget);
      expect(find.text('إيقاف وإرسال'), findsOneWidget);
      await tester.tap(find.text('توجيه الآن'));
      await tester.pump();
      expect(chosen, SukoonQueueAction.steer);
    });

    testWidgets('summary timeline shows steps + progress', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonSummarySheet(
            steps: <SukoonAgentStep>[
              SukoonAgentStep(
                title: 'فهم الطلب',
                status: SukoonStepStatus.done,
              ),
              SukoonAgentStep(
                title: 'تنفيذ التعديلات',
                status: SukoonStepStatus.active,
              ),
              SukoonAgentStep(title: 'التحقق والاختبار'),
            ],
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('ملخص المهمة'), findsOneWidget);
      expect(find.text('1 من 3'), findsOneWidget);
      expect(find.text('فهم الطلب'), findsOneWidget);
      expect(find.byType(SukoonAgentPulseDot), findsWidgets);
    });

    testWidgets('diff view parses patch with totals', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          SukoonDiffView.fromPatch(
            '--- a/lib/main.dart\n'
            '+++ b/lib/main.dart\n'
            '@@ -1,3 +1,3 @@\n'
            ' void main() {\n'
            "-  runApp(const OldApp());\n"
            "+  runApp(const SukoonAgentApp());\n"
            ' }',
            fileName: 'lib/main.dart',
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('+1'), findsOneWidget);
      expect(find.text('-1'), findsOneWidget);
      expect(find.textContaining('SukoonAgentApp'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('code block highlights and offers copy', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonCodeBlockPro(
            code: '// تحية\nvoid main() {\n  print("أهلًا سكون 42");\n}',
            language: 'dart',
            fileName: 'lib/main.dart',
            showLineNumbers: true,
          ),
          scroll: true,
        ),
      );
      await tester.pump();
      expect(find.text('lib/main.dart'), findsOneWidget);
      expect(find.text('نسخ'), findsOneWidget);
      expect(find.text('1'), findsOneWidget); // line number gutter
      expect(tester.takeException(), isNull);
    });
  });

  group('thread + app smoke', () {
    testWidgets('thread renders mixed Arabic/English without overflow', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(
        _wrap(
          const SukoonAgentThread(
            messages: <SukoonAgentMessage>[
              SukoonAgentMessage.user(
                'عدّل ملف lib/main.dart وخليه يستخدم SukoonAgentApp',
                contextChips: <String>['lib/main.dart'],
              ),
              SukoonAgentMessage.assistant(
                'تمام، عدّلته. The app now boots straight into the agent.',
                reasoning: 'قرأت الملف الأول وبعدين بدّلت نقطة البداية.',
                reasoningDuration: Duration(seconds: 6),
                toolCalls: <SukoonToolCall>[
                  SukoonToolCall(
                    kind: SukoonToolKind.edit,
                    title: 'عدّل نقطة البداية',
                    path: 'lib/main.dart',
                    added: 4,
                    removed: 9,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(SukoonAgentUserBubble), findsOneWidget);
      expect(find.byType(SukoonToolCallRow), findsOneWidget);
      expect(find.text('فكّر لمدة 6 ثانية'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('agent app boots to greeting + composer', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      await tester.pumpWidget(const SukoonAgentApp(userName: 'مصطفى'));
      await tester.pump();
      expect(find.textContaining('أهلًا مصطفى'), findsOneWidget);
      expect(find.byType(SukoonComposerPro), findsOneWidget);
      expect(find.text('Sukoon Pro · عميق'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sending starts a simulated run (thinking + still working)', (
      WidgetTester tester,
    ) async {
      _phoneSurface(tester);
      String? sentToBackend;
      await tester.pumpWidget(
        SukoonAgentApp(onSend: (String text) => sentToBackend = text),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'ابنِ شاشة دفع');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(
        find.byIcon(Icons.arrow_upward_rounded),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(sentToBackend, 'ابنِ شاشة دفع');
      expect(find.text('ابنِ شاشة دفع'), findsOneWidget);
      expect(find.text('يفكّر…'), findsOneWidget);
      expect(find.text('لسه شغال…'), findsOneWidget);
      // Stop the run so no timers leak past the test.
      await tester.tap(find.text('إيقاف'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('وقّفت هنا'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
