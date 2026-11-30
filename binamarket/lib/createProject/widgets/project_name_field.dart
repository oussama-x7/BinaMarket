import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

class ProjectNameField extends StatelessWidget {
  const ProjectNameField({
    super.key,
    required this.controller,
    required this.errorText,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ProjectFieldLabel(label: 'Project name'),
      const SizedBox(height: 8),
      TextField(
        controller: controller,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        onChanged: onChanged,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: projectInputDecoration(
          hintText: 'Modern Villa, Ouled Fayet',
          prefixIcon: Icons.edit_note_rounded,
          errorText: errorText,
        ),
      ),
    ],
  );
}

class ProjectFieldLabel extends StatelessWidget {
  const ProjectFieldLabel({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      color: AppColors.textPrimary,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.15,
    ),
  );
}

class ProjectFieldError extends StatelessWidget {
  const ProjectFieldError({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: const Duration(milliseconds: 180),
    curve: Curves.easeOut,
    child: message == null
        ? const SizedBox(height: 0)
        : Padding(
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Text(
              message!,
              style: const TextStyle(color: AppColors.error, fontSize: 11),
            ),
          ),
  );
}

InputDecoration projectInputDecoration({
  required String hintText,
  required IconData prefixIcon,
  String? errorText,
  Widget? suffix,
}) {
  final OutlineInputBorder border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: AppColors.divider),
  );
  return InputDecoration(
    hintText: hintText,
    errorText: errorText,
    prefixIcon: Icon(prefixIcon, color: AppColors.navyLight, size: 20),
    suffixIcon: suffix == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(end: 13),
            child: suffix,
          ),
    suffixIconConstraints: const BoxConstraints(minHeight: 0, minWidth: 0),
    filled: true,
    fillColor: AppColors.background.withValues(alpha: 0.7),
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 15),
    hintStyle: TextStyle(
      color: AppColors.textSecondary.withValues(alpha: 0.7),
      fontSize: 13,
    ),
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: border.copyWith(
      borderSide: const BorderSide(color: AppColors.error),
    ),
    focusedErrorBorder: border.copyWith(
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
  );
}
