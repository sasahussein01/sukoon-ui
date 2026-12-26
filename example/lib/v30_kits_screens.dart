import 'package:sukoon_ui/sukoon_ui.dart';
// Direct src import so this demo compiles before the coordinator adds
// the v30 export to lib/sukoon_ui.dart; afterwards both paths name
// the same library, so there is no conflict, and the coordinator may
// drop this import (and the ignore) once the export lands.

// Sukoon UI v30 demo (phase 16, part A) — deeper health / travel /
// food kits as interactive ledgers.
//
// v28 recomposed the kits as screens; v30 makes them working kits.
// Every screen here is live: add water and the ledger recomputes,
// tick the packing list and the progress bar moves, step a cart
// quantity and subtotal/delivery/tax/total re-add themselves to the
// piastre. Sample data comes from the library's sample factories —
// the demo holds no numbers of its own.
//
// Solid surfaces, glass only in the island pill, one sage accent,
// gold seed micro only, Arabic body line-height 1.8, no
// letter-spacing on Arabic. Demo is a catalog; the library is the
// product.
//
// Coordinator hook: V30KitsHubScreen(extraTiles: [...]) appends your
// rows (other v30 features) under a «باقي إصدار ٣٠» rule, after the
// kit rows built here. Pass SukoonLedgerRowV28 rows (or any widget)
// that push their own screens; with no extraTiles the hub shows
// only what this file builds — no placeholder rows.

void _push(BuildContext context, String title, Widget screen) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        extendBody: true,
        appBar: AppBar(title: Text(title)),
        body: screen,
      ),
    ),
  );
}

void _snack(BuildContext context, String messageAr) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(messageAr)));
}

/// Health kit demo page: steps/sleep/water/meds ledger, weekly bars
/// computed from the seven days, water chips and dose rows live.
class V30HealthScreen extends StatelessWidget {
  const V30HealthScreen({super.key, this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SukoonHealthKitV30(
      dark: dark,
      onEventAr: (String messageAr) => _snack(context, messageAr),
    );
  }
}

/// Travel kit demo page: countdown, itinerary, exact budget split,
/// packing checklist that ticks.
class V30TravelScreen extends StatelessWidget {
  const V30TravelScreen({super.key, this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SukoonTravelKitV30(
      dark: dark,
      onEventAr: (String messageAr) => _snack(context, messageAr),
    );
  }
}

/// Food kit demo page: menu steppers, exact cart account, order
/// tracking steps, reorder.
class V30FoodScreen extends StatelessWidget {
  const V30FoodScreen({super.key, this.dark = false});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return SukoonFoodKitV30(
      dark: dark,
      onEventAr: (String messageAr) => _snack(context, messageAr),
    );
  }
}

/// Demo entry for v30 part A, and the v30 hub the coordinator
/// extends: the three interactive kits in light and dark, then
/// [extraTiles]. Every figure on the hub is computed from the
/// library's sample states, so the index itself says facts.
class V30KitsHubScreen extends StatelessWidget {
  const V30KitsHubScreen({super.key, this.extraTiles = const <Widget>[]});

  /// Rows for other v30 features, appended after this file's kit
  /// rows under a «باقي إصدار ٣٠» rule. Empty by default: the hub
  /// then links only screens that exist in this file.
  final List<Widget> extraTiles;

