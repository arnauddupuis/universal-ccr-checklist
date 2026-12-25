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

// The line of the settings screen that says what the settings of Android
// changed of the channel of the choice in force (round K19;
// lib/ui/settings/settings_screen.dart, _TimerEndSection;
// StartedTimerAlerts.silenceIn): one sentence for each state that is true,
// in the one grey line. The device run of package 18
// (docs/step-7/trip-release-package-18.md, "Results to read first", 6)
// found two states the screen did not say: "Silent" then "Default" on
// Android's screen of a channel left it at a LOWER importance (3, not 4)
// and gave the channel of the vibration only a SOUND.
//
// FIELD-43, REQUIREMENTS.md, line 92: "End of a timer: the application shows
// it, vibrates and plays a sound. In the settings the diver can turn off
// either the sound or the vibration; both cannot be off at the same time
// (both can be on)." Arnaud's answer to R17 (docs/step-7/questions-for-arnaud.md,
// line 37): "either the sound or the vibrations, both cannot be OFF at the
// same time (but they can be ON at the same time)."
//
// Through the real timer alerts of the start-up over the fake phone
// (FakeNotifications), which gives what the plugin gives of a channel: its
// importance, whether it has a sound, whether it vibrates
// (getNotificationChannels, FlutterLocalNotificationsPlugin.java 23.0.4,
// lines 2431 to 2480), at 100% and 200% text size.
//
// TEST FIXTURES, INVENTED: the instants, the title and body of the alert
// posted to create a channel, the states of a channel "set" in the settings
// of Android.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/settings/timer_end_choice.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';

import '../../support/app_fixtures.dart';
import '../run/join_fixtures.dart' show comeBack, goAway;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// FIELD-43, its sentence and his answer.
const String _field43 =
    'FIELD-43, REQUIREMENTS.md, line 92: "In the settings the diver can turn '
    'off either the sound or the vibration; both cannot be off at the same '
    'time (both can be on)"; '
    'R17: "both cannot be OFF at the same time"';

/// TEST FIXTURE: the clock of the fake phone.
DateTime _now() => DateTime.utc(2030, 5, 10, 8);

/// The timer alerts of the start-up over a fake phone, with the channel of
/// [choice] created by a first alert and [choice] in force.
Future<({FakeNotifications phone, StartedTimerAlerts alerts})> _phoneWith(
  TimerEndChoice choice,
) async {
  final phone = FakeNotifications(
    now: _now,
    permitted: true,
    exactPermitted: true,
  );
  final alerts = StartedTimerAlerts(
    notifications: phone,
    touches: const Stream.empty(),
    runInProgress: () async => null,
    log: RecordingLog(),
    language: () => const Locale('en'),
    now: _now,
  );
  // Not awaited: in the fake time of a widget test its end waits for a
  // frame (as test/ui/settings/settings_phone_sections_test.dart does).
  addTearDown(() => unawaited(alerts.stop()));
  await alerts.followTimerEndChoice(choice);
  await alerts.showNow(
    TimerAlert(
      slot: 1,
      endsAt: DateTime.utc(2030, 5, 10, 9),
      title: _en.timerEndTitle,
      body: 'Fixture',
    ),
  );
  return (phone: phone, alerts: alerts);
}

Future<void> _open(
  WidgetTester tester,
  TimerAlerts alerts,
  double scale,
) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await startApp(tester, storeWithDisclaimerSkipped(), timerAlerts: alerts);
  await tester.tap(find.byKey(const Key('openSettings')));
  await tester.pumpAndSettle();
  expect(find.byType(SettingsScreen), findsOneWidget);
}

final Finder _line = find.byKey(const Key('timerEndSilenced'));

/// Brings the line into view and returns its words.
Future<String> _said(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    _line,
    200,
    maxScrolls: 200,
    scrollable: find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return tester.widget<NoticeBox>(_line).text;
}

/// TEST FIXTURE: a channel state set in the settings of Android.
NotificationChannelState _state(
  NotificationImportance importance, {
  required bool sound,
  required bool vibration,
}) => NotificationChannelState(
  importance: importance,
  sound: sound,
  vibration: vibration,
);

const NotificationImportance _high = NotificationImportance.high;
const NotificationImportance _default =
    NotificationImportance.defaultImportance;

