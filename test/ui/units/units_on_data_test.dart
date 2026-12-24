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

// The screens of the units on a REAL database in a temporary folder of this
// machine, seeded from files as the application ships them: the INVENTED
// files of test/data/seeding/support.dart (a draft model "trial" that
// allows two numbers of cells, with two options, and a sealed model
// "mini"), and the SHIPPED files of assets/checklists/ (generated from the
// content sheets by tools/check.sh). The unit is created through its
// screen, the cells are written through the repository of the units (their
// screens are the second part of task I), and the screen of the unit shows
// what the repository reads back.
//
// No limit, level or number of cells of a shipped model is typed here:
// each number of cells is read from the catalogue, each sentence is built
// from the translation files. TEST FIXTURES, INVENTED: the names of the
// units, the dates of the cells, and the day of the clock.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind;
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/common/reading_view_model.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_view_model.dart';

import '../../data/seeding/support.dart' show inventedFiles;
import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show settleOnData, startOnData, temporaryFolder;
import '../../support/units_fixtures.dart' show scrollTo, typeScrolled;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;

/// CELL-05b. REQUIREMENTS.md, line 137: "The user chooses 3 or 4 cells when
/// creating the unit," (this clause only: the fourth millivolt blank of the
/// checklist is milestone M5).
const String _userChooses =
    'REQUIREMENTS.md, line 137: "The user chooses 3 or 4 cells when '
    'creating the unit,"';

/// CHK-01b, the part of the units the diver owns. REQUIREMENTS.md, line
/// 165.
const String _ownedUnits =
    'REQUIREMENTS.md, line 165: "Settings with the user\'s name, its owned '
    'CCR units and default one" (the part "its owned CCR units": a unit '
    'created by the diver is kept as theirs)';

/// PLAT-21. REQUIREMENTS.md, line 32.
const String _draft =
    'REQUIREMENTS.md, line 32: "On a unit that I have not validated yet, '
    'the application shows a visible notice, for example "Draft, not '
    'validated: do not use it for a dive"."';

/// CELL-24. REQUIREMENTS.md, line 135.
const String _noManufacture =
    'REQUIREMENTS.md, line 135: "When a cell has no manufacture date, the '
    'warning from the manufacture date cannot be shown: a warning tells the '
    'user that the cell is missing its manufacture date,"';

/// CELL-25. REQUIREMENTS.md, line 135.
const String _staysWhileEmpty =
    'REQUIREMENTS.md, line 135: "and it stays as long as the date is '
    'empty."';

/// TEST FIXTURE: the moment the clock gives, invented.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// The files of assets/checklists/, as the application ships them.
List<ShippedFile> _shipped() {
  final files = [
    for (final f in Directory('assets/checklists').listSync())
      if (f is File && f.path.endsWith('.json'))
        ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
  ];
  expect(files, isNotEmpty, reason: 'run tools/check.sh first');
  return files;
}

/// Starts the application on a new database seeded from [files]; closes it
/// at the end of the test.
Future<DatabaseApplicationData> _start(
  WidgetTester tester,
  List<ShippedFile> files,
) async {
  final data = await startOnData(
    tester,
    TemporaryDatabaseLocation(temporaryFolder()),
    files,
    clock: _now,
  );
  addTearDown(() async {
    // The screens go first, so that no read runs on a closed database.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(data.close);
  });
  return data;
}

/// Waits until the screen of a unit has read its unit, with no read
/// running, and [also] holds (what a change signal is awaited for).
Future<void> _settleOnUnit(WidgetTester tester, {bool Function()? also}) =>
    settleOnData(
      tester,
      until: () {
        if (find.byType(UnitScreen).evaluate().isEmpty) return false;
        final title = find.byKey(const Key('unitTitle'));
        if (title.evaluate().isEmpty) return false;
        final model = tester.element(title).read<UnitViewModel>();
        return !model.reading &&
            find.byKey(const Key('unitName')).evaluate().isNotEmpty &&
            (also?.call() ?? true);
      },
    );

/// No spinner turns: no screen waits for the database.
bool _noSpinner() => find.byType(CircularProgressIndicator).evaluate().isEmpty;

