// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// v21 media-session + rich-notification API: pure map round-trips and
// the guarded no-native-side contract. Imports media_session.dart
// directly so this file stays runnable independent of the rest of
// the device barrel.

import 'package:flutter_test/flutter_test.dart';
import 'package:sukoon_device/src/media_session.dart';
import 'package:sukoon_ui/sukoon_ui.dart';

void main() {
  group('v21 media + rich notifications (pure + guarded)', () {
    test('channel spec round-trips through its map', () {
      const SukoonNotificationChannelSpec spec = SukoonNotificationChannelSpec(
        id: 'sukoon_messages',
        name: 'الرسائل',
        importance: SukoonChannelImportance.high,
        vibrationPattern: <int>[0, 80, 60, 80],
        showBadge: true,
      );
      final SukoonNotificationChannelSpec back =
          SukoonNotificationChannelSpec.fromMap(spec.toMap());
      expect(back.id, 'sukoon_messages');
      expect(back.importance, SukoonChannelImportance.high);
      expect(back.importance.androidValue, 4);
      expect(back.vibrationPattern, <int>[0, 80, 60, 80]);
      expect(
        SukoonChannelImportance.fromAndroidValue(99),
        SukoonChannelImportance.defaultImportance,
      );
      expect(SukoonNotificationChannels.presets.length, 5);
      expect(SukoonNotificationChannels.calls.bypassDnd, isTrue);
      expect(SukoonNotificationChannels.media.showBadge, isFalse);
    });

    test('queue map clamps index and carries items', () {
      const SukoonMediaQueue queue = SukoonMediaQueue(
        title: 'قائمة المساء',
        currentIndex: 9,
        items: <SukoonMediaQueueItem>[
          SukoonMediaQueueItem(id: 'a', title: 'أولى'),
          SukoonMediaQueueItem(id: 'b', title: 'ثانية', artist: 'سارة'),
        ],
      );
      final Map<String, Object?> map = queue.toMap();
      expect(map['queueTitle'], 'قائمة المساء');
      expect(map['queueIndex'], 1);
      expect(map['queueCount'], 2);
      expect((map['queueItems']! as List<Object?>).length, 2);
    });

    test('action + reply event maps', () {
      const SukoonRichNotificationAction reply = SukoonRichNotificationAction(
        id: 'reply',
        label: 'رد',
        replyInput: true,
      );
      expect(reply.toMap()['replyInput'], isTrue);
      final SukoonNotificationActionEvent event =
          SukoonNotificationActionEvent.fromMap(<Object?, Object?>{
            'notificationId': 7,
            'actionId': 'reply',
            'replyText': 'تمام، جاي',
            'payload': 'chat:3',
          });
      expect(event.isReply, isTrue);
      expect(event.notificationId, 7);
    });

    test('guarded: no native side returns false/empty/null', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      expect(
        await SukoonRichNotifications.createChannels(
          SukoonNotificationChannels.presets,
        ),
        isFalse,
      );
      expect(await SukoonRichNotifications.listChannels(), isEmpty);
      expect(
        await SukoonRichNotifications.deleteChannel('sukoon_messages'),
        isFalse,
      );
      expect(await SukoonRichNotifications.setBadgeCount(3), isFalse);
      expect(await SukoonRichNotifications.clearBadge(), isFalse);
      expect(await SukoonRichNotifications.badgeCount(), isNull);
      expect(
        await SukoonRichNotifications.showProgress(
          id: 1,
          title: 'تنزيل',
          progress: 0.5,
        ),
        isFalse,
      );
      expect(await SukoonRichNotifications.cancelProgress(1), isFalse);
      expect(
        await SukoonRichNotifications.showGroupSummary(
          id: 2,
          groupKey: 'chat',
          title: 'رسائل',
        ),
        isFalse,
      );
      expect(
        await SukoonRichNotifications.showIncomingCall(
          id: 3,
          callerName: 'سارة',
        ),
        isFalse,
      );
      expect(
        await SukoonMediaSession.update(
          const SukoonNowPlaying(title: 'أغنية', artist: 'فنان'),
          queue: const SukoonMediaQueue(title: 'قائمة'),
          playbackSpeed: 1.5,
          shuffle: true,
          repeatMode: SukoonRepeatMode.all,
        ),
        isFalse,
      );
    });
  });
}
