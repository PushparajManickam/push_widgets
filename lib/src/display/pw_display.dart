// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../buttons/pw_action_buttons.dart';
import '../foundation/pw_tokens.dart';
import '../states/pw_states.dart';

/// Style of a [PWCard].
enum PWCardVariant {
  /// Raised with a shadow.
  elevated,

  /// Tinted fill, no shadow.
  filled,

  /// Thin outline, no shadow.
  outlined,
}

/// A Material 3 card with token padding and a correctly clipped tap ripple.
///
/// ```dart
/// PWCard(
///   variant: PWCardVariant.outlined,
///   onTap: openDetails,
///   child: const Text('Order #1234'),
/// );
/// ```
class PWCard extends StatelessWidget {
  /// Creates a card.
  const PWCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.variant = PWCardVariant.elevated,
    this.padding,
    this.margin,
    this.color,
    this.borderRadius,
  });

  /// Content.
  final Widget child;

  /// Makes the card tappable.
  final VoidCallback? onTap;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Visual style.
  final PWCardVariant variant;

  /// Inner padding. Defaults to the `spaceM` token.
  final EdgeInsetsGeometry? padding;

  /// Outer margin. Defaults to none.
  final EdgeInsetsGeometry? margin;

  /// Background colour override.
  final Color? color;

  /// Corner radius. Defaults to the `radiusM` token.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final tokens = PWTokens.of(context);
    final radius = borderRadius ?? BorderRadius.circular(tokens.radiusM);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: variant == PWCardVariant.outlined
          ? BorderSide(color: Theme.of(context).colorScheme.outlineVariant)
          : BorderSide.none,
    );
    Widget content = Padding(
      padding: padding ?? EdgeInsets.all(tokens.spaceM),
      child: child,
    );
    if (onTap != null || onLongPress != null) {
      content = InkWell(onTap: onTap, onLongPress: onLongPress, child: content);
    }
    final m = margin ?? EdgeInsets.zero;
    return switch (variant) {
      PWCardVariant.elevated => Card(
        margin: m,
        shape: shape,
        color: color,
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
      PWCardVariant.filled => Card.filled(
        margin: m,
        shape: shape,
        color: color,
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
      PWCardVariant.outlined => Card.outlined(
        margin: m,
        shape: shape,
        color: color,
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    };
  }
}

/// A section title with an optional "See all" action.
///
/// ```dart
/// PWSectionHeader(title: 'Recent orders', actionLabel: 'See all', onAction: openOrders);
/// ```
class PWSectionHeader extends StatelessWidget {
  /// Creates a section header.
  const PWSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(vertical: 4),
  });

  /// Heading text.
  final String title;

  /// Action button text.
  final String? actionLabel;

  /// Action callback; the button shows when both this and [actionLabel]
  /// are set.
  final VoidCallback? onAction;

  /// Custom trailing widget instead of the action button.
  final Widget? trailing;

  /// Outer padding.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ),
        if (trailing != null)
          trailing!
        else if (actionLabel != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    ),
  );
}

/// A label and value on one row, such as "Account number   1234 5678".
///
/// ```dart
/// PWKeyValueRow(label: 'IFSC', value: 'HDFC0001234', copyable: true);
/// ```
class PWKeyValueRow extends StatelessWidget {
  /// Creates a key-value row. Pass [value] or [valueWidget].
  const PWKeyValueRow({
    super.key,
    required this.label,
    this.value,
    this.valueWidget,
    this.copyable = false,
    this.emphasize = false,
    this.padding = const EdgeInsets.symmetric(vertical: 6),
  }) : assert(value != null || valueWidget != null);

  /// Label on the left.
  final String label;

  /// Value text on the right.
  final String? value;

  /// Custom value widget; replaces [value]'s text.
  final Widget? valueWidget;

  /// Adds a copy button for [value].
  final bool copyable;

  /// Shows label and value bold, for totals.
  final bool emphasize;

  /// Outer padding.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: emphasize
                    ? theme.textTheme.titleSmall
                    : theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
              ),
            ),
            const SizedBox(width: 16),
            // Fill the half-row so values sit flush with the end edge.
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child:
                    valueWidget ??
                    Text(
                      value!,
                      textAlign: TextAlign.end,
                      style: emphasize
                          ? theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            )
                          : theme.textTheme.bodyMedium,
                    ),
              ),
            ),
            if (copyable && value != null)
              PWCopyButton(text: value!, iconSize: 18),
          ],
        ),
      ),
    );
  }
}

/// Presence shown as a dot on a [PWAvatar].
enum PWPresence {
  /// Green.
  online,

  /// Amber.
  away,

  /// Red.
  busy,

  /// Grey.
  offline,
}

/// A round avatar: image when available, initials from [name] otherwise
/// (also when the image fails to load), with an optional presence dot.
///
/// ```dart
/// PWAvatar(name: 'Asha Rao', imageUrl: user.photoUrl, presence: PWPresence.online);
/// ```
class PWAvatar extends StatelessWidget {
  /// Creates an avatar.
  const PWAvatar({
    super.key,
    this.name,
    this.imageUrl,
    this.image,
    this.radius = 20,
    this.presence,
    this.backgroundColor,
    this.foregroundColor,
  });

