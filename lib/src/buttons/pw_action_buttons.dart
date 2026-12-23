import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../input/pw_button.dart';
import '../material/pw_snack_bar.dart';

/// A button whose [onPressed] returns a `Future`. It shows a spinner and
/// ignores taps until the future completes, so double submits can't happen.
///
/// ```dart
/// PWAsyncButton(
///   onPressed: () => api.placeOrder(cart),
///   onError: (e, _) => showPWSnackBar(context, 'Order failed', status: PWStatus.error),
///   child: const Text('Place order'),
/// );
/// ```
class PWAsyncButton extends StatefulWidget {
  /// Creates an async button.
  const PWAsyncButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onError,
    this.variant = PWButtonVariant.filled,
    this.icon,
    this.expanded = false,
    this.style,
  });

  /// The async action. Null disables the button.
  final Future<void> Function()? onPressed;

  /// The label.
  final Widget child;

  /// Called when [onPressed] throws. Without it, the error is rethrown.
  final void Function(Object error, StackTrace stackTrace)? onError;

  /// Visual style. Defaults to filled.
  final PWButtonVariant variant;

  /// Optional leading icon.
  final Widget? icon;

  /// Stretches to full width.
  final bool expanded;

  /// Overrides the variant's default style.
  final ButtonStyle? style;

  @override
  State<PWAsyncButton> createState() => _PWAsyncButtonState();
}

class _PWAsyncButtonState extends State<PWAsyncButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } catch (error, stackTrace) {
      if (widget.onError == null) rethrow;
      widget.onError!(error, stackTrace);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PWButton(
    variant: widget.variant,
    icon: widget.icon,
    expanded: widget.expanded,
    style: widget.style,
    isLoading: _busy,
    onPressed: widget.onPressed == null ? null : _run,
    child: widget.child,
  );
}

/// A − value + control for quantities. Holding a button repeats.
///
/// ```dart
/// PWQuantityStepper(
///   value: qty,
///   min: 1,
///   max: 10,
///   onChanged: (v) => setState(() => qty = v),
/// );
/// ```
class PWQuantityStepper extends StatefulWidget {
  /// Creates a quantity stepper.
  const PWQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.step = 1,
    this.enabled = true,
    this.decrementLabel = 'Decrease',
    this.incrementLabel = 'Increase',
  });

  /// Current value.
  final int value;

  /// Called with the new value.
  final ValueChanged<int> onChanged;

  /// Lowest allowed value.
  final int min;

  /// Highest allowed value, or null for no limit.
  final int? max;

  /// Amount added or removed per press.
  final int step;

  /// Whether the buttons respond.
  final bool enabled;

  /// Screen-reader label of the minus button.
  final String decrementLabel;

  /// Screen-reader label of the plus button.
  final String incrementLabel;

  @override
  State<PWQuantityStepper> createState() => _PWQuantityStepperState();
}

class _PWQuantityStepperState extends State<PWQuantityStepper> {
  Timer? _repeat;

  bool _allowed(int next) =>
      widget.enabled &&
      next >= widget.min &&
      (widget.max == null || next <= widget.max!);

  void _change(int delta) {
    final next = widget.value + delta;
    if (!_allowed(next)) return _stop();
    widget.onChanged(next);
  }

  void _start(int delta) {
    _repeat?.cancel();
    _repeat = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => _change(delta),
    );
  }

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  Widget _button(IconData icon, String label, int delta) {
    final enabled = _allowed(widget.value + delta);
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: enabled ? () => _change(delta) : null,
      excludeSemantics: true,
      child: GestureDetector(
        onLongPressStart: enabled ? (_) => _start(delta) : null,
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        child: IconButton(
          icon: Icon(icon),
          visualDensity: VisualDensity.compact,
          onPressed: enabled ? () => _change(delta) : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(Icons.remove, widget.decrementLabel, -widget.step),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 32),
            child: Semantics(
              liveRegion: true,
              child: Text(
                '${widget.value}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          _button(Icons.add, widget.incrementLabel, widget.step),
        ],
      ),
    );
  }
}

