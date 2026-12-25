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

// A NEW PROCESS (after a swipe from the recents or a force-stop) with a kept
// choice of the end of a timer, while the one read of that choice has not
// answered yet (the review of round 1b of the answers of 2026-12-23, M1;
// decision D117 (b); lib/startup/timer_alerts_wiring.dart,
// StartedTimerAlerts.scheduleEnd): the start sets the alert again on the
// channel it was kept on and the alerts adopt it (decision D108 (c), round
// K17); a join that comes before the read answers must leave it alone,
// nothing cancelled nor set again, however far ahead; an alert whose moment
// or words differ is set as before. Through the real wiring and the real
// SettingsRepository, over the fake phone (FakeNotifications, every call
// recorded) and over PluginNotifications whose method channels are
// answered by a simulated Android side.
//
// FIELD-44, REQUIREMENTS.md, line 92: "The phone also alerts when the
// application is in the background or the phone is locked." The alert at
// the end of a timer is what a diver relies on: a new process must never
// cancel it nor move it to a channel other than the one in force.
//
// FIELD-43, REQUIREMENTS.md, line 92: "End of a timer: the application shows
// it, vibrates and plays a sound. In the settings the diver can turn off
// either the sound or the vibration; both cannot be off at the same time
// (both can be on)." Arnaud's answer to R17 (docs/step-7/questions-for-arnaud.md,
// line 37): "either the sound or the vibrations, both cannot be OFF at the
// same time (but they can be ON at the same time)."
//
// The fake knows no minimum delay of Android, so "rings once at its moment"
// here proves what reaches the phone, not that Android is on time.
//
// TEST FIXTURES, INVENTED: the instants, the titles and the bodies of the
// alerts, the run, the held read of the store, and the simulated Android
// side (modelled, as the one of test/startup/
// timer_end_choice_first_read_test.dart, on FlutterLocalNotificationsPlugin
// .java 23.0.4: a schedule under an identifier replaces the entry stored
// under it, lines 898 to 910; a cancel removes the entry and the
// notification in the shade, lines 2013 to 2025; the receiver shows a
// notification, then takes its entry out of the list, lines 258 to 274).
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/timer_end_choice.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notification_groups.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';

import '../reminders/support.dart' show RecordingNotifications;
import '../support/app_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// FIELD-44 and FIELD-43, their sentences.
const String _field44 =
    'FIELD-44, REQUIREMENTS.md, line 92: "The phone also alerts when the '
    'application is in the background or the phone is locked."';
const String _field43 =
    'FIELD-43, REQUIREMENTS.md, line 92: "In the settings the diver can turn '
    'off either the sound or the vibration; both cannot be off at the same '
    'time (both can be on)"';

/// TEST FIXTURE: the moment of the clock at the start of each test.
DateTime _start() => DateTime.utc(2030, 5, 10, 8, 0, 0, 250);

/// TEST FIXTURES: how far ahead the alert is set in the process before; how
/// far ahead it is when the new process starts (far, and twelve seconds:
/// just outside the margin of decision D111 (a), so that the start sets it
/// again); how long after the join the read answers in the near case.
const Duration _setAhead = Duration(minutes: 5);
const Duration _farAtRestart = Duration(minutes: 3);
const Duration _nearAtRestart = Duration(seconds: 12);
const Duration _readLater = Duration(seconds: 3);

class _Clock {
  _Clock(this.now);
  DateTime now;
  DateTime call() => now;
}

/// TEST FIXTURE: a store of settings whose read of the choice of the end of
/// a timer is held until [gate] completes.
class _GatedStore extends InMemorySettingsStore {
  _GatedStore([super.initial]);

  Completer<void>? gate;

  @override
  Future<String?> readString(SettingKey key) async {
    final g = gate;
    if (key == SettingKey.timerEnd && g != null) await g.future;
    return super.readString(key);
  }
}

Map<SettingKey, Object> _keptAs(TimerEndChoice kept) => {
  if (kept.storageName case final String word) SettingKey.timerEnd: word,
};

TimerAlert _alert(DateTime endsAt, {String body = 'Fixture body 1'}) =>
    TimerAlert(slot: 1, endsAt: endsAt, title: _en.timerEndTitle, body: body);

int get _key => StartedTimerAlerts.keyOf(1)!.value;

