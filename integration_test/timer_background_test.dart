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

// The device test of the gate of milestone M6 (docs/step-7/gates.md:
// "Device: integration_test/timer_background_test.dart finds the alert with
// the application in the background"). It runs the APPLICATION:
// startApplication, its one notifications of the process, and the alerts of
// the end of a timer that the screens get (StartedTimerAlerts; decisions
// D61 (h), D62 (e), D63 (f)).
//
// FIELD-44. REQUIREMENTS.md, line 92, "End of a timer": "The phone also
// alerts when the application is in the background or the phone is locked."
// No duration of a test is typed here: the slot, the titles, the delays
// ahead and the waits are TEST FIXTURES, INVENTED.
//
// The phases are chosen by --dart-define=TIMER_ALERT_PHASE=<phase>. Each
// phase prints lines that start with "TIMER ALERT GATE:".
//
// A DEVICE PHASE OF FIELD-44 IS GREEN ONLY WHEN THE PHONE ALERTS LOCKED
// (decision D65 (p); docs/step-7/reviews/m5/wave-2-review-a.md, "Should"
// 1): "background" and the first start of "schedule-then-observe" FAIL
// unless the phone permits both the notifications and the alarms at an
// exact time (the reach alertsWhenLocked), and its second start FAILS unless
// the alert is in the shade.
// A phone that refuses the exact alarms (the state of a fresh install on
// Android 14 and later: decision D63 (f)), or an install that did not keep
// the grants, makes them fail: the case of the refusal has its own phase,
// "refused". The checks of the device phases are the functions of _Run
// below, and the phase on the fake runs each of them on both sides (it
// proves on Linux that each fails when the phone cannot alert).
//
// - No phase (tools/check.sh, on the Linux target): the whole sequence in
//   temporary folders, on FakeNotifications: with notifications and exact
//   alarms permitted, the alert of the end of a timer scheduled a short
//   time ahead through the start-up is pending under its key, exact, and
//   rings into the shade once its moment has come; with exact alarms
//   refused nothing is scheduled and the phone is said not to alert; with
//   notifications refused, the same; the checks of the device phases fail
//   on a phone that cannot alert; and "schedule-then-observe" as two starts
//   of the application on one phone, with its mark in the temporary
//   folders: the first schedules and writes the mark, a start before the
//   moment fails and keeps the mark, a start after it finds the alert in
//   the shade and removes the mark; a first start on a phone that cannot
//   alert fails and writes no mark, and a second start whose alert is
//   neither pending nor in the shade fails (decision D95 (d)).
// - On a device, through the plugin, in the folders of the installed
//   application. HOW THE DEVICE TESTER RUNS EACH (package P =
//   io.github.arnauddupuis.universalccrchecklist; the commands of the
//   report of task A, docs/step-7/reviews/m5/wave-2-report-a.md, "For the
//   device tester"; read the lines with `adb logcat -v epoch -s flutter`):
//   - background: `flutter test integration_test/timer_background_test.dart
//     --dart-define=TIMER_ALERT_PHASE=background`, after `adb shell pm grant
//     $P android.permission.POST_NOTIFICATIONS` and `adb shell appops set $P
//     SCHEDULE_EXACT_ALARM allow` (an install by `flutter test` may not keep
//     them: then the phase FAILS and says so). It schedules the alert 45 s
//     ahead, prints the line, then waits, polling the shade, until 15 s after
//     its moment; during the wait the device tester sends the application to
//     the background and locks the phone (`adb shell input keyevent
//     KEYCODE_HOME`, then `KEYCODE_SLEEP`). The alert must be found in the
//     shade, never before the end asked.
//   - schedule-then-observe (decision D71 (b), corrected by D93, G2 (5)):
//     ONE build, installed ONCE, started TWICE. Installing a second build
//     over the application (`adb install -r`, as this phase was first run
//     in two builds, "schedule" then "observe") makes Android 16 stop the
//     application and remove its notifications: the alert that had rung
//     was gone from the shade 36 s before "observe" looked
//     (docs/step-7/trip-device-run.md, "What failed", 6). Nothing is
//     installed between the two starts here, and the application is never
//     force-stopped (`flutter test` and `am start -S` force-stop it, and a
//     force-stop removes its alarms). Which start it is, the test reads in
//     a mark that the first start writes in the folder of the data of the
//     installed application (timer_alert_gate_moment, the moment asked, in
//     milliseconds since the epoch); the second start removes it.
//     1. `flutter build apk --debug -t
//        integration_test/timer_background_test.dart
//        --dart-define=TIMER_ALERT_PHASE=schedule-then-observe`.
//     2. `adb uninstall $P` (no mark left by an earlier run), then `adb
//        install build/app/outputs/flutter-apk/app-debug.apk`, then the two
//        grants above.
//     3. First start: `adb shell am start -n $P/.MainActivity`. It
//        schedules the alert 90 s ahead, writes the mark, and prints "first
//        start" with the moment. It FAILS unless the alert is pending,
//        exact.
//     4. End the process without a force-stop: `adb shell input keyevent
//        KEYCODE_HOME`, then `adb shell am kill $P` (it ends a process in
//        the background only, and does not stop the package); `adb shell
//        pidof $P` must print nothing (else HOME and `am kill` again). Lock
//        the phone: `adb shell input keyevent KEYCODE_SLEEP`.
//     5. Wait until after the moment printed (and, as a cross-check, `adb
//        shell dumpsys notification --noredact` lists the key 2000100001).
//     6. Second start: `adb shell input keyevent KEYCODE_WAKEUP`, `adb
//        shell wm dismiss-keyguard`, then `adb shell am start -n
//        $P/.MainActivity` again, with NO install before it. It prints what
//        is pending and what is in the shade, read before the application
//        starts, and FAILS unless the alert of the gate is in the shade. A
//        start before the moment (the alert still pending) fails and KEEPS
//        the mark: start it again later, from step 4. Otherwise the mark is
//        removed, and the next start is a first start again.
//     That `am kill` keeps the shade and the alarms is what this procedure
//     needs of Android; it was not tried on a device when the procedure was
//     written: if the shade is empty after it while `dumpsys` showed the
//     alert at step 5, say so and do not pass the phase.
//   - refused: built as "schedule-then-observe" with
//     TIMER_ALERT_PHASE=refused, installed with `adb install -r`, with
//     `adb shell appops set $P SCHEDULE_EXACT_ALARM deny` (or a fresh
//     install, never granted), started with `adb shell am start -n
//     $P/.MainActivity`: it FAILS unless the phone refuses the exact
//     alarms, nothing is scheduled, and the line says that the phone will
//     NOT alert.
//
// THE END OF A TIMER WITH ANOTHER NOTIFICATION OF THE APPLICATION IN THE
// SHADE (decision D103 (d); the failure it checks: decision D102 (c),
// docs/step-7/trip-release-package-12.md, section 7). Android 16 silenced
// the end of a timer that had no group of its own while three cell
// reminders were in the shade; every notification of the application is
// now posted in the group of its channel, with the summary of that group
// (lib/platform/notifications/notification_groups.dart). Run on the
// INSTALLED application (a release or debug package of the commit, with
// the two grants above), not by a phase of this file, and read with
// `adb shell dumpsys notification --noredact` and `adb shell dumpsys
// vibrator_manager`. Two states, the same action, the same signs:
//   - State A, an earlier timer notification left in the shade: a timed
//     step of a checklist run to its end with the application in the
//     background, its notification NOT touched nor cleared; then a second
//     timed step started (the real sequence of a Sidewinder checklist).
//   - State B, three cell reminders in the shade: a unit whose cells are
//     inside the month before a limit, notifications allowed (the setup of
//     trip-release-package-12.md, section 7); once with reminders posted by
//     this package (a fresh install), once with reminders left in the shade
//     by the package before it, installed over (`adb install -r`), as on
//     his phone; then a timed step started.
//   - The action: the timer started, `adb shell input keyevent
//     KEYCODE_HOME` at once, then nothing until the end of the timer.
//   - The signs, at the end of the timer, in the record of the timer
//     notification (its key 2000100000 + the slot): `flags=` WITHOUT
//     SILENT (the control of section 7 had `originalFlags=AUTO_CANCEL`,
//     `flags=AUTO_CANCEL`); `groupKey=0|<P>|g:ccr-group:timer-end`, never
//     `…|g:Aggregate_AlertingSection`; `groupAlertBehavior=0`; beside it
//     the summary, key 2147483647, in the same group, with
//     `groupAlertBehavior=2` (copy its flags as the dump gives them);
//     and `mSoundNotificationKey` and `mVibrateNotificationKey` name the
//     key of the timer notification. In `dumpsys vibrator_manager`, an
//     entry of the usage ALARM at that time (`ignored_unsupported` on a
//     device with no vibrator is still the sign that it was asked).
//   - Five seconds later (Android looks at a group of the application
//     three seconds after a post: docs/step-7/k14-research.md, section 1):
//     the same record still in `g:ccr-group:timer-end`, still without
//     SILENT; the summary still there.
//   - After the timer notification is swiped away (`adb shell input swipe`
//     on it, or a touch on the notification), dump again: what is left of
//     the application in the shade, and whether its summary 2147483647 is
//     still listed. Then start the application again (`adb shell am start
//     -n $P/.MainActivity`) and dump: NO summary of the group of the
//     timers is left without a child (the start removes it), and the
//     reminders and their summary 2147483646 are as before.
//   - For each state, also the order in which the summary and the child
//     were posted (`posttimeElapsedMs` of each record), and the build of
//     the phone (`adb shell getprop ro.build.fingerprint`).
//
// THE CASCADE OF A CANCELLED SUMMARY (decision D104 (a); the review of K14,
// docs/step-7/reviews/m5/round-k14-review.md, M1). On Android the cancel of
// a group summary by its application takes every child of its group out of
// the shade and stops the sound and the vibration of the one that alerts;
// the application never cancels the key of a summary while a child of its
// group is in the shade (docs/step-7/cell-reminders.md, section 8). On the
// INSTALLED application, read with the same dumps:
//   - The notification of a first timer left in the shade (state A), a
//     second timed step started, then its timer stopped: the record of the
//     first (key 2000100000 + its slot) is STILL in the shade, in
//     `g:ccr-group:timer-end`, with the summary 2147483647 beside it.
//   - The same, then "Run again" on the second timer: the same signs; the
//     second timer runs, and at its end its notification is in the same
//     group, without SILENT.
//   - The same within two seconds of the end of the first timer, while it
//     still sounds and vibrates: the stop of the second timer does not cut
//     its alarm vibration (in `dumpsys vibrator_manager`, the ALARM entry of
//     the first ends as its pattern ends, not at the moment of the stop)
//     nor its sound.
//   - When the summary left pending by the stop rings later (at the end
//     the second timer would have had): the first notification is still in
//     the shade, nothing sounds or vibrates a second time, and `adb shell
//     dumpsys alarm` never listed two alarms for the key 2147483647.
//   - The cell reminders: three in the shade (state B) and later reminders
//     pending; one cell changed (its installation date): the reminders of
//     the other cells STAY in the shade. After the first start of this
//     package over the package before, a reminder that the package before
//     had scheduled is posted, when it rings, in `g:ccr-group:cell-age`
//     (decision D104 (b)).
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart' show Locale, SizedBox;
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/data/settings/shared_preferences_settings_store.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';
import 'package:universal_ccr_checklist/startup/database_location.dart';
import 'package:universal_ccr_checklist/startup/log_directory.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';
import 'package:universal_ccr_checklist/ui/common/timer_alerts.dart';

