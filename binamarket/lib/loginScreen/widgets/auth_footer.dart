import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

class AuthFooter extends StatelessWidget {
  const AuthFooter({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 23, bottom: 6),
    child: Text(
      'BinaMarket · Designed for Algeria’s builders.',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 11,
        height: 1.4,
        letterSpacing: 0.1,
      ),
    ),
  );
}
