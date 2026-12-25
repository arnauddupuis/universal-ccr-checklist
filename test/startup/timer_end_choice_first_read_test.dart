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

// The choice of the end of a timer is a FIELD of the timer alerts, read ONCE
// from the settings and never on the path of an alert (the review of round
// 1 of the answers of 2026-12-23, M1 and M2; decision D117 (b);
// lib/startup/timer_alerts_wiring.dart, StartedTimerAlerts): through the
// real wiring and the real SettingsRepository, over the fake phone
// (FakeNotifications, every call recorded) and over PluginNotifications
// whose method channels are answered by a simulated Android side.
//
// FIELD-44, REQUIREMENTS.md, line 92: "The phone also alerts when the
// application is in the background or the phone is locked." The alert at
// the end of a timer is what a diver relies on: a slow or failing read of
// the settings must never delay, cancel or move it.
//
// FIELD-43, REQUIREMENTS.md, line 92: "End of a timer: the application shows
// it, vibrates and plays a sound. In the settings the diver can turn off
// either the sound or the vibration; both cannot be off at the same time
// (both can be on)." Arnaud's answer to R17 (docs/step-7/questions-for-arnaud.md,
// line 37): "either the sound or the vibrations, both cannot be OFF at the
// same time (but they can be ON at the same time)."
//
// The rules of the rounds K15 to K18 hold: one alert per end, at its
// moment; an alert not further ahead than the margin of decision D111 (a)
// is not set again; an alert that has rung is never taken out of the shade
// (decisions D108 (c), D110 (b)). The fake knows no minimum delay of
// Android, so "rings once at its moment" here proves what reaches the
// phone, not that Android is on time.
//
// TEST FIXTURES, INVENTED: the instants, the titles and the bodies of the
// alerts, the run, the slowness, the hang and the failure of the store,
// its time limits, and the simulated Android side (modelled, as the one of
// test/reminders/cell_reminders_old_package_test.dart, on
// FlutterLocalNotificationsPlugin.java 23.0.4: a schedule under an
// identifier replaces the entry stored under it, lines 898 to 910; a cancel
// removes the entry and the notification in the shade, lines 2013 to 2025;
// the receiver shows a notification, then takes its entry out of the list,
// lines 258 to 274).
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:universal_ccr_checklist/core/log/app_log.dart';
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

/// TEST FIXTURES: an alert far from its end, one inside the margin of
/// decision D111 (a), and one second ahead (the review's probe P1).
const Duration _far = Duration(minutes: 5);
const Duration _near = Duration(seconds: 6);
const Duration _oneSecond = Duration(seconds: 1);

/// TEST FIXTURE: how long the read of the store takes in the probe P1.
const Duration _slowRead = Duration(milliseconds: 1500);

/// TEST FIXTURE: a short time limit of the settings, so that a store that
/// hangs is given up on within the test.
const Duration _shortLimit = Duration(milliseconds: 60);

class _Clock {
  _Clock(this.now);
  DateTime now;
  DateTime call() => now;
}

/// TEST FIXTURE: a store of settings whose read of the choice of the end of
/// a timer can be held ([gate]), hang for ever ([hangs]), and is counted.
class _SlowStore extends InMemorySettingsStore {
  _SlowStore([super.initial]);

  int choiceReads = 0;
  Completer<void>? gate;
  bool hangs = false;

  @override
  Future<String?> readString(SettingKey key) async {
    if (key == SettingKey.timerEnd) {
      choiceReads++;
      if (hangs) await Completer<void>().future;
      final g = gate;
      if (g != null) await g.future;
    }
    return super.readString(key);
  }
}

TimerAlert _alert(int slot, DateTime from, Duration ahead) => TimerAlert(
  slot: slot,
  endsAt: from.add(ahead),
  title: _en.timerEndTitle,
  body: 'Fixture body $slot',
);

int _key(int slot) => StartedTimerAlerts.keyOf(slot)!.value;

