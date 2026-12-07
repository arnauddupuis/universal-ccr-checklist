// The cases of the settings and of the editor of the levels: task H adds
// them here (test/ui/screen_cases/screen_case.dart says what a case is).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Key;
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';

import '../../support/app_fixtures.dart';
import 'screen_case.dart';

/// The screens of task H, in the states worth trying.
final List<ScreenCase> settingsCases = [
  ScreenCase(
    name: 'settings (the stub of task G)',
    screen: SettingsScreen,
    data: FixedApplicationData.new,
    open: (tester) async {
      await tester.tap(find.byKey(const Key('openSettings')));
      await tester.pumpAndSettle();
    },
  ),
];
