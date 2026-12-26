// Sukoon UI v30 demo (part C) — store / education / AI-agent
// project templates, pre-publish score, and APK smoke plan.
//
// Hub ledger of the three templates; tapping one opens its
// preview: primary screens mocked in ledger style with the exact
// sample numbers the generated domain computes, the file ledger,
// the pre-publish score, and the smoke plan steps. Solid
// surfaces, one sage accent, gold seed micro, Arabic
// line-height 1.8, no letter-spacing on Arabic.
//
// Direct src import (like the v29 tests) so this file compiles
// before the coordinator adds the v30 export to lib/sukoon_ui.dart.
// Coordinator: export SukoonV30TemplatesHubScreen from the demo hub.
import 'package:sukoon_ui/sukoon_ui.dart';

void _push(BuildContext context, String title, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => Scaffold(
        extendBody: true,
        appBar: AppBar(title: Text(title)),
        body: screen,
      ),
    ),
  );
}

/// Demo entry for v30 part C. Projects are generated once in
/// initState — generation packs real ZIPs, never inside build.
class SukoonV30TemplatesHubScreen extends StatefulWidget {
  const SukoonV30TemplatesHubScreen({super.key});

  @override
  State<SukoonV30TemplatesHubScreen> createState() =>
      _SukoonV30TemplatesHubScreenState();
}

