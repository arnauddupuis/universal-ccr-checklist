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

// The join of the run screen through the REAL wiring of the timer alerts
// (lib/startup/timer_alerts_wiring.dart, StartedTimerAlerts) over the fake
// phone (FakeNotifications), on a controlled clock (decision D107 (b)): the
// screen asks again for the alert of every running timer when it opens and
// each time the application comes back to the front (RunTimersJoin.settle,
// lib/ui/run/run_screen.dart `_settleAgain`); an alert already pending for
// the same moment is left alone on the phone. On the device a cancel and a
// new alarm set less than five seconds ahead made Android deliver the end
// 4.3 to 4.6 s late (docs/step-7/trip-release-package-13.md, "SAID FIRST").
//
// The timed row is R37 of the shipped Sidewinder list (join_fixtures.dart):
// its duration comes from the generated file. TEST FIXTURES, INVENTED: the
// instants of the clock and of the start, the run.
import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';

import '../../reminders/support.dart' show RecordingNotifications;
import '../../support/app_fixtures.dart' show RecordingLog;
import 'join_fixtures.dart';
import 'run_fixtures.dart' show fakeRunsWith;

/// FIELD-44. REQUIREMENTS.md, line 92, "End of a timer".
const String _field44 =
    'REQUIREMENTS.md, line 92: "The phone also alerts when the application '
    'is in the background or the phone is locked."';

/// The calls in [calls] that change what the phone holds.
List<String> _phoneWrites(List<String> calls) => [
  for (final c in calls)
    if (c.startsWith('cancel') ||
        c.startsWith('schedule') ||
        c.startsWith('show '))
      c,
];

/// The real wiring, with each answer of [scheduleEnd] written down: what
/// the join asked, and what the phone answered.
final class _Answers implements TimerAlerts {
  _Answers(this.inner);

  final StartedTimerAlerts inner;

  /// Every alert asked by [scheduleEnd], with its answer, in order.
  final List<(TimerAlert, TimerAlertScheduled)> answers = [];

  @override
  ValueListenable<TimerAlertReach> get reach => inner.reach;

  @override
  Future<void> refresh() => inner.refresh();

  @override
  Future<TimerAlertScheduled> scheduleEnd(TimerAlert alert) async {
    final answer = await inner.scheduleEnd(alert);
    answers.add((alert, answer));
    return answer;
  }

  @override
  Future<bool> showNow(TimerAlert alert) => inner.showNow(alert);

  @override
  Future<void> cancel(int slot) => inner.cancel(slot);

  @override
  Future<void> cancelAll() => inner.cancelAll();

  @override
  Future<void> askNotifications() => inner.askNotifications();

  @override
  Future<void> openExactAlarmSettings() => inner.openExactAlarmSettings();
}

/// The wiring of one process over [phone], on [clock], for the run of the
/// fixtures (as the start-up builds it).
StartedTimerAlerts _wiringOver(Notifications phone, FixtureClock clock) =>
    StartedTimerAlerts(
      notifications: phone,
      touches: const Stream.empty(),
      runInProgress: () async => fixtureRunId,
      log: RecordingLog(),
      now: clock.now,
    );

/// TEST FIXTURE, INVENTED: a channel of the notifications that are not the
/// alerts of this run.
const NotificationChannel _fixtureChannel = NotificationChannel(
  id: 'fixture-reminders',
  name: 'Fixture',
  description: 'Fixture',
  importance: NotificationImportance.defaultImportance,
);

/// A cell reminder pending months ahead: a key of the rows of
/// cell_notifications (TEST FIXTURE, INVENTED: its key, words and day).
ScheduledNotification _cellReminder() => ScheduledNotification(
  content: NotificationContent(
    key: NotificationKey(7),
    title: 'Fixture reminder',
    body: 'Fixture',
    opens: 'unit/7',
    channel: _fixtureChannel,
  ),
  day: CalendarDate(2031, 3, 1),
  time: ClockTime(9, 0),
);

