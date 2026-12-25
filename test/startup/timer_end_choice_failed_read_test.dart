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

// A NEW PROCESS (after a swipe from the recents or a force-stop) whose ONE
// read of the kept choice of the end of a timer FAILS or TIMES OUT (round
// K19; the review of round 1c of the answers of 2026-12-23, S1 and S2;
// lib/startup/timer_alerts_wiring.dart, StartedTimerAlerts): the alerts
// that the start set again stay on the channel they were kept on, and the
// join leaves them so; a NEW alert goes on the default channel; the failure
// is logged once. Before K19 the failure was read as the default choice and
// the alert of a diver who kept "vibration only" was moved to "timer-end",
// so that it also sounded.
//
// Through the real wiring with the reader the start-up gives it
// (lib/startup/start_up.dart: SettingsRepository.keptTimerEndChoice, null
// when the read failed or timed out), over the fake phone
// (FakeNotifications, every call recorded), restarted and force-stopped.
//
// FIELD-44, REQUIREMENTS.md, line 92: "The phone also alerts when the
// application is in the background or the phone is locked." The alert at
// the end of a timer is what a diver relies on: a failing read of the
// settings must never cancel it nor move it to a channel the diver did not
// choose.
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
// alerts, the run, the failure and the hang of the store, its time limit,
// and the store of a new process that holds another choice than the one the
// alerts were kept on.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/timer_end_choice.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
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
/// again).
const Duration _setAhead = Duration(minutes: 5);
const Duration _farAtRestart = Duration(minutes: 3);
const Duration _nearAtRestart = Duration(seconds: 12);

/// TEST FIXTURE: a short time limit of the settings, so that a store that
/// hangs is given up on within the test.
const Duration _shortLimit = Duration(milliseconds: 60);

class _Clock {
  _Clock(this.now);
  DateTime now;
  DateTime call() => now;
}

/// How the one read of the new process ends.
enum _Read { fails, timesOut }

/// TEST FIXTURE: a store of settings whose read of the choice of the end of
/// a timer can fail or hang for ever.
class _Store extends InMemorySettingsStore {
  _Store([super.initial]);

  _Read? read;

  @override
  Future<String?> readString(SettingKey key) async {
    if (key == SettingKey.timerEnd) {
      switch (read) {
        case _Read.fails:
          throw StateError('fixture: the store fails');
        case _Read.timesOut:
          await Completer<void>().future;
        case null:
          break;
      }
    }
    return super.readString(key);
  }
}

Map<SettingKey, Object> _keptAs(TimerEndChoice kept) => {
  if (kept.storageName case final String word) SettingKey.timerEnd: word,
};

TimerAlert _alert(
  DateTime endsAt, {
  int slot = 1,
  String? title,
  String body = 'Fixture body 1',
}) => TimerAlert(
  slot: slot,
  endsAt: endsAt,
  title: title ?? _en.timerEndTitle,
  body: body,
);

int _key([int slot = 1]) => StartedTimerAlerts.keyOf(slot)!.value;

/// The real timer alerts of one process, over the real settings repository
/// read as the start-up reads it, and the fake phone [phone], every call
/// recorded.
class _Process {
  _Process(
    this.phone,
    this.clock,
    TimerEndChoice kept, {
    _Read? read,
    Locale language = const Locale('en'),
  }) {
    store = _Store(_keptAs(kept))..read = read;
    recorder = RecordingNotifications(phone);
    alerts = StartedTimerAlerts(
      notifications: recorder,
      touches: const Stream.empty(),
      runInProgress: () async => 17,
      log: log,
      language: () => language,
      now: clock.call,
      timerEndChoice: SettingsRepository(
        store: store,
        log: log,
        readTimeLimit: _shortLimit,
      ).keptTimerEndChoice,
    );
    addTearDown(alerts.stop);
  }

  final FakeNotifications phone;
  final _Clock clock;
  final RecordingLog log = RecordingLog();
  late final _Store store;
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

  int get warnings =>
      log.entries.where((e) => e.level == LogLevel.warning).length;

  /// Lets the one read end (its failure, or the time limit of the
  /// settings), then the work it queued run.
  Future<void> letTheReadEnd() async {
    await Future<void>.delayed(_shortLimit * 3);
    await pumpEventQueue();
    await alerts.refresh();
  }
}

