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

/// The notifications of the phone, behind an interface of ours (plan,
/// "Technical choices": "Every plugin must support iOS and sits behind an
/// interface of ours, so that the port stays possible").
///
/// Pure Dart: no type of a plugin appears here. The application uses
/// `PluginNotifications` on Android, the only code that imports the
/// notification plugins; tests and the other targets use
/// `FakeNotifications`, which behaves the same way.
///
/// This file says HOW a notification is scheduled, shown, cancelled and
/// touched. WHICH notification is scheduled for which cell, on which day, is
/// decided elsewhere (decision D40 (l)); every text a diver reads (title,
/// body, the name and description of a channel) is given by the caller.
library;

import 'package:flutter/foundation.dart';

import '../../core/dates/calendar_date.dart';
import '../../core/dates/clock_time.dart';

/// The identifier of one notification, ours.
///
/// It is the number Android gives the notification: Android wants a 32-bit
/// signed integer (`validateId` of flutter_local_notifications), so the
/// value is kept between [minimum] and [maximum]. The numbers are shared out
/// in two ranges (decision D41 (f)):
///
/// - [minimum] to [rowsMaximum] (1 to 1,999,999,999) are the rows of the
///   table that remembers the cell notifications (decision D40 (a)): the
///   number of a notification is the primary key of its row;
/// - [othersMinimum] to [maximum] (2,000,000,000 and above) are kept for
///   notifications that are not rows: the alerts of the end of a timer
///   (`StartedTimerAlerts` of lib/startup/timer_alerts_wiring.dart, from
///   [othersMinimum] + 100,001), which the scheduler of the cell reminders
///   never touches. From 2,100,000,000 (`NotificationGroup.summariesMinimum`)
///   to [maximum] the keys are the adapter's own, for the summaries of the
///   groups of the notifications (decision D103 (b)): no caller gives one,
///   and [Notifications.pending] and [Notifications.active] never list one.
///
/// Two notifications never share a number only if the caller keeps the
/// ranges and cancels what the table no longer holds: the scheduler cancels
/// every pending notification of the range of the rows that the table does
/// not hold, at each start and after an import, and cancels a number before
/// its row or its cell is deleted (decision D41 (g)). A row number can come
/// back after an import or a restore; an alarm left on the phone under it
/// would otherwise be taken for the new row's. A second notification
/// scheduled under a key that is pending replaces the first.
@immutable
final class NotificationKey implements Comparable<NotificationKey> {
  /// The key [value]; throws an [ArgumentError] when it is not between 1
  /// and [maximum].
  NotificationKey(this.value) {
    if (value < minimum || value > maximum) {
      throw ArgumentError.value(
        value,
        'value',
        'a notification key is between $minimum and $maximum',
      );
    }
  }

  /// The smallest key. Zero is left out on purpose: a key never means
  /// "nothing chosen".
  static const int minimum = 1;

  /// The largest key of the range of the rows of the table that remembers
  /// the cell notifications (decision D41 (f)).
  static const int rowsMaximum = 1999999999;

  /// The smallest key of the range of the notifications that are not rows
  /// (decision D41 (f)).
  static const int othersMinimum = 2000000000;

  /// The largest key: the largest 32-bit signed integer, the largest
  /// identifier of a notification on Android.
  static const int maximum = 0x7FFFFFFF;

  /// Whether this key is in the range of the rows of the table that
  /// remembers the cell notifications.
  bool get isRow => value <= rowsMaximum;

  /// The number of the notification.
  final int value;

  @override
  bool operator ==(Object other) =>
      other is NotificationKey && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  int compareTo(NotificationKey other) => value.compareTo(other.value);

  @override
  String toString() => 'NotificationKey($value)';
}

/// How much a channel interrupts the diver, as Android names it: the
/// importance levels that flutter_local_notifications 23.0.4 offers
/// (`Importance` of its `enums.dart`), each the Android level of the same
/// name (`NotificationManagerCompat.IMPORTANCE_*`). Which channel uses which
/// is the caller's.
enum NotificationImportance {
  /// `IMPORTANCE_UNSPECIFIED`.
  unspecified,

  /// `IMPORTANCE_NONE`.
  none,

  /// `IMPORTANCE_MIN`.
  min,

  /// `IMPORTANCE_LOW`.
  low,

