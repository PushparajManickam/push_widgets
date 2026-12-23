import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../input/pw_button.dart';

/// Animates a shimmer highlight across [child], for loading placeholders.
/// Wrap a whole group of [PWSkeleton]s (with `shimmer: false`) in one
/// shimmer so they move in sync. Stops when the platform reduces motion.
class PWShimmer extends StatefulWidget {
  /// Creates a shimmer.
  const PWShimmer({
    super.key,
    required this.child,
    this.enabled = true,
    this.baseColor,
    this.highlightColor,
    this.period = const Duration(milliseconds: 1500),
  });

  /// The placeholder to animate.
  final Widget child;

  /// Whether the shimmer runs.
  final bool enabled;

  /// Darker colour. Defaults to `surfaceContainerHighest`.
  final Color? baseColor;

  /// Lighter colour. Defaults to `surface`.
  final Color? highlightColor;

  /// Time for one sweep.
  final Duration period;

  @override
  State<PWShimmer> createState() => _PWShimmerState();
}

class _PWShimmerState extends State<PWShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _sync();
  }

  @override
  void didUpdateWidget(PWShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (!widget.enabled || _reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || _reduceMotion) return widget.child;
    final scheme = Theme.of(context).colorScheme;
    final base = widget.baseColor ?? scheme.surfaceContainerHighest;
    final highlight = widget.highlightColor ?? scheme.surface;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: [base, highlight, base],
          stops: const [0.35, 0.5, 0.65],
          transform: _SlideGradient(_controller.value),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.progress);
  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (2 * progress - 1), 0, 0);
}

enum _SkeletonKind { rect, circle, text }

/// A grey placeholder shape shown while content loads. Needs a bounded
/// width when [width] is null.
///
/// ```dart
/// Row(children: [
///   const PWSkeleton.circle(size: 40),
///   const SizedBox(width: 12),
///   const Expanded(child: PWSkeleton.text(lines: 2)),
/// ]);
/// ```
class PWSkeleton extends StatelessWidget {
  /// A rectangle.
  const PWSkeleton.rect({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
    this.shimmer = true,
  }) : lines = 1,
       _kind = _SkeletonKind.rect;

  /// A circle of diameter [size].
  const PWSkeleton.circle({super.key, double size = 40, this.shimmer = true})
    : width = size,
      height = size,
      borderRadius = null,
      lines = 1,
      _kind = _SkeletonKind.circle;

  /// [lines] text lines; the last is shorter.
  const PWSkeleton.text({
    super.key,
    this.lines = 3,
    this.width,
    this.height = 12,
    this.shimmer = true,
  }) : borderRadius = null,
       _kind = _SkeletonKind.text;

  /// Width; null fills the available width.
  final double? width;

  /// Height (of each line for text).
  final double height;

  /// Corner radius for rectangles.
  final BorderRadius? borderRadius;

  /// Number of lines for text.
  final int lines;

  /// Wraps the shape in its own [PWShimmer].
  final bool shimmer;

  final _SkeletonKind _kind;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget box(double? w) => Container(
      width: w ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: color,
        shape: _kind == _SkeletonKind.circle
            ? BoxShape.circle
            : BoxShape.rectangle,
        borderRadius: _kind == _SkeletonKind.circle
            ? null
            : borderRadius ?? BorderRadius.circular(6),
      ),
    );
    Widget shape = _kind != _SkeletonKind.text
        ? box(width)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < lines; i++)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                  child: i == lines - 1 && lines > 1
                      ? FractionallySizedBox(widthFactor: 0.6, child: box(null))
                      : box(width),
                ),
            ],
          );
    if (shimmer) shape = PWShimmer(child: shape);
    return ExcludeSemantics(child: shape);
  }
}

/// A centred spinner with an optional message.
class PWLoader extends StatelessWidget {
  /// Creates a loader.
  const PWLoader({super.key, this.message, this.semanticLabel = 'Loading'});

  /// Text under the spinner.
  final String? message;

  /// Screen-reader label when [message] is null.
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: message ?? semanticLabel,
    container: true,
    excludeSemantics: true,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!, textAlign: TextAlign.center),
          ],
        ],
      ),
    ),
  );
}

