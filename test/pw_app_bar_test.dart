// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets/push_widgets.dart';

void main() {
  testWidgets('PWAppBar follows PWTheme centerTitle by default', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PWTheme.light,
        home: const Scaffold(appBar: PWAppBar(title: 'x')),
      ),
    );
    final bar = tester.widget<AppBar>(find.byType(AppBar));
    expect(bar.centerTitle, isNull);
    // Title is centred horizontally on the 800px test screen.
    expect(tester.getCenter(find.text('x')).dx, 400);
  });

  testWidgets('PWAppBar centerTitle: false still left-aligns', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PWTheme.light,
        home: const Scaffold(appBar: PWAppBar(title: 'x', centerTitle: false)),
      ),
    );
    expect(tester.getCenter(find.text('x')).dx, lessThan(400));
  });

  testWidgets('PWAppBar toolbarHeight sets rendered height', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(appBar: PWAppBar(title: 'x', toolbarHeight: 72)),
      ),
    );
    expect(tester.getSize(find.byType(AppBar)).height, 72);
  });

  test('PWAppBar preferredSize includes toolbarHeight and bottom', () {
    const bar = PWAppBar(
      title: 'x',
      toolbarHeight: 72,
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(48),
        child: SizedBox(),
      ),
    );
    expect(bar.preferredSize.height, 120);
    expect(const PWAppBar(title: 'x').preferredSize.height, kToolbarHeight);
  });
}
