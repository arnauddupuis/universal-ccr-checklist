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

// A reminder that the package before the groups (decision D103 (b))
// scheduled is still in the storage of the plugin, with the details of
// then: no group, and a payload that is what a touch opens, nothing else
// (the review of K14, S1). One pass of the scheduler, as the start of the
// application runs it (CellRemindersRunner of lib/ui/common/
// cell_reminders_runner.dart), schedules again every reminder still to come
// under the key of its row (ScheduleAgain of lib/reminders/
// cell_reminder_plan.dart; decision D40 (l): "Everything is scheduled again
// at each start, in the language of that moment"), and the adapter of the
// plugin writes it in the new form: its group, its marked payload, and the
// summary of the group pending with it (decision D104 (b)).
//
// The scheduler runs over a real database in a temporary folder and over
// PluginNotifications, whose two method channels are answered by a TEST
// FIXTURE modelled on FlutterLocalNotificationsPlugin.java 23.0.4 (pub
// cache): a schedule under an identifier replaces the one stored under it
// (saveScheduledNotification, lines 898 to 910), a cancel removes it
// (cancelNotification, lines 2013 to 2025), the pending list gives the
// identifier, the title, the text and the payload (lines 1775 to 1789).
// TEST FIXTURES, INVENTED: the cells, dates, texts, time zone and keys.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/platform/notifications/notification_groups.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminder_facts.dart';

import 'support.dart';

const _plugin = MethodChannel('dexterous.com/flutter/local_notifications');
const _timezone = MethodChannel('flutter_timezone');

/// The Android side of the plugin, as much of it as one pass reaches.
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

  static int _id(Object? arguments) =>
      arguments is Map ? arguments['id'] as int : arguments as int;

  Future<Object?> _handle(MethodCall call) async {
    calls.add(call);
    final args = call.arguments;
    switch (call.method) {
      case 'initialize':
        return true;
      case 'getNotificationAppLaunchDetails':
        return {'notificationLaunchedApp': false};
      case 'areNotificationsEnabled':
        return true;
      case 'zonedSchedule':
        stored[_id(args)] = args as Map<Object?, Object?>;
        return null;
      case 'cancel':
        stored.remove(_id(args));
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
        return <Object?>[];
    }
    throw MissingPluginException(call.method);
  }
}

/// The instant of a stored schedule: its local date and time in its time
/// zone (what the Java side computes from the same two values).
DateTime _instantOf(Map<Object?, Object?> stored) {
  final local = DateTime.parse(stored['scheduledDateTime']! as String);
  return tz.TZDateTime(
    tz.getLocation(stored['timeZoneName']! as String),
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute,
    local.second,
  ).toUtc();
}

void main() {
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

  test('CHK-46, REQUIREMENTS.md line 179: "The notification is sent once '
      'per cell and per limit, when the month before the limit starts." A '
      'reminder that the package before scheduled (no group, a plain '
      'payload) is replaced, at the first pass, by the same reminder under '
      'the same key in the group of the cell reminders, and the summary of '
      'that group is pending at its moment (decision D104 (b))', () async {
    // The Dart side of the plugin refuses a moment that the clock of this
    // machine finds passed (validateDateIsInTheFuture): the cell is
    // installed today, so that its reminder is to come.
    final clock = DateTime.now();
    final today = DateTime(clock.year, clock.month, clock.day, 12);
    final b = await Bench.open(today);
    await b.addCell(installed: CalendarDate.fromDateTime(today).toString());
    // The reminder that the package before scheduled: its row, and the
    // entry of the plugin of then.
    expect((await b.scheduler.run()).scheduled, 1);
    final old = b.phone.scheduled.single;
    final key = old.content.key.value;
    final side = _Side();
    final day = old.day.toString();
    final hour = old.time.hour.toString().padLeft(2, '0');
    final minute = old.time.minute.toString().padLeft(2, '0');
    side.stored[key] = {
      'id': key,
      'title': old.content.title,
      'body': old.content.body,
      'payload': old.content.opens,
      'timeZoneName': 'Europe/Paris',
      'scheduledDateTime': '${day}T$hour:$minute:00',
      'platformSpecifics': {'channelId': cellAgeChannelId},
    };

    final plugin = PluginNotifications(now: () => b.now);
    final report = await b.newScheduler(notifications: plugin).run();

    expect(report.scheduled, 1);
    expect(await b.rememberedIds(), [key]);
    final summaryKey = NotificationGroup.shippedSummaryKeys[cellAgeChannelId]!;
    expect(side.stored.keys.toSet(), {key, summaryKey});
    final child = side.stored[key]!;
    final childPayload = child['payload']! as String;
    expect(childPayload, startsWith(NotificationPayload.mark));
    final decoded = NotificationPayload.decode(childPayload);
    expect(decoded.opens, old.content.opens);
    expect(decoded.summary, isFalse);
    expect(decoded.channel?.id, cellAgeChannelId);
    final childSpecifics = child['platformSpecifics']! as Map<Object?, Object?>;
    expect(childSpecifics['groupKey'], 'ccr-group:$cellAgeChannelId');
    expect(childSpecifics['setAsGroupSummary'], isFalse);
    expect(child['scheduledDateTime'], '${day}T$hour:$minute:00');
    final summary = side.stored[summaryKey]!;
    final summarySpecifics =
        summary['platformSpecifics']! as Map<Object?, Object?>;
    expect(summarySpecifics['groupKey'], 'ccr-group:$cellAgeChannelId');
    expect(summarySpecifics['setAsGroupSummary'], isTrue);
    expect(_instantOf(summary), _instantOf(child));
    expect(
      NotificationPayload.decode(summary['payload'] as String?).summary,
      isTrue,
    );
    // Nothing was cancelled under the key of a summary.
    expect([
      for (final c in side.calls)
        if (c.method == 'cancel' &&
            NotificationGroup.isSummaryKey(
              NotificationKey(_Side._id(c.arguments)),
            ))
          c,
    ], isEmpty);
  });
}