/// The phase of a device run; empty for the whole sequence on the fake.
const String _phase = String.fromEnvironment('TIMER_ALERT_PHASE');

/// The phases of a device run.
const List<String> _devicePhases = [
  'background',
  'schedule-then-observe',
  'refused',
];

/// TEST FIXTURE: the slot of the timer of the gate (the number of a row).
const int _slot = 1;

/// The key of the alert of the gate.
final NotificationKey _key = StartedTimerAlerts.keyOf(_slot)!;

/// TEST FIXTURE: how long a wait lasts before the test fails.
const Duration _patience = Duration(seconds: 60);

/// The texts of the alert, in English: the caller gives them (the timer part
/// of the run screen, in the language shown), from the one set of texts of
/// the alert of a timer (decision D65 (j)).
final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The body of the alert of the gate: the delay ahead, a TEST FIXTURE, in
/// the place of the duration of a step.
String _bodyOf(Duration ahead) =>
    _en.timerEndBody(_slot, _en.timerSeconds('${ahead.inSeconds}'));

TimerAlert _alertIn(Duration ahead) => TimerAlert(
  slot: _slot,
  endsAt: DateTime.now().add(ahead),
  title: _en.timerEndTitle,
  body: _bodyOf(ahead),
);

/// What a device phase prints when the phone cannot alert locked, and why
/// it fails.
const String _cannotAlert =
    'the phone must alert when locked for this phase of FIELD-44: '
    'permit the notifications and the alarms at an exact time (see the '
    'header of this file), or run the phase "refused"';

