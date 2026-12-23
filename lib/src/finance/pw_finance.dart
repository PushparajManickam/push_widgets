// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../buttons/pw_action_buttons.dart';
import '../display/pw_display.dart';
import '../foundation/pw_money_format.dart';
import '../foundation/pw_tokens.dart';
import '../utils/pw_helpers.dart';

/// Direction of money for [PWAmountText] and [PWTransactionTile].
enum PWAmountType {
  /// No sign or colour.
  neutral,

  /// Money in: `+` and the success colour.
  credit,

  /// Money out: `-`.
  debit,
}

/// A formatted amount of money held as whole minor units (paise, cents),
/// with credit/debit sign and colour, and an optional mask.
///
/// ```dart
/// PWAmountText(amount: 250000, type: PWAmountType.credit); // +₹2,500.00 in green
/// PWAmountText(amount: balance, masked: hidden);
/// ```
class PWAmountText extends StatelessWidget {
  /// Creates an amount.
  const PWAmountText({
    super.key,
    required this.amount,
    this.type = PWAmountType.neutral,
    this.format,
    this.masked = false,
    this.maskText = '••••••',
    this.style,
    this.colored = true,
    this.showSign = true,
    this.creditColor,
    this.debitColor,
  });

  /// Amount in minor units. For credit and debit the sign comes from
  /// [type]; the amount's own sign is ignored.
  final int amount;

  /// Credit, debit or neutral.
  final PWAmountType type;

  /// Money format; defaults to the theme's.
  final PWMoneyFormat? format;

  /// Hides the amount.
  final bool masked;

  /// Text shown when masked.
  final String maskText;

  /// Text style.
  final TextStyle? style;

  /// Colours credits (and debits when [debitColor] is set).
  final bool colored;

  /// Prefixes credits with `+` and debits with `-`.
  final bool showSign;

  /// Credit colour. Defaults to the success token.
  final Color? creditColor;

  /// Debit colour. Defaults to the normal text colour.
  final Color? debitColor;

