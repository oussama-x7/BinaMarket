import 'package:flutter_test/flutter_test.dart';

import 'package:binamarket/core/services/sentry_service.dart';

void main() {
  group('SentryService', () {
    test('is disabled by default when SENTRY_DSN is empty', () {
      expect(SentryService.dsn, isEmpty);
      expect(SentryService.isDsnEnabled(), isFalse);
      expect(SentryService.isDsnEnabled(''), isFalse);
      expect(SentryService.isDsnEnabled('   '), isFalse);
      expect(SentryService.isDsnEnabled('https://key@sentry.io/1'), isTrue);
    });

    test('initAndRun runs appRunner normally when DSN is empty', () async {
      var ran = false;
      await SentryService.initAndRun(
        () {
          ran = true;
        },
        overrideDsn: '',
      );
      expect(ran, isTrue);
    });

    test('captureException and sendTestError are no-ops and do not throw when DSN is empty', () async {
      await expectLater(
        SentryService.captureException(
          StateError('test'),
          stackTrace: StackTrace.current,
          overrideDsn: '',
        ),
        completes,
      );
      await expectLater(
        SentryService.sendTestError(overrideDsn: ''),
        completes,
      );
    });
  });
}
