import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/features/notifications/data/repositories/notifications_repository.dart';
import 'package:binamarket/features/notifications/logic/notifications_cubit.dart';
import 'package:binamarket/features/notifications/logic/notifications_state.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late NotificationsRepository notifRepo;
  late ProfileRepository profileRepo;

  setUp(() async {
    await DbHelper.instance.openInMemoryForTest();
    notifRepo = NotificationsRepository();
    profileRepo = ProfileRepository();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test(
      'seeds demo notifications once, tracks unreadCount, markAsRead, markAllAsRead, and cascades on user delete',
      () async {
    final cubit = NotificationsCubit(
      notificationsRepository: notifRepo,
      profileRepository: profileRepo,
    );
    await cubit.loadNotifications();
    expect(cubit.state.status, NotificationsStatus.success);
    expect(cubit.state.items.length, 5);
    expect(cubit.state.unreadCount, 3);

    final firstUnread = cubit.state.items.firstWhere((n) => !n.isRead);
    await cubit.markAsRead(firstUnread.id!);
    expect(cubit.state.unreadCount, 2);

    await cubit.markAllAsRead();
    expect(cubit.state.unreadCount, 0);

    // Deleting user cascades to its notifications
    final uid = cubit.state.userId!;
    await profileRepo.delete(uid);
    expect(await notifRepo.getByUser(uid), isEmpty);

    await cubit.close();
  });

  test('failure path emits NotificationsStatus.failure', () async {
    final cubit = NotificationsCubit(
      notificationsRepository: _FailingNotificationsRepository(),
      profileRepository: profileRepo,
    );
    await cubit.loadNotifications(userId: 1);
    expect(cubit.state.status, NotificationsStatus.failure);
    expect(cubit.state.errorCode, NotificationsErrorCode.loadFailed);
    await cubit.close();
  });
}

class _FailingNotificationsRepository extends NotificationsRepository {
  @override
  Future<void> seedDemoIfEmpty(int userId) {
    throw StateError('Simulated DB error');
  }
}
