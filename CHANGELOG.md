## 0.1.3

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
