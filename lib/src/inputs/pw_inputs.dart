// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../foundation/pw_money_format.dart';
import '../foundation/pw_tokens.dart';
import '../utils/pw_helpers.dart';

/// A Material 3 text field for forms: label, hint, icons and validation in
/// one widget. Use inside a [Form] for validation.
///
/// ```dart
/// PWTextField(
///   label: 'Full name',
///   textInputAction: TextInputAction.next,
///   validator: PWValidators.required(),
/// );
/// ```
class PWTextField extends StatelessWidget {
  /// Creates a text field. Pass [controller] or [initialValue], not both.
  const PWTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
    this.autofillHints,
    this.focusNode,
    this.autofocus = false,
    this.textCapitalization = TextCapitalization.none,
    this.autovalidateMode,
  }) : assert(controller == null || initialValue == null);

  /// Controls the text.
  final TextEditingController? controller;

  /// Starting text when there is no [controller].
  final String? initialValue;

  /// Floating label.
  final String? label;

  /// Placeholder.
  final String? hint;

  /// Help text below the field.
  final String? helperText;

  /// Leading icon.
  final Widget? prefixIcon;

  /// Trailing icon.
  final Widget? suffixIcon;

  /// Fixed text before the input, such as a currency symbol.
  final String? prefixText;

  /// Fixed text after the input.
  final String? suffixText;

  /// Returns an error message, or null when valid.
  final FormFieldValidator<String>? validator;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard action is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Called on tap.
  final VoidCallback? onTap;

  /// Keyboard type.
  final TextInputType? keyboardType;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Hides the text.
  final bool obscureText;

  /// Whether the field accepts input.
  final bool enabled;

  /// Shows the text without allowing edits.
  final bool readOnly;

  /// Maximum lines; null grows without limit.
  final int? maxLines;

  /// Minimum lines.
  final int? minLines;

  /// Maximum characters, with a counter.
  final int? maxLength;

  /// Input filters.
  final List<TextInputFormatter>? inputFormatters;

  /// Autofill hints such as [AutofillHints.email].
  final Iterable<String>? autofillHints;

  /// Focus node.
  final FocusNode? focusNode;

  /// Whether to focus when first shown.
  final bool autofocus;

  /// Automatic capitalisation.
  final TextCapitalization textCapitalization;

  /// When to validate automatically.
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    initialValue: initialValue,
    validator: validator,
    onChanged: onChanged,
    onFieldSubmitted: onSubmitted,
    onTap: onTap,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    obscureText: obscureText,
    enabled: enabled,
    readOnly: readOnly,
    maxLines: obscureText ? 1 : maxLines,
    minLines: minLines,
    maxLength: maxLength,
    inputFormatters: inputFormatters,
    autofillHints: autofillHints,
    focusNode: focusNode,
    autofocus: autofocus,
    textCapitalization: textCapitalization,
    autovalidateMode: autovalidateMode,
    decoration: InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helperText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      prefixText: prefixText,
      suffixText: suffixText,
    ),
  );
}

/// Scores password strength from 0 (empty or very weak) to 4 (strong).
abstract final class PWPasswordStrength {
  /// The score for [password]: points for length 8+, length 12+, mixed
  /// case, digits and symbols, capped at 4.
  static int score(String password) {
    if (password.isEmpty) return 0;
    var s = 0;
    if (password.length >= 8) s++;
    if (password.length >= 12) s++;
    if (RegExp('[a-z]').hasMatch(password) &&
        RegExp('[A-Z]').hasMatch(password)) {
      s++;
    }
    if (RegExp(r'\d').hasMatch(password)) s++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) s++;
    return s.clamp(0, 4);
  }
}

/// A password field with a show/hide toggle and an optional strength meter.
///
/// ```dart
/// PWPasswordField(showStrength: true, validator: PWValidators.minLength(8));
/// ```
class PWPasswordField extends StatefulWidget {
  /// Creates a password field.
  const PWPasswordField({
    super.key,
    this.controller,
    this.label = 'Password',
    this.hint,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.showStrength = false,
    this.autofillHints = const [AutofillHints.password],
    this.showLabel = 'Show password',
    this.hideLabel = 'Hide password',
    this.strengthLabels = const ['Too weak', 'Weak', 'Fair', 'Good', 'Strong'],
  });

  /// Controls the text.
  final TextEditingController? controller;

  /// Floating label.
  final String label;

  /// Placeholder.
  final String? hint;

  /// Returns an error message, or null when valid.
  final FormFieldValidator<String>? validator;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard action is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Shows a strength bar under the field.
  final bool showStrength;

