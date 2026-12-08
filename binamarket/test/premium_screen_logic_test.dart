import 'package:binamarket/core/localization/locale_cubit.dart';
import 'package:binamarket/features/premium/data/models/premium_request_model.dart';
import 'package:binamarket/features/premium/data/models/professional_model.dart';
import 'package:binamarket/features/premium/data/repositories/premium_repository.dart';
import 'package:binamarket/features/premium/logic/premium_cubit.dart';
import 'package:binamarket/features/premium/logic/premium_state.dart';
import 'package:binamarket/features/premium/presentation/screens/premiumScreen.dart';
import 'package:binamarket/features/premium/logic/premiumScreenLogic.dart';
import 'package:binamarket/features/profile/data/models/profile_model.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PremiumScreenLogic', () {
    late PremiumScreenLogic logic;

    setUp(() {
      logic = PremiumScreenLogic();
    });

    tearDown(() {
      logic.dispose();
    });

    test('provides the premium service catalogue and experts', () {
      expect(PremiumScreenLogic.services, hasLength(4));
      expect(PremiumScreenLogic.professionals, hasLength(3));
      expect(logic.frame, PremiumScreenFrame.catalogue);
    });

    test('selects a service and prepares its request form', () {
      final service = PremiumScreenLogic.services[2];
      logic.requestService(service);

      expect(logic.frame, PremiumScreenFrame.request);
      expect(logic.selectedService, service);
      expect(logic.selectedProfessional.name, 'Yacine Benali');
    });

    test('submits the selected project, brief, and preferred contact mode', () {
      final service = PremiumScreenLogic.services[3];
      logic.requestService(service);
      logic.selectProject(PremiumScreenLogic.projects[1]);
      logic.selectContactMode(PremiumContactMode.whatsapp);
      logic.updateRequestBrief('Please review my budget.');

      final request = logic.submitRequest();

      expect(request.service, service);
      expect(request.professional.name, 'Samia Mansouri');
      expect(request.project, PremiumScreenLogic.projects[1]);
      expect(request.brief, 'Please review my budget.');
      expect(request.contactMode, PremiumContactMode.whatsapp);
      expect(logic.lastSubmittedRequest, same(request));
      expect(logic.frame, PremiumScreenFrame.catalogue);
    });
  });

  testWidgets('opens and submits an expert request from the catalogue', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final profileRepo = _FakeProfileRepository();
    final projectsRepo = _FakeProjectsRepository();
    final premiumRepo = _FakePremiumRepository();
    final projectsCubit = ProjectsCubit(
      projectsRepository: projectsRepo,
      profileRepository: profileRepo,
    );
    final premiumCubit = PremiumCubit(
      premiumRepository: premiumRepo,
      profileRepository: profileRepo,
    );
    await tester.runAsync(() async {
      await projectsCubit.init();
      await premiumCubit.loadPremium();
    });

    PremiumRequest? submittedRequest;

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ProjectsCubit>.value(value: projectsCubit),
          BlocProvider<PremiumCubit>.value(value: premiumCubit),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: LocaleCubit.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: PremiumScreen(
            onRequestSubmitted: (request) => submittedRequest = request,
          ),
        ),
      ),
    );

    expect(find.text('Work with Certified Experts'), findsOneWidget);
    expect(find.text('Recommended Professionals'), findsOneWidget);

    await tester.tap(find.text('3D Design'));
    await tester.pumpAndSettle();

    expect(find.text('3D Design'), findsWidgets);

    await tester.ensureVisible(find.text('WhatsApp'));
    await tester.tap(find.text('WhatsApp'));
    await tester.pump();
    await tester.ensureVisible(find.text('Send Request'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Request'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(premiumCubit.state.errorCode, PremiumErrorCode.none);
    expect(submittedRequest, isNotNull);
    expect(submittedRequest!.service.name, '3D Design');
    expect(submittedRequest!.contactMode, PremiumContactMode.whatsapp);
    expect(find.text('Request Sent!'), findsOneWidget);

    await projectsCubit.close();
    await premiumCubit.close();
  });
}

class _FakeProfileRepository extends ProfileRepository {
  @override
  Future<UserModel> getOrCreateDefaultUser({
    String name = 'Oussama Bouziane',
    String email = 'oussama.bouziane@ensia.edu.dz',
    String phone = '0553680175',
    int wilayaCode = 35,
    String address = 'Lot B-14, Zemmouri',
  }) async {
    return UserModel(
      id: 1,
      name: name,
      email: email,
      phone: phone,
      wilayaCode: wilayaCode,
      address: address,
      createdAt: '2026-01-01T00:00:00Z',
    );
  }
}

class _FakeProjectsRepository extends ProjectsRepository {
  @override
  Future<List<ProjectSummary>> getSummariesByUser(int userId) async => [];
}

class _FakePremiumRepository extends PremiumRepository {
  final List<PremiumRequestModel> _requests = [];

  @override
  Future<void> seedProfessionalsIfEmpty() async {}

  @override
  Future<List<ProfessionalModel>> getProfessionals({String? specialty}) async =>
      [];

  @override
  Future<List<PremiumRequestModel>> getRequestsByUser(int userId) async =>
      List.unmodifiable(_requests);

  @override
  Future<int> insert(PremiumRequestModel request) async {
    final id = _requests.length + 1;
    _requests.add(request);
    return id;
  }
}