/// The real timer alerts over the real settings repository and the fake
/// phone, every call recorded.
class _Wired {
  _Wired({
    TimerEndChoice? kept,
    Duration readTimeLimit = defaultSettingsReadTimeLimit,
    bool gated = false,
  }) : clock = _Clock(_start()) {
    store = _SlowStore({
      if (kept?.storageName case final String word) SettingKey.timerEnd: word,
    });
    if (gated) store.gate = Completer<void>();
    settings = SettingsRepository(
      store: store,
      log: log,
      readTimeLimit: readTimeLimit,
    );
    phone = FakeNotifications(
      now: clock.call,
      permitted: true,
      exactPermitted: true,
    );
    recorder = RecordingNotifications(phone);
    alerts = StartedTimerAlerts(
      notifications: recorder,
      touches: const Stream.empty(),
      runInProgress: () async => 17,
      log: log,
      language: () => const Locale('en'),
      now: clock.call,
      timerEndChoice: settings.timerEndChoice,
    );
    addTearDown(alerts.stop);
  }

  final _Clock clock;
  final RecordingLog log = RecordingLog();
  late final _SlowStore store;
  late final SettingsRepository settings;
  late final FakeNotifications phone;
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

  ExactNotification pendingOf(int slot) => phone.scheduledExact.singleWhere(
    (n) => n.content.key == StartedTimerAlerts.keyOf(slot),
  );

  /// Lets the read of the store answer, then the work it queued run.
  Future<void> openTheGate() async {
    store.gate!.complete();
    await pumpEventQueue();
    await alerts.refresh();
  }
}

