import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';

class PersonalInfoField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData? trailingIcon;
  final Widget? trailingWidget;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const PersonalInfoField({
    super.key,
    required this.label,
    required this.controller,
    this.trailingIcon,
    this.trailingWidget,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: textTheme.bodyLarge?.copyWith(color: AppColors.onSurface),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          floatingLabelStyle: textTheme.labelMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),

          suffixIcon: trailingWidget != null
              ? Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [trailingWidget!],
                  ),
                )
              : trailingIcon != null
              ? Icon(trailingIcon, color: AppColors.outline, size: 20)
              : null,
        ),
      ),
    );
  }
}
