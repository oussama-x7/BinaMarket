import 'package:flutter/material.dart';

import './profileScreen/widgets/settingsSection.dart';

void main() {
  runApp(const Myapp());
}

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: SettingsSection(title: 'Oussama', children: []),
    );
  }
}
