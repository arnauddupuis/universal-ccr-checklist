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

// Test fixtures for the screens of the units and the cells (task I):
// INVENTED models, units and cells, built as the catalogue and the
// repository give them, and a fake of the units that records what each
// write was given. No number here is a value of the domain: the numbers of
// cells of the invented models are inputs of the tests (3, 4 and 5 follow
// the examples of REQUIREMENTS.md, line 137, only so that a reader
// recognises them; no shipped file is read here), the names say "fixture",
// and the warnings are those of home_fixtures.dart.
import 'dart:async';

import 'package:flutter/rendering.dart'
    show DebugSemanticsDumpOrder, SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show ButtonStyleButton, Key, Scrollable, ScrollableState, TextInputAction;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind, FormatUnit, NamedThing, Quantity, SheetStatus, WarningLevel;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';

import 'app_fixtures.dart';
import 'home_fixtures.dart';

/// TEST FIXTURE: what one `addUnit` was given.
typedef AddedUnit = ({
  int modelId,
  String name,
  int cellCount,
  Set<String> hardwareOptions,
});

/// TEST FIXTURE: the fake of the units, which also keeps what each
/// `addUnit` and `correctUnit` was given (the shared fake records their
/// names only).
class RecordingUnits extends FakeUnitsRepository {
  /// The fake, with [home] on the home screen.
  RecordingUnits({super.home});

  /// What each `addUnit` was given, in order.
  final List<AddedUnit> added = [];

  /// What each `correctUnit` was given, in order.
  final List<(int, UnitCorrection)> corrections = [];

  /// How many times `unit` was read (the home screen reads `unitsToday`).
  int unitReads = 0;

  /// While it is set, every write waits for it to complete before it is
  /// done (a save that runs, decision D56 (e)).
  Completer<void>? holdWrites;

  /// How many writes were asked, counted when each is asked, before it
  /// waits on [holdWrites].
  int writesAsked = 0;

  /// Counts the write, waits on [holdWrites], then runs [write].
  Future<T> _held<T>(Future<T> Function() write) async {
    writesAsked++;
    final hold = holdWrites;
    if (hold != null) await hold.future;
    return write();
  }

  @override
  Future<void> archiveUnit(int unitId, CalendarDate date) =>
      _held(() => super.archiveUnit(unitId, date));

  @override
  Future<void> unarchiveUnit(int unitId) =>
      _held(() => super.unarchiveUnit(unitId));

  @override
  Future<void> deleteUnit(int unitId) => _held(() => super.deleteUnit(unitId));

  @override
  Future<void> deleteCell(int cellId) => _held(() => super.deleteCell(cellId));

  @override
  Future<void> setRemovalDate(int cellId, CalendarDate date) =>
      _held(() => super.setRemovalDate(cellId, date));

  @override
  Future<void> clearRemovalDate(int cellId) =>
      _held(() => super.clearRemovalDate(cellId));

  @override
  Future<UnitDetail?> unit(int unitId, CalendarDate today) {
    unitReads++;
    return super.unit(unitId, today);
  }

  @override
  Future<int> addUnit({
    required int modelId,
    required String name,
    required int cellCount,
    Set<String> hardwareOptions = const {},
  }) {
    added.add((
      modelId: modelId,
      name: name,
      cellCount: cellCount,
      hardwareOptions: hardwareOptions,
    ));
    return _held(
      () => super.addUnit(
        modelId: modelId,
        name: name,
        cellCount: cellCount,
        hardwareOptions: hardwareOptions,
      ),
    );
  }

  @override
  Future<void> correctUnit(int unitId, UnitCorrection correction) {
    corrections.add((unitId, correction));
    return _held(() => super.correctUnit(unitId, correction));
  }

  /// What each `addCell` was given, in order.
  final List<NewCell> addedCells = [];

  /// What each `correctCell` was given, in order.
  final List<CorrectedCell> correctedCells = [];

  /// What each `changeCell` was given, in order.
  final List<ChangedCell> changedCells = [];

