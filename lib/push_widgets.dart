// push_widgets: Reusable, prefixed widgets and theme utilities.
// Provides `PW*` widgets and a Material 3 theme.
//
// Flutter 3.47 deprecated `package:flutter/material.dart` in favour of the
// separate `material_ui` package, whose types are distinct copies. This
// package keeps the SDK import (marked `// ignore: deprecated_member_use`)
// so it stays type-compatible with apps that have not migrated yet.

// Themes
export 'src/theme/pw_theme.dart';

// Basic
export 'src/basic/pw_text.dart';

// Input
export 'src/input/pw_button.dart';

// Navigation
export 'src/navigation/pw_app_bar.dart';

// Utils
export 'src/utils/pw_spacers.dart';

// New widgets
export 'src/layout/pw_row.dart';
export 'src/layout/pw_column.dart';
export 'src/material/pw_snack_bar.dart';
export 'src/dialog/pw_bottom_sheet.dart';

// 0.2.0: foundation
export 'src/foundation/pw_layout.dart';
export 'src/foundation/pw_money_format.dart';
export 'src/foundation/pw_tokens.dart';
export 'src/utils/pw_helpers.dart';

// 0.2.0: widgets by category
export 'src/buttons/pw_action_buttons.dart';
export 'src/commerce/pw_commerce.dart';
export 'src/dashboard/pw_dashboard.dart';
export 'src/display/pw_display.dart';
export 'src/feedback/pw_dialogs.dart';
export 'src/finance/pw_finance.dart';
export 'src/inputs/pw_inputs.dart';
export 'src/motion/pw_motion.dart';
export 'src/navigation/pw_navigation.dart';
export 'src/states/pw_states.dart';