  /// Autofill hints; use [AutofillHints.newPassword] on sign-up.
  final Iterable<String> autofillHints;

  /// Toggle label while hidden.
  final String showLabel;

  /// Toggle label while shown.
  final String hideLabel;

  /// Five labels for scores 0–4.
  final List<String> strengthLabels;

  @override
  State<PWPasswordField> createState() => _PWPasswordFieldState();
}

class _PWPasswordFieldState extends State<PWPasswordField> {
  bool _obscure = true;
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = PWTextField(
      controller: _controller,
      label: widget.label,
      hint: widget.hint,
      obscureText: _obscure,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: widget.autofillHints,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      textInputAction: widget.textInputAction,
      suffixIcon: IconButton(
        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
        tooltip: _obscure ? widget.showLabel : widget.hideLabel,
        onPressed: () => setState(() => _obscure = !_obscure),
      ),
    );
    if (!widget.showStrength) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        const SizedBox(height: 8),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) {
            final score = PWPasswordStrength.score(value.text);
            final tokens = PWTokens.of(context);
            final color = switch (score) {
              0 || 1 => Theme.of(context).colorScheme.error,
              2 => tokens.warning,
              _ => tokens.success,
            };
            return Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: score / 4,
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                // No verdict on an empty field.
                if (value.text.isNotEmpty) ...[
                  const SizedBox(width: 12),
                  Text(
                    widget.strengthLabels[score],
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: color),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// A rounded search field that reports the query after the user pauses
/// typing, with a clear button.
///
/// ```dart
/// PWSearchField(onSearch: (q) => setState(() => query = q));
/// ```
class PWSearchField extends StatefulWidget {
  /// Creates a search field.
  const PWSearchField({
    super.key,
    this.controller,
    this.onSearch,
    this.onChanged,
    this.hint = 'Search',
    this.debounce = const Duration(milliseconds: 300),
    this.autofocus = false,
    this.clearLabel = 'Clear search',
  });

  /// Controls the text.
  final TextEditingController? controller;

  /// Called with the query after [debounce] of quiet, on submit, and with
  /// '' when cleared.
  final ValueChanged<String>? onSearch;

  /// Called on every change, without delay.
  final ValueChanged<String>? onChanged;

  /// Placeholder.
  final String hint;

  /// Quiet time before [onSearch].
  final Duration debounce;

  /// Whether to focus when first shown.
  final bool autofocus;

  /// Clear button label.
  final String clearLabel;

  @override
  State<PWSearchField> createState() => _PWSearchFieldState();
}

class _PWSearchFieldState extends State<PWSearchField> {
  late final PWDebouncer _debouncer = PWDebouncer(widget.debounce);
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _debouncer.dispose();
    _own?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    _debouncer.cancel();
    widget.onChanged?.call('');
    widget.onSearch?.call('');
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controller,
        builder: (context, value, _) => TextField(
          controller: _controller,
          autofocus: widget.autofocus,
          textInputAction: TextInputAction.search,
          onChanged: (q) {
            widget.onChanged?.call(q);
            _debouncer(() => widget.onSearch?.call(q));
          },
          onSubmitted: (q) {
            _debouncer.cancel();
            widget.onSearch?.call(q);
          },
          decoration: InputDecoration(
            hintText: widget.hint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: widget.clearLabel,
                    onPressed: _clear,
                  ),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      );
}

/// One box per digit for one-time codes. Supports paste and SMS autofill.
///
/// ```dart
/// PWOtpField(length: 6, onCompleted: (code) => verify(code));
/// ```
class PWOtpField extends StatefulWidget {
  /// Creates an OTP field.
  const PWOtpField({
    super.key,
    this.length = 6,
    this.onCompleted,
    this.onChanged,
    this.controller,
    this.obscure = false,
    this.autofocus = false,
    this.digitsOnly = true,
    this.enabled = true,
    this.boxSize = 48,
    this.semanticLabel = 'One-time code',
  });

  /// Number of characters.
  final int length;

  /// Called once all boxes are filled.
  final ValueChanged<String>? onCompleted;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Controls the code; call `clear()` after a wrong code.
  final TextEditingController? controller;

  /// Shows dots instead of characters.
  final bool obscure;

  /// Whether to focus when first shown.
  final bool autofocus;

  /// Accepts digits only.
  final bool digitsOnly;

  /// Whether the field accepts input.
  final bool enabled;

  /// Width of each box.
  final double boxSize;

  /// Screen-reader label.
  final String semanticLabel;

  @override
  State<PWOtpField> createState() => _PWOtpFieldState();
}

class _PWOtpFieldState extends State<PWOtpField> {
  final _focus = FocusNode();
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        ExcludeSemantics(
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) {
              final text = value.text;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.length; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: widget.boxSize,
                      height: widget.boxSize * 1.15,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          width:
                              _focus.hasFocus &&
                                  i == text.length.clamp(0, widget.length - 1)
                              ? 2
                              : 1,
                          color:
                              _focus.hasFocus &&
                                  i == text.length.clamp(0, widget.length - 1)
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline,
                        ),
                      ),
                      child: Text(
                        i < text.length ? (widget.obscure ? '•' : text[i]) : '',
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Positioned.fill(
          child: Semantics(
            label: widget.semanticLabel,
            child: Opacity(
              opacity: 0,
              alwaysIncludeSemantics: true,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                enabled: widget.enabled,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: widget.digitsOnly
                    ? TextInputType.number
                    : TextInputType.text,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  if (widget.digitsOnly) FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                ),
                onChanged: (v) {
                  widget.onChanged?.call(v);
                  if (v.length == widget.length) widget.onCompleted?.call(v);
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A money input that reports whole minor units (paise, cents) and limits
/// decimals. Uses the theme's [PWTokens.moneyFormat] unless [format] is set.
///
/// ```dart
/// PWAmountField(
///   label: 'Amount',
///   onChanged: (paise) => amount = paise,
///   validator: (paise) => paise == null || paise <= 0 ? 'Enter an amount' : null,
/// );
/// ```
class PWAmountField extends StatelessWidget {
  /// Creates an amount field.
  const PWAmountField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.format,
    this.onChanged,
    this.validator,
    this.textInputAction,
    this.autofocus = false,
    this.enabled = true,
  });

  /// Controls the text.
  final TextEditingController? controller;

  /// Floating label.
  final String? label;

  /// Placeholder.
  final String? hint;

  /// Money format; defaults to the theme's.
  final PWMoneyFormat? format;

  /// Called with the amount in minor units, or null when empty or invalid.
  final ValueChanged<int?>? onChanged;

  /// Validates the amount in minor units.
  final String? Function(int? minorUnits)? validator;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Whether to focus when first shown.
  final bool autofocus;

  /// Whether the field accepts input.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final f = format ?? PWTokens.of(context).moneyFormat;
    final symbol = f.symbol.isEmpty ? null : f.symbol;
    return PWTextField(
      controller: controller,
      label: label,
      hint: hint,
      enabled: enabled,
      autofocus: autofocus,
      textInputAction: textInputAction,
      prefixText: f.symbolAfter || symbol == null ? null : '$symbol ',
      suffixText: f.symbolAfter ? symbol : null,
      keyboardType: TextInputType.numberWithOptions(decimal: f.decimals > 0),
      inputFormatters: [
        PWAmountInputFormatter(
          decimals: f.decimals,
          decimalSeparator: f.decimalSeparator,
        ),
      ],
      onChanged: onChanged == null ? null : (v) => onChanged!(f.parse(v)),
      validator: validator == null ? null : (v) => validator!(f.parse(v ?? '')),
    );
  }
}

/// A read-only field that opens the date picker and shows the date in the
/// app's locale.
///
/// ```dart
/// PWDateField(
///   label: 'Date of birth',
///   value: dob,
///   firstDate: DateTime(1900),
///   lastDate: DateTime.now(),
///   onChanged: (d) => setState(() => dob = d),
/// );
/// ```
class PWDateField extends StatefulWidget {
  /// Creates a date field.
  const PWDateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstDate,
    required this.lastDate,
    this.label,
    this.hint,
    this.validator,
    this.enabled = true,
    this.formatter,
  });

  /// Selected date, or null.
  final DateTime? value;

  /// Called with the picked date.
  final ValueChanged<DateTime> onChanged;

  /// Earliest selectable date.
  final DateTime firstDate;

  /// Latest selectable date.
  final DateTime lastDate;

  /// Floating label.
  final String? label;

  /// Placeholder.
  final String? hint;

  /// Validates the selected date.
  final String? Function(DateTime? value)? validator;

  /// Whether the field responds.
  final bool enabled;

  /// Custom display text; defaults to the locale's medium date.
  final String Function(DateTime date)? formatter;

  @override
  State<PWDateField> createState() => _PWDateFieldState();
}

class _PWDateFieldState extends State<PWDateField> {
  final _controller = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PWDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final v = widget.value;
    final text = v == null
        ? ''
        : widget.formatter?.call(v) ??
              MaterialLocalizations.of(context).formatCompactDate(v);
    if (_controller.text != text) _controller.text = text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final now = DateTime.now();
    final initial =
        widget.value ??
        (now.isBefore(widget.firstDate)
            ? widget.firstDate
            : now.isAfter(widget.lastDate)
            ? widget.lastDate
            : now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );
    if (picked != null) widget.onChanged(picked);
  }

  @override
  Widget build(BuildContext context) => PWTextField(
    controller: _controller,
    label: widget.label,
    hint: widget.hint,
    readOnly: true,
    enabled: widget.enabled,
    onTap: _pick,
    suffixIcon: const Icon(Icons.calendar_today_outlined),
    validator: widget.validator == null
        ? null
        : (_) => widget.validator!(widget.value),
  );
}

