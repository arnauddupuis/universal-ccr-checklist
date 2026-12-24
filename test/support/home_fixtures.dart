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

// Test fixtures for the screens that show units and cells (tasks G and I):
// INVENTED units, cells, warnings and dates, built as the repository gives
// them. No number, level or key here is a value of the domain: the numbers
// of the limits are chosen so that no shipped level has them, the keys say
// "fixture", and the levels are those a test asks for. A test of a value
// that the application ships reads it from the shipped files instead.
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind, FormatUnit, LimitSide, Quantity, WarningLevel;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart'
    show DiverSettingsView, MeasurementSystem;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart'
    show ClockTime, RunHead, RunState, RunUnreadable, StartableList;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart' show LimitForm;

import 'app_fixtures.dart';
import 'fake_runs_repository.dart';

/// TEST FIXTURE: the key of an invented age limit counted from the
/// installation date.
const String fixtureInstallationKey = 'fixture.LV-installation';

/// TEST FIXTURE: the key of an invented age limit counted from the
/// manufacture date.
const String fixtureManufactureKey = 'fixture.LV-manufacture';

/// TEST FIXTURE: an invented number of months of a limit.
const int fixtureMonths = 7;

/// TEST FIXTURE: an invented number of years of a limit.
const int fixtureYears = 3;

/// TEST FIXTURE: an invented day on which a limit is reached.
final CalendarDate fixtureReachedDay = CalendarDate(2031, 4, 9);

/// TEST FIXTURE: a warning of [level] and [cause], about [cellId], raised by
/// the invented limit [key] of [number] [unit].
JudgedWarning fixtureWarning({
  required WarningLevel level,
  required WarningCause cause,
  int cellId = 1,
  String key = fixtureInstallationKey,
  int? number = fixtureMonths,
  FormatUnit? unit = FormatUnit.months,
  bool edited = false,
}) => JudgedWarning(
  level: level,
  cause: cause,
  place: RunPlace(cellId: cellId),
  limit: AppliedLimitSpec(
    key: key,
    form: number == null ? LimitForm.none : LimitForm.bound,
    side: number == null ? null : LimitSide.high,
    number: number == null ? null : ExactDecimal.fromInt(number),
    numberRaises: number == null ? null : true,
    unit: unit,
    editedByUser: edited,
  ),
);

/// TEST FIXTURE: the dates of the age limits of a cell: for each entry, the
/// key of a limit, the age it counts, and the day it is reached (null: not
/// decided by the sheet).
CellDatesRead fixtureDates(
  List<(String key, Quantity quantity, CalendarDate? reached)> limits,
) => CellDatesRead(
  CellAgeDates([
    for (final (key, quantity, reached) in limits)
      AgeLimitDates(
        key,
        quantity,
        AgeDated(
          from: CalendarDate(2020, 1, 1),
          limitDate: reached ?? fixtureReachedDay,
          limitDateRaises: reached == null ? null : true,
          reachedFrom: reached == null
              ? const AgeDayNotDecided(WaitsFor('fixture.Q1'))
              : AgeDayGiven(reached),
          reachedLevel: AgeWarningLevel(WarningLevel.warning),
          nearingFrom: AgeDayGiven(CalendarDate(2020, 1, 2)),
          nearingLevel: AgeWarningLevel(WarningLevel.info),
          editedByUser: false,
        ),
      ),
  ]),
);

/// TEST FIXTURE: the dates of both invented limits, each reached on
/// [fixtureReachedDay].
CellDatesRead fixtureBothDates() => fixtureDates([
  (fixtureInstallationKey, Quantity.ageFromInstallation, fixtureReachedDay),
  (fixtureManufactureKey, Quantity.ageFromManufacture, fixtureReachedDay),
]);

/// TEST FIXTURE: an invented unit.
UnitSummary fixtureUnit({
  required int id,
  String? name,
  Decided<LocalizedText>? modelName,
  bool modelReadable = true,
  int cellCount = 3,
  bool showsDraftNotice = false,
  CalendarDate? archivedOn,
}) => UnitSummary(
  id: id,
  name: name ?? 'Fixture unit $id',
  modelId: 1,
  modelKey: 'fixture-model',
  modelName: modelReadable
      ? (modelName ?? Known(LocalizedText({'en': 'Fixture model'})))
      : null,
  cellCount: cellCount,
  options: const [],
  archivedOn: archivedOn,
  showsDraftNotice: showsDraftNotice,
);