void main() {
  group('$_field44: the path of an alert never waits on the settings', () {
    for (final answer in [
      TimerEndChoice.soundAndVibration,
      TimerEndChoice.vibrationOnly,
    ]) {
      test('the review\'s probe P1: an end 1 s ahead, a store read of 1.5 s '
          'that answers ${answer.name}: the alert is SET at once, on '
          '"timer-end", rings ONCE at its moment, and the late answer '
          'neither cancels it nor sets it again', () async {
        final w = _Wired(kept: answer, gated: true);
        final alert = _alert(1, w.clock.now, _oneSecond);
        final asked = w.alerts.scheduleEnd(alert);
        await pumpEventQueue();
        // Set before the read has answered.
        expect(w.alerts.timerEndInForce, isNull);
        expect(w.changes, ['cancel ${_key(1)}', 'scheduleExact ${_key(1)}']);
        expect(w.pendingOf(1).content.channel.id, 'timer-end');
        expect(w.pendingOf(1).moment, exactMomentOf(alert.endsAt));
        // Its moment: it rings.
        w.clock.now = w.pendingOf(1).moment;
        w.phone.fire();
        expect(w.phone.shown.single.key, StartedTimerAlerts.keyOf(1));
        // The read answers 1.5 s after it was asked.
        w.clock.now = _start().add(_slowRead);
        final postings = w.phone.postings.length;
        final summaryCancels = List.of(w.phone.summaryCancels);
        await w.openTheGate();
        expect(await asked, TimerAlertScheduled.exact);
        expect(w.alerts.timerEndInForce, answer);
        // Nothing cancelled, nothing set again: still in the shade, once.
        expect(w.changes, ['cancel ${_key(1)}', 'scheduleExact ${_key(1)}']);
        expect(w.phone.postings, hasLength(postings));
        expect(w.phone.summaryCancels, summaryCancels);
        expect(w.phone.shown.single.key, StartedTimerAlerts.keyOf(1));
        expect(w.phone.shown.single.channel.id, 'timer-end');
        expect(w.phone.scheduledExact, isEmpty);
        w.phone.fire();
        expect(w.phone.shown, hasLength(1));
        expect(w.store.choiceReads, 1);
      });
    }

    test('the review\'s probe P2: the choice "vibration only", then a store '
        'that hangs: the alert stays on "timer-end-vibration-only" at the '
        'next join, nothing cancelled nor set again; the store is never read '
        'again', () async {
      final w = _Wired(
        kept: TimerEndChoice.vibrationOnly,
        readTimeLimit: _shortLimit,
      );
      final alert = _alert(1, w.clock.now, _far);
      await w.alerts.refresh();
      await pumpEventQueue();
      expect(w.alerts.timerEndInForce, TimerEndChoice.vibrationOnly);
      await w.alerts.scheduleEnd(alert);
      expect(w.pendingOf(1).content.channel.id, 'timer-end-vibration-only');
      w.store.hangs = true;
      final changes = List.of(w.changes);
      // The join asks again, then a new alert, then one shown at once.
      expect(await w.alerts.scheduleEnd(alert), TimerAlertScheduled.exact);
      await Future<void>.delayed(_shortLimit * 2);
      expect(w.changes, changes);
      expect(w.pendingOf(1).content.channel.id, 'timer-end-vibration-only');
      await w.alerts.scheduleEnd(_alert(2, w.clock.now, _far));
      expect(w.pendingOf(2).content.channel.id, 'timer-end-vibration-only');
      expect(await w.alerts.showNow(_alert(3, w.clock.now, _far)), isTrue);
      expect(w.phone.shown.single.channel.id, 'timer-end-vibration-only');
      expect(w.store.choiceReads, 1);
    });

    test('a store that fails at the start: the sound and the vibration of '
        'line 92, the alert set at once on "timer-end", ONE warning', () async {
      final w = _Wired(kept: TimerEndChoice.soundOnly);
      w.store.failing = true;
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      await pumpEventQueue();
      expect(w.pendingOf(1).content.channel.id, 'timer-end');
      expect(w.alerts.timerEndInForce, TimerEndChoice.soundAndVibration);
      w.store.failing = false;
      await w.alerts.scheduleEnd(_alert(2, w.clock.now, _far));
      expect(w.pendingOf(2).content.channel.id, 'timer-end');
      expect(
        w.log.entries.where((e) => e.level == LogLevel.warning),
        hasLength(1),
      );
    });

    test('a store that hangs at the start: the alert is set at once on '
        '"timer-end"; once the settings give up (their time limit), the '
        'default stays, ONE warning, the alert untouched', () async {
      final w = _Wired(
        kept: TimerEndChoice.vibrationOnly,
        readTimeLimit: _shortLimit,
      );
      w.store.hangs = true;
      expect(
        await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far)),
        TimerAlertScheduled.exact,
      );
      expect(w.pendingOf(1).content.channel.id, 'timer-end');
      final changes = List.of(w.changes);
      await Future<void>.delayed(_shortLimit * 3);
      await w.alerts.refresh();
      expect(w.alerts.timerEndInForce, TimerEndChoice.soundAndVibration);
      expect(w.changes, changes);
      expect(w.pendingOf(1).content.channel.id, 'timer-end');
      expect(
        w.log.entries.where((e) => e.level == LogLevel.warning),
        hasLength(1),
      );
    });

    test('the store is read ONCE for the whole life of the alerts, whatever '
        'they are asked', () async {
      final w = _Wired(kept: TimerEndChoice.soundOnly);
      for (var slot = 1; slot <= 3; slot++) {
        await w.alerts.scheduleEnd(_alert(slot, w.clock.now, _far));
        await w.alerts.showNow(_alert(slot + 10, w.clock.now, _far));
      }
      await w.alerts.silenceOf(TimerEndChoice.soundOnly);
      await w.alerts.cancel(1);
      await w.alerts.refresh();
      expect(w.store.choiceReads, 1);
      expect(w.pendingOf(3).content.channel.id, 'timer-end-sound-only');
    });
  });

  group('$_field43: an alert asked before the read answers', () {
    test('far ahead: set at once on "timer-end"; when the read answers '
        '"vibration only", set again under its key, at its moment, on '
        '"timer-end-vibration-only", with NO cancel; it rings once', () async {
      final w = _Wired(kept: TimerEndChoice.vibrationOnly, gated: true);
      final alert = _alert(1, w.clock.now, _far);
      expect(await w.alerts.scheduleEnd(alert), TimerAlertScheduled.exact);
      expect(w.pendingOf(1).content.channel.id, 'timer-end');
      final summaryCancels = List.of(w.phone.summaryCancels);
      await w.openTheGate();
      expect(w.changes, [
        'cancel ${_key(1)}',
        'scheduleExact ${_key(1)}',
        'scheduleExact ${_key(1)}',
      ]);
      expect(w.pendingOf(1).content.channel.id, 'timer-end-vibration-only');
      expect(w.pendingOf(1).moment, exactMomentOf(alert.endsAt));
      expect(w.phone.summaryCancels, summaryCancels);
      w.clock.now = w.pendingOf(1).moment;
      w.phone.fire();
      expect(w.phone.shown.single.channel.id, 'timer-end-vibration-only');
      w.clock.now = w.clock.now.add(_oneSecond);
      w.phone.fire();
      expect(w.phone.shown, hasLength(1));
    });

    test(
      'inside the margin of decision D111 (a): it stays on "timer-end", '
      'nothing set again, and the join leaves it so; it rings once',
      () async {
        final w = _Wired(kept: TimerEndChoice.soundOnly, gated: true);
        final alert = _alert(1, w.clock.now, _near);
        await w.alerts.scheduleEnd(alert);
        await w.openTheGate();
        expect(w.alerts.timerEndInForce, TimerEndChoice.soundOnly);
        expect(w.changes, ['cancel ${_key(1)}', 'scheduleExact ${_key(1)}']);
        expect(await w.alerts.scheduleEnd(alert), TimerAlertScheduled.exact);
        expect(w.changes, ['cancel ${_key(1)}', 'scheduleExact ${_key(1)}']);
        w.clock.now = w.pendingOf(1).moment;
        w.phone.fire();
        expect(w.phone.shown.single.channel.id, 'timer-end');
      },
    );

    test('a choice the screen gave before the read answered wins over the '
        'late answer', () async {
      final w = _Wired(kept: TimerEndChoice.vibrationOnly, gated: true);
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      await w.alerts.followTimerEndChoice(TimerEndChoice.soundOnly);
      expect(w.pendingOf(1).content.channel.id, 'timer-end-sound-only');
      final changes = List.of(w.changes);
      await w.openTheGate();
      expect(w.alerts.timerEndInForce, TimerEndChoice.soundOnly);
      expect(w.changes, changes);
      expect(w.pendingOf(1).content.channel.id, 'timer-end-sound-only');
    });

    test('the default kept: nothing more reaches the phone than before the '
        'round (no second schedule, no cancel)', () async {
      final w = _Wired(gated: true);
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      await w.openTheGate();
      expect(w.alerts.timerEndInForce, TimerEndChoice.soundAndVibration);
      expect(w.changes, ['cancel ${_key(1)}', 'scheduleExact ${_key(1)}']);
    });
  });

  group('$_field43: a change of the choice, and what has rung', () {
    test('a change while an alert is pending far ahead: the field changes at '
        'once, the alert is set again with no cancel, and the next one goes '
        'on the new channel with no read of the store', () async {
      final w = _Wired();
      await w.alerts.refresh();
      await pumpEventQueue();
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      await w.alerts.followTimerEndChoice(TimerEndChoice.vibrationOnly);
      expect(w.alerts.timerEndInForce, TimerEndChoice.vibrationOnly);
      expect(w.changes, [
        'cancel ${_key(1)}',
        'scheduleExact ${_key(1)}',
        'scheduleExact ${_key(1)}',
      ]);
      expect(w.pendingOf(1).content.channel.id, 'timer-end-vibration-only');
      await w.alerts.scheduleEnd(_alert(2, w.clock.now, _far));
      expect(w.pendingOf(2).content.channel.id, 'timer-end-vibration-only');
      expect(w.store.choiceReads, 1);
    });

    test('a change while an alert is pending inside the margin: nothing set '
        'again, it rings on its channel, once', () async {
      final w = _Wired();
      await w.alerts.refresh();
      await pumpEventQueue();
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _near));
      final changes = List.of(w.changes);
      await w.alerts.followTimerEndChoice(TimerEndChoice.vibrationOnly);
      expect(w.changes, changes);
      w.clock.now = w.pendingOf(1).moment;
      w.phone.fire();
      expect(w.phone.shown.single.channel.id, 'timer-end');
    });

    test('an alert that has rung is never taken out of the shade, by a '
        'change of the choice nor by the late answer of the read (decisions '
        'D108 (c), D110 (b))', () async {
      final w = _Wired(kept: TimerEndChoice.soundOnly, gated: true);
      final alert = _alert(1, w.clock.now, _far);
      await w.alerts.scheduleEnd(alert);
      w.clock.now = w.pendingOf(1).moment;
      w.phone.fire();
      expect(w.phone.shown.single.key, StartedTimerAlerts.keyOf(1));
      final changes = List.of(w.changes);
      final summaryCancels = List.of(w.phone.summaryCancels);
      await w.openTheGate();
      await w.alerts.followTimerEndChoice(TimerEndChoice.vibrationOnly);
      await w.alerts.followTimerEndChoice(TimerEndChoice.soundAndVibration);
      // The join after the end changes nothing either (D108 (c)).
      expect(
        await w.alerts.scheduleEnd(alert),
        TimerAlertScheduled.notScheduled,
      );
      expect(w.changes, changes);
      expect(w.phone.summaryCancels, summaryCancels);
      expect(w.phone.shown.single.key, StartedTimerAlerts.keyOf(1));
      expect(w.phone.scheduledExact, isEmpty);
    });
  });

  group(
    '$_field44: on PluginNotifications over a simulated Android side',
    _onTheAndroidSide,
  );
}