  /// `IMPORTANCE_DEFAULT`, the default importance of Android.
  defaultImportance,

  /// `IMPORTANCE_HIGH`.
  high,

  /// `IMPORTANCE_MAX`.
  max,
}

/// What the sound of a channel is for, as Android's audio attributes name
/// it (`AudioAttributesUsage` of flutter_local_notifications 23.0.4): it
/// decides which volume of the phone the sound follows.
enum NotificationUsage {
  /// `USAGE_NOTIFICATION`, the default of Android: the sound and the
  /// vibration that the channel has by default (the cell reminders).
  notification,

  /// `USAGE_ALARM`: the sound follows the volume of the alarms, the
  /// notification is of the category alarm (`CATEGORY_ALARM`), and it asks
  /// for its sound and its vibration explicitly (the end of a timer;
  /// decision D61 (h), with the channel of the device probe of wave 1,
  /// docs/step-7/reviews/m5/wave-1-report-p0-device.md, section 6).
  alarm,
}

/// A channel of notifications: on Android, what the diver can turn off or
/// make quiet in the settings of the phone (uiux R6.15: "One channel per
/// kind of notification").
///
/// Android creates the channel the first time a notification uses it, and
/// keeps its name and its [importance] from then on: the importance is given
/// explicitly by the caller (decision D41 (j)), and cannot be changed by the
/// application once the channel exists on a phone. The same holds for its
/// sound, its vibration and its [usage] ("tied to the specified channel and
/// cannot be changed after the channel has been created for the first
/// time": `playSound` and `enableVibration` of AndroidNotificationDetails,
/// flutter_local_notifications 23.0.4, notification_details.dart lines 204
/// to 225): a channel that should sound or vibrate otherwise is ANOTHER
/// channel, with an id of its own (decision D117 (b), R17).
@immutable
final class NotificationChannel {
  /// A channel; [id] is never shown, [name] and [description] are.
  const NotificationChannel({
    required this.id,
    required this.name,
    required this.description,
    required this.importance,
    this.usage = NotificationUsage.notification,
    this.sound = true,
    this.vibration = true,
    this.groupId,
  });

  /// What its sound is for.
  final NotificationUsage usage;

  /// Whether the application asks the channel of [usage]
  /// [NotificationUsage.alarm] for a sound (`playSound`; true for every
  /// channel before decision D117). A channel of the usage
  /// [NotificationUsage.notification] takes the sound that Android gives it
  /// by default, whatever this says.
  final bool sound;

  /// Whether the application asks the channel of [usage]
  /// [NotificationUsage.alarm] for a vibration (`enableVibration`; true for
  /// every channel before decision D117). A channel of the usage
  /// [NotificationUsage.notification] takes the vibration that Android gives
  /// it by default, whatever this says.
  final bool vibration;

  /// The id of the group of the notifications of this channel
  /// (`NotificationGroup`), when it is not [id]: the channels of one kind of
  /// notification that differ only by their sound or their vibration share
  /// the group of the first (the ends of the timers stay in one group:
  /// decision D117 (b)). Null for the group of the channel itself.
  final String? groupId;

  /// The identifier of the channel. Never change it once shipped: Android
  /// would keep the old channel and create a second one.
  final String id;

  /// The name of the channel, as the settings of the phone show it.
  final String name;

  /// What the channel is for, as the settings of the phone show it.
  final String description;

  /// How much its notifications interrupt the diver.
  final NotificationImportance importance;

  @override
  bool operator ==(Object other) =>
      other is NotificationChannel &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.importance == importance &&
      other.usage == usage &&
      other.sound == sound &&
      other.vibration == vibration &&
      other.groupId == groupId;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    importance,
    usage,
    sound,
    vibration,
    groupId,
  );
}

/// What the settings of Android hold now for a channel of the application:
/// what the diver may have changed there since the channel was created
/// (`getNotificationChannels` of flutter_local_notifications 23.0.4,
/// FlutterLocalNotificationsPlugin.java lines 2412 to 2486; "the user can
/// always customize the channel's importance level", docs/step-7/
/// k14-research.md, line 119).
@immutable
final class NotificationChannelState {
  /// The state of a channel.
  const NotificationChannelState({
    required this.importance,
    required this.sound,
    required this.vibration,
  });

  /// Its importance now.
  final NotificationImportance importance;

