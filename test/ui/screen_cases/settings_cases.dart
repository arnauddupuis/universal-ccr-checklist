// The cases of the settings and of the editor of the levels (task H):
// test/ui/screen_cases/screen_case.dart says what a case is. The data is
// INVENTED (test/support/, test/ui/levels/level_fixtures.dart).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show Key, Locale, Scrollable, ValueKey;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CalendarDate;
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import '../levels/level_fixtures.dart';
import 'screen_case.dart';

/// TEST FIXTURE: the settings of [units], the first the default one.
FixedApplicationData _settings(
  List<UnitSummary> units, {
  int? chosen,
  String? name,
  MeasurementSystem? system,
  List<UnitSummary> archived = const [],
}) {
  final data = FixedApplicationData(
    diverSettings: FakeDiverSettingsRepository(
      view: DiverSettingsView(
        name: name,
        measurementSystem: system,
        chosenDefaultUnitId: chosen,
        defaultUnit: units.isEmpty ? null : units.first,
        choosableUnits: units,
      ),
    ),
  );
  data.units_.archived = archived;
  return data;
}

/// TEST FIXTURE: two invented units and an archived one.
FixedApplicationData _twoUnits() => _settings(
  [
    fixtureUnit(id: 1, name: 'Fixture unit one'),
    fixtureUnit(id: 2, name: 'Fixture unit two', showsDraftNotice: true),
  ],
  archived: [
    fixtureUnit(
      id: 3,
      name: 'Fixture archived unit',
      archivedOn: CalendarDate(2026, 1, 2),
    ),
  ],
);

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('openSettings')));
  await tester.pumpAndSettle();
}

Future<void> _openLevels(WidgetTester tester, {bool settle = true}) async {
  unawaited(SettingsRoutes.openLevels(tester.element(find.byType(HomeScreen))));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

/// The screens of task H, in the states worth trying. The dialog of a
/// number of the editor stands above a barrier that dims the screen under
/// it on purpose: its themes and its largest text are tried on the dialog
/// alone, in test/ui/levels/level_dialog_layout_test.dart.
final List<ScreenCase> settingsCases = [
  ScreenCase(
    name: 'settings, two units, one archived, none chosen, nothing chosen',
    screen: SettingsScreen,
    data: _twoUnits,
    open: _openSettings,
  ),
  ScreenCase(
    name: 'settings, one unit with long names, a name, Metric',
    screen: SettingsScreen,
    data: () => _settings(
      [
        fixtureUnit(
          id: 1,
          name:
              'Fixture unit with a long invented name that does not fit on '
              'one line of a small phone',
          modelName: Known(
            LocalizedText({
              'en':
                  'Fixture model with a long invented name that does not '
                  'fit on one line either',
            }),
          ),
        ),
      ],
      name: 'Fixture diver with a long invented name',
      system: MeasurementSystem.metric,
    ),
    open: _openSettings,
  ),
  ScreenCase(
    name: 'settings, the phone in Spanish: the lines on translations',
    screen: SettingsScreen,
    data: _twoUnits,
    open: _openSettings,
    phoneLanguage: const Locale('es'),
  ),
  ScreenCase(
    name: 'settings, every write refused',
    screen: SettingsScreen,
    data: () {
      final data = _twoUnits();
      data.diverSettings_.writeFailure = const DiverRefusedException(
        DiverRefusal.archivedUnit,
      );
      return data;
    },
    open: (tester) async {
      await _openSettings(tester);
      await tester.enterText(find.byKey(const Key('settingsName')), 'F');
      await tester.pumpAndSettle();
      for (final key in [
        const ValueKey('settingsDefault:2'),
        const ValueKey('measurement:imperial'),
      ]) {
        // The list builds what it shows: scroll until the row is built.
        await tester.scrollUntilVisible(
          find.byKey(key),
          100,
          scrollable: find
              .descendant(
                of: find.byType(SettingsScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(key));
        await tester.pumpAndSettle();
      }
    },
  ),
  ScreenCase(
    name:
        'settings, notifications not allowed, after an ask that changed '
        'nothing, and the settings of Android that could not be opened '
        '(decision D78 (c), (d))',
    screen: SettingsScreen,
    data: _twoUnits,
    open: (tester) async {
      await _openSettings(tester);
      for (final key in [
        const Key('remindersAllow'),
        const Key('remindersOpenSettings'),
      ]) {
        // The section is the last of the screen: far down at 200%.
        await tester.scrollUntilVisible(
          find.byKey(key),
          300,
          maxScrolls: 200,
          scrollable: find
              .descendant(
                of: find.byType(SettingsScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(key));
        await tester.pumpAndSettle();
      }
      // The ask told no status, as a refusal on a phone: the line under
      // the button is shown (decision D81), in each language and size.
      expect(find.byKey(const Key('remindersRefused')), findsOneWidget);
    },
    // TEST FIXTURE: an invented number of reminders waiting; the phone
    // answers nothing and opens nothing.
    reminders: () => FakeCellReminders(
      initial: const ReminderStatus(
        permission: ReminderPermission.notPermitted,
        waiting: 2,
      ),
    )..settingsOpen = false,
  ),
  ScreenCase(
    name: 'settings, opening',
    screen: SettingsScreen,
    data: () {
      final data = _twoUnits();
      data.diverSettings_.holdReads = Completer<void>();
      return data;
    },
    open: (tester) async {
      await tester.tap(find.byKey(const Key('openSettings')));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    },
    settle: false,
  ),
  ScreenCase(
    name: 'settings, data that cannot be opened',
    screen: SettingsScreen,
    data: () => FixedApplicationData(
      failure: const ApplicationDataException(
        DataStage.database,
        'DatabaseFileRefusedException',
      ),
    ),
    open: _openSettings,
  ),
  ScreenCase(
    name: 'settings, data that cannot be read',
    screen: SettingsScreen,
    data: () {
      final data = _twoUnits();
      data.diverSettings_.readFailure = StateError('fixture: invented');
      return data;
    },
    open: _openSettings,
  ),
  ScreenCase(
    name: 'levels, every state of a level',
    screen: LevelsScreen,
    data: fixtureLevelsData,
    open: _openLevels,
  ),
  ScreenCase(
    name: 'levels, opening',
    screen: LevelsScreen,
    data: () {
      final data = fixtureLevelsData();
      data.levelEditor_.holdReads = Completer<void>();
      return data;
    },
    open: (tester) => _openLevels(tester, settle: false),
    settle: false,
  ),
  ScreenCase(
    name: 'levels, data that cannot be read',
    screen: LevelsScreen,
    data: () {
      final data = fixtureLevelsData();
      data.levelEditor_.readFailure = StateError('fixture: invented');
      return data;
    },
    open: _openLevels,
  ),
];