/// A centred illustration, title, message and optional action, for empty
/// lists and first-run screens.
///
/// ```dart
/// PWEmptyState(
///   icon: Icons.shopping_cart_outlined,
///   title: 'Your cart is empty',
///   action: PWButton(onPressed: browse, child: const Text('Start shopping')),
/// );
/// ```
class PWEmptyState extends StatelessWidget {
  /// Creates an empty state.
  const PWEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.iconColor,
    this.illustration,
    this.action,
  });

  /// Heading.
  final String title;

  /// Supporting text.
  final String? message;

  /// Icon shown when there is no [illustration].
  final IconData icon;

  /// Icon colour. Defaults to `onSurfaceVariant`.
  final Color? iconColor;

  /// Replaces the icon, such as an image.
  final Widget? illustration;

  /// Button or link below the text.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            illustration ??
                Icon(
                  icon,
                  size: 64,
                  color: iconColor ?? theme.colorScheme.onSurfaceVariant,
                ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 24), action!],
          ],
        ),
      ),
    );
  }
}

/// An error screen with an optional retry button.
///
/// ```dart
/// PWErrorState(message: 'Check your connection.', onRetry: reload);
/// ```
class PWErrorState extends StatelessWidget {
  /// Creates an error state.
  const PWErrorState({
    super.key,
    this.title = 'Something went wrong',
    this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
    this.icon = Icons.error_outline,
  });

  /// Heading.
  final String title;

  /// Supporting text.
  final String? message;

  /// Shows a retry button when set.
  final VoidCallback? onRetry;

  /// Retry button text.
  final String retryLabel;

  /// Icon.
  final IconData icon;

  @override
  Widget build(BuildContext context) => PWEmptyState(
    title: title,
    message: message,
    icon: icon,
    iconColor: Theme.of(context).colorScheme.error,
    action: onRetry == null
        ? null
        : PWButton(
            variant: PWButtonVariant.tonal,
            icon: const Icon(Icons.refresh),
            onPressed: onRetry,
            child: Text(retryLabel),
          ),
  );
}

/// Builds the data of a future or stream, with loading, error and empty
/// states handled.
///
/// Lists, maps and strings count as empty when they have no items; pass
/// [isEmpty] for other types.
///
/// ```dart
/// PWAsyncView<List<Order>>.future(
///   future: _ordersFuture,
///   onRetry: () => setState(() => _ordersFuture = api.orders()),
///   builder: (context, orders) => OrderList(orders),
/// );
/// ```
class PWAsyncView<T> extends StatelessWidget {
  /// Builds from a [Future]. Create the future outside `build`, or it
  /// restarts on every rebuild.
  const PWAsyncView.future({
    super.key,
    required Future<T> this.future,
    required this.builder,
    this.loading,
    this.error,
    this.empty,
    this.isEmpty,
    this.initialData,
    this.onRetry,
  }) : stream = null;

  /// Builds from a [Stream], showing its latest value.
  const PWAsyncView.stream({
    super.key,
    required Stream<T> this.stream,
    required this.builder,
    this.loading,
    this.error,
    this.empty,
    this.isEmpty,
    this.initialData,
    this.onRetry,
  }) : future = null;

  /// The future to wait for.
  final Future<T>? future;

  /// The stream to listen to.
  final Stream<T>? stream;

  /// Builds the data.
  final Widget Function(BuildContext context, T data) builder;

  /// Loading state. Defaults to [PWLoader].
  final WidgetBuilder? loading;

  /// Error state. Defaults to [PWErrorState] (with the error text in debug
  /// builds only).
  final Widget Function(BuildContext context, Object error)? error;

  /// Empty state. Defaults to [PWEmptyState].
  final WidgetBuilder? empty;

  /// Decides whether data is empty.
  final bool Function(T data)? isEmpty;

  /// Data shown before the first result.
  final T? initialData;

  /// Retry action for the default error state.
  final VoidCallback? onRetry;

  bool _empty(T? data) {
    if (data == null) return true;
    if (isEmpty != null) return isEmpty!(data);
    return switch (data) {
      Iterable<Object?>() => data.isEmpty,
      Map<Object?, Object?>() => data.isEmpty,
      String() => data.isEmpty,
      _ => false,
    };
  }

  Widget _build(BuildContext context, AsyncSnapshot<T> snapshot) {
    if (snapshot.hasError) {
      return error?.call(context, snapshot.error!) ??
          PWErrorState(
            message: kDebugMode ? '${snapshot.error}' : null,
            onRetry: onRetry,
          );
    }
    if (!snapshot.hasData &&
        (snapshot.connectionState == ConnectionState.waiting ||
            snapshot.connectionState == ConnectionState.none)) {
      return loading?.call(context) ?? const PWLoader();
    }
    if (_empty(snapshot.data)) {
      return empty?.call(context) ??
          const PWEmptyState(title: 'Nothing here yet');
    }
    return builder(context, snapshot.data as T);
  }

  @override
  Widget build(BuildContext context) => future != null
      ? FutureBuilder<T>(
          future: future,
          initialData: initialData,
          builder: _build,
        )
      : StreamBuilder<T>(
          stream: stream,
          initialData: initialData,
          builder: _build,
        );
}
