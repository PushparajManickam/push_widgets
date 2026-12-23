// Renders the gallery with real fonts into doc/screenshots/ for pub.dev.
// Not part of the normal test run. Regenerate with:
//   cd example && flutter test tool/screenshots_test.dart --update-goldens
import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets_example/main.dart';

Future<void> _loadFont(String family, List<String> files) async {
  final dir =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
      'material_fonts';
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$dir/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('Roboto', [
      'roboto-regular.ttf',
      'roboto-medium.ttf',
      'roboto-bold.ttf',
    ]);
    await _loadFont('MaterialIcons', ['materialicons-regular.otf']);
  });

  const shots = {
    'buttons': 'Buttons',
    'forms': 'Forms',
    'feedback': 'Feedback',
    'content': 'Content',
    'payments': 'Payments',
  };

  for (final dark in [false, true]) {
    for (final MapEntry(key: name, value: tab) in shots.entries) {
      if (dark && name != 'content' && name != 'payments') continue;
      final file = dark ? '${name}_dark' : name;
      testWidgets(file, (tester) async {
        // Tests draw shadows as solid outlines unless told otherwise.
        debugDisableShadows = false;
        tester.view
          ..physicalSize = const Size(780, 1688)
          ..devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(const PushWidgetsExampleApp());
        if (dark) {
          await tester.tap(find.byTooltip('Dark theme'));
          await tester.pump();
        }
        await tester.tap(find.text(tab).last);
        // Staggered fade-ins start from timers; pump frames until all finish.
        for (var i = 0; i < 40; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await expectLater(
          find.byType(PushWidgetsExampleApp),
          matchesGoldenFile('../../doc/screenshots/$file.png'),
        );
        debugDisableShadows =
            true; // Restore before the test's invariant check.
      });
    }
  }
}
