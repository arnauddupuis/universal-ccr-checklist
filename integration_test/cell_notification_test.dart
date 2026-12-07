// The device test of the gate of milestone M4 (docs/step-7/gates.md:
// "Device: integration_test/cell_notification_test.dart finds the
// notification pending after a start and after a restart of the device").
//
// This first form proves the plumbing only: a notification scheduled for a
// day in the future, through the notifications of this platform, is
// pending. Which notification is scheduled for which cell, and when, is
// added by the task that wires the scheduler (decision D40 (l)).
//
// On Android it goes through PluginNotifications and the plugin
// flutter_local_notifications:
//
//   flutter test integration_test/cell_notification_test.dart -d <serial>
//
// The list of pending notifications is read by the plugin from its own
// storage, not from the alarms of the system: that the alarm is set again
// after a restart is read on the device with `adb shell dumpsys alarm`,
// before the application is launched again (the steps are in the report of
// the task that made this file). For that run, the notification is left
// scheduled when the test ends:
//
//   flutter test integration_test/cell_notification_test.dart -d <serial> \
//     --no-uninstall --dart-define=CELL_NOTIFICATION_PROBE_KEEP=true
//
// and, after the restart and the reading of `dumpsys alarm`, the second
// phase schedules nothing: it finds the notification that the first phase
// kept, through the plugin's own storage:
//
//   flutter test integration_test/cell_notification_test.dart -d <serial> \
//     --dart-define=CELL_NOTIFICATION_PROBE_PHASE=after-restart
//
// tools/check.sh also runs this file on the Linux target, where the
// application has no notifications: there it goes through FakeNotifications,
// and its name says so.
//
// The key, title, body, channel, "opens", the 30 days and the 09:00 are
// invented TEST FIXTURES, not values or texts of the application.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';

/// Leaves the notification scheduled at the end, for the run through a
/// restart of the device.
const bool _keep = bool.fromEnvironment('CELL_NOTIFICATION_PROBE_KEEP');

/// The second phase of the device run: the notification kept by the first
/// phase is looked for, not scheduled again. Never set by tools/check.sh.
const bool _afterRestart =
    String.fromEnvironment('CELL_NOTIFICATION_PROBE_PHASE') == 'after-restart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a notification scheduled for a day in the future is pending: '
      'through the plugin on Android, through FakeNotifications on Linux, '
      'where the application has no notifications (with '
      'CELL_NOTIFICATION_PROBE_PHASE=after-restart, on a device only: the '
      'notification kept by the first phase, not scheduled again)', (
    tester,
  ) async {
    final onAndroid = defaultTargetPlatform == TargetPlatform.android;
    final notifications = notificationsOfThisPlatform();
    expect(
      notifications,
      onAndroid ? isA<PluginNotifications>() : isA<FakeNotifications>(),
    );
    await notifications.start();

    final key = NotificationKey(4242);
    final now = DateTime.now();
    final notification = ScheduledNotification(
      content: NotificationContent(
        key: key,
        title: 'Fixture title',
        body: 'Fixture body',
        opens: 'fixture/unit/1',
        channel: const NotificationChannel(
          id: 'fixture-probe',
          name: 'Fixture probe',
          description: 'A channel of the device test',
        ),
      ),
      day: CalendarDate.fromDateTime(
        DateTime(now.year, now.month, now.day + 30),
      ),
      time: ClockTime(9, 0),
    );

    if (!_afterRestart) {
      expect(
        await notifications.schedule(notification),
        ScheduleOutcome.scheduled,
      );
    }
    final pending = [
      for (final p in await notifications.pending())
        if (p.key == key) p,
    ];
    expect(pending, [
      PendingNotification(
        key: key,
        title: 'Fixture title',
        body: 'Fixture body',
        opens: 'fixture/unit/1',
      ),
    ]);

    // What the device run compares with `adb shell dumpsys alarm`.
    final zone = notifications is PluginNotifications
        ? notifications.timeZoneName
        : 'none (fake)';
    debugPrint(
      'CELL NOTIFICATION PROBE: key ${key.value}, '
      '${notification.day} ${notification.time} in $zone, '
      'epoch ms ${notification.localMoment.millisecondsSinceEpoch}, '
      'permitted ${await notifications.isPermitted()}, '
      'phase ${_afterRestart ? 'after restart (not scheduled again; the day '
                'and epoch above are those of today + 30, not read)' : 'schedule'}, '
      'kept ${_keep ? 'yes' : 'no'}',
    );

    if (!_keep) {
      await notifications.cancel(key);
      expect([
        for (final p in await notifications.pending()) p.key,
      ], isNot(contains(key)));
    }
  });
}