  @override
  Widget build(BuildContext context) {
    final f = format ?? PWTokens.of(context).moneyFormat;
    final value = switch (type) {
      PWAmountType.neutral => f.format(amount),
      PWAmountType.credit => '${showSign ? '+' : ''}${f.format(amount.abs())}',
      PWAmountType.debit => '${showSign ? '-' : ''}${f.format(amount.abs())}',
    };
    final color = !colored
        ? null
        : switch (type) {
            PWAmountType.credit => creditColor ?? PWTokens.of(context).success,
            PWAmountType.debit => debitColor,
            PWAmountType.neutral => null,
          };
    final spoken = switch (type) {
      PWAmountType.neutral => f.format(amount),
      PWAmountType.credit => 'credit ${f.format(amount.abs())}',
      PWAmountType.debit => 'debit ${f.format(amount.abs())}',
    };
    return Semantics(
      label: masked ? 'Amount hidden' : spoken,
      child: ExcludeSemantics(
        child: Text(
          masked ? maskText : value,
          style: (style ?? const TextStyle()).copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

/// A balance card with a show/hide toggle and quick actions.
///
/// ```dart
/// PWBalanceCard(
///   amount: 1234500,
///   actions: [
///     PWBalanceAction(icon: Icons.send, label: 'Send', onPressed: send),
///     PWBalanceAction(icon: Icons.qr_code_scanner, label: 'Scan', onPressed: scan),
///   ],
/// );
/// ```
class PWBalanceCard extends StatefulWidget {
  /// Creates a balance card.
  const PWBalanceCard({
    super.key,
    required this.amount,
    this.label = 'Available balance',
    this.format,
    this.initiallyHidden = false,
    this.actions = const [],
    this.footer,
    this.gradient,
    this.onVisibilityChanged,
    this.showLabel = 'Show balance',
    this.hideLabel = 'Hide balance',
  });

  /// Balance in minor units.
  final int amount;

  /// Label above the balance.
  final String label;

  /// Money format; defaults to the theme's.
  final PWMoneyFormat? format;

  /// Starts with the balance hidden.
  final bool initiallyHidden;

  /// Quick actions under the balance, usually [PWBalanceAction]s.
  final List<Widget> actions;

  /// Extra content, such as an account number.
  final Widget? footer;

  /// Background. Defaults to primary → tertiary.
  final Gradient? gradient;

  /// Called with true when the balance becomes hidden.
  final ValueChanged<bool>? onVisibilityChanged;

  /// Toggle label while hidden.
  final String showLabel;

  /// Toggle label while shown.
  final String hideLabel;

  @override
  State<PWBalanceCard> createState() => _PWBalanceCardState();
}

class _PWBalanceCardState extends State<PWBalanceCard> {
  late bool _hidden = widget.initiallyHidden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fg = scheme.onPrimary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient:
            widget.gradient ??
            LinearGradient(
              colors: [scheme.primary, scheme.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
        borderRadius: BorderRadius.circular(PWTokens.of(context).radiusL),
      ),
      child: IconTheme(
        data: IconThemeData(color: fg),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: fg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: fg.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      _hidden ? Icons.visibility_off : Icons.visibility,
                    ),
                    color: fg,
                    tooltip: _hidden ? widget.showLabel : widget.hideLabel,
                    onPressed: () {
                      setState(() => _hidden = !_hidden);
                      widget.onVisibilityChanged?.call(_hidden);
                    },
                  ),
                ],
              ),
              PWAmountText(
                amount: widget.amount,
                format: widget.format,
                masked: _hidden,
                colored: false,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (widget.footer != null) ...[
                const SizedBox(height: 8),
                widget.footer!,
              ],
              if (widget.actions.isNotEmpty) ...[
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: widget.actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A round icon button with a label, for [PWBalanceCard] actions.
class PWBalanceAction extends StatelessWidget {
  /// Creates a balance action.
  const PWBalanceAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  /// Icon.
  final IconData icon;

  /// Label under the icon.
  final String label;

  /// Called on tap.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Follow the card's foreground so it stays readable on any gradient.
    final fg =
        DefaultTextStyle.of(context).style.color ?? theme.colorScheme.onSurface;
    return MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: fg.withValues(alpha: 0.16),
              foregroundColor: fg,
            ),
            icon: Icon(icon),
            onPressed: onPressed,
          ),
          const SizedBox(height: 4),
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: fg)),
        ],
      ),
    );
  }
}

/// A transaction row: icon, title, details, signed amount and status.
///
/// ```dart
/// PWTransactionTile(
///   title: 'Swiggy',
///   subtitle: 'Today, 1:45 PM',
///   amount: 45000,
///   type: PWAmountType.debit,
///   statusLabel: 'Success',
///   status: PWStatus.success,
/// );
/// ```
class PWTransactionTile extends StatelessWidget {
  /// Creates a transaction tile.
  const PWTransactionTile({
    super.key,
    required this.title,
    required this.amount,
    this.type = PWAmountType.debit,
    this.subtitle,
    this.leading,
    this.icon,
    this.statusLabel,
    this.status = PWStatus.neutral,
    this.onTap,
    this.format,
  });

  /// Merchant or person.
  final String title;

  /// Amount in minor units.
  final int amount;

  /// Credit or debit.
  final PWAmountType type;

  /// Details, such as date and time.
  final String? subtitle;

  /// Custom leading widget, such as a [PWAvatar].
  final Widget? leading;

  /// Icon in the default leading circle.
  final IconData? icon;

  /// Status text, such as "Pending".
  final String? statusLabel;

  /// Status colours.
  final PWStatus status;

  /// Called on tap.
  final VoidCallback? onTap;

  /// Money format; defaults to the theme's.
  final PWMoneyFormat? format;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListTile(
      onTap: onTap,
      leading:
          leading ??
          CircleAvatar(
            backgroundColor: scheme.secondaryContainer,
            foregroundColor: scheme.onSecondaryContainer,
            child: Icon(
              icon ??
                  (type == PWAmountType.credit
                      ? Icons.south_west
                      : Icons.north_east),
            ),
          ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          PWAmountText(
            amount: amount,
            type: type,
            format: format,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (statusLabel != null) ...[
            const SizedBox(height: 4),
            PWStatusChip(label: statusLabel!, status: status, dense: true),
          ],
        ],
      ),
    );
  }
}