/// The process before: the choice [kept] read and in force, then the alert
/// set [_setAhead] ahead on its channel. Returns the process and the alert.
Future<(_Process, TimerAlert)> _processBefore(
  TimerEndChoice kept, {
  String? title,
  Locale language = const Locale('en'),
}) async {
  final clock = _Clock(_start());
  final before = _Process(
    FakeNotifications(now: clock.call, permitted: true, exactPermitted: true),
    clock,
    kept,
    language: language,
  );
  await before.alerts.refresh();
  await pumpEventQueue();
  expect(before.alerts.timerEndInForce, kept);
  final alert = _alert(clock.now.add(_setAhead), title: title);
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

/// Lets the alert of [slot] ring at its moment, and says that it rang once
/// on [channelId], never before.
void _ringsOnceOn(
  _Process p,
  DateTime endsAt,
  String channelId, {
  int slot = 1,
}) {
  int count() => p.phone.shown.where((c) => c.key.value == _key(slot)).length;
  p.clock.now = exactMomentOf(endsAt).subtract(const Duration(milliseconds: 1));
  p.phone.fire();
  expect(count(), 0, reason: 'never before its moment');
  p.clock.now = exactMomentOf(endsAt);
  p.phone.fire();
  expect(count(), 1);
  expect(
    p.phone.shown.singleWhere((c) => c.key.value == _key(slot)).channel.id,
    channelId,
  );
  p.phone.fire();
  expect(count(), 1, reason: 'once');
  expect(
    p.phone.scheduledExact.where((e) => e.content.key.value == _key(slot)),
    isEmpty,
  );
}

void main() {
  for (final kept in [TimerEndChoice.vibrationOnly, TimerEndChoice.soundOnly]) {
    final keptId = StartedTimerAlerts.channelIdOf(kept);
    for (final forceStopped in [false, true]) {
      final how = forceStopped ? 'a force-stop' : 'a swipe from the recents';
      for (final read in _Read.values) {
        final ends = read == _Read.fails ? 'fails' : 'times out';
        group('$_field44 $_field43 A new process after $how, "${kept.name}" '
            'kept, the one read of the kept choice $ends', () {
          Future<(_Process, TimerAlert)> newProcess(
            Duration aheadAtRestart,
          ) async {
            final (before, alert) = await _processBefore(kept);
            before.clock.now = alert.endsAt.subtract(aheadAtRestart);
            final phone = forceStopped
                ? before.phone.forceStopped()
                : before.phone.restarted();
            final next = _Process(phone, before.clock, kept, read: read);
            // The start-up's first refresh, then the join.
            final refreshed = next.alerts.refresh();
            final joined = next.alerts.scheduleEnd(_again(alert));
            await refreshed;
            expect(await joined, TimerAlertScheduled.exact);
            return (next, alert);
          }

          for (final (what, ahead) in [
            ('far ahead', _farAtRestart),
            ('12 s ahead', _nearAtRestart),
          ]) {
            test('an alert $what: the start sets it again on "$keptId"; NO '
                'cancel and NO schedule reach the phone, at the join, when '
                'the read ends, nor at a join after it; ONE warning; it rings '
                'once, on "$keptId"', () async {
              final (next, alert) = await newProcess(ahead);
              expect(next.recorder.calls.take(2), ['start', 'setAgainAtStart']);
              expect(next.phone.setAgainAtStartPostings, isNotEmpty);
              await next.letTheReadEnd();
              // The default is in force for a new alert (line 92), as
              // before this round.
              expect(
                next.alerts.timerEndInForce,
                TimerEndChoice.soundAndVibration,
              );
              expect(
                await next.alerts.scheduleEnd(_again(alert)),
                TimerAlertScheduled.exact,
              );
              expect(next.changes, isEmpty);
              expect(next.phone.alarmsLost, isEmpty);
              expect(next.phone.summaryCancels, isEmpty);
              expect(
                next.phone.scheduledExact.single.content.channel.id,
                keptId,
              );
              expect(next.warnings, 1);
              _ringsOnceOn(next, alert.endsAt, keptId);
            });
          }

          test('a NEW alert asked in that process goes on "timer-end" (line '
              '92), while the adopted one stays on "$keptId"; each rings '
              'once', () async {
            final (next, alert) = await newProcess(_farAtRestart);
            await next.letTheReadEnd();
            final fresh = _alert(
              alert.endsAt.add(const Duration(minutes: 1)),
              slot: 2,
              body: 'Fixture body 2',
            );
            expect(
              await next.alerts.scheduleEnd(fresh),
              TimerAlertScheduled.exact,
            );
            expect(next.changes, [
              'cancel ${_key(2)}',
              'scheduleExact ${_key(2)}',
            ]);
            _ringsOnceOn(next, alert.endsAt, keptId);
            _ringsOnceOn(next, fresh.endsAt, 'timer-end', slot: 2);
            expect(next.warnings, 1);
          });

          test('the diver then chooses in the settings: the adopted alert is '
              'set again on the channel of that choice, with no cancel, and '
              'rings once there', () async {
            final (next, alert) = await newProcess(_farAtRestart);
            await next.letTheReadEnd();
            final chosen = kept == TimerEndChoice.soundOnly
                ? TimerEndChoice.vibrationOnly
                : TimerEndChoice.soundOnly;
            await next.alerts.followTimerEndChoice(chosen);
            expect(next.changes, ['scheduleExact ${_key()}']);
            // The join after the choice: nothing more.
            expect(
              await next.alerts.scheduleEnd(_again(alert)),
              TimerAlertScheduled.exact,
            );
            expect(next.changes, ['scheduleExact ${_key()}']);
            _ringsOnceOn(
              next,
              alert.endsAt,
              StartedTimerAlerts.channelIdOf(chosen),
            );
          });
        });
      }
    }
  }

  test('$_field44 The start-up gives the timer alerts the reader that tells '
      'a failure from a choice (SettingsRepository.keptTimerEndChoice), never '
      'the one that reads a failure as the default (timerEndChoice): with the '
      'latter, every test above would pass and the application would still '
      'move an adopted alert after a failed read', () {
    final startUp = File('lib/startup/start_up.dart').readAsStringSync();
    expect(
      RegExp(r'timerEndChoice:\s*phoneSettings\.keptTimerEndChoice\b')
          .allMatches(startUp),
      hasLength(1),
    );
    expect(
      RegExp(r'phoneSettings\.timerEndChoice\b').hasMatch(startUp),
      isFalse,
    );
  });

  group('$_field44 $_field43 The two guards the review of round 1c found '
      'without a test (S2)', () {
    test('once the choice is KNOWN (the read answered), an alert held on the '
        'channel of another choice far ahead (its move failed on the phone) '
        'is set again at the join on the channel in force, and rings once '
        'there', () async {
      final (before, alert) = await _processBefore(
        TimerEndChoice.vibrationOnly,
      );
      before.clock.now = alert.endsAt.subtract(_farAtRestart);
      // TEST FIXTURE: the store of the new process holds another choice
      // than the one the alert was kept on.
      final next = _Process(
        before.phone.restarted(),
        before.clock,
        TimerEndChoice.soundOnly,
      );
      // The move the answer asks fails on the phone, once.
      var failOnce = true;
      next.recorder.beforeCall = (call) async {
        if (failOnce && call == 'scheduleExact ${_key()}') {
          failOnce = false;
          throw StateError('fixture: the phone fails');
        }
      };
      await next.alerts.refresh();
      await pumpEventQueue();
      await next.alerts.refresh();
      expect(next.alerts.timerEndInForce, TimerEndChoice.soundOnly);
      expect(failOnce, isFalse, reason: 'the move was tried and failed');
      expect(
        next.phone.scheduledExact.single.content.channel.id,
        'timer-end-vibration-only',
      );
      final changes = List.of(next.changes);
      expect(
        await next.alerts.scheduleEnd(_again(alert)),
        TimerAlertScheduled.exact,
      );
      expect(next.changes.sublist(changes.length), [
        'cancel ${_key()}',
        'scheduleExact ${_key()}',
      ]);
      _ringsOnceOn(next, alert.endsAt, 'timer-end-sound-only');
    });

    test('while the choice is NOT known, the same channel id named in '
        'another language is not "another choice": the alert is set again '
        'at the join, the whole content compared (K15)', () async {
      // TEST FIXTURE: a title in none of the languages of the application,
      // so that the channel is named in the language of the process.
      const title = 'Fixture title in no language';
      final (before, alert) = await _processBefore(
        TimerEndChoice.soundAndVibration,
        title: title,
      );
      final fr = lookupAppLocalizations(const Locale('fr'));
      expect(fr.timerAlertChannelName, isNot(_en.timerAlertChannelName));
      before.clock.now = alert.endsAt.subtract(_farAtRestart);
      final next = _Process(
        before.phone.restarted(),
        before.clock,
        TimerEndChoice.soundAndVibration,
        read: _Read.timesOut,
        language: const Locale('fr'),
      );
      final refreshed = next.alerts.refresh();
      final joined = next.alerts.scheduleEnd(_again(alert));
      await refreshed;
      expect(await joined, TimerAlertScheduled.exact);
      expect(next.alerts.timerEndInForce, isNull, reason: 'not known');
      expect(next.changes, ['cancel ${_key()}', 'scheduleExact ${_key()}']);
      final now = next.phone.scheduledExact.single.content.channel;
      expect(now.id, 'timer-end');
      expect(now.name, fr.timerAlertChannelName);
      _ringsOnceOn(next, alert.endsAt, 'timer-end');
    });
  });

  // ROUND K20 (the review of round K19, S2): after the failed read, asking
  // for the notification permission, opening the settings of the exact
  // alarms, or a read of the phone that finds a permission refused, made
  // the wiring forget the alert it had adopted; the next join then cancelled
  // it and set it again on "timer-end", so that a diver who kept "vibration
  // only" heard a sound. The channel it was kept on is kept through them.
  for (final kept in [TimerEndChoice.vibrationOnly, TimerEndChoice.soundOnly]) {
    final keptId = StartedTimerAlerts.channelIdOf(kept);
    for (final forceStopped in [false, true]) {
      final how = forceStopped ? 'a force-stop' : 'a swipe from the recents';
      final clears = <String, Future<void> Function(_Process)>{
        'the permission of the notifications asked': (p) =>
            p.alerts.askNotifications(),
        'the settings of the exact alarms opened': (p) =>
            p.alerts.openExactAlarmSettings(),
        'a read of the phone that found the exact alarms refused, then '
            'given back': (p) async {
          p.phone.exactPermitted = false;
          await p.alerts.refresh();
          expect(p.alerts.reach.value, TimerAlertReach.exactAlarmsRefused);
          p.phone.exactPermitted = true;
          await p.alerts.refresh();
        },
        'a read of the phone that found the notifications refused, then '
            'given back': (p) async {
          p.phone.permitted = false;
          await p.alerts.refresh();
          expect(p.alerts.reach.value, TimerAlertReach.notificationsRefused);
          p.phone.permitted = true;
          await p.alerts.refresh();
        },
        // Round K21 (the review of round K20, S1): the fourth way of the
        // wiring, a read of the phone that THROWS (the catch of `_read`,
        // which forgets what this process holds), had no test.
        'a read of the phone that THREW, then read again': (p) async {
          p.recorder.afterIsPermitted = () =>
              throw StateError('fixture: the phone fails');
          await p.alerts.refresh();
          expect(p.alerts.reach.value, TimerAlertReach.notAvailable);
          p.recorder.afterIsPermitted = null;
          await p.alerts.refresh();
          expect(p.alerts.reach.value, TimerAlertReach.alertsWhenLocked);
        },
      };
      for (final MapEntry(key: what, value: clear) in clears.entries) {
        test('$_field44 $_field43 After $how, "${kept.name}" kept, the one '
            'read FAILED, then $what: the join sets the adopted alert again '
            'on "$keptId", the channel it was kept on, never on "timer-end"; '
            'it rings once there (round K20; the review of round K19, '
            'S2)', () async {
          final (before, alert) = await _processBefore(kept);
          before.clock.now = alert.endsAt.subtract(_farAtRestart);
          final phone = forceStopped
              ? before.phone.forceStopped()
              : before.phone.restarted();
          final next = _Process(phone, before.clock, kept, read: _Read.fails);
          await next.alerts.refresh();
          await next.letTheReadEnd();
          expect(next.warnings, 1, reason: 'the read failed, logged once');
          expect(
            await next.alerts.scheduleEnd(_again(alert)),
            TimerAlertScheduled.exact,
          );
          expect(next.changes, isEmpty, reason: 'left alone, as in K19');
          await clear(next);
          expect(
            await next.alerts.scheduleEnd(_again(alert)),
            TimerAlertScheduled.exact,
          );
          // What the wiring held was forgotten: the alert is set again, as
          // after every such clear (K15), on the channel it was kept on.
          expect(next.changes, ['cancel ${_key()}', 'scheduleExact ${_key()}']);
          expect(next.phone.scheduledExact.single.content.channel.id, keptId);
          // A join after it: nothing more.
          expect(
            await next.alerts.scheduleEnd(_again(alert)),
            TimerAlertScheduled.exact,
          );
          expect(next.changes, hasLength(2));
          // A NEW alert still goes on the default channel (line 92).
          final fresh = _alert(
            alert.endsAt.add(const Duration(minutes: 1)),
            slot: 2,
            body: 'Fixture body 2',
          );
          expect(
            await next.alerts.scheduleEnd(fresh),
            TimerAlertScheduled.exact,
          );
          _ringsOnceOn(next, alert.endsAt, keptId);
          _ringsOnceOn(next, fresh.endsAt, 'timer-end', slot: 2);
        });
      }
    }
  }

  test('$_field44 $_field43 After the failed read and a clear, a timer '
      'started AGAIN (another moment) is set on the channel in force, as '
      'before: the channel it was kept on held for its old end only', () async {
    final (before, alert) = await _processBefore(TimerEndChoice.vibrationOnly);
    before.clock.now = alert.endsAt.subtract(_farAtRestart);
    final next = _Process(
      before.phone.restarted(),
      before.clock,
      TimerEndChoice.vibrationOnly,
      read: _Read.fails,
    );
    await next.alerts.refresh();
    await next.letTheReadEnd();
    await next.alerts.askNotifications();
    final again = _alert(alert.endsAt.add(const Duration(seconds: 30)));
    expect(await next.alerts.scheduleEnd(again), TimerAlertScheduled.exact);
    expect(next.changes, ['cancel ${_key()}', 'scheduleExact ${_key()}']);
    _ringsOnceOn(next, again.endsAt, 'timer-end');
  });

  group('$_field44 $_field43 The guard the review of round K19 found without '
      'a test (S1)', () {
    test('after the one read FAILED and then a choice given on the settings '
        'screen, an alert held on the channel of another choice far ahead '
        '(its move to the choice given failed on the phone) is set again at '
        'the join on the channel of the choice given, and rings once there '
        '(the review of round K19, S1)', () async {
      final (before, alert) = await _processBefore(
        TimerEndChoice.vibrationOnly,
      );
      before.clock.now = alert.endsAt.subtract(_farAtRestart);
      final next = _Process(
        before.phone.restarted(),
        before.clock,
        TimerEndChoice.vibrationOnly,
        read: _Read.fails,
      );
      await next.alerts.refresh();
      await next.letTheReadEnd();
      expect(next.warnings, 1, reason: 'the read failed, logged once');
      expect(next.changes, isEmpty, reason: 'the failed read moved nothing');
      // The move that the choice of the screen asks fails on the phone,
      // once.
      var failOnce = true;
      next.recorder.beforeCall = (call) async {
        if (failOnce && call == 'scheduleExact ${_key()}') {
          failOnce = false;
          throw StateError('fixture: the phone fails');
        }
      };
      await next.alerts.followTimerEndChoice(TimerEndChoice.soundOnly);
      expect(next.alerts.timerEndInForce, TimerEndChoice.soundOnly);
      expect(failOnce, isFalse, reason: 'the move was tried and failed');
      expect(
        next.phone.scheduledExact.single.content.channel.id,
        'timer-end-vibration-only',
      );
      final changes = List.of(next.changes);
      expect(
        await next.alerts.scheduleEnd(_again(alert)),
        TimerAlertScheduled.exact,
      );
      expect(next.changes.sublist(changes.length), [
        'cancel ${_key()}',
        'scheduleExact ${_key()}',
      ]);
      _ringsOnceOn(next, alert.endsAt, 'timer-end-sound-only');
    });
  });
}
