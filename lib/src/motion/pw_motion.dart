import 'dart:async';
import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../foundation/pw_tokens.dart';
import '../states/pw_states.dart';

/// Fades [child] in once, optionally sliding from [offset] (a fraction of
/// its size). Shows the child at once when the platform reduces motion.
///
/// ```dart
/// PWFadeIn(delay: const Duration(milliseconds: 100), child: Hero());
/// ```
class PWFadeIn extends StatefulWidget {
  /// Creates a fade-in.
  const PWFadeIn({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 400),
    this.delay = Duration.zero,
    this.curve = Curves.easeOutCubic,
    this.offset = Offset.zero,
  });

  /// The content.
  final Widget child;

  /// Animation length.
  final Duration duration;

  /// Wait before starting.
  final Duration delay;

  /// Easing.
  final Curve curve;

  /// Starting offset, as a fraction of the child's size.
  final Offset offset;

  @override
  State<PWFadeIn> createState() => _PWFadeInState();
}

class _PWFadeInState extends State<PWFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );
  late final Animation<Offset> _slide = Tween(
    begin: widget.offset,
    end: Offset.zero,
  ).animate(_curve);
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
    } else if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _curve,
    child: widget.offset == Offset.zero
        ? widget.child
        : SlideTransition(position: _slide, child: widget.child),
  );
}

/// Slides [child] in from [offset] while fading in.
///
/// ```dart
/// const PWSlideIn(child: PromoBanner());
/// ```
class PWSlideIn extends StatelessWidget {
  /// Creates a slide-in.
  const PWSlideIn({
    super.key,
    required this.child,
    this.offset = const Offset(0, 0.15),
    this.duration = const Duration(milliseconds: 400),
    this.delay = Duration.zero,
    this.curve = Curves.easeOutCubic,
  });

  /// The content.
  final Widget child;

  /// Starting offset, as a fraction of the child's size.
  final Offset offset;

  /// Animation length.
  final Duration duration;

  /// Wait before starting.
  final Duration delay;

  /// Easing.
  final Curve curve;

  @override
  Widget build(BuildContext context) => PWFadeIn(
    offset: offset,
    duration: duration,
    delay: delay,
    curve: curve,
    child: child,
  );
}

/// A column whose children fade and slide in one after another.
/// For long scrolling lists, wrap each item in `PWFadeIn(delay: ...)`
/// inside your `ListView.builder` instead.
///
/// ```dart
/// PWStaggeredList(children: [for (final a in accounts) AccountTile(a)]);
/// ```
class PWStaggeredList extends StatelessWidget {
  /// Creates a staggered list.
  const PWStaggeredList({
    super.key,
    required this.children,
    this.interval = const Duration(milliseconds: 60),
    this.maxDelay = const Duration(milliseconds: 600),
    this.itemDuration = const Duration(milliseconds: 400),
    this.offset = const Offset(0, 0.1),
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  /// Items.
  final List<Widget> children;

  /// Delay between items.
  final Duration interval;

  /// Upper limit on any item's delay.
  final Duration maxDelay;

  /// Each item's animation length.
  final Duration itemDuration;

  /// Starting offset of each item.
  final Offset offset;

  /// Horizontal alignment of items.
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: crossAxisAlignment,
    children: [
      for (var i = 0; i < children.length; i++)
        PWFadeIn(
          delay: Duration(
            microseconds: math.min(
              interval.inMicroseconds * i,
              maxDelay.inMicroseconds,
            ),
          ),
          duration: itemDuration,
          offset: offset,
          child: children[i],
        ),
    ],
  );
}

/// A number that counts to its new value when it changes, such as a
/// balance or a statistic. Screen readers hear only the final value.
///
/// ```dart
/// PWAnimatedCounter(value: balance, formatter: (v) => fmt.format(v.round()));
/// ```
class PWAnimatedCounter extends StatelessWidget {
  /// Creates an animated counter.
  const PWAnimatedCounter({
    super.key,
    required this.value,
    this.duration = const Duration(milliseconds: 700),
    this.curve = Curves.easeOutCubic,
    this.formatter,
    this.style,
    this.animateFromZero = true,
  });

