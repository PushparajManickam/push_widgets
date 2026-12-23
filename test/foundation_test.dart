// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets/push_widgets.dart';

void main() {
  group('PWMoneyFormat', () {
    const plain = PWMoneyFormat();
    const inr = PWMoneyFormat(symbol: '₹', indianGrouping: true);
    const eur = PWMoneyFormat(
      symbol: '€',
      groupSeparator: '.',
      decimalSeparator: ',',
      symbolAfter: true,
      spaceBetween: true,
    );

    test('formats minor units', () {
      expect(plain.format(0), '0.00');
      expect(plain.format(5), '0.05');
      expect(plain.format(123456789), '1,234,567.89');
      expect(plain.format(-150), '-1.50');
      expect(plain.format(150, showPlus: true), '+1.50');
      expect(inr.format(1234567800), '₹1,23,45,678.00');
      expect(eur.format(123456), '1.234,56 €');
      expect(
        const PWMoneyFormat(decimals: 0, symbol: '¥').format(1500),
        '¥1,500',
      );
    });

    test('parses user input', () {
      expect(plain.parse('1,234.5'), 123450);
      expect(plain.parse('.5'), 50);
      expect(plain.parse('-2'), -200);
      expect(inr.parse('₹1,00,000'), 10000000);
      expect(eur.parse('1.234,56 €'), 123456);
      expect(plain.parse(''), isNull);
      expect(plain.parse('1.234'), isNull, reason: 'too many decimals');
      expect(plain.parse('abc'), isNull);
    });

    test('round-trips', () {
      for (final v in [0, 1, 99, 100, 123456789, -42]) {
        expect(inr.parse(inr.format(v)), v);
      }
    });
  });

  group('PWValidators', () {
    test('required, email, length, compose', () {
      expect(PWValidators.required()(''), isNotNull);
      expect(PWValidators.required()(' a '), isNull);
      expect(PWValidators.email()('a@b.co'), isNull);
      expect(PWValidators.email()('a@b'), isNotNull);
      expect(PWValidators.minLength(3)('ab'), isNotNull);
      expect(PWValidators.maxLength(3)('abcd'), isNotNull);
      expect(PWValidators.numeric()('-12'), isNull);
      final v = PWValidators.compose([
        PWValidators.required('req'),
        PWValidators.minLength(4, 'short'),
      ]);
      expect(v(''), 'req');
      expect(v('abc'), 'short');
      expect(v('abcd'), isNull);
      var pw = 'secret';
      expect(PWValidators.matches(() => pw)('secret'), isNull);
      pw = 'other';
      expect(PWValidators.matches(() => pw)('secret'), isNotNull);
    });
  });

  test('PWFormatters', () {
    expect(PWFormatters.compact(950), '950');
    expect(PWFormatters.compact(1200), '1.2K');
    expect(PWFormatters.compact(1000000), '1M');
    expect(PWFormatters.compact(-3400000), '-3.4M');
    expect(PWFormatters.mask('4111 1111 1111 1234'), '•••• 1234');
    expect(PWFormatters.mask('12'), '12');
  });

  test('PWAmountInputFormatter blocks bad input', () {
    final f = PWAmountInputFormatter();
    TextEditingValue edit(String oldText, String newText) => f.formatEditUpdate(
      TextEditingValue(text: oldText),
      TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: newText.length),
      ),
    );
    expect(edit('12', '12.5').text, '12.5');
    expect(edit('12.50', '12.505').text, '12.50');
    expect(edit('12', '12a').text, '12');
    expect(edit('1.2', '1.2.').text, '1.2');
  });

  testWidgets('PWDebouncer runs only the last action', (tester) async {
    final d = PWDebouncer(const Duration(milliseconds: 100));
    final calls = <int>[];
    d(() => calls.add(1));
    await tester.pump(const Duration(milliseconds: 50));
    d(() => calls.add(2));
    expect(d.isPending, isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, [2]);
    d.dispose();
  });

  testWidgets('PWTheme carries PWTokens, lerps and resolves status colours', (
    tester,
  ) async {
    late PWTokens tokens;
    await tester.pumpWidget(
      MaterialApp(
        theme: PWTheme.build(
          tokens: PWTokens.light.copyWith(
            spaceM: 20,
            moneyFormat: const PWMoneyFormat(symbol: '\$'),
          ),
        ),
        home: Builder(
          builder: (context) {
            tokens = PWTokens.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(tokens.spaceM, 20);
    expect(tokens.moneyFormat.symbol, '\$');
    expect(PWTheme.dark.extension<PWTokens>(), isNotNull);
    final mid = PWTokens.light.lerp(PWTokens.dark, 0.5);
    expect(mid.spaceM, PWTokens.light.spaceM);
    final scheme = PWTheme.light.colorScheme;
    expect(
      PWTokens.light.statusColors(PWStatus.error, scheme).$1,
      scheme.errorContainer,
    );
  });

  testWidgets('PWTokens.of falls back without the extension', (tester) async {
    late PWTokens tokens;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(
          builder: (context) {
            tokens = PWTokens.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(tokens, PWTokens.dark);
  });

  testWidgets('PWTokens.motion is zero when animations are disabled', (
    tester,
  ) async {
    late Duration d;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            d = PWTokens.motion(context, const Duration(seconds: 1));
            return const SizedBox();
          },
        ),
      ),
    );
    expect(d, Duration.zero);
  });

  test('PWWindowSize breakpoints', () {
    expect(PWWindowSize.fromWidth(599), PWWindowSize.compact);
    expect(PWWindowSize.fromWidth(600), PWWindowSize.medium);
    expect(PWWindowSize.fromWidth(840), PWWindowSize.expanded);
  });

  testWidgets('PWResponsiveBuilder and PWMaxWidth', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PWMaxWidth(
          maxWidth: 500,
          child: PWResponsiveBuilder(
            compact: (_) => const Text('compact'),
            medium: (_) => const Text('medium'),
          ),
        ),
      ),
    );
    expect(find.text('compact'), findsOneWidget);
    expect(tester.getSize(find.byType(PWResponsiveBuilder)).width, 500);
  });
}