  /// The installation dates asked of `recordedChecklistsBefore`, by cell.
  final List<(int, CalendarDate)> countsAsked = [];

  @override
  Future<int> addCell(NewCell cell) {
    addedCells.add(cell);
    return _held(() => super.addCell(cell));
  }

  @override
  Future<void> correctCell(
    int cellId, {
    required int cellTypeId,
    required int position,
    required ManufactureDate? manufactureDate,
    required CalendarDate? installationDate,
  }) {
    correctedCells.add((
      cellId: cellId,
      cellTypeId: cellTypeId,
      position: position,
      manufactureDate: manufactureDate,
      installationDate: installationDate,
    ));
    return _held(
      () => super.correctCell(
        cellId,
        cellTypeId: cellTypeId,
        position: position,
        manufactureDate: manufactureDate,
        installationDate: installationDate,
      ),
    );
  }

  @override
  Future<int> changeCell(
    int unitId,
    int position, {
    required int cellTypeId,
    required CalendarDate date,
    ManufactureDate? manufactureDate,
  }) {
    changedCells.add((
      unitId: unitId,
      position: position,
      cellTypeId: cellTypeId,
      date: date,
      manufactureDate: manufactureDate,
    ));
    return _held(
      () => super.changeCell(
        unitId,
        position,
        cellTypeId: cellTypeId,
        date: date,
        manufactureDate: manufactureDate,
      ),
    );
  }

  @override
  Future<int> recordedChecklistsBefore(
    int cellId,
    CalendarDate newInstallationDate,
  ) {
    countsAsked.add((cellId, newInstallationDate));
    return super.recordedChecklistsBefore(cellId, newInstallationDate);
  }
}

/// TEST FIXTURE: what one `correctCell` was given.
typedef CorrectedCell = ({
  int cellId,
  int cellTypeId,
  int position,
  ManufactureDate? manufactureDate,
  CalendarDate? installationDate,
});

/// TEST FIXTURE: what one `changeCell` was given.
typedef ChangedCell = ({
  int unitId,
  int position,
  int cellTypeId,
  CalendarDate date,
  ManufactureDate? manufactureDate,
});

/// TEST FIXTURE: the number of the invented model of 3 cells only.
const int fixtureThreeModelId = 11;

/// TEST FIXTURE: the number of the invented model of 3 or 4 cells, a
/// draft, with two hardware options.
const int fixtureThreeOrFourModelId = 12;

/// TEST FIXTURE: the number of the invented model of 5 cells only.
const int fixtureFiveModelId = 13;

/// TEST FIXTURE: an invented model whose numbers of cells are not decided.
const String fixtureUndecidedModelKey = 'fixture-undecided';

/// TEST FIXTURE: the invented models of the creation of a unit: one of 3
/// cells only (sealed), one of 3 or 4 cells with 3 by default (a draft,
/// its numbers given in another order than from the smallest, with an
/// option named and an option whose name is not decided), one of 5 cells
/// only, and one whose numbers of cells are not decided.
List<CatalogueModel> fixtureUnitModels() => [
  CatalogueModel(
    modelKey: 'fixture-three',
    modelId: fixtureThreeModelId,
    name: Known(LocalizedText({'en': 'Fixture three', 'fr': 'Trois fictif'})),
    defaultLanguage: 'en',
    sheet: SheetStatus.sealed,
    showsDraftNotice: false,
    lists: const [],
    cellsAllowed: const [3],
    cellsByDefault: 3,
  ),
  CatalogueModel(
    modelKey: 'fixture-three-or-four',
    modelId: fixtureThreeOrFourModelId,
    name: Known(LocalizedText({'en': 'Fixture three or four'})),
    defaultLanguage: 'en',
    sheet: SheetStatus.draft,
    showsDraftNotice: true,
    lists: const [],
    cellsAllowed: const [4, 3],
    cellsByDefault: 3,
    hardwareOptions: [
      NamedThing(
        id: 'fixture.O1',
        name: Known(LocalizedText({'en': 'Fixture controller'})),
      ),
      const NamedThing(id: 'fixture.O2', name: Undecided('fixture.Q9')),
    ],
  ),
  CatalogueModel(
    modelKey: 'fixture-five',
    modelId: fixtureFiveModelId,
    name: Known(LocalizedText({'en': 'Fixture five'})),
    defaultLanguage: 'en',
    sheet: SheetStatus.sealed,
    showsDraftNotice: false,
    lists: const [],
    cellsAllowed: const [5],
    cellsByDefault: 5,
  ),
  CatalogueModel(
    modelKey: fixtureUndecidedModelKey,
    modelId: 14,
    name: Known(LocalizedText({'en': 'Fixture undecided'})),
    defaultLanguage: 'en',
    sheet: SheetStatus.draft,
    showsDraftNotice: true,
    lists: const [],
  ),
];