  /// The value to show.
  final num value;

  /// Count duration.
  final Duration duration;

  /// Easing.
  final Curve curve;

  /// Turns the in-between number into text. Defaults to whole numbers for
  /// `int` values and two decimals for `double` values.
  final String Function(num value)? formatter;

  /// Text style.
  final TextStyle? style;

  /// Counts up from zero on first build.
  final bool animateFromZero;

  String _format(num v) =>
      formatter?.call(v) ??
      (value is int ? '${v.round()}' : v.toStringAsFixed(2));

  @override
  Widget build(BuildContext context) => Semantics(
    label: _format(value),
    child: ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(
          begin: animateFromZero ? 0 : value.toDouble(),
          end: value.toDouble(),
        ),
        duration: PWTokens.motion(context, duration),
        curve: curve,
        builder: (context, v, _) =>
            Text(_format(value is int ? v.round() : v), style: style),
      ),
    ),
  );
}

/// Makes any widget a button that shrinks slightly while pressed. Works
/// with the keyboard (Enter/Space) and screen readers, and shows a focus
/// outline.
///
/// ```dart
/// PWPressable(onTap: openOffer, semanticLabel: 'Open offer', child: OfferCard());
/// ```
class PWPressable extends StatefulWidget {
  /// Creates a pressable.
  const PWPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.96,
    this.haptic = false,
    this.semanticLabel,
    this.enabled = true,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  /// The content.
  final Widget child;

  /// Called on tap, Enter or Space.
  final VoidCallback? onTap;

  /// Called on long press.
  final VoidCallback? onLongPress;

  /// Scale while pressed.
  final double pressedScale;

  /// Plays a selection haptic on tap.
  final bool haptic;

  /// Screen-reader label.
  final String? semanticLabel;

  /// Whether it responds.
  final bool enabled;

  /// Shape of the focus outline.
  final BorderRadius borderRadius;

  @override
  State<PWPressable> createState() => _PWPressableState();
}

class _PWPressableState extends State<PWPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  void _tap() {
    if (!_enabled || widget.onTap == null) return;
    if (widget.haptic) HapticFeedback.selectionClick();
    widget.onTap!();
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: _enabled,
    label: widget.semanticLabel,
    onTap: _enabled && widget.onTap != null ? _tap : null,
    child: FocusableActionDetector(
      enabled: _enabled,
      mouseCursor: _enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onShowFocusHighlight: (v) => setState(() => _focused = v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _tap();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: _enabled ? _tap : null,
        onLongPress: _enabled ? widget.onLongPress : null,
        child: AnimatedScale(
          scale: _pressed ? widget.pressedScale : 1,
          duration: PWTokens.motion(context, const Duration(milliseconds: 100)),
          child: Container(
            foregroundDecoration: _focused
                ? BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 2,
                    ),
                    borderRadius: widget.borderRadius,
                  )
                : null,
            child: widget.child,
          ),
        ),
      ),
    ),
  );
}

/// An action revealed by swiping a [PWSwipeActions] row.
class PWSwipeAction {
  /// Creates a swipe action.
  const PWSwipeAction({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
  });

  /// Label; also the screen-reader action name.
  final String label;

  /// Icon.
  final IconData icon;

  /// Called when tapped (the row closes first).
  final VoidCallback onPressed;

  /// Background. Defaults to `primary`.
  final Color? backgroundColor;

  /// Icon and text colour. Defaults to `onPrimary`.
  final Color? foregroundColor;
}

