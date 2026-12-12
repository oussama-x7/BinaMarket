import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/login_controller.dart';
import '../business_logic/register_controller.dart';
import '../widgets/auth_footer.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_toggle.dart';
import '../widgets/register_form.dart';
import 'login.dart';

/// Responsive registration screen. Authentication is supplied by an adapter.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    this.controller,
    this.register,
    this.authenticate,
    this.onRegistered,
    this.onAuthenticated,
  });

  final RegisterController? controller;
  final RegistrationAction? register;
  final LoginAction? authenticate;
  final VoidCallback? onRegistered;
  final VoidCallback? onAuthenticated;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
  late final RegisterController _registerController;
  late final bool _ownsController;
  late final AnimationController _entranceController;
  late final Animation<double> _headerEntrance;
  late final Animation<double> _formEntrance;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _registerController =
        widget.controller ?? RegisterController(register: widget.register);
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
    _headerEntrance = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0, 0.68, curve: Curves.easeOutCubic),
    );
    _formEntrance = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.16, 1, curve: Curves.easeOutCubic),
    );
    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    if (_ownsController) _registerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool isWide = constraints.maxWidth >= 900;
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 38 : 22,
              vertical: 24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isWide ? 1120 : 540),
                child: isWide ? _buildWideLayout() : _buildCompactLayout(),
              ),
            ),
          );
        },
      ),
    ),
  );

  Widget _buildCompactLayout() => AnimatedBuilder(
    animation: _registerController,
    builder: (BuildContext context, Widget? child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FadeTransition(
          opacity: _headerEntrance,
          child: const AuthHeader(
            title: 'Build with confidence',
            subtitle: 'Create your BinaMarket account and get your next project moving.',
            compact: true,
          ),
        ),
        const SizedBox(height: 26),
        _buildToggle(),
        const SizedBox(height: 18),
        _buildFormSurface(),
        const AuthFooter(),
      ],
    ),
  );

  Widget _buildWideLayout() => AnimatedBuilder(
    animation: _registerController,
    builder: (BuildContext context, Widget? child) => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 9,
          child: FadeTransition(
            opacity: _headerEntrance,
            child: _buildBrandPanel(),
          ),
        ),
        const SizedBox(width: 56),
        Expanded(
          flex: 11,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildToggle(),
              const SizedBox(height: 18),
              _buildFormSurface(),
              const AuthFooter(),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _buildBrandPanel() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const AuthHeader(
        title: 'Build with confidence',
        subtitle:
            'Create your BinaMarket account and get your next project moving.',
      ),
      const SizedBox(height: 34),
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.beige.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.apartment_rounded,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 15),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Materials for every build',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'A marketplace designed around the needs of Algeria’s builders.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildToggle() => FadeTransition(
    opacity: _formEntrance,
    child: AuthToggle(
      selectedTab: AuthTab.register,
      onSelected: _handleTabSelected,
    ),
  );

  Widget _buildFormSurface() => SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(0, 0.045),
      end: Offset.zero,
    ).animate(_formEntrance),
    child: FadeTransition(
      opacity: _formEntrance,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(23),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: RegisterForm(
          fullNameController: _registerController.fullNameController,
          contactController: _registerController.contactController,
          passwordController: _registerController.passwordController,
          customCommuneController: _registerController.customCommuneController,
          fullNameError: _registerController.fullNameError,
          contactError: _registerController.contactError,
          passwordError: _registerController.passwordError,
          wilayaError: _registerController.wilayaError,
          communeError: _registerController.communeError,
          wilayas: RegisterController.wilayas,
          communes: _registerController.availableCommunes,
          selectedWilaya: _registerController.selectedWilaya,
          selectedCommune: _registerController.selectedCommune,
          passwordStrengthLevel: _registerController.passwordStrengthLevel,
          passwordVisible: _registerController.isPasswordVisible,
          isOtherCommuneSelected: _registerController.isOtherCommuneSelected,
          isLoading: _registerController.isLoading,
          statusIsSuccess:
              _registerController.status ==
              RegistrationSubmissionStatus.success,
          statusIsError:
              _registerController.status == RegistrationSubmissionStatus.error,
          statusMessage: _registerController.statusMessage,
          onWilayaChanged: _registerController.selectWilaya,
          onCommuneChanged: _registerController.selectCommune,
          onTogglePassword: _registerController.togglePasswordVisibility,
          onSubmit: _submit,
        ),
      ),
    ),
  );

  void _handleTabSelected(AuthTab tab) {
    if (tab != AuthTab.login) return;
    Navigator.of(context).pushReplacement<void, void>(
      _authRoute(
        LoginScreen(
          authenticate: widget.authenticate,
          register: widget.register,
          onAuthenticated: widget.onAuthenticated,
          onRegistered: widget.onRegistered,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    await _registerController.submit();
    if (!mounted) return;
    if (_registerController.status == RegistrationSubmissionStatus.success) {
      widget.onRegistered?.call();
    }
  }
}

PageRouteBuilder<void> _authRoute(Widget screen) => PageRouteBuilder<void>(
  pageBuilder: (
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => screen,
  transitionDuration: const Duration(milliseconds: 300),
  reverseTransitionDuration: const Duration(milliseconds: 220),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    final Animation<double> eased = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: eased,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.025, 0),
          end: Offset.zero,
        ).animate(eased),
        child: child,
      ),
    );
  },
);
