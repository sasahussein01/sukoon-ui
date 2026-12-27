// Sukoon Hero Composer template — copy, rename, change the words.
// One hue world, hero scene, one human question, one input, ONE
// primary action, quiet trust row. Read
// skills/sukoon-composition/SKILL.md before changing the layout.
// v71: for a full app flow use hero_flow_app.dart (SukoonHeroFlow).
// ref: v71.0.0
import 'package:sukoon_ui/sukoon_ui.dart';

void main() => runApp(const HeroComposerApp());

class HeroComposerApp extends StatelessWidget {
  const HeroComposerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      home: Scaffold(
        body: SukoonHeroApp(
          world: SukoonHueWorld.sand, // sand | sage | clay | nightSage
          appName: 'اسم تطبيقك',
          appTagline: 'جملة واحدة تقول بيعمل إيه',
          statusPill: 'آخر حدث حقيقي · وقته',
          heroTitle: 'الشيء الحالي',
          heroSub: 'حالته في سطر',
          fromLabel: 'من هنا',
          toLabel: 'إلى هنا',
          question: 'سؤال بشري واحد؟',
          questionSub: 'سطر واحد يشرح ما يمكن لصقه أو كتابته.',
          hint: 'الصق أو اكتب هنا',
          buttonLabel: 'الصق وابدأ',
          actionLabel: 'دخول',
          chipsCaption: 'أو اختر طريقًا أسرع',
          chips: const [
            (Icons.storefront_outlined, 'المتاجر'),
            (Icons.mail_outline, 'البريد'),
          ],
          trustCaption: 'جملة ثقة صادقة واحدة، بلا أرقام مخترعة',
          trustBrands: const [SukoonBrand.visa, SukoonBrand.mastercard],
          onSubmit: (value) {
            // TODO: wire your real action here.
          },
        ),
      ),
    );
  }
}