class _SukoonV30TemplatesHubScreenState
    extends State<SukoonV30TemplatesHubScreen> {
  late final List<SukoonTemplateProjectV30> _projects;

  @override
  void initState() {
    super.initState();
    _projects = SukoonTemplatesV30.generateAll();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonTemplateProjectV30 store = _projects[0];
    final SukoonTemplateProjectV30 education = _projects[1];
    final SukoonTemplateProjectV30 agent = _projects[2];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: <Widget>[
          const SukoonEditorialHeader(
            eyebrow: 'سكون · الإصدار ٣٠',
            title: 'ثلاثة قوالب كاملة: متجر وتعليم ووكيل ذكاء',
            lede:
                'كل قالب مشروع Flutter كامل مثبّت على v30.0.0: '
                'ثلاث شاشات دفترية، دومين بحسابات صحيحة واختبارات، '
                'أيقونات PNG، وZIP مضغوط — وفحص ما قبل نشر '
                'بدرجة من ١٠٠ وخطة دخان APK صريحة.',
            numeral: '30',
          ),
          const SizedBox(height: 24),
          SukoonAsymmetricTile(
            span: SukoonTileSpan.wide,
            label: 'قالب المتجر — سكون متجر',
            value: '${store.fileCount} ملف',
            caption:
                'كتالوج وسلة وإتمام شراء، إجمالي تجريبي 695.61 ج.م '
                'بالقرش، فحص النشر ${store.prePublish().score}/100',
            onTap: () => _push(
              context,
              'قالب المتجر — معاينة وفحص',
              SukoonV30TemplatePreviewScreen(project: store),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: SukoonAsymmetricTile(
                  span: SukoonTileSpan.tall,
                  label: 'قالب التعليم — سكون تعليم',
                  value: '${education.fileCount} ملف',
                  caption:
                      'كورسات ودروس وتقدّم 54.1٪ بالألف، '
                      'فحص النشر ${education.prePublish().score}/100',
                  onTap: () => _push(
                    context,
                    'قالب التعليم — معاينة وفحص',
                    SukoonV30TemplatePreviewScreen(project: education),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SukoonAsymmetricTile(
                  span: SukoonTileSpan.compact,
                  label: 'قالب الوكيل — سكون وكيل',
                  value: '${agent.fileCount} ملف',
                  caption:
                      'محادثة وأدوات ومحرّر، المفتاح من البيئة، '
                      'فحص النشر ${agent.prePublish().score}/100',
                  onTap: () => _push(
                    context,
                    'قالب الوكيل — معاينة وفحص',
                    SukoonV30TemplatePreviewScreen(project: agent),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SukoonTemplatesCardV30(
            projects: _projects,
            onTemplateTap: (SukoonAppTemplateV30 template) {
              final SukoonTemplateProjectV30 project = _projects.firstWhere(
                (SukoonTemplateProjectV30 p) => p.template == template,
              );
              _push(
                context,
                '${template.labelAr} — معاينة وفحص',
                SukoonV30TemplatePreviewScreen(project: project),
              );
            },
          ),
          const SizedBox(height: 24),
          const SukoonSpecimenRow(
            index: '٠١',
            label: 'تثبيت سكون في القوالب الثلاثة',
            value: 'v30.0.0',
            note: 'ref محدد في pubspec، مش فرع متحرك',
          ),
          SukoonSpecimenRow(
            index: '٠٢',
            label: 'خطة دخان APK',
            value: '٦ خطوات',
            note:
                'توليد، إنشاء، جلب، تحليل، اختبار، بناء — '
                'والمحجوب بيبان محجوب مش ناجح',
            showHairline: false,
          ),
        ],
      ),
    );
  }
}

/// Primary-screen mock rows per template, in ledger style, with
/// the exact sample numbers the generated domain computes.
List<Widget> _primaryMockRows(SukoonAppTemplateV30 template) =>
    switch (template) {
      SukoonAppTemplateV30.store => const <Widget>[
        SukoonSpecimenRow(
          index: '٠١',
          label: 'الكتالوج — دفتر ورقي مجلد',
          value: '245.00 ج.م',
          note: 'المخزون: 34 قطعة، و٥ منتجات تانية في الدفتر',
        ),
        SukoonSpecimenRow(
          index: '٠٢',
          label: 'السلة — ٣ قطع',
          value: '695.61 ج.م',
          note: 'فرعي 619.50، خصم 61.95، شحن 60.00، ضريبة 78.06',
        ),
        SukoonSpecimenRow(
          index: '٠٣',
          label: 'إتمام الشراء — المستحق',
          value: '695.61 ج.م',
          note: 'شامل الشحن والضريبة، بالقرش من غير كسور عائمة',
          showHairline: false,
        ),
      ],
      SukoonAppTemplateV30.education => const <Widget>[
        SukoonSpecimenRow(
          index: '٠١',
          label: 'الكورسات — العربية للناطقين بغيرها',
          value: '37.5٪',
          note: '٩ من ٢٤ درسًا، متبقي ٢٧٠ دقيقة',
        ),
        SukoonSpecimenRow(
          index: '٠٢',
          label: 'الدروس — الدرس الجاي',
          value: 'إنّ وأخواتها',
          note: '٢٠ دقيقة، بعد درسين خلصوا في القائمة',
        ),
        SukoonSpecimenRow(
          index: '٠٣',
          label: 'التقدّم العام المرجّح',
          value: '54.1٪',
          note: '٣٩ من ٧٢ درسًا، متبقي ٣٣ درسًا في ٥٤٠ دقيقة',
          showHairline: false,
        ),
      ],
      SukoonAppTemplateV30.agent => const <Widget>[
        SukoonSpecimenRow(
          index: '٠١',
          label: 'المحادثة — ٤ رسائل',
          value: 'محرّر شغال',
          note: 'حد ٢٠٠٠ حرف وعدّاد متبقي وتقدير رموز معلن',
        ),
        SukoonSpecimenRow(
          index: '٠٢',
          label: 'الأدوات — دفتر الاستدعاءات',
          value: '695ms',
          note: 'أداتان خلصتا، واحدة شغالة، واحدة وقعت',
        ),
        SukoonSpecimenRow(
          index: '٠٣',
          label: 'الجلسة — مفتاح الخدمة',
          value: 'من البيئة',
          note: '--dart-define بس، مش مكتوب في الكود أبدًا',
          showHairline: false,
        ),
      ],
    };

/// Per-template preview: primary screens mock, pre-publish score
/// and findings, file ledger, and the APK smoke plan.
class SukoonV30TemplatePreviewScreen extends StatelessWidget {
  const SukoonV30TemplatePreviewScreen({super.key, required this.project});

  final SukoonTemplateProjectV30 project;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV30 report = project.prePublish();
    final SukoonApkSmokePlanV30 plan = project.smokePlan;
    final List<String> paths = project.textFiles.keys.toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: <Widget>[
          SukoonEditorialHeader(
            eyebrow: '${project.template.labelAr} · قالب v30',
            title:
                '${project.spec.appNameAr}: ${project.fileCount} ملفًا '
                'ودرجة نشر ${report.score} من ١٠٠',
            lede: project.summaryAr,
            numeral: '${report.score}',
          ),
          const SizedBox(height: 24),
          SukoonEditorialHeader(
            eyebrow: 'الشاشات الرئيسية',
            title: project.template.screenLabelsAr.join('، '),
            lede:
                'أرقام تجريبية زي ما الدومين المولّد بيحسبها '
                'بالضبط، ومكتوب عليها إنها تجريبية في القالب.',
            numeral: '03',
          ),
          const SizedBox(height: 16),
          ..._primaryMockRows(project.template),
          const SizedBox(height: 24),
          SukoonEditorialHeader(
            eyebrow: 'فحص ما قبل النشر v30',
            title: report.readyToPublish
                ? 'من غير أخطاء مانعة'
                : 'فيه ${report.errors} أخطاء مانعة',
            lede: report.summaryAr,
            numeral: '${report.score}',
          ),
          const SizedBox(height: 16),
          SukoonSpecimenRow(
            index: '٠١',
            label: 'أخطاء مانعة',
            value: '${report.errors}',
          ),
          SukoonSpecimenRow(
            index: '٠٢',
            label: 'تنبيهات',
            value: '${report.warnings}',
          ),
          SukoonSpecimenRow(
            index: '٠٣',
            label: 'ملحوظات',
            value: '${report.infos}',
            note: 'الفحص نصي — البناء والتجربة على جهاز لسه شرط',
          ),
          SukoonSpecimenRow(
            index: '٠٤',
            label: 'تلميحات ضد السلوب في الكود',
            value: '${report.antiSlopFindings.length}',
            showHairline: false,
          ),
          if (report.findings.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            for (int i = 0; i < report.findings.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: report.findings[i].titleAr,
                value: report.findings[i].severity.labelAr,
                note: report.findings[i].fixAr,
                showHairline: i + 1 < report.findings.length,
              ),
          ],
          const SizedBox(height: 24),
          SukoonEditorialHeader(
            eyebrow: 'خطة دخان APK',
            title: '٦ خطوات، والمحجوب بيبان محجوب',
            lede: plan.summaryAr,
            numeral: '06',
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < plan.steps.length; i++)
            SukoonSpecimenRow(
              index: '${i + 1}'.padLeft(2, '0'),
              label: plan.steps[i].stage.labelAr,
              value: plan.steps[i].status.labelAr,
              note: plan.steps[i].command,
              showHairline: i + 1 < plan.steps.length,
            ),
          const SizedBox(height: 24),
          SukoonEditorialHeader(
            eyebrow: 'ملفات القالب',
            title: '${project.fileCount} ملف في ${project.zipFileName}',
            lede: project.zipResult.summaryAr,
            numeral: '${project.fileCount}',
          ),
          const SizedBox(height: 16),
          for (int i = 0; i < paths.length; i++)
            SukoonSpecimenRow(
              index: '${i + 1}'.padLeft(2, '0'),
              label: paths[i],
              value:
                  '${(project.textFiles[paths[i]]!.length / 1024).toStringAsFixed(1)} ك.ب',
              showHairline: i + 1 < paths.length,
            ),
          for (final String path in project.iconPngs.keys)
            SukoonSpecimenRow(
              index: 'PNG',
              label: path,
              value:
                  '${(project.iconPngs[path]!.length / 1024).toStringAsFixed(1)} ك.ب',
              showHairline: false,
            ),
        ],
      ),
    );
  }
}
