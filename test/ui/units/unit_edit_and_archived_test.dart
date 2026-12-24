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

// The correction of a unit and the list of the archived units, on INVENTED
// units held in memory (test/support/units_fixtures.dart): what each offers,
// what the correction sends and says, and where each goes. The view models
// alone are in unit_view_models_test.dart; the themes and the largest text
// in test/ui/screens_test.dart. Engineering of the screens and decisions
// D40 (f), D44 (w), D44 (z); no requirement of REQUIREMENTS.md is named
// here.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/archived_units_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_edit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final Finder _name = find.byKey(const Key('unitName'));
final Finder _save = find.byKey(const Key('saveUnit'));
final Finder _said = find.descendant(
  of: find.byKey(const Key('saveOutcome')),
  matching: find.byType(NoticeBox),
);

RecordingUnits _with(List<UnitDetail> details) =>
    RecordingUnits()..units = {for (final d in details) d.today.unit.id: d};

/// Opens the unit [unitId], then its correction: back from the correction
/// goes to the unit.
Future<RecordingUnits> _openEdit(
  WidgetTester tester,
  RecordingUnits units,
  int unitId,
) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
  );
  final home = tester.element(find.byType(HomeScreen));
  unawaited(AppNavigation.openUnit(home, unitId));
  await tester.pumpAndSettle();
  unawaited(UnitsRoutes.openUnitEdit(home, unitId));
  await tester.pumpAndSettle();
  expect(find.byType(UnitEditScreen), findsOneWidget);
  return units;
}

/// The unit 5, of 3 cells where 3 or 4 are allowed, with one option of
/// two.
UnitDetail _unit({CalendarDate? archivedOn}) => fixtureUnitDetail(
  fixtureUnitWith(
    id: 5,
    name: 'Fixture unit',
    archivedOn: archivedOn,
    options: const [NamedOption('fixture.O1', null)],
  ),
  cellCountsAllowed: const [3, 4],
  optionsAllowed: const [
    NamedOption('fixture.O1', null),
    NamedOption('fixture.O2', null),
  ],
);

