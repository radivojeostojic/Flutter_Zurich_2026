import 'package:flutter/material.dart';
import 'typography.dart';

/// Shared theme used by all features via core_design_system.
class AppTheme {
  static const _primaryColor = Color(0xFF1565C0);
  static const _accentColor = Color(0xFF26A69A);

  static ThemeData get light => ThemeData(
        colorSchemeSeed: _primaryColor,
        useMaterial3: true,
        textTheme: AppTypography.textTheme,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
}
