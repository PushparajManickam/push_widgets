// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// PWAppBar: A simple AppBar wrapper with common options.
///
/// Prefer using this to keep a consistent prefix and styling.
class PWAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Text shown in the app bar.
  final String title;

  /// Widgets shown after the title.
  final List<Widget>? actions;

  /// Whether to centre the title. Null follows [AppBarTheme.centerTitle],
  /// then the platform default.
  final bool? centerTitle;

  /// Widget shown before the title.
  final Widget? leading;

  /// Widget shown below the toolbar, usually a [TabBar].
  final PreferredSizeWidget? bottom;

  /// Background colour. Null follows the theme.
  final Color? backgroundColor;

  /// Elevation. Null follows the theme.
  final double? elevation;

  /// Toolbar height. Null uses [kToolbarHeight].
  ///
  /// Set this when your theme sets [AppBarTheme.toolbarHeight]: the
  /// [Scaffold] sizes the app bar from [preferredSize], which can't read
  /// the theme.
  final double? toolbarHeight;

  /// Custom title widget; set by [PWAppBar.custom].
  final Widget? titleWidget;

  /// Colour of the title and icons. Null follows the theme.
  final Color? foregroundColor;

  /// Elevation when content scrolls under the bar. Null follows the theme.
  final double? scrolledUnderElevation;

  /// Whether to add a back button automatically when [leading] is null.
  final bool automaticallyImplyLeading;

  /// Space around the title. Null follows the theme.
  final double? titleSpacing;

  /// Widget behind the toolbar, such as a gradient.
  final Widget? flexibleSpace;

  /// Status bar style. Null follows the theme.
  final SystemUiOverlayStyle? systemOverlayStyle;

  /// Creates an app bar with a text [title].
  const PWAppBar({
    super.key,
    required this.title,
    this.actions,
    this.centerTitle,
    this.leading,
    this.bottom,
    this.backgroundColor,
    this.elevation,
    this.toolbarHeight,
    this.foregroundColor,
    this.scrolledUnderElevation,
    this.automaticallyImplyLeading = true,
    this.titleSpacing,
    this.flexibleSpace,
    this.systemOverlayStyle,
  }) : titleWidget = null;

  /// Creates an app bar with any widget as its title, such as a logo or a
  /// search field.
  ///
  /// ```dart
  /// PWAppBar.custom(title: Image.asset('assets/logo.png', height: 28));
  /// ```
  const PWAppBar.custom({
    super.key,
    required Widget title,
    this.actions,
    this.centerTitle,
    this.leading,
    this.bottom,
    this.backgroundColor,
    this.elevation,
    this.toolbarHeight,
    this.foregroundColor,
    this.scrolledUnderElevation,
    this.automaticallyImplyLeading = true,
    this.titleSpacing,
    this.flexibleSpace,
    this.systemOverlayStyle,
  }) : title = '',
       titleWidget = title;

  @override
  Size get preferredSize => Size.fromHeight(
    (toolbarHeight ?? kToolbarHeight) + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: titleWidget ?? Text(title),
      actions: actions,
      centerTitle: centerTitle,
      leading: leading,
      bottom: bottom,
      backgroundColor: backgroundColor,
      elevation: elevation,
      toolbarHeight: toolbarHeight,
      foregroundColor: foregroundColor,
      scrolledUnderElevation: scrolledUnderElevation,
      automaticallyImplyLeading: automaticallyImplyLeading,
      titleSpacing: titleSpacing,
      flexibleSpace: flexibleSpace,
      systemOverlayStyle: systemOverlayStyle,
    );
  }
}
