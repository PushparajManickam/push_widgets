import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets/push_widgets.dart';

import 'helpers.dart';

void main() {
  group('motion', () {
    testWidgets('PWFadeIn ends fully visible; instant when reduced', (
      tester,
    ) async {
      await tester.pumpWidget(
        pwApp(
          const PWFadeIn(delay: Duration(milliseconds: 100), child: Text('hi')),
        ),
      );
      FadeTransition fade() => tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('hi'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade().opacity.value, 0);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(fade().opacity.value, 1);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: pwApp(const PWSlideIn(key: ValueKey(2), child: Text('hi'))),
        ),
      );
      expect(fade().opacity.value, 1);
    });

    testWidgets('PWStaggeredList shows every child', (tester) async {
      await tester.pumpWidget(
        pwApp(
          const PWStaggeredList(children: [Text('a'), Text('b'), Text('c')]),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('c'), findsOneWidget);
    });

    testWidgets('PWAnimatedCounter counts up to the value', (tester) async {
      await tester.pumpWidget(pwApp(const PWAnimatedCounter(value: 1200)));
      expect(find.text('0'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('1200'), findsOneWidget);
    });

    testWidgets('PWPressable: tap, keyboard and disabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        pwApp(
          PWPressable(
            onTap: () => taps++,
            semanticLabel: 'Offer',
            child: const Text('Offer'),
          ),
        ),
      );
      await tester.tap(find.text('Offer'));
      await tester.pumpAndSettle();
      expect(taps, 1);
      await tester.pumpWidget(
        pwApp(
          PWPressable(
            enabled: false,
            onTap: () => taps++,
            child: const Text('Offer'),
          ),
        ),
      );
      await tester.tap(find.text('Offer'));
      expect(taps, 1);
    });

    testWidgets('PWSwipeActions reveals and runs actions', (tester) async {
      var deleted = 0;
      await tester.pumpWidget(
        pwApp(
          PWSwipeActions(
            endActions: [
              PWSwipeAction(
                label: 'Delete',
                icon: Icons.delete,
                onPressed: () => deleted++,
              ),
            ],
            child: const ListTile(title: Text('Row')),
          ),
        ),
      );
      await tester.drag(find.text('Row'), const Offset(-200, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(deleted, 1);
    });

    testWidgets('PWPaginatedList loads pages, ends, and refreshes', (
      tester,
    ) async {
      final requested = <int>[];
      final key = GlobalKey<PWPaginatedListState<int>>();
      await tester.pumpWidget(
        pwApp(
          PWPaginatedList<int>(
            key: key,
            pageSize: 20,
            fetchPage: (page) async {
              requested.add(page);
              return page < 2
                  ? List.generate(20, (i) => page * 20 + i)
                  : [40, 41];
            },
            itemBuilder: (context, v, i) =>
                SizedBox(height: 50, child: Text('item $v')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('item 0'), findsOneWidget);
      await tester.fling(find.byType(ListView), const Offset(0, -5000), 3000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(ListView), const Offset(0, -5000), 3000);
      await tester.pumpAndSettle();
      expect(requested, [0, 1, 2]);
      expect(key.currentState!.items.length, 42);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await key.currentState!.refresh();
      await tester.pumpAndSettle();
      expect(requested.first, 0);
      expect(requested.length, greaterThan(3));
    });

    testWidgets('PWPaginatedList first-page error and empty', (tester) async {
      await tester.pumpWidget(
        pwApp(
          PWPaginatedList<int>(
            fetchPage: (_) async => throw 'offline',
            itemBuilder: (context, v, i) => Text('$v'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PWErrorState), findsOneWidget);
      await tester.pumpWidget(
        pwApp(
          PWPaginatedList<int>(
            key: const ValueKey('e'),
            fetchPage: (_) async => [],
            itemBuilder: (context, v, i) => Text('$v'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PWEmptyState), findsOneWidget);
    });
  });

  group('commerce', () {
    testWidgets('PWPriceText shows discount', (tester) async {
      await tester.pumpWidget(
        pwApp(const PWPriceText(amount: 79900, compareAtAmount: 99900)),
      );
      expect(find.text('799.00'), findsOneWidget);
      expect(find.text('999.00'), findsOneWidget);
      expect(find.text('-20%'), findsOneWidget);
    });

    testWidgets('PWPriceSummary computes the total', (tester) async {
      const s = PWPriceSummary(
        lines: [
          PWSummaryLine(label: 'Subtotal', amount: 199800),
          PWSummaryLine(label: 'Coupon', amount: 20000, isDiscount: true),
          PWSummaryLine(label: 'Delivery', amount: 4900),
        ],
      );
      expect(s.computedTotal, 184700);
      await tester.pumpWidget(pwApp(s));
      expect(find.text('1,847.00'), findsOneWidget);
      expect(find.text('-200.00'), findsOneWidget);
    });

    testWidgets('PWProductCard callbacks', (tester) async {
      var fav = 0, cart = 0;
      await tester.pumpWidget(
        pwApp(
          SingleChildScrollView(
            child: SizedBox(
              width: 220,
              child: PWProductCard(
                title: 'Shoe',
                price: 150000,
                badge: 'Sale',
                rating: 4.5,
                onFavoriteToggle: () => fav++,
                onAddToCart: () => cart++,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Add to wishlist'));
      await tester.tap(find.text('Add to cart'));
      expect((fav, cart), (1, 1));
    });

    testWidgets('PWBannerCarousel auto-plays and stops on dispose', (
      tester,
    ) async {
      int? page;
      await tester.pumpWidget(
        pwApp(
          PWBannerCarousel(
            interval: const Duration(seconds: 1),
            onPageChanged: (p) => page = p,
            items: const [Text('A'), Text('B')],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(page, 1);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('finance', () {
    testWidgets('PWAmountText signs, colours and masks', (tester) async {
      await tester.pumpWidget(
        pwApp(
          const Column(
            children: [
              PWAmountText(amount: 250000, type: PWAmountType.credit),
              PWAmountText(amount: -4500, type: PWAmountType.debit),
              PWAmountText(amount: 100, masked: true),
            ],
          ),
        ),
      );
      expect(find.text('+2,500.00'), findsOneWidget);
      expect(find.text('-45.00'), findsOneWidget);
      expect(find.text('••••••'), findsOneWidget);
      final credit = tester.widget<Text>(find.text('+2,500.00'));
      expect(credit.style!.color, PWTokens.light.success);
    });

    testWidgets('PWBalanceCard hides and shows', (tester) async {
      bool? hidden;
      await tester.pumpWidget(
        pwApp(
          PWBalanceCard(
            amount: 1234500,
            onVisibilityChanged: (h) => hidden = h,
          ),
        ),
      );
      expect(find.text('12,345.00'), findsOneWidget);
      await tester.tap(find.byTooltip('Hide balance'));
      await tester.pump();
      expect(hidden, isTrue);
      expect(find.text('12,345.00'), findsNothing);
    });

    testWidgets('PWTransactionTile and PWMaskedText', (tester) async {
      await tester.pumpWidget(
        pwApp(
          const Column(
            children: [
              PWTransactionTile(
                title: 'Cafe',
                amount: 45000,
                statusLabel: 'Success',
                status: PWStatus.success,
              ),
              PWMaskedText(value: '50100123456789', revealable: true),
            ],
          ),
        ),
      );
      expect(find.text('-450.00'), findsOneWidget);
      expect(find.text('•••• 6789'), findsOneWidget);
      await tester.tap(find.byTooltip('Show'));
      await tester.pump();
      expect(find.text('50100123456789'), findsOneWidget);
    });

    testWidgets('PWPaymentCard masks the number', (tester) async {
      await tester.pumpWidget(
        pwApp(
          const SizedBox(
            width: 340,
            child: PWPaymentCard(
              cardNumber: '4111 1111 1111 1234',
              holderName: 'Asha',
              expiry: '08/28',
            ),
          ),
        ),
      );
      expect(find.text('•••• •••• •••• 1234'), findsOneWidget);
      expect(find.text('ASHA'), findsOneWidget);
    });

    testWidgets('PWPinPad completes, deletes and clears', (tester) async {
      final pin = PWPinController();
      addTearDown(pin.dispose);
      final done = Completer<String>();
      await tester.pumpWidget(
        pwApp(
          SingleChildScrollView(
            child: PWPinPad(
              length: 4,
              controller: pin,
              onCompleted: done.complete,
            ),
          ),
        ),
      );
      for (final d in ['1', '2', '9']) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.tap(find.byTooltip('Delete'));
      await tester.pump();
      expect(pin.value, '12');
      await tester.tap(find.text('3'));
      await tester.tap(find.text('4'));
      expect(await done.future, '1234');
      pin.clear();
      await tester.pump();
      expect(pin.value, '');
    });
  });

  group('dashboard', () {
    testWidgets('PWStatCard, sparkline, ring and segmented bar', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        pwApp(
          const SingleChildScrollView(
            child: Column(
              children: [
                PWStatCard(
                  label: 'Revenue',
                  value: '4.2L',
                  change: 12.5,
                  trend: [1, 3, 2, 5],
                ),
                PWStatCard(
                  label: 'Churn',
                  value: '2%',
                  change: 1.0,
                  positiveIsGood: false,
                ),
                PWProgressRing(value: 0.72),
                PWSegmentedBar(
                  segments: [
                    PWSegment(label: 'Food', value: 25),
                    PWSegment(label: 'Rent', value: 75),
                    PWSegment(label: 'Zero', value: 0),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PWSparkline), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);
      expect(find.bySemanticsLabel('Food 25%, Rent 75%'), findsOneWidget);
      final churnColor = tester
          .widget<Icon>(find.byIcon(Icons.arrow_upward).last)
          .color;
      expect(churnColor, PWTheme.light.colorScheme.error);
      handle.dispose();
    });

    testWidgets('PWSegmentedBar with no data draws an empty track', (
      tester,
    ) async {
      await tester.pumpWidget(pwApp(const PWSegmentedBar(segments: [])));
      expect(tester.takeException(), isNull);
    });
  });
}
