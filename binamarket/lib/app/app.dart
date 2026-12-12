import 'package:flutter/material.dart';

import 'controller/app_controller.dart';
import 'routes/app_router.dart';

/// Application entry widget. Navigation details live in [AppRouter].
class BinaMarketApp extends StatefulWidget {
  const BinaMarketApp({super.key});

  @override
  State<BinaMarketApp> createState() => _BinaMarketAppState();
}

class _BinaMarketAppState extends State<BinaMarketApp> {
  late final AppController _controller = AppController();
  late final AppRouter _router = AppRouter(controller: _controller);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _router.buildApp();
}
