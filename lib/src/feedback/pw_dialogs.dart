// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../foundation/pw_tokens.dart';
import '../states/pw_states.dart';

bool _isApple(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
}

Widget _action(
  BuildContext context, {
  required String label,
  required VoidCallback onPressed,
  bool primary = false,
  bool destructive = false,
}) {
  if (_isApple(context)) {
    return CupertinoDialogAction(
      onPressed: onPressed,
      isDefaultAction: primary,
      isDestructiveAction: destructive,
      child: Text(label),
    );
  }
  return TextButton(
    onPressed: onPressed,
    style: destructive
        ? TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          )
        : null,
    child: Text(label),
  );
}

/// Asks the user to confirm. Resolves to true only when they confirm;
/// dismissing counts as false. Cupertino-styled on iOS and macOS.
///
/// ```dart
/// if (await showPWConfirmDialog(context,
///     title: 'Delete card?', confirmLabel: 'Delete', destructive: true)) {
///   deleteCard();
/// }
/// ```
Future<bool> showPWConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
  bool barrierDismissible = true,
}) async {
  final result = await showAdaptiveDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        _action(
          ctx,
          label: cancelLabel,
          onPressed: () => Navigator.pop(ctx, false),
        ),
        _action(
          ctx,
          label: confirmLabel,
          primary: true,
          destructive: destructive,
          onPressed: () => Navigator.pop(ctx, true),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Shows a message with a single dismiss button.
///
/// ```dart
/// await showPWAlertDialog(context, title: 'Session expired',
///     message: 'Please sign in again.');
/// ```
Future<void> showPWAlertDialog(
  BuildContext context, {
  required String title,
  String? message,
  String okLabel = 'OK',
}) {
  return showAdaptiveDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog.adaptive(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        _action(
          ctx,
          label: okLabel,
          primary: true,
          onPressed: () => Navigator.pop(ctx),
        ),
      ],
    ),
  );
}

/// Asks for one line of text. Resolves to the text, or null on cancel.
///
/// ```dart
/// final name = await showPWInputDialog(context,
///     title: 'Rename', initialValue: list.name,
///     validator: PWValidators.required());
/// ```
Future<String?> showPWInputDialog(
  BuildContext context, {
  required String title,
  String? initialValue,
  String? label,
  String? hint,
  String confirmLabel = 'Save',
  String cancelLabel = 'Cancel',
  String? Function(String?)? validator,
  TextInputType? keyboardType,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _InputDialog(
      title: title,
      initialValue: initialValue,
      label: label,
      hint: hint,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      validator: validator,
      keyboardType: keyboardType,
    ),
  );
}

class _InputDialog extends StatefulWidget {
  const _InputDialog({
    required this.title,
    required this.confirmLabel,
    required this.cancelLabel,
    this.initialValue,
    this.label,
    this.hint,
    this.validator,
    this.keyboardType,
  });

  final String title, confirmLabel, cancelLabel;
  final String? initialValue, label, hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;

  @override
  State<_InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<_InputDialog> {
  late final _controller = TextEditingController(text: widget.initialValue);
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _controller.text);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Form(
      key: _formKey,
      child: TextFormField(
        controller: _controller,
        autofocus: true,
        keyboardType: widget.keyboardType,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
        ),
        validator: widget.validator,
        onFieldSubmitted: (_) => _submit(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.cancelLabel),
      ),
      TextButton(onPressed: _submit, child: Text(widget.confirmLabel)),
    ],
  );
}

/// One option in [showPWActionSheet].
class PWSheetAction<T> {
  /// Creates an option.
  const PWSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.destructive = false,
  });

  /// Option text.
  final String label;

  /// Value returned when picked.
  final T value;

  /// Optional icon (Material only).
  final IconData? icon;

  /// Shows the option in the error colour.
  final bool destructive;
}