/// The check of the second start of "schedule-then-observe": the alert of
/// the gate in the shade. [shade] and [pending] are what the phone listed
/// before the start.
void _expectObserved(List<String> shade, List<int> pending) {
  final inShade = shade.any((s) => s.startsWith('${_key.value} '));
  expect(
    inShade,
    isTrue,
    reason: pending.contains(_key.value)
        ? 'the alert of the gate is still pending: start the application '
              'again after the moment that the first start printed'
        : 'the alert of the gate is not in the shade',
  );
}

/// The mark of "schedule-then-observe" in the folder of the data of
/// [location] (the installed application on a device; a temporary folder on
/// the fake): written by the first start with the moment asked, removed by
/// the second.
Future<File> _markIn(DatabaseLocation location) async {
  final data = (await location.find()).data;
  await data.create(recursive: true);
  return File('${data.path}/timer_alert_gate_moment');
}

/// What one start of "schedule-then-observe" did.
enum _Start { scheduled, observed }

/// One start of "schedule-then-observe" (see the header): with no [mark],
/// schedules the alert of the gate [ahead] of now, checks that the phone
/// alerts when locked, and writes the moment in [mark]; with the mark,
/// checks that the alert is in the shade ([shade] and [pending]: what the
/// phone listed before this start), and removes the mark unless the alert
/// is still pending (a start before the moment: start again later).
Future<_Start> _scheduleThenObserve(
  _Run run,
  File mark, {
  required Duration ahead,
  required List<String> shade,
  required List<int> pending,
}) async {
  const phase = 'schedule-then-observe';
  if (!mark.existsSync()) {
    final (alert, outcome) = await run.schedule('$phase, first start', ahead);
    await run.expectAlertsWhenLocked(outcome);
    final moment = exactMomentOf(alert.endsAt);
    mark.writeAsStringSync('${moment.millisecondsSinceEpoch}');
    debugPrint(
      'TIMER ALERT GATE: phase $phase, first start: the alert is pending for '
      'epoch ms ${moment.millisecondsSinceEpoch} '
      '(${moment.toUtc().toIso8601String()}); end the process with HOME and '
      '`am kill`, lock the phone, and start the application again after that '
      'moment, with nothing installed before it',
    );
    return _Start.scheduled;
  }
  final asked = mark.readAsStringSync().trim();
  final stillPending = pending.contains(_key.value);
  if (!stillPending) mark.deleteSync();
  debugPrint(
    'TIMER ALERT GATE: phase $phase, second start: asked epoch ms $asked, now '
    'epoch ms ${DateTime.now().millisecondsSinceEpoch}, key ${_key.value} in '
    'the shade ${shade.any((s) => s.startsWith('${_key.value} '))}, pending '
    '$stillPending, mark ${stillPending ? 'kept' : 'removed'}, reach '
    '${run.alerts.reach.value.name}',
  );
  _expectObserved(shade, pending);
  return _Start.observed;
}