/// The real timer alerts of one process, over the real settings repository
/// and the fake phone [phone], every call recorded.
class _Process {
  _Process(this.phone, this.clock, TimerEndChoice kept, {bool gated = false}) {
    store = _GatedStore(_keptAs(kept));
    if (gated) store.gate = Completer<void>();
    recorder = RecordingNotifications(phone);
    alerts = StartedTimerAlerts(
      notifications: recorder,
      touches: const Stream.empty(),
      runInProgress: () async => 17,
      log: RecordingLog(),
      language: () => const Locale('en'),
      now: clock.call,
      timerEndChoice: SettingsRepository(
        store: store,
        log: RecordingLog(),
      ).timerEndChoice,
    );
    addTearDown(alerts.stop);
  }

  final FakeNotifications phone;
  final _Clock clock;
  late final _GatedStore store;
  late final RecordingNotifications recorder;
  late final StartedTimerAlerts alerts;

  /// The calls that change what the phone holds: cancel, schedule, show.
  List<String> get changes => [
    for (final c in recorder.calls)
      if (c.startsWith('cancel') ||
          c.startsWith('scheduleExact') ||
          c.startsWith('show'))
        c,
  ];

  /// Lets the read of the store answer, then the work it queued run.
  Future<void> openTheGate() async {
    store.gate!.complete();
    await pumpEventQueue();
    await alerts.refresh();
  }
}

/// The process before: the choice [kept] read and in force, then the alert
/// set [_setAhead] ahead on its channel. Returns the process and the alert.
Future<(_Process, TimerAlert)> _processBefore(TimerEndChoice kept) async {
  final clock = _Clock(_start());
  final before = _Process(
    FakeNotifications(now: clock.call, permitted: true, exactPermitted: true),
    clock,
    kept,
  );
  await before.alerts.refresh();
  await pumpEventQueue();
  expect(before.alerts.timerEndInForce, kept);
  final alert = _alert(clock.now.add(_setAhead));
  expect(await before.alerts.scheduleEnd(alert), TimerAlertScheduled.exact);
  expect(
    before.phone.scheduledExact.single.content.channel.id,
    StartedTimerAlerts.channelIdOf(kept),
  );
  await before.alerts.stop();
  return (before, alert);
}

/// The same alert asked again by the join of the new process (a new
/// object, as the join builds it).
TimerAlert _again(TimerAlert alert) => TimerAlert(
  slot: alert.slot,
  endsAt: alert.endsAt,
  title: alert.title,
  body: alert.body,
);

/// Lets the alert ring at its moment, and says that it rang once on
/// [channelId], never before.
void _ringsOnceOn(_Process p, DateTime endsAt, String channelId) {
  p.clock.now = exactMomentOf(endsAt).subtract(const Duration(milliseconds: 1));
  p.phone.fire();
  expect(p.phone.shown, isEmpty, reason: 'never before its moment');
  p.clock.now = exactMomentOf(endsAt);
  p.phone.fire();
  expect([for (final c in p.phone.shown) c.key.value], [_key]);
  expect(p.phone.shown.single.channel.id, channelId);
  p.phone.fire();
  expect(p.phone.shown, hasLength(1), reason: 'once');
  expect(p.phone.scheduledExact, isEmpty);
}