/// Shows a list of options and resolves to the picked value, or null.
/// A Cupertino action sheet on iOS and macOS, a bottom sheet elsewhere.
///
/// ```dart
/// final choice = await showPWActionSheet<String>(context, actions: const [
///   PWSheetAction(label: 'Camera', value: 'camera', icon: Icons.photo_camera),
///   PWSheetAction(label: 'Gallery', value: 'gallery', icon: Icons.photo),
/// ]);
/// ```
Future<T?> showPWActionSheet<T>(
  BuildContext context, {
  required List<PWSheetAction<T>> actions,
  String? title,
  String? message,
  String cancelLabel = 'Cancel',
}) {
  if (_isApple(context)) {
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: title == null ? null : Text(title),
        message: message == null ? null : Text(message),
        actions: [
          for (final a in actions)
            CupertinoActionSheetAction(
              isDestructiveAction: a.destructive,
              onPressed: () => Navigator.pop(ctx, a.value),
              child: Text(a.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: Text(cancelLabel),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null)
              ListTile(
                title: Text(title, style: Theme.of(ctx).textTheme.titleMedium),
                subtitle: message == null ? null : Text(message),
              ),
            for (final a in actions)
              ListTile(
                leading: a.icon == null
                    ? null
                    : Icon(a.icon, color: a.destructive ? scheme.error : null),
                title: Text(
                  a.label,
                  style: a.destructive ? TextStyle(color: scheme.error) : null,
                ),
                onTap: () => Navigator.pop(ctx, a.value),
              ),
          ],
        ),
      );
    },
  );
}

/// Blocks the screen with a spinner while an async task runs.
abstract final class PWLoadingOverlay {
  /// Runs [task] behind a modal spinner and returns its result. The
  /// overlay closes even if [task] throws; the error is rethrown.
  ///
  /// ```dart
  /// final receipt = await PWLoadingOverlay.run(context, () => api.pay(),
  ///     message: 'Processing payment…');
  /// ```
  static Future<T> run<T>(
    BuildContext context,
    Future<T> Function() task, {
    String? message,
  }) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: PWLoader(message: message),
            ),
          ),
        ),
      ),
    );
    navigator.push(route);
    try {
      return await task();
    } finally {
      if (route.isActive) navigator.removeRoute(route);
    }
  }
}

/// An inline, coloured message box for info, success, warning or error.
///
/// ```dart
/// PWInlineMessage(
///   status: PWStatus.warning,
///   title: 'KYC pending',
///   message: 'Complete KYC to raise your limit.',
///   action: TextButton(onPressed: openKyc, child: const Text('Complete now')),
/// );
/// ```
class PWInlineMessage extends StatelessWidget {
  /// Creates an inline message.
  const PWInlineMessage({
    super.key,
    required this.message,
    this.title,
    this.status = PWStatus.info,
    this.icon,
    this.action,
    this.onDismiss,
    this.dismissLabel = 'Dismiss',
  });

  /// Body text.
  final String message;

  /// Optional bold heading.
  final String? title;

  /// Sets colours and the default icon.
  final PWStatus status;

  /// Overrides the status icon.
  final IconData? icon;

  /// Optional action below the text.
  final Widget? action;

  /// Shows a close button when set.
  final VoidCallback? onDismiss;

  /// Close button label.
  final String dismissLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = PWTokens.of(context);
    final (bg, fg) = tokens.statusColors(status, theme.colorScheme);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(tokens.radiusM),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? PWTokens.statusIcon(status), color: fg),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: theme.textTheme.titleSmall?.copyWith(color: fg),
                    ),
                  Text(
                    message,
                    style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                  ),
                  if (action != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: action,
                    ),
                ],
              ),
            ),
            if (onDismiss != null)
              IconButton(
                icon: const Icon(Icons.close),
                color: fg,
                tooltip: dismissLabel,
                visualDensity: VisualDensity.compact,
                onPressed: onDismiss,
              ),
          ],
        ),
      ),
    );
  }
}
