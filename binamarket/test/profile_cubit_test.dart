import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/database/db_helper.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/profile/logic/profile_cubit.dart';
import 'package:binamarket/features/profile/logic/profile_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late ProfileRepository profileRepo;
  late LocationsRepository locationsRepo;

  setUp(() async {
    await DbHelper.instance.openInMemoryForTest();
    profileRepo = ProfileRepository();
    locationsRepo = LocationsRepository();
  });

  tearDown(() async {
    await DbHelper.instance.closeForTest();
  });

  test('init is idempotent and updateProfile persists across reload', () async {
    final cubit = ProfileCubit(
      profileRepository: profileRepo,
      locationsRepository: locationsRepo,
    );
    await cubit.init();
    expect(cubit.state.status, ProfileStatus.success);
    expect(cubit.state.user?.name, 'Oussama Bouziane');

    await cubit.init();
    expect((await profileRepo.getAll()).length, 1);

    await cubit.signInOrRegister(
      name: 'Ahmed Ali',
      contact: '0550112233',
      wilayaCode: 16,
    );
    expect(cubit.state.isLoggedIn, isTrue);
    expect(cubit.state.user?.name, 'Ahmed Ali');

    await cubit.updateProfile(
      name: 'Ahmed Updated',
      email: 'ahmed@example.com',
      phone: '0550998877',
      wilayaCode: 35,
      address: 'Lot 12 Zemmouri',
      profileImagePath: '/tmp/avatar.png',
    );
    expect(cubit.state.action, ProfileAction.updated);

    // Reload in a new cubit instance
    final cubit2 = ProfileCubit(
      profileRepository: profileRepo,
      locationsRepository: locationsRepo,
    );
    await cubit2.init();
    expect(cubit2.state.user?.name, 'Ahmed Updated');
    expect(cubit2.state.user?.wilayaCode, 35);
    expect(cubit2.state.user?.address, 'Lot 12 Zemmouri');
    expect(cubit2.state.user?.profileImagePath, '/tmp/avatar.png');

    cubit2.logout();
    expect(cubit2.state.isLoggedIn, isFalse);

    await cubit.close();
    await cubit2.close();
  });

  test('failure path emits ProfileStatus.failure', () async {
    final cubit = ProfileCubit(
      profileRepository: _FailingProfileRepository(),
      locationsRepository: locationsRepo,
    );
    await cubit.init();
    expect(cubit.state.status, ProfileStatus.failure);
    expect(cubit.state.errorCode, ProfileErrorCode.loadFailed);
    await cubit.close();
  });
}

class _FailingProfileRepository extends ProfileRepository {
  @override
  Future<Never> getOrCreateDefaultUser({
    String name = 'Oussama Bouziane',
    String email = 'oussama.bouziane@ensia.edu.dz',
    String phone = '0553680175',
    int wilayaCode = 35,
    String address = 'Lot B-14, Zemmouri',
  }) {
    throw StateError('Simulated DB error');
  }
}
