# push_widgets

[![pub package](https://img.shields.io/pub/v/push_widgets.svg)](https://pub.dev/packages/push_widgets)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

80+ production-ready Material 3 widgets for Flutter, all prefixed `PW` so they
never collide with yours: buttons with loading states, validated form fields,
dialogs, skeletons, responsive layouts, motion, pagination, dashboards and
fintech / commerce UI.

- **No third-party dependencies**: only the Flutter SDK.
- **Light and dark** out of the box via `PWTheme` and the `PWTokens` theme extension.
- **Accessible**: semantic labels, keyboard support, honours *reduce motion*.
- **Responsive**: Material 3 window size classes, adaptive navigation, capped widths.
- **All platforms**: Android, iOS, web, Windows, macOS, Linux.

| Buttons | Forms | Feedback | Content | Payments (dark) |
|:-:|:-:|:-:|:-:|:-:|
| ![Buttons](https://raw.githubusercontent.com/PushparajManickam/push_widgets/main/doc/screenshots/buttons.png) | ![Forms](https://raw.githubusercontent.com/PushparajManickam/push_widgets/main/doc/screenshots/forms.png) | ![Feedback](https://raw.githubusercontent.com/PushparajManickam/push_widgets/main/doc/screenshots/feedback.png) | ![Content](https://raw.githubusercontent.com/PushparajManickam/push_widgets/main/doc/screenshots/content.png) | ![Payments](https://raw.githubusercontent.com/PushparajManickam/push_widgets/main/doc/screenshots/payments_dark.png) |

## Installation

```yaml
dependencies:
  push_widgets: ^0.2.0
```

```dart
import 'package:push_widgets/push_widgets.dart';
```

Requires Flutter 3.35 or newer (Dart 3.9).

## Quick start

```dart
MaterialApp(
  theme: PWTheme.light,
  darkTheme: PWTheme.dark,
  themeMode: ThemeMode.system,
  home: Scaffold(
    appBar: const PWAppBar(title: 'Checkout'),
    body: PWMaxWidth(
      padding: const EdgeInsets.all(16),
      child: PWColumn(gap: 12, children: [
        const PWTextField(label: 'Full name'),
        PWButton(
          variant: PWButtonVariant.filled,
          expanded: true,
          onPressed: () => showPWSnackBar(context, 'Saved',
              status: PWStatus.success),
          child: const Text('Continue'),
        ),
      ]),
    ),
  ),
);
```

### Theming

`PWTheme.build` takes a seed colour, brightness, font and a `PWTokens`
extension that carries spacing, radii, status colours and money formatting:

```dart
MaterialApp(
  theme: PWTheme.build(
    seedColor: Colors.teal,
    tokens: PWTokens.light.copyWith(
      moneyFormat: const PWMoneyFormat(symbol: '₹', indianGrouping: true),
    ),
  ),
);

final gap = PWTokens.of(context).spaceM; // read tokens anywhere
```

### Money

Every amount is an `int` in **minor units** (paise, cents) so there are no
floating-point rounding errors. `PWMoneyFormat` formats and parses them:

```dart
const inr = PWMoneyFormat(symbol: '₹', indianGrouping: true);
inr.format(12345678); // ₹1,23,456.78
inr.parse('1,234.5'); // 123450
```

## Widget catalogue

Every widget has full API docs with an example on
[pub.dev](https://pub.dev/documentation/push_widgets/latest/). The
[example app](example/lib/main.dart) shows all of them.

### Foundation and layout

| Widget | Purpose |
|---|---|
| `PWTheme` | Material 3 light / dark themes (`light`, `dark`, `build`) |
| `PWTokens` | Theme extension: spacing, radii, status colours, motion, money format |
| `PWText` | Lightweight `Text` wrapper |
| `PWRow`, `PWColumn` | `Row` / `Column` with a `gap` between children |
| `PWGap`, `PWSpacer` | Fixed spacing (`PWGap` can be `const`) |
| `PWWindowSize` | Material 3 size classes: compact / medium / expanded |
| `PWResponsiveBuilder` | Different builders per size class |
| `PWMaxWidth` | Centres content and caps its width on wide screens |
| `PWResponsiveGrid` | Grid whose column count follows the available width |

### Buttons

| Widget | Purpose |
|---|---|
| `PWButton` | Elevated / filled / tonal / outlined / text, with icon, `isLoading`, `expanded` |
| `PWAsyncButton` | Runs an async action, shows a spinner, reports errors |
| `PWQuantityStepper` | − / + stepper with min, max and hold-to-repeat |
| `PWSlideToConfirm` | Drag-to-confirm for irreversible actions |
| `PWCopyButton` | Copies text to the clipboard and confirms |
| `PWPressable` | Scale-on-press tap target with keyboard and semantics support |

### Forms and inputs

| Widget | Purpose |
|---|---|
| `PWTextField` | `TextFormField` with label, prefix/suffix, validation, counter |
| `PWPasswordField` | Show/hide toggle and optional strength meter |
| `PWSearchField` | Debounced search with a clear button |
| `PWOtpField` | One-time-code boxes with paste and auto-advance |
| `PWAmountField` | Currency input that returns minor units |
| `PWDateField` | Read-only field that opens a date picker |
| `PWChipSelector` | Single- or multi-select chips |
| `PWRatingBar` | Star rating, read-only or interactive, half stars |
| `PWValidators`, `PWFormatters`, `PWAmountInputFormatter` | Composable validators and input formatters |
| `PWKeyboardDismisser` | Tap outside a field to close the keyboard |

### Feedback, dialogs and states

| API | Purpose |
|---|---|
| `showPWSnackBar` | Floating snack bar with optional status colour and icon |
| `showPWBottomSheet` | Modal bottom sheet with Material 3 styling and keyboard padding |
| `showPWConfirmDialog`, `showPWAlertDialog`, `showPWInputDialog` | Common dialogs returning typed results |
| `showPWActionSheet` | Adaptive action sheet returning the chosen value |
| `PWLoadingOverlay.run` | Modal spinner around a task; closes even if it throws |
| `PWInlineMessage` | Inline info / success / warning / error box |
| `PWLoader`, `PWShimmer`, `PWSkeleton` | Spinners and skeleton placeholders |
| `PWEmptyState`, `PWErrorState` | Empty and error screens with an action |
| `PWAsyncView` | Future / stream builder with loading, error and empty states |

### Display

| Widget | Purpose |
|---|---|
| `PWCard` | Elevated / filled / outlined card with optional tap |
| `PWSectionHeader` | Section title with a "See all" action |
| `PWKeyValueRow` | Label / value row, optionally copyable |
| `PWAvatar` | Image or initials avatar with presence dot |
| `PWStatusChip` | Coloured status pill |
| `PWExpandableText` | "Read more" text that expands only when it overflows |
| `PWTimeline` | Vertical step timeline (order tracking etc.) |
| `PWNetworkImage` | Network image with placeholder, fade-in and error fallback |

### Navigation

| Widget | Purpose |
|---|---|
| `PWAppBar` | App bar with string or custom title (`PWAppBar.custom`) |
| `PWAdaptiveScaffold` | Bottom bar on phones, navigation rail on tablets and desktop |
| `PWStepIndicator` | Checkout-style step progress |
| `PWPageIndicator` | Dots for carousels and onboarding |

### Motion and lists

| Widget | Purpose |
|---|---|
| `PWFadeIn`, `PWSlideIn` | Entrance animations with delay |
| `PWStaggeredList` | Children animate in one after another |
| `PWAnimatedCounter` | Number that animates between values |
| `PWSwipeActions` | Swipe a row to reveal actions |
| `PWPaginatedList` | Infinite scroll with loading, error, retry, pull-to-refresh |

All animations become instant when the platform asks to reduce motion.

### Dashboard, commerce and finance

| Widget | Purpose |
|---|---|
| `PWStatCard`, `PWSparkline` | KPI card with change and trend line |
| `PWProgressRing`, `PWSegmentedBar` | Ring progress and proportional breakdown |
| `PWPriceText`, `PWPriceSummary` | Prices with discount, order totals |
| `PWProductCard`, `PWBannerCarousel` | Product tile and auto-playing banners |
| `PWAmountText` | Signed, coloured, maskable amount |
| `PWBalanceCard`, `PWTransactionTile` | Wallet balance and transaction rows |
| `PWMaskedText`, `PWPaymentCard` | Masked account / card numbers |
| `PWPinPad` | Numeric PIN pad with controller and biometric slot |

## Example app

```bash
cd example
flutter run
```

## Migrating from 0.1.x

0.2.0 is backwards compatible: every 0.1.x API still works. One behaviour
changed: `showPWSnackBar` now replaces the snack bar on screen instead of
queuing behind it. Pass `replaceCurrent: false` for the old behaviour.

## Material UI package

Flutter 3.47 deprecated `package:flutter/material.dart` in favour of the
separate [`material_ui`](https://pub.dev/packages/material_ui) package. Its
types are distinct copies, so push_widgets keeps the SDK import for now and
stays type-compatible with apps that have not migrated. If your app has moved
to `material_ui`, wrap it with `MaterialUiCompatibilityBridge` as that
package's README describes.

## Contributing

Issues and pull requests are welcome at
[GitHub](https://github.com/PushparajManickam/push_widgets/issues). Keep the
`PW` prefix, add tests, and run `dart format`, `flutter analyze` and
`flutter test` before opening a PR.

## License

MIT, see [LICENSE](LICENSE).
