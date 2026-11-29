import 'package:flutter/material.dart';

import '../../app_colors.dart';
import 'project_name_field.dart';

/// Presentation-only Wilaya option passed in by the screen.
class WilayaDisplayOption {
  const WilayaDisplayOption({required this.code, required this.name});

  final int code;
  final String name;

  String get label => '${code.toString().padLeft(2, '0')} - $name';
}

class WilayaSelector extends StatelessWidget {
  const WilayaSelector({
    super.key,
    required this.options,
    required this.selectedCode,
    required this.errorText,
    required this.onSelected,
  });

  final List<WilayaDisplayOption> options;
  final int? selectedCode;
  final String? errorText;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    WilayaDisplayOption? selected;
    for (final WilayaDisplayOption item in options) {
      if (item.code == selectedCode) selected = item;
    }
    final OutlineInputBorder border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(13),
      borderSide: const BorderSide(color: AppColors.divider),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProjectFieldLabel(label: 'Wilaya du chantier'),
        const SizedBox(height: 8),
        Material(
          color: AppColors.background.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: () async {
              final WilayaDisplayOption? result =
                  await showModalBottomSheet<WilayaDisplayOption>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: AppColors.surface,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    builder: (BuildContext context) => _WilayaSearchSheet(
                      options: options,
                      selectedCode: selectedCode,
                    ),
                  );
              if (result != null) onSelected(result.code);
            },
            child: InputDecorator(
              isEmpty: selected == null,
              decoration: InputDecoration(
                errorText: null,
                prefixIcon: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.navyLight,
                  size: 20,
                ),
                suffixIcon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 15,
                ),
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
              child: Text(
                selected?.label ?? 'Rechercher et choisir une wilaya',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected == null
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: selected == null
                      ? FontWeight.w400
                      : FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        ProjectFieldError(message: errorText),
      ],
    );
  }
}

class _WilayaSearchSheet extends StatefulWidget {
  const _WilayaSearchSheet({required this.options, required this.selectedCode});

  final List<WilayaDisplayOption> options;
  final int? selectedCode;

  @override
  State<_WilayaSearchSheet> createState() => _WilayaSearchSheetState();
}

class _WilayaSearchSheetState extends State<_WilayaSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<WilayaDisplayOption> filtered = widget.options
        .where((item) {
          final String query = _query.trim().toLowerCase();
          if (query.isEmpty) return true;
          return item.name.toLowerCase().contains(query) ||
              item.code.toString().padLeft(2, '0').contains(query);
        })
        .toList(growable: false);
    final double sheetHeight = MediaQuery.sizeOf(context).height * 0.78;

    return SizedBox(
      height: sheetHeight,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Choisir une wilaya',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 13),
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (String value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Rechercher par nom ou code',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.navyLight,
                ),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 9),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'Aucune wilaya trouvée.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: filtered.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const Divider(height: 1, color: AppColors.divider),
                      itemBuilder: (BuildContext context, int index) {
                        final WilayaDisplayOption item = filtered[index];
                        final bool isSelected =
                            item.code == widget.selectedCode;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          title: Text(
                            item.label,
                            style: TextStyle(
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          trailing: isSelected
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.primary,
                                )
                              : null,
                          onTap: () => Navigator.of(context).pop(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