/// The same phone in the next process: every call goes to [inner], and the
/// touches are those of a new process (`Notifications.touches` takes one
/// listener per process). The run on the fake only.
final class _NextProcess implements Notifications {
  _NextProcess(this.inner);

  final Notifications inner;

  @override
  Future<void> start() => inner.start();
  // The inner phone is already started, by the process before: this start
  // sets nothing again, and every alert is set again when it is asked.
  @override
  Future<List<ExactAlarmSetAgain>> setAgainAtStart() async => const [];
  @override
  Future<bool> isPermitted() => inner.isPermitted();
  @override
  Future<bool> askPermission() => inner.askPermission();
  @override
  Future<ScheduleOutcome> schedule(ScheduledNotification notification) =>
      inner.schedule(notification);
  @override
  Future<ShowOutcome> show(NotificationContent content) => inner.show(content);
  @override
  Future<void> cancel(NotificationKey key) => inner.cancel(key);
  @override
  Future<void> cancelAll() => inner.cancelAll();
  @override
  Future<ExactScheduleOutcome> scheduleExact(
    NotificationContent content,
    DateTime instant,
  ) => inner.scheduleExact(content, instant);
  @override
  Future<bool> canScheduleExact() => inner.canScheduleExact();
  @override
  Future<void> openExactAlarmSettings() => inner.openExactAlarmSettings();
  @override
  Future<List<PendingNotification>> pending() => inner.pending();
  @override
  Future<List<ShadeNotification>> active() => inner.active();
  @override
  Future<void> openSettings() => inner.openSettings();
  @override
  Stream<NotificationTouch> get touches =>
      const Stream<NotificationTouch>.empty();
}

