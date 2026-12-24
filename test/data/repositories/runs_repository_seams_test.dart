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

// The seams of the runs repository (task Z of the trip build): the sealed
// outcomes and view types, each covered by a switch with no default, which
// stops compiling when a case is added without its handling; and the little
// the view types decide themselves. INVENTED views (run_view_fixtures.dart):
// no value of the domain. No test here proves a requirement: the screens and
// the implementation that do are tasks R, S, P, C, E, H.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import 'run_view_fixtures.dart';

String _start(StartOutcome o) => switch (o) {
  RunStarted() => 'started',
  StartRefusedRunInProgress() => 'run in progress',
  StartRefusedUnitArchived() => 'unit archived',
  StartRefusedListRetired() => 'list retired',
  RefusedCellsAtDate() => 'cells at date',
  RunGone() => 'gone',
};

String _save(SaveOutcome o) => switch (o) {
  Saved() => 'saved',
  SaveRefusedNotStorable() => 'not storable',
  RefusedCellsAtDate() => 'cells at date',
  RunAlreadyClosed() => 'closed',
  RunGone() => 'gone',
};

String _complete(CompleteOutcome o) => switch (o) {
  RunCompleted() => 'completed',
  CompletionRefused() => 'refused',
  CompletionNotJudged() => 'not judged',
  RunAlreadyClosed() => 'closed',
  RunGone() => 'gone',
};

String _abort(AbortOutcome o) => switch (o) {
  RunAborted() => 'aborted',
  RunAlreadyClosed() => 'closed',
  RunGone() => 'gone',
};

String _cancel(CancelOutcome o) => switch (o) {
  RunCancelled() => 'cancelled',
  RunAlreadyClosed() => 'closed',
  RunGone() => 'gone',
};

String _read(RunRead o) => switch (o) {
  RunOpened() => 'opened',
  RunUnreadable() => 'unreadable',
  RunGone() => 'gone',
};

String _record(RecordRead o) => switch (o) {
  RecordOpened() => 'opened',
  RecordInProgress() => 'in progress',
  RecordUnreadable() => 'unreadable',
  RunGone() => 'gone',
};

String _judgement(RunJudgementView j) => switch (j) {
  RunWarningAt() => 'at',
  RunWarningAtLeast() => 'at least',
  RunNotJudged() => 'not judged',
};

String _entry(RunEntry e) => switch (e) {
  RunEntryEmpty() => 'empty',
  RunEntryNumber() => 'number',
  RunEntryTyping() => 'typing',
  RunEntryText() => 'text',
  RunEntryChoice() => 'choice',
  RunEntryCellAge() => 'cell age',
  RunEntryHoursAndMinutes() => 'hours and minutes',
  RunEntryUnreadable() => 'unreadable',
};

String _position(RunPosition p) => switch (p) {
  RunCellAtPosition() => 'one cell',
  RunNoCellAtPosition() => 'no cell',
  RunCellsAtPosition() => 'two cells',
};

String _unit(RunUnit u) => switch (u) {
  RunUnitOfFile() => 'of file',
  RunNoUnit() => 'none',
  RunUnitBySetting() => 'by setting',
  RunUnitNotDecided() => 'not decided',
};

String _cell(RunWorksheetCell c) => switch (c) {
  RunWorksheetTyped() => 'typed',
  RunWorksheetComputed() => 'computed',
  RunWorksheetPrinted() => 'printed',
};

/// Checks that [make] gives equal values, with equal hashes, each time.
void _sameEachTime(Object Function() make) {
  final a = make();
  final b = make();
  expect(a, b);
  expect(a.hashCode, b.hashCode);
  expect('$a', isNotEmpty);
}

