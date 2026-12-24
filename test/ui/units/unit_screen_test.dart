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

// The screen of a unit on INVENTED units and cells held in memory
// (test/support/units_fixtures.dart, home_fixtures.dart): what it shows of
// the unit, of its cells by position and of its removed cells, what it
// offers on a unit that is archived or has records, how it archives,
// brings back and deletes (through the seam of the deletions only), and
// when it reads again. On a real database: units_on_data_test.dart; the
// view model alone: unit_view_model_test.dart; the themes and the largest
// text: test/ui/screens_test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_edit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_view_model.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;

/// PLAT-21. REQUIREMENTS.md, line 32: "On a unit that I have not validated
/// yet, the application shows a visible notice, for example "Draft, not
/// validated: do not use it for a dive"."
const String _draftSentence =
    'On a unit that I have not validated yet, the application shows a '
    'visible notice, for example "Draft, not validated: do not use it for a '
    'dive".';

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// Opens the screen of the unit [unitId] of [units].
Future<RecordingUnits> _open(
  WidgetTester tester,
  RecordingUnits units,
  int unitId, {
  RecordingLog? log,
  DateTime Function()? clock,
}) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    log: log,
    clock: clock ?? _now,
  );
  unawaited(
    AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
  );
  await tester.pumpAndSettle();
  expect(find.byType(UnitScreen), findsOneWidget);
  return units;
}

RecordingUnits _with(List<UnitDetail> details) =>
    RecordingUnits()..units = {for (final d in details) d.today.unit.id: d};

/// The box of what a write said under [key].
Finder _said(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(NoticeBox));

/// The texts of the boxes under [finder].
List<String> _boxesUnder(WidgetTester tester, Finder finder) => [
  for (final box in tester.widgetList<NoticeBox>(
    find.descendant(of: finder, matching: find.byType(NoticeBox)),
  ))
    box.text,
];