const _plugin = MethodChannel('dexterous.com/flutter/local_notifications');
const _timezone = MethodChannel('flutter_timezone');

/// TEST FIXTURE: the Android side of the plugin, as much of it as the timer
/// alerts reach.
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

  ({_Side side, _Clock clock, StartedTimerAlerts alerts, _SlowStore store})
  wire(TimerEndChoice kept) {
    final side = _Side();
    final clock = clockAhead();
    final log = RecordingLog();
    final store = _SlowStore({
      if (kept.storageName case final String word) SettingKey.timerEnd: word,
    })..gate = Completer<void>();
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
    return (side: side, clock: clock, alerts: alerts, store: store);
  }

  final summary = NotificationGroup.ofChannelId('timer-end').summaryKey.value;

  test('the probe P1 on the plugin: an end 1 s ahead, a read of 1.5 s: '
      'zonedSchedule at once on "timer-end"; it rings; the late answer '
      '"vibration only" sends NOTHING more to the plugin', () async {
    final w = wire(TimerEndChoice.vibrationOnly);
    final start = w.clock.now;
    final alert = _alert(1, start, _oneSecond);
    final asked = w.alerts.scheduleEnd(alert);
    await pumpEventQueue(times: 500);
    final child = _key(1);
    expect(w.side.stored[child], isNotNull);
    expect(_Side.channelOf(w.side.stored[child]!), 'timer-end');
    // Its moment: it rings, the summary with it.
    w.clock.now = exactMomentOf(alert.endsAt);
    w.side
      ..ring(child)
      ..ring(summary);
    final changes = List.of(w.side.changes);
    w.clock.now = start.add(_slowRead);
    w.store.gate!.complete();
    expect(await asked, TimerAlertScheduled.exact);
    await pumpEventQueue(times: 500);
    await w.alerts.refresh();
    expect(w.alerts.timerEndInForce, TimerEndChoice.vibrationOnly);
    expect(w.side.changes, changes);
    expect(w.side.inShade.keys, containsAll([child, summary]));
    expect(w.side.stored, isEmpty);
  });

  test('far ahead, the late answer "vibration only": one zonedSchedule under '
      'the same identifier on "timer-end-vibration-only", no cancel of the '
      'child nor of the summary', () async {
    final w = wire(TimerEndChoice.vibrationOnly);
    await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
    final child = _key(1);
    expect(_Side.channelOf(w.side.stored[child]!), 'timer-end');
    final before = w.side.changes.length;
    w.store.gate!.complete();
    await pumpEventQueue(times: 500);
    await w.alerts.refresh();
    final after = w.side.changes.sublist(before);
    expect(after, contains('zonedSchedule $child timer-end-vibration-only'));
    expect(after.where((c) => c.startsWith('cancel')), isEmpty);
    expect(
      after.where((c) => c.startsWith('zonedSchedule $child')),
      hasLength(1),
    );
    expect(_Side.channelOf(w.side.stored[child]!), 'timer-end-vibration-only');
  });

  test('inside the margin, the late answer "sound only": nothing more sent '
      'to the plugin', () async {
    final w = wire(TimerEndChoice.soundOnly);
    await w.alerts.scheduleEnd(_alert(1, w.clock.now, _near));
    final changes = List.of(w.side.changes);
    w.store.gate!.complete();
    await pumpEventQueue(times: 500);
    await w.alerts.refresh();
    expect(w.side.changes, changes);
    expect(_Side.channelOf(w.side.stored[_key(1)]!), 'timer-end');
  });
}
