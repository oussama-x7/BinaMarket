import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

enum AuthTab { login, register }

class AuthToggle extends StatelessWidget {
  const AuthToggle({
    super.key,
    required this.selectedTab,
    required this.onSelected,
  });

  final AuthTab selectedTab;
  final ValueChanged<AuthTab> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.beige.withValues(alpha: 0.72),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      children: [
        _TabButton(
          label: 'Login',
          selected: selectedTab == AuthTab.login,
          onTap: () => onSelected(AuthTab.login),
        ),
        _TabButton(
          label: 'Create Account',
          selected: selectedTab == AuthTab.register,
          onTap: () => onSelected(AuthTab.register),
        ),
      ],
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: AppColors.surface.withValues(alpha: selected ? 1 : 0),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: selected ? null : onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? const <BoxShadow>[
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
