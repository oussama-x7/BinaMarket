import 'package:binamarket/createProject/business_logic/models/create_project_model.dart';
import 'package:binamarket/reusable/app_header.dart';
import 'package:binamarket/reusable/bottom_nav_bar.dart';
import 'package:binamarket/trackProject/business_logic/budget_calculator.dart';
import 'package:binamarket/trackProject/business_logic/project_tracking_controller.dart';
import 'package:binamarket/trackProject/data/mock_project_data.dart';
import 'package:binamarket/trackProject/track_project.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProjectTrackingController', () {
    late ProjectTrackingController controller;

    setUp(() {
      controller = ProjectTrackingController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('demo budgets and expenses reconcile with phase allocations', () {
      final TrackedProject project = controller.selectedProject!;

      expect(project.totalBudgetDa, 4800000);
      expect(controller.totalSpent(project), 2140000);
      expect(controller.remainingBudget(project), 2660000);
      expect(
        project.phases.fold<int>(
          0,
          (int sum, ConstructionPhase phase) => sum + phase.allocatedBudgetDa,
        ),
        project.totalBudgetDa,
      );
      expect(
        project.phases.fold<int>(
          0,
          (int sum, ConstructionPhase phase) => sum + phase.budgetPercentage,
        ),
        100,
      );
    });

    test('selecting a project changes the selected project data', () {
      controller.selectProject('residence-alger');

      expect(controller.selectedProject?.name, 'Residence - Alger');
      expect(controller.totalSpent(controller.selectedProject!), 360000);
      expect(controller.remainingBudget(controller.selectedProject!), 2840000);
    });

    test('completing the active phase promotes the next phase', () {
      final TrackedProject project = controller.selectedProject!;

      expect(controller.markPhaseCompleted(project.id, 'structural'), isTrue);
      expect(project.phases[2].status, ConstructionPhaseStatus.completed);
      expect(project.phases[2].progress, 1);
      expect(project.phases[3].status, ConstructionPhaseStatus.inProgress);
      expect(project.phases[3].progress, greaterThan(0));
    });

    test('valid expenses update total and phase spending; invalid input is rejected', () {
      final TrackedProject project = controller.selectedProject!;

      expect(
        controller.addExpense(
          projectId: project.id,
          description: 'Electrical supplies',
          amountDa: 85000,
          date: DateTime(2026, 11, 30),
          phaseId: 'interior',
          category: 'Materials',
        ),
        isTrue,
      );
      expect(controller.totalSpent(project), 2225000);
      expect(
        controller.budgetCalculator.phaseSpent(project, 'interior'),
        85000,
      );
      expect(
        controller.addExpense(
          projectId: project.id,
          description: '',
          amountDa: -10,
          date: DateTime(2026, 11, 30),
          phaseId: 'missing-phase',
        ),
        isFalse,
      );
      expect(controller.totalSpent(project), 2225000);
    });

    test('phase warnings and project budget status react to new expenses', () {
      final TrackedProject project = controller.selectedProject!;
      final BudgetCalculator calculator = controller.budgetCalculator;

      expect(calculator.phaseWithBudgetAlert(project), isNull);
      controller.addExpense(
        projectId: project.id,
        description: 'Additional structural materials',
        amountDa: 500000,
        date: DateTime(2026, 11, 30),
        phaseId: 'structural',
      );
      expect(calculator.phaseWithBudgetAlert(project)?.id, 'structural');
      expect(
        calculator.isPhaseOverBudget(
          project,
          project.phases[2],
        ),
        isFalse,
      );

      controller.addExpense(
        projectId: project.id,
        description: 'Unplanned costs',
        amountDa: 3000000,
        date: DateTime(2026, 11, 30),
        phaseId: 'structural',
      );
      expect(calculator.statusFor(project), ProjectBudgetStatus.overBudget);
      expect(calculator.isPhaseOverBudget(project, project.phases[2]), isTrue);
    });

    test('newly created projects are added and selected with reconciled phases', () {
      final ProjectInformation information = ProjectInformation(
        projectType: ProjectType.maison,
        projectName: 'New Villa',
        wilaya: const WilayaOption(code: 35, name: 'Boumerdès'),
        surfaceAreaSquareMeters: 180,
        allocatedBudgetDa: 2200000,
      );

      final TrackedProject added = controller.addCreatedProject(information);

      expect(controller.selectedProject?.id, added.id);
      expect(controller.projects, contains(added));
      expect(added.expenses, isEmpty);
      expect(
        added.phases.fold<int>(
          0,
          (int sum, ConstructionPhase phase) => sum + phase.allocatedBudgetDa,
        ),
        added.totalBudgetDa,
      );
    });

    test('empty project state is supported', () {
      final ProjectTrackingController emptyController =
          ProjectTrackingController(projects: const <TrackedProject>[]);
      addTearDown(emptyController.dispose);

      expect(emptyController.projects, isEmpty);
      expect(emptyController.selectedProject, isNull);

      final TrackedProject added = emptyController.addCreatedProject(
        ProjectInformation(
          projectType: ProjectType.maison,
          projectName: 'First Project',
          wilaya: const WilayaOption(code: 35, name: 'Boumerdès'),
          surfaceAreaSquareMeters: 160,
          allocatedBudgetDa: 1800000,
        ),
      );
      expect(emptyController.projects, hasLength(1));
      expect(emptyController.selectedProject?.id, added.id);
    });
  });

  testWidgets('dashboard renders without overflow on phone and tablet widths', (
    WidgetTester tester,
  ) async {
    final ProjectTrackingController controller = ProjectTrackingController();
    addTearDown(controller.dispose);
    for (final double width in <double>[390, 900]) {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: MainNavigationShell(
            trackingScreen: TrackProject(controller: controller),
            storeScreen: const SizedBox.shrink(),
            premiumScreen: const SizedBox.shrink(),
            profileScreen: const SizedBox.shrink(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Budget Distribution'), findsOneWidget);
      expect(find.text('Construction Roadmap'), findsOneWidget);
      expect(find.text('Project Tracking'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('empty state keeps project creation available in the header', (
    WidgetTester tester,
  ) async {
    final ProjectTrackingController controller =
        ProjectTrackingController(projects: <TrackedProject>[]);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: MainNavigationShell(
          trackingScreen: TrackProject(controller: controller),
          storeScreen: const SizedBox.shrink(),
          premiumScreen: const SizedBox.shrink(),
          profileScreen: const SizedBox.shrink(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No Projects Yet'), findsWidgets);
    expect(find.text('Create Your First Project'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AppHeader),
        matching: find.text('No Projects Yet'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Create New Project'), findsOneWidget);
    await tester.tap(find.text('Create New Project'));
    await tester.pumpAndSettle();
    expect(find.text('Project Details'), findsOneWidget);

    await tester.tap(find.text('House'));
    await tester.enterText(find.byType(TextField).at(0), 'Test Villa');
    await tester.enterText(find.byType(TextField).at(1), '180');
    await tester.enterText(find.byType(TextField).at(2), '2200000');
    final Finder wilayaSelector = find.text('Search and select a wilaya');
    await tester.ensureVisible(wilayaSelector);
    await tester.tap(wilayaSelector);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '35');
    await tester.pumpAndSettle();
    await tester.tap(find.text('35 - Boumerdès'));
    await tester.pumpAndSettle();

    final Finder estimateButton = find.text('Estimate My Project');
    await tester.ensureVisible(estimateButton);
    await tester.tap(estimateButton);
    await tester.pumpAndSettle();

    expect(controller.projects, hasLength(1));
    expect(controller.selectedProject?.name, 'Test Villa');
    expect(find.text('Test Villa'), findsOneWidget);
    expect(find.text('No Projects Yet'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
