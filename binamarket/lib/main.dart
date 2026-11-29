import 'package:flutter/material.dart';

import 'theme/theme.dart';
import 'profileScreen/ProfileScreen.dart';
import 'notification/notification.dart';
import 'calculator/calculator.dart';
import 'storeScreen/storeScreen.dart';

void main() {
  runApp(const Myapp());
}

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const StoreScreen(),
    );
  }
}
