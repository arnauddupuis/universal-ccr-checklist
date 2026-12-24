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

// The screen of a cell on INVENTED units and cells held in memory
// (test/support/units_fixtures.dart, home_fixtures.dart): what it shows of
// the cell, of its warnings (with the levels left open, which only this
// screen shows) and of the days of its age limits; what it offers on an
// installed cell, a removed cell and a cell of an archived unit; how it
// puts a cell back and deletes it (through the seam of the deletions only).
// On a real database: cells_on_data_test.dart; the view model alone:
// cell_view_models_test.dart; the themes and the largest text:
// test/ui/screens_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind, Quantity, WarningLevel;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/remove_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;

/// PLAT-21. REQUIREMENTS.md, line 32.
const String _draftSentence =
    'REQUIREMENTS.md, line 32: "On a unit that I have not validated yet, '
    'the application shows a visible notice, for example "Draft, not '
    'validated: do not use it for a dive"."';

/// CELL-06, its first sentence only. REQUIREMENTS.md, line 138.
const String _kinds =
    'REQUIREMENTS.md, line 138: "Some cells are galvanic, others are solid '
    'state sensors." (this sentence only: which model supports solid state '
    'sensors is not a matter of this screen)';

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// Opens the screen of the cell [cellId] of [units].
Future<RecordingUnits> _open(
  WidgetTester tester,
  RecordingUnits units,
  int cellId,
) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    clock: _now,
  );
  unawaited(
    UnitsRoutes.openCell(tester.element(find.byType(HomeScreen)), cellId),
  );
  await tester.pumpAndSettle();
  expect(find.byType(CellScreen), findsOneWidget);
  return units;
}

/// The box of what a write said under [key].
Finder _said(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(NoticeBox));

/// A cell [id] of the unit 5 of the kind [kind].
CellView _cellOfKind(int id, CellKind kind) {
  final base = fixtureCellWith(id: id, unitId: 5, position: 1);
  return CellView(
    id: base.id,
    unitId: base.unitId,
    position: base.position,
    cellTypeId: base.cellTypeId,
    typeKey: base.typeKey,
    typeName: base.typeName,
    kind: Known(kind),
    manufactureDate: null,
    installationDate: base.installationDate,
    removalDate: null,
  );
}

