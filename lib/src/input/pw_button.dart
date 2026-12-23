// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Visual style of a [PWButton].
enum PWButtonVariant {
  /// [ElevatedButton]. The default, for backward compatibility.
  elevated,

  /// [FilledButton]: the main action on a screen.
  filled,

  /// [FilledButton.tonal]: a secondary but prominent action.
  tonal,

  /// [OutlinedButton]: a medium-emphasis action.
  outlined,

  /// [TextButton]: a low-emphasis action.
  text,
}

/// PWButton: a Material 3 button with variants, an optional icon, a
/// loading state and a full-width option.
///
/// Example:
/// ```dart
/// PWButton(
///   onPressed: () {},
///   child: const Text('Click Me'),
/// )
///
/// PWButton(
///   variant: PWButtonVariant.filled,
///   icon: const Icon(Icons.send),
///   isLoading: sending,
///   expanded: true,
///   onPressed: send,
///   child: const Text('Send'),
/// )
/// ```
class PWButton extends StatelessWidget {
  /// Called on tap. Null disables the button.
  final VoidCallback? onPressed;

  /// The label, usually a [Text].
  final Widget child;

  /// Overrides the variant's default style.
  final ButtonStyle? style;

  /// Focus node for keyboard focus.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// How the button's content is clipped.
  final Clip clipBehavior;

  /// Visual style. Defaults to [PWButtonVariant.elevated].
  final PWButtonVariant variant;

  /// Optional leading icon.
  final Widget? icon;

  /// Shows a spinner in place of [icon] and disables the button.
  final bool isLoading;

  /// Stretches the button to the full available width.
  final bool expanded;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Creates a button.
  const PWButton({
    super.key,
    required this.child,
    this.onPressed,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
    this.variant = PWButtonVariant.elevated,
    this.icon,
    this.isLoading = false,
    this.expanded = false,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final pressed = isLoading ? null : onPressed;
    final longPress = isLoading ? null : onLongPress;
    final leading = isLoading ? const _ButtonSpinner() : icon;
    final Widget button;
    if (leading == null) {
      button = switch (variant) {
        PWButtonVariant.elevated => ElevatedButton(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: child,
        ),
        PWButtonVariant.filled => FilledButton(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: child,
        ),
        PWButtonVariant.tonal => FilledButton.tonal(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: child,
        ),
        PWButtonVariant.outlined => OutlinedButton(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: child,
        ),
        PWButtonVariant.text => TextButton(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: child,
        ),
      };
    } else {
      button = switch (variant) {
        PWButtonVariant.elevated => ElevatedButton.icon(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          icon: leading,
          label: child,
        ),
        PWButtonVariant.filled => FilledButton.icon(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          icon: leading,
          label: child,
        ),
        PWButtonVariant.tonal => FilledButton.tonalIcon(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          icon: leading,
          label: child,
        ),
        PWButtonVariant.outlined => OutlinedButton.icon(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          icon: leading,
          label: child,
        ),
        PWButtonVariant.text => TextButton.icon(
          onPressed: pressed,
          onLongPress: longPress,
          style: style,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          icon: leading,
          label: child,
        ),
      };
    }
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

// Reads the button's icon colour, so it matches every variant.
class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      color: IconTheme.of(context).color,
    ),
  );
}
