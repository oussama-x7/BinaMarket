import 'package:flutter/material.dart';

import '../theme/colors.dart';

class InformationPersonalScreen extends StatelessWidget {
  const InformationPersonalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Personal Information'),
      ),
      body: const Center(
        child: Text('Personal Information Screen'),
      ),
    );
  }
}
