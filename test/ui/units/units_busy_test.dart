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

// A write of the screens of the units that runs (decision D56 (e); the
// review wave-3-review-hi-a11y.md, "Wave 4: show that a save runs"): while
// it runs, the button that sent it is disabled and says so, a second touch
// and the done key of the keyboard write nothing more, back waits; once it
// ends, it was written once. Each write of the fake is held until the test
// lets it go (RecordingUnits.holdWrites). INVENTED units and models held in
// memory (test/support/units_fixtures.dart).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_edit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// Starts the application on [units], each write held.
Future<RecordingUnits> _start(WidgetTester tester, RecordingUnits units) async {
  units.holdWrites = Completer<void>();
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    clock: _now,
  );
  return units;
}

Future<void> _openFromHome(
  WidgetTester tester,
  Future<void> Function(BuildContext context) open,
) async {
  unawaited(open(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
}

RecordingUnits _with(List<UnitDetail> details) =>
    RecordingUnits()..units = {for (final d in details) d.today.unit.id: d};

/// Lets the held write go.
Future<void> _release(WidgetTester tester, RecordingUnits units) async {
  units.holdWrites!.complete();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the creation of a unit: one unit, never two, however often '
      '"Create the unit" or the done key is pressed while it is written', (
    tester,
  ) async {
    final units = await _start(tester, RecordingUnits());
    await _openFromHome(tester, AppNavigation.openNewUnit);
    await tapScrolled(
      tester,
      find.byKey(const ValueKey('newUnitModel:fixture-three')),
    );
    await typeScrolled(tester, find.byKey(const Key('unitName')), 'Fixture');
    await tapScrolled(tester, find.byKey(const Key('createUnit')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('createUnit'),
      running: _en.unitSaving,
      screen: NewUnitScreen,
      field: find.byKey(const Key('unitName')),
    );
    await _release(tester, units);
    expect(units.added, hasLength(1));
    expect(units.writesAsked, 1);
    // Created: its screen takes the place of the form.
    expect(find.byType(NewUnitScreen), findsNothing);
    expect(find.byType(UnitScreen), findsOneWidget);
  });

  testWidgets('the correction of a unit: one write; back waits, then the '
      'form closes once the correction is kept', (tester) async {
    final units = await _start(tester, _with([fixtureArchivedUnitDetail()]));
    await _openFromHome(tester, (c) => AppNavigation.openUnit(c, 8));
    await tapScrolled(tester, find.byKey(const Key('correctUnit')));
    await typeScrolled(tester, find.byKey(const Key('unitName')), 'Renamed');
    await tapScrolled(tester, find.byKey(const Key('saveUnit')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('saveUnit'),
      running: _en.unitSaving,
      screen: UnitEditScreen,
      field: find.byKey(const Key('unitName')),
    );
    await _release(tester, units);
    expect(units.corrections, hasLength(1));
    expect(find.byType(UnitEditScreen), findsNothing);
    expect(find.byType(UnitScreen), findsOneWidget);
  });

  testWidgets('the archive of a unit: one write, and no other write of the '
      'screen is offered while it runs', (tester) async {
    final units = await _start(
      tester,
      _with([fixtureUnitDetail(fixtureUnitWith(id: 3))]),
    );
    await _openFromHome(tester, (c) => AppNavigation.openUnit(c, 3));
    await tapScrolled(tester, find.byKey(const Key('archiveUnit')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('archiveUnit'),
      running: _en.unitSaving,
      screen: UnitScreen,
    );
    // "Delete the unit" waits too.
    final delete = find.descendant(
      of: find.byKey(const Key('deleteUnit')),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(tester.widget<ButtonStyleButton>(delete).onPressed, isNull);
    await _release(tester, units);
    expect(units.calls, ['archiveUnit(3, 2026-12-07)']);
    expect(units.writesAsked, 1);
  });

  testWidgets('the deletion of a unit, confirmed: one write; back waits, '
      'then the screen of the unit closes and the home screen stays', (
    tester,
  ) async {
    final units = await _start(tester, _with([fixtureArchivedUnitDetail()]));
    await _openFromHome(tester, (c) => AppNavigation.openUnit(c, 8));
    await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
    await tapScrolled(tester, find.byKey(const Key('confirmDeleteUnit')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('deleteUnit'),
      running: _en.unitDeleting,
      screen: UnitScreen,
    );
    await _release(tester, units);
    expect(units.calls, ['deleteUnit(8)']);
    expect(units.writesAsked, 1);
    expect(find.byType(UnitScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('while the deletion of a unit runs, nothing opens another '
      'screen: "Correct the unit", "Enter the cell", "Change the cell" and '
      'the rows of the cells are disabled, a touch opens nothing, and the '
      'deletion that ends closes the screen of the unit, never a form '
      'opened over it (decision D58 (b); probe P4)', (tester) async {
    // TEST FIXTURE: a unit with a cell, a position with no cell and a
    // removed cell, and no checklist recorded, so that it may be deleted.
    final detail = fixtureUnitDetail(
      fixtureUnitWith(id: 3),
      positions: [
        PositionToday(1, [
          CellToday(
            fixtureCellWith(id: 31, unitId: 3, position: 1),
            fixtureNothing(),
            fixtureBothDates(),
          ),
        ]),
        PositionToday(2, const []),
        PositionToday(3, const []),
      ],
      removedCells: [
        fixtureCellWith(
          id: 32,
          unitId: 3,
          position: 2,
          removalDate: CalendarDate(2026, 1, 2),
        ),
      ],
    );
    // A tall view, so that every button of the screen is built.
    tester.view.physicalSize = const Size(800, 6000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final units = await _start(tester, _with([detail]));
    await _openFromHome(tester, (c) => AppNavigation.openUnit(c, 3));
    final opening = [
      const Key('correctUnit'),
      const ValueKey('changeCell:1'),
      const ValueKey('enterCell:2'),
      const ValueKey('enterCell:3'),
    ];
    final rows = [const ValueKey('cell:31'), const ValueKey('removedCell:32')];
    Finder pressable(Key key) => find.descendant(
      of: find.byKey(key),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    Finder tile(Key key) =>
        find.descendant(of: find.byKey(key), matching: find.byType(ListTile));
    // Before the deletion, each of them opens.
    for (final key in opening) {
      expect(
        tester.widget<ButtonStyleButton>(pressable(key)).onPressed,
        isNotNull,
        reason: '$key',
      );
    }
    for (final key in rows) {
      expect(tester.widget<ListTile>(tile(key)).enabled, isTrue);
    }
    await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
    await tapScrolled(tester, find.byKey(const Key('confirmDeleteUnit')));
    expect(units.writesAsked, 1);
    for (final key in opening) {
      expect(
        tester.widget<ButtonStyleButton>(pressable(key)).onPressed,
        isNull,
        reason: '$key',
      );
    }
    for (final key in rows) {
      expect(tester.widget<ListTile>(tile(key)).enabled, isFalse);
    }
    // No other write is offered either (fault R7 of the review).
    expect(
      tester
          .widget<ButtonStyleButton>(pressable(const Key('archiveUnit')))
          .onPressed,
      isNull,
    );
    for (final key in [...opening, ...rows]) {
      await scrollTo(tester, find.byKey(key));
      await tester.tap(find.byKey(key), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen), findsOneWidget, reason: '$key');
      expect(find.byType(UnitEditScreen), findsNothing, reason: '$key');
    }
    await _release(tester, units);
    expect(units.calls, ['deleteUnit(3)']);
    expect(find.byType(UnitScreen), findsNothing);
    expect(find.byType(UnitEditScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
