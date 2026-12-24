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

// The rows of a run that the shipped lists do not have (decision D86 (a),
// task A of wave 1): sub-steps under their step (FIELD-16), and a unit of
// four cells, whose value per cell has a fourth field (CELL-05c). No shipped
// list has a sub-step (assets/checklists/sidewinder.json has none) and no
// shipped model allows four cells, so both run on the INVENTED model "nest"
// below, read by the REAL runs repository over a database file seeded with
// it, as the real Sidewinder cases are (test/ui/run/real_sidewinder_reads.dart).
//
// TEST FIXTURES, INVENTED: the model "nest", its two lists, every text, every
// row and value, the numbers of cells it allows (3 and 4), the unit, its
// cells, the days and the readings. The cell types file and the texts file
// are the invented files "F" of docs/step-7/rules.md, section 3
// (test/data/repositories/support.dart). None of it is a limit, level,
// duration, procedure or text of a real rebreather, and none may be copied
// into lib/, into a content sheet or into a shipped file.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_encoder.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../data/db/support.dart' show openIn, testFolder;
import '../../data/format/fixtures.dart' show draftSheet;
import '../../data/repositories/support.dart' show trialFiles;
import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../run/run_fixtures.dart' show fixtureRunId;
import 'run_cases.dart' show RunCaseData;
import 'screen_case.dart';

/// The keys of the INVENTED model "nest" (identifiers, not values).
const String nestModel = 'nest',
    nestSubSteps = 'nest.L1',
    nestCells = 'nest.L2',
        // List L1: a step, its sub-steps, and a last step.
        nestStep =
        'nest.R1',
    nestTextSub = 'nest.R2',
    nestTickedSub = 'nest.R3',
    nestSubOfSub = 'nest.R4',
    nestThirdLevel = 'nest.R5',
    nestLastStep = 'nest.R6',
        // List L2: one step with a reading per cell.
        nestReadingStep =
        'nest.R11',
    nestReading = 'nest.V11';

/// The INVENTED texts of the rows, in the order of the file.
const String nestStepText = 'Invented step with sub-steps',
    nestTextSubText = 'Invented sub-step shown as text',
    nestTickedSubText = 'Invented sub-step with a mandatory tick',
    nestSubOfSubText = 'Invented optional sub-step of a sub-step',
    nestThirdLevelText = 'Invented sub-step three levels down',
    nestLastStepText = 'Invented last step',
    nestReadingText = 'Invented step with a reading per cell';

/// The INVENTED titles of the two lists, by list.
const Map<String, String> nestTitles = {
  nestSubSteps: 'Invented checklist with sub-steps',
  nestCells: 'Invented checklist with a reading per cell',
};

/// TEST FIXTURE, INVENTED: the numbers of cells the model allows.
const List<int> nestCellsAllowed = [3, 4];

Known<LocalizedText> _text(String en) => Known(LocalizedText({'en': en}));

ChecklistRow _subStep(
  String id,
  String parent,
  String text,
  Tick tick, {
  List<RowValue> values = const [],
}) => ChecklistRow(
  id: id,
  kind: const Known(RowKind.subStep),
  parent: parent,
  text: [_text(text)],
  tick: Known(tick),
  values: tick == Tick.none ? null : Known(values),
  hardware: tick == Tick.none ? null : const Known(AlwaysHardware()),
);

ChecklistRow _step(
  String id,
  String text, {
  List<RowValue> values = const [],
}) => ChecklistRow(
  id: id,
  kind: const Known(RowKind.step),
  text: [_text(text)],
  tick: const Known(Tick.mandatory),
  values: Known(values),
  hardware: const Known(AlwaysHardware()),
);

