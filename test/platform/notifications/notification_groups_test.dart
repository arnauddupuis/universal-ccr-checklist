// What the adapter of the plugin hands to flutter_local_notifications for a
// notification of each channel of the application (decision D103 (b) and
// (d); docs/step-7/k14-research.md), read without a phone through
// PluginNotifications.detailsOf, field by field.
//
// FIELD-42. REQUIREMENTS.md, line 92, "End of a timer": "the application
// shows it, vibrates and plays a sound… The phone also alerts when the
// application is in the background or the phone is locked." Android 16
// silenced the end of a timer that had no group of its own while another
// notification of the application was in the shade (decision D102 (c),
// D103 (a)); what the phone does with these details is seen on a device
// only (integration_test/timer_background_test.dart, its header).
//
// The fields of today are PINNED here, as they were before the round K14,
// from the code of lib/platform/notifications/plugin_notifications.dart at
// a315f81: a child keeps every one of them.
import 'dart:ui' show Locale;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminder_facts.dart';
import 'package:universal_ccr_checklist/startup/cell_reminder_texts.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';

import '../../support/app_fixtures.dart' show RecordingLog;

/// Every field of [d], by the name of the plugin (notification_details.dart
/// of flutter_local_notifications 23.0.4, lines 169 to 460).
Map<String, Object?> fieldsOf(AndroidNotificationDetails d) => {
  'icon': d.icon,
  'channelId': d.channelId,
  'channelName': d.channelName,
  'channelDescription': d.channelDescription,
  'channelShowBadge': d.channelShowBadge,
  'importance': d.importance,
  'channelBypassDnd': d.channelBypassDnd,
  'priority': d.priority,
  'playSound': d.playSound,
  'sound': d.sound,
  'enableVibration': d.enableVibration,
  'enableLights': d.enableLights,
  'vibrationPattern': d.vibrationPattern,
  'styleInformation': d.styleInformation,
  'groupKey': d.groupKey,
  'setAsGroupSummary': d.setAsGroupSummary,
  'groupAlertBehavior': d.groupAlertBehavior,
  'autoCancel': d.autoCancel,
  'ongoing': d.ongoing,
  'requestPromotedOngoing': d.requestPromotedOngoing,
  'shortCriticalText': d.shortCriticalText,
  'silent': d.silent,
  'color': d.color,
  'largeIcon': d.largeIcon,
  'onlyAlertOnce': d.onlyAlertOnce,
  'showWhen': d.showWhen,
  'when': d.when,
  'usesChronometer': d.usesChronometer,
  'chronometerCountDown': d.chronometerCountDown,
  'showProgress': d.showProgress,
  'maxProgress': d.maxProgress,
  'progress': d.progress,
  'indeterminate': d.indeterminate,
  'ledColor': d.ledColor,
  'ledOnMs': d.ledOnMs,
  'ledOffMs': d.ledOffMs,
  'ticker': d.ticker,
  'channelAction': d.channelAction,
  'visibility': d.visibility,
  'timeoutAfter': d.timeoutAfter,
  'category': d.category,
  'fullScreenIntent': d.fullScreenIntent,
  'shortcutId': d.shortcutId,
  'additionalFlags': d.additionalFlags,
  'actions': d.actions,
  'subText': d.subText,
  'tag': d.tag,
  'colorized': d.colorized,
  'number': d.number,
  'audioAttributesUsage': d.audioAttributesUsage,
  'dismissIsolate': d.dismissIsolate,
};

/// The fields of a notification of [channel] as the adapter gave them
/// BEFORE the round K14, but its group: the same for every field the
/// plugin has.
Map<String, Object?> before(NotificationChannel channel) {
  final alarm = channel.usage == NotificationUsage.alarm;
  return {
    'icon': null,
    'channelId': channel.id,
    'channelName': channel.name,
    'channelDescription': channel.description,
    'channelShowBadge': true,
    'importance': alarm ? Importance.high : Importance.defaultImportance,
    'channelBypassDnd': false,
    'priority': alarm ? Priority.high : Priority.defaultPriority,
    'playSound': true,
    'sound': null,
    'enableVibration': true,
    'enableLights': false,
    'vibrationPattern': null,
    'styleInformation': null,
    'autoCancel': true,
    'ongoing': false,
    'requestPromotedOngoing': false,
    'shortCriticalText': null,
    'silent': false,
    'color': null,
    'largeIcon': null,
    'onlyAlertOnce': false,
    'showWhen': true,
    'when': null,
    'usesChronometer': false,
    'chronometerCountDown': false,
    'showProgress': false,
    'maxProgress': 0,
    'progress': 0,
    'indeterminate': false,
    'ledColor': null,
    'ledOnMs': null,
    'ledOffMs': null,
    'ticker': null,
    'channelAction': AndroidNotificationChannelAction.createIfNotExists,
    'visibility': null,
    'timeoutAfter': null,
    'category': alarm ? AndroidNotificationCategory.alarm : null,
    'fullScreenIntent': false,
    'shortcutId': null,
    'additionalFlags': null,
    'actions': null,
    'subText': null,
    'tag': null,
    'colorized': false,
    'number': null,
    'audioAttributesUsage': alarm
        ? AudioAttributesUsage.alarm
        : AudioAttributesUsage.notification,
    'dismissIsolate': null,
  };
}

const _groupFields = {'groupKey', 'setAsGroupSummary', 'groupAlertBehavior'};

Map<String, Object?> withoutGroup(Map<String, Object?> fields) => {
  for (final MapEntry(:key, :value) in fields.entries)
    if (!_groupFields.contains(key)) key: value,
};

/// The two channels of the application, in English: the ends of the
/// timers and the cell reminders.
({NotificationChannel timer, NotificationChannel reminders}) shippedChannels() {
  final alerts = StartedTimerAlerts(
    notifications: FakeNotifications(),
    touches: const Stream.empty(),
    runInProgress: () async => null,
    log: RecordingLog(),
    language: () => const Locale('en'),
  );
  addTearDown(alerts.stop);
  return (
    timer: alerts.channel,
    reminders: cellAgeChannel(
      CellReminderTextsOf(lookupAppLocalizations(const Locale('en'))),
    ),
  );
}

void main() {
  group('a child of each channel of the application', () {
    test('the channels are the two of the application: the ends of the '
        'timers (alarm usage, high importance) and the cell reminders', () {
      final c = shippedChannels();
      expect(c.timer.id, StartedTimerAlerts.channelId);
      expect(c.timer.usage, NotificationUsage.alarm);
      expect(c.timer.importance, NotificationImportance.high);
      expect(c.reminders.id, cellAgeChannelId);
      expect(c.reminders.usage, NotificationUsage.notification);
      expect(c.reminders.importance, cellAgeImportance);
    });

    test('FIELD-42: every field but the group is what it was before the '
        'round K14, field by field', () {
      final c = shippedChannels();
      for (final channel in [c.timer, c.reminders]) {
        final fields = fieldsOf(
          PluginNotifications.detailsOf(channel).android!,
        );
        expect(fields.keys.toSet(), {...before(channel).keys, ..._groupFields});
        expect(withoutGroup(fields), before(channel), reason: channel.id);
        // Before the round: no group, and the defaults of the plugin.
        expect(fields['groupKey'], isNull, reason: channel.id);
        expect(fields['setAsGroupSummary'], isFalse, reason: channel.id);
        expect(
          fields['groupAlertBehavior'],
          GroupAlertBehavior.all,
          reason: channel.id,
        );
      }
    });
  });
}
