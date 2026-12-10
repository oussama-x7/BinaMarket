import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/features/notifications/data/repositories/notifications_repository.dart';
import 'package:binamarket/features/notifications/logic/notifications_state.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository _notificationsRepository;
  final ProfileRepository _profileRepository;

  NotificationsCubit({
    required this._notificationsRepository,
    required ProfileRepository profileRepository,
  }) : _profileRepository = profileRepository,
       super(const NotificationsState());

  Future<void> loadNotifications({int? userId}) async {
    emit(
      state.copyWith(
        status: NotificationsStatus.loading,
        errorCode: NotificationsErrorCode.none,
      ),
    );
    try {
      final resolvedUserId =
          userId ?? (await _profileRepository.getOrCreateDefaultUser()).id!;
      await _notificationsRepository.seedDemoIfEmpty(resolvedUserId);
      final items = await _notificationsRepository.getByUser(resolvedUserId);
      final unread = await _notificationsRepository.getUnreadCount(
        resolvedUserId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.success,
          userId: resolvedUserId,
          items: items,
          unreadCount: unread,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorCode: NotificationsErrorCode.loadFailed,
        ),
      );
    }
  }

  void setFilter(String filter) {
    if (state.selectedFilter == filter) return;
    emit(state.copyWith(selectedFilter: filter));
  }

  Future<void> markAsRead(int id) async {
    final uid = state.userId;
    if (uid == null) return;
    try {
      await _notificationsRepository.markAsRead(id);
      final items = await _notificationsRepository.getByUser(uid);
      final unread = await _notificationsRepository.getUnreadCount(uid);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.success,
          items: items,
          unreadCount: unread,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorCode: NotificationsErrorCode.updateFailed,
        ),
      );
    }
  }

  Future<void> markAllAsRead() async {
    final uid = state.userId ?? state.items.firstOrNull?.userId;
    if (uid == null) return;
    try {
      await _notificationsRepository.markAllAsRead(uid);
      final items = await _notificationsRepository.getByUser(uid);
      final unread = await _notificationsRepository.getUnreadCount(uid);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.success,
          items: items,
          unreadCount: unread,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorCode: NotificationsErrorCode.updateFailed,
        ),
      );
    }
  }

  Future<void> addIncomingNotification({
    required String title,
    String? body,
    String? type,
  }) async {
    try {
      final uid =
          state.userId ?? (await _profileRepository.getOrCreateDefaultUser()).id!;
      await _notificationsRepository.insertLocal(
        userId: uid,
        title: title,
        body: body,
        type: type,
      );
      final items = await _notificationsRepository.getByUser(uid);
      final unread = await _notificationsRepository.getUnreadCount(uid);
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.success,
          userId: uid,
          items: items,
          unreadCount: unread,
          errorCode: NotificationsErrorCode.none,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NotificationsStatus.failure,
          errorCode: NotificationsErrorCode.updateFailed,
        ),
      );
    }
  }
}
