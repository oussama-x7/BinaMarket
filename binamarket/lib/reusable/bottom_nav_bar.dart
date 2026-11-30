import 'package:flutter/material.dart';

import '../app_colors.dart';

/// The four top-level destinations, in the order they appear in the bar.
enum NavTab {
  tracking('Tracking', Icons.assignment_outlined, Icons.assignment),
  store('Store', Icons.storefront_outlined, Icons.storefront),
  premium(
    'Premium',
    Icons.workspace_premium_outlined,
    Icons.workspace_premium,
  ),
  profile('Profile', Icons.person_outline, Icons.person);

  const NavTab(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Hosts the four main screens and switches between them with
/// [AppBottomNavBar].
///
/// The screens are passed in, so this file does not depend on any of them.
/// Each screen keeps its state (scroll position, form input and so on) while
/// another tab is showing.
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    required this.trackingScreen,
    required this.storeScreen,
    required this.premiumScreen,
    required this.profileScreen,
    this.initialTab = NavTab.tracking,
  });

  final Widget trackingScreen;
  final Widget storeScreen;
  final Widget premiumScreen;
  final Widget profileScreen;

  /// The tab shown when the shell is first created.
  final NavTab initialTab;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  late NavTab _currentTab = widget.initialTab;

  void _selectTab(NavTab tab) {
    if (tab == _currentTab) return;
    // Close the keyboard so that a hidden screen does not keep the focus.
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentTab = tab);
  }

  Widget _screenFor(NavTab tab) {
    return switch (tab) {
      NavTab.tracking => widget.trackingScreen,
      NavTab.store => widget.storeScreen,
      NavTab.premium => widget.premiumScreen,
      NavTab.profile => widget.profileScreen,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentTab.index,
        sizing: StackFit.expand,
        children: [
          for (final tab in NavTab.values)
            // Hidden screens pause their animations and take no part in Hero
            // transitions.
            HeroMode(
              enabled: tab == _currentTab,
              child: TickerMode(
                enabled: tab == _currentTab,
                child: _screenFor(tab),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentTab: _currentTab,
        onTabSelected: _selectTab,
      ),
    );
  }
}

/// A floating, rounded bottom navigation bar.
///
/// It spans the width of a phone and stays centred, at a limited width, on
/// larger screens.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  final NavTab currentTab;
  final ValueChanged<NavTab> onTabSelected;

  static const double _tabletBreakpoint = 600;
  static const double _maxWidth = 560;
  static const double _maxTextScale = 1.3;
  static const BorderRadius _borderRadius = BorderRadius.all(
    Radius.circular(24),
  );

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= _tabletBreakpoint;
    final margin = isWide ? 24.0 : 12.0;

    return SafeArea(
      top: false,
      // The larger of the device inset and the margin is used on each side.
      minimum: EdgeInsets.fromLTRB(margin, 0, margin, margin),
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Align(
          // Without this the bar would expand to fill the whole screen.
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: _borderRadius,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: _maxTextScale,
                    child: Row(
                      children: [
                        for (final tab in NavTab.values)
                          Expanded(
                            child: _NavItem(
                              tab: tab,
                              isSelected: tab == currentTab,
                              onTap: () => onTabSelected(tab),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One destination: an icon in an animated pill, with its label underneath.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final NavTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  static const Duration _duration = Duration(milliseconds: 250);
  static const double _pillHeight = 32;
  static const double _pillMinWidth = 32;
  static const double _pillMaxWidth = 56;

  @override
  Widget build(BuildContext context) {
    final labelStyle =
        Theme.of(context).textTheme.labelMedium ??
        const TextStyle(fontSize: 12);

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            // progress runs from 0 (unselected) to 1 (selected).
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: isSelected ? 1.0 : 0.0),
              duration: _duration,
              curve: Curves.easeOutCubic,
              builder: (context, progress, _) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width:
                          _pillMinWidth +
                          (_pillMaxWidth - _pillMinWidth) * progress,
                      height: _pillHeight,
                      alignment: Alignment.center,
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: AppColors.primary.withAlpha(
                          (255 * progress).round(),
                        ),
                      ),
                      child: Icon(
                        isSelected ? tab.selectedIcon : tab.icon,
                        size: 22,
                        color: Color.lerp(
                          AppColors.textSecondary,
                          AppColors.textLight,
                          progress,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Shrinks the label instead of overflowing on very narrow
                    // screens.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tab.label,
                        maxLines: 1,
                        style: labelStyle.copyWith(
                          color: Color.lerp(
                            AppColors.textSecondary,
                            AppColors.primaryDark,
                            progress,
                          ),
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}