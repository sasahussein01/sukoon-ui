// Sukoon v7 module tests: health, education, finance, productivity.
// Import module files directly (parent integrates the barrel exports).
import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: SukoonTheme.light(),
    darkTheme: SukoonTheme.dark(),
    locale: const Locale('ar'),
    supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

void main() {
  group('health math', () {
    test('BMI compute + category + healthy range', () {
      final double bmi = SukoonHealthBmi.compute(heightCm: 170, weightKg: 70);
      expect(bmi, closeTo(24.22, 0.01));
      expect(SukoonHealthBmiCategory.of(bmi), SukoonHealthBmiCategory.healthy);
      expect(
        SukoonHealthBmiCategory.of(17),
        SukoonHealthBmiCategory.underweight,
      );
      expect(
        SukoonHealthBmiCategory.of(27),
        SukoonHealthBmiCategory.overweight,
      );
      expect(SukoonHealthBmiCategory.of(32), SukoonHealthBmiCategory.obese);
      final ({double minKg, double maxKg}) range = SukoonHealthBmi.healthyRange(
        170,
      );
      expect(range.minKg, closeTo(53.5, 0.1));
      expect(range.maxKg, closeTo(72.0, 0.1));
    });

    test('metric fraction / remaining / sleep quality', () {
      const SukoonHealthMetric metric = SukoonHealthMetric(
        label: 'خطوات',
        value: 7500,
        goal: 10000,
        unit: 'خطوة',
        icon: Icons.directions_walk_rounded,
      );
      expect(metric.fraction, 0.75);
      expect(metric.remaining, 2500);
      expect(metric.goalReached, isFalse);
      const SukoonHealthNight night = SukoonHealthNight(
        dayLabel: 'السبت',
        stages: <SukoonHealthSleepStage, int>{
          SukoonHealthSleepStage.deep: 90,
          SukoonHealthSleepStage.rem: 90,
          SukoonHealthSleepStage.light: 240,
          SukoonHealthSleepStage.awake: 20,
        },
      );
      expect(night.asleepMinutes, 420);
      expect(night.quality, closeTo(180 / 420, 0.001));
      expect(sukoonHealthDurationLabel(440), '٧ س ٢٠ د');
    });

    test('arabic number formatting', () {
      expect(sukoonArInt(1234), '١٢٣٤');
      expect(sukoonArNum(1234567.5, decimals: 1), '١٬٢٣٤٬٥٦٧٫٥');
      expect(sukoonArPercent(0.75), '٪٧٥');
    });
  });

  group('health widgets', () {
    testWidgets('activity dashboard + steps + score render', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: <Widget>[
              SukoonHealthActivityDashboard(
                metrics: <SukoonHealthMetric>[
                  SukoonHealthMetric(
                    label: 'الحركة',
                    value: 420,
                    goal: 600,
                    unit: 'سعرة',
                    icon: Icons.local_fire_department_outlined,
                    delta: '+٪١٢',
                    deltaPositive: true,
                  ),
                  SukoonHealthMetric(
                    label: 'التمرين',
                    value: 25,
                    goal: 30,
                    unit: 'دقيقة',
                    icon: Icons.fitness_center_rounded,
                  ),
                  SukoonHealthMetric(
                    label: 'الوقوف',
                    value: 9,
                    goal: 12,
                    unit: 'ساعة',
                    icon: Icons.accessibility_new_rounded,
                  ),
                ],
              ),
              SizedBox(height: 16),
              SukoonHealthStepsGoal(
                steps: 7430,
                goal: 10000,
                activeMinutes: 52,
                week: <SukoonHealthDaySteps>[
                  SukoonHealthDaySteps(dayLabel: 'السبت', steps: 8200),
                  SukoonHealthDaySteps(dayLabel: 'الأحد', steps: 10400),
                  SukoonHealthDaySteps(dayLabel: 'الاثنين', steps: 7430),
                ],
              ),
              SizedBox(height: 16),
              SukoonHealthScoreCard(
                parts: <SukoonHealthScorePart>[
                  SukoonHealthScorePart(
                    label: 'النوم',
                    score: 82,
                    icon: Icons.bedtime_outlined,
                  ),
                  SukoonHealthScorePart(
                    label: 'النشاط',
                    score: 64,
                    icon: Icons.directions_run_rounded,
                    hint: 'مشي عشر دقائق بعد الغداء يرفع نقاطك',
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('نشاط اليوم'), findsOneWidget);
      expect(find.text('خطوات اليوم'), findsOneWidget);
      expect(find.text('نقاط صحتك'), findsOneWidget);
      expect(find.textContaining('مشي عشر دقائق'), findsOneWidget);
    });

    testWidgets('sleep chart selects a night, heart card renders', (
      tester,
    ) async {
      SukoonHealthNight? selected;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              SukoonHealthSleepChart(
                nights: const <SukoonHealthNight>[
                  SukoonHealthNight(
                    dayLabel: 'السبت',
                    stages: <SukoonHealthSleepStage, int>{
                      SukoonHealthSleepStage.deep: 80,
                      SukoonHealthSleepStage.rem: 95,
                      SukoonHealthSleepStage.light: 250,
                      SukoonHealthSleepStage.awake: 15,
                    },
                    bedtimeLabel: '١١:٣٠ م',
                    wakeLabel: '٦:٥٠ ص',
                  ),
                  SukoonHealthNight(
                    dayLabel: 'الأحد',
                    stages: <SukoonHealthSleepStage, int>{
                      SukoonHealthSleepStage.deep: 65,
                      SukoonHealthSleepStage.rem: 80,
                      SukoonHealthSleepStage.light: 230,
                      SukoonHealthSleepStage.awake: 25,
                    },
                  ),
                ],
                onNightSelected: (SukoonHealthNight n) => selected = n,
              ),
              const SizedBox(height: 16),
              const SukoonHealthHeartCard(
                bpm: 68,
                restingBpm: 58,
                minBpm: 52,
                maxBpm: 121,
                history: <double>[62, 65, 63, 70, 68, 66, 68],
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('نومك هذا الأسبوع'), findsOneWidget);
      expect(find.text('نبض القلب'), findsOneWidget);
      expect(find.text('منطقة الراحة'), findsOneWidget);
      await tester.tap(find.text('السبت'));
      await tester.pump();
      expect(selected?.dayLabel, 'السبت');
    });

    testWidgets('water tracker adds and removes glasses', (tester) async {
      final List<int> changes = <int>[];
      await tester.pumpWidget(
        _wrap(
          SukoonHealthWaterTracker(
            initialGlasses: 2,
            goalGlasses: 8,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('ماء اليوم'), findsOneWidget);
      await tester.tap(find.text('أضف كوبًا'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(changes, <int>[3]);
      await tester.tap(find.text('تراجع'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(changes, <int>[3, 2]);
    });

    testWidgets('medication toggle reports taken', (tester) async {
      final List<bool> toggles = <bool>[];
      await tester.pumpWidget(
        _wrap(
          SukoonHealthMedicationList(
            medications: const <SukoonHealthMedication>[
              SukoonHealthMedication(
                id: 'a',
                name: 'فيتامين د',
                doseLabel: 'قرص واحد',
                timeLabel: '٨ صباحًا',
                instruction: 'بعد الفطور',
              ),
              SukoonHealthMedication(
                id: 'b',
                name: 'أوميغا ٣',
                doseLabel: 'كبسولتان',
                timeLabel: '٩ مساءً',
                taken: true,
              ),
            ],
            onToggled: (_, bool taken) => toggles.add(taken),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('فيتامين د'), findsOneWidget);
      await tester.tap(find.byType(Switch).first);
      await tester.pump(const Duration(milliseconds: 500));
      expect(toggles, <bool>[true]);
    });

    testWidgets('BMI calculator shows value and category', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SukoonHealthBmiCalculator(
            initialHeightCm: 170,
            initialWeightKg: 70,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('مؤشر كتلة الجسم'), findsOneWidget);
      expect(find.text('٢٤٫٢'), findsOneWidget);
      expect(find.text('وزن صحي'), findsWidgets);
    });
  });

  group('education', () {
    testWidgets('course card, lesson player, certificate, streak', (
      tester,
    ) async {
      double? speed;
      int? chapter;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              const SukoonEduCourseCard(
                course: SukoonEduCourse(
                  id: 'c1',
                  title: 'أساسيات فلاتر من الصفر',
                  instructor: 'سارة أحمد',
                  lessonsCount: 42,
                  completedLessons: 18,
                  rating: 4.8,
                  reviewsCount: 1240,
                  durationLabel: '٦ ساعات',
                  level: SukoonEduLevel.beginner,
                  category: 'برمجة',
                  isNew: true,
                ),
              ),
              const SizedBox(height: 16),
              SukoonEduLessonPlayer(
                title: 'إدارة الحالة بهدوء',
                subtitle: 'الدرس ١٩ · أساسيات فلاتر',
                progress: 0.35,
                elapsedLabel: '٠٤:١٢',
                totalLabel: '١٢:٠٠',
                chapters: const <SukoonEduChapter>[
                  SukoonEduChapter(
                    title: 'لماذا إدارة الحالة؟',
                    startLabel: '٠٠:٠٠',
                    durationLabel: '٣ دقائق',
                    completed: true,
                  ),
                  SukoonEduChapter(
                    title: 'أول مثال عملي',
                    startLabel: '٠٣:٠٠',
                    durationLabel: '٥ دقائق',
                  ),
                  SukoonEduChapter(
                    title: 'أخطاء شائعة',
                    startLabel: '٠٨:٠٠',
                    locked: true,
                  ),
                ],
                initialChapter: 1,
                onSpeedChanged: (double s) => speed = s,
                onChapterSelected: (int i) => chapter = i,
              ),
              const SizedBox(height: 16),
              const SukoonEduCertificate(
                recipientName: 'أحمد محمد',
                courseTitle: 'أساسيات فلاتر من الصفر',
                dateLabel: '٢٤ ديسمبر ٢٠٢٦',
                gradeLabel: 'امتياز',
                certificateId: 'SK-2026-0042',
              ),
              const SizedBox(height: 16),
              const SukoonEduStreakStrip(
                days: <SukoonEduStudyDay>[
                  SukoonEduStudyDay(label: 'السبت', minutes: 40),
                  SukoonEduStudyDay(label: 'الأحد', minutes: 35),
                  SukoonEduStudyDay(label: 'الاثنين', minutes: 0),
                  SukoonEduStudyDay(label: 'الثلاثاء', minutes: 50),
                  SukoonEduStudyDay(label: 'الأربعاء', minutes: 45),
                  SukoonEduStudyDay(label: 'الخميس', minutes: 30),
                  SukoonEduStudyDay(label: 'الجمعة', minutes: 20),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('أساسيات فلاتر من الصفر'), findsWidgets);
      expect(find.text('شهادة إتمام'), findsOneWidget);
      expect(find.text('أحمد محمد'), findsOneWidget);
      expect(find.text('سلسلة مذاكرتك'), findsOneWidget);
      await tester.ensureVisible(find.text('١٫٥×'));
      await tester.pump();
      await tester.tap(find.text('١٫٥×'));
      await tester.pump();
      expect(speed, 1.5);
      await tester.ensureVisible(find.text('لماذا إدارة الحالة؟'));
      await tester.pump();
      await tester.tap(find.text('لماذا إدارة الحالة؟'));
      await tester.pump();
      expect(chapter, 0);
    });

    testWidgets('quiz flow: answer, feedback, results, review', (tester) async {
      SukoonEduQuizResult? result;
      await tester.pumpWidget(
        _wrap(
          SukoonEduQuiz(
            title: 'اختبار الجغرافيا',
            questions: const <SukoonEduQuestion>[
              SukoonEduQuestion(
                prompt: 'ما عاصمة مصر؟',
                options: <String>['القاهرة', 'الإسكندرية', 'الجيزة'],
                correctIndex: 0,
                explanation: 'القاهرة هي العاصمة وأكبر مدينة.',
              ),
              SukoonEduQuestion(
                prompt: 'أطول نهر في العالم؟',
                options: <String>['الأمازون', 'النيل', 'الفرات'],
                correctIndex: 1,
              ),
            ],
            onFinished: (SukoonEduQuizResult r) => result = r,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('ما عاصمة مصر؟'), findsOneWidget);
      await tester.tap(find.text('القاهرة'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('إجابة صحيحة، أحسنت'), findsOneWidget);
      expect(find.text('القاهرة هي العاصمة وأكبر مدينة.'), findsOneWidget);
      await tester.tap(find.text('السؤال التالي'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('أطول نهر في العالم؟'), findsOneWidget);
      await tester.tap(find.text('الأمازون'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('ليست الإجابة الصحيحة'), findsOneWidget);
      await tester.tap(find.text('إنهاء وعرض النتيجة'));
      await tester.pump(const Duration(milliseconds: 800));
      expect(result, isNotNull);
      expect(result!.correctCount, 1);
      expect(result!.totalCount, 2);
      expect(result!.fraction, 0.5);
      expect(find.text('مراجعة الإجابات'), findsOneWidget);
      expect(find.text('الصحيحة: النيل'), findsOneWidget);
      expect(find.text('٪٥٠'), findsOneWidget);
    });

    testWidgets('flashcard flip then grade advances deck', (tester) async {
      final List<bool> grades = <bool>[];
      await tester.pumpWidget(
        _wrap(
          SukoonEduFlashcards(
            cards: const <SukoonEduFlashcardData>[
              SukoonEduFlashcardData(
                front: 'ما معنى كلمة «سكون»؟',
                back: 'الهدوء والطمأنينة',
                tag: 'لغة عربية',
              ),
              SukoonEduFlashcardData(
                front: 'كم عدد ألوان قوس قزح؟',
                back: 'سبعة ألوان',
              ),
            ],
            onGraded: (_, bool knew) => grades.add(knew),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('ما معنى كلمة «سكون»؟'), findsOneWidget);
      await tester.tap(find.text('أظهر الإجابة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('الهدوء والطمأنينة'), findsOneWidget);
      await tester.tap(find.text('أعرفها جيدًا'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(grades, <bool>[true]);
      expect(find.text('كم عدد ألوان قوس قزح؟'), findsOneWidget);
      await tester.tap(find.text('أظهر الإجابة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.tap(find.text('ما زلت أتعلمها'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(grades, <bool>[true, false]);
      expect(find.text('اكتملت جولة المراجعة'), findsOneWidget);
    });
  });

  group('finance', () {
    test('loan monthly payment math', () {
      // 200k, 12%/yr, 5 years -> 4448.89/month (standard amortisation).
      final double monthly = SukoonFinanceLoan.monthlyPayment(
        principal: 200000,
        annualRatePercent: 12,
        years: 5,
      );
      expect(monthly, closeTo(4448.89, 0.5));
      // Zero interest divides evenly.
      expect(
        SukoonFinanceLoan.monthlyPayment(
          principal: 12000,
          annualRatePercent: 0,
          years: 1,
        ),
        1000,
      );
      final double interest = SukoonFinanceLoan.totalInterest(
        principal: 200000,
        annualRatePercent: 12,
        years: 5,
      );
      expect(interest, closeTo(monthly * 60 - 200000, 1));
      expect(
        SukoonFinanceLoan.balanceAfter(
          principal: 200000,
          annualRatePercent: 12,
          years: 5,
          paidMonths: 60,
        ),
        closeTo(0, 1),
      );
    });

    testWidgets('budget planner shows overspend state', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SukoonFinanceBudgetPlanner(
            categories: <SukoonFinanceBudgetCategory>[
              SukoonFinanceBudgetCategory(
                id: 'food',
                label: 'الطعام',
                limit: 4000,
                spent: 4600,
                icon: Icons.restaurant_outlined,
              ),
              SukoonFinanceBudgetCategory(
                id: 'transport',
                label: 'المواصلات',
                limit: 1500,
                spent: 900,
                icon: Icons.directions_bus_outlined,
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('ميزانية الشهر'), findsOneWidget);
      expect(find.textContaining('تجاوزت بـ'), findsOneWidget);
      expect(find.textContaining('تجاوزت الحد في'), findsOneWidget);
    });

    testWidgets('donut, savings add funds, watchlist, invoice', (tester) async {
      final List<double> added = <double>[];
      await tester.pumpWidget(
        _wrap(
          Column(
            children: <Widget>[
              const SukoonFinanceExpenseDonut(
                slices: <SukoonFinanceExpenseSlice>[
                  SukoonFinanceExpenseSlice(label: 'السكن', amount: 5000),
                  SukoonFinanceExpenseSlice(label: 'الطعام', amount: 3500),
                  SukoonFinanceExpenseSlice(label: 'الترفيه', amount: 1500),
                ],
              ),
              const SizedBox(height: 16),
              SukoonFinanceSavingsGoalCard(
                goal: const SukoonFinanceSavingsGoal(
                  id: 'trip',
                  label: 'رحلة الصيف',
                  target: 30000,
                  saved: 12000,
                  deadlineLabel: 'يوليو ٢٠٢٧',
                ),
                onAddFunds: added.add,
              ),
              const SizedBox(height: 16),
              const SukoonFinanceWatchlist(
                stocks: <SukoonFinanceStock>[
                  SukoonFinanceStock(
                    symbol: 'COMI',
                    name: 'البنك التجاري الدولي',
                    price: 82.5,
                    changePercent: 1.84,
                    history: <double>[79, 80.2, 79.8, 81.4, 82.5],
                  ),
                  SukoonFinanceStock(
                    symbol: 'SWDY',
                    name: 'السويدي إليكتريك',
                    price: 64.1,
                    changePercent: -0.92,
                    history: <double>[65, 64.6, 64.9, 64.1],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const SukoonFinanceInvoiceCard(
                invoiceNumber: 'INV-1042',
                fromLabel: 'استوديو سكون',
                toLabel: 'شركة النور',
                issuedLabel: '٢٠ ديسمبر',
                dueLabel: '٣ يناير',
                taxPercent: 14,
                discount: 500,
                status: SukoonFinanceInvoiceStatus.overdue,
                items: <SukoonFinanceInvoiceItem>[
                  SukoonFinanceInvoiceItem(
                    label: 'تصميم واجهات',
                    quantity: 1,
                    unitPrice: 15000,
                  ),
                  SukoonFinanceInvoiceItem(
                    label: 'ساعات تطوير',
                    quantity: 10,
                    unitPrice: 800,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('أين ذهبت أموالك؟'), findsOneWidget);
      expect(find.text('رحلة الصيف'), findsOneWidget);
      expect(find.text('قائمة المتابعة'), findsOneWidget);
      expect(find.text('فاتورة INV-1042'), findsOneWidget);
      expect(find.text('متأخرة'), findsOneWidget);
      // (15000 + 8000) * 1.14 - 500 = 25720
      expect(find.text(sukoonArMoney(25720)), findsOneWidget);
      await tester.ensureVisible(find.text('+٥٠٠ ج.م'));
      await tester.pump();
      await tester.tap(find.text('+٥٠٠ ج.م'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(added, <double>[12500]);
    });

    testWidgets('loan calculator renders monthly payment', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SukoonFinanceLoanCalculator(
            initialAmount: 200000,
            initialRatePercent: 12,
            initialYears: 5,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('حاسبة القرض'), findsOneWidget);
      expect(find.text('القسط الشهري'), findsOneWidget);
      expect(find.text(sukoonArMoney(4448.89)), findsOneWidget);
    });
  });

  group('productivity', () {
    testWidgets('task manager: tap check completes, chip filters', (
      tester,
    ) async {
      final List<bool> toggles = <bool>[];
      await tester.pumpWidget(
        _wrap(
          SukoonProdTaskManager(
            tasks: const <SukoonProdTask>[
              SukoonProdTask(
                id: 't1',
                title: 'مراجعة تصميم الشاشة الرئيسية',
                project: 'سكون',
                priority: SukoonProdPriority.urgent,
                dueLabel: 'اليوم ٥ مساءً',
                overdue: true,
              ),
              SukoonProdTask(
                id: 't2',
                title: 'شراء احتياجات الأسبوع',
                project: 'البيت',
                dueLabel: 'غدًا',
              ),
              SukoonProdTask(
                id: 't3',
                title: 'تمرين الصباح',
                project: 'الصحة',
                done: true,
              ),
            ],
            onTaskToggled: (_, bool done) => toggles.add(done),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('مهام اليوم'), findsOneWidget);
      expect(find.text('مراجعة تصميم الشاشة الرئيسية'), findsOneWidget);
      // Tap the seed check of the first (urgent) task.
      await tester.tap(
        find.bySemanticsLabel('إنجاز مراجعة تصميم الشاشة الرئيسية'),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(toggles, <bool>[true]);
      // Filter to the home project.
      await tester.tap(find.text('البيت').first);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('شراء احتياجات الأسبوع'), findsOneWidget);
      expect(find.text('تمرين الصباح'), findsNothing);
    });

    testWidgets('task swipe completes without dismissing', (tester) async {
      final List<bool> toggles = <bool>[];
      await tester.pumpWidget(
        _wrap(
          SukoonProdTaskManager(
            tasks: const <SukoonProdTask>[
              SukoonProdTask(id: 't1', title: 'مهمة للسحب', project: 'عام'),
            ],
            onTaskToggled: (_, bool done) => toggles.add(done),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(find.text('مهمة للسحب')),
      );
      await gesture.moveBy(const Offset(-200, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-300, 0));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(toggles, <bool>[true]);
      expect(find.text('مهمة للسحب'), findsOneWidget);
    });

    testWidgets('calendar agenda selects day and shows events', (tester) async {
      int? selectedDay;
      await tester.pumpWidget(
        _wrap(
          SukoonProdCalendarAgenda(
            year: 2026,
            month: 12,
            todayDay: 24,
            initialDay: 24,
            events: const <SukoonProdEvent>[
              SukoonProdEvent(
                id: 'e1',
                title: 'اجتماع الفريق',
                day: 24,
                timeLabel: '١٠ صباحًا',
                endLabel: '١١ صباحًا',
                location: 'قاعة الاجتماعات',
              ),
              SukoonProdEvent(
                id: 'e2',
                title: 'موعد طبيب الأسنان',
                day: 26,
                timeLabel: '٦ مساءً',
              ),
            ],
            onDaySelected: (int d) => selectedDay = d,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('ديسمبر ٢٠٢٦'), findsOneWidget);
      expect(find.text('اجتماع الفريق'), findsOneWidget);
      await tester.tap(find.text('٢٦'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(selectedDay, 26);
      expect(find.text('موعد طبيب الأسنان'), findsOneWidget);
    });

    testWidgets('notes toolbar toggles preview formatting', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const SukoonProdNotesEditor(
            initialTitle: 'أفكار الأسبوع',
            initialBody: 'إطلاق النسخة التجريبية\nمراجعة ملاحظات المستخدمين',
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('معاينة مباشرة'), findsOneWidget);
      expect(find.text('إطلاق النسخة التجريبية'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('تنسيق قائمة مهام'));
      await tester.pump(const Duration(milliseconds: 500));
      // Checklist preview lines are tappable check rows.
      await tester.tap(find.text('إطلاق النسخة التجريبية'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byIcon(Icons.check_rounded), findsWidgets);
      await tester.tap(find.bySemanticsLabel('تنسيق عريض'));
      await tester.pump(const Duration(milliseconds: 400));
      final Text preview = tester.widget<Text>(
        find.text('مراجعة ملاحظات المستخدمين'),
      );
      expect(preview.style?.fontWeight, FontWeight.w800);
    });

    testWidgets('pomodoro stats and file browser render + toggle', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: <Widget>[
              SukoonProdPomodoroStats(
                sessions: <SukoonProdFocusSession>[
                  SukoonProdFocusSession(dayLabel: 'السبت', minutes: 25),
                  SukoonProdFocusSession(dayLabel: 'السبت', minutes: 25),
                  SukoonProdFocusSession(dayLabel: 'الأحد', minutes: 25),
                  SukoonProdFocusSession(
                    dayLabel: 'الأحد',
                    minutes: 12,
                    completed: false,
                  ),
                  SukoonProdFocusSession(dayLabel: 'الاثنين', minutes: 25),
                ],
                dailyGoalSessions: 4,
              ),
              SizedBox(height: 16),
              SukoonProdFileBrowser(
                usedBytes: 12 * 1024 * 1024 * 1024,
                totalBytes: 15 * 1024 * 1024 * 1024,
                files: <SukoonProdFile>[
                  SukoonProdFile(
                    id: 'f1',
                    name: 'مشاريع سكون',
                    kind: SukoonProdFileKind.folder,
                    itemsCount: 24,
                    starred: true,
                  ),
                  SukoonProdFile(
                    id: 'f2',
                    name: 'عرض تقديمي.pdf',
                    kind: SukoonProdFileKind.document,
                    sizeBytes: 2400000,
                    modifiedLabel: 'أمس',
                  ),
                  SukoonProdFile(
                    id: 'f3',
                    name: 'لقطة الشاشة.png',
                    kind: SukoonProdFileKind.image,
                    sizeBytes: 850000,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('إحصائيات التركيز'), findsOneWidget);
      expect(find.text('نقاط التركيز'), findsOneWidget);
      expect(find.text('ملفاتي'), findsOneWidget);
      expect(find.text('مشاريع سكون'), findsOneWidget);
      expect(find.textContaining('مساحة التخزين'), findsOneWidget);
      // Switch to list view.
      await tester.ensureVisible(find.bySemanticsLabel('عرض قائمة'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('عرض قائمة'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('عرض تقديمي.pdf'), findsOneWidget);
      // Filter to images.
      await tester.tap(find.text('صورة').first);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('لقطة الشاشة.png'), findsOneWidget);
      expect(find.text('عرض تقديمي.pdf'), findsNothing);
    });
  });
}
