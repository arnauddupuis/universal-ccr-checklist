// The join of the run screen on the REAL runs repository (task G of the
// trip build): a Sidewinder run started on a database file in a temporary
// folder of this machine, seeded from the SHIPPED files of
// assets/checklists/ (the fixture of the tests of the runs repository,
// test/data/repositories/runs_repository_support.dart), shown on the run
// screen with the parts of M6, on a clock that the test moves. What the
// screen saved is read back through the repository, and what the view
// judges is the repository's: no time held, duration or level is typed
// here; each expected time held is computed by the timer model on the
// record the view carries.
//
// TEST FIXTURES, INVENTED: the instants of the clock and of the starts (and
// what runs_repository_support.dart names as invented: the unit, its cells,
// the day of the run).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/database_runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/parts/part_texts.dart'
    show TimerJudgementBox;
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';

import '../../data/repositories/runs_repository_support.dart'
    show RunsFixture, r35, r37, rowOf;
import 'join_fixtures.dart'
    show FakeTimerAlerts, FixtureClock, beforeClosingOf, pumpJoinedScreen;

/// FIELD-45. REQUIREMENTS.md, line 92.
const String _field45 = 'The time a test was really held is recorded.';

/// TEST FIXTURE, INVENTED: the instant the screen opens.
final DateTime _opens = DateTime.utc(2026, 12, 6, 8, 5, 30);

/// The runs repository of [fx], counting the saves of a timer by step.
final class _CountingRuns extends DatabaseRunsRepository {
  _CountingRuns(RunsFixture fx)
    : super(database: fx.store, content: fx.content);

  /// The step of every save of a timer, in order.
  final List<String> timerSaves = [];

  @override
  Future<SaveOutcome> saveTimer(
    int runId,
    String stepKey, {
    required DateTime startedAt,
    required Duration? held,
  }) {
    timerSaves.add(stepKey);
    return super.saveTimer(runId, stepKey, startedAt: startedAt, held: held);
  }
}

/// A run started on a new database, and the repository the screen uses.
Future<(RunsFixture, _CountingRuns, int)> _started(WidgetTester tester) async {
  final fx = (await tester.runAsync(RunsFixture.open))!;
  final id = (await tester.runAsync(fx.start))!;
  // The screens go first, so that no read runs on a closed database; the
  // database is closed in the real zone, where its isolate answers.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(fx.store.close);
  });
  return (fx, _CountingRuns(fx), id);
}

/// The view of the run [id], read through the repository of [fx] beside
/// the screen (in the zone of the test, the database answering between the
/// frames: a read of the real zone would wait behind the reads of the
/// screen).
Future<RunView> _view(WidgetTester tester, RunsFixture fx, int id) async {
  RunRead? read;
  unawaited(fx.runs.run(id).then((r) => read = r));
  await _settle(tester, until: () => read != null);
  expect(read, isA<RunOpened>());
  return (read! as RunOpened).view;
}

/// Lets the database answer: real time passes between frames until [until]
/// holds (or for a number of frames).
Future<void> _settle(WidgetTester tester, {bool Function()? until}) async {
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (until == null ? i >= 20 : until()) break;
  }
}

/// Saves on [runs] the start of the timer of [stepKey] at [at], as the
/// model gives it, and returns it.
Future<TimerRecord> _start(
  WidgetTester tester,
  RunsFixture fx,
  int id,
  String stepKey,
  DateTime at, {
  bool reached = false,
}) async {
  final view = await _view(tester, fx, id);
  final timer = rowOf(view, stepKey).timed!.timer as TimedRow;
  final started = startTimer(timer, TimerRecord.none, at)!;
  final record = reached
      ? TimerRecord(startedAt: started.startedAt, held: timer.length)
      : started;
  final saved = await tester.runAsync(
    () => fx.runs.saveTimer(
      id,
      stepKey,
      startedAt: record.startedAt!,
      held: record.held,
    ),
  );
  expect(saved, const Saved());
  return record;
}

Future<void> _pump(
  WidgetTester tester,
  _CountingRuns runs,
  int id,
  FixtureClock clock,
) async {
  await pumpJoinedScreen(
    tester,
    () async => runs,
    runId: id,
    clock: clock,
    alerts: FakeTimerAlerts(),
    frames: 1,
  );
  await _settle(
    tester,
    until: () => find.byType(TimedStepPart).evaluate().isNotEmpty,
  );
  await _settle(tester);
}

