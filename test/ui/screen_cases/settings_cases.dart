// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

// The cases of the settings, of the editor of the levels (task H) and of the
// About screen of the application (question U11):
// test/ui/screen_cases/screen_case.dart says what a case is. The data is
// INVENTED (test/support/, test/ui/levels/level_fixtures.dart).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        Key,
        Locale,
        MaterialPageRoute,
        Navigator,
        Scrollable,
        ScrollableState,
        ValueKey;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellTypesFile;
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/timer_end_choice.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CalendarDate;
import 'package:universal_ccr_checklist/navigation/routes/settings_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/about/application_about_screen.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';

import '../../rules/support/shipped.dart';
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

/// TEST FIXTURE: the cell types as they apply now, the shipped file.
class _ShippedNow implements CurrentCellTypes {
  @override
  Future<CellTypesFile> asTheyApplyNow() async => shippedCellTypes();
}

/// TEST FIXTURE: the invented settings of two units, with the cell types
/// of the rules, so that the default delay of the offer is named.
class _SettingsWithRules extends FixedApplicationData implements CellRulesData {
  _SettingsWithRules()
    : super(
        diverSettings: FakeDiverSettingsRepository(
          view: DiverSettingsView(
            name: null,
            measurementSystem: null,
            chosenDefaultUnitId: null,
            defaultUnit: fixtureUnit(id: 1, name: 'Fixture unit one'),
            choosableUnits: [fixtureUnit(id: 1, name: 'Fixture unit one')],
          ),
        ),
      );

  @override
  Future<CurrentCellTypes> currentCellTypes() async => _ShippedNow();
}

/// The store of the last case that made one with [_storeOfTheCase].
InMemorySettingsStore? _caseStore;

/// TEST FIXTURE: the sound only and the delay off, kept.
InMemorySettingsStore _storeOfTheCase() => _caseStore = InMemorySettingsStore({
  ...storeWithDisclaimerSkipped().values,
  SettingKey.timerEnd: 'soundOnly',
  SettingKey.redoOfferDelay: 'off',
});

/// TEST FIXTURE: the timer alerts of the start-up over a fake phone whose
/// channel of the sound only has its sound turned off in the settings of
/// Android (an INVENTED state of a channel).
TimerAlerts _silencedSoundOnly() {
  DateTime now() => DateTime.utc(2030, 5, 10, 8);
  final phone = FakeNotifications(
    now: now,
    permitted: true,
    exactPermitted: true,
  );
  final alerts = StartedTimerAlerts(
    notifications: phone,
    touches: const Stream.empty(),
    runInProgress: () async => null,
    log: RecordingLog(),
    language: () => const Locale('en'),
    now: now,
    timerEndChoice: () async => TimerEndChoice.soundOnly,
  );
  phone.givenChannel(
    StartedTimerAlerts.soundOnlyChannelId,
    const NotificationChannelState(
      importance: NotificationImportance.high,
      sound: false,
      vibration: false,
    ),
  );
  addTearDown(() => unawaited(alerts.stop()));
  return alerts;
}

/// Scrolls the list of the settings until [finder] is built and in view.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    maxScrolls: 200,
    scrollable: find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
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
    name:
        'settings, the end of a timer and the delay of the offer (decision '
        'D117 (b)): the sound only chosen, the settings of Android that '
        'turned off its sound, both choices made when they could not be '
        'kept, the default named with the delay of the cell types file',
    screen: SettingsScreen,
    data: _SettingsWithRules.new,
    store: _storeOfTheCase,
    timerAlerts: _silencedSoundOnly,
    open: (tester) async {
      await _openSettings(tester);
      // The store fails from now on: each choice stays applied and says so.
      _caseStore!.failing = true;
      for (final key in [
        const ValueKey('timerEnd:vibrationOnly'),
        const ValueKey('timerEnd:soundOnly'),
      ]) {
        await _scrollTo(tester, find.byKey(key));
        await tester.tap(find.byKey(key));
        await tester.pumpAndSettle();
      }
      await _scrollTo(tester, find.byKey(const Key('timerEndNotKept')));
      expect(find.byKey(const Key('timerEndSilenced')), findsOneWidget);
      await _scrollTo(tester, find.byKey(const Key('redoSetting')));
      await tester.tap(find.byKey(const Key('redoSetting')));
      await tester.pumpAndSettle();
      final menu = find.byType(Scrollable).last;
      tester.state<ScrollableState>(menu).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: menu,
          matching: find.byKey(const ValueKey('redoSetting:null')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('redoSettingNotKept')), findsOneWidget);
    },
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
  ScreenCase(
    name:
        'the About screen of the application, from the last row of the '
        'settings',
    screen: ApplicationAboutScreen,
    data: _twoUnits,
    open: (tester) async {
      await _openSettings(tester);
      final row = find.byKey(const Key('openApplicationAbout'));
      await _scrollTo(tester, row);
      await tester.tap(row);
      await tester.pumpAndSettle();
    },
  ),
  ScreenCase(
    name:
        'the About screen of the application, a build that gives no '
        'version name',
    screen: ApplicationAboutScreen,
    data: _twoUnits,
    open: (tester) async {
      unawaited(
        Navigator.of(tester.element(find.byType(HomeScreen))).push(
          MaterialPageRoute<void>(
            builder: (_) => const ApplicationAboutScreen(versionName: ''),
          ),
        ),
      );
      await tester.pumpAndSettle();
    },
  ),
];
