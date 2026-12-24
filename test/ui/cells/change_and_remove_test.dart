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

// The change of a cell and the removal of a cell (or the correction of its
// removal date), on INVENTED units and cells held in memory
// (test/support/units_fixtures.dart): the date of the change is today by
// default and can be typed, one write for one position, the refusals said
// in place, and the diver back on the unit once the change is kept. On a
// real database: cells_on_data_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/remove_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart' show fixtureNothing;
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// CHK-17. REQUIREMENTS.md, line 179.
const String _changedNow =
    'REQUIREMENTS.md, line 179: "Utility: the user need to have the ability '
    'to tell the application that it changed the O2 cells (this sets the '
    'change date to now)."';

/// CHK-18. REQUIREMENTS.md, line 179.
const String _approximate =
    'REQUIREMENTS.md, line 179: "If no information are available, the user '
    'need to be able to input an approximate date for the last change '
    'date."';

/// CELL-19. REQUIREMENTS.md, line 132.
const String _oneByOne =
    'REQUIREMENTS.md, line 132: "Cells are changed one by one: we are not '
    'supposed to change all cells at the same time."';

/// PLAT-21. REQUIREMENTS.md, line 32.
const String _draft =
    'REQUIREMENTS.md, line 32: "On a unit that I have not validated yet, '
    'the application shows a visible notice, for example "Draft, not '
    'validated: do not use it for a dive"."';

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURE: today, the day of [_now].
final CalendarDate _today = CalendarDate(2026, 12, 7);

