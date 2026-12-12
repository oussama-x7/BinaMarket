import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/services/auth_service.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/auth/logic/auth_cubit.dart';
import 'package:binamarket/features/auth/logic/auth_state.dart';
import 'package:binamarket/features/auth/logic/loginScreenLogic.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  final bool startOnRegister;
  final void Function({
    required String name,
    required String contact,
    String? wilaya,
    String? commune,
    bool isFirebaseUser,
  }) onAuthenticated;

  const LoginScreen({
    super.key,
    this.startOnRegister = false,
    required this.onAuthenticated,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final LoginScreenLogic _logic;
  bool _smsSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _logic = LoginScreenLogic(startOnRegister: widget.startOnRegister);
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (!_logic.submitLogin()) return;
    context.read<AuthCubit>().signInWithIdentifier(
          identifier: _logic.loginIdentifierController.text.trim(),
          password: _logic.loginPasswordController.text,
        );
  }

  void _onRegister() {
    if (!_logic.submitRegister()) return;
    context.read<AuthCubit>().signUpWithIdentifier(
          name: _logic.regFullNameController.text.trim(),
          identifier: _logic.regContactController.text.trim(),
          password: _logic.regPasswordController.text,
          wilayaCode: int.tryParse(_logic.selectedWilaya.code),
          communeName: _logic.selectedCommune,
        );
  }

  void _onContinueAsGuest() {
    final name = _logic.regFullNameController.text.trim();
    final contact = _logic.isLoginTab
        ? _logic.loginIdentifierController.text.trim()
        : _logic.regContactController.text.trim();
    context.read<AuthCubit>().continueAsGuest(
          name: name.isNotEmpty ? name : 'Guest',
          contact: contact,
          wilayaCode: int.tryParse(_logic.selectedWilaya.code),
          communeName: _logic.selectedCommune,
        );
  }

  void _showErrorSnackBar(AuthFailureCode code) {
    final l10n = AppLocalizations.of(context);
    final message = switch (code) {
      AuthFailureCode.invalidEmail => l10n.authErrorInvalidEmail,
      AuthFailureCode.weakPassword => l10n.authErrorWeakPassword,
      AuthFailureCode.emailAlreadyInUse => l10n.authErrorEmailAlreadyInUse,
      AuthFailureCode.invalidCredential ||
      AuthFailureCode.wrongPassword ||
      AuthFailureCode.userNotFound => l10n.authErrorInvalidCredential,
      AuthFailureCode.invalidPhoneNumber => l10n.authErrorInvalidPhone,
      AuthFailureCode.invalidVerificationCode => l10n.authErrorInvalidSmsCode,
      AuthFailureCode.tooManyRequests => l10n.authErrorTooManyRequests,
      AuthFailureCode.networkError => l10n.authErrorNetwork,
      AuthFailureCode.cancelled => l10n.authErrorCancelled,
      AuthFailureCode.googleNotConfigured => l10n.authErrorGoogleNotConfigured,
      AuthFailureCode.requiresRecentLogin => l10n.authErrorRequiresRecentLogin,
      AuthFailureCode.credentialAlreadyInUse =>
        l10n.authErrorCredentialAlreadyInUse,
      AuthFailureCode.unsupportedPlatform ||
      AuthFailureCode.unknown => l10n.errorGeneric,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(message),
        ),
      );
  }

  Future<void> _showSmsCodeSheet(String phoneNumber) async {
    if (_smsSheetOpen || !mounted) return;
    _smsSheetOpen = true;
    final codeController = TextEditingController();
    final l10n = AppLocalizations.of(context);
    final authCubit = context.read<AuthCubit>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            20 + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (ctx, state) {
              final loading = state.status == AuthStatus.loading;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.authSmsTitle,
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.authSmsSubtitle(phoneNumber),
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    autofocus: true,
                    decoration: _inputDecoration(
                      hint: l10n.authSmsCodeHint,
                      icon: Icons.sms_outlined,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 46,
                    child: FilledButton(
                      onPressed: loading
                          ? null
                          : () {
                              final code = codeController.text.trim();
                              if (code.length < 4) return;
                              authCubit.submitSmsCode(code);
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        foregroundColor: AppColors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Text(l10n.authSmsVerifyBtn),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: loading ? null : authCubit.resendSmsCode,
                    child: Text(l10n.authSmsResendBtn),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    codeController.dispose();
    _smsSheetOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.plaster,
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, authState) {
            if (authState.status == AuthStatus.smsCodeSent &&
                authState.phoneNumber != null &&
                !_smsSheetOpen) {
              _showSmsCodeSheet(authState.phoneNumber!);
            } else if (authState.status == AuthStatus.authenticated &&
                authState.user != null) {
              if (_smsSheetOpen) {
                Navigator.of(context).pop();
              }
              final user = authState.user!;
              widget.onAuthenticated(
                name: user.name,
                contact: user.email ?? user.phone ?? '',
                wilaya: _logic.selectedWilaya.displayLabel,
                commune: _logic.selectedCommune,
                isFirebaseUser:
                    user.remoteId != null && user.remoteId!.isNotEmpty,
              );
            } else if (authState.status == AuthStatus.failure &&
                authState.errorCode != null) {
              _showErrorSnackBar(authState.errorCode!);
              context.read<AuthCubit>().clearError();
            }
          },
          builder: (context, authState) {
            final isLoading = authState.status == AuthStatus.loading;
            final showGoogle = context.read<AuthCubit>().isFirebaseSupported;

            return ListenableBuilder(
              listenable: _logic,
              builder: (context, _) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Back button row
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: IconButton(
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.onSurface,
                          ),
                        ),
                      ),

                      // Casbah Vault Brand Mark
                      Center(
                        child: Container(
                          width: 64,
                          height: 80,
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(999),
                              bottom: Radius.circular(16),
                            ),
                          ),
                          child: Image.asset(
                            'assets/data/images/logo.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.appTitle,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineLarge?.copyWith(
                          color: AppColors.onSurface,
                          fontSize: 26,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.loginSubtitle,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Segmented Control
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            _tabButton(
                              textTheme,
                              selected: _logic.isLoginTab,
                              icon: Icons.login,
                              label: l10n.loginTabSignIn,
                              onTap: () => _logic.switchTab(true),
                            ),
                            _tabButton(
                              textTheme,
                              selected: !_logic.isLoginTab,
                              icon: Icons.person_add,
                              label: l10n.loginTabCreateAccount,
                              onTap: () => _logic.switchTab(false),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      if (_logic.isLoginTab)
                        _buildLoginPanel(textTheme, l10n, isLoading: isLoading)
                      else
                        _buildRegisterPanel(
                          textTheme,
                          l10n,
                          isLoading: isLoading,
                        ),

                      if (showGoogle) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: isLoading
                                ? null
                                : () => context
                                    .read<AuthCubit>()
                                    .signInWithGoogle(),
                            icon: const Icon(Icons.g_mobiledata, size: 24),
                            label: Text(l10n.authContinueWithGoogle),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.onSurface,
                              backgroundColor: AppColors.white,
                              side: const BorderSide(
                                color: AppColors.surfaceContainer,
                              ),
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: isLoading ? null : _onContinueAsGuest,
                        child: Text(l10n.authContinueAsGuest),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          l10n.loginFooter,
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _tabButton(
    TextTheme textTheme, {
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 40,
          decoration: BoxDecoration(
            color: selected ? AppColors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? AppColors.onSurface : AppColors.muted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: selected ? AppColors.onSurface : AppColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoginPanel(
    TextTheme textTheme,
    AppLocalizations l10n, {
    required bool isLoading,
  }) {
    final hidePassword = _logic.isLoginPhoneMode;
    return Form(
      key: _logic.loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.loginPhoneOrEmail,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _logic.loginIdentifierController,
                  decoration: _inputDecoration(
                    hint: l10n.loginPhoneOrEmailHint,
                    icon: Icons.alternate_email,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.loginRequired : null,
                ),
                if (!hidePassword) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.loginPassword,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        l10n.loginForgotPassword,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _logic.loginPasswordController,
                    obscureText: _logic.obscureLoginPassword,
                    decoration: _inputDecoration(
                      hint: '••••••••',
                      icon: Icons.lock_outline,
                      suffix: IconButton(
                        onPressed: _logic.toggleLoginPassword,
                        icon: Icon(
                          _logic.obscureLoginPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          size: 20,
                          color: AppColors.outline,
                        ),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? l10n.loginMin6Chars
                        : null,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: isLoading ? null : _onLogin,
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Icon(Icons.arrow_forward, size: 18),
              label: Text(l10n.loginTabSignIn),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.terracotta,
                foregroundColor: AppColors.white,
                shape: const StadiumBorder(),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user,
                  size: 20,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.loginDirectAccessInfo,
                    style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterPanel(
    TextTheme textTheme,
    AppLocalizations l10n, {
    required bool isLoading,
  }) {
    final hidePassword = _logic.isRegisterPhoneMode;
    final strength = _logic.passwordStrengthLevel;
    final strengthLabel = switch (strength) {
      1 => l10n.loginStrengthWeak,
      2 => l10n.loginStrengthMedium,
      _ => l10n.loginStrengthStrong,
    };
    return Form(
      key: _logic.registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.loginFullName,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _logic.regFullNameController,
                  decoration: _inputDecoration(
                    hint: 'Oussama Bouziane',
                    icon: Icons.person_outline,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.loginRequired : null,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.loginPhoneOrEmail,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _logic.regContactController,
                  decoration: _inputDecoration(
                    hint: l10n.loginPhoneOrEmailHint,
                    icon: Icons.phone_android,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 6) ? l10n.loginInvalidContact : null,
                ),
                if (!hidePassword) ...[
                  const SizedBox(height: 14),
                  Text(
                    l10n.loginPassword,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _logic.regPasswordController,
                    obscureText: _logic.obscureRegPassword,
                    decoration: _inputDecoration(
                      hint: l10n.loginPasswordMin8Hint,
                      icon: Icons.shield_outlined,
                      suffix: IconButton(
                        onPressed: _logic.toggleRegPassword,
                        icon: Icon(
                          _logic.obscureRegPassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                          size: 20,
                          color: AppColors.outline,
                        ),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? l10n.loginMin6Chars
                        : null,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.brick,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: strength >= 2
                                ? AppColors.ochre
                                : AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: strength >= 3
                                ? AppColors.olive
                                : AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.loginSecurityLevel,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                      Text(
                        strengthLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: strength >= 3
                              ? AppColors.olive
                              : AppColors.ochre,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),

                // Wilaya & Commune dropdowns
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<Wilaya>(
                        initialValue: _logic.selectedWilaya,
                        isExpanded: true,
                        decoration: _inputDecoration(
                          hint: l10n.loginWilayaHint,
                          icon: Icons.location_on_outlined,
                        ),
                        items: algeriaWilayas
                            .map(
                              (w) => DropdownMenuItem(
                                value: w,
                                child: Text(
                                  '${w.code} - ${w.name}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (w) {
                          if (w != null) _logic.setWilaya(w);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(_logic.selectedWilaya.code),
                        initialValue: _logic.communesForSelectedWilaya
                                .contains(_logic.selectedCommune)
                            ? _logic.selectedCommune
                            : null,
                        isExpanded: true,
                        decoration: _inputDecoration(
                          hint: l10n.loginCommuneHint,
                          icon: Icons.apartment,
                        ),
                        items: _logic.communesForSelectedWilaya
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(c, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (c) {
                          if (c != null) _logic.setCommune(c);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.health_and_safety,
                        size: 18,
                        color: Color(0xFF825422),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.loginExactAddressInfo,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: isLoading ? null : _onRegister,
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle, size: 18),
              label: Text(l10n.loginCreateMyAccount),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.terracotta,
                foregroundColor: AppColors.white,
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surfaceLow,
      prefixIcon: Icon(icon, size: 20, color: AppColors.outline),
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }
}
