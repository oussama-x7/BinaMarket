import 'package:shared_preferences/shared_preferences.dart';

import 'package:binamarket/core/database/db_constants.dart';

class FcmNotificationPayload {
  final String? messageId;
  final String title;
  final String? body;
  final String? type;

  const FcmNotificationPayload({
    required this.messageId,
    required this.title,
    required this.body,
    required this.type,
  });
}

abstract final class FcmMessageMapper {
  static const String defaultTitle = 'BinaMarket';

  static String? mapType(Object? rawType) {
    if (rawType is! String) return null;
    switch (rawType.trim()) {
      case NotificationTypes.experts:
        return NotificationTypes.experts;
      case NotificationTypes.site:
        return NotificationTypes.site;
      case NotificationTypes.quotesOrders:
        return NotificationTypes.quotesOrders;
      default:
        return null;
    }
  }

  static FcmNotificationPayload fromRaw({
    String? messageId,
    String? notificationTitle,
    String? notificationBody,
    Map<String, dynamic> data = const {},
  }) {
    final rawTitle = notificationTitle ?? data['title']?.toString();
    final trimmedTitle = rawTitle?.trim();
    final title = (trimmedTitle != null && trimmedTitle.isNotEmpty)
        ? trimmedTitle
        : defaultTitle;

    final rawBody = notificationBody ?? data['body']?.toString();
    final trimmedBody = rawBody?.trim();
    final body =
        (trimmedBody != null && trimmedBody.isNotEmpty) ? trimmedBody : null;

    return FcmNotificationPayload(
      messageId: messageId,
      title: title,
      body: body,
      type: mapType(data['type']),
    );
  }
}

class FcmMessageDeduplicator {
  static const String prefsKey = 'fcm_handled_message_ids';
  static const int maxStoredIds = 100;

  final List<String> _orderedIds = <String>[];
  final Set<String> _idSet = <String>{};
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(prefsKey) ?? const <String>[];
    for (final id in stored) {
      if (_idSet.add(id)) {
        _orderedIds.add(id);
      }
    }
    _loaded = true;
  }

  bool hasSeen(String? messageId) {
    if (messageId == null || messageId.trim().isEmpty) return false;
    return _idSet.contains(messageId.trim());
  }

  /// Marks [messageId] as seen and returns `true` if it has not been handled
  /// yet (or if [messageId] is null/empty). Returns `false` for duplicates.
  Future<bool> markSeenIfNew(String? messageId) async {
    await load();
    final normalized = messageId?.trim();
    if (normalized == null || normalized.isEmpty) {
      return true;
    }
    if (!_idSet.add(normalized)) {
      return false;
    }
    _orderedIds.add(normalized);
    while (_orderedIds.length > maxStoredIds) {
      final removed = _orderedIds.removeAt(0);
      _idSet.remove(removed);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(prefsKey, _orderedIds);
    return true;
  }
}