void main() {
  group('the correction of a unit', () {
    testWidgets('it starts from the unit as stored: its name, its number of '
        'cells and its options; there is no model to choose', (tester) async {
      await _openEdit(tester, _with([_unit()]), 5);
      expect(find.text('Fixture unit'), findsOneWidget);
      expect(
        tester.widget<RadioGroup<int>>(find.byType(RadioGroup<int>)).groupValue,
        3,
      );
      final options = tester
          .widgetList<RadioGroup<bool>>(find.byType(RadioGroup<bool>))
          .map((g) => g.groupValue)
          .toList();
      expect(options, [true, false]);
      expect(find.text(_en.unitModelLabel), findsNothing);
    });

    testWidgets('"Save the unit" sends only the name when only the name '
        'changed, and goes back to the unit', (tester) async {
      final units = await _openEdit(tester, _with([_unit()]), 5);
      await typeScrolled(tester, _name, 'Fixture unit renamed');
      await tapScrolled(tester, _save);
      expect(units.corrections, [
        (5, UnitCorrection(name: 'Fixture unit renamed')),
      ]);
      expect(find.byType(UnitEditScreen), findsNothing);
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('the number of cells and an option chosen are sent, and '
        'nothing else', (tester) async {
      final units = await _openEdit(tester, _with([_unit()]), 5);
      await tapScrolled(tester, find.byKey(const ValueKey('count:4')));
      await tapScrolled(
        tester,
        find.byKey(const ValueKey('option:fixture.O2:fitted')),
      );
      await tapScrolled(tester, _save);
      expect(units.corrections, [
        (
          5,
          UnitCorrection(
            cellCount: 4,
            hardwareOptions: {'fixture.O1', 'fixture.O2'},
          ),
        ),
      ]);
    });

    testWidgets('with nothing changed, "Save the unit" writes nothing and '
        'goes back', (tester) async {
      final units = await _openEdit(tester, _with([_unit()]), 5);
      await tapScrolled(tester, _save);
      expect(units.calls, isEmpty);
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('on an archived unit, the name only, said in a neutral line '
        '(decision D44 (w))', (tester) async {
      final units = await _openEdit(
        tester,
        _with([_unit(archivedOn: CalendarDate(2026, 11, 2))]),
        5,
      );
      final notice = tester.widget<NoticeBox>(
        find.byKey(const Key('archivedNameOnly')),
      );
      expect(notice.text, _en.unitEditArchivedNotice);
      expect(notice.style, isNull);
      expect(find.byType(RadioGroup<int>), findsNothing);
      expect(find.byType(RadioGroup<bool>), findsNothing);
      await typeScrolled(tester, _name, 'Fixture unit renamed');
      await tapScrolled(tester, _save);
      expect(units.corrections, [
        (5, UnitCorrection(name: 'Fixture unit renamed')),
      ]);
    });

    testWidgets('a model that allows one number of cells shows it, with '
        'nothing to choose', (tester) async {
      await _openEdit(
        tester,
        _with([fixtureUnitDetail(fixtureUnitWith(id: 5))]),
        5,
      );
      expect(find.byKey(const Key('onlyCount')), findsOneWidget);
      expect(find.byType(RadioGroup<int>), findsNothing);
    });

    for (final (refusal, text) in [
      // The number of cells below an installed cell: its own sentence (map
      // I, A6), not the one of a position.
      (DiverRefusal.cellBeyondCount, 'unitCountBelowCell'),
      (DiverRefusal.runInProgress, 'refusalRunInProgress'),
      (DiverRefusal.emptyName, 'refusalEmptyName'),
      (DiverRefusal.textNotStorable, 'refusalTextNotStorable'),
      (DiverRefusal.cellCountNotAllowed, 'refusalCellCountNotAllowed'),
      (DiverRefusal.optionNotOfModel, 'refusalOptionNotOfModel'),
    ]) {
      testWidgets('a correction refused for ${refusal.name} says $text under '
          'the button, in a neutral box, and stays on the form', (
        tester,
      ) async {
        final units = _with([_unit()])
          ..writeFailure = DiverRefusedException(refusal);
        await _openEdit(tester, units, 5);
        await tapScrolled(tester, find.byKey(const ValueKey('count:4')));
        await tapScrolled(tester, _save);
        await scrollTo(tester, _said);
        final box = tester.widget<NoticeBox>(_said);
        expect(box.text, switch (text) {
          'unitCountBelowCell' => _en.unitCountBelowCell,
          'refusalRunInProgress' => _en.refusalRunInProgress,
          'refusalEmptyName' => _en.refusalEmptyName,
          'refusalTextNotStorable' => _en.refusalTextNotStorable,
          'refusalCellCountNotAllowed' => _en.refusalCellCountNotAllowed,
          _ => _en.refusalOptionNotOfModel,
        });
        expect(box.style, isNull);
        expect(find.byType(UnitEditScreen), findsOneWidget);
      });
    }

    testWidgets('a unit gone meanwhile is said gone', (tester) async {
      final units = _with([_unit()])
        ..writeFailure = const DiverRowGoneException(DiverRowKind.unit, 5);
      await _openEdit(tester, units, 5);
      await typeScrolled(tester, _name, 'Fixture unit renamed');
      await tapScrolled(tester, _save);
      expect(tester.widget<NoticeBox>(_said).text, _en.commonGoneUnit);
    });

    testWidgets('a name left empty is said, and not sent', (tester) async {
      final units = await _openEdit(tester, _with([_unit()]), 5);
      await typeScrolled(tester, _name, '  ');
      expect(find.text(_en.refusalEmptyName), findsOneWidget);
      await tapScrolled(tester, _save);
      expect(units.calls, isEmpty);
    });

    testWidgets('back with a change not saved asks first (decision D44 (z)); '
        'with none, it leaves at once', (tester) async {
      final units = await _openEdit(tester, _with([_unit()]), 5);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen), findsOneWidget);

      unawaited(
        UnitsRoutes.openUnitEdit(tester.element(find.byType(UnitScreen)), 5),
      );
      await tester.pumpAndSettle();
      await typeScrolled(tester, _name, 'Fixture unit renamed');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text(_en.unitFormLeaveQuestion), findsOneWidget);
      await tester.tap(find.byKey(const Key('formLeave')));
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen), findsOneWidget);
      expect(units.calls, isEmpty);
    });
  });

  group('the archived units', () {
    testWidgets('each archived unit gives its name, its model and the day it '
        'was archived, and opens its screen', (tester) async {
      final units = RecordingUnits()
        ..archived = [fixtureArchivedUnitDetail().today.unit]
        ..units = {8: fixtureArchivedUnitDetail()};
      await startApp(
        tester,
        storeWithDisclaimerSkipped(),
        data: fixtureUnitsData(units: units),
      );
      unawaited(
        UnitsRoutes.openArchivedUnits(tester.element(find.byType(HomeScreen))),
      );
      await tester.pumpAndSettle();
      expect(find.text(_en.unitArchivedTitle), findsOneWidget);
      expect(find.text('Fixture archived unit'), findsOneWidget);
      expect(
        find.text('Fixture model\n${_en.unitArchivedOn('2026-11-02')}'),
        findsOneWidget,
      );
      await tester.tap(find.text('Fixture archived unit'));
      await tester.pumpAndSettle();
      expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 8);
    });

    testWidgets('with none, it says so', (tester) async {
      await startApp(
        tester,
        storeWithDisclaimerSkipped(),
        data: fixtureUnitsData(),
      );
      unawaited(
        UnitsRoutes.openArchivedUnits(tester.element(find.byType(HomeScreen))),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ArchivedUnitsScreen), findsOneWidget);
      expect(find.text(_en.unitNoArchived), findsOneWidget);
    });

    testWidgets('when they cannot be read, it says so', (tester) async {
      final data = fixtureUnitsData();
      await startApp(tester, storeWithDisclaimerSkipped(), data: data);
      data.units_.readFailure = StateError('fixture: invented');
      unawaited(
        UnitsRoutes.openArchivedUnits(tester.element(find.byType(HomeScreen))),
      );
      await tester.pumpAndSettle();
      expect(find.text(_en.unitArchivedReadFailed), findsOneWidget);
    });
  });

  testWidgets('each helper of the route file opens its own screen and logs '
      'no warning of an unknown route', (tester) async {
    final log = RecordingLog();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: _with([_unit()])),
      log: log,
    );
    final home = tester.element(find.byType(HomeScreen));
    for (final (open, screen) in <(Future<void> Function(), Type)>[
      (() => UnitsRoutes.openUnitEdit(home, 5), UnitEditScreen),
      (() => UnitsRoutes.openArchivedUnits(home), ArchivedUnitsScreen),
    ]) {
      unawaited(open());
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    expect(
      log.entries.where(
        (e) => e.message.startsWith(AppNavigation.unknownRouteWarning),
      ),
      isEmpty,
    );
  });
}