void main() {
  for (final kept in [TimerEndChoice.vibrationOnly, TimerEndChoice.soundOnly]) {
    final keptId = StartedTimerAlerts.channelIdOf(kept);
    for (final forceStopped in [false, true]) {
      final how = forceStopped ? 'a force-stop' : 'a swipe from the recents';
      group('$_field44 $_field43 A new process after $how, "${kept.name}" '
          'kept, the read of the store held back', () {
        Future<(_Process, TimerAlert)> newProcess(
          Duration aheadAtRestart,
        ) async {
          final (before, alert) = await _processBefore(kept);
          before.clock.now = alert.endsAt.subtract(aheadAtRestart);
          final phone = forceStopped
              ? before.phone.forceStopped()
              : before.phone.restarted();
          final next = _Process(phone, before.clock, kept, gated: true);
          // The start-up's first refresh, then the join, both before the
          // read answers.
          final refreshed = next.alerts.refresh();
          final joined = next.alerts.scheduleEnd(_again(alert));
          await refreshed;
          expect(await joined, TimerAlertScheduled.exact);
          expect(next.alerts.timerEndInForce, isNull, reason: 'not known');
          return (next, alert);
        }

        test('an alert far ahead: the start sets it again on "$keptId"; NO '
            'cancel and NO schedule reach the phone at the join; the read '
            'answers: nothing more; it rings once, on "$keptId"', () async {
          final (next, alert) = await newProcess(_farAtRestart);
          expect(next.recorder.calls.take(2), ['start', 'setAgainAtStart']);
          expect(next.phone.setAgainAtStartPostings, isNotEmpty);
          expect(next.changes, isEmpty);
          expect(next.phone.alarmsLost, isEmpty);
          expect(next.phone.scheduledExact.single.content.channel.id, keptId);
          await next.openTheGate();
          expect(next.alerts.timerEndInForce, kept);
          expect(next.changes, isEmpty);
          expect(next.phone.summaryCancels, isEmpty);
          _ringsOnceOn(next, alert.endsAt, keptId);
        });

        test('an alert 12 s ahead, the read answering 3 s later (inside the '
            'margin): it stays on "$keptId", nothing cancelled nor set, and '
            'it rings once, on "$keptId"', () async {
          final (next, alert) = await newProcess(_nearAtRestart);
          expect(next.changes, isEmpty);
          expect(next.phone.scheduledExact.single.content.channel.id, keptId);
          next.clock.now = next.clock.now.add(_readLater);
          await next.openTheGate();
          // A second join, after the answer: nothing either.
          expect(
            await next.alerts.scheduleEnd(_again(alert)),
            TimerAlertScheduled.exact,
          );
          expect(next.changes, isEmpty);
          expect(next.phone.scheduledExact.single.content.channel.id, keptId);
          _ringsOnceOn(next, alert.endsAt, keptId);
        });

        test('a timer started again (another MOMENT) while the choice is not '
            'known: cancelled and set at its new end as before (K15 to K18), '
            'never left on its old end; the read then moves it to '
            '"$keptId" with no cancel', () async {
          final (before, alert) = await _processBefore(kept);
          before.clock.now = alert.endsAt.subtract(_farAtRestart);
          final phone = forceStopped
              ? before.phone.forceStopped()
              : before.phone.restarted();
          final next = _Process(phone, before.clock, kept, gated: true);
          final runAgain = _alert(next.clock.now.add(_setAhead));
          final refreshed = next.alerts.refresh();
          final joined = next.alerts.scheduleEnd(runAgain);
          await refreshed;
          expect(await joined, TimerAlertScheduled.exact);
          expect(next.changes, ['cancel $_key', 'scheduleExact $_key']);
          expect(
            next.phone.scheduledExact.single.moment,
            exactMomentOf(runAgain.endsAt),
          );
          expect(
            next.phone.scheduledExact.single.content.channel.id,
            'timer-end',
          );
          await next.openTheGate();
          expect(next.changes, [
            'cancel $_key',
            'scheduleExact $_key',
            'scheduleExact $_key',
          ]);
          // The old end never rings.
          next.clock.now = exactMomentOf(alert.endsAt);
          next.phone.fire();
          expect(next.phone.shown, isEmpty);
          _ringsOnceOn(next, runAgain.endsAt, keptId);
        });

        test('other WORDS (another body) while the choice is not known: '
            'cancelled and set as before', () async {
          final (before, alert) = await _processBefore(kept);
          before.clock.now = alert.endsAt.subtract(_farAtRestart);
          final phone = forceStopped
              ? before.phone.forceStopped()
              : before.phone.restarted();
          final next = _Process(phone, before.clock, kept, gated: true);
          final reworded = _alert(alert.endsAt, body: 'Fixture body 1, again');
          final refreshed = next.alerts.refresh();
          final joined = next.alerts.scheduleEnd(reworded);
          await refreshed;
          expect(await joined, TimerAlertScheduled.exact);
          expect(next.changes, ['cancel $_key', 'scheduleExact $_key']);
          expect(next.phone.scheduledExact.single.content.body, reworded.body);
          await next.openTheGate();
          _ringsOnceOn(next, alert.endsAt, keptId);
        });
      });
    }
  }

  group('$_field44 The default kept ("soundAndVibration"), a new process, the '
      'read held back: exactly the calls of round K17b', () {
    for (final forceStopped in [false, true]) {
      final how = forceStopped ? 'a force-stop' : 'a swipe from the recents';
      test('after $how: the start sets it again, the join only reads, the '
          'answer sends nothing', () async {
        const kept = TimerEndChoice.soundAndVibration;
        final (before, alert) = await _processBefore(kept);
        before.clock.now = alert.endsAt.subtract(_farAtRestart);
        final phone = forceStopped
            ? before.phone.forceStopped()
            : before.phone.restarted();
        final next = _Process(phone, before.clock, kept, gated: true);
        final refreshed = next.alerts.refresh();
        final joined = next.alerts.scheduleEnd(_again(alert));
        await refreshed;
        expect(await joined, TimerAlertScheduled.exact);
        await next.openTheGate();
        // The calls of K17b (timer_alerts_wiring_test.dart, "the join of a
        // new process ... adds NO cancel and NO schedule"): the start and
        // its list, the reach, then the join's reading of the phone, then
        // the refresh after the answer.
        expect(next.recorder.calls, [
          'start',
          'setAgainAtStart',
          'isPermitted',
          'canScheduleExact',
          'start',
          'isPermitted',
          'canScheduleExact',
          'pending',
          'start',
          'isPermitted',
          'canScheduleExact',
        ]);
        _ringsOnceOn(next, alert.endsAt, 'timer-end');
      });
    }
  });

  test('$_field43 What the alerts tell the settings screen (the review of '
      'round 1b, S1): no choice given here until the screen gives one, even '
      'when the read answered another; then that one', () async {
    final clock = _Clock(_start());
    final p = _Process(
      FakeNotifications(now: clock.call, permitted: true, exactPermitted: true),
      clock,
      TimerEndChoice.vibrationOnly,
    );
    expect(p.alerts.timerEndGivenHere, isNull);
    await p.alerts.refresh();
    await pumpEventQueue();
    expect(p.alerts.timerEndInForce, TimerEndChoice.vibrationOnly);
    expect(p.alerts.timerEndGivenHere, isNull);
    await p.alerts.followTimerEndChoice(TimerEndChoice.soundOnly);
    expect(p.alerts.timerEndGivenHere, TimerEndChoice.soundOnly);
    expect(p.alerts.timerEndInForce, TimerEndChoice.soundOnly);
  });

  group(
    '$_field44 $_field43 A new process on PluginNotifications over a '
    'simulated Android side, the read held back',
    _onTheAndroidSide,
  );
}

