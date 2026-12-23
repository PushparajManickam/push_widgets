// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Shows a modal bottom sheet with Material 3 styling that moves above the
/// keyboard. Returns the value the sheet is popped with.
///
/// ```dart
/// final picked = await showPWBottomSheet<String>(
///   context,
///   showDragHandle: true,
///   child: const FilterPanel(),
/// );
/// ```
Future<T?> showPWBottomSheet<T>(
  BuildContext context, {
  required Widget child,
  bool isScrollControlled = true,
  double borderRadius = 24,
  bool showDragHandle = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useRootNavigator = false,
  Color? backgroundColor,
  BoxConstraints? constraints,
  RouteSettings? routeSettings,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    showDragHandle: showDragHandle,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useRootNavigator: useRootNavigator,
    constraints: constraints,
    routeSettings: routeSettings,
    backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(borderRadius),
        topRight: Radius.circular(borderRadius),
      ),
    ),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: child,
    ),
  );
}
