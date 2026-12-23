import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../display/pw_display.dart';
import '../foundation/pw_money_format.dart';
import '../foundation/pw_tokens.dart';
import '../input/pw_button.dart';
import '../inputs/pw_inputs.dart';
import '../navigation/pw_navigation.dart';

/// A price with an optional struck-through original price and discount.
/// Amounts are whole minor units (paise, cents).
///
/// ```dart
/// const PWPriceText(amount: 79900, compareAtAmount: 99900); // ₹799.00 ₹999.00 -20%
/// ```
class PWPriceText extends StatelessWidget {
  /// Creates a price.
  const PWPriceText({
    super.key,
    required this.amount,
    this.compareAtAmount,
    this.format,
    this.showDiscount = true,
    this.style,
  });

  /// Price in minor units.
  final int amount;

  /// Original price in minor units; shown struck through when higher.
  final int? compareAtAmount;

  /// Money format; defaults to the theme's.
  final PWMoneyFormat? format;

  /// Shows the discount percentage.
  final bool showDiscount;

  /// Style of the price.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = format ?? PWTokens.of(context).moneyFormat;
    final price = f.format(amount);
    final compare = compareAtAmount;
    final discounted = compare != null && compare > amount;
    final percent = discounted
        ? ((compare - amount) * 100 / compare).round()
        : 0;
    return Semantics(
      label: discounted
          ? '$price, was ${f.format(compare)}, $percent% off'
          : price,
      child: ExcludeSemantics(
        child: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              price,
              style:
                  style ??
                  theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (discounted)
              Text(
                f.format(compare),
                style: theme.textTheme.bodySmall?.copyWith(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            if (discounted && showDiscount)
              Text(
                '-$percent%',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: PWTokens.of(context).success,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A product tile for grids and carousels: image, badge, wishlist button,
/// title, price, rating and add-to-cart.
///
/// ```dart
/// PWProductCard(
///   imageUrl: p.image,
///   title: p.name,
///   price: p.pricePaise,
///   compareAtPrice: p.mrpPaise,
///   rating: p.rating,
///   isFavorite: wished,
///   onFavoriteToggle: () => toggleWish(p),
///   onAddToCart: () => cart.add(p),
///   onTap: () => openProduct(p),
/// );
/// ```
class PWProductCard extends StatelessWidget {
  /// Creates a product card.
  const PWProductCard({
    super.key,
    required this.title,
    required this.price,
    this.compareAtPrice,
    this.imageUrl,
    this.image,
    this.subtitle,
    this.rating,
    this.ratingCount,
    this.badge,
    this.badgeStatus = PWStatus.error,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.onTap,
    this.onAddToCart,
    this.addToCartLabel = 'Add to cart',
    this.format,
    this.imageAspectRatio = 1,
  });

  /// Product name.
  final String title;

  /// Price in minor units.
  final int price;

  /// Original price in minor units.
  final int? compareAtPrice;

  /// Image URL.
  final String? imageUrl;

  /// Custom image widget; wins over [imageUrl].
  final Widget? image;

  /// Secondary line, such as the brand.
  final String? subtitle;

  /// Rating out of 5.
  final double? rating;

  /// Number of ratings.
  final int? ratingCount;

  /// Badge text, such as "Sale" or "New".
  final String? badge;

  /// Badge colours.
  final PWStatus badgeStatus;

  /// Whether the product is in the wishlist.
  final bool isFavorite;

  /// Shows the wishlist button when set.
  final VoidCallback? onFavoriteToggle;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  /// Shows the add-to-cart button when set.
  final VoidCallback? onAddToCart;

  /// Add-to-cart button text.
  final String addToCartLabel;

  /// Money format; defaults to the theme's.
  final PWMoneyFormat? format;

  /// Image width / height.
  final double imageAspectRatio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PWCard(
      variant: PWCardVariant.outlined,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          AspectRatio(
            aspectRatio: imageAspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                image ??
                    (imageUrl != null
                        ? PWNetworkImage(url: imageUrl!, semanticLabel: title)
                        : ColoredBox(
                            color: scheme.surfaceContainerHighest,
                            child: Icon(
                              Icons.image_outlined,
                              color: scheme.onSurfaceVariant,
                            ),
                          )),
                if (badge != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: PWStatusChip(
                      label: badge!,
                      status: badgeStatus,
                      dense: true,
                    ),
                  ),
                if (onFavoriteToggle != null)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: IconButton.filledTonal(
                      isSelected: isFavorite,
                      icon: const Icon(Icons.favorite_border),
                      selectedIcon: Icon(Icons.favorite, color: scheme.error),
                      tooltip: isFavorite
                          ? 'Remove from wishlist'
                          : 'Add to wishlist',
                      onPressed: onFavoriteToggle,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                const SizedBox(height: 4),
                PWPriceText(
                  amount: price,
                  compareAtAmount: compareAtPrice,
                  format: format,
                ),
                if (rating != null)
                  Row(
                    children: [
                      PWRatingBar(rating: rating!, size: 14, allowHalf: true),
                      if (ratingCount != null)
                        Text(
                          ' ($ratingCount)',
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                if (onAddToCart != null) ...[
                  const SizedBox(height: 8),
                  PWButton(
                    variant: PWButtonVariant.tonal,
                    expanded: true,
                    icon: const Icon(Icons.add_shopping_cart, size: 18),
                    onPressed: onAddToCart,
                    child: Text(addToCartLabel),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One row of a [PWPriceSummary].
class PWSummaryLine {
  /// Creates a summary line.
  const PWSummaryLine({
    required this.label,
    required this.amount,
    this.isDiscount = false,
  });

  /// Label, such as "Delivery".
  final String label;

  /// Amount in minor units (positive, also for discounts).
  final int amount;

  /// Subtracts the amount and shows it in the success colour.
  final bool isDiscount;
}

/// Order or cart totals: subtotal, discounts, fees and a bold total.
///
/// ```dart
/// PWPriceSummary(lines: const [
///   PWSummaryLine(label: 'Subtotal', amount: 199800),
///   PWSummaryLine(label: 'Coupon', amount: 20000, isDiscount: true),
///   PWSummaryLine(label: 'Delivery', amount: 4900),
/// ]); // Total computed: 184700
/// ```
class PWPriceSummary extends StatelessWidget {
  /// Creates a price summary.
  const PWPriceSummary({
    super.key,
    required this.lines,
    this.total,
    this.totalLabel = 'Total',
    this.format,
  });

  /// Rows above the total.
  final List<PWSummaryLine> lines;

  /// Total in minor units; computed from [lines] when null.
  final int? total;

  /// Total label.
  final String totalLabel;

  /// Money format; defaults to the theme's.
  final PWMoneyFormat? format;

  /// The total: [total], or the lines with discounts subtracted.
  int get computedTotal =>
      total ??
      lines.fold(0, (sum, l) => l.isDiscount ? sum - l.amount : sum + l.amount);

  @override
  Widget build(BuildContext context) {
    final f = format ?? PWTokens.of(context).moneyFormat;
    final success = PWTokens.of(context).success;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final l in lines)
          PWKeyValueRow(
            label: l.label,
            valueWidget: Text(
              l.isDiscount ? '-${f.format(l.amount)}' : f.format(l.amount),
              textAlign: TextAlign.end,
              style: l.isDiscount ? TextStyle(color: success) : null,
            ),
          ),
        const Divider(),
        PWKeyValueRow(
          label: totalLabel,
          value: f.format(computedTotal),
          emphasize: true,
        ),
      ],
    );
  }
}

/// A swipeable banner carousel with page dots and optional auto-play.
/// Auto-play pauses while the user drags and is off when the platform
/// reduces motion.
///
/// ```dart
/// PWBannerCarousel(
///   height: 160,
///   borderRadius: BorderRadius.circular(16),
///   items: [for (final b in banners) PWNetworkImage(url: b.image)],
/// );
/// ```
class PWBannerCarousel extends StatefulWidget {
  /// Creates a banner carousel.
  const PWBannerCarousel({
    super.key,
    required this.items,
    this.height = 180,
    this.autoPlay = true,
    this.interval = const Duration(seconds: 4),
    this.viewportFraction = 1,
    this.showIndicator = true,
    this.onPageChanged,
    this.borderRadius,
  });

  /// Slides.
  final List<Widget> items;

  /// Slide height.
  final double height;

  /// Moves to the next slide every [interval].
  final bool autoPlay;

  /// Time per slide.
  final Duration interval;

  /// Fraction of the width each slide takes; below 1 peeks the neighbours.
  final double viewportFraction;

  /// Shows page dots.
  final bool showIndicator;

  /// Called with the new page.
  final ValueChanged<int>? onPageChanged;

  /// Rounded slide corners.
  final BorderRadius? borderRadius;

  @override
  State<PWBannerCarousel> createState() => _PWBannerCarouselState();
}

class _PWBannerCarouselState extends State<PWBannerCarousel> {
  late final PageController _controller = PageController(
    viewportFraction: widget.viewportFraction,
  );
  Timer? _timer;
  int _index = 0;
  bool _dragging = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  void _restart() {
    _timer?.cancel();
    if (!widget.autoPlay ||
        widget.items.length < 2 ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      return;
    }
    _timer = Timer.periodic(widget.interval, (_) {
      if (!_controller.hasClients || _dragging) return;
      _controller.animateToPage(
        (_index + 1) % widget.items.length,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: widget.height,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n is ScrollStartNotification && n.dragDetails != null) {
              _dragging = true;
            } else if (n is ScrollEndNotification) {
              _dragging = false;
            }
            return false;
          },
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.items.length,
            onPageChanged: (i) {
              setState(() => _index = i);
              widget.onPageChanged?.call(i);
            },
            itemBuilder: (context, i) => Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.viewportFraction < 1 ? 6 : 0,
              ),
              child: widget.borderRadius == null
                  ? widget.items[i]
                  : ClipRRect(
                      borderRadius: widget.borderRadius!,
                      child: widget.items[i],
                    ),
            ),
          ),
        ),
      ),
      if (widget.showIndicator && widget.items.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: PWPageIndicator(
            count: widget.items.length,
            currentIndex: _index,
            onDotTapped: (i) => _controller.animateToPage(
              i,
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
            ),
          ),
        ),
    ],
  );
}
