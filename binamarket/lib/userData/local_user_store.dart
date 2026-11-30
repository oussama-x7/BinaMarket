import '../loginScreen/models/register_model.dart';

/// Public account information shown in the header's personal information tab.
class LocalUserProfile {
  const LocalUserProfile({
    required this.id,
    required this.fullName,
    required this.identifier,
    required this.wilaya,
    required this.commune,
  });

  final String id;
  final String fullName;
  final String identifier;
  final String wilaya;
  final String commune;
}

/// Frontend-only account/session store.
///
/// Profiles and credentials live only for the lifetime of the running app.
/// Replace this adapter with a secure authentication service before shipping;
/// passwords are held in memory solely to make the local demo sign-in flow
/// usable and are never included in [LocalUserProfile].
class LocalUserStore {
  final Map<String, _LocalAccount> _accounts = <String, _LocalAccount>{};

  LocalUserProfile? currentUser;

  Future<void> register(RegisterModel registration) async {
    final String key = _normalizeIdentifier(registration.phoneNumberOrEmail);
    if (_accounts.containsKey(key)) {
      throw StateError('An account already exists for this contact.');
    }
    final LocalUserProfile profile = LocalUserProfile(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      fullName: registration.fullName.trim(),
      identifier: registration.phoneNumberOrEmail.trim(),
      wilaya: registration.wilaya,
      commune: registration.commune,
    );
    _accounts[key] = _LocalAccount(
      profile: profile,
      password: registration.password,
    );
    currentUser = profile;
  }

  Future<void> signIn(String identifier, String password) async {
    final _LocalAccount? account =
        _accounts[_normalizeIdentifier(identifier)];
    if (account == null || account.password != password) {
      throw StateError('The contact or password is incorrect.');
    }
    currentUser = account.profile;
  }

  void signOut() {
    currentUser = null;
  }

  static String _normalizeIdentifier(String value) {
    final String normalized = value.trim().toLowerCase();
    if (normalized.contains('@')) return normalized;
    return normalized.replaceAll(RegExp(r'[\s().-]'), '');
  }
}

class _LocalAccount {
  const _LocalAccount({required this.profile, required this.password});

  final LocalUserProfile profile;
  final String password;
}
