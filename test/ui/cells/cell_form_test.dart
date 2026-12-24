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

// The one form of a cell, new or corrected (decision D44 (ad)), on INVENTED
// units, cells and cell types held in memory (test/support/
// units_fixtures.dart): its fields, what it sends, what it refuses itself,
// the number of recorded checklists said before a corrected installation
// date is saved, and the question before input that is not saved is left.
// On a real database: cells_on_data_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// CELL-02. REQUIREMENTS.md, line 135.
const String _bothDates =
    'REQUIREMENTS.md, line 135: "A cell records its manufacture date as '
    'well as its installation date."';

/// CELL-22. REQUIREMENTS.md, line 135.
const String _monthOnly =
    'REQUIREMENTS.md, line 135: "On my cells the manufacture date is just a '
    'year and a month, with no day (for example `2026-08`)."';

/// CHK-18. REQUIREMENTS.md, line 179.
const String _approximate =
    'REQUIREMENTS.md, line 179: "If no information are available, the user '
    'need to be able to input an approximate date for the last change '
    'date."';

/// PLAT-21. REQUIREMENTS.md, line 32.
const String _draft =
    'REQUIREMENTS.md, line 32: "On a unit that I have not validated yet, '
    'the application shows a visible notice, for example "Draft, not '
    'validated: do not use it for a dive"."';

/// CELL-06, the rest of its sentence, as Arnaud's answer R9 decides it
/// (docs/step-7/questions-for-arnaud.md, line 326: "a) yes. b) a
/// warning."). REQUIREMENTS.md, line 138.
const String _cell06Rest =
    'REQUIREMENTS.md, line 138: "The only CCR model on our list that '
    'officially supports solid state sensors is the Halcyon Symbios. Mixing '
    'them on a rEvo (2 solid state sensors and 3 galvanic) is an unsupported '
    'modification of the rEvo."';

/// CELL-06, its first sentence only. REQUIREMENTS.md, line 138.
const String _kinds =
    'REQUIREMENTS.md, line 138: "Some cells are galvanic, others are solid '
    'state sensors." (this sentence only)';

/// CELL-20, the part "does not move to another unit". REQUIREMENTS.md,
/// line 133.
const String _noMove =
    'REQUIREMENTS.md, line 133: "A cell does not change position and does '
    'not move to another unit, not in the first version (technically '
    'possible but highly unlikely)." (the part "does not move to another '
    'unit": the form offers no unit)';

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

/// The unit 5 of 3 cells, its position 1 holding nothing; its sheets not
/// validated when [draft].
UnitDetail _unit5({bool archived = false, bool draft = false}) =>
    fixtureUnitDetail(
      fixtureUnitWith(
        id: 5,
        name: 'Fixture unit five',
        archivedOn: archived ? CalendarDate(2026, 11, 2) : null,
        showsDraftNotice: draft,
      ),
    );

/// The cell 51 at position 2 of the unit 5.
CellDetail _cell51({
  CalendarDate? installed,
  ManufactureDate? made,
  bool archived = false,
  bool draft = false,
}) => fixtureCellDetail(
  fixtureCellWith(
    id: 51,
    unitId: 5,
    position: 2,
    manufactureDate: made,
    installationDate: installed,
  ),
  unit: fixtureUnitWith(
    id: 5,
    name: 'Fixture unit five',
    archivedOn: archived ? CalendarDate(2026, 11, 2) : null,
    showsDraftNotice: draft,
  ),
);

Future<void> _openNew(WidgetTester tester, RecordingUnits units) =>
    _open(tester, units, (c) => UnitsRoutes.openNewCell(c, 5, 1));

Future<void> _openEdit(WidgetTester tester, RecordingUnits units) =>
    _open(tester, units, (c) => UnitsRoutes.openCellEdit(c, 51));

