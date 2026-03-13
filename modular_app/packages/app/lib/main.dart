import 'package:flutter/material.dart';
import 'package:core_design_system/core_design_system.dart';
import 'injection.dart';
import 'router.dart';

/// App shell — the composition root.
/// Depends on everything. Everything else depends only downward.
void main() {
  setupDependencies();
  runApp(const ShopApp());
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ShopApp',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
