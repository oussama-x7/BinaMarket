import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import 'custom_text_field.dart';

/// Wilaya and commune selectors. The parent supplies options and callbacks.
class LocationSelector extends StatelessWidget {
  const LocationSelector({
    super.key,
    required this.wilayas,
    required this.communes,
    required this.selectedWilaya,
    required this.selectedCommune,
    required this.customCommuneController,
    required this.onWilayaChanged,
    required this.onCommuneChanged,
    this.wilayaError,
    this.communeError,
    this.isOtherCommuneSelected = false,
  });

  final List<String> wilayas;
  final List<String> communes;
  final String? selectedWilaya;
  final String? selectedCommune;
  final TextEditingController customCommuneController;
  final ValueChanged<String?> onWilayaChanged;
  final ValueChanged<String?> onCommuneChanged;
  final String? wilayaError;
  final String? communeError;
  final bool isOtherCommuneSelected;

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.divider),
    );
    InputDecoration decoration({
      String? label,
      IconData? icon,
      String? errorText,
    }) => InputDecoration(
      labelText: label,
      errorText: errorText,
      prefixIcon: Icon(icon, color: AppColors.navyLight, size: 21),
      filled: true,
      fillColor: AppColors.background.withValues(alpha: 0.72),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
      errorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.error, width: 1.6),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          initialValue: selectedWilaya,
          isExpanded: true,
          menuMaxHeight: 340,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          items: wilayas
              .map(
                (String wilaya) => DropdownMenuItem<String>(
                  value: wilaya,
                  child: Text(
                    wilaya,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: onWilayaChanged,
          decoration: decoration(
            label: 'Wilaya',
            icon: Icons.map_outlined,
            errorText: wilayaError,
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: selectedCommune,
          isExpanded: true,
          menuMaxHeight: 280,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          items: communes
              .map(
                (String commune) => DropdownMenuItem<String>(
                  value: commune,
                  child: Text(
                    commune,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: selectedWilaya == null ? null : onCommuneChanged,
          decoration: decoration(
            label: 'Commune',
            icon: Icons.location_city_outlined,
            errorText: communeError,
          ),
        ),
        if (selectedWilaya == null)
          const Padding(
            padding: EdgeInsets.only(top: 7, left: 3),
            child: Text(
              'Choose a wilaya first to see commune options.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
          ),
        if (selectedWilaya != null && isOtherCommuneSelected) ...[
          const SizedBox(height: 14),
          CustomTextField(
            controller: customCommuneController,
            label: 'Your commune',
            hint: 'Enter your commune',
            icon: Icons.edit_location_alt_outlined,
            errorText: communeError,
            textCapitalization: TextCapitalization.words,
          ),
        ],
        if (selectedWilaya != null)
          const Padding(
            padding: EdgeInsets.only(top: 8, left: 3),
            child: Text(
              'Starter directory: sample communes only. Choose “Other / not listed” and enter yours if needed.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ),
      ],
    );
  }
}
