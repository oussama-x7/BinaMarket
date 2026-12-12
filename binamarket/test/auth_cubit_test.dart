import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/core/services/auth_service.dart';
import 'package:binamarket/features/auth/data/repositories/auth_repository.dart';
import 'package:binamarket/features/auth/logic/auth_cubit.dart';
import 'package:binamarket/features/auth/logic/auth_state.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';

class FakeAuthService implements AuthService {
  bool supported = true;
  AuthUser? fakeUser;
  AuthFailureCode? nextFailure;
  bool throwGenericOnSignIn = false;

  int signOutCalls = 0;
  String? lastVerifiedPhone;
  int? lastForceResendingToken;
  String? lastVerificationId;
  String? lastSmsCode;
  String? lastUpdatedEmail;

  bool autoVerifyPhone = false;
  String nextVerificationId = 'verif-123';
  int? nextResendToken = 42;

  @override
  bool get isSupported => supported;

  @override
  AuthUser? get currentUser => fakeUser;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (throwGenericOnSignIn) {
      throw Exception('unexpected');
    }
    if (nextFailure != null) {
      throw AuthFailure(nextFailure!);
    }
    fakeUser = AuthUser(
      uid: 'uid-email-1',
      displayName: 'Karim Test',
      email: email,
    );
    return fakeUser!;
  }

  @override
  Future<AuthUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    if (nextFailure != null) {
      throw AuthFailure(nextFailure!);
    }
    fakeUser = AuthUser(
      uid: 'uid-signup-1',
      displayName: name,
      email: email,
    );
    return fakeUser!;
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    if (nextFailure != null) {
      throw AuthFailure(nextFailure!);
    }
    fakeUser = const AuthUser(
      uid: 'uid-google-1',
      displayName: 'Google User',
      email: 'google@example.com',
      photoUrl: 'https://example.com/photo.jpg',
    );
    return fakeUser!;
  }

  @override
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function(AuthUser user) onAutoVerified,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(AuthFailure failure) onFailed,
    required void Function(String verificationId) onTimeout,
  }) async {
    lastVerifiedPhone = phoneNumber;
    lastForceResendingToken = forceResendingToken;

    if (nextFailure != null) {
      onFailed(AuthFailure(nextFailure!));
      return;
    }
    if (autoVerifyPhone) {
      fakeUser = AuthUser(
        uid: 'uid-phone-auto',
        phoneNumber: phoneNumber,
      );
      onAutoVerified(fakeUser!);
      return;
    }
    onCodeSent(nextVerificationId, nextResendToken);
  }

  @override
  Future<AuthUser> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    lastVerificationId = verificationId;
    lastSmsCode = smsCode;
    if (nextFailure != null) {
      throw AuthFailure(nextFailure!);
    }
    fakeUser = AuthUser(
      uid: 'uid-phone-1',
      phoneNumber: lastVerifiedPhone ?? '+213553680175',
    );
    return fakeUser!;
  }

  @override
  Future<void> verifyPhoneNumberForUpdate({
    required String phoneNumber,
    int? forceResendingToken,
    required void Function() onAutoUpdated,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(AuthFailure failure) onFailed,
    required void Function(String verificationId) onTimeout,
  }) async {
    lastVerifiedPhone = phoneNumber;
    lastForceResendingToken = forceResendingToken;
    if (nextFailure != null) {
      onFailed(AuthFailure(nextFailure!));
      return;
    }
    if (autoVerifyPhone) {
      onAutoUpdated();
      return;
    }
    onCodeSent(nextVerificationId, nextResendToken);
  }

  @override
  Future<void> updatePhoneWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    lastVerificationId = verificationId;
    lastSmsCode = smsCode;
    if (nextFailure != null) {
      throw AuthFailure(nextFailure!);
    }
    final existing = fakeUser;
    if (existing != null) {
      fakeUser = AuthUser(
        uid: existing.uid,
        displayName: existing.displayName,
        email: existing.email,
        phoneNumber: lastVerifiedPhone,
        photoUrl: existing.photoUrl,
      );
    }
  }

  @override
  Future<void> sendEmailUpdateVerification(String newEmail) async {
    if (nextFailure != null) {
      throw AuthFailure(nextFailure!);
    }
    lastUpdatedEmail = newEmail;
  }

  @override
  Future<void> signOut() async {
    signOutCalls += 1;
    fakeUser = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late FakeAuthService fakeAuthService;
  late ProfileRepository profileRepo;
  late LocationsRepository locationsRepo;
  late AuthRepository authRepo;

  setUp(() async {
    await DbHelper.instance.openInMemoryForTest();
    fakeAuthService = FakeAuthService();
    profileRepo = ProfileRepository();
    locationsRepo = LocationsRepository();
    authRepo = AuthRepository(
      authService: fakeAuthService,
      profileRepository: profileRepo,
      locationsRepository: locationsRepo,
    );
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  group('AuthCubit', () {
    test('email sign-in success persists remote_id and emits authenticated',
        () async {
      final cubit = AuthCubit(authRepository: authRepo);
      final emitted = <AuthStatus>[];
      final sub = cubit.stream.listen((s) => emitted.add(s.status));

      await cubit.signInWithIdentifier(
        identifier: 'karim@example.com',
        password: 'password123',
      );
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(emitted, [AuthStatus.loading, AuthStatus.authenticated]);
      expect(cubit.state.user?.remoteId, 'uid-email-1');
      expect(cubit.state.user?.email, 'karim@example.com');
      await cubit.close();
    });

    test('email sign-up success saves name, wilaya, and remote_id', () async {
      final cubit = AuthCubit(authRepository: authRepo);

      await cubit.signUpWithIdentifier(
        name: 'Sara Benali',
        identifier: 'sara@example.com',
        password: 'password123',
        wilayaCode: 16,
      );

      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.user?.remoteId, 'uid-signup-1');
      expect(cubit.state.user?.name, 'Sara Benali');
      expect(cubit.state.user?.wilayaCode, 16);
      await cubit.close();
    });

    test('maps every AuthFailureCode on email sign-in/sign-up', () async {
      final codes = [
        AuthFailureCode.invalidEmail,
        AuthFailureCode.weakPassword,
        AuthFailureCode.emailAlreadyInUse,
        AuthFailureCode.invalidCredential,
        AuthFailureCode.wrongPassword,
        AuthFailureCode.userNotFound,
        AuthFailureCode.tooManyRequests,
        AuthFailureCode.networkError,
      ];

      for (final code in codes) {
        final cubit = AuthCubit(authRepository: authRepo);
        fakeAuthService.nextFailure = code;

        await cubit.signInWithIdentifier(
          identifier: 'user@example.com',
          password: 'secret',
        );

        expect(cubit.state.status, AuthStatus.failure);
        expect(cubit.state.errorCode, code);
        await cubit.close();
      }
    });

    test('Google sign-in success, cancel, and failure', () async {
      final cubit = AuthCubit(authRepository: authRepo);

      // Success
      await cubit.signInWithGoogle();
      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.user?.remoteId, 'uid-google-1');
      expect(cubit.state.user?.profileImagePath, 'https://example.com/photo.jpg');

      // Cancelled
      fakeAuthService.nextFailure = AuthFailureCode.cancelled;
      await cubit.signInWithGoogle();
      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.errorCode, AuthFailureCode.cancelled);

      // Missing serverClientId
      fakeAuthService.nextFailure = AuthFailureCode.googleNotConfigured;
      await cubit.signInWithGoogle();
      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.errorCode, AuthFailureCode.googleNotConfigured);

      await cubit.close();
    });

    test('phone codeSent -> submitSmsCode success, wrong code, and resend',
        () async {
      final cubit = AuthCubit(authRepository: authRepo);

      // Invalid phone
      await cubit.signInWithIdentifier(identifier: '12345', password: '');
      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.errorCode, AuthFailureCode.invalidPhoneNumber);

      // Valid DZ phone -> smsCodeSent
      await cubit.signInWithIdentifier(
        identifier: '0553680175',
        password: '',
      );
      expect(fakeAuthService.lastVerifiedPhone, '+213553680175');
      expect(cubit.state.status, AuthStatus.smsCodeSent);
      expect(cubit.state.verificationId, 'verif-123');
      expect(cubit.state.resendToken, 42);

      // Resend passes forceResendingToken
      fakeAuthService.nextVerificationId = 'verif-456';
      fakeAuthService.nextResendToken = 99;
      await cubit.resendSmsCode();
      expect(fakeAuthService.lastForceResendingToken, 42);
      expect(cubit.state.status, AuthStatus.smsCodeSent);
      expect(cubit.state.verificationId, 'verif-456');

      // Wrong SMS code
      fakeAuthService.nextFailure = AuthFailureCode.invalidVerificationCode;
      await cubit.submitSmsCode('000000');
      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.errorCode, AuthFailureCode.invalidVerificationCode);

      // Correct SMS code
      fakeAuthService.nextFailure = null;
      await cubit.submitSmsCode('123456');
      expect(fakeAuthService.lastVerificationId, 'verif-456');
      expect(fakeAuthService.lastSmsCode, '123456');
      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.user?.remoteId, 'uid-phone-1');
      expect(cubit.state.user?.phone, '+213553680175');

      await cubit.close();
    });

    test('continueAsGuest and signOut', () async {
      final cubit = AuthCubit(authRepository: authRepo);

      await cubit.continueAsGuest(
        name: 'Guest User',
        contact: '0550001122',
        wilayaCode: 35,
      );
      expect(cubit.state.status, AuthStatus.authenticated);
      expect(cubit.state.user?.name, 'Guest User');
      expect(cubit.state.user?.remoteId, isNull);

      await cubit.signOut();
      expect(fakeAuthService.signOutCalls, 1);
      expect(cubit.state.status, AuthStatus.signedOut);
      expect(cubit.state.user, isNull);

      await cubit.close();
    });

    test('requestPhoneUpdate sends SMS, resends with token, and confirms update',
        () async {
      fakeAuthService.fakeUser = const AuthUser(
        uid: 'uid-1',
        email: 'user@example.com',
      );
      final cubit = AuthCubit(authRepository: authRepo);

      await cubit.requestPhoneUpdate('0551234567');
      expect(fakeAuthService.lastVerifiedPhone, '+213551234567');
      expect(cubit.state.status, AuthStatus.phoneUpdateSmsSent);
      expect(cubit.state.verificationId, 'verif-123');

      fakeAuthService.nextVerificationId = 'verif-789';
      await cubit.resendPhoneUpdateSmsCode();
      expect(fakeAuthService.lastForceResendingToken, 42);
      expect(cubit.state.verificationId, 'verif-789');

      fakeAuthService.nextFailure = AuthFailureCode.invalidVerificationCode;
      await cubit.confirmPhoneUpdateSmsCode('000000');
      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.errorCode, AuthFailureCode.invalidVerificationCode);

      fakeAuthService.nextFailure = null;
      await cubit.confirmPhoneUpdateSmsCode('654321');
      expect(cubit.state.status, AuthStatus.phoneUpdated);
      expect(fakeAuthService.lastSmsCode, '654321');

      await cubit.close();
    });

    test('requestEmailUpdate sends confirmation email or maps requiresRecentLogin',
        () async {
      fakeAuthService.fakeUser = const AuthUser(
        uid: 'uid-1',
        email: 'old@example.com',
      );
      final cubit = AuthCubit(authRepository: authRepo);

      await cubit.requestEmailUpdate('new@example.com');
      expect(cubit.state.status, AuthStatus.emailVerificationSent);
      expect(cubit.state.pendingEmail, 'new@example.com');
      expect(fakeAuthService.lastUpdatedEmail, 'new@example.com');

      fakeAuthService.nextFailure = AuthFailureCode.requiresRecentLogin;
      await cubit.requestEmailUpdate('another@example.com');
      expect(cubit.state.status, AuthStatus.failure);
      expect(cubit.state.errorCode, AuthFailureCode.requiresRecentLogin);

      await cubit.close();
    });
  });

  group('Platform & local user mapping', () {
    test('FirebaseAuthService is a no-op on unsupported platforms', () async {
      final service = FirebaseAuthService(isSupportedPlatform: () => false);
      expect(service.isSupported, isFalse);
      expect(service.currentUser, isNull);
      await service.signOut();

      await expectLater(
        () => service.signInWithEmail(
          email: 'a@b.com',
          password: 'password123',
        ),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.code,
            'code',
            AuthFailureCode.unsupportedPlatform,
          ),
        ),
      );
    });

    test('upsertFromAuth preserves wilaya/commune/photo on same uid and resets on different uid',
        () async {
      final user1 = await profileRepo.upsertFromAuth(
        remoteId: 'uid-A',
        name: 'User A',
        contact: 'a@example.com',
        wilayaCode: 16,
        communeId: 101,
        photoUrl: 'https://example.com/a.png',
      );
      expect(user1.remoteId, 'uid-A');
      expect(user1.wilayaCode, 16);
      expect(user1.communeId, 101);
      expect(user1.profileImagePath, 'https://example.com/a.png');

      // Same uid -> preserves wilaya, commune, photo
      final user1Again = await profileRepo.upsertFromAuth(
        remoteId: 'uid-A',
        name: 'User A Updated',
        contact: 'a@example.com',
      );
      expect(user1Again.remoteId, 'uid-A');
      expect(user1Again.wilayaCode, 16);
      expect(user1Again.communeId, 101);
      expect(user1Again.profileImagePath, 'https://example.com/a.png');

      // Different uid -> creates separate local user row with fresh fields
      final user2 = await profileRepo.upsertFromAuth(
        remoteId: 'uid-B',
        name: 'User B',
        contact: '+213553680175',
      );
      expect(user2.id, isNot(user1.id));
      expect(user2.remoteId, 'uid-B');
      expect(user2.phone, '+213553680175');
      expect(user2.email, isNull);
      expect(user2.wilayaCode, isNull);
      expect(user2.communeId, isNull);
      expect(user2.profileImagePath, isNull);
      expect((await profileRepo.getOrCreateDefaultUser()).id, user2.id);
    });

    test('normalizeDzPhone handles +2130, 0, and 9-digit local numbers', () {
      expect(AuthRepository.normalizeDzPhone('0553680175'), '+213553680175');
      expect(
        AuthRepository.normalizeDzPhone('+213 0553 68 01 75'),
        '+213553680175',
      );
      expect(AuthRepository.normalizeDzPhone('553680175'), '+213553680175');
      expect(
        AuthRepository.normalizeDzPhone('00213553680175'),
        '+213553680175',
      );
      expect(AuthRepository.normalizeDzPhone('12345'), isNull);
    });
  });
}