/// A track the user slides to confirm, such as "Slide to pay".
/// Screen-reader users confirm with a double tap.
///
/// ```dart
/// PWSlideToConfirm(
///   label: 'Slide to pay ₹500',
///   onConfirmed: () => api.pay(),
/// );
/// ```
class PWSlideToConfirm extends StatefulWidget {
  /// Creates a slide-to-confirm control.
  const PWSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirmed,
    this.height = 56,
    this.threshold = 0.85,
    this.enabled = true,
    this.icon = Icons.arrow_forward,
    this.trackColor,
    this.thumbColor,
  });

  /// Text on the track.
  final String label;

  /// Called once the thumb reaches the end. The thumb shows a spinner
  /// until a returned future completes, then slides back.
  final FutureOr<void> Function() onConfirmed;

  /// Track height.
  final double height;

  /// Fraction of the track the thumb must pass to confirm.
  final double threshold;

  /// Whether the control responds.
  final bool enabled;

  /// Thumb icon.
  final IconData icon;

  /// Track colour. Defaults to `surfaceContainerHighest`.
  final Color? trackColor;

  /// Thumb colour. Defaults to `primary`.
  final Color? thumbColor;

  @override
  State<PWSlideToConfirm> createState() => _PWSlideToConfirmState();
}

class _PWSlideToConfirmState extends State<PWSlideToConfirm>
    with SingleTickerProviderStateMixin {
  late final AnimationController _position = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  bool _busy = false;

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_busy) return;
    setState(() => _busy = true);
    _position.animateTo(1);
    try {
      await widget.onConfirmed();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        _position.animateBack(0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = widget.enabled && !_busy;
    return Semantics(
      button: true,
      enabled: active,
      label: widget.label,
      onTap: active ? _confirm : null,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final thumb = widget.height - 8;
          final travel = (constraints.maxWidth - thumb - 8).clamp(
            1.0,
            double.infinity,
          );
          return Container(
            height: widget.height,
            decoration: BoxDecoration(
              color: widget.trackColor ?? scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(widget.height / 2),
            ),
            child: AnimatedBuilder(
              animation: _position,
              builder: (context, _) => Stack(
                children: [
                  Center(
                    child: Opacity(
                      opacity: (1 - _position.value).clamp(0.0, 1.0),
                      child: Text(
                        widget.label,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 4 + travel * _position.value,
                    top: 4,
                    child: GestureDetector(
                      onHorizontalDragUpdate: active
                          ? (d) => _position.value += d.primaryDelta! / travel
                          : null,
                      onHorizontalDragEnd: active
                          ? (_) => _position.value >= widget.threshold
                                ? _confirm()
                                : _position.animateBack(0)
                          : null,
                      child: Container(
                        width: thumb,
                        height: thumb,
                        decoration: BoxDecoration(
                          color: widget.enabled
                              ? widget.thumbColor ?? scheme.primary
                              : scheme.onSurface.withValues(alpha: 0.38),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: _busy
                            ? SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : Icon(widget.icon, color: scheme.onPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Copies [text] to the clipboard and confirms with a snack bar.
///
/// ```dart
/// Row(children: [Text(upiId), PWCopyButton(text: upiId)]);
/// ```
class PWCopyButton extends StatelessWidget {
  /// Creates a copy button.
  const PWCopyButton({
    super.key,
    required this.text,
    this.tooltip = 'Copy',
    this.copiedMessage = 'Copied to clipboard',
    this.showFeedback = true,
    this.onCopied,
    this.iconSize,
  });

  /// Text put on the clipboard.
  final String text;

  /// Tooltip and screen-reader label.
  final String tooltip;

  /// Snack bar text after copying.
  final String copiedMessage;

  /// Whether to show the snack bar (needs a [ScaffoldMessenger]).
  final bool showFeedback;

  /// Called after copying.
  final VoidCallback? onCopied;

  /// Icon size.
  final double? iconSize;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.copy_rounded),
    iconSize: iconSize,
    tooltip: tooltip,
    onPressed: () async {
      await Clipboard.setData(ClipboardData(text: text));
      if (!context.mounted) return;
      if (showFeedback && ScaffoldMessenger.maybeOf(context) != null) {
        showPWSnackBar(context, copiedMessage);
      }
      onCopied?.call();
    },
  );
}
