import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v29 demo (part C) — full app templates + pre-publish
// check v29, plus the CI slop gate over all screenshots.
//
// Two complete project templates (music, wallet) generated from a
// recipe: pinned pubspec, real kit home screen, ledger screens,
// Arabic README, real PNG icons, deflate ZIP. The picker below is
// a ledger; tapping a template opens its pre-publish score view
// (score, Arabic findings, file ledger). Solid surfaces, glass
// functional only inside the kits, one sage accent, gold seed
// micro, Arabic line-height 1.8, no letter-spacing on Arabic.
//
// Coordinator: export SukoonV29ProjectHubScreen from the demo hub
// lib/sukoon_ui.dart exports.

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

/// Demo entry for v29 part C: template picker ledger + pre-publish
/// score views. Projects are generated once in initState —
/// generation packs real ZIPs, so it never runs inside build.
class SukoonV29ProjectHubScreen extends StatefulWidget {
  const SukoonV29ProjectHubScreen({super.key});

  @override
  State<SukoonV29ProjectHubScreen> createState() =>
      _SukoonV29ProjectHubScreenState();
}

class _SukoonV29ProjectHubScreenState extends State<SukoonV29ProjectHubScreen> {
  late final List<SukoonTemplateProjectV29> _projects;

  @override
  void initState() {
    super.initState();
    _projects = SukoonProjectTemplatesV29.generateAll();
  }

  @override
  Widget build(BuildContext context) {
    final SukoonTemplateProjectV29 music = _projects[0];
    final SukoonTemplateProjectV29 wallet = _projects[1];
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: <Widget>[
          const SukoonEditorialHeader(
            eyebrow: 'سكون · الإصدار ٢٩',
            title: 'قالبان كاملان: موسيقى ومحفظة، جاهزان للفك والتشغيل',
            lede:
                'كل قالب مشروع Flutter كامل مثبّت على v29.0.0: '
                'شاشة كيت حقيقية، شاشات دفترية، أيقونات PNG، '
                'وZIP مضغوط — وفحص ما قبل نشر بدرجة من ١٠٠.',
            numeral: '29',
          ),
          const SizedBox(height: 24),
          SukoonAsymmetricTile(
            span: SukoonTileSpan.wide,
            label: 'قالب الموسيقى — سكون ميوزك',
            value: '${music.fileCount} ملف',
            caption:
                'SukoonGlassMusicKit + مكتبة دفترية + إعدادات، '
                'ZIP ${(music.zipBytes.length / 1024).toStringAsFixed(0)} '
                'كيلوبايت، فحص النشر ${music.prePublish().score}/100',
            onTap: () => _push(
              context,
              'قالب الموسيقى — فحص ما قبل النشر',
              SukoonV29PrePublishScreen(project: music),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: SukoonAsymmetricTile(
                  span: SukoonTileSpan.tall,
                  label: 'قالب المحفظة — سكون محفظة',
                  value: '${wallet.fileCount} ملف',
                  caption:
                      'SukoonGlassBankingKit + حركات دفترية + أمان، '
                      'فحص النشر ${wallet.prePublish().score}/100',
                  onTap: () => _push(
                    context,
                    'قالب المحفظة — فحص ما قبل النشر',
                    SukoonV29PrePublishScreen(project: wallet),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SukoonAsymmetricTile(
                  span: SukoonTileSpan.compact,
                  label: 'بوابة السلوب في CI',
                  value: 'كل الصور',
                  caption:
                      'تقرير PR بجدول لكل لقطة، والقديم المعروف '
                      'في baseline — الفشل للتراجع الجديد بس',
                  onTap: () => _push(
                    context,
                    'قوالب التطبيقات — دفتر',
                    SukoonV29TemplateLedgerScreen(projects: _projects),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SukoonProjectTemplatesCardV29(
            projects: _projects,
            onTemplateTap: (SukoonAppTemplateV29 template) {
              final SukoonTemplateProjectV29 project = _projects.firstWhere(
                (SukoonTemplateProjectV29 p) => p.template == template,
              );
              _push(
                context,
                '${template.labelAr} — فحص ما قبل النشر',
                SukoonV29PrePublishScreen(project: project),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Template picker ledger: one row per template with file count,
/// kit, ZIP size and pre-publish score; tap opens the score view.
class SukoonV29TemplateLedgerScreen extends StatelessWidget {
  const SukoonV29TemplateLedgerScreen({super.key, required this.projects});

  final List<SukoonTemplateProjectV29> projects;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: <Widget>[
          const SukoonEditorialHeader(
            eyebrow: 'قوالب v29 · دفتر الاختيار',
            title: 'قالبان، وكل واحد مشروع كامل مش شاشة تجريبية',
            lede:
                'الفرق بينهما الشاشة الرئيسية والأذونات: الموسيقى '
                'بتعلن جلسة وسائط، والمحفظة لأ.',
            numeral: '02',
          ),
          const SizedBox(height: 24),
          for (int i = 0; i < projects.length; i++)
            GestureDetector(
              onTap: () => _push(
                context,
                '${projects[i].template.labelAr} — فحص ما قبل النشر',
                SukoonV29PrePublishScreen(project: projects[i]),
              ),
              child: SukoonSpecimenRow(
                index: i == 0 ? '٠١' : '٠٢',
                label:
                    '${projects[i].template.labelAr} — '
                    '${projects[i].spec.appNameAr}',
                value: '${projects[i].prePublish().score}/100',
                note:
                    '${projects[i].fileCount} ملف · '
                    '${projects[i].template.kitWidgetName} · '
                    '${projects[i].zipFileName}',
                showHairline: i + 1 < projects.length,
              ),
            ),
          const SizedBox(height: 24),
          const SukoonSpecimenRow(
            index: '٠٣',
            label: 'تثبيت سكون في القالبين',
            value: 'v29.0.0',
            note: 'ref محدد في pubspec، مش فرع متحرك',
            showHairline: false,
          ),
        ],
      ),
    );
  }
}

/// Pre-publish score view for one generated template: score,
/// verdict, Arabic findings with fixes, and the file ledger.
class SukoonV29PrePublishScreen extends StatelessWidget {
  const SukoonV29PrePublishScreen({super.key, required this.project});

  final SukoonTemplateProjectV29 project;

  @override
  Widget build(BuildContext context) {
    final SukoonPrePublishReportV29 report = project.prePublish();
    final List<String> paths = project.textFiles.keys.toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: <Widget>[
          SukoonEditorialHeader(
            eyebrow: '${project.template.labelAr} · فحص ما قبل النشر v29',
            title:
                'الدرجة ${report.score} من ١٠٠ — '
                '${report.readyToPublish ? 'من غير أخطاء مانعة' : 'فيه أخطاء مانعة'}',
            lede: report.summaryAr,
            numeral: '${report.score}',
          ),
          const SizedBox(height: 24),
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
          const SizedBox(height: 24),
          if (report.findings.isEmpty)
            const SukoonSpecimenRow(
              index: '—',
              label: 'الملاحظات',
              value: 'مفيش',
              note: 'الفحص عدّى من غير أي ملاحظة',
              showHairline: false,
            )
          else
            for (int i = 0; i < report.findings.length; i++)
              SukoonSpecimenRow(
                index: '${i + 1}'.padLeft(2, '0'),
                label: report.findings[i].titleAr,
                value: report.findings[i].severity.labelAr,
                note: report.findings[i].fixAr,
                showHairline: i + 1 < report.findings.length,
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
