import 'package:flutter/material.dart';

import '../../loginScreen/screens/login.dart';
import '../../loginScreen/screens/register.dart';
import '../../reusable/app_colors.dart';
import '../../reusable/bottom_nav_bar.dart';
import '../../trackProject/business_logic/project_tracking_controller.dart';
import '../../trackProject/track_project.dart';
import '../../welcomeScreen/welcome_screen.dart';
import '../app_theme.dart';
import '../controller/app_controller.dart';

/// Builds the app's root and owns page-to-page navigation.
class AppRouter {
  AppRouter({required this.controller});

  final AppController controller;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  Widget buildApp() => MaterialApp(
    navigatorKey: _navigatorKey,
    title: 'BinaMarket',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: _welcomeScreen(),
  );

  WelcomeScreen _welcomeScreen() =>
      WelcomeScreen(onGetStarted: _openRegister, onLogin: _openLogin);

  void _openLogin() {
    _navigatorKey.currentState?.push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => LoginScreen(
          authenticate: controller.userStore.signIn,
          register: controller.userStore.register,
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
          register: controller.userStore.register,
          authenticate: controller.userStore.signIn,
          onRegistered: _openDashboard,
          onAuthenticated: _openDashboard,
        ),
      ),
    );
  }

  void _openDashboard() {
    final profile = controller.userStore.currentUser;
    if (profile == null) return;
    final ProjectTrackingController projectController = controller
        .projectControllerFor(profile.id);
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
    controller.userStore.signOut();
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => _welcomeScreen(),
      ),
    );
  }
}

/// Placeholder surfaces for tabs whose full screens are not connected yet.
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
