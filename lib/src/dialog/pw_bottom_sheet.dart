import 'package:flutter/material.dart';

// PWBottomSheet: Helper to show a modal bottom sheet with Material 3 styling.
Future<T?> showPWBottomSheet<T>(
  BuildContext context, {
  required Widget child,
  bool isScrollControlled = true,
  double borderRadius = 24,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(borderRadius),
        topRight: Radius.circular(borderRadius),
      ),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(ctx).viewInsets.bottom,
      ),
      child: child,
    ),
  );
}