/// The INVENTED model file "nest".
ModelFile nestModelFile() => ModelFile(
  defaultLanguage: 'en',
  model: ModelHead(
    id: nestModel,
    name: _text('Invented nesting rebreather'),
    cellsAllowed: const Known(nestCellsAllowed),
    cellsByDefault: const Known(3),
    options: const [],
    batteries: const [],
  ),
  sources: const [],
  worksheets: const [],
  lists: [
    ChecklistList(
      id: nestSubSteps,
      title: _text(nestTitles[nestSubSteps]!),
      kind: const Known(ListKind.checklist),
      version: 1,
      madeFrom: const [],
      headers: const [],
      sections: [
        Section(
          id: 'nest.S1',
          title: const Known(null),
          rows: [
            _step(nestStep, nestStepText),
            _subStep(nestTextSub, nestStep, nestTextSubText, Tick.none),
            _subStep(
              nestTickedSub,
              nestStep,
              nestTickedSubText,
              Tick.mandatory,
              values: [
                RowValue(
                  id: 'nest.V3',
                  type: const Known(ValueType.number),
                  unit: const Known(FormatUnit.bar),
                  required: const Known(false),
                  label: const Known(null),
                ),
              ],
            ),
            _subStep(
              nestSubOfSub,
              nestTickedSub,
              nestSubOfSubText,
              Tick.optional,
            ),
            _subStep(
              nestThirdLevel,
              nestSubOfSub,
              nestThirdLevelText,
              Tick.none,
            ),
            _step(nestLastStep, nestLastStepText),
          ],
        ),
      ],
    ),
    ChecklistList(
      id: nestCells,
      title: _text(nestTitles[nestCells]!),
      kind: const Known(ListKind.checklist),
      version: 1,
      madeFrom: const [],
      headers: const [],
      sections: [
        Section(
          id: 'nest.S2',
          title: const Known(null),
          rows: [
            _step(
              nestReadingStep,
              nestReadingText,
              values: [
                RowValue(
                  id: nestReading,
                  type: const Known(ValueType.cellMillivoltsInAir),
                  unit: const Known(FormatUnit.millivolts),
                  required: const Known(true),
                  perCell: true,
                  label: const Known(null),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

/// The INVENTED shipped files: the cell types file "F" and the texts file
/// of test/data/repositories/support.dart, and the model "nest".
List<ShippedFile> nestFiles() {
  final model = jsonDecode(
    jsonEncode(encodeModelFile(nestModelFile())),
  ) as Map<String, Object?>..['sheet'] = draftSheet('nest.md');
  return [
    for (final file in trialFiles())
      if (file.name != 'trial.json') file,
    ShippedFile('nest.json', utf8.encode(formatJsonText(model))),
  ];
}

/// A run of a list of "nest" on the REAL runs repository, over a database
/// file seeded with [nestFiles], on a unit of [cells] cells, each a cell of
/// the INVENTED type `cell-types.CT21` of "F".
class NestRun {
  NestRun._(this.store, this.runs, this.id, this.unit);

  /// The layer.
  final db.LocalDatabase store;

  /// The real repository.
  final DatabaseRunsRepository runs;

  /// The run.
  final int id;

  /// The unit.
  final int unit;

  /// TEST FIXTURE, INVENTED: the day of the run.
  static final CalendarDate day = CalendarDate(2026, 12, 6);

  /// Opens a new database, enters the unit and starts [list] on it.
  static Future<NestRun> open({
    required int cells,
    String list = nestCells,
  }) async {
    final store = await openIn(testFolder());
    addTearDown(store.close);
    final content = decodeShippedFiles(nestFiles());
    await seedShippedContent(store, content);
    final model = (await store.models()).singleWhere(
      (m) => m.modelKey == nestModel,
    );
    final unit = await store.addUnit(
      db.NewUnit(modelId: model.id, name: 'Invented unit', cellCount: cells),
    );
    final type = (await store.cellTypes())
        .singleWhere((t) => t.typeKey == 'cell-types.CT21')
        .id;
    for (var p = 1; p <= cells; p++) {
      await store.addCell(
        db.NewCell(
          unitId: unit,
          cellTypeId: type,
          position: p,
          installationDate: CalendarDate(2026, 11, 2),
        ),
      );
    }
    final definition = (await store.definitionsOf(model.id))
        .singleWhere((d) => d.definitionKey == list)
        .id;
    final runs = DatabaseRunsRepository(database: store, content: content);
    final started = await runs.start(
      unitId: unit,
      definitionId: definition,
      date: day,
      time: ClockTime(8, 0),
    );
    expect(started, isA<RunStarted>());
    return NestRun._(store, runs, (started as RunStarted).runId, unit);
  }

  /// The view of the run, as the repository reads it.
  Future<RunView> view() async {
    final read = await runs.run(id);
    expect(read, isA<RunOpened>(), reason: '$read');
    return (read as RunOpened).view;
  }
}

/// TEST FIXTURE, INVENTED: the readings typed at the first positions.
final List<ExactDecimal> nestReadings = [
  for (final text in ['10.35', '10.4', '10.5', '10.45'])
    ExactDecimal.parse(text),
];

/// The states of the views that the cases show.
enum NestCase {
  /// The list with sub-steps: the step passed, the ticked sub-step not
  /// answered, its sub-step passed.
  subSteps,

  /// The list with a reading per cell, on a unit of four cells: the first
  /// three readings typed, the fourth not.
  fourCells,
}

Map<NestCase, RunRead>? _kept;

/// The run of each [NestCase], as the real repository reads it; built once
/// per test process, then kept: the views are plain values.
Future<Map<NestCase, RunRead>> nestReads(WidgetTester tester) async {
  final kept = _kept;
  if (kept != null) return kept;
  final reads = (await tester.runAsync(() async {
    final out = <NestCase, RunRead>{};
    final subSteps = await NestRun.open(cells: 3, list: nestSubSteps);
    for (final key in [nestStep, nestSubOfSub]) {
      expect(
        await subSteps.runs.saveStepState(subSteps.id, key, AnswerState.passed),
        const Saved(),
      );
    }
    out[NestCase.subSteps] = RunOpened(await subSteps.view());
    final four = await NestRun.open(cells: 4);
    var view = await four.view();
    final value = view.rows
        .singleWhere((r) => r.key == nestReadingStep)
        .values
        .single;
    for (final slot in value.slots.take(3)) {
      expect(
        await four.runs.saveNumber(
          four.id,
          slot.target!,
          number: nestReadings[slot.position!.position - 1],
          typedText: null,
          typedIn: value.spec.unit,
        ),
        const Saved(),
      );
    }
    view = await four.view();
    out[NestCase.fourCells] = RunOpened(view);
    return out;
  }))!;
  return _kept = reads;
}

/// Opens the screen of the run of [which] as the route builds it, the row
/// [key] brought into view.
Future<void> Function(WidgetTester) _openNest(NestCase which, String key) =>
    (tester) async {
      final reads = await nestReads(tester);
      final home = tester.element(find.byType(HomeScreen));
      final data = home.read<DiverData>() as FixedApplicationData;
      data.runs_.runs[fixtureRunId] = reads[which]!;
      unawaited(
        Navigator.of(home).push<void>(
          MaterialPageRoute<void>(
            builder: (context) => RunRoutes.runScreenOf(
              context,
              const RunRoute(fixtureRunId),
              now: screenCaseNow,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final row = find.byKey(ValueKey('runBox.$key'));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
    };

/// The cases of the rows of a run that the shipped lists do not have.
final List<ScreenCase> subStepCases = [
  ScreenCase(
    name:
        'an INVENTED run with sub-steps under their step: one as text, one '
        'with a mandatory tick, one under it with an optional tick, one '
        'three levels down (FIELD-16, decision D86 (a))',
    screen: RunScreen,
    data: () => RunCaseData(FakeRunsRepository()),
    open: _openNest(NestCase.subSteps, nestStep),
  ),
  ScreenCase(
    name:
        'an INVENTED run on a unit of four cells: a millivolt field for each '
        'of the four cells, the fourth empty (CELL-05c, decision D86 (a))',
    screen: RunScreen,
    data: () => RunCaseData(FakeRunsRepository()),
    open: _openNest(NestCase.fourCells, nestReadingStep),
  ),
  ScreenCase(
    name:
        'the sheet of the other answers of an INVENTED sub-step with a '
        'mandatory tick: the number of its step, then its own text '
        '(FIELD-16, decision D93 (5))',
    screen: RunScreen,
    data: () => RunCaseData(FakeRunsRepository()),
    open: (tester) async {
      await _openNest(NestCase.subSteps, nestTickedSub)(tester);
      await tester.tap(find.byKey(const ValueKey('runMore.$nestTickedSub')));
      await tester.pumpAndSettle();
    },
  ),
];
