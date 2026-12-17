import 'package:flutter/material.dart';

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
  });

  @override
  Size get preferredSize => Size.fromHeight(
    (toolbarHeight ?? kToolbarHeight) + (bottom?.preferredSize.height ?? 0),
  );

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: actions,
      centerTitle: centerTitle,
      leading: leading,
      bottom: bottom,
      backgroundColor: backgroundColor,
      elevation: elevation,
      toolbarHeight: toolbarHeight,
    );
  }
}