const _plugin = MethodChannel('dexterous.com/flutter/local_notifications');
const _timezone = MethodChannel('flutter_timezone');

/// TEST FIXTURE: the Android side of the plugin, as much of it as the timer
/// alerts reach. Its stored entries outlive a process: the same object
/// answers the process before and the new one.
final class _Side {
  _Side() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_plugin, _handle);
    messenger.setMockMethodCallHandler(
      _timezone,
      (_) async => {
        'identifier': 'Europe/Paris',
        'localizedName': null,
        'locale': null,
      },
    );
  }

  final List<MethodCall> calls = [];
  final Map<int, Map<Object?, Object?>> stored = {};
  final Map<int, Map<Object?, Object?>> inShade = {};

  static int _id(Object? arguments) =>
      arguments is Map ? arguments['id'] as int : arguments as int;

  static String? channelOf(Map<Object?, Object?> n) =>
      (n['platformSpecifics'] as Map<Object?, Object?>?)?['channelId']
          as String?;

  /// The calls that change what the phone holds, as "method id channel".
  List<String> get changes => [
    for (final c in calls)
      if (const {'zonedSchedule', 'cancel', 'show'}.contains(c.method))
        c.arguments is Map
            ? '${c.method} ${_id(c.arguments)} '
                  '${channelOf(c.arguments as Map<Object?, Object?>)}'
            : '${c.method} ${_id(c.arguments)}',
  ];

  /// The alarm of the entry [id] rings: the receiver shows it, then takes
  /// it out of the list.
  void ring(int id) {
    final n = stored.remove(id);
    if (n != null) inShade[id] = n;
  }

  Future<Object?> _handle(MethodCall call) async {
    calls.add(call);
    final args = call.arguments;
    switch (call.method) {
      case 'initialize':
        return true;
      case 'getNotificationAppLaunchDetails':
        return {'notificationLaunchedApp': false};
      case 'areNotificationsEnabled':
      case 'canScheduleExactNotifications':
        return true;
      case 'zonedSchedule':
        stored[_id(args)] = args as Map<Object?, Object?>;
        return null;
      case 'show':
        inShade[_id(args)] = args as Map<Object?, Object?>;
        return null;
      case 'cancel':
        stored.remove(_id(args));
        inShade.remove(_id(args));
        return null;
      case 'pendingNotificationRequests':
        return [
          for (final s in stored.values)
            {
              'id': s['id'],
              'title': s['title'],
              'body': s['body'],
              'payload': s['payload'],
            },
        ];
      case 'getActiveNotifications':
        return [
          for (final MapEntry(key: id, value: n) in inShade.entries)
            {
              'id': id,
              'channelId': channelOf(n),
              'groupKey':
                  (n['platformSpecifics']
                      as Map<Object?, Object?>?)?['groupKey'],
              'title': n['title'],
              'body': n['body'],
            },
        ];
    }
    throw MissingPluginException(call.method);
  }
}

