import 'package:flutter/material.dart';
import 'package:push_widgets/push_widgets.dart';

/// Simple example app to self-test the package locally.
void main() {
  runApp(const PushWidgetsExampleApp());
}

class PushWidgetsExampleApp extends StatefulWidget {
  const PushWidgetsExampleApp({super.key});

  @override
  State<PushWidgetsExampleApp> createState() => _PushWidgetsExampleAppState();
}

class _PushWidgetsExampleAppState extends State<PushWidgetsExampleApp> {
  bool _isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'push_widgets example',
      theme: PWTheme.light,
      darkTheme: PWTheme.dark,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: _HomePage(
        isDark: _isDark,
        onToggleTheme: () => setState(() => _isDark = !_isDark),
      ),
    );
  }
}

// Separate widget so its `context` sits below MaterialApp, which provides the
// ScaffoldMessenger and Navigator that the snack bar and bottom sheet need.
class _HomePage extends StatelessWidget {
  const _HomePage({required this.isDark, required this.onToggleTheme});

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PWAppBar(title: 'push_widgets'),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const PWText(
              'Hello from PWText! This is a wrapper over Text.',
              textAlign: TextAlign.center,
            ),
            PWSpacer.h(16),
            PWButton(
              onPressed: () => showPWSnackBar(context, 'PWButton clicked'),
              child: const Text('Show SnackBar'),
            ),
            PWSpacer.h(16),
            PWText('Current theme: ${isDark ? 'Dark' : 'Light'}'),
            PWSpacer.h(8),
            PWButton(
              onPressed: onToggleTheme,
              child: const Text('Toggle Theme'),
            ),
            PWSpacer.h(16),
            const PWText('PWRow with gap:'),
            PWSpacer.h(8),
            const PWRow(
              gap: 8,
              children: [PWText('Row A'), PWText('Row B'), PWText('Row C')],
            ),
            PWSpacer.h(16),
            const PWText('PWColumn with gap:'),
            PWSpacer.h(8),
            const PWColumn(
              gap: 8,
              children: [
                PWText('Column A'),
                PWText('Column B'),
                PWText('Column C'),
              ],
            ),
            PWSpacer.h(16),
            PWButton(
              onPressed: () => showPWBottomSheet(
                context,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PWText('PWBottomSheet'),
                      PWSpacer.h(8),
                      const PWText(
                        'This is a modal bottom sheet with M3 styling.',
                      ),
                    ],
                  ),
                ),
              ),
              child: const Text('Show Bottom Sheet'),
            ),
            PWSpacer.h(16),
            const PWText('PWRow aligned on text baseline:'),
            PWSpacer.h(8),
            const PWRow(
              gap: 8,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                PWText('Big', style: TextStyle(fontSize: 32)),
                PWText('small'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
