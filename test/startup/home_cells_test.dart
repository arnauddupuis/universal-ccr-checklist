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

// The warnings of the age of the cells on the home screen, on the SHIPPED
// files of assets/checklists/ (generated from the content sheets by
// tools/check.sh), seeded into a real database in a temporary folder of this
// machine. The units and the cells are written through the repository of the
// units, as the screens of task I will write them; the home screen reads
// them through its view model, and the day is given by a clock of the test
// (AppDay), moved by a return of the application to the foreground.
//
// No limit, level or number of months is typed here. Each expected day is
// what the rules give for the cell (`UnitsRepository.cell(...).dates`, from
// `ageLimitDates`); each expected number is read from the shipped cell types
// file; each expected sentence is built from the translation files. TEST
// FIXTURES, INVENTED: the names of the units, the installation and
// manufacture dates of the cells, and the starting day of the clock.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeData;
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_view_model.dart';

import 'application_data_test.dart' show TemporaryDatabaseLocation;
import 'start_up_data_test.dart'
    show settleOnData, startOnData, temporaryFolder;

// ------------------------------------------------- the sentences quoted

const _endOfLife =
    'REQUIREMENTS.md, line 179: "We need to display a warning when the '
    'cells are nearing their end of life. The warning is shown on '
    'the home screen, during the checklist and as a notification." (the home '
    'screen: the checklist is milestone M5, the notification is the '
    'scheduler)';
const _startsBefore =
    'REQUIREMENTS.md, line 179: "It starts 1 month before the limit, which '
    'seems sufficient to order new cells:"';
const _twoLevels =
    'REQUIREMENTS.md, line 179: "an info (blue) during that month, then a '
    'warning (orange) at the limit."';
const _threeLimits =
    'REQUIREMENTS.md, line 179: "It applies to the three age limits '
    '(installation, manufacture, solid state)."';
const _noManufacture =
    'REQUIREMENTS.md, line 135: "When a cell has no manufacture date, the '
    'warning from the manufacture date cannot be shown: a warning tells the '
    'user that the cell is missing its manufacture date,"';
const _staysWhileEmpty =
    'REQUIREMENTS.md, line 135: "and it stays as long as the date is empty."';
const _noManufactureInfo =
    'REQUIREMENTS.md, line 135: "and it stays as long as the date is empty. '
    'It is an info (blue)."';
const _noInstallation =
    'REQUIREMENTS.md, line 135: "A cell without an installation date gets a '
    'warning that says so. It is an info (blue): if the cell is too old, the '
    'linearity check will show it."';
const _draft =
    'REQUIREMENTS.md, line 32: "On a unit that I have not validated yet, the '
    'application shows a visible notice, for example "Draft, not validated: '
    'do not use it for a dive"."';
const _onlyOne =
    'REQUIREMENTS.md, line 165: "(if only one unit is owned it is the default '
    'one)"';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final WarningLevelColours _colours = AppThemes.light
    .extension<WarningLevelColours>()!;

/// One of the four themes, as the phone asks for it.
typedef _Theme = ({
  String name,
  Brightness brightness,
  bool highContrast,
  ThemeData theme,
});

/// The four themes (CHK-44 is tested in each: the map of task G, section 2).
final List<_Theme> _themes = [
  (
    name: 'light',
    brightness: Brightness.light,
    highContrast: false,
    theme: AppThemes.light,
  ),
  (
    name: 'dark',
    brightness: Brightness.dark,
    highContrast: false,
    theme: AppThemes.dark,
  ),
  (
    name: 'light high contrast',
    brightness: Brightness.light,
    highContrast: true,
    theme: AppThemes.lightHighContrast,
  ),
  (
    name: 'dark high contrast',
    brightness: Brightness.dark,
    highContrast: true,
    theme: AppThemes.darkHighContrast,
  ),
];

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

/// The shipped level of the cell type of [kind] that counts [quantity], read
/// from the shipped cell types file: its key, its number and its unit.
({String key, int number, FormatUnit unit}) _shippedLevel(
  CellTypesFile file,
  CellKind kind,
  Quantity quantity,
) {
  final type = file.cellTypes.singleWhere((t) => t.kind.valueOrNull == kind);
  final level = file.levels.singleWhere(
    (l) =>
        l.quantity == quantity &&
        (l.cellType == Known<String?>(type.id) ||
            l.cellType == const Known<String?>(null)),
  );
  final limit = level.limit as BoundLimit;
  final number = limit.number.valueOrNull!;
  expect(number.fitsScaledInt(0), isTrue, reason: level.id);
  return (
    key: level.id,
    number: number.toScaledInt(0),
    unit: limit.unit.valueOrNull!,
  );
}

