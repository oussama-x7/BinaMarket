import 'dart:async' show FutureOr;

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:sentry_flutter/sentry_flutter.dart';

abstract final class SentryService {
  static const String dsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: '',
  );

  static const bool isTestMode = bool.fromEnvironment(
    'SENTRY_TEST',
    defaultValue: false,
  );

  static bool isDsnEnabled([String? overrideDsn]) {
    return (overrideDsn ?? dsn).trim().isNotEmpty;
  }

  static Future<void> initAndRun(
    FutureOr<void> Function() appRunner, {
    String? overrideDsn,
  }) async {
    final effectiveDsn = (overrideDsn ?? dsn).trim();
    if (effectiveDsn.isEmpty) {
      await appRunner();
      return;
    }

    await SentryFlutter.init(
      (options) {
        options.dsn = effectiveDsn;
        options.sendDefaultPii = false;
        options.tracesSampleRate = 0.2;
      },
      appRunner: appRunner,
    );
  }

  static Future<void> captureException(
    Object exception, {
    StackTrace? stackTrace,
    String? overrideDsn,
  }) async {
    if (!isDsnEnabled(overrideDsn)) return;
    try {
      await Sentry.captureException(exception, stackTrace: stackTrace);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryService.captureException failed: $e');
      }
    }
  }

  static Future<void> sendTestError({String? overrideDsn}) async {
    if (!kDebugMode) return;
    if (!isDsnEnabled(overrideDsn)) {
      debugPrint('SentryService.sendTestError skipped: SENTRY_DSN is empty');
      return;
    }
    await captureException(
      StateError('Sentry test error from BinaMarket'),
      stackTrace: StackTrace.current,
      overrideDsn: overrideDsn,
    );
  }

  static void setUserId(String? uid, {String? overrideDsn}) {
    if (!isDsnEnabled(overrideDsn)) return;
    try {
      Sentry.configureScope((scope) {
        scope.setUser(
          (uid != null && uid.trim().isNotEmpty)
              ? SentryUser(id: uid.trim())
              : null,
        );
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('SentryService.setUserId failed: $e');
      }
    }
  }
}
