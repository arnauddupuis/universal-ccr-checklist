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

// Test fixtures: INVENTED views of a run, built as the runs repository will
// give them, for the tests of the seams (task Z). No value here is a value of
// the domain: the keys say "fixture", the levels are the three of the enum,
// no limit, no duration and no number of a sheet is written, and no shipped
// file is read.
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart' show LimitForm;

/// TEST FIXTURE: an invented warning of [level].
JudgedWarning fixtureRunWarning(WarningLevel level, {String? stepKey}) =>
    JudgedWarning(
      level: level,
      cause: WarningCause.failedStep,
      place: RunPlace(stepKey: stepKey ?? 'fixture.R1'),
      limit: const AppliedLimitSpec(key: 'fixture.limit', form: LimitForm.none),
    );

/// TEST FIXTURE: an invented "not judged", waiting for an invented question.
const NotJudged fixtureNotJudged = NotJudged(
  place: RunPlace(stepKey: 'fixture.R1'),
  what: 'fixture.limit',
  why: WaitsFor('fixture.Q1'),
);

/// TEST FIXTURE: an invented head of the run [runId].
RunHead fixtureRunHead({int runId = 7, RunState state = RunState.inProgress}) =>
    RunHead(
      runId: runId,
      unitId: 2,
      unitName: 'Fixture unit',
      state: state,
      date: CalendarDate(2026, 12, 7),
      time: ClockTime(9, 30),
      listTitle: Known(LocalizedText.english('Fixture list')),
      listLanguage: 'en',
      lastChangedAt: DateTime.utc(2026, 12, 7, 9, 31),
    );

/// TEST FIXTURE: an invented slot of one cell, with [judgements].
RunValueSlot fixtureCellSlot(
  int position, {
  List<RunJudgementView> judgements = const [],
}) => RunValueSlot(
  position: RunCellAtPosition(position, cellId: 100 + position),
  target: RunValueTarget(
    stepKey: 'fixture.R2',
    valueKey: 'fixture.V1',
    subject: AboutCell(100 + position),
  ),
  entry: const RunEntryEmpty(),
  judgements: judgements,
);

/// TEST FIXTURE: an invented run whose judgements are [atRow] on its step,
/// [atSlot] on its value, [atTimer] on its timer, [atSheet] on its
/// worksheet, [unplaced] on nothing; its head is [head], or
/// [fixtureRunHead]; its timer holds [timerRecord], or nothing; a completion
/// would skip [skippedAtCompletion]; its header row holds [headerValues].
RunView fixtureRunView({
  RunHead? head,
  List<RunValueView> headerValues = const [],
  TimerRecord? timerRecord,
  List<String> skippedAtCompletion = const [],
  List<RunJudgementView> atRow = const [],
  List<RunJudgementView> atSlot = const [],
  List<RunJudgementView> atTimer = const [],
  List<RunJudgementView> atSheet = const [],
  List<RunJudgementView> unplaced = const [],
}) {
  final number = RunNumberSpec(
    unit: const RunNoUnit(),
    required: const Known(true),
  );
  return RunView(
    head: head ?? fixtureRunHead(),
    diverName: 'Fixture diver',
    location: null,
    buddy: null,
    notes: null,
    unitCellCount: 1,
    appTextsLanguage: 'en',
    headers: [
      RunRowView(
        key: 'fixture.H1',
        kind: const Known(RowKind.header),
        text: [Known(LocalizedText.english('Fixture header'))],
        field: HeaderField.diver,
        values: headerValues,
      ),
    ],
    sections: [
      RunSectionView(
        id: 'fixture.S1',
        title: const Known(null),
        rows: [
          RunRowView(
            key: 'fixture.R1',
            kind: const Known(RowKind.step),
            number: 1,
            text: [Known(LocalizedText.english('Fixture step'))],
            step: const RunStepView(
              tick: Known(Tick.mandatory),
              state: AnswerState.notAnswered,
            ),
            timed: RunTimedView(
              timer: const TimerNotDecided(WaitsFor('fixture.Q2')),
              record: timerRecord ?? TimerRecord.none,
              judgements: atTimer,
            ),
            judgements: atRow,
          ),
          RunRowView(
            key: 'fixture.R2',
            kind: const Known(RowKind.step),
            number: 2,
            text: [Known(LocalizedText.english('Fixture step with a value'))],
            values: [
              RunValueView(
                valueKey: 'fixture.V1',
                type: const Known(ValueType.cellMillivoltsInAir),
                spec: number,
                slots: [fixtureCellSlot(1, judgements: atSlot)],
              ),
            ],
            worksheets: [
              RunWorksheetView(
                worksheetId: 'fixture.W1',
                title: const Known(null),
                columns: [
                  RunWorksheetColumn(
                    columnId: 'fixture.C1',
                    label: const Known(null),
                    spec: number,
                    filledByDiver: true,
                    filledHere: true,
                  ),
                  RunWorksheetColumn(
                    columnId: 'fixture.C2',
                    label: const Known(null),
                    spec: number,
                    filledByDiver: false,
                    filledHere: false,
                  ),
                ],
                lines: [
                  RunWorksheetLine(
                    position: const RunCellAtPosition(1, cellId: 101),
                    cells: [
                      RunWorksheetTyped(
                        fixtureCellSlot(1, judgements: atSheet),
                        atThisRow: true,
                      ),
                      RunWorksheetComputed(const ComputationMissing()),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
    unplaced: unplaced,
    skippedAtCompletion: skippedAtCompletion,
  );
}