/// Sensitive text such as an account number, masked to its last digits,
/// with optional reveal and copy buttons.
///
/// ```dart
/// PWMaskedText(value: '50100123456789', revealable: true, copyable: true);
/// ```
class PWMaskedText extends StatefulWidget {
  /// Creates masked text.
  const PWMaskedText({
    super.key,
    required this.value,
    this.visibleCount = 4,
    this.copyable = false,
    this.revealable = false,
    this.style,
    this.showLabel = 'Show',
    this.hideLabel = 'Hide',
  });

  /// The full value.
  final String value;

  /// Characters left visible at the end.
  final int visibleCount;

  /// Adds a copy button (copies the full value).
  final bool copyable;

  /// Adds a show/hide button.
  final bool revealable;

  /// Text style.
  final TextStyle? style;

  /// Reveal button label.
  final String showLabel;

  /// Hide button label.
  final String hideLabel;

  @override
  State<PWMaskedText> createState() => _PWMaskedTextState();
}

class _PWMaskedTextState extends State<PWMaskedText> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final clean = widget.value.replaceAll(' ', '');
    final tail = clean.length <= widget.visibleCount
        ? clean
        : clean.substring(clean.length - widget.visibleCount);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: _revealed ? widget.value : 'Ending in $tail',
          child: ExcludeSemantics(
            child: Text(
              _revealed
                  ? widget.value
                  : PWFormatters.mask(
                      widget.value,
                      visible: widget.visibleCount,
                    ),
              style: (widget.style ?? const TextStyle()).copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        if (widget.revealable)
          IconButton(
            icon: Icon(
              _revealed ? Icons.visibility_off : Icons.visibility,
              size: 18,
            ),
            tooltip: _revealed ? widget.hideLabel : widget.showLabel,
            onPressed: () => setState(() => _revealed = !_revealed),
          ),
        if (widget.copyable) PWCopyButton(text: clean, iconSize: 18),
      ],
    );
  }
}

/// A payment-card visual: masked number, holder, expiry and brand logo.
///
/// ```dart
/// PWPaymentCard(
///   cardNumber: '4111111111111111',
///   holderName: 'Asha Rao',
///   expiry: '08/28',
///   brand: Image.asset('assets/visa.png', height: 24),
/// );
/// ```
class PWPaymentCard extends StatelessWidget {
  /// Creates a payment card.
  const PWPaymentCard({
    super.key,
    required this.cardNumber,
    required this.holderName,
    required this.expiry,
    this.brand,
    this.bankName,
    this.gradient,
    this.masked = true,
    this.holderLabel = 'CARD HOLDER',
    this.expiryLabel = 'EXPIRES',
  });

  /// Full number, or just the last four digits when [masked].
  final String cardNumber;

  /// Name on the card.
  final String holderName;

  /// Expiry, such as `08/28`.
  final String expiry;

  /// Network logo, top right.
  final Widget? brand;

  /// Bank name, top left.
  final String? bankName;

  /// Background. Defaults to primary → secondary.
  final Gradient? gradient;

  /// Shows only the last four digits.
  final bool masked;

  /// Label above the holder name.
  final String holderLabel;

