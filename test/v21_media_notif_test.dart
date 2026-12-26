import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('v21 channels and drafts', () {
    test('channel presets cover music/messages/calls', () {
      final ids = SukoonChannelSpec.presets.map((c) => c.id).toSet();
      expect(ids, containsAll(<String>['music', 'messages', 'calls']));
      expect(SukoonChannelSpec.byId('music').id, 'music');
    });

    test('importance maps to Android values', () {
      expect(SukoonNotificationImportance.max.androidValue, 5);
      expect(SukoonNotificationImportance.min.androidValue, 1);
    });

    test('draft exports Dart code with kind and actions', () {
      const draft = SukoonNotificationDraft(
        kind: SukoonDesignerKind.messaging,
        title: 'سارة',
        body: 'أهلًا',
        actions: ['رد'],
      );
      final code = draft.toDartCode();
      expect(code, contains('messaging'));
      expect(code, contains('رد'));
    });

    test('badge spec clamps display', () {
      expect(const SukoonBadgeSpec(count: 120).label, '99+');
      expect(const SukoonBadgeSpec(count: 3).label, '3');
    });
  });

  group('v21 media models', () {
    test('queue samples and output devices exist', () {
      expect(SukoonQueueItem.samples, isNotEmpty);
      expect(SukoonOutputDevice.samples, isNotEmpty);
      expect(SukoonLyricLine.samples, isNotEmpty);
    });

    test('kits samples exist', () {
      expect(SukoonRadioStation.samples, isNotEmpty);
      expect(SukoonPodcastEpisode.samples, isNotEmpty);
    });
  });
}