  /// Person's name: initials and screen-reader label.
  final String? name;

  /// Network image URL.
  final String? imageUrl;

  /// Any image provider; wins over [imageUrl].
  final ImageProvider? image;

  /// Radius.
  final double radius;

  /// Presence dot, or none.
  final PWPresence? presence;

  /// Fallback background. Defaults to `primaryContainer`.
  final Color? backgroundColor;

  /// Initials colour. Defaults to `onPrimaryContainer`.
  final Color? foregroundColor;

  /// Up to two initials from [name].
  String get initials => (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = PWTokens.of(context);
    final fg = foregroundColor ?? scheme.onPrimaryContainer;
    final fallback = Container(
      color: backgroundColor ?? scheme.primaryContainer,
      alignment: Alignment.center,
      child: initials.isEmpty
          ? Icon(Icons.person, size: radius, color: fg)
          : Text(
              initials,
              style: TextStyle(
                color: fg,
                fontSize: radius * 0.8,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
    final provider =
        image ?? (imageUrl == null ? null : NetworkImage(imageUrl!));
    Widget avatar = SizedBox.square(
      dimension: radius * 2,
      child: ClipOval(
        child: provider == null
            ? fallback
            : Image(
                image: provider,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
    if (presence != null) {
      final dot = switch (presence!) {
        PWPresence.online => tokens.success,
        PWPresence.away => tokens.warning,
        PWPresence.busy => scheme.error,
        PWPresence.offline => scheme.outline,
      };
      avatar = Stack(
        clipBehavior: Clip.none,
        children: [
          avatar,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: radius * 0.55,
              height: radius * 0.55,
              decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: 2),
              ),
            ),
          ),
        ],
      );
    }
    return Semantics(
      label: [name, presence?.name].whereType<String>().join(', '),
      image: true,
      child: ExcludeSemantics(child: avatar),
    );
  }
}

/// A small coloured label for statuses such as Paid, Pending or Failed.
///
/// ```dart
/// const PWStatusChip(label: 'Paid', status: PWStatus.success);
/// ```
class PWStatusChip extends StatelessWidget {
  /// Creates a status chip.
  const PWStatusChip({
    super.key,
    required this.label,
    this.status = PWStatus.neutral,
    this.icon,
    this.showIcon = false,
    this.dense = false,
  });

  /// Text.
  final String label;

  /// Sets the colours.
  final PWStatus status;

  /// Custom icon.
  final IconData? icon;

  /// Shows the status icon when [icon] is null.
  final bool showIcon;

  /// Smaller padding and text.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (bg, fg) = PWTokens.of(
      context,
    ).statusColors(status, theme.colorScheme);
    final iconData = icon ?? (showIcon ? PWTokens.statusIcon(status) : null);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconData != null) ...[
            Icon(iconData, size: dense ? 12 : 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style:
                (dense
                        ? theme.textTheme.labelSmall
                        : theme.textTheme.labelMedium)
                    ?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Text cut to [trimLines] with a "Read more" toggle, shown only when the
/// text is actually longer.
///
/// ```dart
/// PWExpandableText(product.description, trimLines: 3);
/// ```
class PWExpandableText extends StatefulWidget {
  /// Creates expandable text.
  const PWExpandableText(
    this.text, {
    super.key,
    this.trimLines = 3,
    this.moreLabel = 'Read more',
    this.lessLabel = 'Read less',
    this.style,
    this.initiallyExpanded = false,
  });

  /// The text.
  final String text;

  /// Lines shown when collapsed.
  final int trimLines;

  /// Expand button text.
  final String moreLabel;

  /// Collapse button text.
  final String lessLabel;

  /// Text style.
  final TextStyle? style;

  /// Starts expanded.
  final bool initiallyExpanded;

  @override
  State<PWExpandableText> createState() => _PWExpandableTextState();
}

class _PWExpandableTextState extends State<PWExpandableText> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = DefaultTextStyle.of(context).style.merge(widget.style);
      final painter = TextPainter(
        text: TextSpan(text: widget.text, style: style),
        maxLines: widget.trimLines,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: constraints.maxWidth);
      final overflows = painter.didExceedMaxLines;
      painter.dispose();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: PWTokens.motion(
              context,
              const Duration(milliseconds: 200),
            ),
            alignment: Alignment.topCenter,
            child: Text(
              widget.text,
              style: style,
              maxLines: _expanded ? null : widget.trimLines,
              overflow: _expanded ? null : TextOverflow.ellipsis,
            ),
          ),
          if (overflows)
            TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? widget.lessLabel : widget.moreLabel),
            ),
        ],
      );
    },
  );
}

/// Progress of a [PWTimelineStep].
enum PWTimelineState {
  /// Finished.
  done,

  /// In progress.
  active,

  /// Not started.
  pending,
}

/// One step of a [PWTimeline].
class PWTimelineStep {
  /// Creates a step.
  const PWTimelineStep({
    required this.title,
    this.subtitle,
    this.trailing,
    this.state = PWTimelineState.pending,
  });