/// TEST FIXTURE: a catalogue that cannot be read.
class FailingCatalogue implements CatalogueRepository {
  @override
  Future<List<CatalogueModel>> shippedModels() async =>
      throw StateError('fixture: a catalogue that cannot be read');

  @override
  Future<ListAbout?> about(int definitionId) async =>
      throw StateError('fixture: a catalogue that cannot be read');

  @override
  Future<List<ReminderList>?> reminderListsOfUnit(int unitId) async =>
      throw StateError('fixture: a catalogue that cannot be read');

  @override
  Future<ReminderList?> reminderListOfUnit(
    int definitionId,
    int unitId,
  ) async => throw StateError('fixture: a catalogue that cannot be read');

  @override
  Future<List<ReminderList>> remindersAfterCompletion(int runId) async =>
      throw StateError('fixture: a catalogue that cannot be read');
}

/// TEST FIXTURE: an invented unit with its options.
UnitSummary fixtureUnitWith({
  required int id,
  String? name,
  int cellCount = 3,
  bool showsDraftNotice = false,
  CalendarDate? archivedOn,
  List<NamedOption> options = const [],
  bool modelReadable = true,
}) {
  final base = fixtureUnit(
    id: id,
    name: name,
    cellCount: cellCount,
    showsDraftNotice: showsDraftNotice,
    archivedOn: archivedOn,
    modelReadable: modelReadable,
  );
  return UnitSummary(
    id: base.id,
    name: base.name,
    modelId: base.modelId,
    modelKey: base.modelKey,
    modelName: base.modelName,
    cellCount: base.cellCount,
    options: options,
    archivedOn: base.archivedOn,
    showsDraftNotice: base.showsDraftNotice,
  );
}

/// TEST FIXTURE: an invented cell with its dates.
CellView fixtureCellWith({
  required int id,
  required int unitId,
  required int position,
  ManufactureDate? manufactureDate,
  CalendarDate? installationDate,
  CalendarDate? removalDate,
  bool typeShipped = true,
}) {
  final base = fixtureCell(
    id: id,
    unitId: unitId,
    position: position,
    typeShipped: typeShipped,
  );
  return CellView(
    id: base.id,
    unitId: base.unitId,
    position: base.position,
    cellTypeId: base.cellTypeId,
    typeKey: base.typeKey,
    typeName: base.typeName,
    kind: base.kind,
    manufactureDate: manufactureDate,
    installationDate: installationDate,
    removalDate: removalDate,
  );
}

/// TEST FIXTURE: what the screen of [unit] reads: its [positions] (by
/// default, each position from 1 to its number of cells, with no cell),
/// and what the screen of a unit adds.
UnitDetail fixtureUnitDetail(
  UnitSummary unit, {
  List<PositionToday>? positions,
  List<CellView> removedCells = const [],
  bool checklistInProgress = false,
  bool hasRecordedChecklists = false,
  bool modelRetired = false,
  List<int> cellCountsAllowed = const [3],
  List<NamedOption> optionsAllowed = const [],
}) => UnitDetail(
  today: UnitToday(
    unit,
    positions ??
        [for (var p = 1; p <= unit.cellCount; p++) PositionToday(p, const [])],
  ),
  removedCells: removedCells,
  checklistInProgress: checklistInProgress,
  hasRecordedChecklists: hasRecordedChecklists,
  modelRetired: modelRetired,
  cellCountsAllowed: cellCountsAllowed,
  optionsAllowed: optionsAllowed,
);

