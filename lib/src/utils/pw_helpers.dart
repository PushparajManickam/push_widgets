import 'dart:async';

import 'package:flutter/services.dart';

/// A form-field validator: returns an error message, or null when valid.
typedef PWValidator = String? Function(String? value);

/// Ready-made validators for `TextFormField` and `PWTextField`.
///
/// ```dart
/// PWTextField(
///   label: 'Email',
///   validator: PWValidators.compose([
///     PWValidators.required(),
///     PWValidators.email(),
///   ]),
/// );
/// ```
abstract final class PWValidators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  /// Fails on null, empty or whitespace-only values.
  static PWValidator required([String message = 'This field is required']) =>
      (v) => v == null || v.trim().isEmpty ? message : null;

  /// Fails on values that aren't an email address. Empty passes; combine
  /// with [required].
  static PWValidator email([String message = 'Enter a valid email']) =>
      (v) =>
          v == null || v.isEmpty || _email.hasMatch(v.trim()) ? null : message;

  /// Fails when shorter than [length] characters. Empty passes.
  static PWValidator minLength(int length, [String? message]) =>
      (v) => v == null || v.isEmpty || v.length >= length
      ? null
      : message ?? 'Enter at least $length characters';

  /// Fails when longer than [length] characters.
  static PWValidator maxLength(int length, [String? message]) =>
      (v) => v == null || v.length <= length
      ? null
      : message ?? 'Enter at most $length characters';

  /// Fails when the value doesn't match [pattern]. Empty passes.
  static PWValidator pattern(RegExp pattern, String message) =>
      (v) => v == null || v.isEmpty || pattern.hasMatch(v) ? null : message;

  /// Fails on values that aren't a whole number. Empty passes.
  static PWValidator numeric([String message = 'Enter a number']) =>
      pattern(RegExp(r'^-?\d+$'), message);

  /// Fails when the value differs from [other], such as a password
  /// confirmation.
  static PWValidator matches(
    String Function() other, [
    String message = 'Values do not match',
  ]) =>
      (v) => v == other() ? null : message;

  /// Runs [validators] in order and returns the first error.
  static PWValidator compose(List<PWValidator> validators) => (v) {
    for (final validate in validators) {
      final error = validate(v);
      if (error != null) return error;
    }
    return null;
  };
}

/// Text helpers for numbers and sensitive values.
abstract final class PWFormatters {
  /// Short form of large numbers: 950, 1.2K, 3.4M, 1.1B, 2T.
  static String compact(num value, {int decimals = 1}) {
    final abs = value.abs();
    const units = [(1e12, 'T'), (1e9, 'B'), (1e6, 'M'), (1e3, 'K')];
    for (final (size, suffix) in units) {
      if (abs >= size) {
        var text = (value / size).toStringAsFixed(decimals);
        if (text.contains('.')) {
          text = text.replaceFirst(RegExp(r'\.?0+$'), '');
        }
        return '$text$suffix';
      }
    }
    return value is int ? '$value' : _trim(value.toStringAsFixed(decimals));
  }

  static String _trim(String s) =>
      s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;

  /// Hides all but the last [visible] characters: `•••• 1234`.
  /// Spaces in [value] are ignored.
  static String mask(String value, {int visible = 4, String char = '•'}) {
    final clean = value.replaceAll(' ', '');
    if (clean.length <= visible) return clean;
    return '${char * 4} ${clean.substring(clean.length - visible)}';
  }
}

/// Runs only the last action after [delay] of quiet, such as searching
/// once the user stops typing. Call [dispose] when done.
///
/// ```dart
/// final debouncer = PWDebouncer(const Duration(milliseconds: 300));
/// onChanged: (q) => debouncer(() => search(q));
/// ```
class PWDebouncer {
  /// Creates a debouncer.
  PWDebouncer([this.delay = const Duration(milliseconds: 300)]);

  /// Quiet time before the action runs.
  final Duration delay;
  Timer? _timer;

  /// Schedules [action], cancelling any pending one.
  void call(void Function() action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  /// Whether an action is waiting to run.
  bool get isPending => _timer?.isActive ?? false;

  /// Cancels the pending action.
  void cancel() => _timer?.cancel();

  /// Cancels the pending action; the debouncer can still be reused.
  void dispose() => cancel();
}

/// Allows only a number with at most [decimals] fraction digits.
class PWAmountInputFormatter extends TextInputFormatter {
  /// Creates the formatter.
  PWAmountInputFormatter({this.decimals = 2, this.decimalSeparator = '.'});

  /// Maximum fraction digits.
  final int decimals;

  /// The decimal separator users type.
  final String decimalSeparator;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final sep = RegExp.escape(decimalSeparator);
    final pattern = decimals == 0
        ? RegExp(r'^\d*$')
        : RegExp('^\\d*($sep\\d{0,$decimals})?\$');
    return pattern.hasMatch(newValue.text) ? newValue : oldValue;
  }
}
