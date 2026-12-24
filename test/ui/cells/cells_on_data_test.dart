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

// The screens of the cells on a REAL database in a temporary folder of this
// machine, seeded from the SHIPPED files of assets/checklists/ (generated
// from the content sheets by tools/check.sh): a cell entered through its
// form, corrected through its form, changed through the change of a cell,
// and what the repository reads back and the screens show.
//
// No limit, level, cell type or number of cells of a shipped file is typed
// here: the model and the cell types are read from the repositories, each
// sentence is built from the translation files, and whether a warning is
// raised is what the rules of the shipped files give. TEST FIXTURES,
// INVENTED: the names of the units, the dates of the cells and the day of
// the clock.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_form_view_model.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_screen.dart';
import 'package:universal_ccr_checklist/ui/cells/cell_view_model.dart';
import 'package:universal_ccr_checklist/ui/cells/change_cell_screen.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_view_model.dart';

import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show settleOnData, startOnData, temporaryFolder;
import '../../support/units_fixtures.dart' show scrollTo, typeScrolled;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;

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

/// CELL-06, its first sentence only. REQUIREMENTS.md, line 138.
const String _kinds =
    'REQUIREMENTS.md, line 138: "Some cells are galvanic, others are solid '
    'state sensors." (this sentence only)';

/// CELL-24. REQUIREMENTS.md, line 135.
const String _noManufacture =
    'REQUIREMENTS.md, line 135: "When a cell has no manufacture date, the '
    'warning from the manufacture date cannot be shown: a warning tells the '
    'user that the cell is missing its manufacture date,"';

/// CELL-25. REQUIREMENTS.md, line 135.
const String _staysWhileEmpty =
    'REQUIREMENTS.md, line 135: "and it stays as long as the date is '
    'empty."';

/// CHK-17. REQUIREMENTS.md, line 179.
const String _changedNow =
    'REQUIREMENTS.md, line 179: "Utility: the user need to have the ability '
    'to tell the application that it changed the O2 cells (this sets the '
    'change date to now)."';

/// CELL-19. REQUIREMENTS.md, line 132.
const String _oneByOne =
    'REQUIREMENTS.md, line 132: "Cells are changed one by one: we are not '
    'supposed to change all cells at the same time."';

/// CELL-01. REQUIREMENTS.md, line 131.
const String _identity =
    'REQUIREMENTS.md, line 131: "Every cell has its own identity."';

/// TEST FIXTURE: the moment the clock gives, invented.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURE: today, the day of [_now].
final CalendarDate _today = CalendarDate(2026, 12, 7);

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

/// Starts the application on a new database seeded from the shipped files;
/// closes it at the end of the test.
Future<DatabaseApplicationData> _start(WidgetTester tester) async {
  final data = await startOnData(
    tester,
    TemporaryDatabaseLocation(temporaryFolder()),
    _shipped(),
    clock: _now,
  );
  addTearDown(() async {
    // The screens go first, so that no read runs on a closed database.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(data.close);
  });
  return data;
}

/// A unit of the first shipped model whose number of cells the sheet gives,
/// created through the repository; its number.
Future<int> _unit(
  WidgetTester tester,
  UnitsRepository units,
  DatabaseApplicationData data,
) async {
  final model = (await tester.runAsync(
    () async => (await data.catalogue()).shippedModels(),
  ))!.firstWhere((m) => m.modelId != null && m.cellsByDefault != null);
  return (await tester.runAsync(
    () => units.addUnit(
      modelId: model.modelId!,
      name: 'Fixture unit',
      cellCount: model.cellsByDefault!,
    ),
  ))!;
}

/// The first shipped cell type offered that is galvanic, as its file says.
Future<CellTypeChoice> _galvanic(
  WidgetTester tester,
  UnitsRepository units,
) async =>
    (await tester.runAsync(units.cellTypesOffered))!
        .firstWhere((t) => t.kind.valueOrNull == CellKind.galvanic);

/// Whether the view model above [key] has read, with no read running.
bool _read<T extends ChangeNotifier>(
  WidgetTester tester,
  Key key,
  bool Function(T model) done,
) {
  final found = find.byKey(key);
  if (found.evaluate().isEmpty) return false;
  return done(tester.element(found).read<T>());
}

bool _unitRead(WidgetTester tester) => _read<UnitViewModel>(
  tester,
  const Key('unitTitle'),
  (m) => !m.reading && find.byKey(const Key('unitName')).evaluate().isNotEmpty,
);

bool _cellRead(WidgetTester tester) => _read<CellViewModel>(
  tester,
  const Key('cellTitle'),
  (m) => !m.reading && find.byKey(const Key('cellName')).evaluate().isNotEmpty,
);

bool _formRead(WidgetTester tester) => _read<CellFormViewModel>(
  tester,
  const Key('cellFormTitle'),
  (m) =>
      !m.reading && find.byKey(const Key('cellFormUnit')).evaluate().isNotEmpty,
);