  /// Whether Android holds a sound for it (`playSound` of the plugin: false
  /// when the channel's sound is null).
  final bool sound;

  /// Whether it vibrates (`enableVibration` of the plugin, Android's
  /// `NotificationChannel.shouldVibrate()`).
  final bool vibration;

  @override
  bool operator ==(Object other) =>
      other is NotificationChannelState &&
      other.importance == importance &&
      other.sound == sound &&
      other.vibration == vibration;

  @override
  int get hashCode => Object.hash(importance, sound, vibration);

  @override
  String toString() =>
      'NotificationChannelState(${importance.name}, sound: $sound, '
      'vibration: $vibration)';
}

/// The notifications of a phone that tells the state of its channels:
/// `PluginNotifications` and `FakeNotifications` are one; a caller asks it
/// when the notifications it was given are one (a double of the tests that
/// is not one is asked nothing). Beside [Notifications], whose members do
/// not change.
abstract interface class NotificationChannelStates {
  /// The state of the channel [channelId] in the settings of the phone now,
  /// or null when the phone has no such channel (Android creates a channel
  /// when the first notification of it is posted: `createNotification` of
  /// FlutterLocalNotificationsPlugin.java 23.0.4, lines 276 to 282) or does
  /// not tell. A failure of the phone is thrown.
  Future<NotificationChannelState?> channelState(String channelId);
}

/// What a notification says and what a touch on it opens.
@immutable
final class NotificationContent {
  /// The content of the notification [key].
  const NotificationContent({
    required this.key,
    required this.title,
    required this.body,
    required this.opens,
    required this.channel,
  });

  /// Its identifier.
  final NotificationKey key;

  /// Its title, in the language of the moment it is scheduled.
  final String title;

  /// Its text.
  final String body;

  /// What the application opens when the diver touches it, written by the
  /// caller and given back unchanged in [NotificationTouch.opens]
  /// (decision D40 (l): "A touch on a notification opens the unit of the
  /// cell").
  final String opens;

  /// Its channel.
  final NotificationChannel channel;

  @override
  bool operator ==(Object other) =>
      other is NotificationContent &&
      other.key == key &&
      other.title == title &&
      other.body == body &&
      other.opens == opens &&
      other.channel == channel;

  @override
  int get hashCode => Object.hash(key, title, body, opens, channel);
}

/// A notification to show on a [day], at a [time] of the phone's own time
/// zone.
@immutable
final class ScheduledNotification {
  /// The notification [content], on [day] at [time].
  const ScheduledNotification({
    required this.content,
    required this.day,
    required this.time,
  });

  /// What it says.
  final NotificationContent content;

  /// The day it is shown.
  final CalendarDate day;

  /// The time of that day, in the time zone that the phone has at the
  /// moment it is scheduled (read at each scheduling: decision D41 (k)).
  final ClockTime time;

  /// The same moment as a [DateTime] in the local time zone of this
  /// process: what "is it still in the future" is judged on.
  DateTime get localMoment =>
      DateTime(day.year, day.month, day.day, time.hour, time.minute);

  @override
  bool operator ==(Object other) =>
      other is ScheduledNotification &&
      other.content == content &&
      other.day == day &&
      other.time == time;

  @override
  int get hashCode => Object.hash(content, day, time);
}

/// A notification that is scheduled and not shown yet.
///
/// On Android the plugin reads this list from its own storage, not from the
/// alarms of the system: that a notification is pending does not prove that
/// the system holds its alarm (docs/step-7/reviews/m4/map.md, section 5).
/// The list does not give the day of the notification.
@immutable
final class PendingNotification {
  /// A pending notification.
  const PendingNotification({
    required this.key,
    required this.title,
    required this.body,
    required this.opens,
  });

  /// Its identifier.
  final NotificationKey key;

  /// Its title.
  final String? title;

  /// Its text.
  final String? body;

  /// What a touch on it opens.
  final String opens;

  @override
  bool operator ==(Object other) =>
      other is PendingNotification &&
      other.key == key &&
      other.title == title &&
      other.body == body &&
      other.opens == opens;

  @override
  int get hashCode => Object.hash(key, title, body, opens);

  @override
  String toString() => 'PendingNotification(${key.value}, $title, $opens)';
}

