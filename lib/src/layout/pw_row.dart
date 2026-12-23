import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A [Row] with an optional uniform [gap] between children.
///
/// ```dart
/// const PWRow(gap: 8, children: [Text('A'), Text('B')]);
/// ```
class PWRow extends StatelessWidget {
  /// Creates a horizontal layout with [gap] logical pixels between children.
  const PWRow({
    super.key,
    required this.children,
    this.gap,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
    this.textDirection,
    this.verticalDirection = VerticalDirection.down,
    this.textBaseline,
  });

  /// The widgets to lay out.
  final List<Widget> children;

  /// Space between adjacent children. Null or negative means no space.
  final double? gap;

  /// See [Row.mainAxisAlignment].
  final MainAxisAlignment mainAxisAlignment;

  /// See [Row.crossAxisAlignment]. [CrossAxisAlignment.baseline] requires
  /// [textBaseline].
  final CrossAxisAlignment crossAxisAlignment;

  /// See [Row.mainAxisSize].
  final MainAxisSize mainAxisSize;

  /// See [Row.textDirection].
  final TextDirection? textDirection;

  /// See [Row.verticalDirection].
  final VerticalDirection verticalDirection;

  /// See [Row.textBaseline].
  final TextBaseline? textBaseline;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      textDirection: textDirection,
      verticalDirection: verticalDirection,
      textBaseline: textBaseline,
      spacing: math.max(0, gap ?? 0),
      children: children,
    );
  }
}