  @override
  Widget build(BuildContext context) {
    const SukoonV28Palette palette = SukoonV28Palette.light;
    final SukoonHealthStateV30 health = sukoonHealthSampleV30();
    final SukoonTravelStateV30 travel = sukoonTravelSampleV30();
    final SukoonFoodStateV30 food = sukoonFoodSampleV30();
    final SukoonCountdownV30 countdown = travel.countdown(DateTime.now());
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
          children: <Widget>[
            SukoonIslandPillV28(
              textAr:
                  'v30 — صحة وسفر وطعام: دفاتر بتتفاعل، '
                  'وكل رقم بيتحسب من حالته',
              palette: palette,
            ),
            const SizedBox(height: 24),
            const SukoonEditorialHeaderV28(
              eyebrow: 'سكون · الإصدار ٣٠ · الكيتس التفاعلية',
              title: '٣ كيتس عميقة: صحة وسفر وطعام، دفتر مش كروت',
              lede:
                  'زوّد ماء، علّم على جرعة، جهّز الشنطة، كبّر السلة — '
                  'كل ضغطة بتغيّر الحالة والأرقام بتتعاد حسابها قدامك.',
              numeral: '30',
              palette: palette,
            ),
            const SizedBox(height: 24),
            SukoonHeroTileV28(
              label: 'سلة الطعام التجريبية شامل التوصيل والضريبة',
              value: food.total.formatAr(),
              caption:
                  'أكل ${food.subtotal.formatAr()} وتوصيل '
                  '${food.deliveryCharged.formatAr()} وضريبة '
                  '${food.tax.formatAr()} — اضغط تفتح كيت الطعام',
              palette: palette,
              onTap: () => _push(context, 'كيت الطعام', const V30FoodScreen()),
            ),
            const SizedBox(height: 28),
            _navRow(
              context,
              '01',
              'كيت الصحة — فاتح',
              '${sukoonFormatIntArV30(health.today.steps)} خطوة',
              'نوم ${health.today.sleepLabelAr} وماء '
                  '${sukoonFormatIntArV30(health.today.waterMl)} مل وجرعات '
                  '${sukoonFormatIntArV30(health.dosesTaken)} من '
                  '${sukoonFormatIntArV30(health.doses.length)}',
              const V30HealthScreen(),
            ),
            _navRow(
              context,
              '02',
              'كيت الصحة — داكن',
              'أرضية صلبة',
              'نفس السجل، sage مرفوع لدرجة تقرأ',
              const V30HealthScreen(dark: true),
            ),
            _navRow(
              context,
              '03',
              'كيت السفر — فاتح',
              '${sukoonFormatIntArV30(countdown.days)} أيام',
              '${travel.destinationAr}، ميزانية '
                  '${travel.plannedTotal.formatAr()} على '
                  '${sukoonFormatIntArV30(travel.travellers)} مسافرين',
              const V30TravelScreen(),
            ),
            _navRow(
              context,
              '04',
              'كيت السفر — داكن',
              travel.remainingTotal.formatAr(),
              'باقي من الميزانية بعد ما اتصرف '
                  '${travel.spentTotal.formatAr()}',
              const V30TravelScreen(dark: true),
            ),
            _navRow(
              context,
              '05',
              'كيت الطعام — فاتح',
              food.total.formatAr(),
              '${sukoonFormatIntArV30(food.itemCount)} أصناف في السلة، '
                  'وآخر طلب ${food.lastOrder!.total.formatAr()}',
              const V30FoodScreen(),
            ),
            _navRow(
              context,
              '06',
              'كيت الطعام — داكن',
              'ضريبة ${food.tax.formatAr()}',
              'ضريبة ${sukoonFormatBasisPointsArV30(food.taxBasisPoints)} '
                  'على الأكل بس، والتوصيل مجاني فوق '
                  '${food.freeDeliveryThreshold.formatAr()}',
              const V30FoodScreen(dark: true),
              last: extraTiles.isEmpty,
            ),
            if (extraTiles.isNotEmpty) ...<Widget>[
              const SizedBox(height: 28),
              Row(
                children: <Widget>[
                  Text(
                    'باقي إصدار ٣٠',
                    style: SukoonTypeScaleV26.title(palette.ink),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(height: 1, color: palette.hairline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...extraTiles,
            ],
          ],
        ),
      ),
    );
  }

  Widget _navRow(
    BuildContext context,
    String index,
    String label,
    String value,
    String note,
    Widget screen, {
    bool last = false,
  }) {
    return SukoonLedgerRowV28(
      index: index,
      label: label,
      value: value,
      note: note,
      showHairline: !last,
      onTap: () => _push(context, label, screen),
    );
  }
}
