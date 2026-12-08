import 'package:flutter/material.dart';

import 'package:binamarket/core/localization/display_labels.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class StoreFilterSheet extends StatefulWidget {
  final RangeValues initialPriceRange;
  final bool initialInStockOnly;
  final bool initialDeliveryToWilaya;
  final bool initialVerifiedOnly;
  final VoidCallback onReset;
  final void Function(
    RangeValues priceRange,
    bool inStockOnly,
    bool deliveryToWilaya,
    bool verifiedOnly,
  ) onApply;

  const StoreFilterSheet({
    super.key,
    required this.initialPriceRange,
    required this.initialInStockOnly,
    required this.initialDeliveryToWilaya,
    required this.initialVerifiedOnly,
    required this.onReset,
    required this.onApply,
  });

  @override
  State<StoreFilterSheet> createState() => _StoreFilterSheetState();
}

class _StoreFilterSheetState extends State<StoreFilterSheet> {
  late RangeValues _priceRange;
  late bool _inStockOnly;
  late bool _deliveryToWilaya;
  late bool _verifiedOnly;

  @override
  void initState() {
    super.initState();
    _priceRange = widget.initialPriceRange;
    _inStockOnly = widget.initialInStockOnly;
    _deliveryToWilaya = widget.initialDeliveryToWilaya;
    _verifiedOnly = widget.initialVerifiedOnly;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.tune, color: AppColors.casbah, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    l10n.storeFilterTitle,
                    style: textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () {
                  widget.onReset();
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.restart_alt, size: 18),
                label: Text(l10n.storeReset),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Price range
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.storePriceRangeLabel,
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                l10n.storePriceRangeValue(
                  DisplayLabels.formatNumber(context, _priceRange.start.round()),
                  DisplayLabels.formatNumber(context, _priceRange.end.round()),
                ),
                style: textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF825422),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 200000,
            divisions: 40,
            activeColor: AppColors.casbah,
            inactiveColor: AppColors.surfaceHigh,
            onChanged: (val) => setState(() => _priceRange = val),
          ),
          const SizedBox(height: 8),
          const Divider(color: AppColors.surfaceHigh, height: 1),
          const SizedBox(height: 12),

          _buildSwitchRow(
            textTheme,
            icon: Icons.check_box,
            iconColor: const Color(0xFF825422),
            title: l10n.storeFilterInStockTitle,
            subtitle: l10n.storeFilterInStockSub,
            value: _inStockOnly,
            onChanged: (v) => setState(() => _inStockOnly = v),
          ),
          _buildSwitchRow(
            textTheme,
            icon: Icons.local_shipping,
            iconColor: AppColors.casbah,
            title: l10n.storeFilterDeliveryTitle,
            subtitle: l10n.storeFilterDeliverySub,
            value: _deliveryToWilaya,
            onChanged: (v) => setState(() => _deliveryToWilaya = v),
          ),
          _buildSwitchRow(
            textTheme,
            icon: Icons.verified_user,
            iconColor: AppColors.primary,
            title: l10n.storeFilterVerifiedTitle,
            subtitle: l10n.storeFilterVerifiedSub,
            value: _verifiedOnly,
            onChanged: (v) => setState(() => _verifiedOnly = v),
          ),
          const SizedBox(height: 18),

          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: () {
                widget.onApply(
                  _priceRange,
                  _inStockOnly,
                  _deliveryToWilaya,
                  _verifiedOnly,
                );
                Navigator.pop(context);
              },
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(
                l10n.storeApplyFilters,
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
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

  Widget _buildSwitchRow(
    TextTheme textTheme, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AppColors.surfaceLow,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.white,
            activeTrackColor: AppColors.terracotta,
          ),
        ],
      ),
    );
  }
}