/// Taps [finder], scrolled to first, and lets the database answer.
Future<void> _tapOnData(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await settleOnData(tester, until: _noSpinner);
}

/// Creates a unit through its screen: the model [modelKey], the number of
/// cells [count] when the model offers a choice, every option answered
/// [fitted] or not, the name [name]; ends on the screen of the unit.
Future<void> _createThroughScreen(
  WidgetTester tester, {
  required CatalogueModel model,
  required String name,
  int? count,
  Set<String> fitted = const {},
}) async {
  unawaited(AppNavigation.openNewUnit(tester.element(find.byType(HomeScreen))));
  await settleOnData(
    tester,
    until: () {
      return find
          .byKey(ValueKey('newUnitModel:${model.modelKey}'))
          .evaluate()
          .isNotEmpty;
    },
  );
  await _tapOnData(
    tester,
    find.byKey(ValueKey('newUnitModel:${model.modelKey}')),
  );
  if (count != null) {
    await _tapOnData(tester, find.byKey(ValueKey('count:$count')));
  }
  for (final option in model.hardwareOptions) {
    final answer = fitted.contains(option.id) ? 'fitted' : 'notFitted';
    await _tapOnData(
      tester,
      find.byKey(ValueKey('option:${option.id}:$answer')),
    );
  }
  await typeScrolled(tester, find.byKey(const Key('unitName')), name);
  await _tapOnData(tester, find.byKey(const Key('createUnit')));
  await _settleOnUnit(tester);
  expect(find.byType(NewUnitScreen), findsNothing);
  expect(find.byType(UnitScreen), findsOneWidget);
}

