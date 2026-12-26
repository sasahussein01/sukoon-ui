import 'package:sukoon_ui/sukoon_ui.dart';

import 'v27_screens.dart';
import 'v28_smart_screens.dart';
import 'v28_subscreens.dart';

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

/// Sukoon UI v28 hub: legacy sub-screens recomposed to the ledger
/// standard, dark archive, voice-feedback learning, duet clock-sync,
/// playlist QR + App Links, deflate project ZIP. Solid surfaces,
/// functional glass only, one sage accent, gold seed micro, no glow.
class V28HubScreen extends StatelessWidget {
  const V28HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: <Widget>[
          const SukoonEditorialHeader(
            eyebrow: 'سكون · الإصدار ٢٨',
            title: 'الشاشات الفرعية نفسها اتعاد تكوينها، مش المراكز بس',
            lede:
                '١٢ شاشة قديمة من المحفظة والوكيل والكيتس بقت دفتر: '
                'بطل برقم محدد وسطور، والدرجة نزلت من ٩٦ لـ٢٢ من ٣٦٠.',
            numeral: '28',
          ),
          const SizedBox(height: 24),
          SukoonAsymmetricTile(
            span: SukoonTileSpan.wide,
            label: 'درجة سلوب الشاشات الفرعية',
            value: '٩٦ ← ٢٢',
            caption: '١٢ شاشة، كل واحدة بعد الإصلاح ٥ أو أقل من ٣٠',
            onTap: () => _push(
              context,
              'شاشات فرعية معاد تكوينها',
              const SukoonV28SubHubScreen(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: SukoonAsymmetricTile(
                  span: SukoonTileSpan.compact,
                  label: 'أرشيف داكن',
                  value: '١٦ مركزًا',
                  caption: 'تباين مقاس ٨٫٥:١ للمميز على الخلفية',
                  onTap: () => _push(
                    context,
                    'شاشات وأرشيف داكن',
                    const SukoonV28SubHubScreen(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SukoonAsymmetricTile(
                  span: SukoonTileSpan.tall,
                  label: 'ذكاء ومولّد',
                  value: 'QR + ZIP',
                  caption: 'تعلم من صوتك، مزامنة دويتو، مشروع مضغوط فعليًا',
                  onTap: () => _push(
                    context,
                    'ذكاء v28',
                    const SukoonV28SmartHubScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => _push(context, 'مركز v27', const V27HubScreen()),
            child: const SukoonSpecimenRow(
              index: '٠١',
              label: 'بوابة سلوب في CI',
              value: 'فحص صورة وكود',
              note: 'أكوام كروت متساوية بتقع، والداكن الهادئ بيعدي بمعايرة خاصة',
            ),
          ),
          const SukoonSpecimenRow(
            index: '٠٢',
            label: 'قائمة أسبوعية',
            value: 'QR وروابط تطبيق',
            note: 'امسح أو افتح الرابط، البصمة والانتهاء زي v27',
          ),
          const SukoonSpecimenRow(
            index: '٠٣',
            label: 'مشروع مولّد',
            value: 'ZIP مضغوط',
            note: 'deflate فعلي بدل التخزين، وفحص APK معلن بصدق',
          ),
        ],
      ),
    );
  }
}