/// TEST FIXTURE: an invented installed cell.
CellView fixtureCell({
  required int id,
  required int unitId,
  required int position,
  Decided<LocalizedText>? typeName,
  bool typeShipped = true,
}) => CellView(
  id: id,
  unitId: unitId,
  position: position,
  cellTypeId: 1,
  typeKey: 'fixture.CT',
  typeName: typeShipped
      ? (typeName ?? Known(LocalizedText({'en': 'Fixture cell type'})))
      : null,
  kind: const Known(CellKind.galvanic),
  manufactureDate: null,
  installationDate: CalendarDate(2020, 1, 1),
  removalDate: null,
);

/// TEST FIXTURE: a unit with one cell per position: [ages] by position, a
/// position with no age given has no cell.
UnitToday fixtureUnitToday(
  UnitSummary unit,
  Map<int, (CellAgeToday, CellDatesToday?)> ages, {
  int firstCellId = 1,
}) {
  var cellId = firstCellId;
  return UnitToday(unit, [
    for (var p = 1; p <= unit.cellCount; p++)
      PositionToday(p, [
        if (ages[p] case (final age, final dates))
          CellToday(
            fixtureCell(id: cellId++, unitId: unit.id, position: p),
            age,
            dates,
          ),
      ]),
  ]);
}

/// TEST FIXTURE: a cell with nothing to show.
CellAgeJudged fixtureNothing() => CellAgeJudged();

/// TEST FIXTURE: the home screen of the screen tests: two units, the second
/// the default, eight positions, and every kind of box: an info and a
/// warning of each limit, an "at least" warning, a critical warning, a
/// missing date, a cause with no sentence of its own, an entry that cannot
/// be judged, a file of cell types that cannot be built, a position with no
/// cell, and a level left open (which the home screen does not show).
HomeUnits fixtureHomeUnits() {
  final first = fixtureUnit(
    id: 1,
    name: 'Fixture unit one',
    cellCount: 5,
    showsDraftNotice: true,
  );
  final second = fixtureUnit(id: 2, name: 'Fixture unit two', cellCount: 3);
  final dates = fixtureBothDates();
  return HomeUnits([
    fixtureUnitToday(first, {
      1: (
        CellAgeJudged(
          warnings: [
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.info,
                cause: WarningCause.cellAgeNearing,
                cellId: 1,
              ),
            ),
          ],
        ),
        dates,
      ),
      2: (
        CellAgeJudged(
          warnings: [
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.warning,
                cause: WarningCause.cellAge,
                cellId: 2,
                key: fixtureManufactureKey,
                number: fixtureYears,
                unit: FormatUnit.years,
                edited: true,
              ),
              mayBeHigher: const [WaitsFor('fixture.Q2')],
            ),
          ],
        ),
        dates,
      ),
      3: (
        CellAgeJudged(
          warnings: [
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.info,
                cause: WarningCause.cellManufactureDateMissing,
                cellId: 3,
                number: null,
                unit: null,
              ),
            ),
          ],
          cannotJudge: [
            const NotJudged(
              place: RunPlace(cellId: 3),
              what: null,
              why: Because(NotJudgedReason.generalRuleMissing),
            ),
          ],
          notDecided: [
            const NotJudged(
              place: RunPlace(cellId: 3),
              what: 'fixture.LV-open',
              why: WaitsFor('fixture.Q3'),
            ),
          ],
        ),
        dates,
      ),
      4: (const CellAgeNotJudged(), const CellDatesNotRead()),
    }),
    fixtureUnitToday(second, {
      1: (
        CellAgeJudged(
          warnings: [
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.critical,
                cause: WarningCause.valueLimit,
                cellId: 10,
              ),
            ),
          ],
        ),
        null,
      ),
      2: (fixtureNothing(), dates),
    }, firstCellId: 10),
  ], defaultUnitId: 2);
}

