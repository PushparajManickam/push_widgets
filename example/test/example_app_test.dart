import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets_example/main.dart';

void main() {
  testWidgets('Show SnackBar button shows a snack bar', (tester) async {
    await tester.pumpWidget(const PushWidgetsExampleApp());
    await tester.tap(find.text('Show SnackBar'));
    await tester.pump();
    expect(find.text('PWButton clicked'), findsOneWidget);
  });

  testWidgets('Show Bottom Sheet button opens the sheet', (tester) async {
    await tester.pumpWidget(const PushWidgetsExampleApp());
    await tester.ensureVisible(find.text('Show Bottom Sheet'));
    await tester.tap(find.text('Show Bottom Sheet'));
    await tester.pumpAndSettle();
    expect(find.text('PWBottomSheet'), findsOneWidget);
  });

  testWidgets('Toggle Theme switches to dark', (tester) async {
    await tester.pumpWidget(const PushWidgetsExampleApp());
    await tester.tap(find.text('Toggle Theme'));
    await tester.pumpAndSettle();
    expect(find.text('Current theme: Dark'), findsOneWidget);
    final context = tester.element(find.byType(Scaffold));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