/// The words of a shipped limit, as the home screen writes it.
String _count(({String key, int number, FormatUnit unit}) level) =>
    switch (level.unit) {
      FormatUnit.months => _en.ageMonths(level.number),
      FormatUnit.years => _en.ageYears(level.number),
      _ => throw StateError('an age limit in ${level.unit}'),
    };

/// One home screen on the shipped files, with a clock that the test moves.
class _Scene {
  _Scene(this.tester, this.data, this.content);

  final WidgetTester tester;
  final DatabaseApplicationData data;
  final ShippedContent content;
  late UnitsRepository units;
  late int modelId;
  late int cellCount;
  late Map<CellKind, int> typeIds;

  /// TEST FIXTURE: the moment the clock gives, invented.
  static DateTime now = DateTime(2026, 12, 7, 10);

  static Future<_Scene> open(WidgetTester tester) async {
    now = DateTime(2026, 12, 7, 10);
    final files = _shipped();
    final location = TemporaryDatabaseLocation(temporaryFolder());
    final data = await startOnData(tester, location, files, clock: () => now);
    final scene = _Scene(tester, data, decodeShippedFiles(files));
    await tester.runAsync(() async {
      scene.units = await data.units();
      final models = await (await data.catalogue()).shippedModels();
      final model = models.firstWhere((m) => m.cellsByDefault != null);
      scene.modelId = model.modelId!;
      scene.cellCount = model.cellsByDefault!;
      scene.typeIds = {
        for (final t in await scene.units.cellTypesOffered())
          t.kind.valueOrNull!: t.id,
      };
    });
    addTearDown(() async {
      // The screens go first, so that no read runs on a closed database.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(data.close);
    });
    return scene;
  }

  /// Runs [write] on the database, then lets the change signal bring the
  /// read of the home screen, and waits until it ends.
  Future<T> write<T>(Future<T> Function(UnitsRepository units) write) async {
    final result = await tester.runAsync(() => write(units));
    await settle();
    return result as T;
  }

  /// Waits until the home screen has no read running.
  Future<void> settle() => settleOnData(
    tester,
    until: () =>
        !tester.element(find.byType(HomeScreen)).read<HomeViewModel>().reading,
  );

  /// Moves the clock to noon of [day] and brings the application back to
  /// the foreground: the home screen reads on that day.
  Future<void> goTo(CalendarDate day) async {
    now = DateTime(day.year, day.month, day.day, 12);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle();
  }

  /// The dates of the age limit of [quantity] of the cell [cellId], as the
  /// repository gives them from the rules.
  Future<AgeDated> dates(int cellId, Quantity quantity) async {
    final detail = await tester.runAsync(
      () => units.cell(cellId, CalendarDate.fromDateTime(now)),
    );
    final dates = detail!.dates! as CellDatesRead;
    return dates.dates.limits
            .singleWhere((l) => l.quantity == quantity)
            .schedule
        as AgeDated;
  }

  /// The boxes on the home screen, with their texts.
  List<NoticeBox> boxes() =>
      tester.widgetList<NoticeBox>(find.byType(NoticeBox)).toList();

  /// The box whose text is [text], exactly one.
  NoticeBox box(String text) => boxes().singleWhere(
    (b) => b.text == text,
    orElse: () {
      fail('no box "$text" among ${[for (final b in boxes()) b.text]}');
    },
  );
}

CalendarDate _given(AgeDay? day) => (day! as AgeDayGiven).day!;

CalendarDate _dayBefore(CalendarDate day) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day - 1));

