import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'loginScreen/screens/login.dart';
import 'loginScreen/screens/register.dart';
import 'reusable/bottom_nav_bar.dart';
import 'trackProject/business_logic/project_tracking_controller.dart';
import 'trackProject/data/mock_project_data.dart';
import 'trackProject/track_project.dart';
import 'userData/local_user_store.dart';
import 'welcomeScreen/welcome_screen.dart';

/// Root widget for the BinaMarket application.
class BinaMarketApp extends StatefulWidget {
  const BinaMarketApp({super.key});

  @override
  State<BinaMarketApp> createState() => _BinaMarketAppState();
}

class _BinaMarketAppState extends State<BinaMarketApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final LocalUserStore _userStore = LocalUserStore();
  final Map<String, ProjectTrackingController> _projectControllers =
      <String, ProjectTrackingController>{};

  @override
  void dispose() {
    for (final ProjectTrackingController controller
        in _projectControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    navigatorKey: _navigatorKey,
    title: 'BinaMarket',
    debugShowCheckedModeBanner: false,
    theme: _buildTheme(),
    home: _welcomeScreen(),
  );

  WelcomeScreen _welcomeScreen() => WelcomeScreen(
    onGetStarted: _openRegister,
    onLogin: _openLogin,
  );

  void _openLogin() {
    _navigatorKey.currentState?.push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => LoginScreen(
          authenticate: _userStore.signIn,
          register: _userStore.register,
          onAuthenticated: _openDashboard,
          onRegistered: _openDashboard,
        ),
      ),
    );
  }

  void _openRegister() {
    _navigatorKey.currentState?.push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => RegisterScreen(
          register: _userStore.register,
          authenticate: _userStore.signIn,
          onRegistered: _openDashboard,
          onAuthenticated: _openDashboard,
        ),
      ),
    );
  }

  void _openDashboard() {
    final LocalUserProfile? profile = _userStore.currentUser;
    if (profile == null) return;
    final ProjectTrackingController projectController =
        _projectControllers.putIfAbsent(
          profile.id,
          () => ProjectTrackingController(projects: <TrackedProject>[]),
        );
    _navigatorKey.currentState?.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => MainNavigationShell(
          trackingScreen: TrackProject(
            controller: projectController,
            profile: profile,
            onLogout: _logOut,
          ),
          storeScreen: const _AppTabPage(
            title: 'Store',
            subtitle: 'Browse materials and construction suppliers.',
            icon: Icons.storefront_outlined,
          ),
          premiumScreen: const _AppTabPage(
            title: 'Premium',
            subtitle: 'Your BinaMarket membership and benefits.',
            icon: Icons.workspace_premium_outlined,
          ),
          profileScreen: const _AppTabPage(
            title: 'Profile',
            subtitle: 'Manage your account and personal details.',
            icon: Icons.person_outline_rounded,
          ),
        ),
      ),
      (Route<dynamic> route) => false,
    );
  }

  void _logOut(BuildContext context) {
    _userStore.signOut();
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => _welcomeScreen(),
      ),
    );
  }

  ThemeData _buildTheme() {
    final ColorScheme colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.textLight,
          secondary: AppColors.navy,
          onSecondary: AppColors.textLight,
          surface: AppColors.surface,
          onSurface: AppColors.textPrimary,
          error: AppColors.error,
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      dividerTheme: const DividerThemeData(color: AppColors.divider),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
      ),
    );
  }
}

/// The original Store, Premium and Profile directories do not yet contain
/// screen widgets, so these tabs remain lightweight landing surfaces.
class _AppTabPage extends StatelessWidget {
  const _AppTabPage({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    appBar: AppBar(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      title: Text(title),
      elevation: 0,
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: AppColors.primary),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
