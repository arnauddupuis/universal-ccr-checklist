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
// 1): "background" and "schedule" FAIL unless the phone permits both the
// notifications and the alarms at an exact time (the reach
// alertsWhenLocked), and "observe" FAILS unless the alert is in the shade.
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
//   notifications refused, the same; and the checks of the device phases
//   fail on a phone that cannot alert.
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
//   - schedule: built with `flutter build apk --debug -t
//     integration_test/timer_background_test.dart
//     --dart-define=TIMER_ALERT_PHASE=schedule`, installed with `adb
//     install`, the two grants above, then started with `adb shell am start
//     -n $P/.MainActivity` (as the probe of wave 1: `flutter test`
//     force-stops the application when it ends, and a force-stop removes its
//     alarms). It schedules the alert 90 s ahead and prints the line with the
//     moment; nothing waits. It FAILS unless the alert is pending, exact.
//   - observe: the same way, a package replace (`adb install -r`) of the
//     build with TIMER_ALERT_PHASE=observe, started AFTER the moment that
//     "schedule" printed: prints what is pending and what is in the shade,
//     read before the application starts, and FAILS unless the alert of the
//     gate is in the shade (an alert still pending fails: run it later).
//   - refused: the same way as "schedule", with `adb shell appops set $P
//     SCHEDULE_EXACT_ALARM deny` (or a fresh install, never granted): it
//     FAILS unless the phone refuses the exact alarms, nothing is scheduled,
//     and the line says that the phone will NOT alert.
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
  'schedule',
  'observe',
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

/// The check of the phase "observe": the alert of the gate in the shade.
/// [shade] and [pending] are what the phone listed before the start.
void _expectObserved(List<String> shade, List<int> pending) {
  final inShade = shade.any((s) => s.startsWith('${_key.value} '));
  expect(
    inShade,
    isTrue,
    reason: pending.contains(_key.value)
        ? 'the alert of the gate is still pending: run "observe" after the '
              'moment that "schedule" printed'
        : 'the alert of the gate is not in the shade',
  );
}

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

  /// The check of the phases "background" and "schedule": the phone alerts
  /// when locked, and the alert of the gate is pending, exact. FAILS on a
  /// phone that cannot alert (decision D65 (p)).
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
        // Before its moment, the check of "observe" fails: still pending.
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
        // Once in the shade, the check of "observe" holds.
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
        // The checks of "background" and "schedule" FAIL on this phone.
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
        await run.stop();
        run = null;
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
    final pendingBefore = [
      for (final p in await phone.pending())
        if (StartedTimerAlerts.isTimerKey(p.key)) p.key.value,
    ];
    final shadeBefore = [
      for (final a in await phone.active())
        if (StartedTimerAlerts.isTimerKey(a.key))
          '${a.key.value} ${a.channelId}',
    ];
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
        case 'schedule':
          // TEST FIXTURE: 90 s ahead, as the probe of wave 1.
          final (_, outcome) = await run.schedule(
            _phase,
            const Duration(seconds: 90),
          );
          await run.expectAlertsWhenLocked(outcome);
        case 'observe':
          debugPrint(
            'TIMER ALERT GATE: phase observe, key ${_key.value} in the shade '
            '${shadeBefore.any((s) => s.startsWith('${_key.value} '))}, '
            'pending ${pendingBefore.contains(_key.value)}, reach '
            '${run.alerts.reach.value.name}',
          );
          _expectObserved(shadeBefore, pendingBefore);
        case 'refused':
          // TEST FIXTURE: 90 s ahead, as "schedule".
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