/// What [phone] lists before a start: the keys of the timer alerts pending,
/// and those in the shade with their channel.
Future<(List<int>, List<String>)> _before(Notifications phone) async => (
  [
    for (final p in await phone.pending())
      if (StartedTimerAlerts.isTimerKey(p.key)) p.key.value,
  ],
  [
    for (final a in await phone.active())
      if (StartedTimerAlerts.isTimerKey(a.key)) '${a.key.value} ${a.channelId}',
  ],
);

/// TEST FIXTURE: folders given by the test (the run on the fake).
final class _Folders implements DatabaseLocation {
  _Folders(this.root);

  final Directory root;

  @override
  Future<DatabaseFolders> find() async => DatabaseFolders(
    data: Directory('${root.path}/data'),
    temporary: Directory('${root.path}/cache'),
  );
}

/// TEST FIXTURE: a log directory given by the test (the run on the fake).
final class _Logs implements LogDirectory {
  _Logs(this.directory);

  final Directory directory;

  @override
  Future<Directory> find() async => directory;
}

/// One start of the application on [phone].
final class _Run {
  _Run._(this.tester, this.started, this.phone);

  static Future<_Run> launch(
    WidgetTester tester,
    Notifications phone, {
    Directory? root,
  }) async {
    await tester.pumpWidget(const SizedBox.shrink());
    final SettingsStore settings = root == null
        ? SharedPreferencesSettingsStore()
        : InMemorySettingsStore();
    final started = startApplication(
      logDirectory: root == null
          ? const ApplicationSupportLogDirectory()
          : _Logs(Directory('${root.path}/logs')),
      settings: settings,
      databaseLocation: root == null
          ? const ApplicationSupportDatabaseLocation()
          : _Folders(root),
      notifications: phone,
    );
    await started.ready;
    final run = _Run._(tester, started, phone);
    await started.timerAlerts.refresh();
    return run;
  }

  final WidgetTester tester;
  final StartedApplication started;
  final Notifications phone;

  StartedTimerAlerts get alerts => started.timerAlerts;