/// A notification of the application that is in the notification shade now
/// ([Notifications.active]).
///
/// On Android the list comes from the system (`getActiveNotifications` of
/// flutter_local_notifications 23.0.4, which calls
/// `NotificationManager.getActiveNotifications`): what Android shows, not
/// what the plugin keeps. It does not give what a touch opens (the plugin
/// returns the payload on iOS and macOS only: `ActiveNotification.payload`
/// of flutter_local_notifications_platform_interface 13.0.0).
@immutable
final class ShadeNotification {
  /// A notification in the shade.
  const ShadeNotification({
    required this.key,
    required this.channelId,
    required this.title,
    required this.body,
  });

  /// Its identifier.
  final NotificationKey key;

  /// The identifier of its channel, when the phone gives it.
  final String? channelId;

  /// Its title.
  final String? title;

  /// Its text.
  final String? body;

  @override
  bool operator ==(Object other) =>
      other is ShadeNotification &&
      other.key == key &&
      other.channelId == channelId &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(key, channelId, title, body);

  @override
  String toString() => 'ShadeNotification(${key.value}, $channelId, $title)';
}

/// The diver touched a notification.
@immutable
final class NotificationTouch {
  /// A touch on the notification [key], which opens [opens].
  const NotificationTouch({required this.key, required this.opens});

  /// The notification touched.
  final NotificationKey key;

  /// What it opens, as it was given in [NotificationContent.opens].
  final String opens;

  @override
  bool operator ==(Object other) =>
      other is NotificationTouch && other.key == key && other.opens == opens;

  @override
  int get hashCode => Object.hash(key, opens);

  @override
  String toString() => 'NotificationTouch(${key.value}, $opens)';
}

/// What became of a notification given to [Notifications.schedule].
enum ScheduleOutcome {
  /// It is pending, and will be shown on its day at its time (roughly:
  /// the alarm is inexact).
  scheduled,

  /// Its moment is not in the future: nothing was scheduled. The caller
  /// decides whether to show it at once ([Notifications.show]).
  momentPassed,
}

/// What became of a notification given to [Notifications.scheduleExact].
enum ExactScheduleOutcome {
  /// It is pending, and its alarm rings at its instant (at the whole second
  /// [exactMomentOf] gives), also while the phone is idle.
  scheduled,

  /// The phone does not let the application set alarms at an exact time:
  /// NOTHING was scheduled, and nothing else changed (a pending notification
  /// of the same key stays pending). Never an inexact alarm in its place.
  exactAlarmsRefused,

  /// Its instant is not in the future: nothing was scheduled.
  momentPassed,
}

/// The moment at which an alert asked for [instant] is scheduled: [instant]
/// in UTC, rounded UP to the whole second (the same instant when it is
/// already a whole second).
///
/// flutter_local_notifications 23.0.4 gives Android the time of a schedule
/// to the second (`TZDateTimeMapper.toMap` of tz_datetime_mapper.dart drops
/// the milliseconds), and the device probe of wave 1 saw every alarm set at
/// a whole second (`origWhen` ending in 000: an alarm asked at
/// 1796685892283 was set at 1796685892000, so it rang up to one second
/// before the instant asked; docs/step-7/reviews/m5/wave-1-report-p0-device
/// .md, "the scheduled time is cut to the whole second"). Rounded up here,
/// so that the alert never comes before the end of a timer: it comes less
/// than one second after it, plus the delay of Android (within about 0.3 s
/// in the probe). The time a test was held is never taken from an alert.
DateTime exactMomentOf(DateTime instant) {
  final utc = instant.toUtc();
  final cut = DateTime.fromMillisecondsSinceEpoch(
    utc.millisecondsSinceEpoch -
        utc.millisecondsSinceEpoch % Duration.millisecondsPerSecond,
    isUtc: true,
  );
  return cut.isAtSameMomentAs(utc) ? cut : cut.add(const Duration(seconds: 1));
}

/// How far ahead the moment of a pending exact notification must be for the
/// start of a process to set its alarm again ([Notifications.start]): one
/// whose moment is not further ahead than this (nearer, now, or passed) is
/// not touched and not listed by [Notifications.setAgainAtStart] (decision
/// D111 (a), round K17b). Ten seconds: twice the minimum delay that Android
/// gave an alarm on the cloud device, `min_futurity=+5s0ms`
/// (docs/step-7/trip-release-package-15.md, "Results to read first", 1); an
/// alarm set less than that ahead rang late whoever set it, and one still set
/// would have rung on time. That delay is not known on Arnaud's phone, hence
/// twice it.
const Duration setAgainAtStartMargin = Duration(seconds: 10);

