import 'package:sukoon_ui/sukoon_ui.dart';

// Sukoon UI v26 hub — built to the anti-slop rules in
// docs/ANTI_SLOP.md: solid calm surface, one sage accent, gold only
// as the seed micro-mark, ledger rows instead of equal card stacks,
// specific Arabic copy with numbers, Arabic body line-height 1.8,
// no letter-spacing on Arabic, 4px grid, glass only in the island.

class V26HubScreen extends StatelessWidget {
  const V26HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
        children: [
          const SukoonEditorialHeader(
            eyebrow: 'سكون · الإصدار ٢٦',
            title: 'تصميم بلا سلوب، وذكاء يتعلم من الرفض',
            lede: 'تدقيق ١٥ بندًا على كل شاشة رئيسية، زجاج وظيفي فقط '
                'للجزيرة والدوك، وأسطح صلبة هادئة في الباقي.',
            numeral: '26',
          ),
          const SizedBox(height: 24),
          const SukoonAsymmetricTile(
            span: SukoonTileSpan.wide,
            label: 'درجة السلوب بعد الإصلاح',
            value: '0/30',
            caption: 'كانت 13/30 في الرئيسية الزجاجية v14 — الهدف ≤5 قبل الشحن',
          ),
          const SizedBox(height: 12),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SukoonAsymmetricTile(
                  span: SukoonTileSpan.compact,
                  label: 'اختبارات v26',
                  value: '75',
                  caption: 'تدقيق + ذكاء + توليد مشروع',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: SukoonAsymmetricTile(
                  span: SukoonTileSpan.tall,
                  label: 'دين نوم الأسبوع',
                  value: '٣٫٥ ساعة',
                  caption: 'الموعد يتقدم ١٥ دقيقة كل ليلة لحد ما يتصفر',
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const SukoonSpecimenRow(
            index: '01',
            label: 'تدقيق ضد السلوب',
            value: 'قبل / بعد',
            note: 'كروت متساوية وتدرجات بره، دفتر وهرمية جوه',
          ),
          const SukoonSpecimenRow(
            index: '02',
            label: '«مش ده السبب»',
            value: 'تعلم من الرفض',
            note: 'أوزان العوامل تتعدل، وخط «ماذا لو» من ٨ صباحًا لـ١١ مساءً',
          ),
          const SukoonSpecimenRow(
            index: '03',
            label: 'غرفة دويتو',
            value: '٦ مغنين',
            note: 'عدالة تأخير شبكة وقائمة أسبوعية قابلة للمشاركة',
          ),
          const SukoonSpecimenRow(
            index: '04',
            label: 'وصول متعدد الوسائط',
            value: 'مشي · مترو · سيارة',
            note: 'مخاطر تبديل وثقة، ومؤقتات طبخ متوازية من وقت التقديم',
          ),
          const SukoonSpecimenRow(
            index: '05',
            label: 'مشروع من وصفة',
            value: 'Flutter كامل',
            note: 'فحص ما قبل نشر: أسرار، أذونات، أيقونات، ref مثبت',
            showHairline: false,
          ),
        ],
      ),
    );
  }
}
