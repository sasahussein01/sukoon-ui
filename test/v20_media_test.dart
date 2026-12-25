import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

const SukoonNowPlaying _track = SukoonNowPlaying(
  title: 'بيانو الغروب',
  artist: 'سارة الحلبي',
  album: 'ألبوم الهدوء',
  position: Duration(minutes: 1, seconds: 52),
  duration: Duration(minutes: 3, seconds: 42),
);

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.rtl,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(390, 844)),
    child: SizedBox(width: 390, height: 844, child: child),
  ),
);

void main() {
  test('now playing progress and time format', () {
    expect(_track.progress, closeTo(112 / 222, 0.001));
    expect(SukoonNowPlaying.formatTime(_track.position), '1:52');
    expect(_track.copyWith(isPlaying: false).isPlaying, isFalse);
  });

  testWidgets('lock screen music card pumps square art + controls', (
    WidgetTester tester,
  ) async {
    bool toggled = false;
    await tester.pumpWidget(
      _host(
        ListView(
          children: <Widget>[
            SukoonLockScreenMusicCard(
              track: _track,
              onPlayPause: () => toggled = true,
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('بيانو الغروب'), findsOneWidget);
    expect(find.byType(SukoonAlbumArt), findsOneWidget);
    await tester.tap(find.byIcon(Icons.pause_rounded));
    expect(toggled, isTrue);
  });

  testWidgets('island mirror + media notification + rich cards pump', (
    WidgetTester tester,
  ) async {
    String? action;
    await tester.pumpWidget(
      _host(
        ListView(
          children: const <Widget>[
            SukoonIslandMusicMirror(track: _track, expanded: true),
            SukoonMediaNotificationCard(track: _track),
          ],
        ),
      ),
    );
    await tester.pump();
    expect(find.text('بيانو الغروب'), findsWidgets);

    await tester.pumpWidget(
      _host(
        ListView(
          children: <Widget>[
            SukoonRichNotificationCard(
              kind: SukoonRichNotificationKind.call,
              title: 'ماما',
              body: 'مكالمة واردة',
              onAction: (String a) => action = a,
            ),
            const SukoonRichNotificationCard(
              kind: SukoonRichNotificationKind.progress,
              title: 'تنزيل',
              body: 'جارٍ التنزيل',
              progress: 0.5,
            ),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('رد'));
    expect(action, 'answer');
  });
}
