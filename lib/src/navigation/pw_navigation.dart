// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../foundation/pw_tokens.dart';

/// One destination of a [PWAdaptiveScaffold].
class PWDestination {
  /// Creates a destination.
  const PWDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  /// Icon.
  final Widget icon;

  /// Icon when selected.
  final Widget? selectedIcon;

  /// Label.
  final String label;
}

/// A scaffold whose navigation adapts to the window: a bottom
/// [NavigationBar] on phones, a [NavigationRail] on tablets, and an
/// extended rail on wide screens.
///
/// ```dart
/// PWAdaptiveScaffold(
///   selectedIndex: tab,
///   onDestinationSelected: (i) => setState(() => tab = i),
///   destinations: const [
///     PWDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
///     PWDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
///   ],
///   body: pages[tab],
/// );
/// ```
class PWAdaptiveScaffold extends StatelessWidget {
  /// Creates an adaptive scaffold.
  const PWAdaptiveScaffold({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.railBreakpoint = 600,
    this.extendedRailBreakpoint = 1200,
    this.railLeading,
  }) : assert(destinations.length >= 2);

  /// Two or more destinations.
  final List<PWDestination> destinations;

  /// Selected destination.
  final int selectedIndex;

  /// Called with the tapped destination.
  final ValueChanged<int> onDestinationSelected;

  /// Page content.
  final Widget body;

  /// Optional app bar.
  final PreferredSizeWidget? appBar;

  /// Optional floating action button.
  final Widget? floatingActionButton;

  /// Window width from which a rail replaces the bottom bar.
  final double railBreakpoint;

  /// Window width from which the rail shows labels beside icons.
  final double extendedRailBreakpoint;

  /// Widget above the rail destinations, such as a logo.
  final Widget? railLeading;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < railBreakpoint) {
      return Scaffold(
        appBar: appBar,
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: d.icon,
                selectedIcon: d.selectedIcon,
                label: d.label,
              ),
          ],
        ),
      );
    }
    final extended = width >= extendedRailBreakpoint;
    return Scaffold(
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      body: Row(
        children: [
          SafeArea(
            right: false,
            child: NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              extended: extended,
              labelType: extended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: railLeading,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: d.icon,
                    selectedIcon: d.selectedIcon,
                    label: Text(d.label),
                  ),
              ],
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Numbered steps in a row, such as Cart, Address, Payment.
///
/// ```dart
/// PWStepIndicator(steps: const ['Cart', 'Address', 'Payment'], currentStep: 1);
/// ```
class PWStepIndicator extends StatelessWidget {
  /// Creates a step indicator.
  const PWStepIndicator({
    super.key,
    required this.steps,
    required this.currentStep,
    this.onStepTapped,
  });

  /// Step labels.
  final List<String> steps;

  /// Index of the current step.
  final int currentStep;

  /// Called when a finished or current step is tapped.
  final ValueChanged<int>? onStepTapped;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget line(bool active) => Expanded(
      child: Container(
        height: 2,
        color: active ? scheme.primary : scheme.outlineVariant,
      ),
    );
    return Semantics(
      label:
          'Step ${currentStep + 1} of ${steps.length}: ${steps[currentStep]}',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < steps.length; i++)
              Expanded(
                child: GestureDetector(
                  onTap: onStepTapped != null && i <= currentStep
                      ? () => onStepTapped!(i)
                      : null,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          i == 0 ? const Spacer() : line(i <= currentStep),
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i <= currentStep ? scheme.primary : null,
                              border: i <= currentStep
                                  ? null
                                  : Border.all(
                                      color: scheme.outlineVariant,
                                      width: 2,
                                    ),
                            ),
                            child: i < currentStep
                                ? Icon(
                                    Icons.check,
                                    size: 16,
                                    color: scheme.onPrimary,
                                  )
                                : Text(
                                    '${i + 1}',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: i == currentStep
                                              ? scheme.onPrimary
                                              : scheme.onSurfaceVariant,
                                        ),
                                  ),
                          ),
                          i == steps.length - 1
                              ? const Spacer()
                              : line(i < currentStep),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        steps[i],
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: i <= currentStep
                              ? null
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A grid whose column count follows the available width: as many columns
/// of at least [minItemWidth] as fit. It doesn't scroll; put it in a
/// scroll view for long content.
///
/// ```dart
/// PWResponsiveGrid(minItemWidth: 160,
///     children: [for (final p in products) ProductTile(p)]);
/// ```
class PWResponsiveGrid extends StatelessWidget {
  /// Creates a responsive grid.
  const PWResponsiveGrid({
    super.key,
    required this.children,
    this.minItemWidth = 160,
    this.spacing = 12,
    this.runSpacing,
    this.maxColumns,
  });

  /// Grid items.
  final List<Widget> children;

  /// Minimum item width.
  final double minItemWidth;

  /// Horizontal space between items.
  final double spacing;

  /// Vertical space between rows. Defaults to [spacing].
  final double? runSpacing;

  /// Upper limit on columns.
  final int? maxColumns;

  /// Columns that fit in [width].
  int columnsFor(double width) {
    final fit = ((width + spacing) / (minItemWidth + spacing)).floor();
    return fit.clamp(1, maxColumns ?? 1 << 20);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      assert(
        constraints.hasBoundedWidth,
        'PWResponsiveGrid needs a bounded width',
      );
      final columns = columnsFor(constraints.maxWidth);
      final itemWidth =
          ((constraints.maxWidth - spacing * (columns - 1)) / columns)
              .floorToDouble();
      return Wrap(
        spacing: spacing,
        runSpacing: runSpacing ?? spacing,
        children: [
          for (final c in children) SizedBox(width: itemWidth, child: c),
        ],
      );
    },
  );
}

/// Page dots for a [PageView] or carousel; the current dot is elongated.
///
/// ```dart
/// PWPageIndicator(count: banners.length, currentIndex: page);
/// ```
class PWPageIndicator extends StatelessWidget {
  /// Creates a page indicator.
  const PWPageIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.onDotTapped,
    this.dotSize = 8,
    this.activeDotWidth = 22,
    this.spacing = 6,
    this.color,
    this.activeColor,
  });

  /// Number of pages.
  final int count;

  /// Current page.
  final int currentIndex;

  /// Called with the tapped dot's index.
  final ValueChanged<int>? onDotTapped;

  /// Dot height and inactive width.
  final double dotSize;

  /// Width of the current dot.
  final double activeDotWidth;

  /// Space between dots.
  final double spacing;

  /// Inactive dot colour.
  final Color? color;

  /// Current dot colour.
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Page ${currentIndex + 1} of $count',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              GestureDetector(
                onTap: onDotTapped == null ? null : () => onDotTapped!(i),
                child: AnimatedContainer(
                  duration: PWTokens.motion(
                    context,
                    const Duration(milliseconds: 250),
                  ),
                  margin: EdgeInsets.symmetric(horizontal: spacing / 2),
                  width: i == currentIndex ? activeDotWidth : dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: i == currentIndex
                        ? activeColor ?? scheme.primary
                        : color ?? scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(dotSize),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
