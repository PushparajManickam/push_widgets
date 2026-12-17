import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A [Column] with an optional uniform [gap] between children.
///
/// ```dart
/// const PWColumn(gap: 8, children: [Text('A'), Text('B')]);
/// ```
class PWColumn extends StatelessWidget {
  /// Creates a vertical layout with [gap] logical pixels between children.
  const PWColumn({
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

  /// See [Column.mainAxisAlignment].
  final MainAxisAlignment mainAxisAlignment;

  /// See [Column.crossAxisAlignment]. [CrossAxisAlignment.baseline] requires
  /// [textBaseline].
  final CrossAxisAlignment crossAxisAlignment;

  /// See [Column.mainAxisSize].
  final MainAxisSize mainAxisSize;

  /// See [Column.textDirection].
  final TextDirection? textDirection;

  /// See [Column.verticalDirection].
  final VerticalDirection verticalDirection;

  /// See [Column.textBaseline].
  final TextBaseline? textBaseline;

  @override
  Widget build(BuildContext context) {
    return Column(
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