  /// Label above the expiry.
  final String expiryLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final digits = cardNumber.replaceAll(RegExp(r'\s'), '');
    final last4 = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : digits;
    final number = masked
        ? '•••• •••• •••• $last4'
        : RegExp(r'.{1,4}').allMatches(digits).map((m) => m.group(0)).join(' ');
    final fg = scheme.onPrimary;
    final small = theme.textTheme.labelSmall?.copyWith(
      color: fg.withValues(alpha: 0.75),
      letterSpacing: 1,
    );
    return Semantics(
      label: 'Card ending in $last4, $holderName, expires $expiry',
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 1.586,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient:
                  gradient ??
                  LinearGradient(
                    colors: [scheme.primary, scheme.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
              borderRadius: BorderRadius.circular(PWTokens.of(context).radiusL),
            ),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: fg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      if (bankName != null)
                        Text(
                          bankName!,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: fg,
                          ),
                        ),
                      const Spacer(),
                      ?brand,
                    ],
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      number,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: fg,
                        letterSpacing: 2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(holderLabel, style: small),
                            Text(
                              holderName.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: fg,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(expiryLabel, style: small),
                          Text(
                            expiry,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: fg,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Holds the digits typed on a [PWPinPad]; call [clear] after a wrong PIN.
class PWPinController extends ValueNotifier<String> {
  /// Creates an empty PIN controller.
  PWPinController() : super('');

  /// Removes all digits.
  void clear() => value = '';
}

/// A numeric keypad with PIN dots, delete and an optional biometrics
/// button. Also accepts a hardware keyboard.
///
/// ```dart
/// PWPinPad(
///   length: 4,
///   controller: pin,
///   onCompleted: (code) async {
///     if (!await verify(code)) pin.clear();
///   },
///   biometricButton: IconButton(icon: const Icon(Icons.fingerprint),
///       tooltip: 'Use fingerprint', onPressed: useBiometrics),
/// );
/// ```
class PWPinPad extends StatefulWidget {
  /// Creates a PIN pad.
  const PWPinPad({
    super.key,
    required this.onCompleted,
    this.length = 4,
    this.onChanged,
    this.controller,
    this.obscure = true,
    this.biometricButton,
    this.deleteLabel = 'Delete',
    this.semanticLabel = 'PIN',
  });

  /// Called once [length] digits are entered.
  final ValueChanged<String> onCompleted;

  /// Number of digits.
  final int length;

  /// Called on every change.
  final ValueChanged<String>? onChanged;

  /// Holds the digits.
  final PWPinController? controller;

  /// Shows dots instead of digits.
  final bool obscure;

  /// Widget in the bottom-left key, such as a fingerprint button.
  final Widget? biometricButton;

  /// Delete key label.
  final String deleteLabel;

  /// Screen-reader name of the PIN.
  final String semanticLabel;

  @override
  State<PWPinPad> createState() => _PWPinPadState();
}

class _PWPinPadState extends State<PWPinPad> {
  PWPinController? _own;
  PWPinController get _pin => widget.controller ?? (_own ??= PWPinController());

  @override
  void initState() {
    super.initState();
    _pin.addListener(_changed);
  }

  @override
  void didUpdateWidget(PWPinPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _own)?.removeListener(_changed);
      _pin.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _pin.removeListener(_changed);
    _own?.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  void _add(String digit) {
    if (_pin.value.length >= widget.length) return;
    _pin.value += digit;
    widget.onChanged?.call(_pin.value);
    if (_pin.value.length == widget.length) widget.onCompleted(_pin.value);
  }

  void _delete() {
    if (_pin.value.isEmpty) return;
    _pin.value = _pin.value.substring(0, _pin.value.length - 1);
    widget.onChanged?.call(_pin.value);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final char = event.character;
    if (char != null && RegExp(r'^\d$').hasMatch(char)) {
      _add(char);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _delete();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  Widget _key(String digit) => SizedBox.square(
    dimension: 72,
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Semantics(
        button: true,
        label: digit,
        excludeSemantics: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => _add(digit),
          child: Center(
            child: Text(
              digit,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entered = _pin.value;
    Widget slot(Widget? child) =>
        SizedBox.square(dimension: 72, child: Center(child: child));
    return Focus(
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label:
                '${widget.semanticLabel}, ${entered.length} of ${widget.length} digits entered',
            liveRegion: true,
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < widget.length; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      width: widget.obscure ? 14 : 24,
                      height: widget.obscure ? 14 : 32,
                      alignment: Alignment.center,
                      decoration: widget.obscure
                          ? BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < entered.length ? scheme.primary : null,
                              border: Border.all(
                                color: scheme.primary,
                                width: 1.5,
                              ),
                            )
                          : BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: scheme.primary,
                                  width: 2,
                                ),
                              ),
                            ),
                      child: widget.obscure || i >= entered.length
                          ? null
                          : Text(
                              entered[i],
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [for (final d in row) _key(d)],
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              slot(widget.biometricButton),
              _key('0'),
              slot(
                IconButton(
                  icon: const Icon(Icons.backspace_outlined),
                  tooltip: widget.deleteLabel,
                  onPressed: entered.isEmpty ? null : _delete,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