/// Single- or multi-select chips, such as filters or sizes.
///
/// ```dart
/// PWChipSelector<String>(
///   options: const ['S', 'M', 'L'],
///   selected: {size},
///   onChanged: (s) => setState(() => size = s.first),
///   allowEmpty: false,
/// );
/// ```
class PWChipSelector<T> extends StatelessWidget {
  /// Creates a chip selector.
  const PWChipSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.labelBuilder,
    this.multiSelect = false,
    this.allowEmpty = true,
    this.spacing = 8,
  });

  /// All options.
  final List<T> options;

  /// Currently selected options.
  final Set<T> selected;

  /// Called with the new selection.
  final ValueChanged<Set<T>> onChanged;

  /// Option text; defaults to `toString()`.
  final String Function(T option)? labelBuilder;

  /// Allows several selections.
  final bool multiSelect;

  /// Allows deselecting the last selection.
  final bool allowEmpty;

  /// Space between chips.
  final double spacing;

  void _toggle(T option, bool value) {
    if (multiSelect) {
      final next = {...selected};
      value ? next.add(option) : next.remove(option);
      if (next.isEmpty && !allowEmpty) return;
      onChanged(next);
    } else if (value) {
      onChanged({option});
    } else if (allowEmpty) {
      onChanged({});
    }
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: spacing,
    runSpacing: spacing,
    children: [
      for (final o in options)
        multiSelect
            ? FilterChip(
                label: Text(labelBuilder?.call(o) ?? '$o'),
                selected: selected.contains(o),
                onSelected: (v) => _toggle(o, v),
              )
            : ChoiceChip(
                label: Text(labelBuilder?.call(o) ?? '$o'),
                selected: selected.contains(o),
                onSelected: (v) => _toggle(o, v),
              ),
    ],
  );
}