/// A notification whose exact alarm the start of this process set again
/// ([Notifications.setAgainAtStart]): its [content], as the phone kept it,
/// and the [moment] its alarm now rings at.
@immutable
final class ExactAlarmSetAgain {
  /// The notification [content], set again at [moment].
  const ExactAlarmSetAgain({required this.content, required this.moment});

  /// What it says, what it opens and its channel.
  final NotificationContent content;

  /// When its alarm rings: the instant in UTC that it was scheduled at
  /// ([exactMomentOf] the instant first asked).
  final DateTime moment;

  @override
  bool operator ==(Object other) =>
      other is ExactAlarmSetAgain &&
      other.content == content &&
      other.moment.isAtSameMomentAs(moment);

  @override
  int get hashCode => Object.hash(content, moment.microsecondsSinceEpoch);

  @override
  String toString() =>
      'ExactAlarmSetAgain(${content.key.value}, '
      '${moment.toUtc().toIso8601String()})';
}

/// What became of a notification given to [Notifications.show].
enum ShowOutcome {
  /// It is in the notification shade.
  shown,

  /// The phone does not let the application post notifications: nothing was
  /// shown, and nothing else changed (a pending notification of the same key
  /// stays pending). The caller does not record it as shown (decision
  /// D41 (l)).
  notAllowed,
}

/// The notifications of the phone.
///
/// [start] comes first; every other method throws a [StateError] before it.
/// Scheduling needs no permission to post notifications: on Android a
/// notification is scheduled without it, and is simply not shown when its
/// moment comes (docs/step-5/research/build-test.md, 3.1), though it leaves
/// the pending list then. Showing at once says whether it could
/// ([ShowOutcome]). The application works without the permission (uiux
/// R6.13).
///
/// Every notification is posted in the group of its channel, with the
/// summary of that group, which the implementation posts, schedules and
/// removes by itself (decision D103 (b); `notification_groups.dart`): the
/// callers never see a summary, and the meaning of each method is as
/// written here.
abstract interface class Notifications {
  /// Prepares the notifications: the time zone database, the plugin, and
  /// the touch that started the application, if one did, which [touches]
  /// then gives first. Calling it again does nothing.
  ///
  /// It also SETS AGAIN, at its moment, the alarm of every notification
  /// scheduled by [scheduleExact] that the phone still lists pending with a
  /// moment further ahead than [setAgainAtStartMargin] (and the alarm of the
  /// summary of its group, by the summary's own moment), when the
  /// phone lets the application set alarms at an exact time: the list of the
  /// pending notifications is kept by the plugin, not by the alarms of the
  /// system, and after a force-stop the entry is kept while the alarm is
  /// gone (docs/step-7/cell-reminders.md, section 4); nothing in the
  /// application could tell such an entry from one whose alarm is still
  /// there. What it set again is listed by [setAgainAtStart] (decision
  /// D108 (c); round K17). One nearer than the margin is left as the phone
  /// has it and is not listed: an alarm still set rings on time, and one set
  /// again that near rings late (decision D111 (a)); whoever asks for it
  /// sets it.
  Future<void> start();

  /// The notifications whose exact alarm [start] set again in THIS process,
  /// by key, each with its content as the phone kept it and its moment: an
  /// alarm that this process knows it set. Empty when the phone refused the
  /// exact alarms at the start, or when nothing was pending. What happened
  /// to one since (a cancel, a show, its alarm that rang) is not followed
  /// here: [pending] says whether it is still pending.
  Future<List<ExactAlarmSetAgain>> setAgainAtStart();

  /// Whether the phone lets the application post notifications now.
  Future<bool> isPermitted();

  /// Asks the diver, through the dialog of the phone, to let the
  /// application post notifications; true when it may. The caller explains
  /// first and asks only from an action of the diver (uiux R6.12; decision
  /// D40 (l)).
  Future<bool> askPermission();

  /// Schedules [notification] on its day at its time, in the time zone that
  /// the phone has now (read at each call: decision D41 (k)), inexact but
  /// shown also while the phone is idle (docs/step-5/research/build-test.md,
  /// Recommendation 3). It replaces a pending notification of the same key.
  /// When its moment is not in the future, nothing is scheduled and the
  /// outcome says so.
  Future<ScheduleOutcome> schedule(ScheduledNotification notification);

