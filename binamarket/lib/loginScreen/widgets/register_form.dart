import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import 'auth_button.dart';
import 'custom_text_field.dart';
import 'location_selector.dart';
import 'password_field.dart';
import 'password_strength.dart';

/// Registration form presentation. It receives all values, errors, and actions.
class RegisterForm extends StatelessWidget {
  const RegisterForm({
    super.key,
    required this.fullNameController,
    required this.contactController,
    required this.passwordController,
    required this.customCommuneController,
    required this.fullNameError,
    required this.contactError,
    required this.passwordError,
    required this.wilayaError,
    required this.communeError,
    required this.wilayas,
    required this.communes,
    required this.selectedWilaya,
    required this.selectedCommune,
    required this.passwordStrengthLevel,
    required this.passwordVisible,
    required this.isOtherCommuneSelected,
    required this.isLoading,
    required this.statusIsSuccess,
    required this.statusIsError,
    required this.statusMessage,
    required this.onWilayaChanged,
    required this.onCommuneChanged,
    required this.onTogglePassword,
    required this.onSubmit,
  });

  final TextEditingController fullNameController;
  final TextEditingController contactController;
  final TextEditingController passwordController;
  final TextEditingController customCommuneController;
  final String? fullNameError;
  final String? contactError;
  final String? passwordError;
  final String? wilayaError;
  final String? communeError;
  final List<String> wilayas;
  final List<String> communes;
  final String? selectedWilaya;
  final String? selectedCommune;
  final int passwordStrengthLevel;
  final bool passwordVisible;
  final bool isOtherCommuneSelected;
  final bool isLoading;
  final bool statusIsSuccess;
  final bool statusIsError;
  final String? statusMessage;
  final ValueChanged<String?> onWilayaChanged;
  final ValueChanged<String?> onCommuneChanged;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CustomTextField(
        controller: fullNameController,
        label: 'Full name',
        hint: 'Amine Benali',
        icon: Icons.person_outline_rounded,
        errorText: fullNameError,
        textCapitalization: TextCapitalization.words,
        autofillHints: const <String>[AutofillHints.name],
      ),
      const SizedBox(height: 15),
      CustomTextField(
        controller: contactController,
        label: 'Phone number or email',
        hint: '0551 23 45 67 or name@email.com',
        icon: Icons.phone_iphone_rounded,
        errorText: contactError,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const <String>[AutofillHints.username],
      ),
      const SizedBox(height: 15),
      PasswordField(
        controller: passwordController,
        label: 'Password',
        hint: 'Create a secure password',
        errorText: passwordError,
        isVisible: passwordVisible,
        onVisibilityChanged: onTogglePassword,
        onSubmitted: (_) => onSubmit(),
      ),
      PasswordStrengthIndicator(level: passwordStrengthLevel),
      const SizedBox(height: 17),
      LocationSelector(
        wilayas: wilayas,
        communes: communes,
        selectedWilaya: selectedWilaya,
        selectedCommune: selectedCommune,
        customCommuneController: customCommuneController,
        onWilayaChanged: onWilayaChanged,
        onCommuneChanged: onCommuneChanged,
        wilayaError: wilayaError,
        communeError: communeError,
        isOtherCommuneSelected: isOtherCommuneSelected,
      ),
      const SizedBox(height: 17),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.navy.withValues(alpha: 0.055),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.shield_outlined, color: AppColors.navy, size: 18),
            SizedBox(width: 9),
            Expanded(
              child: Text(
                'Your precise location is never required.',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      AuthButton(
        label: 'Create My Account',
        onPressed: onSubmit,
        isLoading: isLoading,
      ),
      if (statusMessage != null) ...[
        const SizedBox(height: 14),
        _AuthFeedback(
          message: statusMessage!,
          isSuccess: statusIsSuccess,
          isError: statusIsError,
        ),
      ],
    ],
  );
}

class _AuthFeedback extends StatelessWidget {
  const _AuthFeedback({
    required this.message,
    required this.isSuccess,
    required this.isError,
  });

  final String message;
  final bool isSuccess;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final Color color = isSuccess
        ? AppColors.success
        : isError
        ? AppColors.error
        : AppColors.warning;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSuccess
                ? Icons.check_circle_outline_rounded
                : Icons.info_outline_rounded,
            color: color,
            size: 19,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
