import 'dart:async' show StreamSubscription, unawaited;
import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'package:binamarket/core/services/fcm_message_helpers.dart';
import 'package:binamarket/firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (!FcmService.defaultIsSupportedPlatform()) return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kDebugMode) {
    debugPrint(
      'FCM background message received: messageId=${message.messageId}',
    );
  }
}

class FcmService {
  static const String channelId = 'binamarket_general';
  static const String channelName = 'BinaMarket Notifications';
  static const String channelDescription =
      'Order updates, construction alerts, and expert messages';
  static const String topicAll = 'all';

  static final FcmService instance = FcmService();

  final bool Function() _isSupportedPlatform;
  final FcmMessageDeduplicator _deduplicator;
  final FlutterLocalNotificationsPlugin _localNotifications;

  bool _initialized = false;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;

  FcmService({
    bool Function()? isSupportedPlatform,
    FcmMessageDeduplicator? deduplicator,
    FlutterLocalNotificationsPlugin? localNotifications,
  })  : _isSupportedPlatform =
            isSupportedPlatform ?? defaultIsSupportedPlatform,
        _deduplicator = deduplicator ?? FcmMessageDeduplicator(),
        _localNotifications =
            localNotifications ?? FlutterLocalNotificationsPlugin();

  static bool defaultIsSupportedPlatform() {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  bool get isSupported => _isSupportedPlatform();

  static Future<void> initializeCore({
    bool Function()? isSupportedPlatform,
  }) async {
    final supported = (isSupportedPlatform ?? defaultIsSupportedPlatform)();
    if (!supported) return;

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  Future<void> init({
    required Future<void> Function(FcmNotificationPayload payload)
        onIncomingMessage,
    required void Function() onOpenNotifications,
  }) async {
    if (!isSupported || _initialized) return;
    _initialized = true;

    await _deduplicator.load();
    await _initLocalNotifications(onOpenNotifications: onOpenNotifications);

    final messaging = FirebaseMessaging.instance;
    try {
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('FCM requestPermission failed: $e');
      }
    }

    try {
      // `getToken()` returns the FCM registration token used by Firebase Console
      // and topic/device test messaging in firebase_messaging 17.x.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (kDebugMode) {
        debugPrint('FCM token: $token');
      }
      // TODO: Register FCM token on the Flask backend.
    } catch (e) {
      if (kDebugMode) {
        debugPrint('FCM getToken failed: $e');
      }
    }

    // ignore: deprecated_member_use
    _tokenRefreshSub = messaging.onTokenRefresh.listen((newToken) {
      if (kDebugMode) {
        debugPrint('FCM token refreshed: $newToken');
      }
      // TODO: Re-register refreshed FCM token on the Flask backend.
    });

    try {
      await messaging.subscribeToTopic(topicAll);
      if (kDebugMode) {
        debugPrint('FCM subscribed to topic "$topicAll"');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('FCM subscribeToTopic("$topicAll") failed: $e');
      }
    }

    _onMessageSub = FirebaseMessaging.onMessage.listen((message) {
      unawaited(
        _handleForegroundMessage(
          message,
          onIncomingMessage: onIncomingMessage,
        ),
      );
    });

    _onMessageOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      unawaited(
        _handleOpenedMessage(
          msg,
          onIncomingMessage: onIncomingMessage,
          onOpenNotifications: onOpenNotifications,
        ),
      );
    });

    try {
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        await _handleOpenedMessage(
          initialMessage,
          onIncomingMessage: onIncomingMessage,
          onOpenNotifications: onOpenNotifications,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('FCM getInitialMessage failed: $e');
      }
    }
  }

  Future<void> _initLocalNotifications({
    required void Function() onOpenNotifications,
  }) async {
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (_) => onOpenNotifications(),
    );

    const channel = AndroidNotificationChannel(
      channelId,
      channelName,
      description: channelDescription,
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _handleForegroundMessage(
    RemoteMessage message, {
    required Future<void> Function(FcmNotificationPayload payload)
        onIncomingMessage,
  }) async {
    final payload = _mapRemoteMessage(message);
    final isNew = await _deduplicator.markSeenIfNew(payload.messageId);
    if (isNew) {
      await onIncomingMessage(payload);
    }

    final notificationId =
        (payload.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch) &
            0x7fffffff;
    await _localNotifications.show(
      id: notificationId,
      title: payload.title,
      body: payload.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> _handleOpenedMessage(
    RemoteMessage message, {
    required Future<void> Function(FcmNotificationPayload payload)
        onIncomingMessage,
    required void Function() onOpenNotifications,
  }) async {
    final payload = _mapRemoteMessage(message);
    final isNew = await _deduplicator.markSeenIfNew(payload.messageId);
    if (isNew) {
      await onIncomingMessage(payload);
    }
    onOpenNotifications();
  }

  static FcmNotificationPayload _mapRemoteMessage(RemoteMessage message) {
    return FcmMessageMapper.fromRaw(
      messageId: message.messageId,
      notificationTitle: message.notification?.title,
      notificationBody: message.notification?.body,
      data: message.data,
    );
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
    await _onMessageOpenedAppSub?.cancel();
    _tokenRefreshSub = null;
    _onMessageSub = null;
    _onMessageOpenedAppSub = null;
    _initialized = false;
  }
}