void main() {
  late CellTypesFile cellTypes;

  setUpAll(() {
    cellTypes = decodeShippedFiles(_shipped()).cellTypes;
  });

  for (final theme in _themes) {
    testWidgets(
      'CHK-19, CHK-43, CHK-44, in the ${theme.name} theme: a galvanic '
      'cell nearing the age limit from its installation: nothing the day '
      'before the time before the limit starts, an info in blue from its '
      'first day, a warning in orange from the day of the limit. $_endOfLife '
      '$_startsBefore $_twoLevels',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue =
            theme.brightness;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(highContrast: theme.highContrast);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final colours = theme.theme.extension<WarningLevelColours>()!;
        final scene = await _Scene.open(tester);
        final level = _shippedLevel(
          cellTypes,
          CellKind.galvanic,
          Quantity.ageFromInstallation,
        );
        final cellId = await scene.write((units) async {
          final unitId = await units.addUnit(
            modelId: scene.modelId,
            name: 'Fixture unit',
            cellCount: scene.cellCount,
          );
          return units.addCell(
            NewCell(
              unitId: unitId,
              cellTypeId: scene.typeIds[CellKind.galvanic]!,
              position: 1,
              // TEST FIXTURES: invented dates.
              manufactureDate: ManufactureDate.month(2026, 11),
              installationDate: CalendarDate(2026, 11, 20),
            ),
          );
        });
        final dates = await scene.dates(cellId, Quantity.ageFromInstallation);
        final nearing = _given(dates.nearingFrom);
        final reached = _given(dates.reachedFrom);
        final manufacture = await scene.dates(
          cellId,
          Quantity.ageFromManufacture,
        );
        expect(
          _given(manufacture.nearingFrom).isAfter(reached),
          isTrue,
          reason: 'the fixture keeps the other limit out of the way',
        );

        final nearingText = _en.warningLine(
          _en.warningLevelInfo,
          _en.cellAgeNearingInstallation(_count(level), reached.format()),
        );
        final reachedText = _en.warningLine(
          _en.warningLevelWarning,
          _en.cellAgeReachedInstallation(_count(level)),
        );

        await scene.goTo(_dayBefore(nearing));
        expect(find.byType(HomeScreen), findsOneWidget);
        expect(
          Theme.of(tester.element(find.byType(HomeScreen))).colorScheme,
          theme.theme.colorScheme,
        );
        // Every box counts, a neutral one too: only the draft notice of the
        // model, which is not about the cell.
        expect([
          for (final b in scene.boxes())
            if (b.text != _en.homeDraftNotice) b.text,
        ], isEmpty);

        await scene.goTo(nearing);
        final info = scene.box(nearingText);
        expect(info.style, same(colours.info));
        expect(info.text, startsWith(_en.warningLevelInfo));

        await scene.goTo(_dayBefore(reached));
        expect(scene.box(nearingText).style, same(colours.info));

        await scene.goTo(reached);
        final warning = scene.box(reachedText);
        expect(warning.style, same(colours.warning));
        expect(warning.text, startsWith(_en.warningLevelWarning));
        expect(scene.boxes().where((b) => b.text == nearingText), isEmpty);
      },
    );
  }

  testWidgets('CHK-45: each of the three age limits raises its warning on '
      'the home screen, and each says which limit it is. $_threeLimits', (
    tester,
  ) async {
    final scene = await _Scene.open(tester);
    // The words of the time before each limit (decision D100 (c)): "end
    // of life" only for the galvanic cell from its installation.
    final cases = [
      (
        CellKind.galvanic,
        Quantity.ageFromInstallation,
        // TEST FIXTURES: invented dates.
        ManufactureDate.month(2026, 11),
        CalendarDate(2026, 11, 20),
        _en.cellAgeNearingInstallation,
      ),
      (
        CellKind.galvanic,
        Quantity.ageFromManufacture,
        ManufactureDate.month(2025, 2),
        CalendarDate(2026, 11, 20),
        _en.cellAgeNearingLimitManufacture,
      ),
      (
        CellKind.solidState,
        Quantity.ageFromInstallation,
        ManufactureDate.month(2026, 11),
        CalendarDate(2026, 11, 20),
        _en.cellAgeNearingLimitInstallation,
      ),
    ];
    final unitId = await scene.write(
      (units) => units.addUnit(
        modelId: scene.modelId,
        name: 'Fixture unit',
        cellCount: scene.cellCount,
      ),
    );
    expect(scene.cellCount, greaterThanOrEqualTo(cases.length));
    for (final (i, (kind, quantity, manufacture, installation, nearingText))
        in cases.indexed) {
      final level = _shippedLevel(cellTypes, kind, quantity);
      final cellId = await scene.write(
        (units) => units.addCell(
          NewCell(
            unitId: unitId,
            cellTypeId: scene.typeIds[kind]!,
            position: i + 1,
            manufactureDate: manufacture,
            installationDate: installation,
          ),
        ),
      );
      final dates = await scene.dates(cellId, quantity);
      final reached = _given(dates.reachedFrom);
      final installationLimit = quantity == Quantity.ageFromInstallation;
      await scene.goTo(_given(dates.nearingFrom));
      scene.box(
        _en.warningLine(
          _en.warningLevelInfo,
          nearingText(_count(level), reached.format()),
        ),
      );
      await scene.goTo(reached);
      scene.box(
        _en.warningLine(
          _en.warningLevelWarning,
          installationLimit
              ? _en.cellAgeReachedInstallation(_count(level))
              : _en.cellAgeReachedManufacture(_count(level)),
        ),
      );
      await scene.write(
        (units) => units.setRemovalDate(cellId, CalendarDate(2026, 11, 20)),
      );
    }
  });

  testWidgets('CELL-24, CELL-25, CELL-26: a galvanic cell with no '
      'manufacture date: an info that says so, in blue, and no warning from '
      'the manufacture date, also once every limit is long past; it stays '
      'on another day, and goes once the date is entered, with no restart. '
      '$_noManufacture $_staysWhileEmpty $_noManufactureInfo', (tester) async {
    final scene = await _Scene.open(tester);
    final missingText = _en.warningLine(
      _en.warningLevelInfo,
      _en.cellManufactureDateMissing,
    );
    final unitId = await scene.write(
      (units) => units.addUnit(
        modelId: scene.modelId,
        name: 'Fixture unit',
        cellCount: scene.cellCount,
      ),
    );
    final type = scene.typeIds[CellKind.galvanic]!;
    // TEST FIXTURE: an invented installation date.
    final installation = CalendarDate(2026, 11, 20);
    final cellId = await scene.write(
      (units) => units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: type,
          position: 1,
          installationDate: installation,
        ),
      ),
    );
    final missing = scene.box(missingText);
    expect(missing.style, same(_colours.info));

    // Far past every limit (the installation limit plus as much again):
    // the limit from the installation is reached, nothing comes from the
    // manufacture date.
    final installationDates = await scene.dates(
      cellId,
      Quantity.ageFromInstallation,
    );
    final reached = _given(installationDates.reachedFrom);
    final far = CalendarDate.fromDateTime(
      reached.toDateTime().add(
        reached.toDateTime().difference(installation.toDateTime()),
      ),
    );
    await scene.goTo(far);
    final level = _shippedLevel(
      cellTypes,
      CellKind.galvanic,
      Quantity.ageFromInstallation,
    );
    expect(
      [
        for (final b in scene.boxes())
          if (b.text != _en.homeDraftNotice) b.text,
      ],
      unorderedEquals([
        _en.warningLine(
          _en.warningLevelWarning,
          _en.cellAgeReachedInstallation(_count(level)),
        ),
        missingText,
      ]),
    );
    expect(scene.box(missingText).style, same(_colours.info));

    // The date is entered: the info goes at once.
    await scene.write(
      (units) => units.correctCell(
        cellId,
        cellTypeId: type,
        position: 1,
        manufactureDate: ManufactureDate.month(2026, 11),
        installationDate: installation,
      ),
    );
    expect(scene.boxes().where((b) => b.text == missingText), isEmpty);
  });

  testWidgets('CELL-33: a cell with no installation date: an info that says '
      'so, in blue. $_noInstallation', (tester) async {
    final scene = await _Scene.open(tester);
    await scene.write((units) async {
      final unitId = await units.addUnit(
        modelId: scene.modelId,
        name: 'Fixture unit',
        cellCount: scene.cellCount,
      );
      await units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: scene.typeIds[CellKind.galvanic]!,
          position: 1,
          manufactureDate: ManufactureDate.month(2026, 11),
        ),
      );
    });
    final box = scene.box(
      _en.warningLine(_en.warningLevelInfo, _en.cellInstallationDateMissing),
    );
    expect(box.style, same(_colours.info));
  });

  testWidgets('PLAT-21: the card of a unit of a model that Arnaud has not '
      'validated carries the draft notice; CHK-01c, the home part only (the '
      'settings are task H): the only unit is shown as the default one. '
      '$_draft $_onlyOne', (tester) async {
    final scene = await _Scene.open(tester);
    final model = scene.content.models.singleWhere(
      (m) => m.loaded.file.model.id == 'sidewinder',
      orElse: () => scene.content.models.first,
    );
    expect(model.loaded.sheetStatus, isNot(SheetStatus.sealed));
    final unitId = await scene.write(
      (units) => units.addUnit(
        modelId: scene.modelId,
        name: 'Fixture unit',
        cellCount: scene.cellCount,
      ),
    );
    final card = find.byKey(ValueKey('unit:$unitId'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(
        of: card,
        matching: find.byKey(const Key('unitDraftNotice')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text(_en.homeDraftNotice)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text(_en.homeDefaultUnit)),
      findsOneWidget,
    );
  });

  testWidgets('an archived unit and a removed cell are not on the home '
      'screen (decisions D40 (k), D43 (l))', (tester) async {
    final scene = await _Scene.open(tester);
    final (kept, archived, cellId) = await scene.write((units) async {
      final kept = await units.addUnit(
        modelId: scene.modelId,
        name: 'Fixture kept unit',
        cellCount: scene.cellCount,
      );
      final archived = await units.addUnit(
        modelId: scene.modelId,
        name: 'Fixture archived unit',
        cellCount: scene.cellCount,
      );
      final cellId = await units.addCell(
        NewCell(
          unitId: kept,
          cellTypeId: scene.typeIds[CellKind.galvanic]!,
          position: 1,
          manufactureDate: ManufactureDate.month(2026, 11),
        ),
      );
      return (kept, archived, cellId);
    });
    expect(find.text('Fixture archived unit'), findsOneWidget);
    final missing = _en.warningLine(
      _en.warningLevelInfo,
      _en.cellInstallationDateMissing,
    );
    scene.box(missing);
    await scene.write(
      (units) => units.archiveUnit(archived, CalendarDate(2026, 12, 7)),
    );
    expect(find.text('Fixture archived unit'), findsNothing);
    expect(find.byKey(ValueKey('unit:$kept')), findsOneWidget);
    await scene.write(
      (units) => units.setRemovalDate(cellId, CalendarDate(2026, 12, 7)),
    );
    expect(scene.boxes().where((b) => b.text == missing), isEmpty);
    // Its only cell removed, none of its cells is entered: one critical
    // warning stands in place of the neutral lines of its positions
    // (Arnaud's answer R10, docs/step-7/questions-for-arnaud.md, line 330).
    expect(find.text(_en.homeCellNotEntered(1)), findsNothing);
    scene.box(
      _en.warningLine(_en.warningLevelCritical, _en.homeCellsNotEntered),
    );
  });

  testWidgets('R10, answered (docs/step-7/questions-for-arnaud.md, line '
      '330: "a) yes. b) critical."): a unit whose cells are not entered, none '
      'of them, gets ONE critical warning in place of the neutral line of '
      'each position; a unit with some of them entered waits for FU3 '
      '(test/ui/units/cells_not_entered_test.dart)', (tester) async {
    final scene = await _Scene.open(tester);
    await scene.write(
      (units) => units.addUnit(
        modelId: scene.modelId,
        name: 'Fixture unit',
        cellCount: scene.cellCount,
      ),
    );
    for (var p = 1; p <= scene.cellCount; p++) {
      expect(find.text(_en.homeCellNotEntered(p)), findsNothing);
    }
    expect(
      [
        for (final b in scene.boxes())
          if (b.text != _en.homeDraftNotice) b.text,
      ],
      [_en.warningLine(_en.warningLevelCritical, _en.homeCellsNotEntered)],
    );
  });

  testWidgets('present behaviour, not decided (Q2, Q4): a solid state sensor '
      'gets no warning from its manufacture date, whose level is open, also '
      'long after; with no manufacture date, it gets the info that the date '
      'is missing', (tester) async {
    final scene = await _Scene.open(tester);
    final type = scene.typeIds[CellKind.solidState]!;
    final unitId = await scene.write(
      (units) => units.addUnit(
        modelId: scene.modelId,
        name: 'Fixture unit',
        cellCount: scene.cellCount,
      ),
    );
    // TEST FIXTURES: invented dates.
    await scene.write(
      (units) => units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: type,
          position: 1,
          manufactureDate: ManufactureDate.month(2000, 1),
          installationDate: CalendarDate(2026, 11, 20),
        ),
      ),
    );
    // No warning of its age; the one box is the warning of a solid state
    // sensor on a model that does not officially support them (Arnaud's
    // answer R9, docs/step-7/questions-for-arnaud.md, line 326).
    expect(
      [
        for (final b in scene.boxes())
          if (b.text != _en.homeDraftNotice) b.text,
      ],
      [
        _en.warningLine(
          _en.warningLevelWarning,
          _en.cellSolidStateNotSupported,
        ),
      ],
    );
    await scene.write(
      (units) => units.addCell(
        NewCell(
          unitId: unitId,
          cellTypeId: type,
          position: 2,
          installationDate: CalendarDate(2026, 11, 20),
        ),
      ),
    );
    scene.box(
      _en.warningLine(_en.warningLevelInfo, _en.cellManufactureDateMissing),
    );
  });
}
