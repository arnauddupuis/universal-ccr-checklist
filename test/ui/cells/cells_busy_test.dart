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

// A write of the screens of the cells that runs (decision D56 (e); the
// review wave-3-review-hi-a11y.md, "Wave 4: show that a save runs"): on the
// form of a new and of a corrected cell, the change, the removal, and the
// confirmations that write (a corrected installation date said with its
// recorded checklists, putting a cell back, deleting a cell). While a write
// runs, the button that sent it is disabled and says so, a second touch and
// the done key write nothing more, back waits; once it ends, it was written
// once. Each write of the fake is held until the test lets it go
// (RecordingUnits.holdWrites). INVENTED units and cells held in memory
// (test/support/units_fixtures.dart); every date is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/remove_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// Opens [open] on [units] from the home screen, each write held.
Future<RecordingUnits> _open(
  WidgetTester tester,
  RecordingUnits units,
  Future<void> Function(BuildContext context) open,
) async {
  units.holdWrites = Completer<void>();
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    clock: _now,
  );
  unawaited(open(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
  return units;
}

/// The text field inside the field [key].
Finder _input(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

/// Lets the held write go.
Future<void> _release(WidgetTester tester, RecordingUnits units) async {
  units.holdWrites!.complete();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new cell: one cell, never two', (tester) async {
    final units = await _open(
      tester,
      fixtureCellUnits(units: [fixtureFullUnitDetail()]),
      (c) => UnitsRoutes.openNewCell(c, 7, 3),
    );
    await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
    await tapScrolled(tester, find.byKey(const Key('saveCell')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('saveCell'),
      running: _en.unitSaving,
      screen: CellFormScreen,
      field: _input('cellInstalled'),
    );
    await _release(tester, units);
    expect(units.addedCells, hasLength(1));
    expect(find.byType(CellFormScreen), findsNothing);
  });

  testWidgets('a corrected installation date, confirmed after the number of '
      'recorded checklists before it is said: one write', (tester) async {
    final units = fixtureCellUnits(cells: [fixtureFullCellDetail()])
      ..recordedBefore = 2;
    await _open(tester, units, (c) => UnitsRoutes.openCellEdit(c, 71));
    await typeScrolled(tester, _input('cellInstalled'), '2020-02-01');
    await tapScrolled(tester, find.byKey(const Key('saveCell')));
    expect(find.text(_en.cellRecordedBefore(2, '2020-02-01')), findsOneWidget);
    expect(units.writesAsked, 0);
    await tester.tap(find.byKey(const Key('saveNewDate')));
    await tester.pumpAndSettle();
    await expectWriteHeld(
      tester,
      units,
      button: const Key('saveCell'),
      running: _en.unitSaving,
      screen: CellFormScreen,
      field: _input('cellInstalled'),
    );
    await _release(tester, units);
    expect(units.correctedCells, hasLength(1));
    expect(find.byType(CellFormScreen), findsNothing);
  });

  testWidgets('the change of a cell: one change, never two', (tester) async {
    final units = await _open(
      tester,
      fixtureCellUnits(units: [fixtureFullUnitDetail()]),
      (c) => UnitsRoutes.openChangeCell(c, 7, 1),
    );
    await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('confirmChangeCell'),
      running: _en.unitSaving,
      screen: ChangeCellScreen,
      field: _input('changeDate'),
    );
    await _release(tester, units);
    expect(units.changedCells, hasLength(1));
    expect(find.byType(ChangeCellScreen), findsNothing);
  });

  testWidgets('the removal of a cell: one write', (tester) async {
    final units = await _open(
      tester,
      fixtureCellUnits(cells: [fixtureFullCellDetail()]),
      (c) => UnitsRoutes.openRemoveCell(c, 71),
    );
    await tapScrolled(tester, find.byKey(const Key('saveRemoval')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('saveRemoval'),
      running: _en.unitSaving,
      screen: RemoveCellScreen,
      field: _input('removalDate'),
    );
    await _release(tester, units);
    expect(units.calls, ['setRemovalDate(71, 2026-12-07)']);
    expect(find.byType(RemoveCellScreen), findsNothing);
  });

  testWidgets('a cell put back, confirmed: one write, and its deletion '
      'waits too', (tester) async {
    final units = await _open(
      tester,
      fixtureCellUnits(cells: [fixtureRemovedCellDetail()]),
      (c) => UnitsRoutes.openCell(c, 77),
    );
    await tapScrolled(tester, find.byKey(const Key('putBackCell')));
    await tapScrolled(tester, find.byKey(const Key('confirmPutBack')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('putBackCell'),
      running: _en.unitSaving,
      screen: CellScreen,
    );
    final delete = find.descendant(
      of: find.byKey(const Key('deleteCell')),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(tester.widget<ButtonStyleButton>(delete).onPressed, isNull);
    await _release(tester, units);
    expect(units.calls, ['clearRemovalDate(77)']);
  });

  testWidgets('a cell deleted, confirmed: one write; back waits, then the '
      'screen of the cell closes and the home screen stays', (tester) async {
    final units = await _open(
      tester,
      fixtureCellUnits(cells: [fixtureRemovedCellDetail()]),
      (c) => UnitsRoutes.openCell(c, 77),
    );
    await tapScrolled(tester, find.byKey(const Key('deleteCell')));
    await tapScrolled(tester, find.byKey(const Key('confirmDeleteCell')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('deleteCell'),
      running: _en.unitDeleting,
      screen: CellScreen,
    );
    await _release(tester, units);
    expect(units.calls, ['deleteCell(77)']);
    expect(find.byType(CellScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  for (final (name, cell, opening) in [
    (
      'an installed cell',
      fixtureFullCellDetail,
      [
        const Key('correctCell'),
        const Key('changeCell'),
        const Key('removeCell'),
      ],
    ),
    (
      'a removed cell',
      fixtureRemovedCellDetail,
      [const Key('correctCell'), const Key('correctRemoval')],
    ),
  ]) {
    testWidgets('while the deletion of $name runs, nothing opens another '
        'screen: its buttons are disabled, a touch opens nothing, and the '
        'deletion that ends closes the screen of the cell, never a form '
        'opened over it (decision D58 (b); probe P7)', (tester) async {
      // A tall view, so that every button of the screen is built.
      tester.view.physicalSize = const Size(800, 6000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final detail = cell();
      final units = await _open(
        tester,
        fixtureCellUnits(cells: [detail]),
        (c) => UnitsRoutes.openCell(c, detail.cell.id),
      );
      Finder pressable(Key key) => find.descendant(
        of: find.byKey(key),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      for (final key in opening) {
        expect(
          tester.widget<ButtonStyleButton>(pressable(key)).onPressed,
          isNotNull,
          reason: '$key',
        );
      }
      await tapScrolled(tester, find.byKey(const Key('deleteCell')));
      await tapScrolled(tester, find.byKey(const Key('confirmDeleteCell')));
      expect(units.writesAsked, 1);
      for (final key in opening) {
        expect(
          tester.widget<ButtonStyleButton>(pressable(key)).onPressed,
          isNull,
          reason: '$key',
        );
        await scrollTo(tester, find.byKey(key));
        await tester.tap(find.byKey(key), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.byType(CellScreen), findsOneWidget, reason: '$key');
        for (final form in [
          CellFormScreen,
          ChangeCellScreen,
          RemoveCellScreen,
        ]) {
          expect(find.byType(form), findsNothing, reason: '$key');
        }
      }
      await _release(tester, units);
      expect(units.calls, ['deleteCell(${detail.cell.id})']);
      expect(find.byType(CellScreen), findsNothing);
      for (final form in [CellFormScreen, ChangeCellScreen, RemoveCellScreen]) {
        expect(find.byType(form), findsNothing);
      }
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  }
}
