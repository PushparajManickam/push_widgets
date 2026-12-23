import 'package:flutter/widgets.dart';

/// Fixed space between widgets. Unlike `PWSpacer`, it can be `const`.
///
/// ```dart
/// const Column(children: [Text('A'), PWGap(8), Text('B')]);
/// ```
class PWGap extends StatelessWidget {
  /// A square gap: works in both rows and columns.
  const PWGap(this.size, {super.key}) : _axis = null;

  /// A gap with width only, for rows.
  const PWGap.horizontal(this.size, {super.key}) : _axis = Axis.horizontal;

  /// A gap with height only, for columns.
  const PWGap.vertical(this.size, {super.key}) : _axis = Axis.vertical;

  /// Gap size in logical pixels.
  final double size;
  final Axis? _axis;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _axis == Axis.vertical ? null : size,
    height: _axis == Axis.horizontal ? null : size,
  );
}

/// Material 3 window size classes.
enum PWWindowSize {
  /// Under 600 dp: phones.
  compact,

  /// 600–839 dp: small tablets, foldables.
  medium,

  /// 840 dp and up: tablets, desktop, web.
  expanded;

  /// The size class for [width].
  static PWWindowSize fromWidth(double width) => width < 600
      ? compact
      : width < 840
      ? medium
      : expanded;

  /// The size class of the current window.
  static PWWindowSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);
}

/// Builds a different layout per [PWWindowSize] of the space it is given.
/// Missing builders fall back to the next smaller one.
///
/// ```dart
/// PWResponsiveBuilder(
///   compact: (_) => const ListLayout(),
///   expanded: (_) => const GridLayout(),
/// );
/// ```
class PWResponsiveBuilder extends StatelessWidget {
  /// Creates a responsive builder.
  const PWResponsiveBuilder({
    super.key,
    required this.compact,
    this.medium,
    this.expanded,
  });

  /// Layout under 600 dp.
  final WidgetBuilder compact;

  /// Layout for 600–839 dp. Defaults to [compact].
  final WidgetBuilder? medium;

  /// Layout for 840 dp and up. Defaults to [medium], then [compact].
  final WidgetBuilder? expanded;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        switch (PWWindowSize.fromWidth(constraints.maxWidth)) {
          PWWindowSize.compact => compact(context),
          PWWindowSize.medium => (medium ?? compact)(context),
          PWWindowSize.expanded => (expanded ?? medium ?? compact)(context),
        },
  );
}

/// Centres [child] and caps its width, so content stays readable on
/// tablets, desktop and web.
class PWMaxWidth extends StatelessWidget {
  /// Creates a width-capped container.
  const PWMaxWidth({
    super.key,
    required this.child,
    this.maxWidth = 840,
    this.padding = EdgeInsets.zero,
    this.alignment = Alignment.topCenter,
  });

  /// The content.
  final Widget child;

  /// Maximum width in logical pixels.
  final double maxWidth;

  /// Padding inside the capped area.
  final EdgeInsetsGeometry padding;

  /// Where the capped area sits when there is spare width.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      // Fill up to the cap; Align alone would shrink content to fit.
      child: SizedBox(
        width: double.infinity,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}
