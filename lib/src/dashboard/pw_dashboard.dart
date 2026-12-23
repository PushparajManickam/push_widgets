import 'dart:math' as math;

import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../display/pw_display.dart';
import '../foundation/pw_tokens.dart';

/// A small line chart without axes, for trends inside cards.
///
/// ```dart
/// PWSparkline(values: const [3, 5, 4, 8, 7, 10], height: 40);
/// ```
class PWSparkline extends StatelessWidget {
  /// Creates a sparkline.
  const PWSparkline({
    super.key,
    required this.values,
    this.height = 40,
    this.color,
    this.strokeWidth = 2,
    this.fill = true,
    this.semanticLabel,
  });

  /// Data points, left to right.
  final List<double> values;

  /// Height.
  final double height;

  /// Line colour. Defaults to `primary`.
  final Color? color;

  /// Line width.
  final double strokeWidth;

  /// Shades the area under the line.
  final bool fill;

  /// Screen-reader summary, such as "Up 12% this week".
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    image: semanticLabel != null,
    excludeSemantics: true,
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: values,
          color: color ?? Theme.of(context).colorScheme.primary,
          strokeWidth: strokeWidth,
          fill: fill,
        ),
      ),
    ),
  );
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.values,
    required this.color,
    required this.strokeWidth,
    required this.fill,
  });

  final List<double> values;
  final Color color;
  final double strokeWidth;
  final bool fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce(math.min);
    final hi = values.reduce(math.max);
    final range = hi - lo == 0 ? 1 : hi - lo;
    final inset = strokeWidth / 2;
    final h = size.height - strokeWidth;
    final dx = size.width / (values.length - 1);
    final line = Path();
    for (var i = 0; i < values.length; i++) {
      final p = Offset(i * dx, inset + h - (values[i] - lo) / range * h);
      i == 0 ? line.moveTo(p.dx, p.dy) : line.lineTo(p.dx, p.dy);
    }
    if (fill) {
      final area = Path.from(line)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.25), color.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      );
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter old) =>
      !listEquals(old.values, values) ||
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.fill != fill;
}

/// A KPI card: label, big value, change versus the previous period, and an
/// optional sparkline.
///
/// ```dart
/// PWStatCard(
///   label: 'Revenue',
///   value: '₹4.2L',
///   change: 12.5,
///   trend: const [3, 5, 4, 8, 7, 10],
/// );
/// ```
class PWStatCard extends StatelessWidget {
  /// Creates a stat card.
  const PWStatCard({
    super.key,
    required this.label,
    required this.value,
    this.change,
    this.changeLabel,
    this.icon,
    this.trend,
    this.onTap,
    this.positiveIsGood = true,
  });

  /// Metric name.
  final String label;

  /// Formatted value.
  final String value;

  /// Percentage change; positive shows an up arrow.
  final double? change;

  /// Text after the change, such as "vs last week".
  final String? changeLabel;

  /// Icon beside the label.
  final IconData? icon;

  /// Sparkline data.
  final List<double>? trend;

  /// Called on tap.
  final VoidCallback? onTap;

