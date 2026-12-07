// Test fixtures for the screens of the units and the cells (task I):
// INVENTED models, units and cells, built as the catalogue and the
// repository give them, and a fake of the units that records what each
// write was given. No number here is a value of the domain: the numbers of
// cells of the invented models are inputs of the tests (3, 4 and 5 follow
// the examples of REQUIREMENTS.md, line 137, only so that a reader
// recognises them; no shipped file is read here), the names say "fixture",
// and the warnings are those of home_fixtures.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scrollable, ScrollableState;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show FormatUnit, NamedThing, SheetStatus, WarningLevel;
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
    return super.addUnit(
      modelId: modelId,
      name: name,
      cellCount: cellCount,
      hardwareOptions: hardwareOptions,
    );
  }

  @override
  Future<void> correctUnit(int unitId, UnitCorrection correction) {
    corrections.add((unitId, correction));
    return super.correctUnit(unitId, correction);
  }
}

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
