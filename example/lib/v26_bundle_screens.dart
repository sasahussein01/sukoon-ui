// Sukoon UI v26 part C — bundle studio: full runnable Flutter
// project from a recipe + pre-publish check. Direct import (the v26
// export line lands with the release wiring). Arabic RTL, frosted
// matte glass, black island, petal + gold seed, no glow.

import 'package:sukoon_ui/sukoon_ui.dart';

const _ink = Color(0xFF15231A);
const _sage = Color(0xFF3E5C48);
const _muted = Color(0xFF5A6A5C);
const _cream = Color(0xFFF3EFE3);

TextStyle _t(double size, {FontWeight w = FontWeight.w600, Color? c}) =>
    TextStyle(fontSize: size, fontWeight: w, color: c ?? _ink, height: size >= 20 ? 1.3 : 1.8);

/// Recipe → full project file map, then the pre-publish verdict on
/// the clean tree and on a deliberately dirtied copy (leftover
/// marker + unjustified camera permission), so both states show.
class V26ProjectGenScreen extends StatelessWidget {
  const V26ProjectGenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const SukoonProjectRecipeSpec spec = SukoonProjectRecipeSpec(
      appNameAr: 'محفظتي الهادية',
      appNameEn: 'Calm Wallet',
      packageId: 'com.calmwallet.app',
      preset: SukoonPreset.onyxOlive,
      kits: <SukoonProjectKit>[
        SukoonProjectKit.banking,
        SukoonProjectKit.music,
        SukoonProjectKit.health,
      ],
    );
    final SukoonGeneratedProject project =
        SukoonFlutterProjectGenerator.generateFrom(spec);
    final SukoonPrePublishReport clean = SukoonPrePublishCheck.checkFiles(
      project.files,
    );

    final Map<String, String> dirty = Map<String, String>.of(project.files);
    dirty['lib/main.dart'] =
        '${dirty['lib/main.dart']}\n// TO'
        'DO: اربط الباك إند الحقيقي\n';
    dirty['android/AndroidManifest.sukoon-patch.xml'] =
        '${dirty['android/AndroidManifest.sukoon-patch.xml']}'
        '    <uses-permission android:name="android.permission.CAMERA" />\n';
    final SukoonPrePublishReport dirtyReport = SukoonPrePublishCheck.checkFiles(
      dirty,
    );

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _cream,
        title: const Text('استوديو الحزمة v26 — مشروع كامل من وصفة'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
          children: <Widget>[
            Row(
              children: <Widget>[
                const SukoonGlassSeed(size: 7),
                const SizedBox(width: 8),
                Text(
                  'SUKOON V26 · BUNDLE STUDIO C',
                  style: _t(12.5, w: FontWeight.w700, c: _sage),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('من وصفة… لمشروع بيشتغل', style: _t(27, w: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
              'اسم عربي وإنجليزي، معرّف حزمة، بريست زيتوني ليلي، '
              'وتلات كيتس زجاجية — والمولّد بيطلّع مشروع Flutter '
              'كامل: pubspec مثبّت على v26.0.0، main جاهز للتشغيل، '
              'مقتطفات مانيفست، مواصفة أيقونة، وREADME عربي. '
              'دوس على أي ملف عشان تعاينه.',
              style: _t(14.5, w: FontWeight.w500, c: _muted),
            ),
            const SizedBox(height: 18),
            SukoonProjectGenCard(project: project),
            const SizedBox(height: 22),
            Text(
              'فحص ما قبل النشر — المشروع النضيف',
              style: _t(19, w: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'نفس الملفات اللي فوق، مفحوصة: إصدارات، تثبيت المرجع، '
              'أيقونات، أذونات مبررة، خصوصية، أسرار، ونسخة عربية.',
              style: _t(14, w: FontWeight.w500, c: _muted),
            ),
            const SizedBox(height: 12),
            SukoonPrePublishCard(report: clean),
            const SizedBox(height: 22),
            Text(
              'نفس الفحص — بعد ما وسّخنا المشروع عمدًا',
              style: _t(19, w: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'ضفنا مهمة مؤجلة في الكود وإذن كاميرا من غير تبرير '
              'ولا نص خصوصية — شوف الدرجة والملاحظات العربية '
              'بإصلاحاتها.',
              style: _t(14, w: FontWeight.w500, c: _muted),
            ),
            const SizedBox(height: 12),
            SukoonPrePublishCard(report: dirtyReport),
            const SizedBox(height: 18),
            Text(
              'ملحوظة صادقة: المشروع المولّد نصوص — مجلدات المنصة '
              'من flutter create، والبناء والتجربة على جهازك هم '
              'الإثبات قبل أي إرسال للمتجر.',
              style: _t(13, w: FontWeight.w600, c: _muted),
            ),
          ],
        ),
      ),
    );
  }
}
