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

// The choice of the end of a timer in the timer alerts (decision D117 (b);
// lib/startup/timer_alerts_wiring.dart, StartedTimerAlerts) over the fake
// phone (FakeNotifications), and what the simulated Android side does with
// it (the channels, the groups and the payload of
// lib/platform/notifications/).
//
// FIELD-43, REQUIREMENTS.md, line 92: "End of a timer: the application shows
// it, vibrates and plays a sound. In the settings the diver can turn off
// either the sound or the vibration; both cannot be off at the same time
// (both can be on)." Arnaud's answer to R17 (docs/step-7/questions-for-arnaud.md,
// line 37): "either the sound or the vibrations, both cannot be OFF at the
// same time (but they can be ON at the same time)."
//
// The rules of the rounds K15 to K18 hold (one alert per end, at its
// moment; an alert near its end is not set again: decisions D107 to D112,
// D116): the fake knows no minimum delay of Android, so a test that an
// alert "rings once at its moment" here proves what reaches the phone, not
// that Android is on time.
//
// TEST FIXTURES, INVENTED: the instants, the titles and the bodies of the
// alerts, the run, the errors of the phone and the states of a channel
// that the diver "sets" in the settings of Android.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:universal_ccr_checklist/core/log/app_log.dart';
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
final AppLocalizations _fr = lookupAppLocalizations(const Locale('fr'));

/// FIELD-43, its sentence and his answer.
const String _field43 =
    'FIELD-43, REQUIREMENTS.md, line 92: "In the settings the diver can turn '
    'off either the sound or the vibration; both cannot be off at the same '
    'time (both can be on)"; '
    'R17: "either the sound or the vibrations, both cannot be '
    'OFF at the same time"';

/// TEST FIXTURE: the moment of the clock at the start of each test.
DateTime _start() => DateTime.utc(2030, 5, 10, 8, 0, 0, 250);

/// TEST FIXTURE: an alert far from its end, and one near it.
const Duration _far = Duration(minutes: 5);
const Duration _near = Duration(seconds: 6);

class _Clock {
  _Clock(this.now);
  DateTime now;
  DateTime call() => now;
}

/// One alert of the end of the timer of [slot], [ahead] after [from], with
/// the English title of the application, so that its channel is named in
/// English.
TimerAlert _alert(int slot, DateTime from, Duration ahead) => TimerAlert(
  slot: slot,
  endsAt: from.add(ahead),
  title: _en.timerEndTitle,
  body: 'Fixture body $slot',
);

class _Wired {
  _Wired({
    Future<TimerEndChoice> Function()? choice,
    bool recorded = false,
    bool exact = true,
  }) : clock = _Clock(_start()) {
    phone = FakeNotifications(
      now: clock.call,
      permitted: true,
      exactPermitted: exact,
    );
    alerts = StartedTimerAlerts(
      notifications: recorded ? RecordingNotifications(phone) : phone,
      touches: const Stream.empty(),
      runInProgress: () async => 17,
      log: log,
      language: () => const Locale('en'),
      now: clock.call,
      timerEndChoice: choice,
    );
    addTearDown(alerts.stop);
  }

  final _Clock clock;
  late final FakeNotifications phone;
  late final StartedTimerAlerts alerts;
  final RecordingLog log = RecordingLog();

  ExactNotification pendingOf(int slot) => phone.scheduledExact.singleWhere(
    (n) => n.content.key == StartedTimerAlerts.keyOf(slot),
  );

  List<FakePosting> childPostings(int slot) => [
    for (final p in phone.postings)
      if (!p.summary && p.key == StartedTimerAlerts.keyOf(slot)) p,
  ];
}

