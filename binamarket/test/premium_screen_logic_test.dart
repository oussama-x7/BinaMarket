import 'package:binamarket/features/premium/presentation/screens/premiumScreen.dart';
import 'package:binamarket/features/premium/logic/premiumScreenLogic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
    PremiumRequest? submittedRequest;

    await tester.pumpWidget(
      MaterialApp(
        home: PremiumScreen(
          onRequestSubmitted: (request) => submittedRequest = request,
        ),
      ),
    );

    expect(find.text('Faites appel à des experts'), findsOneWidget);
    expect(find.text('Professionnels recommandés'), findsOneWidget);

    await tester.tap(find.text('Conception 3D'));
    await tester.pumpAndSettle();

    expect(find.text('Demander un expert'), findsOneWidget);
    expect(find.text('Conception 3D'), findsOneWidget);

    await tester.ensureVisible(find.text('WhatsApp'));
    await tester.tap(find.text('WhatsApp'));
    await tester.pump();
    await tester.ensureVisible(find.text('Envoyer la demande'));
    await tester.tap(find.text('Envoyer la demande'));
    await tester.pumpAndSettle();

    expect(submittedRequest, isNotNull);
    expect(submittedRequest!.service.name, 'Conception 3D');
    expect(submittedRequest!.contactMode, PremiumContactMode.whatsapp);
    expect(find.text('Demande envoyée !'), findsOneWidget);
  });
}
