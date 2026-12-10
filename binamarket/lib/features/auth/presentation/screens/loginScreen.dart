import 'package:flutter/material.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/auth/logic/loginScreenLogic.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  final bool startOnRegister;
  final void Function({
    required String name,
    required String contact,
    String? wilaya,
    String? commune,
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
    widget.onAuthenticated(
      name: 'Oussama Bouziane',
      contact: _logic.loginIdentifierController.text.trim(),
    );
  }

  void _onRegister() {
    if (!_logic.submitRegister()) return;
    widget.onAuthenticated(
      name: _logic.regFullNameController.text.trim(),
      contact: _logic.regContactController.text.trim(),
      wilaya: _logic.selectedWilaya.displayLabel,
      commune: _logic.selectedCommune,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.plaster,
      body: SafeArea(
        child: ListenableBuilder(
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
                    style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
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
                    _buildLoginPanel(textTheme, l10n)
                  else
                    _buildRegisterPanel(textTheme, l10n),

                  const SizedBox(height: 20),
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

  Widget _buildLoginPanel(TextTheme textTheme, AppLocalizations l10n) {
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
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: _onLogin,
              icon: const Icon(Icons.arrow_forward, size: 18),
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

  Widget _buildRegisterPanel(TextTheme textTheme, AppLocalizations l10n) {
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
              onPressed: _onRegister,
              icon: const Icon(Icons.check_circle, size: 18),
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