void main() {
  final head = fixtureRunHead();
  final view = fixtureRunView();
  final blocker = const RunBlocker(
    kind: RunBlockerKind.valueMissing,
    stepKey: 'fixture.R2',
    valueKey: 'fixture.V1',
    position: 1,
  );

  test('each outcome of a call is one case of its sealed type, shared cases '
      'included', () {
    final cells = RefusedCellsAtDate(const [RunNoCellAtPosition(1)]);
    expect(
      [
        _start(const RunStarted(1)),
        _start(StartRefusedRunInProgress(head)),
        _start(const StartRefusedUnitArchived()),
        _start(const StartRefusedListRetired()),
        _start(cells),
        _start(const RunGone()),
      ],
      [
        'started',
        'run in progress',
        'unit archived',
        'list retired',
        'cells at date',
        'gone',
      ],
    );
    expect(
      [
        _save(const Saved()),
        _save(const SaveRefusedNotStorable()),
        _save(cells),
        _save(const RunAlreadyClosed(RunState.completed)),
        _save(const RunGone()),
      ],
      ['saved', 'not storable', 'cells at date', 'closed', 'gone'],
    );
    expect(
      [
        _complete(const RunCompleted()),
        _complete(CompletionRefused([blocker])),
        _complete(const CompletionNotJudged()),
        _complete(const RunAlreadyClosed(RunState.aborted)),
        _complete(const RunGone()),
      ],
      ['completed', 'refused', 'not judged', 'closed', 'gone'],
    );
    expect(
      [
        _abort(const RunAborted(reasonKept: false)),
        _abort(const RunAlreadyClosed(RunState.completed)),
        _abort(const RunGone()),
      ],
      ['aborted', 'closed', 'gone'],
    );
    expect(
      [
        _cancel(const RunCancelled()),
        _cancel(const RunAlreadyClosed(RunState.completed)),
        _cancel(const RunGone()),
      ],
      ['cancelled', 'closed', 'gone'],
    );
    expect(
      [
        _read(RunOpened(view)),
        _read(RunUnreadable(head)),
        _read(const RunGone()),
      ],
      ['opened', 'unreadable', 'gone'],
    );
    final record = RunRecord(
      view: view,
      hash: RunHashCheck.cannotBeChecked,
      showsDraftNotice: true,
    );
    expect(
      [
        _record(RecordOpened(record)),
        _record(RecordInProgress(head)),
        _record(
          RecordUnreadable(
            head,
            recorded: const [RunNotJudged(fixtureNotJudged)],
            hash: RunHashCheck.differs,
          ),
        ),
        _record(const RunGone()),
      ],
      ['opened', 'in progress', 'unreadable', 'gone'],
    );
  });

  test('each view type with variants is one case of its sealed type', () {
    final warning = fixtureRunWarning(WarningLevel.info);
    expect(
      [
        _judgement(RunWarningAt(warning)),
        _judgement(
          RunWarningAtLeast(
            warning,
            mayBeHigher: const [WaitsFor('fixture.Q1')],
          ),
        ),
        _judgement(const RunNotJudged(fixtureNotJudged)),
      ],
      ['at', 'at least', 'not judged'],
    );
    expect(
      [
        _entry(const RunEntryEmpty()),
        _entry(RunEntryNumber(ExactDecimal.parse('1'))),
        _entry(const RunEntryTyping('1,')),
        _entry(const RunEntryText('fixture text')),
        _entry(const RunEntryChoice('fixture.V1.a')),
        _entry(
          RunEntryCellAge(
            installationDate: null,
            age: null,
            judged: const CellAgeNotJudged(),
            dates: const CellDatesNotRead(),
          ),
        ),
        // Decision D91: a duration in hours and minutes, and a value whose
        // stored form cannot be read.
        _entry(const RunEntryHoursAndMinutes(90)),
        _entry(const RunEntryUnreadable()),
      ],
      [
        'empty',
        'number',
        'typing',
        'text',
        'choice',
        'cell age',
        'hours and minutes',
        'unreadable',
      ],
    );
    expect(
      [
        _position(const RunCellAtPosition(1, cellId: 3)),
        _position(const RunNoCellAtPosition(2)),
        _position(RunCellsAtPosition(3, cellIds: const [4, 5])),
      ],
      ['one cell', 'no cell', 'two cells'],
    );
    expect(
      [
        _unit(const RunUnitOfFile(FormatUnit.millivolts)),
        _unit(const RunNoUnit()),
        _unit(const RunUnitBySetting(UnitBySetting.depth, RunSystem.imperial)),
        _unit(const RunUnitNotDecided(WaitsFor('fixture.Q9'))),
      ],
      ['of file', 'none', 'by setting', 'not decided'],
    );
    expect(
      [
        _cell(RunWorksheetTyped(fixtureCellSlot(1), atThisRow: false)),
        _cell(RunWorksheetComputed(const ComputationMissing())),
        _cell(const RunWorksheetPrinted(null)),
      ],
      ['typed', 'computed', 'printed'],
    );
  });

  test('an "at least" always says why its level may be higher', () {
    expect(
      () => RunWarningAtLeast(
        fixtureRunWarning(WarningLevel.warning),
        mayBeHigher: const [],
      ),
      throwsArgumentError,
    );
  });

  test('a skip is offered only on a step known to be optional', () {
    RunStepView step(Decided<Tick> tick) =>
        RunStepView(tick: tick, state: AnswerState.notAnswered);
    expect(step(const Known(Tick.optional)).maySkip, isTrue);
    expect(step(const Known(Tick.mandatory)).maySkip, isFalse);
    expect(step(const Undecided('fixture.Q1')).maySkip, isFalse);
  });

  test('the rows of a view are its headers, then the rows of each section, '
      'in order', () {
    expect(
      [for (final r in view.rows) r.key],
      ['fixture.H1', 'fixture.R1', 'fixture.R2'],
    );
  });

  group('a critical warning to record', () {
    final critical = fixtureRunWarning(WarningLevel.critical);
    final warning = fixtureRunWarning(WarningLevel.warning);
    final atLeastCritical = RunWarningAtLeast(
      critical,
      mayBeHigher: const [WaitsFor('fixture.Q1')],
    );
    final atLeastWarning = RunWarningAtLeast(
      warning,
      mayBeHigher: const [WaitsFor('fixture.Q1')],
    );

    test('is found wherever it is placed', () {
      expect(
        fixtureRunView(atRow: [RunWarningAt(critical)]).hasCriticalWarning,
        isTrue,
      );
      expect(
        fixtureRunView(atSlot: [atLeastCritical]).hasCriticalWarning,
        isTrue,
      );
      expect(
        fixtureRunView(atTimer: [RunWarningAt(critical)]).hasCriticalWarning,
        isTrue,
      );
      expect(
        fixtureRunView(atSheet: [RunWarningAt(critical)]).hasCriticalWarning,
        isTrue,
      );
      expect(
        fixtureRunView(unplaced: [RunWarningAt(critical)]).hasCriticalWarning,
        isTrue,
      );
    });

    test('is not an "at least" below critical, a lower level, or a "not '
        'judged"', () {
      expect(view.hasCriticalWarning, isFalse);
      expect(
        fixtureRunView(
          atRow: [RunWarningAt(warning)],
          atSlot: [atLeastWarning],
          atTimer: [RunWarningAt(fixtureRunWarning(WarningLevel.info))],
          unplaced: const [RunNotJudged(fixtureNotJudged)],
        ).hasCriticalWarning,
        isFalse,
      );
    });
  });

  test('a computed cell of a worksheet is given as shown, missing or not '
      'done, never as an exact fraction the screen would format', () {
    for (final ok in <Computation>[
      ShownNumber(ExactDecimal.parse('1')),
      const ComputationMissing(),
      const ComputationNotDone(WaitsFor('fixture.Q3')),
    ]) {
      expect(RunWorksheetComputed(ok).computation, ok);
    }
    expect(
      () => RunWorksheetComputed(
        Computed(ExactDecimal.parse('1'), ExactDecimal.parse('2'), const []),
      ),
      throwsArgumentError,
    );
  });

  test('a timed view carries a timer: a row with no timer has none', () {
    expect(
      () => RunTimedView(timer: const NoTimer(), record: TimerRecord.none),
      throwsArgumentError,
    );
  });

  test('the timers of a view are those its rows carry, with their step key, '
      'in the order of the rows', () {
    final record = TimerRecord(startedAt: DateTime.utc(2026, 12, 7, 10));
    expect(view.stepTimers, [
      StepTimer(
        stepKey: 'fixture.R1',
        timer: const TimerNotDecided(WaitsFor('fixture.Q2')),
        record: TimerRecord.none,
      ),
    ]);
    final timed = fixtureRunView(timerRecord: record);
    expect(timed.stepTimers.single.record, record);
  });

  test('a value is found by its key in any row of the view, for a '
      'placeholder of another row; a key not in the view gives null', () {
    expect(
      view.valueOf('fixture.V1'),
      view.sections.single.rows.last.values.single,
    );
    expect(view.valueOf('fixture.V404'), isNull);
  });

  test('a value on a HEADER row is found by its key too (a placeholder may '
      'show a value of the head of the list)', () {
    final atHeader = RunValueView(
      valueKey: 'fixture.HV1',
      type: const Known(ValueType.cellMillivoltsInAir),
      spec: RunNumberSpec(unit: const RunNoUnit(), required: const Known(true)),
      slots: [fixtureCellSlot(1)],
    );
    final withHeaderValue = fixtureRunView(headerValues: [atHeader]);
    expect(withHeaderValue.headers.single.values.single, atHeader);
    expect(withHeaderValue.valueOf('fixture.HV1'), atHeader);
    expect(
      withHeaderValue.valueOf('fixture.V1'),
      withHeaderValue.sections.single.rows.last.values.single,
    );
  });

  test('the steps a completion would skip are copied, cannot be changed, '
      'and make two views differ', () {
    final skipped = ['fixture.R1'];
    final made = fixtureRunView(skippedAtCompletion: skipped);
    skipped.add('fixture.R2');
    expect(made.skippedAtCompletion, ['fixture.R1']);
    expect(() => made.skippedAtCompletion.clear(), throwsUnsupportedError);
    expect(made, isNot(fixtureRunView()));
    expect(fixtureRunView().skippedAtCompletion, isEmpty);
  });

  test('the lists a view type is given are copied and cannot be changed', () {
    final positions = <RunPosition>[const RunNoCellAtPosition(1)];
    final refused = RefusedCellsAtDate(positions);
    positions.add(const RunNoCellAtPosition(2));
    expect(refused.positions, hasLength(1));
    expect(
      () => refused.positions.add(const RunNoCellAtPosition(3)),
      throwsUnsupportedError,
    );
    expect(() => view.sections.clear(), throwsUnsupportedError);
    expect(
      () => fixtureRunView().sections.single.rows.clear(),
      throwsUnsupportedError,
    );
  });

  test('two values that differ in one field only are not equal: a slot, a '
      'blocker, an "at least" (review of the seams, faults Z5, Z6, Z7)', () {
    void differ(Object a, Object b, String field) {
      expect(a, isNot(b), reason: field);
      expect(a.hashCode == b.hashCode && a == b, isFalse, reason: field);
    }

    RunValueSlot slot({
      RunPosition? position = const RunCellAtPosition(1, cellId: 101),
      RunEntry entry = const RunEntryEmpty(),
      RunValueTarget? target = const RunValueTarget(
        stepKey: 'fixture.R2',
        valueKey: 'fixture.V1',
        subject: AboutCell(101),
      ),
      bool blocksCompletion = false,
      List<RunJudgementView> judgements = const [],
    }) => RunValueSlot(
      position: position,
      entry: entry,
      target: target,
      blocksCompletion: blocksCompletion,
      judgements: judgements,
    );
    expect(slot(), slot());
    differ(slot(), slot(blocksCompletion: true), 'blocksCompletion');
    differ(slot(), slot(position: const RunNoCellAtPosition(1)), 'position');
    differ(slot(), slot(entry: const RunEntryText('fixture')), 'entry');
    differ(slot(), slot(target: null), 'target');
    differ(
      slot(),
      slot(judgements: [RunWarningAt(fixtureRunWarning(WarningLevel.info))]),
      'judgements',
    );

    RunBlocker blockerWith({
      RunBlockerKind kind = RunBlockerKind.valueMissing,
      String stepKey = 'fixture.R2',
      String? valueKey = 'fixture.V1',
      int? position = 1,
      Why? notDecided,
    }) => RunBlocker(
      kind: kind,
      stepKey: stepKey,
      valueKey: valueKey,
      position: position,
      notDecided: notDecided,
    );
    expect(blockerWith(), blockerWith());
    differ(blockerWith(), blockerWith(position: 2), 'position');
    differ(blockerWith(), blockerWith(position: null), 'no position');
    differ(blockerWith(), blockerWith(valueKey: 'fixture.V2'), 'valueKey');
    differ(blockerWith(), blockerWith(stepKey: 'fixture.R3'), 'stepKey');
    differ(
      blockerWith(),
      blockerWith(kind: RunBlockerKind.stepNotAnswered),
      'kind',
    );
    differ(
      blockerWith(),
      blockerWith(notDecided: const WaitsFor('fixture.Q1')),
      'notDecided',
    );

    final warning = fixtureRunWarning(WarningLevel.warning);
    expect(
      RunWarningAtLeast(warning, mayBeHigher: const [WaitsFor('fixture.Q1')]),
      RunWarningAtLeast(warning, mayBeHigher: const [WaitsFor('fixture.Q1')]),
    );
    differ(
      RunWarningAtLeast(warning, mayBeHigher: const [WaitsFor('fixture.Q1')]),
      RunWarningAtLeast(warning, mayBeHigher: const [WaitsFor('fixture.Q2')]),
      'mayBeHigher',
    );
    differ(
      RunWarningAtLeast(warning, mayBeHigher: const [WaitsFor('fixture.Q1')]),
      RunWarningAtLeast(
        fixtureRunWarning(WarningLevel.critical),
        mayBeHigher: const [WaitsFor('fixture.Q1')],
      ),
      'warning',
    );
  });

  test('a completion refused copies its list, which cannot be changed, and '
      'is never empty; nor is a refusal for the cells at a date (review of '
      'the seams, fault Z8, and "never empty")', () {
    final blockers = <RunBlocker>[blocker];
    final refused = CompletionRefused(blockers);
    blockers.add(
      const RunBlocker(kind: RunBlockerKind.stepSkipped, stepKey: 'fixture.R9'),
    );
    expect(refused.blockers, [blocker]);
    expect(() => refused.blockers.clear(), throwsUnsupportedError);
    expect(refused, isNot(CompletionRefused(blockers)));
    expect(() => CompletionRefused(const []), throwsA(isA<AssertionError>()));
    expect(() => RefusedCellsAtDate(const []), throwsA(isA<AssertionError>()));
  });

  test('every view type and outcome is compared by what it holds', () {
    final warning = fixtureRunWarning(WarningLevel.info);
    final spec = const RunNumberSpec(
      unit: RunNoUnit(),
      required: Known(false),
      maxDecimals: 1,
    );
    for (final make in <Object Function()>[
      fixtureRunHead,
      fixtureRunView,
      () => RunHistoryEntry(
        head: fixtureRunHead(state: RunState.completed),
        recordedWarnings: const {WarningLevel.critical: 1},
      ),
      () => RunRecord(
        view: fixtureRunView(),
        hash: RunHashCheck.matches,
        showsDraftNotice: false,
      ),
      () => const StartableList(
        definitionId: 1,
        title: Undecided('fixture.Q3'),
        listLanguage: 'en',
      ),
      () => RunAppText(
        id: 'fixture.TX1',
        text: Known(LocalizedText.english('Fixture text')),
      ),
      () => RunValueView(
        valueKey: 'fixture.V2',
        type: const Known(ValueType.choice),
        spec: spec,
        label: const Known(null),
        options: const [],
        slots: [
          RunValueSlot(
            position: null,
            entry: const RunEntryChoice('fixture.V2.a'),
            target: const RunValueTarget(
              stepKey: 'fixture.R3',
              valueKey: 'fixture.V2',
              subject: AboutBattery('fixture.B1'),
            ),
            blocksCompletion: true,
          ),
        ],
      ),
      () => const RunBlocker(
        kind: RunBlockerKind.notDecided,
        stepKey: 'fixture.R1',
        notDecided: WaitsFor('fixture.Q1'),
      ),
      () => RunTimedView(
        timer: const TimerNotDecided(WaitsFor('fixture.Q1')),
        record: TimerRecord(
          startedAt: DateTime.utc(2026, 12, 7, 10),
          held: const Duration(seconds: 1),
        ),
      ),
      () => RunWarningAt(warning),
      () => RunWarningAtLeast(
        warning,
        mayBeHigher: const [WaitsFor('fixture.Q1')],
      ),
      () => const RunNotJudged(fixtureNotJudged),
      () => RunCellsAtPosition(1, cellIds: const [1, 2]),
      () => const RunCellAtPosition(
        1,
        cellId: 1,
        takesNoValue: WaitsFor('fixture.Q2'),
      ),
      () => const RunNoCellAtPosition(1),
      () => const RunUnitOfFile(FormatUnit.bar),
      () => const RunNoUnit(),
      () => const RunUnitBySetting(UnitBySetting.depth, RunSystem.metric),
      () => const RunUnitNotDecided(WaitsFor('fixture.Q9')),
      () => const RunEntryEmpty(),
      () => RunEntryNumber(ExactDecimal.parse('2')),
      () => const RunEntryTyping('2.'),
      () => const RunEntryText('fixture'),
      () => const RunEntryChoice('fixture.V2.a'),
      () => RunEntryCellAge(
        installationDate: CalendarDate(2026, 1, 1),
        age: CalendarCount(BigInt.one, years: false),
        judged: const CellAgeNotJudged(),
        dates: const CellDatesNotRead(),
      ),
      () => RunEntryCellAge(
        installationDate: CalendarDate(2026, 1, 1),
        age: CalendarCount(BigInt.one, years: false),
        dates: const CellDatesNotRead(),
      ),
      // Decision D101 (a): the kind of the cell, an added field.
      () => RunEntryCellAge(
        installationDate: CalendarDate(2026, 1, 1),
        age: CalendarCount(BigInt.one, years: false),
        judged: const CellAgeNotJudged(),
        dates: const CellDatesNotRead(),
        kind: const Undecided('fixture.Q4'),
      ),
      () => RunWorksheetTyped(fixtureCellSlot(1), atThisRow: true),
      () => RunWorksheetComputed(const ComputationMissing()),
      () => RunWorksheetPrinted(Known(LocalizedText.english('Fixture'))),
      () => const RunStarted(3),
      () => StartRefusedRunInProgress(fixtureRunHead()),
      () => const StartRefusedUnitArchived(),
      () => const StartRefusedListRetired(),
      () => RefusedCellsAtDate(const [RunNoCellAtPosition(1)]),
      () => const Saved(),
      () => const SaveRefusedNotStorable(),
      () => const RunCompleted(),
      () => CompletionRefused([blocker]),
      () => const CompletionNotJudged(),
      () => const RunAborted(reasonKept: true),
      () => const RunCancelled(),
      () => const RunAlreadyClosed(RunState.completed),
      () => const RunGone(),
      () => RunOpened(fixtureRunView()),
      () => RunUnreadable(fixtureRunHead()),
      () => RecordOpened(
        RunRecord(
          view: fixtureRunView(),
          hash: RunHashCheck.differs,
          showsDraftNotice: true,
        ),
      ),
      () => RecordInProgress(fixtureRunHead()),
      () => RecordUnreadable(
        fixtureRunHead(state: RunState.aborted),
        recorded: [RunWarningAt(warning)],
        hash: RunHashCheck.matches,
      ),
    ]) {
      _sameEachTime(make);
    }
    expect(
      const RunAlreadyClosed(RunState.completed),
      isNot(const RunAlreadyClosed(RunState.aborted)),
    );
    // Decision D101 (a): two lines of age that differ only by the kind of
    // the cell differ.
    expect(
      RunEntryCellAge(
        installationDate: CalendarDate(2026, 1, 1),
        age: CalendarCount(BigInt.one, years: false),
        judged: const CellAgeNotJudged(),
        dates: const CellDatesNotRead(),
        kind: const Known(CellKind.galvanic),
      ),
      isNot(
        RunEntryCellAge(
          installationDate: CalendarDate(2026, 1, 1),
          age: CalendarCount(BigInt.one, years: false),
          judged: const CellAgeNotJudged(),
          dates: const CellDatesNotRead(),
          kind: const Known(CellKind.solidState),
        ),
      ),
    );
    expect(
      const RunValueTarget(stepKey: 'fixture.R1', valueKey: 'fixture.V1'),
      isNot(
        const RunValueTarget(
          stepKey: 'fixture.R1',
          valueKey: 'fixture.V1',
          subject: AboutCell(1),
        ),
      ),
    );
  });
}