void main() {
  for (final (form, open) in <(String, Future<void> Function(BuildContext))>[
    ('a new cell', (c) => UnitsRoutes.openNewCell(c, 5, 1)),
    ('a cell corrected', (c) => UnitsRoutes.openCellEdit(c, 51)),
  ]) {
    testWidgets('PLAT-21 on the form of $form: the draft notice of its unit '
        'is shown when the repository says so, and not on a unit whose '
        'sheets are sealed (review of the gate of M4, review-b.md, finding '
        '1). $_draft', (tester) async {
      for (final draft in [true, false]) {
        expect(_unit5(draft: draft).today.unit.showsDraftNotice, draft);
        expect(_cell51(draft: draft).unit.showsDraftNotice, draft);
        await _open(
          tester,
          fixtureCellUnits(
            units: [_unit5(draft: draft)],
            cells: [_cell51(draft: draft)],
          ),
          open,
        );
        expect(find.byType(CellFormScreen), findsOneWidget);
        expect(find.byKey(const Key('cellFormUnit')), findsOneWidget);
        expect(
          find.byKey(const Key('cellFormDraftNotice')),
          draft ? findsOneWidget : findsNothing,
          reason: 'draft $draft',
        );
      }
    });
  }

  group('a new cell', () {
    testWidgets('CELL-02 and CELL-22: the form has a manufacture date and an '
        'installation date; "2026-08" is saved as a month with no day, '
        'beside the installation date. $_bothDates $_monthOnly', (
      tester,
    ) async {
      final units = fixtureCellUnits(units: [_unit5()]);
      await _openNew(tester, units);
      expect(find.text(_en.cellManufactureLabel), findsOneWidget);
      expect(find.text(_en.cellInstallationLabel), findsOneWidget);
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await typeScrolled(tester, _input('cellMade'), '2026-08');
      await typeScrolled(tester, _input('cellInstalled'), '2026-09-01');
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(units.addedCells, [
        NewCell(
          unitId: 5,
          cellTypeId: 1,
          position: 1,
          manufactureDate: ManufactureDate.month(2026, 8),
          installationDate: CalendarDate(2026, 9, 1),
        ),
      ]);
      expect(units.addedCells.single.manufactureDate!.day, isNull);
      expect(find.byType(CellFormScreen), findsNothing);
    });

    testWidgets('CHK-18: a past installation date is typed as a date and '
        'saved as typed, with no mark of an approximate date (decision D40 '
        '(j)). $_approximate', (tester) async {
      final units = fixtureCellUnits(units: [_unit5()]);
      await _openNew(tester, units);
      // TEST FIXTURE: an invented past date.
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await typeScrolled(tester, _input('cellInstalled'), '2024-03-01');
      expect(find.byType(Checkbox), findsNothing);
      expect(find.byType(Switch), findsNothing);
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(
        units.addedCells.single.installationDate,
        CalendarDate(2024, 3, 1),
      );
      expect(units.addedCells.single.manufactureDate, isNull);
    });

    testWidgets('CELL-06: the cell types are offered each with its kind as '
        'its file gives it, galvanic or solid state, or not decided yet. '
        '$_kinds', (tester) async {
      await _openNew(tester, fixtureCellUnits(units: [_unit5()]));
      for (final (key, name, kind) in [
        ('fixture.CT', 'Fixture cell type', _en.cellKindGalvanic),
        ('fixture.CT-solid', 'Fixture solid type', _en.cellKindSolidState),
        ('fixture.CT-open', _en.homeNameNotDecided, _en.cellKindNotDecided),
      ]) {
        final tile = find.byKey(ValueKey('type:$key'));
        await scrollTo(tester, tile);
        expect(
          find.descendant(of: tile, matching: find.text(name)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: tile, matching: find.text(kind)),
          findsOneWidget,
        );
      }
    });

    testWidgets('a type named in the words of its kind shows them once', (
      tester,
    ) async {
      final units = fixtureCellUnits(units: [_unit5()])
        ..cellTypes = [
          CellTypeChoice(
            id: 4,
            typeKey: 'fixture.CT-named',
            // TEST FIXTURE: a name that says the kind in the same words.
            name: Known(LocalizedText({'en': _en.cellKindGalvanic})),
            kind: const Known(CellKind.galvanic),
          ),
        ];
      await _openNew(tester, units);
      final tile = find.byKey(const ValueKey('type:fixture.CT-named'));
      expect(
        find.descendant(of: tile, matching: find.text(_en.cellKindGalvanic)),
        findsOneWidget,
      );
    });

    testWidgets('CELL-06, decided by Arnaud\'s answer R9 (a), "a) yes": '
        'every cell type that the repository offers is offered on a unit, '
        'whatever its model. The warning of R9 (b), "b) a warning", is '
        'proven in solid_state_warning_test.dart. $_cell06Rest', (
      tester,
    ) async {
      await _openNew(tester, fixtureCellUnits(units: [_unit5()]));
      final shown = [
        for (final tile in tester.widgetList<RadioListTile<int>>(
          find.byType(RadioListTile<int>),
        ))
          tile.value,
      ];
      expect(shown, [for (final t in fixtureCellTypes()) t.id]);
    });

    testWidgets('no type is selected at the start (decision D44 (ab)); '
        'saving with none says so under the types and writes nothing', (
      tester,
    ) async {
      final units = fixtureCellUnits(units: [_unit5()]);
      await _openNew(tester, units);
      expect(
        tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue,
        isNull,
      );
      expect(find.text(_en.cellPositionLine(1)), findsOneWidget);
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(find.text(_en.cellChooseType), findsOneWidget);
      expect(units.addedCells, isEmpty);
    });

    testWidgets('both dates are empty at the start (decision D44 (ab))', (
      tester,
    ) async {
      await _openNew(tester, fixtureCellUnits(units: [_unit5()]));
      expect(tester.widget<TextField>(_input('cellMade')).controller!.text, '');
      await scrollTo(tester, _input('cellInstalled'));
      expect(
        tester.widget<TextField>(_input('cellInstalled')).controller!.text,
        '',
      );
    });

    testWidgets('a day after today is refused by the installation field, and '
        'its calendar ends on today (decision D43 (s))', (tester) async {
      final units = fixtureCellUnits(units: [_unit5()]);
      await _openNew(tester, units);
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await typeScrolled(tester, _input('cellInstalled'), '2026-12-08');
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(find.text(_en.cellDateErrorAfterToday), findsOneWidget);
      expect(units.addedCells, isEmpty);
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('cellInstalled')),
          matching: find.byTooltip(
            _en.cellDateCalendar(_en.cellInstallationLabel),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final picker = tester.widget<CalendarDatePicker>(
        find.byType(CalendarDatePicker),
      );
      expect(CalendarDate.fromDateTime(picker.lastDate), _today);
    });

    testWidgets('a month after the month of today is refused by the '
        'manufacture field (decision D43 (s))', (tester) async {
      final units = fixtureCellUnits(units: [_unit5()]);
      await _openNew(tester, units);
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await typeScrolled(tester, _input('cellMade'), '2027-01');
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(find.text(_en.cellDateErrorAfterToday), findsOneWidget);
      expect(units.addedCells, isEmpty);
    });

    testWidgets('a manufacture date after the installation date is refused '
        'by the form, said under the manufacture date (decision D44 (aa))', (
      tester,
    ) async {
      final units = fixtureCellUnits(units: [_unit5()]);
      await _openNew(tester, units);
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await typeScrolled(tester, _input('cellMade'), '2026-09');
      await typeScrolled(tester, _input('cellInstalled'), '2026-08-01');
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(find.text(_en.cellManufactureAfterInstallation), findsOneWidget);
      expect(units.addedCells, isEmpty);
    });

    testWidgets('a refusal is said under the button, in a neutral box, and '
        'the form stays', (tester) async {
      final units = fixtureCellUnits(units: [_unit5()])
        ..writeFailure = const DiverRefusedException(
          DiverRefusal.secondInstalledCell,
        );
      await _openNew(tester, units);
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      final box = tester.widget<NoticeBox>(
        find.descendant(
          of: find.byKey(const Key('saveCellOutcome')),
          matching: find.byType(NoticeBox),
        ),
      );
      expect(box.text, _en.refusalSecondInstalledCell);
      expect(box.style, isNull);
      expect(find.byType(CellFormScreen), findsOneWidget);
    });

    testWidgets('on an archived unit no cell is entered: the form says so '
        'and offers nothing (decision D44 (w))', (tester) async {
      await _openNew(tester, fixtureCellUnits(units: [_unit5(archived: true)]));
      expect(find.byKey(const Key('cellFormArchived')), findsOneWidget);
      expect(find.byKey(const Key('saveCell')), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('back with input not saved asks first; "Back to the form" '
        'stays, "Leave without saving" leaves; nothing typed leaves at once '
        '(decision D44 (z))', (tester) async {
      await _openNew(tester, fixtureCellUnits(units: [_unit5()]));
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(CellFormScreen), findsNothing);

      unawaited(
        UnitsRoutes.openNewCell(tester.element(find.byType(HomeScreen)), 5, 1),
      );
      await tester.pumpAndSettle();
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(_en.unitFormLeaveQuestion), findsOneWidget);
      await tester.tap(find.byKey(const Key('formStay')));
      await tester.pumpAndSettle();
      expect(find.byType(CellFormScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('formLeave')));
      await tester.pumpAndSettle();
      expect(find.byType(CellFormScreen), findsNothing);
    });

    testWidgets('saved from the screen of the unit, the diver is back on it', (
      tester,
    ) async {
      final units = fixtureCellUnits(units: [_unit5()]);
      await _open(tester, units, (c) => AppNavigation.openUnit(c, 5));
      await tapScrolled(tester, find.byKey(const ValueKey('enterCell:1')));
      expect(find.byType(CellFormScreen), findsOneWidget);
      await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(find.byType(UnitScreen), findsOneWidget);
      expect(units.addedCells.single.position, 1);
    });
  });

  group('a corrected cell', () {
    testWidgets('CELL-20: the form shows the unit of the cell and offers no '
        'other unit; the position is chosen among the positions of the '
        'unit. $_noMove', (tester) async {
      final units = fixtureCellUnits(cells: [_cell51()]);
      await _openEdit(tester, units);
      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(const Key('cellFormUnit')),
                matching: find.byType(Text),
              ),
            )
            .data,
        _en.cellOfUnit('Fixture unit five'),
      );
      expect(find.text('Fixture unit five'), findsNothing);
      for (final p in [1, 2, 3]) {
        expect(find.byKey(ValueKey('position:$p')), findsOneWidget);
      }
      await tapScrolled(tester, find.byKey(const ValueKey('position:3')));
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(units.correctedCells.single.position, 3);
      expect(units.correctedCells.single.cellId, 51);
    });

    testWidgets('a position correction refused because recorded values '
        'point to the cell says why, neutral (decisions D40 (f), D43 (r))', (
      tester,
    ) async {
      final units = fixtureCellUnits(cells: [_cell51()])
        ..writeFailure = const DiverRefusedException(
          DiverRefusal.valuesPointToCell,
        );
      await _openEdit(tester, units);
      await tapScrolled(tester, find.byKey(const ValueKey('position:3')));
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      final box = tester.widget<NoticeBox>(
        find.descendant(
          of: find.byKey(const Key('saveCellOutcome')),
          matching: find.byType(NoticeBox),
        ),
      );
      expect(box.text, _en.refusalValuesPointToCell);
      expect(box.style, isNull);
    });

    testWidgets('its type, position and dates as read; a type no longer '
        'offered stays as its own choice', (tester) async {
      final units = fixtureCellUnits(
        cells: [
          _cell51(
            installed: CalendarDate(2025, 1, 1),
            made: ManufactureDate.month(2024, 6),
          ),
        ],
      )..cellTypes = [fixtureCellTypes()[1]];
      await _openEdit(tester, units);
      expect(
        tester
            .widget<RadioGroup<int>>(
              find.ancestor(
                of: find.byKey(const ValueKey('type:fixture.CT')),
                matching: find.byType(RadioGroup<int>),
              ),
            )
            .groupValue,
        1,
      );
      expect(
        tester.widget<TextField>(_input('cellMade')).controller!.text,
        '2024-06',
      );
      await scrollTo(tester, _input('cellInstalled'));
      expect(
        tester.widget<TextField>(_input('cellInstalled')).controller!.text,
        '2025-01-01',
      );
    });

    testWidgets('a corrected installation date with recorded checklists '
        'before it says their number first (decisions D40 (g), D44 (y)): '
        'back to the form writes nothing, "Save the new date" saves', (
      tester,
    ) async {
      final units = fixtureCellUnits(
        cells: [_cell51(installed: CalendarDate(2025, 1, 1))],
      )..recordedBefore = 2;
      await _openEdit(tester, units);
      await typeScrolled(tester, _input('cellInstalled'), '2025-03-01');
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(
        find.text(_en.cellRecordedBefore(2, '2025-03-01')),
        findsOneWidget,
      );
      expect(find.text(_en.cellRecordsUnchanged), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(FilledButton),
        ),
        findsNothing,
      );
      await tester.tap(find.byKey(const Key('backToCellForm')));
      await tester.pumpAndSettle();
      expect(units.correctedCells, isEmpty);
      expect(find.byType(CellFormScreen), findsOneWidget);

      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      await tester.tap(find.byKey(const Key('saveNewDate')));
      await tester.pumpAndSettle();
      expect(
        units.correctedCells.single.installationDate,
        CalendarDate(2025, 3, 1),
      );
      expect(units.countsAsked, [
        (51, CalendarDate(2025, 3, 1)),
        (51, CalendarDate(2025, 3, 1)),
      ]);
      expect(find.byType(CellFormScreen), findsNothing);
    });

    testWidgets('with no recorded checklist before the new date, nothing is '
        'said and the date is saved (decision D44 (y))', (tester) async {
      final units = fixtureCellUnits(
        cells: [_cell51(installed: CalendarDate(2025, 1, 1))],
      );
      await _openEdit(tester, units);
      await typeScrolled(tester, _input('cellInstalled'), '2025-03-01');
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        units.correctedCells.single.installationDate,
        CalendarDate(2025, 3, 1),
      );
    });

    testWidgets('a cell of an archived unit: its dates only; its type and '
        'position are shown, not offered (decision D44 (w))', (tester) async {
      final units = fixtureCellUnits(cells: [_cell51(archived: true)]);
      await _openEdit(tester, units);
      expect(find.byKey(const Key('cellFormArchived')), findsOneWidget);
      expect(find.byType(RadioListTile<int>), findsNothing);
      expect(find.text(_en.cellPositionLine(2)), findsOneWidget);
      await typeScrolled(tester, _input('cellMade'), '2020-02');
      await tapScrolled(tester, find.byKey(const Key('saveCell')));
      expect(units.correctedCells, [
        (
          cellId: 51,
          cellTypeId: 1,
          position: 2,
          manufactureDate: ManufactureDate.month(2020, 2),
          installationDate: null,
        ),
      ]);
    });
  });
}
