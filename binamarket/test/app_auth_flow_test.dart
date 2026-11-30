import 'package:binamarket/app/app.dart';
import 'package:binamarket/loginScreen/models/register_model.dart';
import 'package:binamarket/loginScreen/userData/local_user_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'local account store keeps profile data and verifies sign-in details',
    () async {
      final LocalUserStore store = LocalUserStore();
      const RegisterModel registration = RegisterModel(
        fullName: 'Amina Benali',
        phoneNumberOrEmail: 'amina@example.com',
        password: 'Password123',
        wilaya: 'Boumerdès',
        commune: 'Zemmouri',
      );

      await store.register(registration);
      expect(store.currentUser?.fullName, 'Amina Benali');
      expect(store.currentUser?.wilaya, 'Boumerdès');
      expect(store.currentUser?.commune, 'Zemmouri');

      store.signOut();
      expect(store.currentUser, isNull);
      await store.signIn(' AMINA@example.com ', 'Password123');
      expect(store.currentUser?.identifier, 'amina@example.com');
      await expectLater(
        store.signIn('amina@example.com', 'wrong-password'),
        throwsStateError,
      );
    },
  );

  testWidgets('welcome login button opens the login screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const BinaMarketApp());
    await tester.pump(const Duration(milliseconds: 1800));

    expect(find.text('Get Started'), findsOneWidget);
    final Finder loginButton = find.text('Log In');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'registration opens an empty project dashboard and profile logs out',
    (WidgetTester tester) async {
      await tester.pumpWidget(const BinaMarketApp());
      await tester.pump(const Duration(milliseconds: 1800));

      final Finder getStartedButton = find.text('Get Started');
      await tester.ensureVisible(getStartedButton);
      await tester.tap(getStartedButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      expect(find.text('Create My Account'), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Amina Benali');
      await tester.enterText(find.byType(TextField).at(1), 'amina@example.com');
      await tester.enterText(find.byType(TextField).at(2), 'Password123');

      final Finder wilayaDropdown = find
          .byType(DropdownButtonFormField<String>)
          .first;
      await tester.ensureVisible(wilayaDropdown);
      await tester.tap(wilayaDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adrar').last);
      await tester.pumpAndSettle();

      final Finder communeDropdown = find
          .byType(DropdownButtonFormField<String>)
          .last;
      await tester.ensureVisible(communeDropdown);
      await tester.tap(communeDropdown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Other / not listed').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Zemmouri');

      final Finder createAccount = find.text('Create My Account');
      await tester.ensureVisible(createAccount);
      await tester.tap(createAccount);
      await tester.pumpAndSettle();

      expect(find.text('No Projects Yet'), findsWidgets);
      expect(find.text('Create Your First Project'), findsOneWidget);

      await tester.tap(find.text('Create Your First Project'));
      await tester.pumpAndSettle();
      expect(find.text('Project Details'), findsOneWidget);
      await tester.tap(find.text('House'));
      await tester.enterText(find.byType(TextField).at(0), 'Test Villa');
      await tester.enterText(find.byType(TextField).at(1), '180');
      await tester.enterText(find.byType(TextField).at(2), '2200000');
      final Finder projectWilaya = find.text('Search and select a wilaya');
      await tester.ensureVisible(projectWilaya);
      await tester.tap(projectWilaya);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '35');
      await tester.pumpAndSettle();
      await tester.tap(find.text('35 - Boumerdès'));
      await tester.pumpAndSettle();
      final Finder estimateProject = find.text('Estimate My Project');
      await tester.ensureVisible(estimateProject);
      await tester.tap(estimateProject);
      await tester.pumpAndSettle();
      expect(find.text('No Projects Yet'), findsNothing);
      expect(find.text('Test Villa'), findsOneWidget);

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Personal information'), findsOneWidget);
      expect(find.text('Amina Benali'), findsOneWidget);
      expect(find.text('amina@example.com'), findsOneWidget);
      expect(find.text('Zemmouri'), findsOneWidget);

      await tester.tap(find.text('Log out'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1700));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1700));
      expect(find.text('Get Started'), findsOneWidget);

      final Finder welcomeLogin = find.text('Log In');
      await tester.ensureVisible(welcomeLogin);
      await tester.tap(welcomeLogin);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));
      await tester.enterText(find.byType(TextField).at(0), 'amina@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'Password123');
      final Finder signIn = find.text('Sign In');
      await tester.ensureVisible(signIn);
      await tester.tap(signIn);
      await tester.pumpAndSettle();
      expect(find.text('Test Villa'), findsOneWidget);
      expect(find.text('No Projects Yet'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
