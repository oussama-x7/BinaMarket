import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/store/presentation/widgets/storeCategoryGrid.dart';

/// Pure UI category metadata and price formatting helpers for StoreScreen.
abstract final class StoreUiHelpers {
  static const List<StoreCategoryItem> categories = [
    StoreCategoryItem(
      id: 'cement',
      label: 'Cement',
      countLabel: '32 refs',
      icon: Icons.inventory_2,
      iconColor: AppColors.casbah,
      bgColor: AppColors.surfaceHigh,
    ),
    StoreCategoryItem(
      id: 'bricks',
      label: 'Bricks',
      countLabel: '18 refs',
      icon: Icons.grid_view,
      iconColor: Color(0xFF825422),
      bgColor: AppColors.ochreFixed,
    ),
    StoreCategoryItem(
      id: 'steel',
      label: 'Steel',
      countLabel: '45 refs',
      icon: Icons.format_align_justify,
      iconColor: AppColors.primary,
      bgColor: AppColors.surfaceContainer,
    ),
    StoreCategoryItem(
      id: 'tiles',
      label: 'Tiles',
      countLabel: '74 refs',
      icon: Icons.auto_awesome_mosaic,
      iconColor: AppColors.ochre,
      bgColor: AppColors.ochreFixed,
    ),
    StoreCategoryItem(
      id: 'paint',
      label: 'Paint',
      countLabel: '29 refs',
      icon: Icons.format_paint,
      iconColor: AppColors.casbah,
      bgColor: AppColors.surfaceHigh,
    ),
    StoreCategoryItem(
      id: 'plumbing',
      label: 'Plumbing',
      countLabel: '61 refs',
      icon: Icons.plumbing,
      iconColor: AppColors.primary,
      bgColor: AppColors.surfaceContainer,
    ),
    StoreCategoryItem(
      id: 'electrical',
      label: 'Electrical',
      countLabel: '88 refs',
      icon: Icons.bolt,
      iconColor: Color(0xFF825422),
      bgColor: AppColors.ochreFixed,
    ),
    StoreCategoryItem(
      id: 'tools',
      label: 'Tools',
      countLabel: '50 refs',
      icon: Icons.construction,
      iconColor: AppColors.terracotta,
      bgColor: Color(0xFFFFDBCD),
    ),
  ];

  static String formatPrice(double price) {
    final s = price.round().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