/// Opens [open] on [units] from the home screen.
Future<RecordingUnits> _open(
  WidgetTester tester,
  RecordingUnits units,
  Future<void> Function(BuildContext context) open,
) async {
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

/// The text of the field [key].
String _text(WidgetTester tester, String key) =>
    tester.widget<TextField>(_input(key)).controller!.text;

/// What the write said under [key].
NoticeBox _said(WidgetTester tester, String key) => tester.widget<NoticeBox>(
  find.descendant(of: find.byKey(Key(key)), matching: find.byType(NoticeBox)),
);

/// TEST FIXTURE: the unit 5 of 3 cells, each position holding a cell
/// installed on an invented day (51, 52, 53), archived when asked, its
/// sheets not validated when [draft].
UnitDetail _unit5({bool archived = false, bool draft = false}) {
  final unit = fixtureUnitWith(
    id: 5,
    name: 'Fixture unit five',
    archivedOn: archived ? CalendarDate(2026, 11, 2) : null,
    showsDraftNotice: draft,
  );
  return fixtureUnitDetail(
    unit,
    positions: [
      for (var p = 1; p <= 3; p++)
        PositionToday(p, [
          CellToday(
            fixtureCellWith(
              id: 50 + p,
              unitId: 5,
              position: p,
              installationDate: CalendarDate(2025, 1, p),
            ),
            fixtureNothing(),
            null,
          ),
        ]),
    ],
  );
}

/// The change offers nothing: the whole list is built (it is short), and
/// holds neither the cell in place, nor the date, nor the button.
void _expectNothingOffered(WidgetTester tester) {
  final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
  expect(list.position.maxScrollExtent, 0);
  for (final key in ['changeExplanation', 'changeDate', 'confirmChangeCell']) {
    expect(find.byKey(Key(key)), findsNothing, reason: key);
  }
  expect(find.textContaining(_en.cellInPlace), findsNothing);
}

void main() {
  group('the change of a cell', () {
    testWidgets('PLAT-21 on the change of a cell: the draft notice of its '
        'unit is shown when the repository says so, and not on a unit whose '
        'sheets are sealed (review of the gate of M4, review-b.md, finding '
        '1). $_draft', (tester) async {
      for (final draft in [true, false]) {
        expect(_unit5(draft: draft).today.unit.showsDraftNotice, draft);
        await _open(
          tester,
          fixtureCellUnits(units: [_unit5(draft: draft)]),
          (c) => UnitsRoutes.openChangeCell(c, 5, 2),
        );
        expect(find.byType(ChangeCellScreen), findsOneWidget);
        expect(find.byKey(const Key('changeUnit')), findsOneWidget);
        expect(
          find.byKey(const Key('changeDraftNotice')),
          draft ? findsOneWidget : findsNothing,
          reason: 'draft $draft',
        );
      }
    });

    testWidgets('CHK-17: the date of the change is today, and one touch '
        'records the change on that day. $_changedNow', (tester) async {
      final units = await _open(
        tester,
        fixtureCellUnits(units: [_unit5()]),
        (c) => UnitsRoutes.openChangeCell(c, 5, 2),
      );
      await scrollTo(tester, _input('changeDate'));
      expect(_text(tester, 'changeDate'), _today.format());
      await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
      expect(units.changedCells.single.date, _today);
    });

    testWidgets('CELL-19: the change writes one change, for its one position '
        'only; no action of the screen changes several cells. $_oneByOne', (
      tester,
    ) async {
      final units = await _open(
        tester,
        fixtureCellUnits(units: [_unit5()]),
        (c) => UnitsRoutes.openChangeCell(c, 5, 2),
      );
      expect(find.byKey(const ValueKey('inPlace:52')), findsOneWidget);
      expect(find.byKey(const ValueKey('inPlace:51')), findsNothing);
      expect(find.byKey(const ValueKey('inPlace:53')), findsNothing);
      await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
      expect(units.changedCells, [
        (
          unitId: 5,
          position: 2,
          cellTypeId: 1,
          date: _today,
          manufactureDate: null,
        ),
      ]);
      expect(units.calls, ['changeCell(5, 2, ${_today.format()})']);
    });

    testWidgets('CHK-18: another past date of the change is typed, and the '
        'manufacture date of the new cell beside it. $_approximate', (
      tester,
    ) async {
      final units = await _open(
        tester,
        fixtureCellUnits(units: [_unit5()]),
        (c) => UnitsRoutes.openChangeCell(c, 5, 2),
      );
      // TEST FIXTURE: an invented past date and month.
      await typeScrolled(tester, _input('changeDate'), '2025-06-15');
      await typeScrolled(tester, _input('changeMade'), '2025-03');
      await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
      expect(units.changedCells.single.date, CalendarDate(2025, 6, 15));
      expect(
        units.changedCells.single.manufactureDate,
        ManufactureDate.month(2025, 3),
      );
    });

    testWidgets('it says what it records, and proposes the type of the cell '
        'in place (decisions D40 (e), D44 (ab))', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(units: [_unit5()]),
        (c) => UnitsRoutes.openChangeCell(c, 5, 2),
      );
      expect(find.text(_en.cellChangeExplanation), findsOneWidget);
      expect(
        tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue,
        1,
      );
    });

    testWidgets('a day after today, or before the installation of the cell '
        'in place, is refused by the date field, and nothing is written', (
      tester,
    ) async {
      final units = await _open(
        tester,
        fixtureCellUnits(units: [_unit5()]),
        (c) => UnitsRoutes.openChangeCell(c, 5, 2),
      );
      await typeScrolled(tester, _input('changeDate'), '2026-12-08');
      await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
      expect(find.text(_en.cellDateErrorAfterToday), findsOneWidget);
      await typeScrolled(tester, _input('changeDate'), '2025-01-01');
      await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
      expect(find.text(_en.cellDateErrorBefore('2025-01-02')), findsOneWidget);
      expect(units.changedCells, isEmpty);
    });

    testWidgets('a refusal is said under the button, neutral; the screen '
        'stays', (tester) async {
      final units = fixtureCellUnits(
        units: [_unit5()],
      )..writeFailure = const DiverRefusedException(DiverRefusal.runInProgress);
      await _open(tester, units, (c) => UnitsRoutes.openChangeCell(c, 5, 2));
      await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
      final box = _said(tester, 'changeOutcome');
      expect(box.text, _en.refusalRunInProgress);
      expect(box.style, isNull);
      expect(find.byType(ChangeCellScreen), findsOneWidget);
    });

    testWidgets('kept, the diver is back on the unit, also when the change '
        'was opened from the screen of the cell (decision D44 (ab))', (
      tester,
    ) async {
      final unit = _unit5();
      final units = fixtureCellUnits(
        units: [unit],
        cells: [
          fixtureCellDetail(
            unit.today.positions[1].cells.single.cell,
            unit: unit.today.unit,
          ),
        ],
      );
      await _open(tester, units, (c) => AppNavigation.openUnit(c, 5));
      await tapScrolled(tester, find.byKey(const ValueKey('cell:52')));
      expect(find.byType(CellScreen), findsOneWidget);
      await tapScrolled(tester, find.byKey(const Key('changeCell')));
      expect(find.byType(ChangeCellScreen), findsOneWidget);
      await tapScrolled(tester, find.byKey(const Key('confirmChangeCell')));
      expect(find.byType(UnitScreen), findsOneWidget);
      expect(find.byType(CellScreen), findsNothing);
      expect(find.byType(ChangeCellScreen), findsNothing);
    });

    testWidgets('on an archived unit it says so and offers nothing: no cell '
        'in place, no date, no button (decision D42 (e))', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(units: [_unit5(archived: true)]),
        (c) => UnitsRoutes.openChangeCell(c, 5, 2),
      );
      expect(find.byKey(const Key('changeArchived')), findsOneWidget);
      _expectNothingOffered(tester);
    });

    testWidgets('at a position with no cell it says so and offers nothing', (
      tester,
    ) async {
      final empty = fixtureUnitDetail(fixtureUnitWith(id: 6));
      await _open(
        tester,
        fixtureCellUnits(units: [empty]),
        (c) => UnitsRoutes.openChangeCell(c, 6, 1),
      );
      expect(find.byKey(const Key('changeNoCell')), findsOneWidget);
      _expectNothingOffered(tester);
    });

    testWidgets('back with a date typed asks first (decision D44 (z))', (
      tester,
    ) async {
      await _open(
        tester,
        fixtureCellUnits(units: [_unit5()]),
        (c) => UnitsRoutes.openChangeCell(c, 5, 2),
      );
      await typeScrolled(tester, _input('changeDate'), '2025-06-15');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(_en.unitFormLeaveQuestion), findsOneWidget);
    });
  });

  group('the removal of a cell', () {
    testWidgets('PLAT-21 on the removal of a cell: the draft notice of its '
        'unit is shown, as on the screen of the cell and its other forms, '
        'and only when the repository says so (decision D56 (h); the review '
        'wave-3-review-i-cells.md, R3). $_draft', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        (c) => UnitsRoutes.openRemoveCell(c, 71),
      );
      // The unit 7 is not validated: its summary says to show the notice.
      expect(fixtureFullCellDetail().unit.showsDraftNotice, isTrue);
      expect(find.byKey(const Key('removeDraftNotice')), findsOneWidget);
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureRemovedCellDetail()]),
        (c) => UnitsRoutes.openRemoveCell(c, 77),
      );
      expect(find.byKey(const Key('removeDraftNotice')), findsOneWidget);
      final sealed = fixtureCellDetail(
        fixtureCellWith(id: 51, unitId: 5, position: 1),
        unit: fixtureUnitWith(id: 5),
      );
      expect(sealed.unit.showsDraftNotice, isFalse);
      await _open(
        tester,
        fixtureCellUnits(cells: [sealed]),
        (c) => UnitsRoutes.openRemoveCell(c, 51),
      );
      expect(find.byType(RemoveCellScreen), findsOneWidget);
      expect(find.byKey(const Key('removeDraftNotice')), findsNothing);
    });

    testWidgets('an installed cell is removed on today by default, with no '
        'cell in its place; the screen says so and goes back', (tester) async {
      final units = await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        (c) => UnitsRoutes.openRemoveCell(c, 71),
      );
      expect(find.text(_en.cellRemoveExplanation), findsOneWidget);
      expect(_text(tester, 'removalDate'), _today.format());
      await tapScrolled(tester, find.byKey(const Key('saveRemoval')));
      expect(units.calls, ['setRemovalDate(71, ${_today.format()})']);
      expect(find.byType(RemoveCellScreen), findsNothing);
    });

    testWidgets('a removed cell has its removal date corrected: the screen '
        'starts on it and saves the date typed', (tester) async {
      final units = await _open(
        tester,
        fixtureCellUnits(cells: [fixtureRemovedCellDetail()]),
        (c) => UnitsRoutes.openRemoveCell(c, 77),
      );
      expect(find.text(_en.cellCorrectRemoval), findsOneWidget);
      expect(find.text(_en.cellRemoveExplanation), findsNothing);
      expect(_text(tester, 'removalDate'), '2020-01-01');
      await typeScrolled(tester, _input('removalDate'), '2020-02-03');
      await tapScrolled(tester, find.byKey(const Key('saveRemoval')));
      expect(units.calls, ['setRemovalDate(77, 2020-02-03)']);
    });

    testWidgets('a date before the installation of the cell is refused by '
        'the field; a refusal of the repository is said, neutral', (
      tester,
    ) async {
      final units = await _open(
        tester,
        fixtureCellUnits(cells: [fixtureRemovedCellDetail()])
          ..writeFailure = const DiverRefusedException(
            DiverRefusal.cellsOverlap,
          ),
        (c) => UnitsRoutes.openRemoveCell(c, 77),
      );
      await typeScrolled(tester, _input('removalDate'), '2018-01-01');
      await tapScrolled(tester, find.byKey(const Key('saveRemoval')));
      expect(find.text(_en.cellDateErrorBefore('2018-03-04')), findsOneWidget);
      expect(units.calls, isEmpty);
      await typeScrolled(tester, _input('removalDate'), '2019-01-01');
      await tapScrolled(tester, find.byKey(const Key('saveRemoval')));
      final box = _said(tester, 'removalOutcome');
      expect(box.text, _en.refusalCellsOverlap);
      expect(box.style, isNull);
    });

    testWidgets('an installed cell of an archived unit is not removed: the '
        'screen says so and offers nothing (decision D44 (w))', (tester) async {
      final unit = fixtureArchivedUnitDetail();
      await _open(
        tester,
        fixtureCellUnits(
          cells: [
            fixtureCellDetail(
              unit.today.positions.first.cells.single.cell,
              unit: unit.today.unit,
            ),
          ],
        ),
        (c) => UnitsRoutes.openRemoveCell(c, 81),
      );
      expect(find.byKey(const Key('removeArchived')), findsOneWidget);
      expect(find.byKey(const Key('saveRemoval')), findsNothing);
    });
  });
}