void _onTheAndroidSide() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_plugin, null);
    messenger.setMockMethodCallHandler(_timezone, null);
  });

  /// The clock of the test: an hour ahead of this machine, on a whole
  /// second, so that the Dart side of the plugin, which refuses a moment
  /// that the clock of this machine finds passed
  /// (validateDateIsInTheFuture), never refuses a moment of the test.
  _Clock clockAhead() {
    final ahead = DateTime.now().toUtc().add(const Duration(hours: 1));
    return _Clock(
      DateTime.fromMillisecondsSinceEpoch(
        ahead.millisecondsSinceEpoch -
            ahead.millisecondsSinceEpoch % Duration.millisecondsPerSecond,
        isUtc: true,
      ).add(const Duration(milliseconds: 250)),
    );
  }

  /// The timer alerts of one process over the plugin, with [kept] in the
  /// store, its read held back when [gated].
  ({StartedTimerAlerts alerts, _GatedStore store}) process(
    _Clock clock,
    TimerEndChoice kept, {
    required bool gated,
  }) {
    final log = RecordingLog();
    final store = _GatedStore(_keptAs(kept));
    if (gated) store.gate = Completer<void>();
    final alerts = StartedTimerAlerts(
      notifications: PluginNotifications(now: clock.call),
      touches: const Stream.empty(),
      runInProgress: () async => 17,
      log: log,
      language: () => const Locale('en'),
      now: clock.call,
      timerEndChoice: SettingsRepository(store: store, log: log).timerEndChoice,
    );
    addTearDown(alerts.stop);
    return (alerts: alerts, store: store);
  }

  final summary = NotificationGroup.ofChannelId('timer-end').summaryKey.value;

  for (final kept in [TimerEndChoice.vibrationOnly, TimerEndChoice.soundOnly]) {
    final keptId = StartedTimerAlerts.channelIdOf(kept);
    for (final (what, aheadAtRestart) in [
      ('far ahead', _farAtRestart),
      ('12 s ahead, the read answering 3 s later', _nearAtRestart),
    ]) {
      test('"${kept.name}" kept, an alert $what: the start of the new '
          'process sends zonedSchedule on "$keptId"; the join sends NO '
          'cancel and NO zonedSchedule; the answer sends nothing; it rings '
          'on "$keptId"', () async {
        final side = _Side();
        final clock = clockAhead();
        final before = process(clock, kept, gated: false);
        await before.alerts.refresh();
        await pumpEventQueue(times: 500);
        expect(before.alerts.timerEndInForce, kept);
        final alert = _alert(clock.now.add(_setAhead));
        expect(
          await before.alerts.scheduleEnd(alert),
          TimerAlertScheduled.exact,
        );
        expect(_Side.channelOf(side.stored[_key]!), keptId);
        await before.alerts.stop();

        clock.now = alert.endsAt.subtract(aheadAtRestart);
        final next = process(clock, kept, gated: true);
        final changesBefore = side.changes.length;
        final refreshed = next.alerts.refresh();
        final joined = next.alerts.scheduleEnd(_again(alert));
        await refreshed;
        expect(await joined, TimerAlertScheduled.exact);
        expect(next.alerts.timerEndInForce, isNull, reason: 'not known');
        final atStart = side.changes.sublist(changesBefore);
        // The start sets the summary again, then the child, on the kept
        // channel; the join adds nothing.
        expect(atStart, [
          'zonedSchedule $summary $keptId',
          'zonedSchedule $_key $keptId',
        ]);
        if (aheadAtRestart == _nearAtRestart) {
          clock.now = clock.now.add(_readLater);
        }
        next.store.gate!.complete();
        await pumpEventQueue(times: 500);
        await next.alerts.refresh();
        expect(next.alerts.timerEndInForce, kept);
        expect(side.changes.sublist(changesBefore), atStart);
        expect(_Side.channelOf(side.stored[_key]!), keptId);
        clock.now = exactMomentOf(alert.endsAt);
        side
          ..ring(_key)
          ..ring(summary);
        expect(_Side.channelOf(side.inShade[_key]!), keptId);
        expect(side.stored, isEmpty);
      });
    }
  }
}
