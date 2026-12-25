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

// The join of the run screen (task G of the trip build; map of M6, section
// D, "T-join"; the contract of the seams, part G): the timers settled when
// the screen opens and when the application comes back to the front, the
// alerts of the running timers asked again, and what the screen does before
// a closing (`beforeClosing`), on the fake runs repository, a clock that the
// test moves and alerts of the phone that the test plays.
//
// The timed rows are those of the shipped Sidewinder list (join_fixtures.dart):
// every duration comes from the generated file, and every expected time
// held is computed by the timer model on the record the view carries, never
// typed. TEST FIXTURES, INVENTED: the instants of the clock and of the
// starts; the view with a timed row whose number is null.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_join.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../support/fake_runs_repository.dart';
import 'join_fixtures.dart';
import 'parts/support/parts_fixtures.dart' show quoteOf;
import 'run_fixtures.dart'
    show fakeRunsWith, pumpRunScreen, showRead, sidewinderShapedView;

// FIELD-63: the sentence of his "all yes" of 2026-12-25 to W23, from his
// answer R15 (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md,
// W23), written on line 92 of REQUIREMENTS.md by round A. The model half:
// test/timers/keep_going_test.dart; the stop on the screen:
// test/ui/run/parts/timed_step_part_test.dart.
final _field63 = quoteOf(
  'L92: "When a timer is left running, the application is left for a long '
  'time and "keep going" is chosen on the way back, the whole time since '
  'the start is the time held."',
);

/// TEST FIXTURE, INVENTED: how long the application is left after the end
/// of a timer (question R15: "the application is left for a long time"),
/// the same as in test/timers/keep_going_test.dart.
const Duration _longAbsence = Duration(hours: 3);

/// A start of the timer of [rowId] at [at], as the run stores it (the
/// model's `startTimer`).
TimerRecord _startedAt(Shipped shipped, String rowId, DateTime at) =>
    startTimer(timerOf(shipped, rowId), TimerRecord.none, at)!;

