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
/// value is kept between 1 and [maximum]. No two notifications share one
/// because the caller takes the number from a row that holds one
/// notification, under a primary key (the table of decision D40 (a) that
/// remembers which cell notifications were scheduled or shown). A second
/// notification scheduled under a key that is pending replaces the first.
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

  /// The largest key: the largest 32-bit signed integer, the largest
  /// identifier of a notification on Android.
  static const int maximum = 0x7FFFFFFF;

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

/// A channel of notifications: on Android, what the diver can turn off or
/// make quiet in the settings of the phone (uiux R6.15: "One channel per
/// kind of notification").
///
/// Android creates the channel the first time a notification uses it, and
/// keeps its name and importance from then on. Every channel has the
/// default importance of the plugin (Android's "default", which Android's
/// own table gives to task reminders: uiux R6.15).
@immutable
final class NotificationChannel {
  /// A channel; [id] is never shown, [name] and [description] are.
  const NotificationChannel({
    required this.id,
    required this.name,
    required this.description,
  });

  /// The identifier of the channel. Never change it once shipped: Android
  /// would keep the old channel and create a second one.
  final String id;

  /// The name of the channel, as the settings of the phone show it.
  final String name;

  /// What the channel is for, as the settings of the phone show it.
  final String description;

  @override
  bool operator ==(Object other) =>
      other is NotificationChannel &&
      other.id == id &&
      other.name == name &&
      other.description == description;

  @override
  int get hashCode => Object.hash(id, name, description);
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

  /// The time of that day, in the time zone of the phone when it is
  /// scheduled.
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

/// The notifications of the phone.
///
/// [start] comes first; every other method throws a [StateError] before it.
/// Nothing here needs the permission to post notifications: on Android a
/// notification is scheduled without it, and is simply not shown when its
/// moment comes (docs/step-5/research/build-test.md, 3.1). The application
/// works without it (uiux R6.13).
abstract interface class Notifications {
  /// Prepares the notifications: the time zone of the phone, the plugin,
  /// and the touch that started the application, if one did, which
  /// [touches] then gives first. Calling it again does nothing.
  Future<void> start();

  /// Whether the phone lets the application post notifications now.
  Future<bool> isPermitted();

  /// Asks the diver, through the dialog of the phone, to let the
  /// application post notifications; true when it may. The caller explains
  /// first and asks only from an action of the diver (uiux R6.12; decision
  /// D40 (l)).
  Future<bool> askPermission();

  /// Schedules [notification] on its day at its time, inexact but shown
  /// also while the phone is idle (docs/step-5/research/build-test.md,
  /// Recommendation 3). It replaces a pending notification of the same key.
  /// When its moment is not in the future, nothing is scheduled and the
  /// outcome says so.
  Future<ScheduleOutcome> schedule(ScheduledNotification notification);

  /// Shows [content] now. It replaces a notification of the same key.
  Future<void> show(NotificationContent content);

  /// Cancels the notification [key]: pending, it will not be shown; shown,
  /// it leaves the notification shade. Nothing happens if there is none.
  Future<void> cancel(NotificationKey key);

  /// Cancels every notification of the application, pending or shown.
  Future<void> cancelAll();

  /// The notifications that are scheduled and not shown yet, by key.
  Future<List<PendingNotification>> pending();

  /// The notifications the diver touches, the one that started the
  /// application first. One listener only: the events that come before it
  /// listens are kept for it.
  Stream<NotificationTouch> get touches;
}
