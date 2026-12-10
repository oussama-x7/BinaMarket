import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_constants.dart';
import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/services/fcm_message_helpers.dart';
import 'package:binamarket/core/services/fcm_service.dart';
import 'package:binamarket/features/notifications/data/repositories/notifications_repository.dart';
import 'package:binamarket/features/notifications/logic/notifications_cubit.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await DbHelper.instance.openInMemoryForTest();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  group('FcmMessageMapper', () {
    test('maps notification block and known type values', () {
      final experts = FcmMessageMapper.fromRaw(
        messageId: 'm1',
        notificationTitle: 'Expert Reply',
        notificationBody: 'Your plan was reviewed.',
        data: const {'type': 'experts'},
      );
      expect(experts.messageId, 'm1');
      expect(experts.title, 'Expert Reply');
      expect(experts.body, 'Your plan was reviewed.');
      expect(experts.type, NotificationTypes.experts);

      final site = FcmMessageMapper.fromRaw(
        notificationTitle: 'Site Update',
        data: const {'type': 'site'},
      );
      expect(site.type, NotificationTypes.site);

      final quotesOrders = FcmMessageMapper.fromRaw(
        notificationTitle: 'Order Shipped',
        data: const {'type': 'quotes_orders'},
      );
      expect(quotesOrders.type, NotificationTypes.quotesOrders);
    });

    test('maps missing or unknown type to null', () {
      final missing = FcmMessageMapper.fromRaw(
        notificationTitle: 'Hello',
        data: const {},
      );
      expect(missing.type, isNull);

      final unknown = FcmMessageMapper.fromRaw(
        notificationTitle: 'Hello',
        data: const {'type': 'marketing'},
      );
      expect(unknown.type, isNull);
    });

    test('handles data-only and missing title/body safely', () {
      final dataOnly = FcmMessageMapper.fromRaw(
        messageId: 'm-data',
        data: const {
          'title': 'Data Title',
          'body': 'Data Body',
          'type': 'site',
        },
      );
      expect(dataOnly.title, 'Data Title');
      expect(dataOnly.body, 'Data Body');
      expect(dataOnly.type, NotificationTypes.site);

      final emptyMessage = FcmMessageMapper.fromRaw();
      expect(emptyMessage.title, FcmMessageMapper.defaultTitle);
      expect(emptyMessage.body, isNull);
      expect(emptyMessage.type, isNull);
    });
  });

  group('FcmMessageDeduplicator', () {
    test('rejects duplicate messageIds and persists across instances', () async {
      final first = FcmMessageDeduplicator();
      expect(await first.markSeenIfNew('msg-100'), isTrue);
      expect(first.hasSeen('msg-100'), isTrue);
      expect(await first.markSeenIfNew('msg-100'), isFalse);

      // New instance loads from SharedPreferences and still deduplicates
      final second = FcmMessageDeduplicator();
      expect(await second.markSeenIfNew('msg-100'), isFalse);
      expect(await second.markSeenIfNew('msg-101'), isTrue);
    });

    test('allows null or empty messageIds without failing', () async {
      final dedupe = FcmMessageDeduplicator();
      expect(await dedupe.markSeenIfNew(null), isTrue);
      expect(await dedupe.markSeenIfNew(''), isTrue);
      expect(await dedupe.markSeenIfNew('   '), isTrue);
    });
  });

  group('FcmService platform guard', () {
    test('is a no-op on unsupported platforms', () async {
      var callbackCalled = false;
      await FcmService.initializeCore(isSupportedPlatform: () => false);

      final service = FcmService(isSupportedPlatform: () => false);
      expect(service.isSupported, isFalse);

      await service.init(
        onIncomingMessage: (_) async {
          callbackCalled = true;
        },
        onOpenNotifications: () {
          callbackCalled = true;
        },
      );
      await service.dispose();

      expect(callbackCalled, isFalse);
    });
  });

  group('NotificationsCubit.addIncomingNotification', () {
    test('inserts incoming notification into local SQLite and updates unreadCount', () async {
      final notifRepo = NotificationsRepository();
      final profileRepo = ProfileRepository();
      final cubit = NotificationsCubit(
        notificationsRepository: notifRepo,
        profileRepository: profileRepo,
      );

      await cubit.loadNotifications();
      final initialCount = cubit.state.items.length;
      final initialUnread = cubit.state.unreadCount;

      await cubit.addIncomingNotification(
        title: 'Delivery Dispatched',
        body: 'Truck leaving depot now.',
        type: NotificationTypes.quotesOrders,
      );

      expect(cubit.state.items.length, initialCount + 1);
      expect(cubit.state.unreadCount, initialUnread + 1);
      expect(cubit.state.items.first.title, 'Delivery Dispatched');
      expect(cubit.state.items.first.type, NotificationTypes.quotesOrders);
      expect(cubit.state.items.first.isRead, isFalse);

      await cubit.close();
    });
  });
}
