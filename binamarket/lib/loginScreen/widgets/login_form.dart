import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import 'auth_button.dart';
import 'custom_text_field.dart';
import 'password_field.dart';

/// Login form presentation. It receives all values, errors, and actions.
class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.identifierController,
    required this.passwordController,
    required this.identifierError,
    required this.passwordError,
    required this.passwordVisible,
    required this.isLoading,
    required this.statusIsSuccess,
    required this.statusIsError,
    required this.statusMessage,
    required this.onTogglePassword,
    required this.onForgotPassword,
    required this.onSubmit,
  });

  final TextEditingController identifierController;
  final TextEditingController passwordController;
  final String? identifierError;
  final String? passwordError;
  final bool passwordVisible;
  final bool isLoading;
  final bool statusIsSuccess;
  final bool statusIsError;
  final String? statusMessage;
  final VoidCallback onTogglePassword;
  final VoidCallback onForgotPassword;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CustomTextField(
        controller: identifierController,
        label: 'Email or phone number',
        hint: 'name@email.com or 0551 23 45 67',
        icon: Icons.alternate_email_rounded,
        errorText: identifierError,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const <String>[AutofillHints.username],
      ),
      const SizedBox(height: 16),
      PasswordField(
        controller: passwordController,
        label: 'Password',
        hint: 'Enter your password',
        errorText: passwordError,
        isVisible: passwordVisible,
        onVisibilityChanged: onTogglePassword,
        onSubmitted: (_) => onSubmit(),
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: TextButton(
          onPressed: isLoading ? null : onForgotPassword,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.navy,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: const Text('Forgot Password?'),
        ),
      ),
      const SizedBox(height: 5),
      AuthButton(label: 'Sign In', onPressed: onSubmit, isLoading: isLoading),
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
