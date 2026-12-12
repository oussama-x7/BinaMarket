import 'dart:async' show unawaited;
import 'dart:io' show File, Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:binamarket/core/localization/locale_cubit.dart';
import 'package:binamarket/core/localization/locale_state.dart';
import 'package:binamarket/core/locations/locations_repository.dart';
import 'package:binamarket/core/services/api_client.dart';
import 'package:binamarket/core/services/auth_service.dart';
import 'package:binamarket/core/services/fcm_service.dart';
import 'package:binamarket/core/services/sentry_service.dart';
import 'package:binamarket/l10n/app_localizations.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/core/theme/theme.dart';
import 'package:binamarket/core/widgets/appHeader.dart';
import 'package:binamarket/core/widgets/bottomNavBar.dart';
import 'package:binamarket/features/auth/data/repositories/auth_repository.dart';
import 'package:binamarket/features/auth/logic/auth_cubit.dart';
import 'package:binamarket/features/auth/presentation/screens/loginScreen.dart';
import 'package:binamarket/features/calculator/data/repositories/calculator_repository.dart';
import 'package:binamarket/features/calculator/presentation/screens/calculator.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';
import 'package:binamarket/features/delivery/logic/delivery_cubit.dart';
import 'package:binamarket/features/delivery/logic/delivery_state.dart';
import 'package:binamarket/features/delivery/presentation/screens/delivery_screen.dart';
import 'package:binamarket/features/notifications/data/repositories/notifications_repository.dart';
import 'package:binamarket/features/notifications/logic/notifications_cubit.dart';
import 'package:binamarket/features/notifications/presentation/screens/notification.dart';
import 'package:binamarket/features/premium/data/repositories/premium_repository.dart';
import 'package:binamarket/features/premium/logic/premium_cubit.dart';
import 'package:binamarket/features/premium/presentation/screens/premiumScreen.dart';
import 'package:binamarket/features/profile/data/repositories/profile_repository.dart';
import 'package:binamarket/features/profile/logic/profile_cubit.dart';
import 'package:binamarket/features/profile/presentation/screens/ProfileScreen.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/features/projects/presentation/screens/createProject.dart';
import 'package:binamarket/features/projects/presentation/screens/trackProject.dart';
import 'package:binamarket/features/store/data/repositories/store_repository.dart';
import 'package:binamarket/features/store/logic/store_cubit.dart';
import 'package:binamarket/features/store/logic/store_state.dart';
import 'package:binamarket/features/store/presentation/screens/storeScreen.dart';
import 'package:binamarket/features/welcome/presentation/screens/welcomeScreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  try {
    await FcmService.initializeCore();
  } catch (_) {
    // Fall back gracefully if Firebase fails to initialize on startup.
  }
  await SentryService.initAndRun(() {
    runApp(const BinaMarketApp());
    if (SentryService.isTestMode) {
      unawaited(SentryService.sendTestError());
    }
  });
}

class BinaMarketApp extends StatefulWidget {
  const BinaMarketApp({super.key});

  @override
  State<BinaMarketApp> createState() => _BinaMarketAppState();
}

