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

// The cases of the shell (the disclaimer) and of the home screen (task G;
// its starts of a checklist: task E of the trip build).
// The data is INVENTED (test/support/).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show Locale, Navigator, NavigatorState, ValueKey;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart'
    show
        RefusedCellsAtDate,
        RunCellsAtPosition,
        RunHead,
        RunNoCellAtPosition,
        StartRefusedRunInProgress,
        StartableList;
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import '../../support/units_fixtures.dart' show tapScrolled;
import 'screen_case.dart';

/// The disclaimer and the home screen in each of its states.
final List<ScreenCase> shellCases = [
  ScreenCase(
    name: 'disclaimer',
    screen: DisclaimerScreen,
    data: FixedApplicationData.new,
    store: InMemorySettingsStore.new,
  ),
  ScreenCase(
    name: 'home, no unit',
    screen: HomeScreen,
    data: FixedApplicationData.new,
  ),
  ScreenCase(
    name: 'home, two units and every kind of box',
    screen: HomeScreen,
    data: () => FixedApplicationData(
      units: FakeUnitsRepository(home: fixtureHomeUnits()),
    ),
  ),
  ScreenCase(
    name: 'home, the phone in German: the notice on translations',
    screen: HomeScreen,
    data: () => FixedApplicationData(
      units: FakeUnitsRepository(home: fixtureHomeUnits()),
    ),
    phoneLanguage: const Locale('de'),
  ),
  ScreenCase(
    name: 'home, long names, five positions and three warnings on one cell',
    screen: HomeScreen,
    data: () => FixedApplicationData(
      units: FakeUnitsRepository(home: fixtureLongHomeUnits()),
    ),
  ),
  ScreenCase(
    name: 'home, opening',
    screen: HomeScreen,
    data: () {
      final data = FixedApplicationData();
      data.units_.holdReads = Completer<void>();
      return data;
    },
    settle: false,
  ),
  ScreenCase(
    name: 'home, data that cannot be opened',
    screen: HomeScreen,
    data: () => FixedApplicationData(
      failure: const ApplicationDataException(
        DataStage.database,
        'DatabaseFileRefusedException',
      ),
    ),
  ),
  ScreenCase(
    name: 'home, data that cannot be read',
    screen: HomeScreen,
    data: () {
      final data = FixedApplicationData();
      data.units_.readFailure = StateError('fixture: invented');
      return data;
    },
  ),
  // The starts of a checklist on home (task E of the trip build).
  ScreenCase(
    name: 'home, two checklists with long titles to start on the default unit',
    screen: HomeScreen,
    data: () => fixtureHomeRunData(runs: fixtureHomeRuns(lists: _longLists())),
  ),
  ScreenCase(
    name: 'home, a checklist in progress',
    screen: HomeScreen,
    data: () =>
        fixtureHomeRunData(runs: fixtureHomeRuns(running: _longRunning())),
    open: _back,
  ),
  ScreenCase(
    name: 'home, a start refused for the cells of two positions',
    screen: HomeScreen,
    data: () => fixtureHomeRunData(
      runs: fixtureHomeRuns(lists: _longLists())
        ..startOutcome = RefusedCellsAtDate([
          const RunNoCellAtPosition(1),
          RunCellsAtPosition(3, cellIds: const [31, 32]),
        ]),
    ),
    open: _tapStart,
  ),
  ScreenCase(
    name: 'home, a start refused for a checklist in progress',
    screen: HomeScreen,
    data: () => fixtureHomeRunData(
      runs: fixtureHomeRuns(lists: _longLists())
        ..startOutcome = StartRefusedRunInProgress(_longRunning()),
    ),
    open: _tapStart,
  ),
  // The choice of Metric or Imperial before the first start stands above a
  // barrier that dims the screen under it on purpose: its themes and its
  // largest text are tried on the choice alone, in
  // test/ui/home/home_run_test.dart.
];

/// TEST FIXTURE: two invented lists with long titles.
List<StartableList> _longLists() => [
  fixtureStartable(
    title:
        'Fixture checklist with a long invented title that does not fit on '
        'one line of a small phone',
  ),
  fixtureStartable(
    definitionId: fixtureSecondListId,
    title: 'Fixture second checklist, also with a long invented title',
  ),
];

/// TEST FIXTURE: a run in progress with long names.
RunHead _longRunning() => fixtureRunning(
  unitId: 1,
  unitName: 'Fixture unit with a long invented name that does not fit',
  title: 'Fixture running checklist with a long invented title',
);

/// Leaves the run that the home screen opened at the start of the process.
Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pumpAndSettle();
}

/// Touches the first start of home.
Future<void> _tapStart(WidgetTester tester) =>
    tapScrolled(tester, find.byKey(const ValueKey('startList:$fixtureListId')));