/// Star rating for display, or input when [onChanged] is set.
///
/// ```dart
/// PWRatingBar(rating: 4.5, allowHalf: true);                    // display
/// PWRatingBar(rating: stars, onChanged: (v) => setState(() => stars = v));
/// ```
class PWRatingBar extends StatelessWidget {
  /// Creates a rating bar.
  const PWRatingBar({
    super.key,
    required this.rating,
    this.onChanged,
    this.max = 5,
    this.allowHalf = false,
    this.size = 24,
    this.color,
    this.semanticLabel = 'Rating',
  });

  /// Current rating, from 0 to [max].
  final double rating;

  /// Called with a new rating; null makes the bar read-only.
  final ValueChanged<double>? onChanged;

  /// Number of stars.
  final int max;

  /// Allows half stars (tap the left half of a star).
  final bool allowHalf;

  /// Star size.
  final double size;

  /// Star colour. Defaults to the warning token (amber).
  final Color? color;

  /// Screen-reader label.
  final String semanticLabel;

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final starColor = color ?? PWTokens.of(context).warning;
    final step = allowHalf ? 0.5 : 1.0;
    final interactive = onChanged != null;
    return Semantics(
      label: semanticLabel,
      value: '${_fmt(rating)} of $max',
      increasedValue: interactive
          ? '${_fmt((rating + step).clamp(0, max.toDouble()))} of $max'
          : null,
      decreasedValue: interactive
          ? '${_fmt((rating - step).clamp(0, max.toDouble()))} of $max'
          : null,
      onIncrease: interactive
          ? () => onChanged!((rating + step).clamp(0, max.toDouble()))
          : null,
      onDecrease: interactive
          ? () => onChanged!((rating - step).clamp(0, max.toDouble()))
          : null,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < max; i++)
              GestureDetector(
                onTapUp: interactive
                    ? (d) => onChanged!(
                        allowHalf && d.localPosition.dx < (size + 12) / 2
                            ? i + 0.5
                            : i + 1.0,
                      )
                    : null,
                child: Padding(
                  padding: EdgeInsets.all(interactive ? 6 : 0),
                  child: Icon(
                    rating >= i + 1
                        ? Icons.star_rounded
                        : rating >= i + 0.5
                        ? Icons.star_half_rounded
                        : Icons.star_outline_rounded,
                    size: size,
                    color: starColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
