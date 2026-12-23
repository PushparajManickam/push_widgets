// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../foundation/pw_tokens.dart';

/// Shows a floating Material snack bar.
///
/// Pass [status] for a coloured success / warning / error / info snack bar
/// with an icon. By default a new snack bar replaces the one on screen
/// instead of queuing behind it.
///
/// ```dart
/// showPWSnackBar(context, 'Saved');
/// showPWSnackBar(context, 'Payment failed', status: PWStatus.error);
/// ```
void showPWSnackBar(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 3),
  SnackBarAction? action,
  PWStatus? status,
  bool showCloseIcon = false,
  bool replaceCurrent = true,
}) {
  final theme = Theme.of(context);
  var background = theme.colorScheme.inverseSurface;
  Color? foreground;
  if (status != null && status != PWStatus.neutral) {
    (background, foreground) = PWTokens.of(
      context,
    ).statusColors(status, theme.colorScheme);
  }
  final snackBar = SnackBar(
    content: status == null
        ? Text(message)
        : Row(
            children: [
              Icon(PWTokens.statusIcon(status), color: foreground),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message, style: TextStyle(color: foreground)),
              ),
            ],
          ),
    duration: duration,
    behavior: SnackBarBehavior.floating,
    backgroundColor: background,
    showCloseIcon: showCloseIcon,
    closeIconColor: foreground,
    action: action,
  );
  final messenger = ScaffoldMessenger.of(context);
  if (replaceCurrent) messenger.hideCurrentSnackBar();
  messenger.showSnackBar(snackBar);
}
