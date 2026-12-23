import 'dart:ui' show lerpDouble;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'pw_money_format.dart';

/// Semantic status used by snack bars, messages, chips and more.
enum PWStatus {
  /// No particular meaning.
  neutral,

  /// Informational.
  info,

  /// Positive outcome.
  success,

  /// Needs attention.
  warning,

  /// Failure or destructive.
  error,
}

/// Design tokens shared by every `PW` widget: spacing, radii, motion,
/// status colours and the default money format.
///
/// Added to the theme by `PWTheme.build`; read with [PWTokens.of].
///
/// ```dart
/// MaterialApp(
///   theme: PWTheme.build(
///     tokens: PWTokens.light.copyWith(
///       moneyFormat: const PWMoneyFormat(symbol: '₹', indianGrouping: true),
///     ),
///   ),
/// );
/// final gap = PWTokens.of(context).spaceM;
/// ```
@immutable
class PWTokens extends ThemeExtension<PWTokens> {
  /// Creates tokens. Defaults suit a light theme.
  const PWTokens({
    this.spaceXs = 4,
    this.spaceS = 8,
    this.spaceM = 16,
    this.spaceL = 24,
    this.spaceXl = 32,
    this.radiusS = 8,
    this.radiusM = 12,
    this.radiusL = 20,
    this.durationFast = const Duration(milliseconds: 150),
    this.durationMedium = const Duration(milliseconds: 250),
    this.durationSlow = const Duration(milliseconds: 400),
    this.success = const Color(0xFF2E7D32),
    this.successContainer = const Color(0xFFC8E6C9),
    this.onSuccessContainer = const Color(0xFF0B3D0E),
    this.warning = const Color(0xFFB26A00),
    this.warningContainer = const Color(0xFFFFE0B2),
    this.onWarningContainer = const Color(0xFF3E2500),
    this.info = const Color(0xFF0B63C5),
    this.infoContainer = const Color(0xFFD3E4FF),
    this.onInfoContainer = const Color(0xFF001C3A),
    this.moneyFormat = const PWMoneyFormat(),
  });

  /// Default tokens for light themes.
  static const PWTokens light = PWTokens();

  /// Default tokens for dark themes.
  static const PWTokens dark = PWTokens(
    success: Color(0xFF81C784),
    successContainer: Color(0xFF1B5E20),
    onSuccessContainer: Color(0xFFC8E6C9),
    warning: Color(0xFFFFB74D),
    warningContainer: Color(0xFF5D3A00),
    onWarningContainer: Color(0xFFFFE0B2),
    info: Color(0xFF90CAF9),
    infoContainer: Color(0xFF0D3C70),
    onInfoContainer: Color(0xFFD3E4FF),
  );

  /// The tokens in the current theme, or [light] / [dark] when the theme
  /// has none.
  static PWTokens of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<PWTokens>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  /// [duration], or zero when the platform asks to reduce motion.
  static Duration motion(BuildContext context, Duration duration) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? Duration.zero
      : duration;

  /// The default icon for [status].
  static IconData statusIcon(PWStatus status) => switch (status) {
    PWStatus.neutral || PWStatus.info => Icons.info_outline,
    PWStatus.success => Icons.check_circle_outline,
    PWStatus.warning => Icons.warning_amber_rounded,
    PWStatus.error => Icons.error_outline,
  };

  /// Spacing scale, in logical pixels.
  final double spaceXs, spaceS, spaceM, spaceL, spaceXl;

  /// Corner radii, in logical pixels.
  final double radiusS, radiusM, radiusL;

  /// Animation durations.
  final Duration durationFast, durationMedium, durationSlow;

  /// Strong success colour, for text and icons on the surface.
  final Color success;

  /// Success container and its foreground.
  final Color successContainer, onSuccessContainer;

  /// Strong warning colour.
  final Color warning;

  /// Warning container and its foreground.
  final Color warningContainer, onWarningContainer;

  /// Strong info colour.
  final Color info;

  /// Info container and its foreground.
  final Color infoContainer, onInfoContainer;

  /// Default money format for amount and price widgets.
  final PWMoneyFormat moneyFormat;

  /// Background and foreground colours for [status].
  (Color background, Color foreground) statusColors(
    PWStatus status,
    ColorScheme scheme,
  ) => switch (status) {
    PWStatus.neutral => (
      scheme.surfaceContainerHighest,
      scheme.onSurfaceVariant,
    ),
    PWStatus.info => (infoContainer, onInfoContainer),
    PWStatus.success => (successContainer, onSuccessContainer),
    PWStatus.warning => (warningContainer, onWarningContainer),
    PWStatus.error => (scheme.errorContainer, scheme.onErrorContainer),
  };

  @override
  PWTokens copyWith({
    double? spaceXs,
    double? spaceS,
    double? spaceM,
    double? spaceL,
    double? spaceXl,
    double? radiusS,
    double? radiusM,
    double? radiusL,
    Duration? durationFast,
    Duration? durationMedium,
    Duration? durationSlow,
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
    PWMoneyFormat? moneyFormat,
  }) => PWTokens(
    spaceXs: spaceXs ?? this.spaceXs,
    spaceS: spaceS ?? this.spaceS,
    spaceM: spaceM ?? this.spaceM,
    spaceL: spaceL ?? this.spaceL,
    spaceXl: spaceXl ?? this.spaceXl,
    radiusS: radiusS ?? this.radiusS,
    radiusM: radiusM ?? this.radiusM,
    radiusL: radiusL ?? this.radiusL,
    durationFast: durationFast ?? this.durationFast,
    durationMedium: durationMedium ?? this.durationMedium,
    durationSlow: durationSlow ?? this.durationSlow,
    success: success ?? this.success,
    successContainer: successContainer ?? this.successContainer,
    onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
    warning: warning ?? this.warning,
    warningContainer: warningContainer ?? this.warningContainer,
    onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    info: info ?? this.info,
    infoContainer: infoContainer ?? this.infoContainer,
    onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    moneyFormat: moneyFormat ?? this.moneyFormat,
  );

  @override
  PWTokens lerp(PWTokens? other, double t) {
    if (other == null) return this;
    double d(double a, double b) => lerpDouble(a, b, t)!;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    final near = t < 0.5 ? this : other;
    return PWTokens(
      spaceXs: d(spaceXs, other.spaceXs),
      spaceS: d(spaceS, other.spaceS),
      spaceM: d(spaceM, other.spaceM),
      spaceL: d(spaceL, other.spaceL),
      spaceXl: d(spaceXl, other.spaceXl),
      radiusS: d(radiusS, other.radiusS),
      radiusM: d(radiusM, other.radiusM),
      radiusL: d(radiusL, other.radiusL),
      durationFast: near.durationFast,
      durationMedium: near.durationMedium,
      durationSlow: near.durationSlow,
      success: c(success, other.success),
      successContainer: c(successContainer, other.successContainer),
      onSuccessContainer: c(onSuccessContainer, other.onSuccessContainer),
      warning: c(warning, other.warning),
      warningContainer: c(warningContainer, other.warningContainer),
      onWarningContainer: c(onWarningContainer, other.onWarningContainer),
      info: c(info, other.info),
      infoContainer: c(infoContainer, other.infoContainer),
      onInfoContainer: c(onInfoContainer, other.onInfoContainer),
      moneyFormat: near.moneyFormat,
    );
  }
}