void main() {
  testWidgets('CELL-05b and CHK-01b: on a model that allows two numbers of '
      'cells, the diver chooses the larger one when creating the unit; the '
      'unit is stored with that number and the options chosen, and its '
      'screen shows a position for each of its cells. $_userChooses '
      '$_ownedUnits (TEST FIXTURE: the invented model "trial")', (
    tester,
  ) async {
    final data = await _start(tester, inventedFiles());
    final models = (await tester.runAsync(
      () async => (await data.catalogue()).shippedModels(),
    ))!;
    final trial = models.singleWhere((m) => m.modelKey == 'trial');
    final counts = trial.cellsAllowed.toSet().toList()..sort();
    expect(counts.length, greaterThan(1), reason: 'the fixture offers two');
    final larger = counts.last;
    expect(larger, isNot(trial.cellsByDefault));
    final option = trial.hardwareOptions.first.id;

    await _createThroughScreen(
      tester,
      model: trial,
      name: 'Fixture unit',
      count: larger,
      fitted: {option},
    );

    final stored = (await tester.runAsync(
      () async => (await data.units()).currentUnits(),
    ))!.single;
    expect(stored.name, 'Fixture unit');
    expect(stored.modelId, trial.modelId);
    expect(stored.cellCount, larger);
    expect({for (final o in stored.options) o.key}, {option});
    expect(find.text(_en.unitCellCount(larger)), findsOneWidget);
    // None of its cells is entered: one critical warning stands in place of
    // the neutral lines, and each position is its button, which says the
    // position (Arnaud's answer R10; test/ui/units/cells_not_entered_test.dart).
    for (var p = 1; p <= larger; p++) {
      final line = find.descendant(
        of: find.byKey(ValueKey('enterCell:$p')),
        matching: find.text(_en.unitEnterCellAt(p)),
      );
      await scrollTo(tester, line);
      expect(line, findsOneWidget, reason: 'position $p');
    }
  });

  testWidgets('PLAT-21: on the shipped files, the screen of a unit created '
      'on each shipped model shows the draft notice exactly when the '
      'repository says that its model is not validated. $_draft', (
    tester,
  ) async {
    final data = await _start(tester, _shipped());
    final models = (await tester.runAsync(
      () async => (await data.catalogue()).shippedModels(),
    ))!;
    final choosable = [
      for (final m in models)
        if (m.modelId != null && m.cellsAllowed.isNotEmpty) m,
    ];
    expect(choosable, isNotEmpty);
    var i = 0;
    for (final model in choosable) {
      await _createThroughScreen(tester, model: model, name: 'Fixture ${i++}');
      final unitId = tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId;
      final summary = (await tester.runAsync(
        () async =>
            (await data.units()).unit(unitId, CalendarDate(2026, 12, 7)),
      ))!.today.unit;
      final notice = find.byKey(const Key('unitDraftNotice'));
      expect(
        notice,
        summary.showsDraftNotice ? findsOneWidget : findsNothing,
        reason: model.modelKey,
      );
      expect(summary.showsDraftNotice, model.showsDraftNotice);
      if (summary.showsDraftNotice) {
        final box = tester.widget<NoticeBox>(
          find.descendant(of: notice, matching: find.byType(NoticeBox)),
        );
        expect(box.text, _en.homeDraftNotice);
        expect(box.style, _colours.warning);
      }
      await tester.pageBack();
      await settleOnData(tester, until: _noSpinner);
    }
  });

  testWidgets('CELL-24 and CELL-25 on the screen of a unit, on the shipped '
      'files: a galvanic cell entered with no manufacture date shows the '
      'information that it is missing; it stays through another change of '
      'the unit, and goes once the date is given, with no new opening of '
      'the screen. $_noManufacture $_staysWhileEmpty', (tester) async {
    final data = await _start(tester, _shipped());
    final units = (await tester.runAsync(data.units))!;
    final model = (await tester.runAsync(
      () async => (await data.catalogue()).shippedModels(),
    ))!.firstWhere((m) => m.cellsByDefault != null);
    final cellId = (await tester.runAsync(() async {
      final unitId = await units.addUnit(
        modelId: model.modelId!,
        name: 'Fixture unit',
        cellCount: model.cellsByDefault!,
      );
      final galvanic = (await units.cellTypesOffered()).firstWhere(
        (t) => t.kind.valueOrNull == CellKind.galvanic,
      );
      return units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: galvanic.id,
          position: 1,
          manufactureDate: null,
          // TEST FIXTURE: an invented date.
          installationDate: CalendarDate(2026, 11, 20),
        ),
      );
    }))!;
    final unitId = (await tester.runAsync(units.currentUnits))!.single.id;
    unawaited(
      AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
    );
    await _settleOnUnit(tester);

    final missing = _en.warningLine(
      _en.warningLevelInfo,
      _en.cellManufactureDateMissing,
    );
    final position = find.byKey(const ValueKey('position:1'));
    await scrollTo(tester, position);
    List<NoticeBox> boxes() => tester
        .widgetList<NoticeBox>(
          find.descendant(of: position, matching: find.byType(NoticeBox)),
        )
        .toList();
    expect([for (final b in boxes()) b.text], contains(missing));
    expect(boxes().singleWhere((b) => b.text == missing).style, _colours.info);

    // Another change of the unit: the date is still empty, the info stays.
    await tester.runAsync(
      () => units.correctUnit(unitId, UnitCorrection(name: 'Fixture renamed')),
    );
    String shownName() => switch (tester
        .element(find.byKey(const Key('unitTitle')))
        .read<UnitViewModel>()
        .state) {
      ScreenReady(:final data) => data!.today.unit.name,
      _ => '',
    };
    await _settleOnUnit(tester, also: () => shownName() == 'Fixture renamed');
    expect(shownName(), 'Fixture renamed');
    await scrollTo(tester, position);
    expect([for (final b in boxes()) b.text], contains(missing));

    // The date given: the info goes.
    final cell = (await tester.runAsync(
      () => units.cell(cellId, CalendarDate(2026, 12, 7)),
    ))!.cell;
    await tester.runAsync(
      () => units.correctCell(
        cellId,
        cellTypeId: cell.cellTypeId,
        position: cell.position,
        // TEST FIXTURE: an invented month.
        manufactureDate: ManufactureDate.month(2026, 8),
        installationDate: cell.installationDate,
      ),
    );
    await _settleOnUnit(
      tester,
      also: () => find.textContaining('2026-08').evaluate().isNotEmpty,
    );
    await scrollTo(tester, position);
    expect([for (final b in boxes()) b.text], isNot(contains(missing)));
    expect(
      find.descendant(
        of: position,
        matching: find.text(
          '${_en.cellMadeOn('2026-08')}\n${_en.cellInstalledOn('2026-11-20')}',
        ),
      ),
      findsOneWidget,
    );
  });
}