class _BinaMarketAppState extends State<BinaMarketApp>
    with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  bool _sessionRestored = false;

  void _reloadUserScopedCubits(BuildContext ctx) {
    unawaited(ctx.read<ProfileCubit>().init());
    unawaited(ctx.read<ProjectsCubit>().init());
    unawaited(ctx.read<NotificationsCubit>().loadNotifications());
    unawaited(ctx.read<PremiumCubit>().loadPremium());
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initFcm());
    });
  }

  Future<void> _initFcm() async {
    final ctx = _navKey.currentContext;
    if (!mounted || ctx == null) return;
    final notificationsCubit = ctx.read<NotificationsCubit>();
    await FcmService.instance.init(
      onIncomingMessage: (payload) => notificationsCubit.addIncomingNotification(
        title: payload.title,
        body: payload.body,
        type: payload.type,
      ),
      onOpenNotifications: _openNotificationsFromFcm,
    );
  }

  void _openNotificationsFromFcm() {
    final ctx = _navKey.currentContext;
    if (!mounted || ctx == null) return;
    ctx.read<NotificationsCubit>().markAllAsRead();
    _navKey.currentState?.push<void>(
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

  @override
  void dispose() {
    unawaited(FcmService.instance.dispose());
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final ctx = _navKey.currentContext;
      if (ctx != null) {
        unawaited(ctx.read<MarketplaceCubit>().syncIfDue());
      }
    }
  }

  void _openAuth({required bool startOnRegister}) {
    _navKey.currentState?.push<void>(
      MaterialPageRoute<void>(
        builder: (loginCtx) => LoginScreen(
          startOnRegister: startOnRegister,
          onAuthenticated:
              ({
                required String name,
                required String contact,
                String? wilaya,
                String? commune,
                bool isFirebaseUser = false,
              }) {
                if (isFirebaseUser) {
                  _reloadUserScopedCubits(loginCtx);
                } else {
                  final wilayaCode = wilaya != null
                      ? int.tryParse(wilaya.split(' - ').first.trim())
                      : null;
                  unawaited(
                    loginCtx
                        .read<ProfileCubit>()
                        .signInOrRegister(
                          name: name,
                          contact: contact,
                          wilayaCode: wilayaCode,
                          communeName: commune,
                        )
                        .then((_) {
                          if (loginCtx.mounted) {
                            unawaited(loginCtx.read<ProjectsCubit>().init());
                            unawaited(
                              loginCtx
                                  .read<NotificationsCubit>()
                                  .loadNotifications(),
                            );
                            unawaited(
                              loginCtx.read<PremiumCubit>().loadPremium(),
                            );
                          }
                        }),
                  );
                }
                _navKey.currentState?.pushAndRemoveUntil<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => MainAppShell(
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
    final ctx = _navKey.currentContext;
    if (ctx != null) {
      unawaited(ctx.read<AuthCubit>().signOut());
    }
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
        RepositoryProvider<ApiClient>(
          create: (_) => ApiClient(),
        ),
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
          create: (ctx) => StoreRepository(
            apiClient: ctx.read<ApiClient>(),
          ),
        ),
        RepositoryProvider<DeliveryRepository>(
          create: (ctx) => DeliveryRepository(
            locationsRepository: ctx.read<LocationsRepository>(),
            apiClient: ctx.read<ApiClient>(),
          ),
        ),
        RepositoryProvider<NotificationsRepository>(
          create: (_) => NotificationsRepository(),
        ),
        RepositoryProvider<PremiumRepository>(
          create: (_) => PremiumRepository(),
        ),
        RepositoryProvider<AuthService>(
          create: (_) => FirebaseAuthService(),
        ),
        RepositoryProvider<AuthRepository>(
          create: (ctx) => AuthRepository(
            authService: ctx.read<AuthService>(),
            profileRepository: ctx.read<ProfileRepository>(),
            locationsRepository: ctx.read<LocationsRepository>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>(
            create: (_) => LocaleCubit()..init(),
          ),
          BlocProvider<AuthCubit>(
            create: (ctx) => AuthCubit(
              authRepository: ctx.read<AuthRepository>(),
            ),
          ),
          BlocProvider<ProfileCubit>(
            create: (ctx) => ProfileCubit(
              profileRepository: ctx.read<ProfileRepository>(),
              locationsRepository: ctx.read<LocationsRepository>(),
            )..init(),
          ),
          BlocProvider<ProjectsCubit>(
            create: (ctx) => ProjectsCubit(
              projectsRepository: ctx.read<ProjectsRepository>(),
              profileRepository: ctx.read<ProfileRepository>(),
            )..init(),
          ),
          BlocProvider<MarketplaceCubit>(
            create: (ctx) {
              final deliveryRepo = ctx.read<DeliveryRepository>();
              final cubit = MarketplaceCubit(
                storeRepository: ctx.read<StoreRepository>(),
              );
              unawaited(
                cubit.loadCatalogue().then(
                      (_) => deliveryRepo.retryUnsyncedPlacedOrders(),
                    ),
              );
              return cubit;
            },
          ),
          BlocProvider<NotificationsCubit>(
            create: (ctx) => NotificationsCubit(
              notificationsRepository: ctx.read<NotificationsRepository>(),
              profileRepository: ctx.read<ProfileRepository>(),
            )..loadNotifications(),
          ),
          BlocProvider<PremiumCubit>(
            create: (ctx) => PremiumCubit(
              premiumRepository: ctx.read<PremiumRepository>(),
              profileRepository: ctx.read<ProfileRepository>(),
            )..loadPremium(),
          ),
        ],
        child: BlocListener<MarketplaceCubit, MarketplaceState>(
          listenWhen: (prev, curr) => prev.syncVersion != curr.syncVersion,
          listener: (context, _) {
            unawaited(context.read<OrdersCubit>().loadCart());
          },
          child: BlocBuilder<LocaleCubit, LocaleState>(
            builder: (context, localeState) {
              final authRepo = context.read<AuthRepository>();
              final isFirebaseLoggedIn =
                  authRepo.isSupported && authRepo.currentUser != null;
              if (isFirebaseLoggedIn && !_sessionRestored) {
                _sessionRestored = true;
                unawaited(
                  authRepo.restoreSession().then((_) {
                    if (context.mounted) {
                      _reloadUserScopedCubits(context);
                    }
                  }),
                );
              }
              return MaterialApp(
                navigatorKey: _navKey,
                debugShowCheckedModeBanner: false,
                locale: localeState.locale,
                supportedLocales: LocaleCubit.supportedLocales,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
                theme: AppTheme.light(),
                home: isFirebaseLoggedIn
                    ? MainAppShell(onLogout: _logoutToWelcome)
                    : WelcomeScreen(
                        onGetStarted: () => _openAuth(startOnRegister: true),
                        onLogin: () => _openAuth(startOnRegister: false),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class MainAppShell extends StatefulWidget {
  final VoidCallback onLogout;

  const MainAppShell({
    super.key,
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
    context.read<NotificationsCubit>().markAllAsRead();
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
    final unreadCount =
        context.select((NotificationsCubit c) => c.state.unreadCount);
    final profileImagePath = context.select(
      (ProfileCubit c) => c.state.user?.profileImagePath,
    );
    final profileImage = (profileImagePath != null && profileImagePath.isNotEmpty)
        ? File(profileImagePath)
        : null;

    return BlocProvider<OrdersCubit>(
      key: ValueKey(projectsState.selectedProjectId),
      create: (ctx) => OrdersCubit(
        deliveryRepository: ctx.read<DeliveryRepository>(),
        locationsRepository: ctx.read<LocationsRepository>(),
        projectId: projectsState.selectedProjectId,
      )..loadCart(
          defaultWilayaCode: projectsState.selectedProject?.wilayaCode,
        ),
      child: BlocListener<MarketplaceCubit, MarketplaceState>(
        listenWhen: (prev, curr) => prev.syncVersion != curr.syncVersion,
        listener: (shellContext, _) {
          shellContext.read<OrdersCubit>().loadCart(
                defaultWilayaCode: projectsState.selectedProject?.wilayaCode,
              );
        },
        child: Builder(
          builder: (shellContext) {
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
                    unreadCount: unreadCount,
                    profileImage: profileImage,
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
                  activeProjectsCount: projectsState.projects.length,
                  activeProjectSummary: selectedSummary == null
                      ? 'No active project yet'
                      : '${selectedSummary.project.name} (${selectedSummary.activePhaseName ?? 'Active'})',
                  onMyProjects: () => _selectTab(0),
                  onNewProject: _openCreateProject,
                  onOrdersAndQuotes: () => _openDelivery(shellContext),
                  onLogout: widget.onLogout,
                ),
              ],
            ),
            bottomNavigationBar: StitchBottomNavBar(
              currentIndex: _currentTab,
              onTap: _selectTab,
            ),
          );
        },
      ),
    ),
  );
  }
}
