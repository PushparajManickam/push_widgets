// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets/push_widgets.dart';

void main() {
  testWidgets('PWRow supports baseline alignment', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PWRow(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [Text('a'), Text('b')],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('PWColumn supports baseline alignment', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PWColumn(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [Text('a'), Text('b')],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('PWRow puts gap between children, none for null or negative', (
    tester,
  ) async {
    Future<double> secondX(double? gap) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: PWRow(
            gap: gap,
            children: const [
              SizedBox(key: Key('a'), width: 10, height: 10),
              SizedBox(key: Key('b'), width: 10, height: 10),
            ],
          ),
        ),
      );
      return tester.getTopLeft(find.byKey(const Key('b'))).dx -
          tester.getTopRight(find.byKey(const Key('a'))).dx;
    }

    expect(await secondX(8), 8);
    expect(await secondX(null), 0);
    expect(await secondX(-4), 0);
  });

  testWidgets('PWColumn puts gap between children', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: PWColumn(
          gap: 12,
          children: [
            SizedBox(key: Key('a'), width: 10, height: 10),
            SizedBox(key: Key('b'), width: 10, height: 10),
          ],
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('b'))).dy -
          tester.getBottomLeft(find.byKey(const Key('a'))).dy,
      12,
    );
  });
}