  /// Step title, such as "Shipped".
  final String title;

  /// Detail text.
  final String? subtitle;

  /// Right-aligned text, such as a time.
  final String? trailing;

  /// Progress.
  final PWTimelineState state;
}

/// A vertical list of steps joined by a line, such as order tracking.
///
/// ```dart
/// PWTimeline(steps: const [
///   PWTimelineStep(title: 'Ordered', trailing: '10:02', state: PWTimelineState.done),
///   PWTimelineStep(title: 'Shipped', state: PWTimelineState.active),
///   PWTimelineStep(title: 'Delivered'),
/// ]);
/// ```
class PWTimeline extends StatelessWidget {
  /// Creates a timeline.
  const PWTimeline({
    super.key,
    required this.steps,
    this.indicatorSize = 20,
    this.stateLabels = const {
      PWTimelineState.done: 'completed',
      PWTimelineState.active: 'in progress',
      PWTimelineState.pending: 'pending',
    },
  });

  /// The steps, top to bottom.
  final List<PWTimelineStep> steps;

  /// Dot size.
  final double indicatorSize;

  /// Screen-reader words for each state.
  final Map<PWTimelineState, String> stateLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget dot(PWTimelineState state) => Container(
      width: indicatorSize,
      height: indicatorSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: state == PWTimelineState.done ? scheme.primary : scheme.surface,
        border: Border.all(
          width: 2,
          color: state == PWTimelineState.pending
              ? scheme.outlineVariant
              : scheme.primary,
        ),
      ),
      child: switch (state) {
        PWTimelineState.done => Icon(
          Icons.check,
          size: indicatorSize * 0.65,
          color: scheme.onPrimary,
        ),
        PWTimelineState.active => Center(
          child: Container(
            width: indicatorSize * 0.4,
            height: indicatorSize * 0.4,
            decoration: BoxDecoration(
              color: scheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
        PWTimelineState.pending => null,
      },
    );
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          MergeSemantics(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: indicatorSize,
                    child: Column(
                      children: [
                        Semantics(
                          label: stateLabels[steps[i].state],
                          child: dot(steps[i].state),
                        ),
                        if (i < steps.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: steps[i].state == PWTimelineState.done
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: i == steps.length - 1 ? 0 : 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  steps[i].title,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color:
                                        steps[i].state ==
                                            PWTimelineState.pending
                                        ? scheme.onSurfaceVariant
                                        : null,
                                  ),
                                ),
                              ),
                              if (steps[i].trailing != null)
                                Text(
                                  steps[i].trailing!,
                                  style: theme.textTheme.bodySmall,
                                ),
                            ],
                          ),
                          if (steps[i].subtitle != null)
                            Text(
                              steps[i].subtitle!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A network image with a shimmer while loading, a fallback on error and a
/// fade-in. When [height] is null and a width is known, it decodes at
/// display width to save memory.
///
/// ```dart
/// PWNetworkImage(url: product.imageUrl, height: 160,
///     borderRadius: BorderRadius.circular(12));
/// ```
class PWNetworkImage extends StatelessWidget {
  /// Creates a network image.
  const PWNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    this.semanticLabel,
    this.cacheWidth,
  });

  /// Image URL.
  final String url;

  /// Width.
  final double? width;

  /// Height.
  final double? height;

  /// How the image fills its box.
  final BoxFit fit;

  /// Rounded corners.
  final BorderRadius? borderRadius;

  /// Shown while loading. Defaults to a shimmer box.
  final Widget? placeholder;

  /// Shown on error. Defaults to a broken-image icon.
  final Widget? errorWidget;

  /// Description for screen readers; null hides the image from them.
  final String? semanticLabel;

  /// Decode width in physical pixels; overrides the automatic value.
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scheme = Theme.of(context).colorScheme;
      final logicalWidth =
          width ?? (constraints.hasBoundedWidth ? constraints.maxWidth : null);
      final autoCache =
          height == null && logicalWidth != null && logicalWidth > 0
          ? (logicalWidth * MediaQuery.devicePixelRatioOf(context)).round()
          : null;
      Widget image = Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth ?? autoCache,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
        frameBuilder: (context, child, frame, sync) => sync
            ? child
            : AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: PWTokens.motion(
                  context,
                  const Duration(milliseconds: 250),
                ),
                child: child,
              ),
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : placeholder ??
                  PWShimmer(
                    child: Container(
                      width: width,
                      height: height,
                      color: scheme.surfaceContainerHighest,
                    ),
                  ),
        errorBuilder: (context, error, stackTrace) =>
            errorWidget ??
            Container(
              width: width,
              height: height,
              color: scheme.surfaceContainerHighest,
              alignment: Alignment.center,
              child: Icon(
                Icons.broken_image_outlined,
                color: scheme.onSurfaceVariant,
              ),
            ),
      );
      if (borderRadius != null) {
        image = ClipRRect(borderRadius: borderRadius!, child: image);
      }
      return image;
    },
  );
}
