import 'package:flutter/material.dart';

// PWSnackBar: Helper to show a Material snack bar with sensible defaults.
void showPWSnackBar(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 3),
  SnackBarAction? action,
}) {
  final theme = Theme.of(context);
  final snackBar = SnackBar(
    content: Text(message),
    duration: duration,
    behavior: SnackBarBehavior.floating,
    backgroundColor: theme.colorScheme.inverseSurface,
    action: action,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}