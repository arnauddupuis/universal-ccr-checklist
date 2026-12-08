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
// - No phase (tools/check.sh, on the Linux target): the whole sequence in
//   temporary folders, on FakeNotifications: with notifications and exact
//   alarms permitted, the alert of the end of a timer scheduled a short
//   time ahead through the start-up is pending under its key, exact, and
//   rings into the shade once its moment has come; with exact alarms
//   refused nothing is scheduled and the phone is said not to alert; with
//   notifications refused, the same.
// - On a device, through the plugin, in the folders of the installed
//   application:
//   - background (run with `flutter test`): schedules the alert 45 s ahead,
//     prints the line, then waits, polling the shade, until 15 s after its
//     moment; the device tester sends the application to the background and
//     locks the phone during the wait (adb, see the report of task A). With
//     exact alarms and notifications permitted, the alert must be found in
//     the shade; otherwise nothing is scheduled and the line says why.
//   - schedule (built with `flutter build apk --debug -t` and started with
//     `am start`, as the probe of wave 1 was: `flutter test` force-stops the
//     application when it ends, and a force-stop removes its alarms):
//     schedules the alert 90 s ahead and prints the line; nothing waits.
//   - observe (the same way, a package replace, after the moment of
//     "schedule"): prints what is pending and what is in the shade, read
//     before the application starts, and asserts that the alert of the gate
//     is in the shade (or still pending, when run before its moment).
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
const List<String> _devicePhases = ['background', 'schedule', 'observe'];

/// TEST FIXTURE: the slot of the timer of the gate (the number of a row).
const int _slot = 1;

/// TEST FIXTURE: the title of the checklist in the words of the alert.
const String _checklist = 'Timer gate';

/// The key of the alert of the gate.
final NotificationKey _key = StartedTimerAlerts.keyOf(_slot)!;

/// TEST FIXTURE: how long a wait lasts before the test fails.
const Duration _patience = Duration(seconds: 60);

/// The texts of the alert, in English: the caller gives them (the timer part
/// of the run screen, in the language shown).
final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

TimerAlert _alertIn(Duration ahead) => TimerAlert(
  slot: _slot,
  endsAt: DateTime.now().add(ahead),
  title: _en.timerAlertTitle(_checklist),
  body: _en.timerAlertBody(_slot),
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

  /// What the wiring must have done, given what the phone permits.
  Future<void> expectScheduledAsPermitted(TimerAlertScheduled outcome) async {
    final pendingKeys = [for (final p in await phone.pending()) p.key];
    if (alerts.reach.value == TimerAlertReach.alertsWhenLocked) {
      expect(outcome, TimerAlertScheduled.exact);
      expect(pendingKeys, contains(_key));
    } else {
      expect(outcome, TimerAlertScheduled.notScheduled);
      expect(pendingKeys, isNot(contains(_key)));
      debugPrint(
        'TIMER ALERT GATE: the phone will NOT alert: ${alerts.reach.value.name}',
      );
    }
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
        'refused, nothing is scheduled and the phone is said not to alert', (
      tester,
    ) async {
      final root = Directory.systemTemp.createTempSync('timer_alert_gate');
      final phone = FakeNotifications(permitted: true, exactPermitted: true);
      _Run? run;
      try {
        run = await _Run.launch(tester, phone, root: root);
        expect(run.alerts.reach.value, TimerAlertReach.alertsWhenLocked);
        // TEST FIXTURE: 2 s ahead.
        final (alert, outcome) = await run.schedule(
          'fake',
          const Duration(seconds: 2),
        );
        await run.expectScheduledAsPermitted(outcome);
        final scheduled = phone.scheduledExact.single;
        expect(scheduled.content.key, _key);
        expect(scheduled.content.channel.id, StartedTimerAlerts.channelId);
        expect(scheduled.content.channel.usage, NotificationUsage.alarm);
        expect(scheduled.content.title, _en.timerAlertTitle(_checklist));
        expect(scheduled.content.body, _en.timerAlertBody(_slot));
        final moment = exactMomentOf(alert.endsAt);
        expect(scheduled.moment, moment);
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
        await run.alerts.cancelAll();
        expect(await phone.active(), isEmpty);

        phone.exactPermitted = false;
        await run.alerts.refresh();
        expect(run.alerts.reach.value, TimerAlertReach.exactAlarmsRefused);
        final (_, refused) = await run.schedule(
          'fake, exact alarms refused',
          const Duration(seconds: 2),
        );
        await run.expectScheduledAsPermitted(refused);
        expect(await phone.pending(), isEmpty);

        phone
          ..exactPermitted = true
          ..permitted = false;
        await run.alerts.refresh();
        expect(run.alerts.reach.value, TimerAlertReach.notificationsRefused);
        final (_, noNotifications) = await run.schedule(
          'fake, notifications refused',
          const Duration(seconds: 2),
        );
        await run.expectScheduledAsPermitted(noNotifications);
        expect(await phone.pending(), isEmpty);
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
          await run.expectScheduledAsPermitted(outcome);
          if (outcome == TimerAlertScheduled.exact) {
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
          }
        case 'schedule':
          // TEST FIXTURE: 90 s ahead, as the probe of wave 1.
          final (_, outcome) = await run.schedule(
            _phase,
            const Duration(seconds: 90),
          );
          await run.expectScheduledAsPermitted(outcome);
        case 'observe':
          expect(
            shadeBefore.any((s) => s.startsWith('${_key.value} ')) ||
                pendingBefore.contains(_key.value),
            isTrue,
            reason: 'the alert of the gate, in the shade or pending',
          );
          debugPrint(
            'TIMER ALERT GATE: phase observe, key ${_key.value} in the shade '
            '${shadeBefore.any((s) => s.startsWith('${_key.value} '))}, '
            'pending ${pendingBefore.contains(_key.value)}, reach '
            '${run.alerts.reach.value.name}',
          );
      }
    } finally {
      await run.stop();
    }
  });
}