void main() {
  group('$_field43: each choice posts on its own channel', () {
    test(
      'nothing chosen: the channel of before, "timer-end", field for '
      'field (the sound and the vibration, the group of its own id)',
      () async {
        final w = _Wired();
        await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
        final channel = w.pendingOf(1).content.channel;
        expect(
          channel,
          NotificationChannel(
            id: 'timer-end',
            name: _en.timerAlertChannelName,
            description: _en.timerAlertChannelDescription,
            importance: NotificationImportance.high,
            usage: NotificationUsage.alarm,
          ),
        );
        expect(channel.sound && channel.vibration, isTrue);
        expect(channel.groupId, isNull);
      },
    );

    for (final (choice, id, sound, vibration, name) in [
      (
        TimerEndChoice.soundAndVibration,
        'timer-end',
        true,
        true,
        _en.timerAlertChannelName,
      ),
      (
        TimerEndChoice.soundOnly,
        'timer-end-sound-only',
        true,
        false,
        _en.timerAlertChannelSoundOnlyName,
      ),
      (
        TimerEndChoice.vibrationOnly,
        'timer-end-vibration-only',
        false,
        true,
        _en.timerAlertChannelVibrationOnlyName,
      ),
    ]) {
      test('${choice.name} kept in the settings: the alert is set on '
          '"$id", sound $sound, vibration $vibration, in the ONE group of '
          'the timers, and shown on it', () async {
        final w = _Wired(choice: () async => choice);
        await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
        final channel = w.pendingOf(1).content.channel;
        expect(channel.id, id);
        expect(StartedTimerAlerts.channelIdOf(choice), id);
        expect(channel.name, name);
        expect((channel.sound, channel.vibration), (sound, vibration));
        expect(channel.sound || channel.vibration, isTrue);
        expect(channel.usage, NotificationUsage.alarm);
        expect(channel.importance, NotificationImportance.high);
        expect(
          NotificationGroup.of(channel),
          NotificationGroup.ofChannelId('timer-end'),
        );
        expect(
          NotificationGroup.of(channel).summaryKey,
          NotificationKey(NotificationKey.maximum),
        );
        expect(w.alerts.channel.id, id);
        // Shown at once, on the same channel.
        expect(await w.alerts.showNow(_alert(2, w.clock.now, _far)), isTrue);
        expect(w.phone.shown.single.channel.id, id);
      });
    }

    test(
      'the names of a channel follow the language of the title, as before',
      () async {
        final w = _Wired(choice: () async => TimerEndChoice.vibrationOnly);
        await w.alerts.scheduleEnd(
          TimerAlert(
            slot: 1,
            endsAt: w.clock.now.add(_far),
            title: _fr.timerEndTitle,
            body: 'Fixture',
          ),
        );
        expect(
          w.pendingOf(1).content.channel.name,
          _fr.timerAlertChannelVibrationOnlyName,
        );
      },
    );

    test('a read of the choice that fails: the sound and the vibration '
        '(line 92), with a warning', () async {
      final w = _Wired(choice: () async => throw StateError('fixture'));
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      expect(w.pendingOf(1).content.channel.id, 'timer-end');
      expect(
        w.log.entries.where(
          (e) => e.message == StartedTimerAlerts.choiceReadFailed,
        ),
        hasLength(1),
      );
    });

    test('the choice the screen gave wins over what the settings keep (a '
        'choice that could not be kept stays applied)', () async {
      final w = _Wired(choice: () async => TimerEndChoice.soundOnly);
      await w.alerts.followTimerEndChoice(TimerEndChoice.vibrationOnly);
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      expect(w.pendingOf(1).content.channel.id, 'timer-end-vibration-only');
    });
  });

  group('$_field43: a change of the choice with alerts pending', () {
    test('an alert far from its end is set again under its key, at its '
        'moment, on the channel of the new choice, with no cancel; it rings '
        'ONCE, at its moment, on that channel', () async {
      final w = _Wired();
      final alert = _alert(1, w.clock.now, _far);
      await w.alerts.scheduleEnd(alert);
      final before = w.pendingOf(1);
      final cancels = List.of(w.phone.summaryCancels);
      await w.alerts.followTimerEndChoice(TimerEndChoice.soundOnly);
      final after = w.pendingOf(1);
      expect(after.content.channel.id, 'timer-end-sound-only');
      expect(after.moment, before.moment);
      expect(after.moment, exactMomentOf(alert.endsAt));
      expect(
        (after.content.title, after.content.body, after.content.opens),
        (before.content.title, before.content.body, before.content.opens),
      );
      expect(w.phone.scheduledExact, hasLength(1));
      expect(w.childPostings(1), hasLength(2));
      expect(w.phone.summaryCancels, cancels);
      // The summary of the one group follows the child.
      expect(
        w.phone.summariesPending.single.group,
        NotificationGroup.ofChannelId('timer-end'),
      );
      // At its moment: one notification for the end, on the new channel.
      w.clock.now = after.moment;
      w.phone.fire();
      expect(w.phone.shown, hasLength(1));
      expect(w.phone.shown.single.channel.id, 'timer-end-sound-only');
      expect(w.phone.scheduledExact, isEmpty);
    });

    test('the join that asks again for the same alert after the change '
        'leaves it alone: nothing cancelled, nothing set again', () async {
      final w = _Wired();
      final alert = _alert(1, w.clock.now, _far);
      await w.alerts.scheduleEnd(alert);
      await w.alerts.followTimerEndChoice(TimerEndChoice.vibrationOnly);
      final postings = w.phone.postings.length;
      expect(await w.alerts.scheduleEnd(alert), TimerAlertScheduled.exact);
      expect(w.phone.postings, hasLength(postings));
      expect(w.pendingOf(1).content.channel.id, 'timer-end-vibration-only');
    });

    test(
      'an alert whose end is near (not further ahead than the margin of '
      'decision D111 (a)) keeps the channel it was set on, also when the '
      'join asks for it again: an alarm set again that near rings late',
      () async {
        final w = _Wired();
        final alert = _alert(1, w.clock.now, _near);
        await w.alerts.scheduleEnd(alert);
        final postings = w.phone.postings.length;
        await w.alerts.followTimerEndChoice(TimerEndChoice.soundOnly);
        expect(w.phone.postings, hasLength(postings));
        expect(w.pendingOf(1).content.channel.id, 'timer-end');
        expect(await w.alerts.scheduleEnd(alert), TimerAlertScheduled.exact);
        expect(w.phone.postings, hasLength(postings));
        w.clock.now = w.pendingOf(1).moment;
        w.phone.fire();
        expect(w.phone.shown.single.channel.id, 'timer-end');
      },
    );

    test('two alerts, one far and one near: the far one moves, the near one '
        'stays; each rings once', () async {
      final w = _Wired();
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      await w.alerts.scheduleEnd(_alert(2, w.clock.now, _near));
      await w.alerts.followTimerEndChoice(TimerEndChoice.vibrationOnly);
      expect(w.pendingOf(1).content.channel.id, 'timer-end-vibration-only');
      expect(w.pendingOf(2).content.channel.id, 'timer-end');
      w.clock.now = w.clock.now.add(_far + const Duration(seconds: 1));
      w.phone.fire();
      expect(w.phone.shown.map((c) => c.key), [
        StartedTimerAlerts.keyOf(1),
        StartedTimerAlerts.keyOf(2),
      ]);
    });

    test('the phone that no longer sets exact alarms: the alert set before '
        'is left as it is, on its channel, never lost', () async {
      final w = _Wired();
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      w.phone.exactPermitted = false;
      await w.alerts.followTimerEndChoice(TimerEndChoice.soundOnly);
      expect(w.pendingOf(1).content.channel.id, 'timer-end');
    });

    test('the same choice again changes nothing', () async {
      final w = _Wired();
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      final postings = w.phone.postings.length;
      await w.alerts.followTimerEndChoice(TimerEndChoice.soundAndVibration);
      expect(w.phone.postings, hasLength(postings));
    });

    test('an alert this process did not set (a new process: nothing held) '
        'is not touched by the change; the join then sets it on the new '
        'channel, under its key, once', () async {
      final w = _Wired();
      final alert = _alert(1, w.clock.now, _far);
      await w.alerts.scheduleEnd(alert);
      // A new process over the same phone, whose start set nothing again
      // (the exact alarms refused at that start).
      w.phone.exactPermitted = false;
      final phone = w.phone.restarted();
      final next = StartedTimerAlerts(
        notifications: phone,
        touches: const Stream.empty(),
        runInProgress: () async => 17,
        log: w.log,
        language: () => const Locale('en'),
        now: w.clock.call,
      );
      addTearDown(next.stop);
      await next.followTimerEndChoice(TimerEndChoice.soundOnly);
      expect(phone.scheduledExact.single.content.channel.id, 'timer-end');
      phone.exactPermitted = true;
      expect(await next.scheduleEnd(alert), TimerAlertScheduled.exact);
      expect(
        phone.scheduledExact.single.content.channel.id,
        'timer-end-sound-only',
      );
      phone.fire();
      w.clock.now = alert.endsAt.add(const Duration(seconds: 1));
      phone.fire();
      expect(phone.shown, hasLength(1));
    });

    test('once stopped, a change reaches nothing', () async {
      final w = _Wired();
      await w.alerts.scheduleEnd(_alert(1, w.clock.now, _far));
      await w.alerts.stop();
      final postings = w.phone.postings.length;
      await w.alerts.followTimerEndChoice(TimerEndChoice.soundOnly);
      expect(w.phone.postings, hasLength(postings));
      expect(
        await w.alerts.silenceOf(TimerEndChoice.soundAndVibration),
        isNull,
      );
    });
  });

  group('what the settings screen reads: what Android silenced of the '
      'channel of the choice (decision D117 (b)); the screen never says that '
      'an alert will sound or vibrate', () {
    test('the channel does not exist before its first notification: not '
        'known', () async {
      final w = _Wired();
      for (final choice in TimerEndChoice.values) {
        expect(await w.alerts.silenceOf(choice), isNull);
      }
    });

    test(
      'once posted, the channel is as created: nothing silenced; then '
      'what the diver turns off in the settings of Android is read',
      () async {
        final w = _Wired(choice: () async => TimerEndChoice.soundAndVibration);
        await w.alerts.showNow(_alert(1, w.clock.now, _far));
        expect(w.phone.channelIds, contains('timer-end'));
        const none = TimerEndSilence(soundOff: false, vibrationOff: false);
        expect(
          await w.alerts.silenceOf(TimerEndChoice.soundAndVibration),
          none,
        );
        // The other channels were never posted on.
        expect(await w.alerts.silenceOf(TimerEndChoice.soundOnly), isNull);
        for (final (state, silence) in [
          (
            const NotificationChannelState(
              importance: NotificationImportance.high,
              sound: false,
              vibration: true,
            ),
            const TimerEndSilence(soundOff: true, vibrationOff: false),
          ),
          (
            const NotificationChannelState(
              importance: NotificationImportance.high,
              sound: true,
              vibration: false,
            ),
            const TimerEndSilence(soundOff: false, vibrationOff: true),
          ),
          (
            const NotificationChannelState(
              importance: NotificationImportance.low,
              sound: true,
              vibration: true,
            ),
            const TimerEndSilence(
              soundOff: true,
              vibrationOff: false,
              importanceLowered: true,
            ),
          ),
          (
            const NotificationChannelState(
              importance: NotificationImportance.defaultImportance,
              sound: false,
              vibration: false,
            ),
            const TimerEndSilence(
              soundOff: true,
              vibrationOff: true,
              importanceLowered: true,
            ),
          ),
        ]) {
          w.phone.changeChannelInSettings('timer-end', state);
          expect(
            await w.alerts.silenceOf(TimerEndChoice.soundAndVibration),
            silence,
            reason: '$state',
          );
        }
      },
    );

    test('only the parts a choice asks for: the sound only says nothing of '
        'the vibration, the vibration only nothing of the sound', () {
      const off = NotificationChannelState(
        importance: NotificationImportance.min,
        sound: false,
        vibration: false,
      );
      expect(
        StartedTimerAlerts.silenceIn(TimerEndChoice.soundOnly, off),
        const TimerEndSilence(
          soundOff: true,
          vibrationOff: false,
          importanceLowered: true,
        ),
      );
      expect(
        StartedTimerAlerts.silenceIn(TimerEndChoice.vibrationOnly, off),
        const TimerEndSilence(
          soundOff: false,
          vibrationOff: true,
          importanceLowered: true,
        ),
      );
      // A channel of the vibration only has no sound by its creation: that
      // is not "silenced by Android".
      expect(
        StartedTimerAlerts.silenceIn(
          TimerEndChoice.vibrationOnly,
          const NotificationChannelState(
            importance: NotificationImportance.high,
            sound: false,
            vibration: true,
          ),
        ).any,
        isFalse,
      );
    });

    test('a channel created by a choice keeps what it was created with: a '
        'later posting changes nothing of it', () async {
      final w = _Wired(choice: () async => TimerEndChoice.vibrationOnly);
      await w.alerts.showNow(_alert(1, w.clock.now, _far));
      expect(
        await w.phone.channelState('timer-end-vibration-only'),
        const NotificationChannelState(
          importance: NotificationImportance.high,
          sound: false,
          vibration: true,
        ),
      );
      expect(
        await w.alerts.silenceOf(TimerEndChoice.vibrationOnly),
        const TimerEndSilence(soundOff: false, vibrationOff: false),
      );
    });

    test('a phone that fails: not known, with a warning; a phone that does '
        'not tell the state of its channels: not known', () async {
      final w = _Wired();
      await w.alerts.showNow(_alert(1, w.clock.now, _far));
      w.phone.channelStateFails = true;
      expect(
        await w.alerts.silenceOf(TimerEndChoice.soundAndVibration),
        isNull,
      );
      expect(
        w.log.entries.where(
          (e) =>
              e.message == StartedTimerAlerts.channelReadFailed &&
              e.level == LogLevel.warning,
        ),
        hasLength(1),
      );
      final r = _Wired(recorded: true);
      await r.alerts.showNow(_alert(1, r.clock.now, _far));
      expect(
        await r.alerts.silenceOf(TimerEndChoice.soundAndVibration),
        isNull,
      );
    });
  });

  group('the simulated Android side', () {
    NotificationChannel channelOf(TimerEndChoice choice) => NotificationChannel(
      id: StartedTimerAlerts.channelIdOf(choice),
      name: 'Fixture',
      description: 'Fixture',
      importance: NotificationImportance.high,
      usage: NotificationUsage.alarm,
      sound: choice.sound,
      vibration: choice.vibration,
      groupId: choice == TimerEndChoice.soundAndVibration
          ? null
          : StartedTimerAlerts.channelId,
    );

    test('what the plugin is given: the sound and the vibration of the '
        'channel, the group of the timers, the summary that never alerts', () {
      for (final choice in TimerEndChoice.values) {
        final channel = channelOf(choice);
        final child = PluginNotifications.detailsOf(channel).android!;
        expect(child.channelId, StartedTimerAlerts.channelIdOf(choice));
        expect(child.playSound, choice.sound);
        expect(child.enableVibration, choice.vibration);
        expect(child.groupKey, 'ccr-group:timer-end');
        final summary = PluginNotifications.summaryDetailsOf(channel).android!;
        expect(summary.groupKey, 'ccr-group:timer-end');
        expect(summary.setAsGroupSummary, isTrue);
      }
    });

    test('the payload keeps the sound, the vibration and the group of a '
        'channel, and writes a channel of before as it was', () {
      for (final choice in TimerEndChoice.values) {
        final payload = NotificationPayload(
          opens: 'timer/17',
          channel: channelOf(choice),
          moment: GroupMoment(_start(), exact: true),
        );
        expect(NotificationPayload.decode(payload.encode()), payload);
        expect(payload.group, NotificationGroup.ofChannelId('timer-end'));
      }
      final before = NotificationPayload(
        opens: 'timer/17',
        channel: channelOf(TimerEndChoice.soundAndVibration),
      ).encode();
      expect(before, isNot(contains('"sound"')));
      expect(before, isNot(contains('"vibration"')));
      expect(before, isNot(contains('"group"')));
    });
  });
}