void main() {
  group('$_field43: what Android changed, read from the channel', () {
    test('a sound given to the vibration only, at an importance at which '
        'Android plays one; not below it (there it is said only as the '
        'importance lowered)', () {
      expect(
        StartedTimerAlerts.silenceIn(
          TimerEndChoice.vibrationOnly,
          _state(_high, sound: true, vibration: true),
        ),
        const TimerEndSilence(
          soundOff: false,
          vibrationOff: false,
          soundGiven: true,
        ),
      );
      expect(
        StartedTimerAlerts.silenceIn(
          TimerEndChoice.vibrationOnly,
          _state(NotificationImportance.low, sound: true, vibration: true),
        ),
        const TimerEndSilence(
          soundOff: false,
          vibrationOff: false,
          importanceLowered: true,
        ),
      );
      // A choice that asks for a sound: a sound is never "given".
      for (final choice in [
        TimerEndChoice.soundAndVibration,
        TimerEndChoice.soundOnly,
      ]) {
        expect(
          StartedTimerAlerts.silenceIn(
            choice,
            _state(_high, sound: true, vibration: true),
          ).soundGiven,
          isFalse,
          reason: choice.name,
        );
      }
    });

    test('the importance lowered below the one the channel is created with '
        '(high) for each choice; the importance of creation and above say '
        'nothing', () {
      for (final choice in TimerEndChoice.values) {
        final created = StartedTimerAlerts.channelIdOf(choice);
        for (final importance in NotificationImportance.values) {
          final lowered = StartedTimerAlerts.silenceIn(
            choice,
            _state(importance, sound: choice.sound, vibration: true),
          ).importanceLowered;
          expect(
            lowered,
            importance.index < _high.index,
            reason: '$created at ${importance.name}',
          );
        }
      }
    });
  });

  for (final scale in const [1.0, 2.0]) {
    final size = scale == 1 ? '100%' : '200%';
    group('$_field43: the line of the settings screen at $size', () {
      for (final (what, choice, state, sentences) in [
        (
          'the sound turned off, alone',
          TimerEndChoice.soundAndVibration,
          _state(_high, sound: false, vibration: true),
          [_en.settingsTimerEndSilencedSound],
        ),
        (
          'the vibration turned off, alone',
          TimerEndChoice.vibrationOnly,
          _state(_high, sound: false, vibration: false),
          [_en.settingsTimerEndSilencedVibration],
        ),
        (
          'a sound given to the vibration only, alone',
          TimerEndChoice.vibrationOnly,
          _state(_high, sound: true, vibration: true),
          [_en.settingsTimerEndSoundGiven],
        ),
        (
          'the importance lowered, alone (the sound only at the default '
              'importance, which still plays a sound)',
          TimerEndChoice.soundOnly,
          _state(_default, sound: true, vibration: false),
          [_en.settingsTimerEndImportanceLowered],
        ),
        (
          'the state the device run found: the vibration only after '
              '"Silent" then "Default", a sound given and the importance '
              'lowered, together',
          TimerEndChoice.vibrationOnly,
          _state(_default, sound: true, vibration: true),
          [
            _en.settingsTimerEndSoundGiven,
            _en.settingsTimerEndImportanceLowered,
          ],
        ),
        (
          'the vibration turned off and the importance lowered, together',
          TimerEndChoice.vibrationOnly,
          _state(_default, sound: false, vibration: false),
          [
            _en.settingsTimerEndSilencedVibration,
            _en.settingsTimerEndImportanceLowered,
          ],
        ),
      ]) {
        testWidgets('$what: the line says one sentence for each state, in '
            'that order, and nothing else; it goes when the channel is as '
            'created again', (tester) async {
          final p = await _phoneWith(choice);
          p.phone.changeChannelInSettings(
            StartedTimerAlerts.channelIdOf(choice),
            state,
          );
          await _open(tester, p.alerts, scale);
          expect(await _said(tester), sentences.join('\n'));
          await goAway(tester);
          p.phone.changeChannelInSettings(
            StartedTimerAlerts.channelIdOf(choice),
            _state(_high, sound: choice.sound, vibration: choice.vibration),
          );
          await comeBack(tester);
          await tester.pumpAndSettle();
          expect(_line, findsNothing);
        });
      }
    });
  }
}
