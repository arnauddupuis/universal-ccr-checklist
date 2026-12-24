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

// The pass of the start that cancels the timer alerts of the runs no longer
// in progress (StartedTimerAlerts.cancelAlertsOfClosedRuns,
// lib/startup/timer_alerts_wiring.dart; round K20; the review of K18, S6):
// a run closed (completed, aborted or cancelled) whose process was killed
// after the closing was written and before its cancel of every alert reached
// the phone left an alert pending, whose alarm rang later for a checklist
// that was no longer in progress.
//
// And the case of the same review, probe P5b: a key that this process asked
// for, whose cancel threw inside that request, no longer protects the old
// entry left under it from the join.
//
// Over the fake phone (FakeNotifications), as the application finds it after
// a swipe from the recents (restarted: the alarms kept) or a force-stop
// (forceStopped: the alarms gone, the entries kept; the start sets again
// those more than ten seconds ahead, decision D111 (a)).
//
// TEST FIXTURES, INVENTED: the instants, the runs (17 closed, 18 in
// progress), the slots, the titles and the bodies, the channel, the cell
// reminder and its day, the errors of the phone.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';

import '../reminders/support.dart' show RecordingNotifications;
import '../support/app_fixtures.dart' show RecordingLog;

/// FIELD-44. REQUIREMENTS.md, line 92, "End of a timer".
const String _field44 =
    'REQUIREMENTS.md, line 92: "The phone also alerts when the application '
    'is in the background or the phone is locked."';

/// TEST FIXTURE: the moment of the clock in the process before.
DateTime _start() => DateTime.utc(2030, 5, 10, 8, 0, 0, 250);

/// TEST FIXTURES: the run closed and the run in progress.
const int _closed = 17, _inProgress = 18;

/// TEST FIXTURE: a channel of the timer alerts of the tests.
const NotificationChannel _channel = NotificationChannel(
  id: 'fixture-timer-end',
  name: 'Fixture',
  description: 'Fixture',
  importance: NotificationImportance.high,
);

/// A timer alert of [slot] that opens [opens] (TEST FIXTURE).
NotificationContent _alertOf(int slot, String opens) => NotificationContent(
  key: StartedTimerAlerts.keyOf(slot)!,
  title: 'Fixture title $slot',
  body: 'Fixture body $slot',
  opens: opens,
  channel: _channel,
);

/// A cell reminder: a key of the rows (TEST FIXTURE).
ScheduledNotification _cellReminder() => ScheduledNotification(
  content: NotificationContent(
    key: NotificationKey(7),
    title: 'Fixture reminder',
    body: 'Fixture',
    opens: 'unit/7',
    channel: const NotificationChannel(
      id: 'fixture-reminders',
      name: 'Fixture',
      description: 'Fixture',
      importance: NotificationImportance.defaultImportance,
    ),
  ),
  day: CalendarDate(2031, 3, 1),
  time: ClockTime(9, 0),
);

class _Clock {
  _Clock(this.now);

  DateTime now;

  DateTime call() => now;
}

/// The calls in [calls] that change what the phone holds.
List<String> _phoneWrites(List<String> calls) => [
  for (final c in calls)
    if (c.startsWith('cancel') ||
        c.startsWith('schedule') ||
        c.startsWith('show '))
      c,
];

/// The phone of the process before: the alerts [ahead] of [clock], each
/// [opens] for its slot, and a cell reminder; [shade] rung and in the shade.
Future<FakeNotifications> _processBefore(
  _Clock clock,
  Map<int, (String, Duration)> alerts, {
  int? shade,
}) async {
  final phone = FakeNotifications(
    now: clock.call,
    permitted: true,
    exactPermitted: true,
  );
  await phone.start();
  for (final MapEntry(key: slot, value: (opens, ahead)) in alerts.entries) {
    expect(
      await phone.scheduleExact(_alertOf(slot, opens), clock.now.add(ahead)),
      ExactScheduleOutcome.scheduled,
    );
  }
  await phone.schedule(_cellReminder());
  if (shade != null) {
    final key = StartedTimerAlerts.keyOf(shade)!;
    final moment = phone.scheduledExact
        .firstWhere((n) => n.content.key == key)
        .moment;
    clock.now = moment;
    phone.fireOne(key);
    expect([for (final c in phone.shown) c.key], [key]);
  }
  return phone;
}