  /// Schedules the alert of the gate [ahead] of now through the start-up,
  /// prints the line, and gives what the wiring did.
  Future<(TimerAlert, TimerAlertScheduled)> schedule(
    String phase,
    Duration ahead,
  ) async {
    final alert = _alertIn(ahead);
    final outcome = await alerts.scheduleEnd(alert);
    final pending = [
      for (final p in await phone.pending())
        if (StartedTimerAlerts.isTimerKey(p.key)) '${p.key.value} ${p.opens}',
    ];
    debugPrint(
      'TIMER ALERT GATE: phase $phase, key ${_key.value}, asked epoch ms '
      '${alert.endsAt.millisecondsSinceEpoch} '
      '(${alert.endsAt.toUtc().toIso8601String()}), scheduled epoch ms '
      '${exactMomentOf(alert.endsAt).millisecondsSinceEpoch}, now epoch ms '
      '${DateTime.now().millisecondsSinceEpoch}, exact alarms permitted '
      '${await phone.canScheduleExact()}, notifications permitted '
      '${await phone.isPermitted()}, reach ${alerts.reach.value.name}, '
      'outcome ${outcome.name}, pending timer alerts $pending',
    );
    return (alert, outcome);
  }

  /// The check of the phase "background" and of the first start of
  /// "schedule-then-observe": the phone alerts when locked, and the alert of
  /// the gate is pending, exact. FAILS on a phone that cannot alert
  /// (decision D65 (p)).
  Future<void> expectAlertsWhenLocked(TimerAlertScheduled outcome) async {
    final reach = alerts.reach.value;
    if (reach != TimerAlertReach.alertsWhenLocked) {
      debugPrint('TIMER ALERT GATE: the phone will NOT alert: ${reach.name}');
    }
    expect(reach, TimerAlertReach.alertsWhenLocked, reason: _cannotAlert);
    expect(outcome, TimerAlertScheduled.exact, reason: _cannotAlert);
    expect(
      [for (final p in await phone.pending()) p.key],
      contains(_key),
      reason: 'the alert of the gate, pending',
    );
  }

  /// The check of the phase "refused": the phone refuses the alarms at an
  /// exact time, nothing is scheduled, and the phone is said not to alert.
  Future<void> expectRefused(TimerAlertScheduled outcome) async {
    final reach = alerts.reach.value;
    expect(
      reach,
      TimerAlertReach.exactAlarmsRefused,
      reason: 'the phase "refused" runs with the exact alarms refused',
    );
    expect(outcome, TimerAlertScheduled.notScheduled);
    expect([
      for (final p in await phone.pending()) p.key,
    ], isNot(contains(_key)));
    debugPrint('TIMER ALERT GATE: the phone will NOT alert: ${reach.name}');
  }

  /// What the wiring must have done with notifications refused: nothing
  /// scheduled, and the phone said not to alert.
  Future<void> expectNotificationsRefused(TimerAlertScheduled outcome) async {
    expect(alerts.reach.value, TimerAlertReach.notificationsRefused);
    expect(outcome, TimerAlertScheduled.notScheduled);
    expect([
      for (final p in await phone.pending()) p.key,
    ], isNot(contains(_key)));
  }

