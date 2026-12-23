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
}