/// TEST FIXTURE: an info that the cell [cellId] has no manufacture date.
ShownWarning fixtureNoManufactureInfo(int cellId) => ShownWarning(
  fixtureWarning(
    level: WarningLevel.info,
    cause: WarningCause.cellManufactureDateMissing,
    cellId: cellId,
    number: null,
    unit: null,
  ),
);

/// TEST FIXTURE: the unit 7 with every part its screen can show: a long
/// name, the draft notice, a model no longer shipped, a checklist in
/// progress, two options (one with no name), three warnings on its first
/// cell, a cell that cannot be judged, a position with no cell, two cells
/// at one position, a cell beyond its number of cells, and two removed
/// cells; a checklist is recorded on it.
UnitDetail fixtureFullUnitDetail() {
  final unit = fixtureUnitWith(
    id: 7,
    name:
        'Fixture unit with a long invented name that does not fit on one '
        'line of a small phone',
    cellCount: 4,
    showsDraftNotice: true,
    options: [
      NamedOption(
        'fixture.O1',
        Known(LocalizedText({'en': 'Fixture controller'})),
      ),
      const NamedOption('fixture.O3', null),
    ],
  );
  final dates = fixtureBothDates();
  CellToday cell(int id, int position, CellAgeToday age, CellDatesToday? d) =>
      CellToday(
        fixtureCellWith(
          id: id,
          unitId: 7,
          position: position,
          manufactureDate: ManufactureDate.month(2019, 8),
          installationDate: CalendarDate(2020, 1, 1),
        ),
        age,
        d,
      );
  return fixtureUnitDetail(
    unit,
    positions: [
      PositionToday(1, [
        cell(
          71,
          1,
          CellAgeJudged(
            warnings: [
              ShownWarning(
                fixtureWarning(
                  level: WarningLevel.info,
                  cause: WarningCause.cellAgeNearing,
                  cellId: 71,
                ),
              ),
              ShownWarning(
                fixtureWarning(
                  level: WarningLevel.warning,
                  cause: WarningCause.cellAge,
                  cellId: 71,
                  key: fixtureManufactureKey,
                  number: fixtureYears,
                  unit: FormatUnit.years,
                  edited: true,
                ),
                mayBeHigher: const [WaitsFor('fixture.Q2')],
              ),
              ShownWarning(
                fixtureWarning(
                  level: WarningLevel.critical,
                  cause: WarningCause.valueLimit,
                  cellId: 71,
                ),
              ),
            ],
            notDecided: [
              const NotJudged(
                place: RunPlace(cellId: 71),
                what: 'fixture.LV-open',
                why: WaitsFor('fixture.Q3'),
              ),
            ],
          ),
          dates,
        ),
      ]),
      PositionToday(2, [
        cell(72, 2, const CellAgeNotJudged(), const CellDatesNotRead()),
      ]),
      PositionToday(3, const []),
      PositionToday(4, [
        cell(74, 4, fixtureNothing(), dates),
        cell(75, 4, fixtureNothing(), dates),
      ]),
      PositionToday(5, [cell(76, 5, fixtureNothing(), dates)]),
    ],
    removedCells: [
      fixtureCellWith(
        id: 77,
        unitId: 7,
        position: 1,
        installationDate: CalendarDate(2018, 3, 4),
        removalDate: CalendarDate(2020, 1, 1),
      ),
      fixtureCellWith(
        id: 78,
        unitId: 7,
        position: 2,
        typeShipped: false,
        removalDate: CalendarDate(2021, 5, 6),
      ),
    ],
    checklistInProgress: true,
    hasRecordedChecklists: true,
    modelRetired: true,
    cellCountsAllowed: const [3, 4],
    optionsAllowed: [
      NamedOption(
        'fixture.O1',
        Known(LocalizedText({'en': 'Fixture controller'})),
      ),
      const NamedOption('fixture.O2', Undecided('fixture.Q9')),
    ],
  );
}