  /// Polls the shade until the alert of the gate is in it, or [until].
  Future<int?> seenInTheShade(DateTime until) async {
    while (DateTime.now().isBefore(until)) {
      if ((await phone.active()).any((a) => a.key == _key)) {
        return DateTime.now().millisecondsSinceEpoch;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return null;
  }

  Future<void> stop() async {
    await started.timerAlerts.stop();
    await started.touches.stop();
    await started.reminders.stop();
    await tester.pumpWidget(const SizedBox.shrink());
    await started.data.close();
    ErrorHandlers.installed?.restore();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  if (_phase.isEmpty) {
    testWidgets('FIELD-44 on the fake phone: with notifications and exact '
        'alarms permitted, the alert of the end of a timer is scheduled '
        'exact, pending under its key, and rings into the shade once its '
        'moment has come; with exact alarms refused, or notifications '
        'refused, nothing is scheduled and the phone is said not to alert; '
        'and the checks of the device phases FAIL on a phone that cannot '
        'alert (decision D65 (p))', (tester) async {
      final root = Directory.systemTemp.createTempSync('timer_alert_gate');
      final phone = FakeNotifications(permitted: true, exactPermitted: true);
      _Run? run;
      try {
        run = await _Run.launch(tester, phone, root: root);
        expect(run.alerts.reach.value, TimerAlertReach.alertsWhenLocked);
        // TEST FIXTURE: 2 s ahead.
        const ahead = Duration(seconds: 2);
        final (alert, outcome) = await run.schedule('fake', ahead);
        await run.expectAlertsWhenLocked(outcome);
        final scheduled = phone.scheduledExact.single;
        expect(scheduled.content.key, _key);
        expect(scheduled.content.channel.id, StartedTimerAlerts.channelId);
        expect(scheduled.content.channel.usage, NotificationUsage.alarm);
        expect(scheduled.content.title, _en.timerEndTitle);
        expect(scheduled.content.body, _bodyOf(ahead));
        final moment = exactMomentOf(alert.endsAt);
        expect(scheduled.moment, moment);
        // Before its moment, the check of the second start of
        // "schedule-then-observe" fails: still pending.
        final pendingNow = [for (final p in await phone.pending()) p.key.value];
        expect(
          () => _expectObserved(const [], pendingNow),
          throwsA(isA<TestFailure>()),
        );
        while (DateTime.now().isBefore(moment)) {
          phone.fire();
          expect(phone.shown, isEmpty, reason: 'never before its moment');
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
        }
        phone.fire();
        final seen = await run.seenInTheShade(DateTime.now().add(_patience));
        expect(seen, isNotNull);
        debugPrint(
          'TIMER ALERT GATE: phase fake, key ${_key.value} in the shade at '
          'epoch ms $seen',
        );
        // Once in the shade, the check of the second start holds.
        _expectObserved([
          for (final a in await phone.active()) '${a.key.value} ${a.channelId}',
        ], const []);
        await run.alerts.cancelAll();
        expect(await phone.active(), isEmpty);

        phone.exactPermitted = false;
        await run.alerts.refresh();
        expect(run.alerts.reach.value, TimerAlertReach.exactAlarmsRefused);
        final (_, refused) = await run.schedule(
          'fake, exact alarms refused',
          ahead,
        );
        await run.expectRefused(refused);
        expect(await phone.pending(), isEmpty);
        // The checks of "background" and of the first start of
        // "schedule-then-observe" FAIL on this phone.
        await expectLater(
          run.expectAlertsWhenLocked(refused),
          throwsA(isA<TestFailure>()),
        );

        phone
          ..exactPermitted = true
          ..permitted = false;
        await run.alerts.refresh();
        expect(run.alerts.reach.value, TimerAlertReach.notificationsRefused);
        final (_, noNotifications) = await run.schedule(
          'fake, notifications refused',
          ahead,
        );
        await run.expectNotificationsRefused(noNotifications);
        expect(await phone.pending(), isEmpty);
        await expectLater(
          run.expectAlertsWhenLocked(noNotifications),
          throwsA(isA<TestFailure>()),
        );
        // And the check of "refused" fails on a phone that does not refuse
        // the exact alarms.
        await expectLater(
          run.expectRefused(noNotifications),
          throwsA(isA<TestFailure>()),
        );

        // "schedule-then-observe" (decision D93, G2 (5)): two starts of the
        // application on one phone, nothing installed between them, its
        // mark in the temporary folders; each start a new process
        // (_NextProcess), the phone read before it.
        phone
          ..permitted = true
          ..exactPermitted = true;
        await run.stop();
        run = null;
        final mark = await _markIn(_Folders(root));
        expect(mark.existsSync(), isFalse);
        Future<_Start> start() async {
          final (pending, shade) = await _before(phone);
          final next = await _Run.launch(
            tester,
            _NextProcess(phone),
            root: root,
          );
          try {
            return await _scheduleThenObserve(
              next,
              mark,
              ahead: ahead,
              shade: shade,
              pending: pending,
            );
          } finally {
            await next.stop();
          }
        }

        // A first start on a phone that cannot alert locked (the exact
        // alarms refused) FAILS and writes NO mark: the mark is written only
        // after the check of the first start (review of task G2, S2, fault
        // H; decision D95 (d)).
        phone.exactPermitted = false;
        await expectLater(start(), throwsA(isA<TestFailure>()));
        expect(mark.existsSync(), isFalse, reason: 'no mark before its check');
        phone.exactPermitted = true;
        // A second start whose alert is neither pending nor in the shade
        // (the case of decision D71 (b): the alert gone from the phone)
        // FAILS (review of task G2, S2, fault G; decision D95 (d)).
        expect(await start(), _Start.scheduled);
        expect(mark.existsSync(), isTrue);
        await phone.cancelAll();
        final (pendingNone, shadeNone) = await _before(phone);
        expect(pendingNone, isEmpty, reason: 'the alert, no longer pending');
        expect(shadeNone, isEmpty, reason: 'the alert, not in the shade');
        await expectLater(start(), throwsA(isA<TestFailure>()));
        // That start removed the mark (the alert is not pending): the next
        // start is a first start again.
        expect(mark.existsSync(), isFalse);

        // The first start schedules and writes the mark.
        expect(await start(), _Start.scheduled);
        expect(mark.existsSync(), isTrue);
        final asked = DateTime.fromMillisecondsSinceEpoch(
          int.parse(mark.readAsStringSync()),
        );
        expect(
          asked.millisecondsSinceEpoch,
          phone.scheduledExact.last.moment.millisecondsSinceEpoch,
        );
        // A start while the alert is still pending fails and keeps the mark.
        await expectLater(start(), throwsA(isA<TestFailure>()));
        expect(mark.existsSync(), isTrue);
        // The moment passes with no process of the application: the alert
        // rings into the shade.
        while (DateTime.now().isBefore(asked)) {
          phone.fire();
          expect(phone.shown, isEmpty, reason: 'never before its moment');
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 100)),
          );
        }
        phone.fire();
        expect([for (final a in await phone.active()) a.key], contains(_key));
        // The next start finds it in the shade and removes the mark: the
        // start after it is a first start again.
        expect(await start(), _Start.observed);
        expect(mark.existsSync(), isFalse);
      } finally {
        await run?.stop();
        root.deleteSync(recursive: true);
      }
    });
    return;
  }