void main() {
  group('the cell', () {
    for (final shown in [true, false]) {
      testWidgets('PLAT-21: a cell of a unit that is ${shown ? '' : 'not '}a '
          'draft ${shown ? 'shows' : 'does not show'} the notice TX8 in the '
          'colours of a warning, as the repository says. $_draftSentence', (
        tester,
      ) async {
        final cell = fixtureCellWith(id: 51, unitId: 5, position: 1);
        await _open(
          tester,
          fixtureCellUnits(
            cells: [
              fixtureCellDetail(
                cell,
                unit: fixtureUnitWith(id: 5, showsDraftNotice: shown),
              ),
            ],
          ),
          51,
        );
        final notice = find.byKey(const Key('cellDraftNotice'));
        expect(notice, shown ? findsOneWidget : findsNothing);
        if (shown) {
          final box = tester.widget<NoticeBox>(
            find.descendant(of: notice, matching: find.byType(NoticeBox)),
          );
          expect(box.text, _en.homeDraftNotice);
          expect(box.style, _colours.warning);
        }
      });
    }

    for (final (kind, text) in [
      (CellKind.galvanic, _en.cellKindGalvanic),
      (CellKind.solidState, _en.cellKindSolidState),
    ]) {
      testWidgets('CELL-06: a ${kind.name} cell says its kind, as its file '
          'gives it. $_kinds', (tester) async {
        await _open(
          tester,
          fixtureCellUnits(cells: [fixtureCellDetail(_cellOfKind(51, kind))]),
          51,
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('cellKind'))).data,
          text,
        );
      });
    }

    testWidgets('its position and type, its unit, and its dates as entered: '
        'a manufacture date of a month alone shows the month', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        71,
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('cellName'))).data,
        _en.homeCellLine(1, 'Fixture cell type'),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('cellUnit'))).data,
        _en.cellOfUnit(fixtureFullUnitDetail().today.unit.name),
      );
      expect(find.text(_en.cellMadeOn('2019-08')), findsOneWidget);
      expect(find.text(_en.cellInstalledOn('2020-01-01')), findsOneWidget);
      expect(find.byKey(const Key('cellRemoved')), findsNothing);
    });

    testWidgets('a type no longer shipped says so, and no kind is shown (the '
        'repository gives neither its name nor its kind)', (tester) async {
      const cell = CellView(
        id: 72,
        unitId: 5,
        position: 2,
        cellTypeId: 9,
        typeKey: 'fixture.CT-retired',
        typeName: null,
        kind: null,
        manufactureDate: null,
        installationDate: null,
        removalDate: null,
      );
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureCellDetail(cell)]),
        72,
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('cellName'))).data,
        _en.homeCellLine(2, _en.homeCellTypeNotShipped),
      );
      expect(find.byKey(const Key('cellKind')), findsNothing);
    });

    testWidgets('a cell that no longer exists says so', (tester) async {
      await _open(tester, fixtureCellUnits(), 404);
      expect(find.text(_en.commonGoneCell), findsOneWidget);
    });

    testWidgets('a cell that cannot be read says so and offers to try again', (
      tester,
    ) async {
      final units = fixtureCellUnits(cells: [fixtureFullCellDetail()])
        ..readFailure = StateError('fixture: invented');
      await _open(tester, units, 71);
      expect(find.text(_en.cellReadFailed), findsOneWidget);
      units.readFailure = null;
      await tester.tap(find.text(_en.commonTryAgain));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cellName')), findsOneWidget);
    });
  });

  group('the warnings of today', () {
    testWidgets('each warning in the colours of its level, and the level '
        'left open by a draft sheet as a neutral "not decided yet", which '
        'only the screen of a cell shows (decisions D40 (k), D44 (x))', (
      tester,
    ) async {
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        71,
      );
      final boxes = tester
          .widgetList<NoticeBox>(
            find.descendant(
              of: find.byKey(const Key('cellWarnings')),
              matching: find.byType(NoticeBox),
            ),
          )
          .toList();
      expect(
        [for (final b in boxes) b.style],
        [_colours.info, _colours.warning, _colours.critical, null],
      );
      expect(boxes.last.text, _en.cellNotDecidedYet('fixture.Q3'));
    });

    testWidgets('a cell with nothing to say shows no heading and no sentence '
        'that all is well (decision D44 (f))', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(
          cells: [
            fixtureCellDetail(fixtureCellWith(id: 51, unitId: 5, position: 1)),
          ],
        ),
        51,
      );
      expect(find.byKey(const Key('cellWarnings')), findsNothing);
      expect(find.text(_en.cellAgeHeader), findsNothing);
    });

    testWidgets('a cell types file that cannot be built: its age cannot be '
        'judged and its dates cannot be read, never "no warning" (decision '
        'D43 (n))', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(
          cells: [
            fixtureCellDetail(
              fixtureCellWith(id: 51, unitId: 5, position: 1),
              age: const CellAgeNotJudged(),
              dates: const CellDatesNotRead(),
            ),
          ],
        ),
        51,
      );
      expect(find.text(_en.cellAgeCannotBeJudgedAll), findsOneWidget);
      await scrollTo(tester, find.byKey(const Key('cellDatesNotRead')));
      expect(find.text(_en.cellDatesNotRead), findsOneWidget);
    });

    testWidgets('a change signal reads the cell again: a warning that the '
        'repository no longer gives is gone', (tester) async {
      final cell = fixtureCellWith(id: 51, unitId: 5, position: 1);
      final units = await _open(
        tester,
        fixtureCellUnits(
          cells: [
            fixtureCellDetail(
              cell,
              age: CellAgeJudged(warnings: [fixtureNoManufactureInfo(51)]),
            ),
          ],
        ),
        51,
      );
      expect(
        find.textContaining(_en.cellManufactureDateMissing),
        findsOneWidget,
      );
      units.cells = {
        51: fixtureCellDetail(
          fixtureCellWith(
            id: 51,
            unitId: 5,
            position: 1,
            manufactureDate: ManufactureDate.month(2026, 8),
          ),
        ),
      };
      units.emit(DataChange({DataArea.cells}, unitId: 5));
      await tester.pumpAndSettle();
      expect(find.textContaining(_en.cellManufactureDateMissing), findsNothing);
      expect(find.text(_en.cellMadeOn('2026-08')), findsOneWidget);
    });
  });

  group('the days of the age limits', () {
    testWidgets('each limit says which date it counts from, and each day the '
        'rules give with the word of its level, never a colour alone; a day '
        'or a level left open is said not decided, never guessed', (
      tester,
    ) async {
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        71,
      );
      final limits = find.byKey(const Key('cellAgeLimits'));
      await scrollTo(tester, limits);
      String lines(String key) => [
        for (final t in tester.widgetList<Text>(
          find.descendant(
            of: find.byKey(ValueKey('ageLimit:$key')),
            matching: find.byType(Text),
          ),
        ))
          t.data!,
      ].join(' | ');
      final info = _en.warningLevelInfo;
      final warning = _en.warningLevelWarning;
      final reached = fixtureReachedDay.format();
      final nearing = fixtureNearingDay.format();
      expect(
        lines(fixtureInstallationKey),
        '${_en.cellDatesFromInstallationEdited} | '
        '${_en.cellDatesFrom(info, nearing)} | '
        '${_en.cellDatesFrom(warning, reached)}',
      );
      expect(
        lines(fixtureManufactureKey),
        '${_en.cellDatesFromManufacture} | '
        '${_en.cellDatesLevelNotDecided(nearing)} | '
        '${_en.cellDatesDayNotDecided(warning)}',
      );
      expect(
        lines('fixture.LV-at-least'),
        '${_en.cellDatesFromInstallation} | '
        '${_en.cellDatesAtLeastFrom(warning, reached)}',
      );
      expect(
        lines('fixture.LV-low'),
        '${_en.cellDatesFromInstallation} | '
        '${_en.cellDatesUntil(_en.warningLevelCritical, nearing)}',
      );
      expect(
        lines('fixture.LV-low-every-day'),
        '${_en.cellDatesFromInstallation} | ${_en.cellDatesEveryDay(info)}',
      );
      expect(
        lines('fixture.LV-never'),
        '${_en.cellDatesFromInstallation} | ${_en.cellDatesNoDay}',
      );
      expect(
        lines('fixture.LV-no-date'),
        '${_en.cellDatesFromManufacture} | ${_en.cellDatesNoManufacture}',
      );
      expect(
        lines('fixture.LV-open'),
        '${_en.cellDatesFromInstallation} | '
        '${_en.cellNotDecidedYet('fixture.Q3')}',
      );
      expect(
        lines('fixture.LV-broken'),
        '${_en.cellDatesFromInstallation} | '
        '${_en.cellAgeCannotBeJudged(_en.cannotJudgeAgeLimit)}',
      );
      expect(
        lines('fixture.LV-far'),
        '${_en.cellDatesFromInstallation} | ${_en.cellDatesNoDay}',
      );
      expect(
        find.descendant(of: limits, matching: find.byType(NoticeBox)),
        findsNothing,
      );
    });

    testWidgets('a limit counted from the manufacture date that the diver '
        'edited carries the mark of an edited limit, as one counted from '
        'the installation date does (fault R8)', (tester) async {
      // TEST FIXTURE: one limit from the manufacture date, edited.
      final dates = CellDatesRead(
        CellAgeDates([
          AgeLimitDates(
            fixtureManufactureKey,
            Quantity.ageFromManufacture,
            AgeDated(
              from: CalendarDate(2019, 8, 28),
              limitDate: fixtureReachedDay,
              limitDateRaises: true,
              reachedFrom: AgeDayGiven(fixtureReachedDay),
              reachedLevel: AgeWarningLevel(WarningLevel.warning),
              nearingFrom: null,
              nearingLevel: null,
              editedByUser: true,
            ),
          ),
        ]),
      );
      final full = fixtureFullCellDetail();
      await _open(
        tester,
        fixtureCellUnits(
          cells: [
            CellDetail(
              cell: full.cell,
              unit: full.unit,
              age: full.age,
              dates: dates,
            ),
          ],
        ),
        71,
      );
      final limit = find.byKey(ValueKey('ageLimit:$fixtureManufactureKey'));
      await scrollTo(tester, limit);
      expect(
        [
          for (final t in tester.widgetList<Text>(
            find.descendant(of: limit, matching: find.byType(Text)),
          ))
            t.data!,
        ],
        [
          _en.cellDatesFromManufactureEdited,
          _en.cellDatesFrom(
            _en.warningLevelWarning,
            fixtureReachedDay.format(),
          ),
        ],
      );
    });
  });

  group('a removed cell', () {
    testWidgets('has no age and no dates of limits, says when it was '
        'removed, and offers to correct it, to correct its removal date, to '
        'put it back and to delete it; never to change or remove it', (
      tester,
    ) async {
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureRemovedCellDetail()]),
        77,
      );
      final notice = tester.widget<NoticeBox>(
        find.byKey(const Key('cellRemovedNotice')),
      );
      expect(notice.text, _en.cellRemovedNotice('2020-01-01'));
      expect(notice.style, isNull);
      expect(find.byKey(const Key('cellWarnings')), findsNothing);
      expect(find.byKey(const Key('cellAgeLimits')), findsNothing);
      for (final key in [
        'correctCell',
        'correctRemoval',
        'putBackCell',
        'deleteCell',
      ]) {
        await scrollTo(tester, find.byKey(Key(key)));
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.byKey(const Key('changeCell')), findsNothing);
      expect(find.byKey(const Key('removeCell')), findsNothing);
    });

    testWidgets('is told by "installed", never by a null age: a removed cell '
        'that a read gives with an age and dates still shows neither '
        '(decision D45; fault M8 of the review wave-3-review-i-cells.md)', (
      tester,
    ) async {
      final removed = fixtureRemovedCellDetail();
      // TEST FIXTURE: the age and the dates of the installed cell 71, put
      // on the removed cell 77; the repository gives none for a removed
      // cell, so only the guard of the screen keeps them off.
      final full = fixtureFullCellDetail();
      expect(full.age, isNotNull);
      expect(full.dates, isNotNull);
      final withAge = CellDetail(
        cell: removed.cell,
        unit: removed.unit,
        age: full.age,
        dates: full.dates,
      );
      expect(withAge.cell.installed, isFalse);
      await _open(tester, fixtureCellUnits(cells: [withAge]), 77);
      expect(find.byKey(const Key('cellRemovedNotice')), findsOneWidget);
      expect(find.byKey(const Key('cellWarnings')), findsNothing);
      expect(find.byKey(const Key('cellAgeLimits')), findsNothing);
      expect(find.text(_en.cellAgeHeader), findsNothing);
      expect(find.text(_en.cellDatesHeader), findsNothing);
    });

    testWidgets('"Put the cell back" asks first; kept, nothing is written; '
        'confirmed, its removal date is cleared', (tester) async {
      final units = await _open(
        tester,
        fixtureCellUnits(cells: [fixtureRemovedCellDetail()]),
        77,
      );
      await tapScrolled(tester, find.byKey(const Key('putBackCell')));
      expect(find.text(_en.cellNotRemovedQuestion), findsOneWidget);
      await tester.tap(find.byKey(const Key('keepRemoved')));
      await tester.pumpAndSettle();
      expect(units.calls, isEmpty);
      await tapScrolled(tester, find.byKey(const Key('putBackCell')));
      await tester.tap(find.byKey(const Key('confirmPutBack')));
      await tester.pumpAndSettle();
      expect(units.calls, ['clearRemovalDate(77)']);
    });

    testWidgets('"Correct the removal date" opens the removal screen of the '
        'cell', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureRemovedCellDetail()]),
        77,
      );
      await tapScrolled(tester, find.byKey(const Key('correctRemoval')));
      expect(
        tester.widget<RemoveCellScreen>(find.byType(RemoveCellScreen)).cellId,
        77,
      );
    });
  });

  group('the actions', () {
    testWidgets('an installed cell opens its correction, its change at its '
        'position and its removal; each a screen of its own', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        71,
      );
      await tapScrolled(tester, find.byKey(const Key('correctCell')));
      expect(
        tester.widget<CellFormScreen>(find.byType(CellFormScreen)).cellId,
        71,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapScrolled(tester, find.byKey(const Key('changeCell')));
      final change = tester.widget<ChangeCellScreen>(
        find.byType(ChangeCellScreen),
      );
      expect((change.unitId, change.position), (7, 1));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapScrolled(tester, find.byKey(const Key('removeCell')));
      expect(
        tester.widget<RemoveCellScreen>(find.byType(RemoveCellScreen)).cellId,
        71,
      );
    });

    testWidgets('a cell of an archived unit can be corrected only: no '
        'change, removal, return or deletion is offered (decisions D42 (e), '
        'D44 (w), D45 (i))', (tester) async {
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
        81,
      );
      expect(
        tester
            .widget<NoticeBox>(find.byKey(const Key('cellArchivedUnit')))
            .text,
        _en.cellArchivedUnitNotice,
      );
      await scrollTo(tester, find.byKey(const Key('correctCell')));
      // The end of the list is built: nothing is offered after "Correct".
      final list = tester.state<ScrollableState>(find.byType(Scrollable).first);
      list.position.jumpTo(list.position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('correctCell')), findsOneWidget);
      for (final key in [
        'changeCell',
        'removeCell',
        'putBackCell',
        'deleteCell',
      ]) {
        expect(find.byKey(Key(key)), findsNothing, reason: key);
      }
    });

    testWidgets('"Delete the cell" asks first, with no default button and no '
        'red; keep, a touch outside and back delete nothing', (tester) async {
      final units = await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        71,
      );
      await tapScrolled(tester, find.byKey(const Key('deleteCell')));
      expect(find.text(_en.cellDeleteQuestion), findsOneWidget);
      expect(find.text(_en.cellDeleteIrreversible), findsOneWidget);
      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(of: dialog, matching: find.byType(FilledButton)),
        findsNothing,
      );
      for (final button in tester.widgetList<OutlinedButton>(
        find.descendant(of: dialog, matching: find.byType(OutlinedButton)),
      )) {
        expect(button.style, isNull);
        expect(button.autofocus, isFalse);
      }
      await tester.tap(find.byKey(const Key('keepCell')));
      await tester.pumpAndSettle();
      await tapScrolled(tester, find.byKey(const Key('deleteCell')));
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      await tapScrolled(tester, find.byKey(const Key('deleteCell')));
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(CellScreen), findsOneWidget);
      expect(units.calls, isEmpty);
    });

    testWidgets('confirmed, the cell is deleted through the seam of the '
        'deletions, and its screen is left', (tester) async {
      final units = await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        71,
      );
      await tapScrolled(tester, find.byKey(const Key('deleteCell')));
      await tester.tap(find.byKey(const Key('confirmDeleteCell')));
      await tester.pumpAndSettle();
      // RepositoryDeletions of lib/app.dart: the fake hears the deletion.
      expect(units.calls, ['deleteCell(71)']);
      expect(find.byType(CellScreen), findsNothing);
    });

    for (final (refusal, text) in [
      (DiverRefusal.valuesPointToCell, _en.refusalValuesPointToCellDelete),
      (DiverRefusal.runInProgress, _en.refusalRunInProgress),
    ]) {
      testWidgets('a deletion refused for ${refusal.name} says the sentence '
          'of a deletion under the button, neutral, and the screen stays', (
        tester,
      ) async {
        final units = fixtureCellUnits(cells: [fixtureFullCellDetail()])
          ..writeFailure = DiverRefusedException(refusal);
        await _open(tester, units, 71);
        await tapScrolled(tester, find.byKey(const Key('deleteCell')));
        await tester.tap(find.byKey(const Key('confirmDeleteCell')));
        await tester.pumpAndSettle();
        await scrollTo(tester, _said('deleteCellOutcome'));
        final box = tester.widget<NoticeBox>(_said('deleteCellOutcome'));
        expect(box.text, text);
        expect(box.style, isNull);
        expect(find.byType(CellScreen), findsOneWidget);
      });
    }

    testWidgets('"Delete the cell" stands 24 dp below the button above it, '
        'under the line that keeps it for a cell entered by mistake (rule '
        'R1.5; decision D44 (ac))', (tester) async {
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        71,
      );
      await scrollTo(tester, find.byKey(const Key('deleteCell')));
      expect(find.text(_en.cellDeleteOnlyMistake), findsOneWidget);
      final above = tester.getRect(
        find.descendant(
          of: find.byKey(const Key('removeCell')),
          matching: find.byType(OutlinedButton),
        ),
      );
      final delete = tester.getRect(
        find.descendant(
          of: find.byKey(const Key('deleteCell')),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(delete.top - above.bottom, greaterThanOrEqualTo(24));
    });
  });
}
