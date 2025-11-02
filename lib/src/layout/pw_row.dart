import 'package:flutter/widgets.dart';

// PWRow: A Row wrapper with optional spacing between children.
class PWRow extends StatelessWidget {
  const PWRow({
    super.key,
    required this.children,
    this.gap,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.mainAxisSize = MainAxisSize.max,
  });

  final List<Widget> children;
  final double? gap;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  @override
  Widget build(BuildContext context) {
    final hasGap = (gap ?? 0) > 0;
    final spacedChildren = hasGap
        ? _interleave(children, SizedBox(width: gap))
        : children;
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: mainAxisSize,
      children: spacedChildren,
    );
  }

  List<Widget> _interleave(List<Widget> items, Widget spacer) {
    if (items.isEmpty) return items;
    final result = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      result.add(items[i]);
      if (i != items.length - 1) result.add(spacer);
    }
    return result;
  }
}