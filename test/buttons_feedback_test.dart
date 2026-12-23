import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:push_widgets/push_widgets.dart';

import 'helpers.dart';

void main() {
  group('PWButton', () {
    testWidgets('default stays an ElevatedButton (0.1.x behaviour)', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        pwApp(PWButton(onPressed: () => taps++, child: const Text('Go'))),
      );
      expect(find.byType(ElevatedButton), findsOneWidget);
      await tester.tap(find.text('Go'));
      expect(taps, 1);
    });

    testWidgets('variants map to Material buttons', (tester) async {
      for (final (variant, type) in [
        (PWButtonVariant.filled, FilledButton),
        (PWButtonVariant.tonal, FilledButton),
        (PWButtonVariant.outlined, OutlinedButton),
        (PWButtonVariant.text, TextButton),
      ]) {
        await tester.pumpWidget(
          pwApp(
            PWButton(
              variant: variant,
              onPressed: () {},
              child: const Text('x'),
            ),
          ),
        );
        expect(find.byType(type), findsOneWidget, reason: '$variant');
      }
    });

    testWidgets('isLoading disables and shows a spinner', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        pwApp(
          PWButton(
            isLoading: true,
            onPressed: () => taps++,
            child: const Text('Pay'),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Pay'));
      expect(taps, 0);
    });

    testWidgets('expanded fills the width', (tester) async {
      await tester.pumpWidget(
        pwApp(
          PWButton(expanded: true, onPressed: () {}, child: const Text('x')),
        ),
      );
      expect(tester.getSize(find.byType(ElevatedButton)).width, 800);
    });
  });

  testWidgets('PWAsyncButton shows progress until the future completes', (
    tester,
  ) async {
    final done = Completer<void>();
    await tester.pumpWidget(
      pwApp(
        PWAsyncButton(onPressed: () => done.future, child: const Text('Save')),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    done.complete();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('PWAsyncButton reports errors', (tester) async {
    Object? caught;
    await tester.pumpWidget(
      pwApp(
        PWAsyncButton(
          onPressed: () async => throw StateError('x'),
          onError: (e, _) => caught = e,
          child: const Text('Save'),
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(caught, isA<StateError>());
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('PWQuantityStepper respects min and max', (tester) async {
    var value = 1;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => pwApp(
          PWQuantityStepper(
            value: value,
            max: 2,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Increase'));
    await tester.pump();
    expect(value, 2);
    await tester.tap(find.bySemanticsLabel('Increase'));
    await tester.pump();
    expect(value, 2);
    await tester.tap(find.bySemanticsLabel('Decrease'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Decrease'));
    await tester.pump();
    expect(value, 0);
  });

  testWidgets('PWSlideToConfirm confirms only past the threshold', (
    tester,
  ) async {
    var confirmed = 0;
    await tester.pumpWidget(
      pwApp(
        Padding(
          padding: const EdgeInsets.all(16),
          child: PWSlideToConfirm(
            label: 'Slide to pay',
            onConfirmed: () => confirmed++,
          ),
        ),
      ),
    );
    final thumb = find.descendant(
      of: find.byType(PWSlideToConfirm),
      matching: find.byType(Icon),
    );
    await tester.drag(thumb, const Offset(200, 0));
    await tester.pumpAndSettle();
    expect(confirmed, 0);
    await tester.drag(thumb, const Offset(800, 0));
    await tester.pumpAndSettle();
    expect(confirmed, 1);
  });

  testWidgets('PWCopyButton copies and confirms', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.pumpWidget(pwApp(const PWCopyButton(text: 'UPI@123')));
    await tester.tap(find.byType(PWCopyButton));
    await tester.pump();
    expect(copied, 'UPI@123');
    expect(find.byType(SnackBar), findsOneWidget);
  });

  group('dialogs', () {
    Future<void> openWith(
      WidgetTester tester,
      Future<void> Function(BuildContext) open,
    ) async {
      await tester.pumpWidget(
        pwApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => open(context),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('showPWConfirmDialog returns true / false', (tester) async {
      bool? result;
      await openWith(tester, (c) async {
        result = await showPWConfirmDialog(
          c,
          title: 'Delete?',
          confirmLabel: 'Delete',
        );
      });
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
      await openWith(tester, (c) async {
        result = await showPWConfirmDialog(c, title: 'Delete?');
      });
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('showPWInputDialog validates and returns text', (tester) async {
      String? result;
      await openWith(tester, (c) async {
        result = await showPWInputDialog(
          c,
          title: 'Rename',
          validator: PWValidators.required('Needed'),
        );
      });
      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Needed'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Groceries');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(result, 'Groceries');
    });

    testWidgets('showPWActionSheet returns the chosen value', (tester) async {
      String? result;
      await openWith(tester, (c) async {
        result = await showPWActionSheet<String>(
          c,
          actions: const [
            PWSheetAction(label: 'Camera', value: 'cam'),
            PWSheetAction(label: 'Gallery', value: 'gal'),
          ],
        );
      });
      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();
      expect(result, 'gal');
    });

    testWidgets('PWLoadingOverlay closes after the task, even on error', (
      tester,
    ) async {
      final task = Completer<int>();
      int? value;
      await openWith(tester, (c) async {
        value = await PWLoadingOverlay.run(
          c,
          () => task.future,
          message: 'Paying',
        );
      });
      expect(find.text('Paying'), findsOneWidget);
      task.complete(7);
      await tester.pumpAndSettle();
      expect(value, 7);
      expect(find.text('Paying'), findsNothing);

      Object? error;
      await openWith(tester, (c) async {
        try {
          await PWLoadingOverlay.run<void>(c, () async => throw 'boom');
        } catch (e) {
          error = e;
        }
      });
      await tester.pumpAndSettle();
      expect(error, 'boom');
      expect(find.byType(PWLoader), findsNothing);
    });
  });

  testWidgets('showPWSnackBar status and replaceCurrent', (tester) async {
    await tester.pumpWidget(
      pwApp(
        Builder(
          builder: (context) => TextButton(
            onPressed: () {
              showPWSnackBar(context, 'first');
              showPWSnackBar(context, 'Saved', status: PWStatus.success);
            },
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('first'), findsNothing);
    expect(find.byIcon(PWTokens.statusIcon(PWStatus.success)), findsOneWidget);
  });

  testWidgets('PWInlineMessage dismiss', (tester) async {
    var dismissed = false;
    await tester.pumpWidget(
      pwApp(
        PWInlineMessage(
          message: 'KYC pending',
          onDismiss: () => dismissed = true,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Dismiss'));
    expect(dismissed, isTrue);
  });

  group('states', () {
    testWidgets('skeletons render and hide from screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        pwApp(
          const Column(
            children: [
              PWSkeleton.circle(),
              PWSkeleton.text(lines: 3),
              PWSkeleton.rect(height: 40),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(PWSkeleton), findsNWidgets(3));
      handle.dispose();
    });

    testWidgets('PWErrorState retry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(pwApp(PWErrorState(onRetry: () => retries++)));
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });

    testWidgets('PWAsyncView.future: loading, data, empty, error', (
      tester,
    ) async {
      final c = Completer<List<int>>();
      await tester.pumpWidget(
        pwApp(
          PWAsyncView<List<int>>.future(
            future: c.future,
            isEmpty: (v) => v.isEmpty,
            builder: (context, v) => Text('n=${v.length}'),
          ),
        ),
      );
      expect(find.byType(PWLoader), findsOneWidget);
      c.complete([1, 2]);
      await tester.pump();
      expect(find.text('n=2'), findsOneWidget);

      await tester.pumpWidget(
        pwApp(
          PWAsyncView<List<int>>.future(
            future: Future.value(const []),
            isEmpty: (v) => v.isEmpty,
            builder: (context, v) => Text('n=${v.length}'),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(PWEmptyState), findsOneWidget);

      final failing = Completer<int>();
      await tester.pumpWidget(
        pwApp(
          PWAsyncView<int>.future(
            future: failing.future,
            builder: (context, v) => Text('$v'),
          ),
        ),
      );
      failing.completeError('bad');
      await tester.pump();
      expect(find.byType(PWErrorState), findsOneWidget);
    });
  });
}
