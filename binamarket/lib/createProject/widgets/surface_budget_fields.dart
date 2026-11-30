import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import 'project_name_field.dart';

class SurfaceBudgetFields extends StatelessWidget {
  const SurfaceBudgetFields({
    super.key,
    required this.surfaceController,
    required this.budgetController,
    required this.surfaceError,
    required this.budgetError,
    required this.onSurfaceChanged,
    required this.onBudgetChanged,
  });

  final TextEditingController surfaceController;
  final TextEditingController budgetController;
  final String? surfaceError;
  final String? budgetError;
  final ValueChanged<String> onSurfaceChanged;
  final ValueChanged<String> onBudgetChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final Widget surfaceField = _numberField(
        label: 'Land area',
        hintText: '240',
        unit: 'm²',
        icon: Icons.square_foot_rounded,
        controller: surfaceController,
        errorText: surfaceError,
        onChanged: onSurfaceChanged,
        textInputAction: TextInputAction.next,
      );
      final Widget budgetField = _numberField(
        label: 'Allocated budget',
        hintText: '6 500 000',
        unit: 'DZD',
        icon: Icons.account_balance_wallet_outlined,
        controller: budgetController,
        errorText: budgetError,
        onChanged: onBudgetChanged,
        textInputAction: TextInputAction.done,
      );
      if (constraints.maxWidth < 350) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [surfaceField, const SizedBox(height: 15), budgetField],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: surfaceField),
          const SizedBox(width: 13),
          Expanded(child: budgetField),
        ],
      );
    },
  );

  Widget _numberField({
    required String label,
    required String hintText,
    required String unit,
    required IconData icon,
    required TextEditingController controller,
    required String? errorText,
    required ValueChanged<String> onChanged,
    required TextInputAction textInputAction,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ProjectFieldLabel(label: label),
      const SizedBox(height: 8),
      TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textInputAction: textInputAction,
        onChanged: onChanged,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        decoration: projectInputDecoration(
          hintText: hintText,
          prefixIcon: icon,
          suffix: Text(
            unit,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          errorText: errorText,
        ),
      ),
    ],
  );
}
