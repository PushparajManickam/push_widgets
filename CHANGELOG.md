## 0.2.0

Large feature release. Backwards compatible with 0.1.x.

### Added
- **Foundation**: `PWTokens` theme extension (spacing, radii, status colours, motion, money format), `PWTheme.build` (seed colour, brightness, tokens, font), `PWMoneyFormat` (minor-unit amounts, Indian grouping), `PWGap`, `PWWindowSize`, `PWResponsiveBuilder`, `PWMaxWidth`.
- **Buttons**: `PWButton` variants (`filled`, `tonal`, `outlined`, `text`), `icon`, `isLoading`, `expanded`, `onLongPress`; `PWAsyncButton`, `PWQuantityStepper`, `PWSlideToConfirm`, `PWCopyButton`.
- **Forms**: `PWTextField`, `PWPasswordField` (strength meter), `PWSearchField`, `PWOtpField`, `PWAmountField`, `PWDateField`, `PWChipSelector`, `PWRatingBar`, `PWValidators`, `PWFormatters`, `PWAmountInputFormatter`, `PWDebouncer`.
- **Feedback**: `showPWConfirmDialog`, `showPWAlertDialog`, `showPWInputDialog`, `showPWActionSheet`, `PWLoadingOverlay`, `PWInlineMessage`; `showPWSnackBar` gains `status`, `showCloseIcon`, `replaceCurrent`; `showPWBottomSheet` gains `showDragHandle`, `isDismissible`, `enableDrag`, `useRootNavigator`, `backgroundColor`, `constraints`, `routeSettings`.
- **States**: `PWLoader`, `PWShimmer`, `PWSkeleton`, `PWEmptyState`, `PWErrorState`, `PWAsyncView`.
- **Display**: `PWCard`, `PWSectionHeader`, `PWKeyValueRow`, `PWAvatar`, `PWStatusChip`, `PWExpandableText`, `PWTimeline`, `PWNetworkImage`.
- **Navigation**: `PWAppBar.custom` and new `PWAppBar` options, `PWAdaptiveScaffold`, `PWStepIndicator`, `PWResponsiveGrid`, `PWPageIndicator`.
- **Motion**: `PWFadeIn`, `PWSlideIn`, `PWStaggeredList`, `PWAnimatedCounter`, `PWPressable`, `PWSwipeActions`, `PWPaginatedList`, `PWKeyboardDismisser`. All respect *reduce motion*.
- **Dashboard / commerce / finance**: `PWStatCard`, `PWSparkline`, `PWProgressRing`, `PWSegmentedBar`, `PWPriceText`, `PWPriceSummary`, `PWProductCard`, `PWBannerCarousel`, `PWAmountText`, `PWBalanceCard`, `PWTransactionTile`, `PWMaskedText`, `PWPaymentCard`, `PWPinPad`.
- Example app rewritten as a gallery of every category, with light/dark toggle; screenshots in `doc/screenshots`.

### Changed
- `showPWSnackBar` replaces the snack bar on screen instead of queuing. Pass `replaceCurrent: false` for the old behaviour.
- Requires Flutter 3.35+ / Dart 3.9+ (the previous `flutter: >=3.10.0` bound was never accurate). Tested on Flutter 3.35.3 and 3.50.2.
- Removed the unused `cupertino_icons` dependency; the package now depends only on the Flutter SDK.
- `flutter_lints` 6.

### Fixed
- `PWMaxWidth` now fills the available width up to `maxWidth` instead of shrinking content.
- `PWKeyValueRow` values sit flush with the end edge.
- `PWBalanceAction` icons and labels were unreadable on the balance card gradient in light and dark mode.
- `PWPasswordField` no longer shows "Too weak" before anything is typed.

### Removed
- Empty placeholder files under `lib/src/` (they exported nothing).

## 0.1.3

_Not published separately; these fixes ship in 0.2.0._


- Fix: example app's SnackBar and Bottom Sheet buttons crashed (their `context` had no ScaffoldMessenger or Navigator)
- Fix: `PWRow`/`PWColumn` with `CrossAxisAlignment.baseline` always threw; add `textBaseline`, `textDirection`, `verticalDirection`
- Fix: `PWAppBar.centerTitle` now defaults to null and follows `AppBarTheme` (previously always `false`, overriding `PWTheme`). Titles are now centred under `PWTheme`
- Add `PWAppBar.toolbarHeight`, also used for `preferredSize`
- `PWRow`/`PWColumn` now use the built-in `spacing` of `Row`/`Column`
- Docs: fix README bottom-sheet snippet that did not compile; real repository URLs in pubspec

## 0.1.2

- Add `PWRow` and `PWColumn` (layout wrappers with `gap` spacing)
- Add `showPWSnackBar` helper for Material SnackBar
- Add `showPWBottomSheet` helper for modal bottom sheet (M3 styling)
- Update README with usage examples and version
- Update example app to showcase new widgets

## 0.1.1

- Fix: remove unnecessary `library` directive in `lib/push_widgets.dart`
- Fix: convert dangling library doc comments (`///`) to regular `//` comments in scaffold files
- Fix: example uses string interpolation for analyzer preference
- Docs: clarify README and ensure Material 3 theme usage
- Maintenance: static analysis passes cleanly with `flutter analyze`

## 0.1.0

- Initial release with structured folders under `lib/src/`
- Added Material 3 light/dark theme (`PWTheme`)
- Implemented sample widgets: `PWText`, `PWButton`, `PWAppBar`
- Public exports via `lib/push_widgets.dart`
- Included example app under `/example` with theme toggle
- Added README with docs and publish instructions
