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
    await runs.abort(7, reason: 'fixture reason'),
    await runs.cancel(7),
  ];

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
    final summary = RunSummary(head: head);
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
    final runs = FakeRunsRepository();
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
      'abort(7, fixture reason)',
      'cancel(7)',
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
    final runs = FakeRunsRepository()..writeFailure = StateError('fixture');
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