  /// Schedules [content] at [instant], an instant that holds in every time
  /// zone (given to Android in UTC, never in the zone of the phone), in an
  /// EXACT mode that rings also while the phone is idle
  /// (`AndroidScheduleMode.exactAllowWhileIdle`; the device probe of wave 1
  /// saw it ring within one second, locked, in deep idle and after the
  /// application was killed from the background: docs/step-7/reviews/m5/
  /// wave-1-report-p0-device.md). For the end of a timer (decision D63 (f)).
  ///
  /// The moment is [exactMomentOf] [instant]: rounded up to the whole
  /// second, because the plugin and Android keep whole seconds only, so the
  /// notification never comes before [instant] and comes up to about one
  /// second after it. The time a test was held is never taken from it.
  ///
  /// - When the phone does not let the application set alarms at an exact
  ///   time ([canScheduleExact] false: the state of a fresh install on
  ///   Android 14 and later), NOTHING is scheduled and the outcome is
  ///   [ExactScheduleOutcome.exactAlarmsRefused]: never an inexact alarm
  ///   instead, which the probe saw about 67 seconds late.
  /// - When [instant] is not after now, nothing is scheduled and the
  ///   outcome is [ExactScheduleOutcome.momentPassed].
  /// - Otherwise it replaces a pending notification of the same key, and the
  ///   outcome is [ExactScheduleOutcome.scheduled]. Like [schedule], it needs
  ///   no permission to post notifications, and is not shown without it.
  Future<ExactScheduleOutcome> scheduleExact(
    NotificationContent content,
    DateTime instant,
  );

  /// Whether the phone lets the application set alarms at an exact time
  /// now (the permission "Alarms & reminders", SCHEDULE_EXACT_ALARM, which
  /// the diver grants and can take back in the settings of the phone).
  Future<bool> canScheduleExact();

  /// Opens the screen of the settings of the phone where the diver lets the
  /// application set alarms at an exact time ("Alarms & reminders"), and
  /// returns once the diver has come back from it, or at once when the phone
  /// already lets it. What the diver chose there is read with
  /// [canScheduleExact].
  Future<void> openExactAlarmSettings();

  /// Shows [content] now when the phone lets the application post
  /// notifications: it then replaces the pending or shown notification of
  /// the same key, and the outcome is [ShowOutcome.shown]. Otherwise nothing
  /// changes and the outcome is [ShowOutcome.notAllowed].
  Future<ShowOutcome> show(NotificationContent content);

  /// Cancels the notification [key]: pending, it will not be shown; shown,
  /// it leaves the notification shade. Nothing happens if there is none.
  Future<void> cancel(NotificationKey key);

  /// Cancels every notification of the application, pending or shown. No
  /// code of the application calls it (decision D62 (e)): the cell
  /// reminders and the timer alerts each cancel their own keys only.
  Future<void> cancelAll();

  /// The notifications that are scheduled and not shown yet, by key. Never
  /// the summary of a group, which the implementation keeps for itself
  /// (decision D103 (b)).
  Future<List<PendingNotification>> pending();

  /// The notifications of the application that are in the notification
  /// shade now, by key (decision D59 (h)), never the summary of a group
  /// (decision D103 (b)). Used by the device test of the
  /// gate of M4 only: the scheduler does not read it (docs/step-7/
  /// cell-reminders.md, section 6, point 5: "No behaviour changes for
  /// them").
  Future<List<ShadeNotification>> active();

  /// Opens the settings of the notifications of this application in the
  /// settings of the phone, where the diver allows or refuses them (uiux
  /// R6.14; decisions D44 (r), D59 (f) and (h)). Returns once the phone has
  /// been asked; what the diver chooses there is read with [isPermitted].
  Future<void> openSettings();

  /// The notifications the diver touches, the one that started the
  /// application first. One listener only: the events that come before it
  /// listens are kept for it. In the application that listener is the
  /// dispatcher of the start-up (`NotificationTouchRoutes`, decision
  /// D62 (e)), which hands each touch to the cell reminders or to the timer
  /// alerts by what it opens.
  Stream<NotificationTouch> get touches;
}