/// The wiring of the new process over [phone].
StartedTimerAlerts _wiring(
  Notifications phone,
  _Clock clock,
  RecordingLog log, {
  required Future<int?> Function() runInProgress,
  Future<void> Function()? dataOpened,
}) {
  final alerts = StartedTimerAlerts(
    notifications: phone,
    touches: const Stream.empty(),
    runInProgress: runInProgress,
    dataOpened: dataOpened,
    log: log,
    now: clock.call,
  );
  addTearDown(alerts.stop);
  return alerts;
}

int _key(int slot) => StartedTimerAlerts.keyOf(slot)!.value;

void main() {
  for (final forceStopped in [false, true]) {
    final how = forceStopped
        ? 'a force-stop (the start sets again what is more than ten seconds '
              'ahead)'
        : 'a swipe from the recents (the alarms kept)';
    group('after $how', () {
      test('FIELD-44 $_field44 The run $_closed closed, its process killed '
          'before its cancel: at the start its PENDING alerts are cancelled, '
          'one far ahead and one inside the margin of the start, and nothing '
          'rings at their moments; the alert of the run in progress, '
          'adopted, is untouched and rings once; an alert of the closed run '
          'already in the SHADE stays there; an alert of no known run stays '
          'while a run is in progress; a cell reminder stays', () async {
        final clock = _Clock(_start());
        final before = await _processBefore(clock, {
          1: ('timer/$_closed', const Duration(minutes: 5)),
          2: ('timer/$_closed', const Duration(seconds: 70)),
          3: ('timer/$_closed', const Duration(seconds: 1)),
          4: ('timer/$_inProgress', const Duration(minutes: 3)),
          5: ('timer/', const Duration(minutes: 4)),
        }, shade: 3);
        // A minute later: slot 2 is less than ten seconds ahead.
        clock.now = _start().add(const Duration(seconds: 62));
        final next = forceStopped ? before.forceStopped() : before.restarted();
        final recorded = RecordingNotifications(next);
        final log = RecordingLog();
        final alerts = _wiring(
          recorded,
          clock,
          log,
          runInProgress: () async => _inProgress,
        );
        final adopted = next.scheduledExact.firstWhere(
          (n) => n.content.key.value == _key(4),
        );
        await alerts.cancelAlertsOfClosedRuns();
        expect(_phoneWrites(recorded.calls), [
          'cancel ${_key(1)}',
          'cancel ${_key(2)}',
        ]);
        expect(
          [for (final n in next.scheduledExact) n.content.key.value],
          [_key(4), _key(5)],
        );
        expect(
          next.scheduledExact.firstWhere((n) => n.content.key.value == _key(4)),
          adopted,
        );
        expect([for (final c in next.shown) c.key.value], [_key(3)]);
        expect(
          [for (final n in next.scheduled) n.content],
          [_cellReminder().content],
        );
        expect(log.entries, isEmpty);
        // Nothing rings at the moments of the closed run; the run in
        // progress rings once.
        for (final at in [
          const Duration(seconds: 70),
          const Duration(minutes: 3),
          const Duration(minutes: 5),
        ]) {
          clock.now = _start().add(at);
          next.fire();
        }
        expect([
          for (final c in next.shown) c.key.value,
        ], containsAll([_key(3), _key(4)]));
        expect([
          for (final c in next.shown) c.key.value,
        ], isNot(anyOf(contains(_key(1)), contains(_key(2)))));
      });

      test('FIELD-44 $_field44 No run in progress: every PENDING timer '
          'alert is cancelled, one of no known run (`timer/`) too; one in '
          'the shade stays; a cell reminder stays', () async {
        final clock = _Clock(_start());
        final before = await _processBefore(clock, {
          1: ('timer/$_closed', const Duration(minutes: 5)),
          3: ('timer/$_closed', const Duration(seconds: 1)),
          5: ('timer/', const Duration(minutes: 4)),
        }, shade: 3);
        final next = forceStopped ? before.forceStopped() : before.restarted();
        final recorded = RecordingNotifications(next);
        final alerts = _wiring(
          recorded,
          clock,
          RecordingLog(),
          runInProgress: () async => null,
        );
        await alerts.cancelAlertsOfClosedRuns();
        expect(_phoneWrites(recorded.calls), [
          'cancel ${_key(1)}',
          'cancel ${_key(5)}',
        ]);
        expect(next.scheduledExact, isEmpty);
        expect([for (final c in next.shown) c.key.value], [_key(3)]);
        expect(next.scheduled, hasLength(1));
      });

      // Round K21 (the review of round K20, S2): in the fake phone a key
      // that has rung is no longer pending, so the cases above pass with or
      // without the guard of the shade. Here a key is BOTH: its alert rang
      // and is in the shade, then the same key was scheduled again (a "Run
      // again" of that timer), then the run closed and the process was
      // killed before its cancel. The pass leaves the key: a cancel would
      // take the notification out of the shade and cut its sound (decision
      // D108 (c): never the shade). The cost, which the review notes and
      // that rule chose: in exactly this case the alarm of a closed
      // checklist stays pending, and rings later.
      test('FIELD-44 $_field44 A key both PENDING and in the SHADE (rang, '
          'then scheduled again, then its run closed): the pass leaves it, '
          'in the shade and pending (decision D108 (c)); so, in this one '
          'case, the alarm of the closed checklist rings later', () async {
        final clock = _Clock(_start());
        final before = await _processBefore(clock, {
          1: ('timer/$_closed', const Duration(minutes: 5)),
          3: ('timer/$_closed', const Duration(seconds: 1)),
        }, shade: 3);
        // The same key scheduled again, while its first alert is in the
        // shade.
        final again = clock.now.add(const Duration(minutes: 4));
        expect(
          await before.scheduleExact(_alertOf(3, 'timer/$_closed'), again),
          ExactScheduleOutcome.scheduled,
        );
        final next = forceStopped ? before.forceStopped() : before.restarted();
        final recorded = RecordingNotifications(next);
        final alerts = _wiring(
          recorded,
          clock,
          RecordingLog(),
          runInProgress: () async => _inProgress,
        );
        expect(
          {for (final n in next.scheduledExact) n.content.key.value},
          {_key(1), _key(3)},
        );
        await alerts.cancelAlertsOfClosedRuns();
        expect(_phoneWrites(recorded.calls), ['cancel ${_key(1)}']);
        expect(
          [for (final n in next.scheduledExact) n.content.key.value],
          [_key(3)],
        );
        expect([for (final c in next.shown) c.key.value], [_key(3)]);
        clock.now = exactMomentOf(again);
        next.fire();
        expect(
          next.shown.where((c) => c.key.value == _key(3)),
          isNotEmpty,
          reason: 'the alarm left rings at its moment',
        );
        expect(next.scheduledExact, isEmpty);
      });
    });
  }

  test('a lookup of the run in progress that fails, or is slower than its '
      'limit: nothing is cancelled, logged once as a warning', () async {
    for (final lookup in <Future<int?> Function()>[
      () async => throw StateError('fixture'),
      () => Completer<int?>().future,
    ]) {
      final clock = _Clock(_start());
      final before = await _processBefore(clock, {
        1: ('timer/$_closed', const Duration(minutes: 5)),
      });
      final next = before.restarted();
      final recorded = RecordingNotifications(next);
      final log = RecordingLog();
      final alerts = StartedTimerAlerts(
        notifications: recorded,
        touches: const Stream.empty(),
        runInProgress: lookup,
        log: log,
        now: clock.call,
        runLookupLimit: const Duration(milliseconds: 20),
      );
      addTearDown(alerts.stop);
      await alerts.cancelAlertsOfClosedRuns();
      expect(_phoneWrites(recorded.calls), isEmpty);
      expect(next.scheduledExact, hasLength(1));
      expect(log.entries.single.level, LogLevel.warning);
      expect(log.entries.single.message, StartedTimerAlerts.runLookupFailed);
    }
  });

  test('a key that THIS process asked for before the pass is never '
      'cancelled by it (a timer started at once), whatever the lookup '
      'says', () async {
    final clock = _Clock(_start());
    final before = await _processBefore(clock, {});
    final next = before.restarted();
    final recorded = RecordingNotifications(next);
    int? inProgress = _inProgress;
    final alerts = _wiring(
      recorded,
      clock,
      RecordingLog(),
      runInProgress: () async => inProgress,
    );
    final alert = TimerAlert(
      slot: 6,
      endsAt: clock.now.add(const Duration(minutes: 2)),
      title: 'Fixture title 6',
      body: 'Fixture body 6',
    );
    expect(await alerts.scheduleEnd(alert), TimerAlertScheduled.exact);
    inProgress = null;
    recorded.calls.clear();
    await alerts.cancelAlertsOfClosedRuns();
    expect(_phoneWrites(recorded.calls), isEmpty);
    expect(
      [for (final n in next.scheduledExact) n.content.key.value],
      [_key(6)],
    );
  });

  test('the pass waits until the data is open, outside the queue of the '
      'calls: a read of what the phone permits asked meanwhile is not held '
      'behind it; then it cancels', () async {
    final clock = _Clock(_start());
    final before = await _processBefore(clock, {
      1: ('timer/$_closed', const Duration(minutes: 5)),
    });
    final next = before.restarted();
    final recorded = RecordingNotifications(next);
    final opened = Completer<void>();
    final alerts = _wiring(
      recorded,
      clock,
      RecordingLog(),
      runInProgress: () async => _inProgress,
      dataOpened: () => opened.future,
    );
    var passEnded = false;
    final pass = alerts.cancelAlertsOfClosedRuns().then((_) {
      passEnded = true;
    });
    await alerts.refresh();
    expect(alerts.reach.value, TimerAlertReach.alertsWhenLocked);
    expect(passEnded, isFalse);
    expect(_phoneWrites(recorded.calls), isEmpty);
    opened.complete();
    await pass;
    expect(_phoneWrites(recorded.calls), ['cancel ${_key(1)}']);
  });

  test('FIELD-44 $_field44 The review of K18, S6, probe P5b: the request of '
      'THIS process for a slot whose cancel THREW (nothing of it reached the '
      'phone) no longer protects the entry left pending under the key: the '
      'join cancels it once no timer of the run may still ring for its '
      'slot', () async {
    final clock = _Clock(_start());
    // The process before: the alert of slot 26 of the run in progress,
    // whose timer was then stopped, its cancel lost.
    final before = await _processBefore(clock, {
      26: ('timer/$_inProgress', const Duration(minutes: 5)),
    });
    final next = before.restarted();
    final recorded = RecordingNotifications(next);
    final log = RecordingLog();
    final alerts = _wiring(
      recorded,
      clock,
      log,
      runInProgress: () async => _inProgress,
    );
    // A request of this process for slot 26 (another moment), whose cancel
    // throws: nothing is set.
    recorded.beforeCall = (call) async {
      if (call == 'cancel ${_key(26)}') throw StateError('fixture');
    };
    final request = TimerAlert(
      slot: 26,
      endsAt: clock.now.add(const Duration(minutes: 2)),
      title: 'Fixture title 26',
      body: 'Fixture body 26',
    );
    expect(await alerts.scheduleEnd(request), TimerAlertScheduled.notScheduled);
    expect(log.entries.single.message, StartedTimerAlerts.scheduleFailed);
    recorded.beforeCall = null;
    recorded.calls.clear();
    // The join: no timer of the run may still ring for slot 26.
    await alerts.cancelStale(runId: _inProgress, keptSlots: const {});
    expect(_phoneWrites(recorded.calls), ['cancel ${_key(26)}']);
    expect(next.scheduledExact, isEmpty);
  });

  test('a request of this process that SET its alert keeps it protected '
      'from the join, also after a later request for the same slot whose '
      'cancel threw', () async {
    final clock = _Clock(_start());
    final before = await _processBefore(clock, {});
    final next = before.restarted();
    final recorded = RecordingNotifications(next);
    final alerts = _wiring(
      recorded,
      clock,
      RecordingLog(),
      runInProgress: () async => _inProgress,
    );
    TimerAlert request(Duration ahead) => TimerAlert(
      slot: 26,
      endsAt: _start().add(ahead),
      title: 'Fixture title 26',
      body: 'Fixture body 26',
    );
    expect(
      await alerts.scheduleEnd(request(const Duration(minutes: 2))),
      TimerAlertScheduled.exact,
    );
    recorded.beforeCall = (call) async {
      if (call == 'cancel ${_key(26)}') throw StateError('fixture');
    };
    expect(
      await alerts.scheduleEnd(request(const Duration(minutes: 3))),
      TimerAlertScheduled.notScheduled,
    );
    recorded.beforeCall = null;
    recorded.calls.clear();
    await alerts.cancelStale(runId: _inProgress, keptSlots: const {});
    expect(_phoneWrites(recorded.calls), isEmpty);
    expect(next.scheduledExact, hasLength(1));
  });
}
