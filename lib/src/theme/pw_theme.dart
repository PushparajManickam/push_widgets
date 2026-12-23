// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../foundation/pw_tokens.dart';

/// PWTheme: Common theme system using Material 3.
///
/// Provides light and dark ThemeData configured with Material 3.
/// You can use these in your `MaterialApp`:
///
/// ```dart
/// MaterialApp(
///   theme: PWTheme.light,
///   darkTheme: PWTheme.dark,
///   themeMode: ThemeMode.system,
/// )
/// ```
class PWTheme {
  static const Color _seed = Color(0xFF2962FF);

  /// Builds a Material 3 theme from [seedColor], with [PWTokens] attached.
  ///
  /// ```dart
  /// MaterialApp(
  ///   theme: PWTheme.build(seedColor: Colors.teal),
  ///   darkTheme: PWTheme.build(seedColor: Colors.teal, brightness: Brightness.dark),
  /// );
  /// ```
  static ThemeData build({
    Color seedColor = _seed,
    Brightness brightness = Brightness.light,
    PWTokens? tokens,
    String? fontFamily,
    TextTheme? textTheme,
  }) {
    return ThemeData(
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: brightness,
      ),
      useMaterial3: true,
      fontFamily: fontFamily,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(centerTitle: true),
      extensions: [
        tokens ??
            (brightness == Brightness.dark ? PWTokens.dark : PWTokens.light),
      ],
    );
  }

  /// Light theme (Material 3) using a seed color.
  static final ThemeData light = build();

  /// Dark theme (Material 3) using the same seed color.
  static final ThemeData dark = build(brightness: Brightness.dark);
}
