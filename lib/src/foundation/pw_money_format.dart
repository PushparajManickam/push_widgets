import 'package:flutter/foundation.dart';

/// Formats and parses money held as whole minor units (paise, cents).
///
/// Store money as `int` minor units to avoid floating-point rounding:
/// `12345` with 2 decimals is `123.45`.
///
/// ```dart
/// const inr = PWMoneyFormat(symbol: '₹', indianGrouping: true);
/// inr.format(12345678); // ₹1,23,456.78
/// inr.parse('1,234.5'); // 123450
/// ```
@immutable
class PWMoneyFormat {
  /// Creates a money format.
  const PWMoneyFormat({
    this.symbol = '',
    this.decimals = 2,
    this.groupSeparator = ',',
    this.decimalSeparator = '.',
    this.indianGrouping = false,
    this.symbolAfter = false,
    this.spaceBetween = false,
  }) : assert(decimals >= 0 && decimals <= 6);

  /// Currency symbol, such as `₹` or `$`. Empty shows no symbol.
  final String symbol;

  /// Digits after the decimal separator; also the size of a minor unit.
  final int decimals;

  /// Separator between digit groups. Empty disables grouping.
  final String groupSeparator;

  /// Separator before the fraction.
  final String decimalSeparator;

  /// Groups as 1,23,45,678 (lakh/crore) instead of 12,345,678.
  final bool indianGrouping;

  /// Puts the symbol after the number (`10,00 €`).
  final bool symbolAfter;

  /// Puts a space between number and symbol.
  final bool spaceBetween;

  int get _divisor {
    var d = 1;
    for (var i = 0; i < decimals; i++) {
      d *= 10;
    }
    return d;
  }

  /// Formats [minorUnits]. [showPlus] prefixes positive amounts with `+`.
  String format(int minorUnits, {bool showPlus = false}) {
    final abs = minorUnits.abs();
    final whole = _group((abs ~/ _divisor).toString());
    final number = decimals == 0
        ? whole
        : '$whole$decimalSeparator${(abs % _divisor).toString().padLeft(decimals, '0')}';
    final space = spaceBetween && symbol.isNotEmpty ? ' ' : '';
    final text = symbolAfter ? '$number$space$symbol' : '$symbol$space$number';
    if (minorUnits < 0) return '-$text';
    if (showPlus && minorUnits > 0) return '+$text';
    return text;
  }

  /// Parses user input such as `1,234.50` into minor units, or null if
  /// the text is empty or invalid (including too many decimals).
  int? parse(String text) {
    var s = text.trim();
    if (symbol.isNotEmpty) s = s.replaceAll(symbol, '');
    if (groupSeparator.isNotEmpty) s = s.replaceAll(groupSeparator, '');
    s = s.replaceAll(' ', '').replaceAll(decimalSeparator, '.');
    final match = RegExp(r'^(-?)(\d*)(?:\.(\d*))?$').firstMatch(s);
    if (match == null) return null;
    final wholeText = match.group(2)!;
    final fracText = match.group(3) ?? '';
    if (wholeText.isEmpty && fracText.isEmpty) return null;
    if (fracText.length > decimals) return null;
    final whole = wholeText.isEmpty ? 0 : int.parse(wholeText);
    final frac = fracText.isEmpty
        ? 0
        : int.parse(fracText.padRight(decimals, '0'));
    final value = whole * _divisor + frac;
    return match.group(1) == '-' ? -value : value;
  }

  String _group(String digits) {
    if (groupSeparator.isEmpty || digits.length <= 3) return digits;
    final size = indianGrouping ? 2 : 3;
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[digits.substring(digits.length - 3)];
    while (rest.length > size) {
      parts.insert(0, rest.substring(rest.length - size));
      rest = rest.substring(0, rest.length - size);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    return parts.join(groupSeparator);
  }

  /// Returns a copy with the given fields replaced.
  PWMoneyFormat copyWith({
    String? symbol,
    int? decimals,
    String? groupSeparator,
    String? decimalSeparator,
    bool? indianGrouping,
    bool? symbolAfter,
    bool? spaceBetween,
  }) => PWMoneyFormat(
    symbol: symbol ?? this.symbol,
    decimals: decimals ?? this.decimals,
    groupSeparator: groupSeparator ?? this.groupSeparator,
    decimalSeparator: decimalSeparator ?? this.decimalSeparator,
    indianGrouping: indianGrouping ?? this.indianGrouping,
    symbolAfter: symbolAfter ?? this.symbolAfter,
    spaceBetween: spaceBetween ?? this.spaceBetween,
  );

  @override
  bool operator ==(Object other) =>
      other is PWMoneyFormat &&
      other.symbol == symbol &&
      other.decimals == decimals &&
      other.groupSeparator == groupSeparator &&
      other.decimalSeparator == decimalSeparator &&
      other.indianGrouping == indianGrouping &&
      other.symbolAfter == symbolAfter &&
      other.spaceBetween == spaceBetween;

  @override
  int get hashCode => Object.hash(
    symbol,
    decimals,
    groupSeparator,
    decimalSeparator,
    indianGrouping,
    symbolAfter,
    spaceBetween,
  );
}