/// TEST FIXTURE: the unit 8, archived on an invented day, with one cell
/// and no checklist recorded.
UnitDetail fixtureArchivedUnitDetail() {
  final unit = fixtureUnitWith(
    id: 8,
    name: 'Fixture archived unit',
    archivedOn: CalendarDate(2026, 11, 2),
  );
  return fixtureUnitDetail(
    unit,
    positions: [
      PositionToday(1, [
        CellToday(
          fixtureCellWith(id: 81, unitId: 8, position: 1),
          fixtureNothing(),
          fixtureBothDates(),
        ),
      ]),
      PositionToday(2, const []),
      PositionToday(3, const []),
    ],
  );
}

/// TEST FIXTURE: an invented installed cell of the invented solid state type
/// of [fixtureCellTypes] (its second, `fixture.CT-solid`), installed on
/// [installationDate].
CellView fixtureSolidCell({
  required int id,
  required int unitId,
  required int position,
  CalendarDate? installationDate,
}) {
  final type = fixtureCellTypes()[1];
  return CellView(
    id: id,
    unitId: unitId,
    position: position,
    cellTypeId: type.id,
    typeKey: type.typeKey,
    typeName: type.name,
    kind: type.kind,
    manufactureDate: null,
    installationDate: installationDate,
    removalDate: null,
  );
}

/// TEST FIXTURE: the invented cell types offered to a cell: a galvanic one
/// (the type of the invented cells of home_fixtures.dart, number 1), a
/// solid state one, and one whose kind its sheet leaves open.
List<CellTypeChoice> fixtureCellTypes() => [
  CellTypeChoice(
    id: 1,
    typeKey: 'fixture.CT',
    name: Known(LocalizedText({'en': 'Fixture cell type'})),
    kind: const Known(CellKind.galvanic),
  ),
  CellTypeChoice(
    id: 2,
    typeKey: 'fixture.CT-solid',
    name: Known(LocalizedText({'en': 'Fixture solid type'})),
    kind: const Known(CellKind.solidState),
  ),
  CellTypeChoice(
    id: 3,
    typeKey: 'fixture.CT-open',
    name: const Undecided('fixture.Q5'),
    kind: const Undecided('fixture.Q6'),
  ),
];

/// TEST FIXTURE: an invented day of the dates of the age limits.
final CalendarDate fixtureNearingDay = CalendarDate(2030, 10, 9);