void main() {
  final shipped = Shipped.read();

  group('when the screen opens', () {
    testWidgets('the time held that the screen asks the fake to save (its record is proved on the real repository: run_join_on_data_test.dart) (a timer whose '
        'end passed while the screen was away): its time held is written '
        'ONCE, at its end, the duration, never the time to now; the part of '
        'its row and the join both see the end', (tester) async {
      final timer = timerOf(shipped, r35);
      // INVENTED: started twice its duration before the screen opens.
      final record = _startedAt(shipped, r35, t0.subtract(timer.length * 2));
      final runs = fakeRunsWith(timedRunView(shipped, records: {r35: record}));
      final clock = FixtureClock(t0);
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: FakeTimerAlerts(),
      );
      final ended = TimerRecord(
        startedAt: record.startedAt,
        held: timer.length,
      );
      expect(ended, settleTimer(timer, record, clock.now()));
      expect(timerSavesOf(runs.calls, r35), [timerSave(r35, ended)]);
      // Nothing written for the timers never run.
      expect(timerSavesOf(runs.calls, r37), isEmpty);
      expect(timerSavesOf(runs.calls, r46), isEmpty);
    });

    testWidgets('the alert of every timer still running is asked of the phone '
        'again, at its end, with the slot of the NUMBER of its row and the '
        'texts of the part of the row (decision D65 (j))', (tester) async {
      final r37timer = timerOf(shipped, r37);
      final r46timer = timerOf(shipped, r46);
      // INVENTED: both started a second before the screen opens.
      final start = t0.subtract(const Duration(seconds: 1));
      final records = {
        r37: _startedAt(shipped, r37, start),
        r46: _startedAt(shipped, r46, start),
      };
      final runs = fakeRunsWith(timedRunView(shipped, records: records));
      final alerts = FakeTimerAlerts();
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: FixtureClock(t0),
        alerts: alerts,
      );
      expect(alerts.scheduled, [
        expectedAlert(
          shipped,
          r37,
          records[r37]!.startedAt!.add(r37timer.length),
        ),
        expectedAlert(
          shipped,
          r46,
          records[r46]!.startedAt!.add(r46timer.length),
        ),
      ]);
      // The slot is the number of the row of the shipped list, not its place
      // in this view.
      expect(alerts.scheduled.map((a) => a.slot), [
        shipped.numberOf(r37),
        shipped.numberOf(r46),
      ]);
      expect(runs.calls, isEmpty, reason: 'a running timer writes nothing');
    });

    testWidgets('a timed row whose number is null gets NO alert, and no slot '
        'is computed for it (TimerAlert.slot)', (tester) async {
      // INVENTED: the view of R37, its number taken off.
      final start = t0.subtract(const Duration(seconds: 1));
      final shown = shipped.rowView(
        r37,
        timed: shipped.timedView(r37, _startedAt(shipped, r37, start)),
      );
      final row = RunRowView(
        key: shown.key,
        kind: shown.kind,
        text: shown.text,
        step: shown.step,
        timed: shown.timed,
      );
      expect(row.number, isNull);
      final runs = fakeRunsWith(shipped.runView([row]));
      final alerts = FakeTimerAlerts();
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: FixtureClock(t0),
        alerts: alerts,
      );
      expect(find.byType(TimedStepPart), findsOneWidget);
      expect(alerts.scheduled, isEmpty);
      expect(alerts.calls.where((c) => c.startsWith('scheduleEnd')), isEmpty);
    });

    testWidgets('a closed run settles nothing and asks no alert', (
      tester,
    ) async {
      final timer = timerOf(shipped, r35);
      final record = _startedAt(shipped, r35, t0.subtract(timer.length * 2));
      final runs = fakeRunsWith(
        timedRunView(
          shipped,
          records: {r35: record},
          state: RunState.completed,
        ),
      );
      final alerts = FakeTimerAlerts();
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: FixtureClock(t0),
        alerts: alerts,
      );
      expect(runs.calls, isEmpty);
      expect(alerts.calls, isEmpty);
    });
  });

  group('when the application comes back to the front', () {
    testWidgets('a timer that ended while the application was away is '
        'written at its end, once; the alerts of the timers still running '
        'are asked again; the phone\'s permissions are read again by the '
        'wiring of the alerts, not by the screen', (tester) async {
      final r37timer = timerOf(shipped, r37);
      final start = t0.subtract(const Duration(seconds: 1));
      final records = {
        r37: _startedAt(shipped, r37, start),
        r46: _startedAt(shipped, r46, start),
      };
      final runs = fakeRunsWith(timedRunView(shipped, records: records));
      final alerts = FakeTimerAlerts();
      final clock = FixtureClock(t0);
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: alerts,
      );
      expect(alerts.scheduled, hasLength(2));
      final before = runs.reads;

      await goAway(tester);
      // INVENTED: back after R37's end, before R46's.
      clock.advance(r37timer.length);
      expect(
        clock.now().isBefore(
          records[r46]!.startedAt!.add(timerOf(shipped, r46).length),
        ),
        isTrue,
      );
      await comeBack(tester);
      await frameFor(tester);

      final ended = settleTimer(r37timer, records[r37]!, clock.now())!;
      expect(ended.held, r37timer.length);
      expect(timerSavesOf(runs.calls, r37), [timerSave(r37, ended)]);
      expect(runs.reads, greaterThan(before), reason: 'the run is read again');
      // R46 still runs: its alert is asked again (it replaces the first).
      expect(alerts.scheduled.where((a) => a.slot == shipped.numberOf(r46)), [
        expectedAlert(
          shipped,
          r46,
          records[r46]!.startedAt!.add(timerOf(shipped, r46).length),
        ),
        expectedAlert(
          shipped,
          r46,
          records[r46]!.startedAt!.add(timerOf(shipped, r46).length),
        ),
      ]);
      expect(alerts.calls, isNot(contains('refresh')));
    });

    testWidgets('the alerts are asked ONCE per opening and once per return '
        'to the front: never at a read of the run, nor when the shade of the '
        'notifications is pulled over the screen (docs/step-7/reviews/m5/'
        'wave-3-review-g.md, "Should" 5, faults F4 and F5)', (tester) async {
      final start = t0.subtract(const Duration(seconds: 1));
      final records = {r46: _startedAt(shipped, r46, start)};
      final runs = fakeRunsWith(timedRunView(shipped, records: records));
      final alerts = FakeTimerAlerts();
      final clock = FixtureClock(t0);
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: alerts,
      );
      expect(alerts.scheduled, hasLength(1));
      // Three reads of the run (a field saved, the cells, the settings).
      for (final area in [
        DataArea.runContent,
        DataArea.cells,
        DataArea.settings,
      ]) {
        final reads = runs.reads;
        runs.emit(DataChange({area}));
        await frameFor(tester);
        expect(runs.reads, greaterThan(reads), reason: '$area is read');
      }
      expect(alerts.scheduled, hasLength(1));
      // The shade pulled over the screen and pushed back: still on screen.
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
      }
      await frameFor(tester);
      expect(alerts.scheduled, hasLength(1));
      // A real return: once.
      await goAway(tester);
      await comeBack(tester);
      await frameFor(tester);
      expect(alerts.scheduled, hasLength(2));
    });

    testWidgets('two returns write a time held once', (tester) async {
      final r37timer = timerOf(shipped, r37);
      final start = t0.subtract(const Duration(seconds: 1));
      final record = _startedAt(shipped, r37, start);
      final runs = fakeRunsWith(timedRunView(shipped, records: {r37: record}));
      final clock = FixtureClock(t0);
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: FakeTimerAlerts(),
      );
      clock.advance(r37timer.length);
      for (var i = 0; i < 2; i++) {
        await goAway(tester);
        await comeBack(tester);
        await frameFor(tester);
      }
      expect(timerSavesOf(runs.calls, r37), hasLength(1));
    });

    testWidgets('a screen put on top and taken off (decision D62 (e)) is not '
        'a return: nothing is settled, no alert is asked again, the run is '
        'not read again, and the timer under it runs on', (tester) async {
      final start = t0.subtract(const Duration(seconds: 1));
      final records = {r46: _startedAt(shipped, r46, start)};
      final runs = fakeRunsWith(timedRunView(shipped, records: records));
      final alerts = FakeTimerAlerts();
      final clock = FixtureClock(t0);
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: alerts,
      );
      expect(alerts.scheduled, hasLength(1));
      final reads = runs.reads;
      final part = tester.state(
        find.byWidgetPredicate(
          (w) => w is TimedStepPart && w.part.row.key == r46,
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        navigator.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: Text('Fixture screen on top')),
          ),
        ),
      );
      await frameFor(tester);
      navigator.pop();
      await frameFor(tester);
      expect(alerts.scheduled, hasLength(1));
      expect(runs.reads, reads);
      expect(runs.calls, isEmpty);
      // The timer under it is the same, still running (decision D62 (e)).
      final after = find.byWidgetPredicate(
        (w) => w is TimedStepPart && w.part.row.key == r46,
      );
      expect(tester.state(after), same(part));
      expect(find.byKey(const Key('timerStop')), findsOneWidget);
    });
  });

  group('before a closing (beforeClosing)', () {
    testWidgets('the time held that the screen asks the fake to save (its record is proved on the real repository: run_join_on_data_test.dart) (a timer still '
        'running at the touch of the big button): the time elapsed is saved '
        'before the future of beforeClosing ends', (tester) async {
      final r37timer = timerOf(shipped, r37);
      // INVENTED: started ten seconds before the touch.
      final record = _startedAt(
        shipped,
        r37,
        t0.subtract(const Duration(seconds: 10)),
      );
      final runs = fakeRunsWith(timedRunView(shipped, records: {r37: record}))
        ..holdWrites = Completer<void>();
      final clock = FixtureClock(t0);
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: FakeTimerAlerts(),
      );
      var done = false;
      unawaited(beforeClosingOf(tester)().then((_) => done = true));
      await frameFor(tester);
      final stopped = stopTimer(r37timer, record, clock.now())!;
      expect(stopped.held, lessThan(r37timer.length));
      expect(timerSavesOf(runs.calls, r37), [timerSave(r37, stopped)]);
      expect(done, isFalse, reason: 'the save has not ended');
      runs.holdWrites!.complete();
      await frameFor(tester);
      expect(done, isTrue);
    });

    testWidgets('the time held that the screen asks the fake to save (its record is proved on the real repository: run_join_on_data_test.dart) ("keep going" '
        'then the big button): the time really held is saved, with the '
        'keep-going choice of the ONE holder of the screen', (tester) async {
      final r37timer = timerOf(shipped, r37);
      final start = _startedAt(
        shipped,
        r37,
        t0.subtract(r37timer.length + const Duration(seconds: 1)),
      );
      // The end is recorded: the part offers "keep going".
      final reached = TimerRecord(
        startedAt: start.startedAt,
        held: r37timer.length,
      );
      final runs = fakeRunsWith(timedRunView(shipped, records: {r37: reached}));
      final clock = FixtureClock(t0);
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: FakeTimerAlerts(),
      );
      final keepGoing = find.byKey(const Key('timerKeepGoing'));
      await tester.ensureVisible(keepGoing);
      await tester.tap(keepGoing);
      await frameFor(tester);
      // INVENTED: two minutes more.
      clock.advance(const Duration(minutes: 2));
      await beforeClosingOf(tester)();
      await frameFor(tester);
      final held = stopTimer(r37timer, reached, clock.now(), keptGoing: true)!;
      expect(held.held, greaterThan(r37timer.length));
      expect(timerSavesOf(runs.calls, r37), [timerSave(r37, held)]);
    });

    // R15 of docs/step-7/questions-for-arnaud.md (line 27), his words of
    // 2026-12-23: "Yes it is"; FIELD-63 on line 92. That one case, closed
    // with no stop (review 1 of round H, Must 1); nothing claimed for any
    // other.
    for (final id in [r35, r37, r46]) {
      if (!timerOf(shipped, id).keepGoingOffered) continue;
      testWidgets('$id: FIELD-63 "$_field63": the timer left running, the '
          'application left for a long time (its end written on the way '
          'back, at the duration), "keep going" chosen, then the big button '
          'with no stop: the closing saves as the time held the whole time '
          'since the start', (tester) async {
        addTearDown(
          () => tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          ),
        );
        final timer = timerOf(shipped, id);
        final start = _startedAt(shipped, id, t0);
        final runs = fakeRunsWith(timedRunView(shipped, records: {id: start}));
        // INVENTED: the screen is in front a second after the start.
        final clock = FixtureClock(t0.add(const Duration(seconds: 1)));
        await pumpJoinedScreen(
          tester,
          () async => runs,
          clock: clock,
          alerts: FakeTimerAlerts(),
        );
        expect(timerSavesOf(runs.calls, id), isEmpty, reason: 'it runs');
        await goAway(tester);
        clock.advance(timer.length + _longAbsence);
        await comeBack(tester);
        await frameFor(tester);
        final ended = TimerRecord(
          startedAt: start.startedAt,
          held: timer.length,
        );
        expect(timerSavesOf(runs.calls, id), [timerSave(id, ended)]);
        await showReadFrames(
          tester,
          runs,
          timedRunView(shipped, records: {id: ended}),
        );
        // Past the wait after "Keep going" took the place of the button
        // (decision D95 (a)).
        clock.advance(TimedStepPart.noPressAfterChange);
        await frameFor(tester);
        final keepGoing = find.byKey(const Key('timerKeepGoing'));
        expect(keepGoing, findsOneWidget, reason: '"keep going" is offered');
        await tester.ensureVisible(keepGoing);
        await tester.tap(keepGoing);
        await frameFor(tester);
        runs.calls.clear();
        // INVENTED: two minutes more.
        clock.advance(const Duration(minutes: 2));
        await beforeClosingOf(tester)();
        await frameFor(tester);
        final whole = clock.now().difference(start.startedAt!);
        expect(whole, greaterThan(timer.length + _longAbsence));
        expect(timerSavesOf(runs.calls, id), [
          timerSave(id, TimerRecord(startedAt: start.startedAt, held: whole)),
        ]);
      });
    }

    testWidgets('a timer past its end that nobody stopped nor kept going '
        'records its duration; a timer never run records nothing', (
      tester,
    ) async {
      final r35timer = timerOf(shipped, r35);
      final record = _startedAt(shipped, r35, t0);
      final runs = fakeRunsWith(timedRunView(shipped, records: {r35: record}));
      final clock = FixtureClock(t0);
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: FakeTimerAlerts(),
      );
      // The screen goes away, so the part sees nothing; the closing comes
      // after the end.
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: FakeTimerAlerts(),
      );
      runs.calls.clear();
      clock.advance(r35timer.length * 3);
      await beforeClosingOf(tester)();
      await frameFor(tester);
      final expected = stopTimer(r35timer, record, clock.now())!;
      expect(expected.held, r35timer.length);
      // Written once, whether the part or the closing saw the end first.
      expect(timerSavesOf(runs.calls, r35), [timerSave(r35, expected)]);
      expect(timerSavesOf(runs.calls, r37), isEmpty);
      expect(timerSavesOf(runs.calls, r46), isEmpty);
    });

    testWidgets('a field typed and the big button touched at once: the '
        'write of the field lands before the closing reads the run', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView())
        ..holdWrites = Completer<void>();
      await pumpRunScreen(tester, runs);
      await tester.enterText(
        find.widgetWithText(TextField, 'Fixture location:'),
        'Fixture',
      );
      final reads = runs.reads;
      var done = false;
      unawaited(beforeClosingOf(tester)().then((_) => done = true));
      await frameFor(tester);
      expect(runs.calls, ['saveRunText(41, location, Fixture)']);
      expect(runs.reads, reads, reason: 'no read while the write runs');
      expect(done, isFalse);
      runs.holdWrites!.complete();
      await frameFor(tester);
      expect(runs.reads, reads + 1);
      expect(done, isTrue);
    });

    for (final (name, fail) in <(String, void Function(FakeRunsRepository))>[
      (
        'the run closed meanwhile',
        (runs) => runs.saveOutcomes[FakeRunWrite.saveTimer] =
            const RunAlreadyClosed(RunState.completed),
      ),
      (
        'the run gone',
        (runs) => runs.saveOutcomes[FakeRunWrite.saveTimer] = const RunGone(),
      ),
      (
        'the save failed',
        (runs) =>
            runs.failures[FakeRunWrite.saveTimer] = StateError('INVENTED'),
      ),
    ]) {
      testWidgets('a save of beforeClosing that is not kept ($name): its '
          'future completes with an error, after the other saves ended '
          '(decision D65 (c))', (tester) async {
        final records = {
          for (final key in [r37, r46])
            key: _startedAt(
              shipped,
              key,
              t0.subtract(const Duration(seconds: 10)),
            ),
        };
        final runs = fakeRunsWith(timedRunView(shipped, records: records));
        await pumpJoinedScreen(
          tester,
          () async => runs,
          clock: FixtureClock(t0),
          alerts: FakeTimerAlerts(),
        );
        fail(runs);
        Object? error;
        try {
          await beforeClosingOf(tester)();
        } on Object catch (e) {
          error = e;
        }
        await frameFor(tester);
        expect(error, isA<RunTimersNotSaved>());
        expect((error! as RunTimersNotSaved).stepKeys, [r37, r46]);
        // Round K21: no save was kept, so no timer is stopped and no alert
        // is to be taken off.
        expect((error as RunTimersNotSaved).stoppedSlots, isEmpty);
        expect(timerSavesOf(runs.calls, r37), hasLength(1));
        expect(timerSavesOf(runs.calls, r46), hasLength(1));
      });
    }
  });

  group('the reads of the view', () {
    testWidgets('the screen reads the run again on a change of the cells (a '
        'cell of a position corrected while the run is in progress)', (
      tester,
    ) async {
      final runs = fakeRunsWith(sidewinderShapedView());
      await pumpRunScreen(tester, runs);
      final before = runs.reads;
      runs.emit(DataChange(const {DataArea.cells}));
      await tester.pumpAndSettle();
      expect(runs.reads - before, 1);
    });

    testWidgets('a number that a new read shows otherwise (the unit setting '
        'changed) is never saved: a field saves only what the diver types', (
      tester,
    ) async {
      final runs = fakeRunsWith(
        sidewinderShapedView(
          entries: {'fixture.V1': RunEntryNumber(ExactDecimal.parse('30'))},
        ),
      );
      await pumpRunScreen(tester, runs);
      await showRead(
        tester,
        runs,
        sidewinderShapedView(
          system: RunSystem.imperial,
          entries: {'fixture.V1': RunEntryNumber(ExactDecimal.parse('98.43'))},
        ),
      );
      final field = find.widgetWithText(TextField, '98.43');
      expect(field, findsOneWidget, reason: 'the field shows the new read');
      expect(runs.calls, isEmpty);
    });
  });

  testWidgets('the ONE holder of the "keep going" choices lives as long as '
      'the screen: the closing reads the choice made on a row, and a screen '
      'opened again starts with none', (tester) async {
    final r37timer = timerOf(shipped, r37);
    final start = _startedAt(
      shipped,
      r37,
      t0.subtract(r37timer.length + const Duration(seconds: 1)),
    );
    final reached = TimerRecord(
      startedAt: start.startedAt,
      held: r37timer.length,
    );
    final runs = fakeRunsWith(timedRunView(shipped, records: {r37: reached}));
    final clock = FixtureClock(t0);
    await pumpJoinedScreen(
      tester,
      () async => runs,
      clock: clock,
      alerts: FakeTimerAlerts(),
    );
    final keepGoing = find.byKey(const Key('timerKeepGoing'));
    await tester.ensureVisible(keepGoing);
    await tester.tap(keepGoing);
    await frameFor(tester);
    // The list is built again (a new read): the choice stays.
    await showReadFrames(
      tester,
      runs,
      timedRunView(shipped, records: {r37: reached}),
    );
    expect(find.byKey(const Key('timerKeepGoing')), findsNothing);
    // Left and opened again: a new holder, no choice.
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpJoinedScreen(
      tester,
      () async => runs,
      clock: clock,
      alerts: FakeTimerAlerts(),
    );
    runs.calls.clear();
    clock.advance(const Duration(minutes: 2));
    await beforeClosingOf(tester)();
    await frameFor(tester);
    expect(timerSavesOf(runs.calls, r37), isEmpty);
    expect(find.byType(RunScreen), findsOneWidget);
  });
}

/// Gives the screen the run [view] as the database announces a write, with
/// frames that do not wait for a running timer to stop.
Future<void> showReadFrames(
  WidgetTester tester,
  FakeRunsRepository runs,
  RunView view,
) async {
  runs.runs[fixtureRunId] = RunOpened(view);
  runs.emit(DataChange(const {DataArea.runContent}));
  await frameFor(tester);
}