  testWidgets('FIELD-44, phase $_phase of the device run, on the phone and in '
      'the folders of the installed application', (tester) async {
    expect(_devicePhases, contains(_phase));
    expect(defaultTargetPlatform, TargetPlatform.android);
    final phone = notificationsOfThisPlatform();
    expect(phone, isA<PluginNotifications>());
    await phone.start();
    final (pendingBefore, shadeBefore) = await _before(phone);
    debugPrint(
      'TIMER ALERT GATE: phase $_phase, before the start: now epoch ms '
      '${DateTime.now().millisecondsSinceEpoch}, pending timer alerts '
      '$pendingBefore, in the shade $shadeBefore',
    );
    final run = await _Run.launch(tester, phone);
    try {
      switch (_phase) {
        case 'background':
          // TEST FIXTURE: 45 s ahead, the time to send the application to
          // the background and to lock the phone.
          final (alert, outcome) = await run.schedule(
            _phase,
            const Duration(seconds: 45),
          );
          await run.expectAlertsWhenLocked(outcome);
          final seen = await run.seenInTheShade(
            exactMomentOf(alert.endsAt).add(const Duration(seconds: 15)),
          );
          debugPrint(
            'TIMER ALERT GATE: phase $_phase, key ${_key.value} in the '
            'shade at epoch ms $seen, asked '
            '${alert.endsAt.millisecondsSinceEpoch}',
          );
          expect(seen, isNotNull, reason: 'the alert in the shade');
          expect(
            seen! >= alert.endsAt.millisecondsSinceEpoch,
            isTrue,
            reason: 'never before the end of the timer',
          );
        case 'schedule-then-observe':
          // TEST FIXTURE: 90 s ahead, as the probe of wave 1.
          await _scheduleThenObserve(
            run,
            await _markIn(const ApplicationSupportDatabaseLocation()),
            ahead: const Duration(seconds: 90),
            shade: shadeBefore,
            pending: pendingBefore,
          );
        case 'refused':
          // TEST FIXTURE: 90 s ahead, as "schedule-then-observe".
          final (_, outcome) = await run.schedule(
            _phase,
            const Duration(seconds: 90),
          );
          await run.expectRefused(outcome);
      }
    } finally {
      await run.stop();
    }
  });
}