/// TEST FIXTURE: the longest card that the screen tests try at the largest
/// text: an invented unit with a long name and a long model name, five
/// positions, and three warnings on one cell (an info, a warning that may
/// be higher, a critical warning), then a cell that cannot be judged, a
/// position with no cell and a cell with nothing to show; the draft notice
/// above them.
HomeUnits fixtureLongHomeUnits() {
  final unit = fixtureUnit(
    id: 1,
    name:
        'Fixture unit with a long invented name that does not fit on one '
        'line of a small phone',
    modelName: Known(
      LocalizedText({
        'en':
            'Fixture model with a long invented name that does not fit on '
            'one line either',
      }),
    ),
    cellCount: 5,
    showsDraftNotice: true,
  );
  final dates = fixtureBothDates();
  return HomeUnits([
    fixtureUnitToday(unit, {
      1: (
        CellAgeJudged(
          warnings: [
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.info,
                cause: WarningCause.cellAgeNearing,
              ),
            ),
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.warning,
                cause: WarningCause.cellAge,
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
              ),
            ),
          ],
        ),
        dates,
      ),
      2: (const CellAgeNotJudged(), const CellDatesNotRead()),
      4: (fixtureNothing(), dates),
      5: (
        CellAgeJudged(
          warnings: [
            ShownWarning(
              fixtureWarning(
                level: WarningLevel.info,
                cause: WarningCause.cellManufactureDateMissing,
                cellId: 4,
                number: null,
                unit: null,
              ),
            ),
          ],
        ),
        dates,
      ),
    }),
  ], defaultUnitId: 1);
}

// ------------------------------------------------------------ the runs
//
// TEST FIXTURES of the entry points of a checklist (task E of the trip
// build): INVENTED lists, runs and settings, as the runs repository and the
// settings of the diver give them. No value here is a value of the domain.

/// TEST FIXTURE: the number of an invented list that can be started.
const int fixtureListId = 11;

/// TEST FIXTURE: the number of a second invented list.
const int fixtureSecondListId = 12;

/// TEST FIXTURE: an invented list that can be started, [title] in English.
StartableList fixtureStartable({
  int definitionId = fixtureListId,
  String title = 'Fixture checklist',
}) => StartableList(
  definitionId: definitionId,
  title: Known(LocalizedText({'en': title})),
  listLanguage: 'en',
);

/// TEST FIXTURE: an invented run [runId] in progress on the unit [unitId]
/// named [unitName].
RunHead fixtureRunning({
  int runId = 77,
  int unitId = 2,
  String unitName = 'Fixture unit two',
  String title = 'Fixture running checklist',
}) => RunHead(
  runId: runId,
  unitId: unitId,
  unitName: unitName,
  state: RunState.inProgress,
  date: CalendarDate(2026, 12, 5),
  time: ClockTime(8, 15),
  listTitle: Known(LocalizedText({'en': title})),
  listLanguage: 'en',
  lastChangedAt: DateTime.utc(2026, 12, 5, 8, 20),
);

/// TEST FIXTURE: the settings of the diver with Metric or Imperial chosen
/// as [system] (null: not chosen, as on a new installation).
FakeDiverSettingsRepository fixtureSettingsWith(MeasurementSystem? system) =>
    FakeDiverSettingsRepository(
      view: DiverSettingsView(
        name: null,
        measurementSystem: system,
        chosenDefaultUnitId: null,
        defaultUnit: null,
        choosableUnits: const [],
      ),
    );

/// TEST FIXTURE: the runs of the home screen of [fixtureHomeUnits]: the
/// lists [lists] (by default one invented list) can be started on its
/// default unit, 2; [running], when given, is in progress.
FakeRunsRepository fixtureHomeRuns({
  List<StartableList>? lists,
  RunHead? running,
}) => FakeRunsRepository()
  ..startable = {
    2: lists ?? [fixtureStartable()],
  }
  ..running = running
  ..runs = {if (running != null) running.runId: RunUnreadable(running)};

/// TEST FIXTURE: the data of the home screen of [fixtureHomeUnits] with
/// [runs], Metric chosen unless [settings] says otherwise.
FixedApplicationData fixtureHomeRunData({
  FakeRunsRepository? runs,
  FakeDiverSettingsRepository? settings,
}) => FixedApplicationData(
  units: FakeUnitsRepository(home: fixtureHomeUnits()),
  runs: runs ?? fixtureHomeRuns(),
  diverSettings: settings ?? fixtureSettingsWith(MeasurementSystem.metric),
);
