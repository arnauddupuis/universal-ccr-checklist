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

// The cases of the reminder lists (task E of wave 2, decision D90;
// test/ui/screen_cases/screen_case.dart says what a case is): the screen of
// a reminder list with every kind of row, its timer ready, started and
// stopped; a list no longer shipped; a list that cannot be read; the screen
// of a unit with the rows of its reminder lists; the screen after a
// completion with a reminder list shown in place. On the INVENTED lists of
// test/reminder_lists/reminder_list_views.dart (no shipped list is a
// reminder list).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/reminder_list_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_closing_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/reminder_list_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../reminder_lists/reminder_list_views.dart';
import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../../support/units_fixtures.dart';
import '../run/run_fixtures.dart' show fixtureRunId, sidewinderShapedView;
import 'screen_case.dart';

/// INVENTED: the unit the lists are shown for, the full unit of the fake.
const int _unit = 7;

/// The data: the catalogue gives [inventedReminderList] and
/// [inventedReminderNotDecided] to the unit [_unit], and
/// [inventedReminderList] after the completion of [fixtureRunId], which is
/// completed.
FixedApplicationData _data() => FixedApplicationData(
  catalogue: FixedCatalogue(
    fixtureUnitModels(),
    remindersOfUnit: {
      _unit: [inventedReminderList(), inventedReminderNotDecided()],
    },
    remindersAfter: {
      fixtureRunId: [inventedReminderList()],
    },
  ),
  units: RecordingUnits()..units = {_unit: fixtureFullUnitDetail()},
  runs: FakeRunsRepository()
    ..runs[fixtureRunId] = RunOpened(
      sidewinderShapedView(state: RunState.completed),
    ),
);

/// Opens the reminder list [definitionId] for [_unit] from the home screen,
/// then does [then].
Future<void> Function(WidgetTester) _openList(
  int definitionId, {
  Future<void> Function(WidgetTester)? then,
}) => (tester) async {
  unawaited(
    ReminderListRoutes.openReminderList(
      tester.element(find.byType(HomeScreen)),
      definitionId: definitionId,
      unitId: _unit,
    ),
  );
  await tester.pumpAndSettle();
  await then?.call(tester);
};

/// Touches the button [key] of the timer.
Future<void> _touch(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  // A running timer redraws itself: a few frames, never settled.
  await tester.pump(const Duration(milliseconds: 300));
}

/// The screens of the reminder lists, in the states worth trying.
final List<ScreenCase> reminderListCases = [
  ScreenCase(
    name:
        'a reminder list: a draft, a long reminder with a sub-row, a note with '
        'an application text, a section and a text not decided, a row whose '
        'hardware is open, the timer',
    screen: ReminderListScreen,
    data: _data,
    open: _openList(inventedReminderDefinition),
  ),
  ScreenCase(
    name: 'a reminder list whose title is not decided, its timer started',
    screen: ReminderListScreen,
    data: _data,
    settle: false,
    open: _openList(
      inventedReminderNotDecidedDefinition,
      then: (tester) => _touch(tester, const Key('freeTimerStart')),
    ),
  ),
  ScreenCase(
    name: 'a reminder list, its timer stopped',
    screen: ReminderListScreen,
    data: _data,
    open: _openList(
      inventedReminderNotDecidedDefinition,
      then: (tester) async {
        await _touch(tester, const Key('freeTimerStart'));
        await _touch(tester, const Key('freeTimerStop'));
        await tester.pumpAndSettle();
      },
    ),
  ),
  ScreenCase(
    name: 'a reminder list no longer shipped',
    screen: ReminderListScreen,
    data: _data,
    open: _openList(99),
  ),
  ScreenCase(
    name: 'a reminder list that cannot be read',
    screen: ReminderListScreen,
    data: () => FixedApplicationData(catalogue: FailingCatalogue()),
    open: _openList(inventedReminderDefinition),
  ),
  ScreenCase(
    name: 'a unit whose model has reminder lists: their rows',
    screen: UnitScreen,
    data: _data,
    open: (tester) async {
      unawaited(
        AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), _unit),
      );
      await tester.pumpAndSettle();
    },
  ),
  ScreenCase(
    name: 'the screen after a completion, a reminder list shown in place',
    screen: RunCompletedScreen,
    data: _data,
    open: (tester) async {
      unawaited(
        RunClosingRoutes.showCompleted(
          Navigator.of(tester.element(find.byType(HomeScreen))),
          fixtureRunId,
        ),
      );
      await tester.pumpAndSettle();
    },
  ),
];
