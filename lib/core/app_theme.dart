import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

/// App theming helper for Material You dynamic colors + accessible defaults.
class AppTheme {
  AppTheme._();

  static ThemeData light(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF7F7FB),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE6E6F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE6E6F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData dark(ColorScheme scheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFF0B1020),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF121A33),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF121A33),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF273055)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF273055)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
    );
  }

  /// Provides a `ColorScheme` using Dynamic Color when supported.
  static Widget builder({
    required Widget Function(ColorScheme light, ColorScheme dark) child,
  }) {
    const isTest = bool.fromEnvironment('FLUTTER_TEST');
    final seed = const Color(0xFF4F46E5);
    if (isTest) {
      final light = ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.light,
      );
      final dark = ColorScheme.fromSeed(
        seedColor: seed,
        brightness: Brightness.dark,
      );
      return child(light, dark);
    }

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final light =
            (lightDynamic ??
                    ColorScheme.fromSeed(
                      seedColor: seed,
                      brightness: Brightness.light,
                    ))
                .harmonized();
        final dark =
            (darkDynamic ??
                    ColorScheme.fromSeed(
                      seedColor: seed,
                      brightness: Brightness.dark,
                    ))
                .harmonized();
        return child(light, dark);
      },
    );
  }
}