  /// False for metrics where going up is bad, such as churn: colours flip.
  final bool positiveIsGood;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = change;
    final good = c == null || c == 0 || (c > 0) == positiveIsGood;
    final changeColor = c == null || c == 0
        ? scheme.onSurfaceVariant
        : good
        ? PWTokens.of(context).success
        : scheme.error;
    return PWCard(
      variant: PWCardVariant.outlined,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (c != null)
            Semantics(
              label:
                  '${c >= 0 ? 'up' : 'down'} ${c.abs().toStringAsFixed(1)} percent ${changeLabel ?? ''}',
              excludeSemantics: true,
              child: Row(
                children: [
                  Icon(
                    c > 0
                        ? Icons.arrow_upward
                        : c < 0
                        ? Icons.arrow_downward
                        : Icons.remove,
                    size: 14,
                    color: changeColor,
                  ),
                  Text(
                    ' ${c.abs().toStringAsFixed(1)}%',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: changeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (changeLabel != null)
                    Flexible(
                      child: Text(
                        ' $changeLabel',
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (trend != null && trend!.length > 1) ...[
            const SizedBox(height: 8),
            PWSparkline(values: trend!, height: 36, color: changeColor),
          ],
        ],
      ),
    );
  }
}

/// A circular progress ring with a label in the middle, such as a budget
/// used or a goal reached.
///
/// ```dart
/// PWProgressRing(value: 0.72, center: const Text('72%'));
/// ```
class PWProgressRing extends StatelessWidget {
  /// Creates a progress ring.
  const PWProgressRing({
    super.key,
    required this.value,
    this.size = 96,
    this.strokeWidth = 10,
    this.center,
    this.color,
    this.backgroundColor,
    this.semanticLabel,
    this.animate = true,
  });

  /// Progress from 0 to 1 (clamped).
  final double value;

  /// Diameter.
  final double size;

  /// Ring width.
  final double strokeWidth;

  /// Content in the middle. Defaults to the percentage.
  final Widget? center;

  /// Ring colour. Defaults to `primary`.
  final Color? color;

  /// Track colour. Defaults to `surfaceContainerHighest`.
  final Color? backgroundColor;

  /// Screen-reader label.
  final String? semanticLabel;

  /// Animates to new values.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final v = value.clamp(0.0, 1.0);
    final percent = '${(v * 100).round()}%';
    return Semantics(
      label: semanticLabel,
      value: percent,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: v),
          duration: animate
              ? PWTokens.motion(context, const Duration(milliseconds: 600))
              : Duration.zero,
          curve: Curves.easeOutCubic,
          builder: (context, animated, child) => Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: animated,
                strokeWidth: strokeWidth,
                strokeCap: StrokeCap.round,
                color: color ?? scheme.primary,
                backgroundColor:
                    backgroundColor ?? scheme.surfaceContainerHighest,
              ),
              Center(child: child),
            ],
          ),
          child:
              center ??
              Text(
                percent,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
        ),
      ),
    );
  }
}

/// One part of a [PWSegmentedBar].
class PWSegment {
  /// Creates a segment.
  const PWSegment({required this.label, required this.value, this.color});

  /// Name, such as "Food".
  final String label;

  /// Size relative to the other segments.
  final double value;

  /// Colour. Defaults to a theme colour by position.
  final Color? color;
}

/// A horizontal bar split into parts, such as spending by category, with
/// an optional legend.
///
/// ```dart
/// PWSegmentedBar(segments: const [
///   PWSegment(label: 'Food', value: 4200),
///   PWSegment(label: 'Rent', value: 15000),
///   PWSegment(label: 'Travel', value: 2600),
/// ]);
/// ```
class PWSegmentedBar extends StatelessWidget {
  /// Creates a segmented bar.
  const PWSegmentedBar({
    super.key,
    required this.segments,
    this.height = 12,
    this.showLegend = true,
    this.gap = 2,
  });

  /// Parts; zero and negative values are skipped.
  final List<PWSegment> segments;

  /// Bar height.
  final double height;

  /// Shows labels and percentages under the bar.
  final bool showLegend;

  /// Space between parts.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = [
      scheme.primary,
      scheme.tertiary,
      scheme.secondary,
      scheme.error,
      scheme.primaryContainer,
      scheme.tertiaryContainer,
    ];
    final parts = segments.where((s) => s.value > 0).toList();
    final total = parts.fold<double>(0, (sum, s) => sum + s.value);
    Color colorAt(int i) => parts[i].color ?? palette[i % palette.length];
    String pct(PWSegment s) => '${(s.value / total * 100).round()}%';
    if (total == 0) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(height),
        ),
      );
    }
    return Semantics(
      label: parts.map((s) => '${s.label} ${pct(s)}').join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(height),
            child: SizedBox(
              height: height,
              child: Row(
                spacing: gap,
                children: [
                  for (var i = 0; i < parts.length; i++)
                    Expanded(
                      flex: math.max(
                        1,
                        (parts[i].value / total * 1000).round(),
                      ),
                      child: ColoredBox(color: colorAt(i)),
                    ),
                ],
              ),
            ),
          ),
          if (showLegend) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 4,
              children: [
                for (var i = 0; i < parts.length; i++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colorAt(i),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${parts[i].label} ${pct(parts[i])}',
                        style: theme.textTheme.labelMedium,
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