/// A timer alert of ANOTHER run (TEST FIXTURE, INVENTED: the run 3), pending
/// under the key of [slot].
NotificationContent _otherRunAlert(int slot) => NotificationContent(
  key: StartedTimerAlerts.keyOf(slot)!,
  title: 'Fixture title',
  body: 'Fixture body',
  opens: '${StartedTimerAlerts.opensPrefix}3',
  channel: _fixtureChannel,
);

void main() {
  final shipped = Shipped.read();

  testWidgets('FIELD-44 $_field44 A timer running with its alert pending: '
      'the application comes back to the front 30 s, 3 s and 0.5 s before '
      'the end and the run is read again (the join): NO cancel and NO new '
      'schedule reach the phone, the pending alert and the summary of its '
      'group are untouched; at the end it alerts once', (tester) async {
    final timer = timerOf(shipped, r37);
    // INVENTED: started a second before the screen opens.
    final start = t0.subtract(const Duration(seconds: 1));
    final record = startTimer(timer, TimerRecord.none, start)!;
    final runs = fakeRunsWith(timedRunView(shipped, records: {r37: record}));
    final clock = FixtureClock(t0);
    final phone = FakeNotifications(
      now: clock.now,
      permitted: true,
      exactPermitted: true,
    );
    final recorded = RecordingNotifications(phone);
    final alerts = StartedTimerAlerts(
      notifications: recorded,
      touches: const Stream.empty(),
      runInProgress: () async => fixtureRunId,
      log: RecordingLog(),
      now: clock.now,
    );
    final asked = _Answers(alerts);
    await pumpJoinedScreen(
      tester,
      () async => runs,
      clock: clock,
      alerts: asked,
    );
    final endsAt = start.add(timer.length);
    final expected = expectedAlert(shipped, r37, endsAt);
    expect(asked.answers, [(expected, TimerAlertScheduled.exact)]);
    final key = StartedTimerAlerts.keyOf(shipped.numberOf(r37))!;
    // The join of the opening set it: this process had nothing pending.
    expect(_phoneWrites(recorded.calls), [
      'cancel ${key.value}',
      'scheduleExact ${key.value}',
    ]);
    final pending = phone.scheduledExact.single;
    expect(pending.content.key, key);
    expect(pending.moment, exactMomentOf(endsAt));
    final summary = phone.summariesPending.single;
    final postings = phone.postings.length;
    recorded.calls.clear();
    for (final before in const [
      Duration(seconds: 30),
      Duration(seconds: 3),
      Duration(milliseconds: 500),
    ]) {
      await goAway(tester);
      clock.at = endsAt.subtract(before);
      await comeBack(tester);
      await frameFor(tester, frames: 3);
      expect(asked.answers.last, (
        expected,
        TimerAlertScheduled.exact,
      ), reason: 'the join asked again $before before the end');
    }
    expect(asked.answers, hasLength(4));
    expect(_phoneWrites(recorded.calls), isEmpty);
    expect(phone.scheduledExact.single, pending);
    expect(phone.summariesPending.single, summary);
    expect(phone.postings, hasLength(postings));
    expect(phone.summaryCancels, isEmpty);
    expect(alerts.reach.value, TimerAlertReach.alertsWhenLocked);

    // The end: the alarm rings, once; the screen in front shows nothing more.
    clock.at = endsAt.add(const Duration(seconds: 1));
    phone.fire();
    await frameFor(tester);
    expect([for (final c in phone.shown) c.key], [key]);
    expect(phone.summariesShown, hasLength(1));
    expect(_phoneWrites(recorded.calls), isEmpty);
    // Stopped in the zone of the widgets where its calls ran, not awaited
    // (as test/startup/timer_alerts_wiring_test.dart does).
    unawaited(alerts.stop());
    await tester.pump();
  });

  testWidgets('a timer started again ("Run again" on the database, read at '
      'the return to the front): the old moment is replaced', (tester) async {
    final timer = timerOf(shipped, r37);
    final start = t0.subtract(const Duration(seconds: 1));
    final runs = fakeRunsWith(
      timedRunView(
        shipped,
        records: {r37: startTimer(timer, TimerRecord.none, start)!},
      ),
    );
    final clock = FixtureClock(t0);
    final phone = FakeNotifications(
      now: clock.now,
      permitted: true,
      exactPermitted: true,
    );
    final recorded = RecordingNotifications(phone);
    final alerts = StartedTimerAlerts(
      notifications: recorded,
      touches: const Stream.empty(),
      runInProgress: () async => fixtureRunId,
      log: RecordingLog(),
      now: clock.now,
    );
    await pumpJoinedScreen(
      tester,
      () async => runs,
      clock: clock,
      alerts: alerts,
    );
    final key = StartedTimerAlerts.keyOf(shipped.numberOf(r37))!;
    // INVENTED: started again 20 s later, away from the screen.
    final restart = start.add(const Duration(seconds: 20));
    await goAway(tester);
    runs.runs[fixtureRunId] = RunOpened(
      timedRunView(
        shipped,
        records: {r37: startTimer(timer, TimerRecord.none, restart)!},
      ),
    );
    clock.at = restart.add(const Duration(seconds: 1));
    recorded.calls.clear();
    await comeBack(tester);
    await frameFor(tester, frames: 3);
    expect(_phoneWrites(recorded.calls), [
      'cancel ${key.value}',
      'scheduleExact ${key.value}',
    ]);
    expect(
      phone.scheduledExact.single.moment,
      exactMomentOf(restart.add(timer.length)),
    );
    // Stopped in the zone of the widgets where its calls ran, not awaited
    // (as test/startup/timer_alerts_wiring_test.dart does).
    unawaited(alerts.stop());
    await tester.pump();
  });
  // ROUND K18 (the review of K17, "Should be corrected" 3): a Stop saved,
  // the process killed before its cancel reached the phone. The alarm of
  // the stopped timer stayed pending (after a swipe from the recents the
  // phone keeps it; after a force-stop the start of the new process sets it
  // again when it is more than ten seconds ahead: decision D111 (a)). The
  // join of the new process cancels it: it is an alert that no timer of the
  // run asks for.
  for (final forceStopped in [false, true]) {
    final how = forceStopped
        ? 'a force-stop (the start of the new process SET IT AGAIN, more '
              'than ten seconds ahead)'
        : 'a swipe from the recents (the phone kept the alarm)';
    testWidgets('FIELD-44 $_field44 A Stop saved, the process killed by $how '
        'before its cancel: the join of the new process cancels that alert '
        '(no alarm is left for it, nothing rings at its old end); the running '
        'timer keeps its alarm UNTOUCHED (the same alarm, no write for its '
        'key) and rings ONCE at its moment; a cell reminder pending months '
        'ahead and a timer alert of another run are untouched', (tester) async {
      final r37timer = timerOf(shipped, r37);
      final r46timer = timerOf(shipped, r46);
      // INVENTED: both started a second before the screen opens; R37
      // stopped half a second later (saved), its cancel lost.
      final start = t0.subtract(const Duration(seconds: 1));
      final clock = FixtureClock(start);
      final phone = FakeNotifications(
        now: clock.now,
        permitted: true,
        exactPermitted: true,
      );
      final before = _wiringOver(phone, clock);
      final staleEnd = start.add(r37timer.length);
      final runningEnd = start.add(r46timer.length);
      // The process before, out of the fake time of the widgets (its calls
      // wait on a timer of the lookup of the run).
      await tester.runAsync(() async {
        expect(
          await before.scheduleEnd(expectedAlert(shipped, r37, staleEnd)),
          TimerAlertScheduled.exact,
        );
        expect(
          await before.scheduleEnd(expectedAlert(shipped, r46, runningEnd)),
          TimerAlertScheduled.exact,
        );
        await phone.schedule(_cellReminder());
        await phone.scheduleExact(
          _otherRunAlert(90),
          start.add(const Duration(minutes: 20)),
        );
        await before.stop();
      });
      final staleKey = StartedTimerAlerts.keyOf(shipped.numberOf(r37))!;
      final runningKey = StartedTimerAlerts.keyOf(shipped.numberOf(r46))!;
      final otherKey = StartedTimerAlerts.keyOf(90)!;
      final started = startTimer(r37timer, TimerRecord.none, start)!;
      final stopped = stopTimer(
        r37timer,
        started,
        start.add(const Duration(milliseconds: 500)),
      )!;
      expect(stopped.held! < r37timer.length, isTrue);
      final runs = fakeRunsWith(
        timedRunView(
          shipped,
          records: {
            r37: stopped,
            r46: startTimer(r46timer, TimerRecord.none, start)!,
          },
        ),
      );
      clock.at = t0;
      // Both ends are further ahead than the margin of the start, so that
      // after a force-stop the start sets both again (decision D111 (a)).
      expect(staleEnd.isAfter(t0.add(setAgainAtStartMargin)), isTrue);
      expect(runningEnd.isAfter(t0.add(setAgainAtStartMargin)), isTrue);
      final next = forceStopped ? phone.forceStopped() : phone.restarted();
      final recorded = RecordingNotifications(next);
      final alerts = _wiringOver(recorded, clock);
      // The start of the notifications of the new process (the wiring
      // starts them again at its first call: a second start does nothing).
      await tester.runAsync(next.start);
      expect({
        for (final p in next.setAgainAtStartPostings) p.key,
      }, containsAll([staleKey, runningKey]));
      final running = next.scheduledExact.firstWhere(
        (n) => n.content.key == runningKey,
      );
      final runningPostings = [
        for (final p in next.postings)
          if (p.key == runningKey) p,
      ];
      recorded.calls.clear();
      await pumpJoinedScreen(
        tester,
        () async => runs,
        clock: clock,
        alerts: alerts,
      );
      await frameFor(tester, frames: 3);
      expect(_phoneWrites(recorded.calls), ['cancel ${staleKey.value}']);
      expect(
        [for (final n in next.scheduledExact) n.content.key],
        [runningKey, otherKey],
      );
      expect(
        next.scheduledExact.firstWhere((n) => n.content.key == runningKey),
        running,
      );
      expect([
        for (final p in next.postings)
          if (p.key == runningKey) p,
      ], runningPostings);
      expect(
        [for (final n in next.scheduled) n.content],
        [_cellReminder().content],
      );
      expect(next.alarmsLost, isNot(contains(staleKey)));
      // The old end of the stopped timer: nothing rings for it.
      clock.at = staleEnd.add(const Duration(seconds: 1));
      next.fire();
      expect([
        for (final c in next.shown)
          if (c.key == staleKey) c,
      ], isEmpty);
      // The running timer rings once, at its moment.
      clock.at = exactMomentOf(runningEnd)
          .subtract(const Duration(milliseconds: 1));
      next.fire();
      expect([for (final c in next.shown) c.key], isNot(contains(runningKey)));
      clock.at = exactMomentOf(runningEnd);
      next.fire();
      next.fire();
      expect(
        [
          for (final c in next.shown)
            if (c.key == runningKey) c.key,
        ],
        [runningKey],
      );
      unawaited(alerts.stop());
      await tester.pump();
    });
  }

  // The review of K18, S2: every join test above has R46 running, so a join
  // that asked `cancelStale` only while a timer runs was caught by none.
  testWidgets('FIELD-44 $_field44 A Stop saved, the process killed before '
      'its cancel, and NO timer of the run running any more: the join of the '
      'new process still cancels that alert (the review of K18, S2), and '
      'nothing rings at its old end', (tester) async {
    final r37timer = timerOf(shipped, r37);
    // INVENTED: started a second before the screen opens, stopped half a
    // second later (saved), its cancel lost.
    final start = t0.subtract(const Duration(seconds: 1));
    final clock = FixtureClock(start);
    final phone = FakeNotifications(
      now: clock.now,
      permitted: true,
      exactPermitted: true,
    );
    final before = _wiringOver(phone, clock);
    final staleEnd = start.add(r37timer.length);
    await tester.runAsync(() async {
      expect(
        await before.scheduleEnd(expectedAlert(shipped, r37, staleEnd)),
        TimerAlertScheduled.exact,
      );
      await before.stop();
    });
    final staleKey = StartedTimerAlerts.keyOf(shipped.numberOf(r37))!;
    final started = startTimer(r37timer, TimerRecord.none, start)!;
    final stopped = stopTimer(
      r37timer,
      started,
      start.add(const Duration(milliseconds: 500)),
    )!;
    final runs = fakeRunsWith(timedRunView(shipped, records: {r37: stopped}));
    clock.at = t0;
    final next = phone.restarted();
    final recorded = RecordingNotifications(next);
    final alerts = _wiringOver(recorded, clock);
    await pumpJoinedScreen(
      tester,
      () async => runs,
      clock: clock,
      alerts: alerts,
    );
    await frameFor(tester, frames: 3);
    expect(_phoneWrites(recorded.calls), ['cancel ${staleKey.value}']);
    expect(next.scheduledExact, isEmpty);
    clock.at = staleEnd.add(const Duration(seconds: 1));
    next.fire();
    expect(next.shown, isEmpty);
    unawaited(alerts.stop());
    await tester.pump();
  });

  testWidgets('FIELD-44 $_field44 A timer that ENDED (not stopped): its '
      'notification already in the shade stays there, its sound not cut; and '
      'after a force-stop, opened after its end, an alert of an ended timer '
      'still pending (late) is NOT cancelled by the join (the device saw it '
      'come 10.1 s after the end: docs/step-7/trip-release-package-15.md, '
      '"Results to read first", 4)', (tester) async {
    final r35timer = timerOf(shipped, r35);
    final r37timer = timerOf(shipped, r37);
    // INVENTED: R35 started so that it ended 30 s before the screen opens
    // (rang, in the shade); R37 so that it ended 5 s before (its alarm
    // lost by the force-stop, its entry still listed).
    final r35start = t0.subtract(r35timer.length + const Duration(seconds: 30));
    final r37start = t0.subtract(r37timer.length + const Duration(seconds: 5));
    final clock = FixtureClock(r35start);
    final phone = FakeNotifications(
      now: clock.now,
      permitted: true,
      exactPermitted: true,
    );
    final before = _wiringOver(phone, clock);
    final r35end = r35start.add(r35timer.length);
    final r37end = r37start.add(r37timer.length);
    final r35key = StartedTimerAlerts.keyOf(shipped.numberOf(r35))!;
    final r37key = StartedTimerAlerts.keyOf(shipped.numberOf(r37))!;
    // The process before, out of the fake time of the widgets (its calls
    // wait on a timer of the lookup of the run).
    await tester.runAsync(() async {
      await before.scheduleEnd(expectedAlert(shipped, r35, r35end));
      await before.scheduleEnd(expectedAlert(shipped, r37, r37end));
      await before.stop();
    });
    clock.at = exactMomentOf(r35end);
    phone.fireOne(r35key);
    expect([for (final c in phone.shown) c.key], [r35key]);
    clock.at = t0;
    final next = phone.forceStopped();
    final recorded = RecordingNotifications(next);
    final alerts = _wiringOver(recorded, clock);
    final runs = fakeRunsWith(
      timedRunView(
        shipped,
        records: {
          r35: startTimer(r35timer, TimerRecord.none, r35start)!,
          r37: startTimer(r37timer, TimerRecord.none, r37start)!,
        },
      ),
    );
    await pumpJoinedScreen(
      tester,
      () async => runs,
      clock: clock,
      alerts: alerts,
    );
    await frameFor(tester, frames: 3);
    expect(_phoneWrites(recorded.calls), isEmpty);
    expect([for (final c in next.shown) c.key], [r35key]);
    expect([for (final n in next.scheduledExact) n.content.key], [r37key]);
    unawaited(alerts.stop());
    await tester.pump();
  });
}