/// TEST FIXTURE: the dates of the age limits of a cell, one of each kind
/// that the rules give: a limit edited by the diver with both its days, a
/// day and a level left open, a level that may be higher, a level on the
/// low side with and without its day, a limit never reached, a limit with
/// no date to count from, a limit left open by a question and one that
/// cannot be counted, and a day that the application cannot write.
CellDatesRead fixtureEveryDates() => CellDatesRead(
  CellAgeDates([
    AgeLimitDates(
      fixtureInstallationKey,
      Quantity.ageFromInstallation,
      AgeDated(
        from: CalendarDate(2020, 1, 1),
        limitDate: fixtureReachedDay,
        limitDateRaises: true,
        reachedFrom: AgeDayGiven(fixtureReachedDay),
        reachedLevel: AgeWarningLevel(WarningLevel.warning),
        nearingFrom: AgeDayGiven(fixtureNearingDay),
        nearingLevel: AgeWarningLevel(WarningLevel.info),
        editedByUser: true,
      ),
    ),
    AgeLimitDates(
      fixtureManufactureKey,
      Quantity.ageFromManufacture,
      AgeDated(
        from: CalendarDate(2019, 8, 28),
        limitDate: fixtureReachedDay,
        limitDateRaises: null,
        reachedFrom: const AgeDayNotDecided(WaitsFor('fixture.Q1')),
        reachedLevel: AgeWarningLevel(WarningLevel.warning),
        nearingFrom: AgeDayGiven(fixtureNearingDay),
        nearingLevel: const AgeLevelNotDecided(
          Because(NotJudgedReason.generalRuleMissing),
        ),
        editedByUser: false,
      ),
    ),
    AgeLimitDates(
      'fixture.LV-at-least',
      Quantity.ageFromInstallation,
      AgeDated(
        from: CalendarDate(2020, 1, 1),
        limitDate: fixtureReachedDay,
        limitDateRaises: true,
        reachedFrom: AgeDayGiven(fixtureReachedDay),
        reachedLevel: AgeWarningLevel(
          WarningLevel.warning,
          mayBeHigher: const [WaitsFor('fixture.Q2')],
        ),
        nearingFrom: null,
        nearingLevel: null,
        editedByUser: false,
      ),
    ),
    AgeLimitDates(
      'fixture.LV-low',
      Quantity.ageFromInstallation,
      AgeDatedLow(
        from: CalendarDate(2020, 1, 1),
        limitDate: fixtureNearingDay,
        limitDateRaises: true,
        level: AgeWarningLevel(WarningLevel.critical),
      ),
    ),
    AgeLimitDates(
      'fixture.LV-low-every-day',
      Quantity.ageFromInstallation,
      AgeDatedLow(
        from: CalendarDate(2020, 1, 1),
        limitDate: null,
        limitDateRaises: true,
        level: AgeWarningLevel(WarningLevel.info),
      ),
    ),
    const AgeLimitDates(
      'fixture.LV-never',
      Quantity.ageFromInstallation,
      AgeNeverReached(),
    ),
    const AgeLimitDates(
      'fixture.LV-no-date',
      Quantity.ageFromManufacture,
      AgeNoDate(WarningCause.cellManufactureDateMissing),
    ),
    const AgeLimitDates(
      'fixture.LV-open',
      Quantity.ageFromInstallation,
      AgeNotDated(WaitsFor('fixture.Q3')),
    ),
    const AgeLimitDates(
      'fixture.LV-broken',
      Quantity.ageFromInstallation,
      AgeNotDated(Because(NotJudgedReason.ageNotABound)),
    ),
    AgeLimitDates(
      'fixture.LV-far',
      Quantity.ageFromInstallation,
      AgeDated(
        from: CalendarDate(2020, 1, 1),
        limitDate: CalendarDate.maximum,
        limitDateRaises: false,
        reachedFrom: const AgeDayGiven(null),
        reachedLevel: AgeWarningLevel(WarningLevel.warning),
        nearingFrom: null,
        nearingLevel: null,
        editedByUser: false,
      ),
    ),
  ]),
);

/// TEST FIXTURE: what the screen of [cell] of [unit] reads.
CellDetail fixtureCellDetail(
  CellView cell, {
  UnitSummary? unit,
  CellAgeToday? age,
  CellDatesToday? dates,
}) => CellDetail(
  cell: cell,
  unit: unit ?? fixtureUnitWith(id: cell.unitId),
  age: cell.installed ? (age ?? fixtureNothing()) : null,
  dates: cell.installed ? (dates ?? fixtureBothDates()) : null,
);

/// TEST FIXTURE: the cell 71 of the unit 7 with every part its screen can
/// show: the draft notice of its unit, its manufacture date as a month, the
/// warnings and the open level of the first cell of the unit 7, and the
/// dates of every kind of age limit.
CellDetail fixtureFullCellDetail() {
  final unit = fixtureFullUnitDetail();
  final first = unit.today.positions.first.cells.single;
  return CellDetail(
    cell: first.cell,
    unit: unit.today.unit,
    age: first.age,
    dates: fixtureEveryDates(),
  );
}

/// TEST FIXTURE: the cell 77 of the unit 7, removed.
CellDetail fixtureRemovedCellDetail() => fixtureCellDetail(
  fixtureFullUnitDetail().removedCells.first,
  unit: fixtureFullUnitDetail().today.unit,
);