/// A list row that reveals actions when swiped sideways, such as Archive
/// or Delete. Screen-reader users get the same actions from the actions
/// menu. Right-to-left layouts are mirrored.
///
/// ```dart
/// PWSwipeActions(
///   endActions: [
///     PWSwipeAction(label: 'Delete', icon: Icons.delete,
///         backgroundColor: Colors.red, onPressed: () => remove(item)),
///   ],
///   child: ListTile(title: Text(item.name)),
/// );
/// ```
class PWSwipeActions extends StatefulWidget {
  /// Creates a swipeable row.
  const PWSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.actionWidth = 80,
    this.backgroundColor,
  });

  /// The row.
  final Widget child;

  /// Actions revealed by swiping toward the end (right in LTR).
  final List<PWSwipeAction> startActions;

  /// Actions revealed by swiping toward the start (left in LTR).
  final List<PWSwipeAction> endActions;

  /// Width of each action.
  final double actionWidth;

  /// Row background, so actions stay hidden. Defaults to `surface`.
  final Color? backgroundColor;

  @override
  State<PWSwipeActions> createState() => _PWSwipeActionsState();
}

class _PWSwipeActionsState extends State<PWSwipeActions>
    with SingleTickerProviderStateMixin {
  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  );

  double get _startExtent => widget.startActions.length * widget.actionWidth;
  double get _endExtent => widget.endActions.length * widget.actionWidth;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  void _animateTo(double target) => _offset.animateTo(
    target,
    duration: PWTokens.motion(context, const Duration(milliseconds: 200)),
    curve: Curves.easeOut,
  );

  /// Closes the row.
  void close() => _animateTo(0);

  void _settle(double velocity) {
    final v = _offset.value;
    if (velocity < -300 && _endExtent > 0 && v <= 0) {
      return _animateTo(-_endExtent);
    }
    if (velocity > 300 && _startExtent > 0 && v >= 0) {
      return _animateTo(_startExtent);
    }
    if (v < -_endExtent / 2) return _animateTo(-_endExtent);
    if (v > _startExtent / 2) return _animateTo(_startExtent);
    _animateTo(0);
  }

  Widget _button(PWSwipeAction a, ColorScheme scheme) {
    final fg = a.foregroundColor ?? scheme.onPrimary;
    return SizedBox(
      width: widget.actionWidth,
      child: Material(
        color: a.backgroundColor ?? scheme.primary,
        child: InkWell(
          onTap: () {
            close();
            a.onPressed();
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(a.icon, color: fg),
              const SizedBox(height: 4),
              Text(
                a.label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return Semantics(
      customSemanticsActions: {
        for (final a in [...widget.startActions, ...widget.endActions])
          CustomSemanticsAction(label: a.label): a.onPressed,
      },
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: Row(
                children: [
                  for (final a in widget.startActions) _button(a, scheme),
                  const Spacer(),
                  for (final a in widget.endActions) _button(a, scheme),
                ],
              ),
            ),
            GestureDetector(
              onHorizontalDragUpdate: (d) =>
                  _offset.value = (_offset.value + d.primaryDelta! * dir).clamp(
                    -_endExtent,
                    _startExtent,
                  ),
              onHorizontalDragEnd: (d) =>
                  _settle(d.velocity.pixelsPerSecond.dx * dir),
              child: AnimatedBuilder(
                animation: _offset,
                child: ColoredBox(
                  color: widget.backgroundColor ?? scheme.surface,
                  child: widget.child,
                ),
                builder: (context, child) => Transform.translate(
                  offset: Offset(_offset.value * dir, 0),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loads one page of items.
typedef PWPageFetcher<T> = Future<List<T>> Function(int page);

/// A list that loads more pages as the user scrolls, with loading, error,
/// empty and pull-to-refresh handled.
///
/// The list ends when a page has fewer than [pageSize] items (or is
/// empty when [pageSize] is null). Use a `GlobalKey<PWPaginatedListState<T>>`
/// to call `refresh()` from outside.
///
/// ```dart
/// PWPaginatedList<Order>(
///   pageSize: 20,
///   fetchPage: (page) => api.orders(page: page, limit: 20),
///   itemBuilder: (context, order, i) => OrderTile(order),
/// );
/// ```
class PWPaginatedList<T> extends StatefulWidget {
  /// Creates a paginated list.
  const PWPaginatedList({
    super.key,
    required this.fetchPage,
    required this.itemBuilder,
    this.pageSize,
    this.firstPage = 0,
    this.separatorBuilder,
    this.emptyBuilder,
    this.errorBuilder,
    this.loadingBuilder,
    this.padding,
    this.controller,
    this.loadMoreOffset = 3,
    this.refreshable = true,
    this.retryLabel = 'Couldn\'t load more. Retry',
  });

  /// Loads a page.
  final PWPageFetcher<T> fetchPage;

  /// Builds one item.
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Items per page; a shorter page ends the list.
  final int? pageSize;

  /// Number of the first page.
  final int firstPage;

  /// Builds the divider after item `index`.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Shown when the first page is empty.
  final WidgetBuilder? emptyBuilder;

  /// Shown when the first page fails.
  final Widget Function(BuildContext context, Object error, VoidCallback retry)?
  errorBuilder;

  /// Shown while the first page loads.
  final WidgetBuilder? loadingBuilder;

  /// List padding.
  final EdgeInsetsGeometry? padding;

  /// Scroll controller.
  final ScrollController? controller;

  /// Start loading when this many items remain below the last built one.
  final int loadMoreOffset;

  /// Adds pull-to-refresh.
  final bool refreshable;

  /// Footer text when a later page fails.
  final String retryLabel;

  @override
  PWPaginatedListState<T> createState() => PWPaginatedListState<T>();
}

/// State of a [PWPaginatedList]; exposes [refresh] and [items].
class PWPaginatedListState<T> extends State<PWPaginatedList<T>> {
  final List<T> _items = [];
  late int _nextPage = widget.firstPage;
  bool _loading = true;
  bool _hasMore = true;
  bool _scheduled = false;
  Object? _error;
  int _generation = 0;

  /// Items loaded so far.
  List<T> get items => List.unmodifiable(_items);

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final generation = _generation;
    try {
      final page = await widget.fetchPage(_nextPage);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items.addAll(page);
        _nextPage++;
        _hasMore = widget.pageSize == null
            ? page.isNotEmpty
            : page.length >= widget.pageSize!;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  void _loadMore() {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    _fetch();
  }

  void _scheduleLoad() {
    if (_scheduled || _loading || !_hasMore || _error != null) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (mounted) _loadMore();
    });
  }

  /// Reloads from the first page.
  Future<void> refresh() {
    _generation++;
    setState(() {
      _items.clear();
      _nextPage = widget.firstPage;
      _hasMore = true;
      _error = null;
      _loading = true;
    });
    return _fetch();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      if (_error != null) {
        return widget.errorBuilder?.call(context, _error!, _loadMore) ??
            PWErrorState(onRetry: _loadMore);
      }
      if (_loading || _hasMore) {
        return widget.loadingBuilder?.call(context) ?? const PWLoader();
      }
      return widget.emptyBuilder?.call(context) ??
          const PWEmptyState(title: 'Nothing here yet');
    }
    final footer = _loading || _error != null || _hasMore;
    Widget list = ListView.separated(
      controller: widget.controller,
      padding: widget.padding,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: _items.length + (footer ? 1 : 0),
      separatorBuilder: (context, i) => i < _items.length - 1
          ? widget.separatorBuilder?.call(context, i) ?? const SizedBox.shrink()
          : const SizedBox.shrink(),
      itemBuilder: (context, i) {
        if (i >= _items.length - widget.loadMoreOffset) _scheduleLoad();
        if (i < _items.length) {
          return widget.itemBuilder(context, _items[i], i);
        }
        if (_error != null) {
          return Center(
            child: TextButton.icon(
              onPressed: _loadMore,
              icon: const Icon(Icons.refresh),
              label: Text(widget.retryLabel),
            ),
          );
        }
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
    if (widget.refreshable) {
      list = RefreshIndicator(onRefresh: refresh, child: list);
    }
    return list;
  }
}

/// Closes the keyboard when the user taps outside a text field. Wrap a
/// page body (or `MaterialApp.builder`) with it.
///
/// ```dart
/// Scaffold(body: PWKeyboardDismisser(child: form));
/// ```
class PWKeyboardDismisser extends StatelessWidget {
  /// Creates a keyboard dismisser.
  const PWKeyboardDismisser({super.key, required this.child});

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    excludeFromSemantics: true,
    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
    child: child,
  );
}
