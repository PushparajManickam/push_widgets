// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:push_widgets/push_widgets.dart';

/// Wraps [child] in a themed app with a Scaffold, ScaffoldMessenger and
/// Navigator, so dialogs and snack bars work.
Widget pwApp(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? PWTheme.light,
  home: Scaffold(body: child),
);
