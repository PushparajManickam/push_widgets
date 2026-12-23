// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets/push_widgets.dart';
import 'package:push_widgets_example/main.dart';

Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  // Long enough for delayed fade-ins and the async demo; spinners never settle.
  await tester.pump();
  await tester.pump(const Duration(seconds: 3));
}

void main() {
  testWidgets('every tab renders without layout errors', (tester) async {
    await tester.pumpWidget(const PushWidgetsExampleApp());
    await tester.pump(const Duration(seconds: 1));
    for (final tab in ['Forms', 'Feedback', 'Content', 'Payments', 'Buttons']) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull, reason: tab);
    }
  });

  testWidgets('a button shows a snack bar', (tester) async {
    await tester.pumpWidget(const PushWidgetsExampleApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('filled'));
    await tester.pump();
    expect(find.text('filled pressed'), findsOneWidget);
  });

  testWidgets('bottom sheet opens', (tester) async {
    await tester.pumpWidget(const PushWidgetsExampleApp());
    await openTab(tester, 'Feedback');
    await tester.ensureVisible(find.text('Bottom sheet'));
    await tester.tap(find.text('Bottom sheet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('PWBottomSheet'), findsOneWidget);
  });

  testWidgets('theme toggle switches to dark', (tester) async {
    await tester.pumpWidget(const PushWidgetsExampleApp());
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Dark theme'));
    // First frame starts the theme cross-fade; the second finishes it.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final context = tester.element(find.byType(PWAppBar));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
