import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/core/services/app_state.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/core/theme/theme.dart';
import 'package:binamarket/core/widgets/appHeader.dart';
import 'package:binamarket/core/widgets/bottomNavBar.dart';
import 'package:binamarket/features/auth/presentation/screens/loginScreen.dart';
import 'package:binamarket/features/calculator/data/repositories/calculator_repository.dart';
import 'package:binamarket/features/calculator/presentation/screens/calculator.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';
import 'package:binamarket/features/delivery/logic/delivery_cubit.dart';
import 'package:binamarket/features/delivery/logic/delivery_state.dart';
import 'package:binamarket/features/delivery/presentation/screens/delivery_screen.dart';
import 'package:binamarket/features/notifications/presentation/screens/notification.dart';
import 'package:binamarket/features/premium/presentation/screens/premiumScreen.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/profile/presentation/screens/ProfileScreen.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/features/projects/presentation/screens/createProject.dart';
import 'package:binamarket/features/projects/presentation/screens/trackProject.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';
import 'package:binamarket/features/store/logic/store_cubit.dart';
import 'package:binamarket/features/store/presentation/screens/storeScreen.dart';
import 'package:binamarket/features/welcome/presentation/screens/welcomeScreen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const BinaMarketApp());
}

class BinaMarketApp extends StatefulWidget {
  const BinaMarketApp({super.key});

  @override
  State<BinaMarketApp> createState() => _BinaMarketAppState();
}

class _BinaMarketAppState extends State<BinaMarketApp> {
  final AppState _appState = AppState();
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  void _openAuth({required bool startOnRegister}) {
    _navKey.currentState?.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          startOnRegister: startOnRegister,
          onAuthenticated:
              ({
                required String name,
                required String contact,
                String? wilaya,
                String? commune,
              }) {
                _appState.updateUserFromAuth(
                  name: name,
                  contact: contact,
                  wilaya: wilaya,
                  communeName: commune,
                );
                _navKey.currentState?.pushAndRemoveUntil<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => MainAppShell(
                      appState: _appState,
                      onLogout: _logoutToWelcome,
                    ),
                  ),
                  (route) => false,
                );
              },
        ),
      ),
    );
  }

  void _logoutToWelcome() {
    _navKey.currentState?.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => WelcomeScreen(
          onGetStarted: () => _openAuth(startOnRegister: true),
          onLogin: () => _openAuth(startOnRegister: false),
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LocationsRepository>(
          create: (_) => LocationsRepository(),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (_) => ProfileRepository(),
        ),
        RepositoryProvider<ProjectsRepository>(
          create: (_) => ProjectsRepository(),
        ),
        RepositoryProvider<CalculatorRepository>(
          create: (_) => CalculatorRepository(),
        ),
        RepositoryProvider<StoreRepository>(
          create: (_) => StoreRepository(),
        ),
        RepositoryProvider<DeliveryRepository>(
          create: (ctx) => DeliveryRepository(
            locationsRepository: ctx.read<LocationsRepository>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ProjectsCubit>(
            create: (ctx) => ProjectsCubit(
              projectsRepository: ctx.read<ProjectsRepository>(),
              profileRepository: ctx.read<ProfileRepository>(),
            )..init(),
          ),
          BlocProvider<MarketplaceCubit>(
            create: (ctx) => MarketplaceCubit(
              storeRepository: ctx.read<StoreRepository>(),
            )..loadCatalogue(),
          ),
        ],
        child: MaterialApp(
          navigatorKey: _navKey,
          debugShowCheckedModeBanner: false,
          title: 'BinaMarket',
          theme: AppTheme.light(),
          home: WelcomeScreen(
            onGetStarted: () => _openAuth(startOnRegister: true),
            onLogin: () => _openAuth(startOnRegister: false),
          ),
        ),
      ),
    );
  }
}

class MainAppShell extends StatefulWidget {
  final AppState appState;
  final VoidCallback onLogout;

  const MainAppShell({
    super.key,
    required this.appState,
    required this.onLogout,
  });

  @override
  State<MainAppShell> createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _currentTab = 0;

  void _selectTab(int index) {
    if (_currentTab == index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentTab = index);
  }