/// Taps [finder], scrolled to first, and waits until [until] holds.
Future<void> _tap(
  WidgetTester tester,
  Finder finder,
  bool Function() until,
) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await settleOnData(tester, until: until);
}

/// The text field inside the field [key].
Finder _input(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

void main() {
  testWidgets('CELL-02, CELL-22, CHK-18 and CELL-06 on the shipped files: '
      'the form of a new cell offers each cell type with its kind as its file '
      'gives it; a manufacture date typed "2026-08" is stored as a month with '
      'no day, beside a past installation date typed as a date, and the '
      'screen of the unit shows both. $_bothDates $_monthOnly $_approximate '
      '$_kinds', (tester) async {
    final data = await _start(tester);
    final units = (await tester.runAsync(data.units))!;
    final unitId = await _unit(tester, units, data);
    final offered = (await tester.runAsync(units.cellTypesOffered))!;
    expect(offered, isNotEmpty);
    unawaited(
      AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
    );
    await settleOnData(tester, until: () => _unitRead(tester));
    await _tap(
      tester,
      find.byKey(const ValueKey('enterCell:1')),
      () => _formRead(tester),
    );
    expect(find.byType(CellFormScreen), findsOneWidget);

    String? kindOf(Decided<CellKind> kind) => switch (kind) {
      Known(value: CellKind.galvanic) => _en.cellKindGalvanic,
      Known(value: CellKind.solidState) => _en.cellKindSolidState,
      Undecided() => _en.cellKindNotDecided,
    };
    for (final type in offered) {
      final tile = find.byKey(ValueKey('type:${type.typeKey}'));
      await scrollTo(tester, tile);
      final shown = tester.widget<RadioListTile<int>>(
        find.descendant(of: tile, matching: find.byType(RadioListTile<int>)),
      );
      expect(shown.value, type.id, reason: type.typeKey);
      // The kind under the name, or the name itself when it says the kind
      // in the same words (the kind is then not repeated).
      final title = (shown.title! as Text).data;
      final subtitle = (shown.subtitle as Text?)?.data;
      expect(subtitle ?? title, kindOf(type.kind), reason: type.typeKey);
      if (subtitle == null) expect(title, kindOf(type.kind));
    }

    final galvanic = await _galvanic(tester, units);
    await _tap(
      tester,
      find.byKey(ValueKey('type:${galvanic.typeKey}')),
      () => true,
    );
    await typeScrolled(tester, _input('cellMade'), '2026-08');
    await typeScrolled(tester, _input('cellInstalled'), '2026-09-01');
    await _tap(
      tester,
      find.byKey(const Key('saveCell')),
      () =>
          find.byType(CellFormScreen).evaluate().isEmpty &&
          _unitRead(tester) &&
          find.textContaining('2026-08').evaluate().isNotEmpty,
    );
    expect(find.byType(UnitScreen), findsOneWidget);

    final detail = (await tester.runAsync(() => units.unit(unitId, _today)))!;
    final cell = detail.today.positions.first.cells.single.cell;
    expect(cell.manufactureDate, ManufactureDate.month(2026, 8));
    expect(cell.manufactureDate!.day, isNull);
    expect(cell.installationDate, CalendarDate(2026, 9, 1));
    expect(cell.cellTypeId, galvanic.id);
    final row = find.byKey(ValueKey('cell:${cell.id}'));
    await scrollTo(tester, row);
    expect(
      find.descendant(
        of: row,
        matching: find.text(
          '${_en.cellMadeOn('2026-08')}\n${_en.cellInstalledOn('2026-09-01')}',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('CELL-24 and CELL-25 on the screen of a cell, on the shipped '
      'files: a galvanic cell with no manufacture date shows the information '
      'that it is missing; it stays while the date is empty, and goes once '
      'the date is given through the correction of the cell. '
      '$_noManufacture $_staysWhileEmpty', (tester) async {
    final data = await _start(tester);
    final units = (await tester.runAsync(data.units))!;
    final unitId = await _unit(tester, units, data);
    final galvanic = await _galvanic(tester, units);
    final cellId = (await tester.runAsync(
      () => units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: galvanic.id,
          position: 1,
          // TEST FIXTURE: an invented date.
          installationDate: CalendarDate(2026, 11, 20),
        ),
      ),
    ))!;
    unawaited(
      UnitsRoutes.openCell(tester.element(find.byType(HomeScreen)), cellId),
    );
    await settleOnData(tester, until: () => _cellRead(tester));

    final missing = _en.warningLine(
      _en.warningLevelInfo,
      _en.cellManufactureDateMissing,
    );
    List<NoticeBox> boxes() => tester
        .widgetList<NoticeBox>(
          find.descendant(
            of: find.byKey(const Key('cellWarnings')),
            matching: find.byType(NoticeBox),
          ),
        )
        .toList();
    expect([for (final b in boxes()) b.text], contains(missing));
    expect(boxes().singleWhere((b) => b.text == missing).style, _colours.info);

    // A correction that leaves the date empty: the info stays.
    await _tap(
      tester,
      find.byKey(const Key('correctCell')),
      () => _formRead(tester),
    );
    await typeScrolled(tester, _input('cellInstalled'), '2026-11-21');
    await _tap(
      tester,
      find.byKey(const Key('saveCell')),
      () =>
          find.byType(CellFormScreen).evaluate().isEmpty &&
          _cellRead(tester) &&
          find.text(_en.cellInstalledOn('2026-11-21')).evaluate().isNotEmpty,
    );
    expect([for (final b in boxes()) b.text], contains(missing));

    // The date given: the info goes.
    await _tap(
      tester,
      find.byKey(const Key('correctCell')),
      () => _formRead(tester),
    );
    await typeScrolled(tester, _input('cellMade'), '2026-08');
    await _tap(
      tester,
      find.byKey(const Key('saveCell')),
      () =>
          find.byType(CellFormScreen).evaluate().isEmpty &&
          _cellRead(tester) &&
          find.text(_en.cellMadeOn('2026-08')).evaluate().isNotEmpty,
    );
    expect([for (final b in boxes()) b.text], isNot(contains(missing)));
    final stored = (await tester.runAsync(() => units.cell(cellId, _today)))!;
    expect(stored.cell.manufactureDate, ManufactureDate.month(2026, 8));
  });

  testWidgets('CHK-17, CELL-19 and CELL-01 on the shipped files: the change '
      'of the cell at one position, dated today by one touch, removes that '
      'cell on today and installs a new one there, with a number of its own; '
      'the cell at another position is untouched; the screen of the unit '
      'shows the new cell at its position and the old one among the removed '
      'cells, each opening its own screen. $_changedNow $_oneByOne '
      '$_identity', (tester) async {
    final data = await _start(tester);
    final units = (await tester.runAsync(data.units))!;
    final unitId = await _unit(tester, units, data);
    final galvanic = await _galvanic(tester, units);
    final (first, second) = (await tester.runAsync(() async {
      // TEST FIXTURE: invented dates.
      final a = await units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: galvanic.id,
          position: 1,
          installationDate: CalendarDate(2026, 1, 10),
        ),
      );
      final b = await units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: galvanic.id,
          position: 2,
          installationDate: CalendarDate(2026, 1, 11),
        ),
      );
      return (a, b);
    }))!;
    unawaited(
      AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
    );
    await settleOnData(tester, until: () => _unitRead(tester));
    await _tap(
      tester,
      find.byKey(const ValueKey('changeCell:1')),
      () => find.byKey(const Key('confirmChangeCell')).evaluate().isNotEmpty,
    );
    expect(find.byType(ChangeCellScreen), findsOneWidget);
    await _tap(
      tester,
      find.byKey(const Key('confirmChangeCell')),
      () =>
          find.byType(ChangeCellScreen).evaluate().isEmpty &&
          _unitRead(tester) &&
          find.byKey(ValueKey('removedCell:$first')).evaluate().isNotEmpty,
    );
    expect(find.byType(UnitScreen), findsOneWidget);

    final detail = (await tester.runAsync(() => units.unit(unitId, _today)))!;
    final atOne = detail.today.positions[0].cells.single.cell;
    final atTwo = detail.today.positions[1].cells.single.cell;
    expect(atOne.id, isNot(first));
    expect(atOne.installationDate, _today);
    expect(atOne.cellTypeId, galvanic.id);
    expect(atTwo.id, second);
    expect(atTwo.installationDate, CalendarDate(2026, 1, 11));
    final removed = detail.removedCells.single;
    expect(removed.id, first);
    expect(removed.removalDate, _today);

    await scrollTo(tester, find.byKey(ValueKey('cell:${atOne.id}')));
    expect(find.byKey(ValueKey('cell:${atOne.id}')), findsOneWidget);
    await _tap(
      tester,
      find.byKey(ValueKey('removedCell:$first')),
      () => _cellRead(tester),
    );
    expect(tester.widget<CellScreen>(find.byType(CellScreen)).cellId, first);
    expect(find.text(_en.cellRemovedNotice(_today.format())), findsOneWidget);
    expect(find.text(_en.cellInstalledOn('2026-01-10')), findsOneWidget);
    await tester.pageBack();
    await settleOnData(tester, until: () => _unitRead(tester));
    await _tap(
      tester,
      find.byKey(ValueKey('cell:${atOne.id}')),
      () => _cellRead(tester),
    );
    expect(tester.widget<CellScreen>(find.byType(CellScreen)).cellId, atOne.id);
    expect(find.text(_en.cellInstalledOn(_today.format())), findsOneWidget);
    expect(find.byKey(const Key('cellRemovedNotice')), findsNothing);
  });
}
