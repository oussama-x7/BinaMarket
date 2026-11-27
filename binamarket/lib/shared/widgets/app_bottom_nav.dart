import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class _NavDestination {
  const _NavDestination(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Fixed bottom navigation: Projet / Marché / Premium / Profil.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    this.selectedIndex = 2,
    this.onSelected,
  });

  /// Height of the bar without the bottom safe-area inset (`h-16`).
  static const double contentHeight = 64;

  final int selectedIndex;
  final ValueChanged<int>? onSelected;

  static const _destinations = [
    _NavDestination(Icons.architecture, 'Projet'),
    _NavDestination(Icons.storefront_outlined, 'Marché'),
    _NavDestination(Icons.star_border, 'Premium'),
    _NavDestination(Icons.person_outline, 'Profil'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return DecoratedBox(
      decoration: const BoxDecoration(boxShadow: AppShadows.bottomNav),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            color: AppColors.surface90,
            padding: EdgeInsets.only(bottom: bottomInset),
            child: SizedBox(
              height: contentHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (var i = 0; i < _destinations.length; i++)
                      _NavItem(
                        destination: _destinations[i],
                        active: i == selectedIndex,
                        onTap: () => onSelected?.call(i),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.active,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        active ? AppColors.primaryContainer : AppColors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: active,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64),
          child: SizedBox(
            height: 48,
            // The HTML content is 50px tall inside a fixed 48px box and simply
            // overflows (centred); OverflowBox reproduces that exactly.
            child: OverflowBox(
              maxHeight: 52,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(destination.icon, size: 24, color: color),
                  const SizedBox(height: 2),
                  Text(destination.label,
                      style: AppText.labelMd.copyWith(color: color)),
                  const SizedBox(height: 4),
                  AnimatedOpacity(
                    opacity: active ? 1 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.tertiary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