void main() {
  group('the draft notice', () {
    for (final shown in [true, false]) {
      testWidgets('PLAT-21: a unit whose model is ${shown ? '' : 'not '}a '
          'draft ${shown ? 'shows' : 'does not show'} the notice TX8, in '
          'the colours of a warning, as the repository says. $_draftSentence', (
        tester,
      ) async {
        final unit = fixtureUnitWith(id: 3, showsDraftNotice: shown);
        await _open(tester, _with([fixtureUnitDetail(unit)]), 3);
        final notice = find.byKey(const Key('unitDraftNotice'));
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
  });

  group('the unit and its cells', () {
    testWidgets('its name, its model, its number of cells and its options, '
        'an option that no file names by its identifier; the neutral lines '
        'of a model no longer shipped and of a checklist in progress', (
      tester,
    ) async {
      await _open(tester, _with([fixtureFullUnitDetail()]), 7);
      final detail = fixtureFullUnitDetail();
      expect(
        tester.widget<Text>(find.byKey(const Key('unitName'))).data,
        detail.today.unit.name,
      );
      expect(find.text('Fixture model'), findsOneWidget);
      expect(find.text(_en.unitCellCount(4)), findsOneWidget);
      expect(
        find.text(
          _en.unitOptionsLine(
            'Fixture controller, ${_en.unitOptionNameUnknown('fixture.O3')}',
          ),
        ),
        findsOneWidget,
      );
      for (final (key, text) in [
        ('modelRetired', _en.unitModelRetired),
        ('inProgressNotice', _en.unitInProgressNotice),
      ]) {
        final box = tester.widget<NoticeBox>(find.byKey(Key(key)));
        expect(box.text, text);
        expect(box.style, isNull, reason: key);
      }
      expect(find.byKey(const Key('archivedNotice')), findsNothing);
    });

    testWidgets('each cell is a row with its position, its type and its '
        'dates, that opens the screen of that cell', (tester) async {
      await _open(tester, _with([fixtureFullUnitDetail()]), 7);
      final row = find.byKey(const ValueKey('cell:71'));
      await scrollTo(tester, row);
      expect(
        find.descendant(
          of: row,
          matching: find.text(_en.homeCellLine(1, 'Fixture cell type')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text(
            '${_en.cellMadeOn('2019-08')}\n${_en.cellInstalledOn('2020-01-01')}',
          ),
        ),
        findsOneWidget,
      );
      await tapScrolled(tester, row);
      expect(tester.widget<CellScreen>(find.byType(CellScreen)).cellId, 71);
    });

    testWidgets('under a cell, its warnings as the home screen shows them '
        '(decision D44 (x)): each with the word and the colours of its '
        'level, "at least" said; a level left open by a draft sheet is not '
        'shown here (it is on the screen of the cell); a cell that cannot be '
        'judged says so in a neutral box', (tester) async {
      await _open(tester, _with([fixtureFullUnitDetail()]), 7);
      final first = find.byKey(const ValueKey('position:1'));
      await scrollTo(tester, first);
      final boxes = tester
          .widgetList<NoticeBox>(
            find.descendant(of: first, matching: find.byType(NoticeBox)),
          )
          .toList();
      expect(boxes, hasLength(3));
      expect(boxes[0].text, startsWith(_en.warningLevelInfo));
      expect(boxes[0].style, _colours.info);
      expect(
        boxes[1].text,
        startsWith(_en.warningAtLeastLine(_en.warningLevelWarning, '')),
      );
      expect(boxes[1].style, _colours.warning);
      expect(boxes[2].text, startsWith(_en.warningLevelCritical));
      expect(boxes[2].style, _colours.critical);
      expect(find.textContaining('fixture.Q3'), findsNothing);

      final second = find.byKey(const ValueKey('position:2'));
      await scrollTo(tester, second);
      final notJudged = tester.widget<NoticeBox>(
        find.descendant(of: second, matching: find.byType(NoticeBox)),
      );
      expect(notJudged.text, _en.cellAgeCannotBeJudgedAll);
      expect(notJudged.style, isNull);
    });

    testWidgets('follow-up FU3 is open: on a unit with some of its '
        'positions entered, a position with no cell is the neutral line of '
        'the home screen, with no '
        'warning and no colour, and "Enter the cell" opens the form of a '
        'new cell there', (tester) async {
      await _open(tester, _with([fixtureFullUnitDetail()]), 7);
      final third = find.byKey(const ValueKey('position:3'));
      await scrollTo(tester, third);
      expect(
        find.descendant(
          of: third,
          matching: find.text(_en.homeCellNotEntered(3)),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: third, matching: find.byType(NoticeBox)),
        findsNothing,
      );
      await tapScrolled(tester, find.byKey(const ValueKey('enterCell:3')));
      final opened = tester.widget<CellFormScreen>(find.byType(CellFormScreen));
      expect((opened.unitId, opened.position, opened.cellId), (7, 3, null));
    });

    testWidgets('a position with two cells, and a cell beyond the number of '
        'cells of the unit, are each said in a neutral line; every cell is '
        'shown', (tester) async {
      await _open(tester, _with([fixtureFullUnitDetail()]), 7);
      final fourth = find.byKey(const ValueKey('position:4'));
      await scrollTo(tester, fourth);
      expect(find.byKey(const ValueKey('cell:74')), findsOneWidget);
      expect(find.byKey(const ValueKey('cell:75')), findsOneWidget);
      expect(_boxesUnder(tester, fourth), [_en.unitPositionSeveralCells]);
      final fifth = find.byKey(const ValueKey('position:5'));
      await scrollTo(tester, fifth);
      expect(find.byKey(const ValueKey('cell:76')), findsOneWidget);
      expect(_boxesUnder(tester, fifth), [_en.unitPositionBeyondCount]);
    });

    testWidgets('"Change the cell" opens the change of the cell at its '
        'position', (tester) async {
      await _open(tester, _with([fixtureFullUnitDetail()]), 7);
      await tapScrolled(tester, find.byKey(const ValueKey('changeCell:1')));
      final opened = tester.widget<ChangeCellScreen>(
        find.byType(ChangeCellScreen),
      );
      expect((opened.unitId, opened.position), (7, 1));
    });

    testWidgets('the removed cells are listed under their heading, each '
        'with its dates (a type no longer shipped said so), and each opens '
        'its own screen', (tester) async {
      await _open(tester, _with([fixtureFullUnitDetail()]), 7);
      await scrollTo(tester, find.text(_en.unitRemovedHeader));
      final first = find.byKey(const ValueKey('removedCell:77'));
      await scrollTo(tester, first);
      expect(
        find.descendant(
          of: first,
          matching: find.text(
            '${_en.cellMadeUnknown}\n${_en.cellInstalledOn('2018-03-04')}\n'
            '${_en.cellRemovedOn('2020-01-01')}',
          ),
        ),
        findsOneWidget,
      );
      final second = find.byKey(const ValueKey('removedCell:78'));
      await scrollTo(tester, second);
      expect(
        find.descendant(
          of: second,
          matching: find.text(_en.homeCellLine(2, _en.homeCellTypeNotShipped)),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: second,
          matching: find.text(
            '${_en.cellMadeUnknown}\n${_en.cellInstalledUnknown}\n'
            '${_en.cellRemovedOn('2021-05-06')}',
          ),
        ),
        findsOneWidget,
      );
      await tapScrolled(tester, second);
      expect(tester.widget<CellScreen>(find.byType(CellScreen)).cellId, 78);
    });

    testWidgets('a unit with no removed cell has no heading for them', (
      tester,
    ) async {
      await _open(tester, _with([fixtureArchivedUnitDetail()]), 8);
      expect(find.text(_en.unitRemovedHeader), findsNothing);
    });
  });

  group('archived (decisions D40 (d), D42 (e), D44 (w))', () {
    testWidgets('an archived unit says since when, offers no "Enter the '
        'cell" and no "Change the cell", and can be corrected and brought '
        'back', (tester) async {
      final units = await _open(
        tester,
        _with([fixtureArchivedUnitDetail()]),
        8,
      );
      final notice = tester.widget<NoticeBox>(
        find.byKey(const Key('archivedNotice')),
      );
      expect(notice.text, _en.unitArchivedNotice('2026-11-02'));
      expect(notice.style, isNull);
      expect(find.byKey(const Key('correctUnit')), findsOneWidget);
      await scrollTo(tester, find.byKey(const Key('unarchiveUnit')));
      expect(find.byKey(const Key('archiveUnit')), findsNothing);
      for (final p in [1, 2, 3]) {
        expect(find.byKey(ValueKey('changeCell:$p')), findsNothing);
        expect(find.byKey(ValueKey('enterCell:$p')), findsNothing);
      }
      await tapScrolled(tester, find.byKey(const Key('unarchiveUnit')));
      expect(units.calls, ['unarchiveUnit(8)']);
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('"Archive the unit" archives it on the day of today, with no '
        'question, and the screen stays', (tester) async {
      final unit = fixtureUnitWith(id: 3);
      // TEST FIXTURE: an invented day, not the day the test runs, so that a
      // screen that read the clock itself would be seen.
      final units = await _open(
        tester,
        _with([fixtureUnitDetail(unit)]),
        3,
        clock: () => DateTime(2030, 3, 15, 10),
      );
      await tapScrolled(tester, find.byKey(const Key('archiveUnit')));
      expect(units.calls, ['archiveUnit(3, 2030-03-15)']);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('an archive refused while a checklist is in progress says '
        'so under its button, in a neutral box', (tester) async {
      final unit = fixtureUnitWith(id: 3);
      final units = _with(
        [fixtureUnitDetail(unit, checklistInProgress: true)],
      )..writeFailure = const DiverRefusedException(DiverRefusal.runInProgress);
      await _open(tester, units, 3);
      await tapScrolled(tester, find.byKey(const Key('archiveUnit')));
      final box = tester.widget<NoticeBox>(_said('archiveOutcome'));
      expect(box.text, _en.refusalRunInProgress);
      expect(box.style, isNull);
    });

    testWidgets('"Correct the unit" opens its correction', (tester) async {
      await _open(tester, _with([fixtureArchivedUnitDetail()]), 8);
      await tapScrolled(tester, find.byKey(const Key('correctUnit')));
      expect(
        tester.widget<UnitEditScreen>(find.byType(UnitEditScreen)).unitId,
        8,
      );
    });
  });

  group('the deletion (decisions D40 (d), D45 (o))', () {
    testWidgets('with a checklist recorded, "Delete the unit" is not '
        'offered: a line says that it can be archived, not deleted', (
      tester,
    ) async {
      await _open(tester, _with([fixtureFullUnitDetail()]), 7);
      await scrollTo(tester, find.byKey(const Key('deleteNotOffered')));
      expect(find.text(_en.unitDeleteNotOffered), findsOneWidget);
      expect(find.byKey(const Key('deleteUnit')), findsNothing);
    });

    testWidgets('the question names the unit; "Keep the unit", a touch '
        'outside and back keep it; neither button is filled nor red', (
      tester,
    ) async {
      final units = await _open(
        tester,
        _with([fixtureArchivedUnitDetail()]),
        8,
      );
      await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
      expect(find.text(_en.unitDeleteQuestion), findsOneWidget);
      expect(
        find.text(_en.unitDeleteIrreversible('Fixture archived unit')),
        findsOneWidget,
      );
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
      await tester.tap(find.byKey(const Key('keepUnit')));
      await tester.pumpAndSettle();
      await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(UnitScreen), findsOneWidget);
      expect(units.calls, isEmpty);
    });

    testWidgets('"Delete the unit" in the question deletes it through the '
        'seam of the deletions, and the screen of the unit is left', (
      tester,
    ) async {
      final units = await _open(
        tester,
        _with([fixtureArchivedUnitDetail()]),
        8,
      );
      await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
      await tester.tap(find.byKey(const Key('confirmDeleteUnit')));
      await tester.pumpAndSettle();
      // RepositoryDeletions of lib/app.dart: the fake hears the deletion.
      expect(units.calls, ['deleteUnit(8)']);
      expect(find.byType(UnitScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    for (final (refusal, text) in [
      (DiverRefusal.runInProgress, _en.refusalRunInProgress),
      (DiverRefusal.recordedRuns, _en.refusalRecordedRuns),
    ]) {
      testWidgets('a deletion refused for ${refusal.name} says why under the '
          'button, and the screen stays', (tester) async {
        final units = _with([fixtureArchivedUnitDetail()])
          ..writeFailure = DiverRefusedException(refusal);
        await _open(tester, units, 8);
        await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
        await tester.tap(find.byKey(const Key('confirmDeleteUnit')));
        await tester.pumpAndSettle();
        await scrollTo(tester, _said('deleteOutcome'));
        final box = tester.widget<NoticeBox>(_said('deleteOutcome'));
        expect(box.text, text);
        expect(box.style, isNull);
        expect(find.byType(UnitScreen), findsOneWidget);
      });
    }

    testWidgets('"Delete the unit" stands 24 dp below the button above it '
        '(rule R1.5: an action that discards data is not beside another)', (
      tester,
    ) async {
      await _open(tester, _with([fixtureArchivedUnitDetail()]), 8);
      await scrollTo(tester, find.byKey(const Key('deleteUnit')));
      final above = tester.getRect(
        find.descendant(
          of: find.byKey(const Key('unarchiveUnit')),
          matching: find.byType(OutlinedButton),
        ),
      );
      final delete = tester.getRect(
        find.descendant(
          of: find.byKey(const Key('deleteUnit')),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(delete.top - above.bottom, greaterThanOrEqualTo(24));
    });
  });

  group('when it reads', () {
    testWidgets('it reads again on a change of its cells, and shows what the '
        'repository gives then', (tester) async {
      final unit = fixtureUnitWith(id: 3);
      final units = await _open(tester, _with([fixtureUnitDetail(unit)]), 3);
      expect(find.byKey(const ValueKey('cell:31')), findsNothing);
      units.units[3] = fixtureUnitDetail(
        unit,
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
      );
      units.emit(DataChange({DataArea.cells}, unitId: 3));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('cell:31')), findsOneWidget);
    });

    testWidgets('it reads again on the new day, when the application comes '
        'back to the foreground on another day', (tester) async {
      var now = DateTime(2026, 12, 7, 10);
      final unit = fixtureUnitWith(id: 3);
      final units = await _open(
        tester,
        _with([fixtureUnitDetail(unit)]),
        3,
        clock: () => now,
      );
      expect(units.daysAsked.last, CalendarDate(2026, 12, 7));
      now = DateTime(2026, 12, 9, 8);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(units.daysAsked.last, CalendarDate(2026, 12, 9));
    });

    testWidgets('a unit that no longer exists is said gone, with nothing to '
        'try again', (tester) async {
      await _open(tester, RecordingUnits(), 404);
      expect(find.text(_en.commonGoneUnit), findsOneWidget);
      expect(find.text(_en.commonTryAgain), findsNothing);
    });

    testWidgets('a unit that cannot be read says so, logs it, and "Try '
        'again" reads it again', (tester) async {
      final log = RecordingLog();
      final unit = fixtureUnitWith(id: 3);
      final units = _with([fixtureUnitDetail(unit)])
        ..readFailure = StateError('fixture: invented');
      await _open(tester, units, 3, log: log);
      expect(find.text(_en.unitReadFailed), findsOneWidget);
      expect(
        log.errors.map((e) => e.message),
        contains('The unit could not be read'),
      );
      units.readFailure = null;
      await tester.tap(find.text(_en.commonTryAgain));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('unitName')), findsOneWidget);
    });

    testWidgets('its view model reads what the screen of a unit shows: the '
        'units, the cells, the levels, the catalogue and the checklists, not '
        'the settings', (tester) async {
      final unit = fixtureUnitWith(id: 3);
      final units = await _open(tester, _with([fixtureUnitDetail(unit)]), 3);
      for (final area in DataArea.values) {
        final before = units.unitReads;
        units.emit(DataChange({area}));
        await tester.pumpAndSettle();
        expect(
          units.unitReads > before,
          UnitViewModel.areas.contains(area),
          reason: area.name,
        );
      }
      expect(UnitViewModel.areas, {
        DataArea.units,
        DataArea.cells,
        DataArea.levels,
        DataArea.catalogue,
        DataArea.runs,
      });
    });
  });
}