/// TEST FIXTURE: units of the fake that give [units] and [cells], by
/// number, and the invented cell types.
RecordingUnits fixtureCellUnits({
  List<UnitDetail> units = const [],
  List<CellDetail> cells = const [],
}) => RecordingUnits()
  ..units = {for (final d in units) d.today.unit.id: d}
  ..cells = {for (final c in cells) c.cell.id: c}
  ..cellTypes = fixtureCellTypes();

/// TEST FIXTURE: data whose units are [units] and whose catalogue is
/// [models] (the invented models of the creation of a unit by default).
FixedApplicationData fixtureUnitsData({
  RecordingUnits? units,
  List<CatalogueModel>? models,
}) => FixedApplicationData(
  catalogue: FixedCatalogue(models ?? fixtureUnitModels()),
  units: units ?? RecordingUnits(),
);

/// Brings [finder] into view: scrolled to in the list of the screen when it
/// is not built yet (a list builds only what is near its view).
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // From the top of the list, then down until it is built.
    final list = find.byType(Scrollable).first;
    tester.state<ScrollableState>(list).position.jumpTo(0);
    await tester.pumpAndSettle();
  }
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// Taps [finder], scrolled to first, and waits.
Future<void> tapScrolled(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Types [text] in [finder], scrolled to first, and waits.
Future<void> typeScrolled(
  WidgetTester tester,
  Finder finder,
  String text,
) async {
  await scrollTo(tester, finder);
  await tester.enterText(finder, text);
  await tester.pumpAndSettle();
}

/// The semantics nodes from the node of [of] down, in the order a screen
/// reader reads them (the traversal order), each after its parent; a node
/// merged into its parent is read with it, not on its own, and is left out.
List<SemanticsNode> readNodes(WidgetTester tester, Finder of) {
  final out = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (!node.isMergedIntoParent) out.add(node);
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      visit(child);
    }
  }

  visit(tester.getSemantics(of));
  return out;
}

/// The labels that a screen reader reads from the node of [of] down, in its
/// order (the nodes with no label are left out).
List<String> readLabels(WidgetTester tester, Finder of) => [
  for (final node in readNodes(tester, of))
    if (node.label.isNotEmpty) node.label,
];

/// The one node from the node of [of] down whose label is [label].
SemanticsNode nodeLabelled(WidgetTester tester, Finder of, String label) =>
    readNodes(tester, of).singleWhere((n) => n.label == label);

/// Holds that a write of [units] runs, asked once by a touch on [button],
/// and that nothing more is written while it runs (decision D56 (e)): the
/// button is disabled and says [running]; a second touch writes nothing;
/// the done key of the keyboard in [field], when given, writes nothing;
/// back neither leaves [screen] nor asks whether to leave it.
Future<void> expectWriteHeld(
  WidgetTester tester,
  RecordingUnits units, {
  required Key button,
  required String running,
  required Type screen,
  Finder? field,
}) async {
  expect(units.writesAsked, 1, reason: 'the first touch asks one write');
  final shown = find.byKey(button);
  expect(
    find.descendant(of: shown, matching: find.text(running)),
    findsOneWidget,
  );
  final pressable = find.descendant(
    of: shown,
    matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
  );
  expect(tester.widget<ButtonStyleButton>(pressable).onPressed, isNull);
  // A screen reader reads it by what it says while it runs: it keeps a
  // name (decision D58 (c); fault N13).
  final semantics = tester.ensureSemantics();
  expect(tester.getSemantics(pressable).label, running);
  semantics.dispose();
  await tester.tap(shown, warnIfMissed: false);
  await tester.pumpAndSettle();
  expect(units.writesAsked, 1, reason: 'a second touch writes nothing');
  if (field != null) {
    await tester.showKeyboard(field);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(units.writesAsked, 1, reason: 'the done key writes nothing');
  }
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
  expect(find.byType(screen), findsOneWidget, reason: 'back waits');
  expect(find.byKey(const Key('formLeave')), findsNothing);
  expect(units.writesAsked, 1);
}
