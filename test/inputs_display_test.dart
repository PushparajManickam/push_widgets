// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets/push_widgets.dart';

import 'helpers.dart';

void main() {
  group('inputs', () {
    testWidgets('PWTextField validates inside a Form', (tester) async {
      final form = GlobalKey<FormState>();
      await tester.pumpWidget(
        pwApp(
          Form(
            key: form,
            child: PWTextField(label: 'Email', validator: PWValidators.email()),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField), 'nope');
      expect(form.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('PWPasswordField toggles visibility and shows strength', (
      tester,
    ) async {
      await tester.pumpWidget(pwApp(const PWPasswordField(showStrength: true)));
      TextField field() => tester.widget<TextField>(find.byType(TextField));
      expect(field().obscureText, isTrue);
      expect(find.text('Too weak'), findsNothing);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(field().obscureText, isFalse);
      await tester.enterText(find.byType(TextField), 'Abcdefgh1234!');
      await tester.pump();
      expect(find.text('Strong'), findsOneWidget);
    });

    test('PWPasswordStrength.score', () {
      expect(PWPasswordStrength.score(''), 0);
      expect(PWPasswordStrength.score('abc'), 0);
      expect(PWPasswordStrength.score('abcdefgh'), 1);
      expect(PWPasswordStrength.score('Abcdefgh1234!'), 4);
    });

    testWidgets('PWSearchField debounces and clears', (tester) async {
      final searches = <String>[];
      await tester.pumpWidget(pwApp(PWSearchField(onSearch: searches.add)));
      await tester.enterText(find.byType(TextField), 'sho');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'shoes');
      await tester.pump(const Duration(milliseconds: 300));
      expect(searches, ['shoes']);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(searches.last, '');
    });

    testWidgets('PWOtpField completes at full length, digits only', (
      tester,
    ) async {
      String? code;
      await tester.pumpWidget(
        pwApp(PWOtpField(length: 4, onCompleted: (c) => code = c)),
      );
      await tester.enterText(find.byType(TextField), '12a');
      await tester.pump();
      expect(code, isNull);
      await tester.enterText(find.byType(TextField), '1234');
      await tester.pump();
      expect(code, '1234');
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('PWAmountField reports minor units', (tester) async {
      int? amount;
      await tester.pumpWidget(
        pwApp(PWAmountField(onChanged: (v) => amount = v)),
      );
      await tester.enterText(find.byType(TextFormField), '12.5');
      expect(amount, 1250);
      await tester.enterText(find.byType(TextFormField), '');
      expect(amount, isNull);
    });

    testWidgets('PWDateField opens a picker and reports the date', (
      tester,
    ) async {
      DateTime? picked;
      await tester.pumpWidget(
        pwApp(
          PWDateField(
            label: 'DOB',
            value: DateTime(2000, 1, 15),
            firstDate: DateTime(1990),
            lastDate: DateTime(2010),
            onChanged: (d) => picked = d,
          ),
        ),
      );
      expect(find.text('01/15/2000'), findsOneWidget);
      await tester.tap(find.byType(TextFormField));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(picked, DateTime(2000, 1, 20));
    });

    testWidgets('PWChipSelector single and multi select', (tester) async {
      var selected = <String>{'S'};
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => pwApp(
            PWChipSelector<String>(
              options: const ['S', 'M', 'L'],
              selected: selected,
              allowEmpty: false,
              onChanged: (s) => setState(() => selected = s),
            ),
          ),
        ),
      );
      await tester.tap(find.text('M'));
      await tester.pump();
      expect(selected, {'M'});
      await tester.tap(find.text('M'));
      await tester.pump();
      expect(selected, {'M'}, reason: 'allowEmpty: false keeps one');

      var multi = <String>{};
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => pwApp(
            PWChipSelector<String>(
              options: const ['A', 'B'],
              selected: multi,
              multiSelect: true,
              onChanged: (s) => setState(() => multi = s),
            ),
          ),
        ),
      );
      await tester.tap(find.text('A'));
      await tester.pump();
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(multi, {'A', 'B'});
    });

    testWidgets('PWRatingBar shows halves and accepts taps', (tester) async {
      double? value;
      await tester.pumpWidget(
        pwApp(PWRatingBar(rating: 2.5, onChanged: (v) => value = v)),
      );
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
      expect(find.byIcon(Icons.star_half_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.star_outline_rounded).last);
      expect(value, 5);
    });
  });

  group('display', () {
    testWidgets('PWCard variants and tap', (tester) async {
      var taps = 0;
      for (final v in PWCardVariant.values) {
        await tester.pumpWidget(
          pwApp(
            PWCard(variant: v, onTap: () => taps++, child: const Text('c')),
          ),
        );
        await tester.tap(find.text('c'));
      }
      expect(taps, 3);
    });

    testWidgets('PWSectionHeader is a header with an action', (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        pwApp(
          PWSectionHeader(
            title: 'Orders',
            actionLabel: 'See all',
            onAction: () => taps++,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Orders')),
        matchesSemantics(label: 'Orders', isHeader: true),
      );
      await tester.tap(find.text('See all'));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('PWKeyValueRow and PWStatusChip render', (tester) async {
      await tester.pumpWidget(
        pwApp(
          const Column(
            children: [
              PWKeyValueRow(label: 'IFSC', value: 'HDFC0001', copyable: true),
              PWStatusChip(
                label: 'Paid',
                status: PWStatus.success,
                showIcon: true,
              ),
            ],
          ),
        ),
      );
      expect(find.text('HDFC0001'), findsOneWidget);
      expect(find.byType(PWCopyButton), findsOneWidget);
      expect(
        find.byIcon(PWTokens.statusIcon(PWStatus.success)),
        findsOneWidget,
      );
    });

    testWidgets('PWAvatar initials, presence and semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        pwApp(
          const Center(
            child: PWAvatar(
              name: 'asha  rao kumar',
              presence: PWPresence.online,
            ),
          ),
        ),
      );
      expect(find.text('AR'), findsOneWidget);
      expect(find.bySemanticsLabel('asha  rao kumar, online'), findsOneWidget);
      handle.dispose();
      expect(const PWAvatar().initials, '');
    });

    testWidgets('PWExpandableText toggles only when text overflows', (
      tester,
    ) async {
      await tester.pumpWidget(pwApp(const PWExpandableText('Short')));
      expect(find.text('Read more'), findsNothing);
      await tester.pumpWidget(
        pwApp(
          SingleChildScrollView(
            child: PWExpandableText('word ' * 400, trimLines: 2),
          ),
        ),
      );
      expect(find.text('Read more'), findsOneWidget);
      await tester.tap(find.text('Read more'));
      await tester.pumpAndSettle();
      expect(find.text('Read less'), findsOneWidget);
    });

    testWidgets('PWTimeline renders every step', (tester) async {
      await tester.pumpWidget(
        pwApp(
          const PWTimeline(
            steps: [
              PWTimelineStep(title: 'Ordered', state: PWTimelineState.done),
              PWTimelineStep(title: 'Shipped', state: PWTimelineState.active),
              PWTimelineStep(title: 'Delivered'),
            ],
          ),
        ),
      );
      expect(find.text('Shipped'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('PWNetworkImage falls back on error', (tester) async {
      await tester.pumpWidget(
        pwApp(
          const PWNetworkImage(
            url: 'https://example.invalid/x.png',
            width: 100,
            height: 100,
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Test HTTP returns 400, so the error widget shows.
      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    });
  });

  group('navigation', () {
    testWidgets('PWAppBar.custom and new options', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: PWTheme.light,
          home: Scaffold(
            appBar: PWAppBar.custom(
              title: const Icon(Icons.store),
              automaticallyImplyLeading: false,
              foregroundColor: Colors.red,
            ),
          ),
        ),
      );
      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(find.byIcon(Icons.store), findsOneWidget);
      expect(bar.foregroundColor, Colors.red);
      expect(bar.automaticallyImplyLeading, isFalse);
    });

    Widget scaffoldAt(double width) => MediaQuery(
      data: MediaQueryData(size: Size(width, 800)),
      child: MaterialApp(
        home: PWAdaptiveScaffold(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinations: const [
            PWDestination(icon: Icon(Icons.home), label: 'Home'),
            PWDestination(icon: Icon(Icons.person), label: 'Me'),
          ],
          body: const Text('body'),
        ),
      ),
    );

    testWidgets('PWAdaptiveScaffold switches bar and rail', (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(scaffoldAt(400));
      expect(find.byType(NavigationBar), findsOneWidget);
      tester.view.physicalSize = const Size(900, 800);
      await tester.pumpWidget(scaffoldAt(900));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(
        tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
        isFalse,
      );
      tester.view.physicalSize = const Size(1300, 800);
      await tester.pumpWidget(scaffoldAt(1300));
      expect(
        tester.widget<NavigationRail>(find.byType(NavigationRail)).extended,
        isTrue,
      );
    });

    testWidgets('PWStepIndicator and PWPageIndicator semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        pwApp(
          const Column(
            children: [
              PWStepIndicator(
                steps: ['Cart', 'Address', 'Pay'],
                currentStep: 1,
              ),
              PWPageIndicator(count: 4, currentIndex: 2),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Step 2 of 3: Address'), findsOneWidget);
      expect(find.bySemanticsLabel('Page 3 of 4'), findsOneWidget);
      handle.dispose();
    });

    test('PWResponsiveGrid.columnsFor', () {
      const grid = PWResponsiveGrid(
        minItemWidth: 160,
        spacing: 12,
        children: [],
      );
      expect(grid.columnsFor(100), 1);
      expect(grid.columnsFor(332), 2);
      expect(grid.columnsFor(800), 4);
      expect(
        const PWResponsiveGrid(maxColumns: 2, children: []).columnsFor(2000),
        2,
      );
    });
  });
}
