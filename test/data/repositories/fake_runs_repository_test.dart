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

// The fake of the runs repository (test/support/fake_runs_repository.dart)
// does what the widget tests of tasks S, P, C, E and H will count on: it
// gives what a test put in, records each write when it is asked, holds and
// fails reads and writes, gives the outcome a test sets, and announces a
// change only on emit. INVENTED values only.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show FormatUnit;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import '../../support/fake_runs_repository.dart';
import 'run_view_fixtures.dart';

void main() {
  const target = RunValueTarget(
    stepKey: 'fixture.R2',
    valueKey: 'fixture.V1',
    subject: AboutCell(101),
  );
  final date = CalendarDate(2026, 12, 7);
  final time = ClockTime(9, 30);
  final started = DateTime.utc(2026, 12, 7, 9, 40);

  Future<List<Object>> everyWrite(FakeRunsRepository runs) async => [
    await runs.start(unitId: 2, definitionId: 5, date: date, time: time),
    await runs.saveRunText(7, RunText.location, 'Fixture site'),
    await runs.saveDateTime(7, date, null),
    await runs.saveStepState(7, 'fixture.R1', AnswerState.passed),
    await runs.saveNumber(
      7,
      target,
      number: null,
      typedText: '9,',
      typedIn: const RunUnitOfFile(FormatUnit.millivolts),
    ),
    await runs.saveText(7, target, 'fixture text'),
    await runs.saveChoice(7, target, 'fixture.V1.a'),
    await runs.saveTimer(
      7,
      'fixture.R1',
      startedAt: started,
      held: const Duration(seconds: 2),
    ),
    await runs.complete(7),
    await runs.abort(8, reason: 'fixture reason'),
    await runs.cancel(9),
  ];

  // TEST FIXTURE: the runs 7, 8 and 9 in progress, and the list 5 offered on
  // the unit 2, so that every write meets a state it is kept in.
  FakeRunsRepository inProgress() => FakeRunsRepository()
    ..runs = {
      for (final id in [7, 8, 9])
        id: RunOpened(fixtureRunView(head: fixtureRunHead(runId: id))),
    }
    ..startable = {
      2: [
        const StartableList(
          definitionId: 5,
          title: Undecided('fixture.Q3'),
          listLanguage: 'en',
        ),
      ],
    };

  test(
    'an empty fake gives nothing, and every run and record is gone',
    () async {
      final runs = FakeRunsRepository();
      expect(await runs.inProgress(), isNull);
      expect(await runs.startableLists(2), isEmpty);
      expect(await runs.run(7), const RunGone());
      expect(await runs.summaries(2), isNull);
      expect(await runs.record(7), const RunGone());
      expect(runs.reads, 5);
      expect(runs.calls, isEmpty);
    },
  );

  test('it gives what a test put in', () async {
    final head = fixtureRunHead();
    final view = fixtureRunView();
    final summary = RunHistoryEntry(head: head);
    final record = RecordInProgress(head);
    final list = const StartableList(
      definitionId: 5,
      title: Undecided('fixture.Q3'),
      listLanguage: 'en',
    );
    final runs = FakeRunsRepository()
      ..running = head
      ..startable = {
        2: [list],
      }
      ..runs = {7: RunOpened(view)}
      ..summariesOf = {
        2: [summary],
      }
      ..records = {7: record};
    expect(await runs.inProgress(), head);
    expect(await runs.startableLists(2), [list]);
    expect(await runs.run(7), RunOpened(view));
    expect(await runs.summaries(2), [summary]);
    expect(await runs.record(7), record);
  });

  test('every write is recorded with what it was given, and gives its '
      'default outcome', () async {
    final runs = inProgress();
    expect(await everyWrite(runs), [
      const RunStarted(1000),
      const Saved(),
      const Saved(),
      const Saved(),
      const Saved(),
      const Saved(),
      const Saved(),
      const Saved(),
      const RunCompleted(),
      const RunAborted(reasonKept: true),
      const RunCancelled(),
    ]);
    expect(runs.nextId, 1001);
    expect(runs.calls, [
      'start(2, 5, 2026-12-07, 09:30)',
      'saveRunText(7, location, Fixture site)',
      'saveDateTime(7, 2026-12-07, null)',
      'saveStepState(7, fixture.R1, passed)',
      'saveNumber(7, fixture.R2, fixture.V1, ${const AboutCell(101)}, null, 9,, '
          '${const RunUnitOfFile(FormatUnit.millivolts)})',
      'saveText(7, fixture.R2, fixture.V1, ${const AboutCell(101)}, fixture text)',
      'saveChoice(7, fixture.R2, fixture.V1, ${const AboutCell(101)}, '
          'fixture.V1.a)',
      'saveTimer(7, fixture.R1, 2026-12-07T09:40:00.000Z, 2000000)',
      'complete(7)',
      'abort(8, fixture reason)',
      'cancel(9)',
    ]);
  });

  test('it gives the outcome a test sets, for each kind of write', () async {
    final head = fixtureRunHead();
    final runs = FakeRunsRepository()
      ..startOutcome = StartRefusedRunInProgress(head)
      ..saveOutcomes = {
        for (final kind in FakeRunWrite.values)
          kind: const RunAlreadyClosed(RunState.completed),
      }
      ..completeOutcome = const CompletionNotJudged()
      ..abortOutcome = const RunGone()
      ..cancelOutcome = const RunAlreadyClosed(RunState.aborted);
    final outcomes = await everyWrite(runs);
    expect(outcomes.first, StartRefusedRunInProgress(head));
    expect(
      outcomes.sublist(1, 8),
      everyElement(const RunAlreadyClosed(RunState.completed)),
    );
    expect(outcomes.sublist(8), [
      const CompletionNotJudged(),
      const RunGone(),
      const RunAlreadyClosed(RunState.aborted),
    ]);
  });

  test('every write fails while writeFailure is set, and one kind only with '
      'failures', () async {
    final runs = inProgress()..writeFailure = StateError('fixture');
    for (final write in <Future<Object> Function()>[
      () => runs.start(unitId: 2, definitionId: 5, date: date, time: time),
      () => runs.saveRunText(7, RunText.notes, ''),
      () => runs.saveTimer(7, 'fixture.R1', startedAt: started, held: null),
      () => runs.complete(7),
      () => runs.abort(7),
      () => runs.cancel(7),
    ]) {
      await expectLater(write(), throwsStateError);
    }
    runs.writeFailure = null;
    runs.failures = {FakeRunWrite.saveNumber: StateError('fixture')};
    await expectLater(
      runs.saveNumber(
        7,
        target,
        number: ExactDecimal.parse('9'),
        typedText: null,
        typedIn: const RunNoUnit(),
      ),
      throwsStateError,
    );
    expect(await runs.saveText(7, target, null), const Saved());
    expect(runs.calls, hasLength(8));
  });

  test('every read fails while readFailure is set', () async {
    final runs = FakeRunsRepository()..readFailure = StateError('fixture');
    for (final read in <Future<Object?> Function()>[
      runs.inProgress,
      () => runs.startableLists(2),
      () => runs.run(7),
      () => runs.summaries(2),
      () => runs.record(7),
    ]) {
      await expectLater(read(), throwsStateError);
    }
  });

  test('a held write is recorded when it is asked and ends when it is let '
      'go (a save that runs)', () async {
    final runs = FakeRunsRepository()..holdWrites = Completer<void>();
    var ended = false;
    final save = runs
        .saveStepState(7, 'fixture.R1', AnswerState.failed)
        .then((o) => ended = true);
    await pumpEventQueue();
    expect(runs.calls, ['saveStepState(7, fixture.R1, failed)']);
    expect(ended, isFalse);
    runs.holdWrites!.complete();
    await save;
    expect(ended, isTrue);
  });

  test('a held read ends when it is let go', () async {
    final runs = FakeRunsRepository()..holdReads = Completer<void>();
    RunRead? read;
    unawaited(runs.run(7).then((r) => read = r));
    await pumpEventQueue();
    expect(read, isNull);
    expect(runs.reads, 1);
    runs.holdReads!.complete();
    await pumpEventQueue();
    expect(read, const RunGone());
  });

  group('by default the fake follows the contract of the repository', () {
    test('a start is refused while a run is in progress, and for a list it '
        'does not offer on the unit; a run started becomes the run in '
        'progress and reads as opened', () async {
      final runs = inProgress()..runs = {};
      expect(
        await runs.start(unitId: 3, definitionId: 5, date: date, time: time),
        const RunGone(),
      );
      expect(
        await runs.start(unitId: 2, definitionId: 6, date: date, time: time),
        const RunGone(),
      );
      expect(runs.running, isNull);
      expect(
        await runs.start(unitId: 2, definitionId: 5, date: date, time: time),
        const RunStarted(1000),
      );
      final head = (await runs.inProgress())!;
      expect(head.runId, 1000);
      expect(head.unitId, 2);
      expect(head.unitName, FakeRunsRepository.unitNameOf(2));
      expect(head.state, RunState.inProgress);
      expect(head.date, date);
      expect(head.time, time);
      expect(head.listTitle, const Undecided<LocalizedText>('fixture.Q3'));
      final read = await runs.run(1000);
      expect(read, isA<RunOpened>());
      expect((read as RunOpened).view.head, head);
      expect(
        await runs.start(unitId: 2, definitionId: 5, date: date, time: time),
        StartRefusedRunInProgress(head),
      );
      expect(runs.nextId, 1001);
    });

    test('the view a started run reads as is the one a test gives', () async {
      final runs = inProgress()
        ..viewOfStarted = ((head) => fixtureRunView(head: head));
      await runs.start(unitId: 2, definitionId: 5, date: date, time: time);
      final view = (await runs.run(1000) as RunOpened).view;
      expect(view, fixtureRunView(head: runs.running));
    });

    test('every save answers gone for a run it does not hold, closed for a '
        'closed run, saved for a run in progress', () async {
      Future<List<SaveOutcome>> saves(
        FakeRunsRepository runs,
        int id,
      ) async => [
        await runs.saveRunText(id, RunText.notes, ''),
        await runs.saveDateTime(id, date, null),
        await runs.saveStepState(id, 'fixture.R1', AnswerState.passed),
        await runs.saveNumber(
          id,
          target,
          number: null,
          typedText: null,
          typedIn: const RunNoUnit(),
        ),
        await runs.saveText(id, target, null),
        await runs.saveChoice(id, target, null),
        await runs.saveTimer(id, 'fixture.R1', startedAt: started, held: null),
      ];
      final runs = inProgress()
        ..runs[10] = RunOpened(
          fixtureRunView(
            head: fixtureRunHead(runId: 10, state: RunState.completed),
          ),
        )
        ..runs[11] = RunUnreadable(
          fixtureRunHead(runId: 11, state: RunState.aborted),
        )
        ..runs[12] = const RunGone();
      expect(await saves(runs, 7), everyElement(const Saved()));
      expect(await saves(runs, 404), everyElement(const RunGone()));
      expect(await saves(runs, 12), everyElement(const RunGone()));
      expect(
        await saves(runs, 10),
        everyElement(const RunAlreadyClosed(RunState.completed)),
      );
      expect(
        await saves(runs, 11),
        everyElement(const RunAlreadyClosed(RunState.aborted)),
      );
    });

    test('a completion is refused with the blockers of the view, is not '
        'judged on an unreadable run, and once kept closes the run', () async {
      const blocker = RunBlocker(
        kind: RunBlockerKind.stepNotAnswered,
        stepKey: 'fixture.R1',
      );
      final blocked = fixtureRunView();
      final runs = inProgress()
        ..running = fixtureRunHead()
        ..runs[7] = RunOpened(
          RunView(
            head: blocked.head,
            diverName: blocked.diverName,
            location: null,
            buddy: null,
            notes: null,
            unitCellCount: blocked.unitCellCount,
            appTextsLanguage: blocked.appTextsLanguage,
            headers: blocked.headers,
            sections: blocked.sections,
            blockers: const [blocker],
          ),
        )
        ..runs[11] = RunUnreadable(fixtureRunHead(runId: 11));
      expect(await runs.complete(7), CompletionRefused(const [blocker]));
      expect(runs.running, fixtureRunHead(), reason: 'nothing written');
      expect(await runs.complete(11), const CompletionNotJudged());
      expect(await runs.complete(404), const RunGone());

      expect(await runs.complete(8), const RunCompleted());
      final closed = (await runs.run(8) as RunOpened).view;
      expect(closed.head.state, RunState.completed);
      expect(closed.blockers, isEmpty);
      expect(
        await runs.complete(8),
        const RunAlreadyClosed(RunState.completed),
      );
      expect(await runs.abort(8), const RunAlreadyClosed(RunState.completed));
      expect(await runs.cancel(8), const RunAlreadyClosed(RunState.completed));
    });

    test('an abort closes the run with its reason, also an unreadable one; a '
        'cancel deletes the run; neither is then in progress', () async {
      final runs = inProgress()
        ..running = fixtureRunHead()
        ..runs[11] = RunUnreadable(fixtureRunHead(runId: 11));
      expect(
        await runs.abort(7, reason: 'fixture reason'),
        const RunAborted(reasonKept: true),
      );
      final aborted = (await runs.run(7) as RunOpened).view.head;
      expect(aborted.state, RunState.aborted);
      expect(aborted.abortReason, 'fixture reason');
      expect(runs.running, isNull);
      expect(await runs.abort(7), const RunAlreadyClosed(RunState.aborted));
      expect(await runs.abort(11), const RunAborted(reasonKept: true));
      expect(
        await runs.run(11),
        RunUnreadable(fixtureRunHead(runId: 11, state: RunState.aborted)),
      );

      runs.running = fixtureRunHead(runId: 9);
      expect(await runs.cancel(9), const RunCancelled());
      expect(await runs.run(9), const RunGone());
      expect(runs.running, isNull);
      expect(await runs.cancel(9), const RunGone());
      expect(await runs.abort(404), const RunGone());
    });

    test('a closed run keeps neither the blockers nor the steps to skip that '
        'its view held in progress, as a record of the repository (review '
        'of the seams, fault F5)', () async {
      const blocker = RunBlocker(
        kind: RunBlockerKind.stepNotAnswered,
        stepKey: 'fixture.R1',
      );
      final open = fixtureRunView(skippedAtCompletion: const ['fixture.R2']);
      final runs = inProgress()
        ..running = fixtureRunHead()
        ..runs[7] = RunOpened(
          RunView(
            head: open.head,
            diverName: open.diverName,
            location: null,
            buddy: null,
            notes: null,
            unitCellCount: open.unitCellCount,
            appTextsLanguage: open.appTextsLanguage,
            headers: open.headers,
            sections: open.sections,
            blockers: const [blocker],
            skippedAtCompletion: const ['fixture.R2'],
          ),
        )
        ..runs[8] = RunOpened(
          fixtureRunView(
            head: fixtureRunHead(runId: 8),
            skippedAtCompletion: const ['fixture.R2'],
          ),
        );
      expect(await runs.abort(7), const RunAborted(reasonKept: true));
      final aborted = (await runs.run(7) as RunOpened).view;
      expect(aborted.head.state, RunState.aborted);
      expect(aborted.blockers, isEmpty);
      expect(aborted.skippedAtCompletion, isEmpty);
      expect(await runs.complete(8), const RunCompleted());
      final completed = (await runs.run(8) as RunOpened).view;
      expect(completed.head.state, RunState.completed);
      expect(completed.blockers, isEmpty);
      expect(completed.skippedAtCompletion, isEmpty);
    });

    test(
      'a run in progress wins over a list not offered: a start is refused '
      'for the run in progress first (review of the seams, fault F8)',
      () async {
        final head = fixtureRunHead();
        final runs = inProgress()..running = head;
        expect(
          await runs.start(unitId: 3, definitionId: 5, date: date, time: time),
          StartRefusedRunInProgress(head),
        );
        expect(
          await runs.start(unitId: 2, definitionId: 6, date: date, time: time),
          StartRefusedRunInProgress(head),
        );
        expect(runs.nextId, 1000, reason: 'nothing started');
      },
    );

    test('a negative time held throws, and nothing is recorded', () async {
      final runs = inProgress();
      await expectLater(
        runs.saveTimer(
          7,
          'fixture.R1',
          startedAt: started,
          held: -const Duration(microseconds: 1),
        ),
        throwsArgumentError,
      );
      expect(runs.calls, isEmpty);
    });

    test('decision D93 (2): a value in hours and minutes is saved as a text '
        'ONLY while it is not a duration yet, its minutes 60 or more ("1:75", '
        '":60"); a text that the field never writes (":", "1:", "1:30", '
        '"000:5", "1:59") throws, as a negative number does, and nothing is '
        'recorded', () async {
      final runs = inProgress();
      for (final text in [':', '1:', '1:30', '000:5', '1:59', '', 'soon']) {
        await expectLater(
          runs.saveHoursAndMinutes(7, target, minutes: null, typedText: text),
          throwsArgumentError,
          reason: text,
        );
      }
      await expectLater(
        runs.saveHoursAndMinutes(7, target, minutes: -1, typedText: null),
        throwsArgumentError,
      );
      expect(runs.calls, isEmpty);
      for (final text in ['1:75', ':60', '000:99']) {
        expect(
          await runs.saveHoursAndMinutes(
            7,
            target,
            minutes: null,
            typedText: text,
          ),
          const Saved(),
          reason: text,
        );
      }
      expect(runs.calls, hasLength(3));
    });

    test('an outcome a test sets wins over the state', () async {
      final runs = FakeRunsRepository()
        ..running = fixtureRunHead()
        ..startOutcome = const RunStarted(5)
        ..saveOutcomes = {FakeRunWrite.saveText: const Saved()}
        ..completeOutcome = const RunCompleted()
        ..abortOutcome = const RunAborted(reasonKept: false)
        ..cancelOutcome = const RunCancelled();
      expect(
        await runs.start(unitId: 2, definitionId: 5, date: date, time: time),
        const RunStarted(5),
      );
      expect(await runs.saveText(404, target, null), const Saved());
      expect(await runs.saveChoice(404, target, null), const RunGone());
      expect(await runs.complete(404), const RunCompleted());
      expect(await runs.abort(404), const RunAborted(reasonKept: false));
      expect(await runs.cancel(404), const RunCancelled());
    });
  });

  test('a change is announced on emit only, never by a write', () async {
    final runs = FakeRunsRepository();
    expect(runs.hasListener, isFalse);
    final seen = <DataChange>[];
    final subscription = runs.changes().listen(seen.add);
    expect(runs.hasListener, isTrue);
    await runs.saveRunText(7, RunText.buddy, 'Fixture buddy');
    await pumpEventQueue();
    expect(seen, isEmpty);
    runs.emit(DataChange({DataArea.runs}, unitId: 2));
    await pumpEventQueue();
    expect(seen, [
      DataChange({DataArea.runs}, unitId: 2),
    ]);
    await subscription.cancel();
  });
}