  void _openCreateProject() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (ctx) => CreateProjectScreen(
          onProjectCreated: () {
            Navigator.of(ctx).pop();
            _selectTab(0);
          },
        ),
      ),
    );
  }

  void _openNotifications() {
    widget.appState.clearUnreadNotifications();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.onSurface,
            elevation: 0,
          ),
          body: const NotificationScreen(),
        ),
      ),
    );
  }

  void _openCalculator() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (ctx) => CalculatorScreen(
          onBrowseOffers: (categoryId, searchQuery) {
            context.read<MarketplaceCubit>().applyExternalFilter(
                  categoryId: categoryId,
                  searchQuery: searchQuery,
                );
            Navigator.of(ctx).pop();
            _selectTab(1);
          },
        ),
      ),
    );
  }

  void _openDelivery(BuildContext shellContext) {
    final hasProjects = shellContext.read<ProjectsCubit>().state.hasProjects;
    final ordersCubit = shellContext.read<OrdersCubit>();
    Navigator.of(shellContext).push<void>(
      MaterialPageRoute<void>(
        builder: (ctx) => BlocProvider<OrdersCubit>.value(
          value: ordersCubit,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Cart & Delivery'),
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.onSurface,
              elevation: 0,
            ),
            body: DeliveryScreen(
              hasActiveProject: hasProjects,
              onCreateProject: () {
                Navigator.of(ctx).pop();
                _openCreateProject();
              },
              onBrowseMaterials: () {
                Navigator.of(ctx).pop();
                _selectTab(1);
              },
              onViewProject: () {
                Navigator.of(ctx).pop();
                _selectTab(0);
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectsState = context.watch<ProjectsCubit>().state;
    return BlocProvider<OrdersCubit>(
      key: ValueKey(projectsState.selectedProjectId),
      create: (ctx) => OrdersCubit(
        deliveryRepository: ctx.read<DeliveryRepository>(),
        locationsRepository: ctx.read<LocationsRepository>(),
        projectId: projectsState.selectedProjectId,
      )..loadCart(
          defaultWilayaCode: projectsState.selectedProject?.wilayaCode,
        ),
      child: Builder(
        builder: (shellContext) {
          return ListenableBuilder(
            listenable: widget.appState,
            builder: (context, _) {
              final showHeader = _currentTab != 3; // Profile has its own header
              final selectedSummary = projectsState.selectedSummary;

              return Scaffold(
                backgroundColor: AppColors.surface,
                appBar: showHeader
                    ? StitchAppHeader(
                        projects: projectsState.projects,
                        activeProject: projectsState.selectedProject,
                        onSelectProject: (id) =>
                            shellContext.read<ProjectsCubit>().selectProject(id),
                        onCreateProject: _openCreateProject,
                        onNotificationsTap: _openNotifications,
                        onProfileTap: () => _selectTab(3),
                        unreadCount: widget.appState.unreadNotifications,
                        profileImage: widget.appState.profileImage,
                      )
                    : null,
                floatingActionButton: _currentTab == 1
                    ? BlocSelector<OrdersCubit, OrdersState, int>(
                        selector: (s) => s.itemCount,
                        builder: (context, itemCount) =>
                            FloatingActionButton.extended(
                          onPressed: () => _openDelivery(shellContext),
                          backgroundColor: AppColors.casbah,
                          foregroundColor: AppColors.white,
                          icon: const Icon(Icons.local_shipping_outlined),
                          label: Text(
                            itemCount > 0
                                ? 'Cart & Delivery ($itemCount)'
                                : 'Cart & Delivery',
                          ),
                        ),
                      )
                    : null,
                body: IndexedStack(
                  index: _currentTab,
                  children: [
                    TrackProjectScreen(
                      onCreateProject: _openCreateProject,
                      onOpenCalculator: _openCalculator,
                      onOpenMarket: () => _selectTab(1),
                    ),
                    MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: const StoreScreen(),
                    ),
                    MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: PremiumScreen(
                        onProjectTap: () => _selectTab(0),
                        onMarketTap: () => _selectTab(1),
                        onProfileTap: () => _selectTab(3),
                        onNotificationsTap: _openNotifications,
                      ),
                    ),
                    ProfileScreen(
                      initialFullName: widget.appState.fullName,
                      initialPhone: widget.appState.phone,
                      initialEmail: widget.appState.email,
                      initialWilaya: widget.appState.wilayaLabel,
                      initialCommune: widget.appState.commune,
                      activeProjectsCount: projectsState.projects.length,
                      activeProjectSummary: selectedSummary == null
                          ? 'No active project yet'
                          : '${selectedSummary.project.name} (${selectedSummary.activePhaseName ?? 'Active'})',
                      onMyProjects: () => _selectTab(0),
                      onNewProject: _openCreateProject,
                      onOrdersAndQuotes: () => _openDelivery(shellContext),
                      onLogout: widget.onLogout,
                      onProfileUpdated:
                          ({
                            required String fullName,
                            required String phone,
                            required String email,
                            required String address,
                            required String wilayaLabel,
                            required String commune,
                            dynamic profileImage,
                          }) {
                            widget.appState.updateProfile(
                              newFullName: fullName,
                              newPhone: phone,
                              newEmail: email,
                              newAddress: address,
                              newWilayaLabel: wilayaLabel,
                              newCommune: commune,
                              newProfileImage: profileImage,
                            );
                          },
                    ),
                  ],
                ),
                bottomNavigationBar: StitchBottomNavBar(
                  currentIndex: _currentTab,
                  onTap: _selectTab,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