/// Calls what the screen gives the closing and lets the database answer
/// until its future ends.
Future<void> _beforeClosing(WidgetTester tester) async {
  var done = false;
  Object? error;
  unawaited(
    beforeClosingOf(tester)().then(
      (_) => done = true,
      onError: (Object e) {
        error = e;
        done = true;
      },
    ),
  );
  await _settle(tester, until: () => done);
  expect(done, isTrue);
  expect(error, isNull);
}

void main() {
  testWidgets('FIELD-45, "$_field45" (the part of the join, on the real '
      'repository): a Sidewinder run opened with a timer that ended while the '
      'screen was away records its time held ONCE, equal to its duration; '
      'the screen draws what the view then judges on that timer', (
    tester,
  ) async {
    final (fx, runs, id) = await _started(tester);
    final timer =
        rowOf(await _view(tester, fx, id), r35).timed!.timer as TimedRow;
    // INVENTED: started twice its duration before the screen opens.
    final record = await _start(tester, fx, id, r35, _opens - timer.length * 2);
    final clock = FixtureClock(_opens);
    await _pump(tester, runs, id, clock);

    final view = await _view(tester, fx, id);
    final timed = rowOf(view, r35).timed!;
    expect(timed.record, settleTimer(timer, record, clock.now()));
    expect(timed.record.held, timer.length);
    expect(runs.timerSaves.where((k) => k == r35), hasLength(1));
    // What the view judges on that timer, as the screen draws it.
    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, runs, id, clock);
    final part = find.byWidgetPredicate(
      (w) => w is TimedStepPart && w.part.row.key == r35,
    );
    expect(
      find.descendant(of: part, matching: find.byType(TimerJudgementBox)),
      findsNWidgets(timed.judgements.length),
    );
    expect(runs.timerSaves.where((k) => k == r35), hasLength(1));
  });

  testWidgets('FIELD-45, "$_field45" (the part of the join, on the real '
      'repository): a timer running at the touch of the big button records '
      'the time elapsed before the confirmation reads the run', (tester) async {
    final (fx, runs, id) = await _started(tester);
    // INVENTED: started ten seconds before the screen opens.
    final record = await _start(
      tester,
      fx,
      id,
      r37,
      _opens.subtract(const Duration(seconds: 10)),
    );
    final clock = FixtureClock(_opens);
    await _pump(tester, runs, id, clock);
    // INVENTED: the big button touched five seconds later.
    clock.advance(const Duration(seconds: 5));
    await _beforeClosing(tester);

    final view = await _view(tester, fx, id);
    final timed = rowOf(view, r37).timed!;
    final expected = stopTimer(timed.timer as TimedRow, record, clock.now())!;
    expect(timed.record, expected);
    expect(expected.held, const Duration(seconds: 15));
  });

  testWidgets('FIELD-45, "$_field45" (the part of the join, on the real '
      'repository): "keep going" then the big button records the time '
      'really held, not the duration (decision D63 (d))', (tester) async {
    final (fx, runs, id) = await _started(tester);
    final timer =
        rowOf(await _view(tester, fx, id), r37).timed!.timer as TimedRow;
    // INVENTED: the end reached and recorded a second before the screen
    // opens.
    final record = await _start(
      tester,
      fx,
      id,
      r37,
      _opens - timer.length - const Duration(seconds: 1),
      reached: true,
    );
    final clock = FixtureClock(_opens);
    await _pump(tester, runs, id, clock);
    final keepGoing = find.byKey(const Key('timerKeepGoing'));
    await tester.ensureVisible(keepGoing);
    await tester.tap(keepGoing);
    await tester.pump();
    // INVENTED: kept going for two minutes more.
    clock.advance(const Duration(minutes: 2));
    await _beforeClosing(tester);
    final view = await _view(tester, fx, id);
    final timed = rowOf(view, r37).timed!;
    final expected = stopTimer(timer, record, clock.now(), keptGoing: true)!;
    expect(timed.record, expected);
    expect(timed.record.held, greaterThan(timer.length));
  });
}

extension on DateTime {
  DateTime operator -(Duration d) => subtract(d);
}
