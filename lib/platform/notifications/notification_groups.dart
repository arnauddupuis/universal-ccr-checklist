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

/// The groups of the notifications of the application (decision D103 (b);
/// docs/step-7/k14-research.md).
///
/// Android 16 puts the notifications of an application that have no group
/// of their own into an automatic group as soon as the application has two
/// of them, or once the automatic summary exists, and in the branch
/// `android16-release` it flags each one it groups that way silent BEFORE
/// its sound and its vibration are decided (k14-research.md, "What the
/// sources say, in ten lines", 1 to 5: `GroupHelper.java` lines 251 to 260
/// and 628, `NotificationManagerService.java` lines 7455 to 7467 and 9832
/// to 9885, `NotificationAttentionHelper.java` lines 675 to 680). A
/// notification posted in a group that the application gives never takes
/// that path; it is looked at three seconds after its post only, and then
/// only when it is a child without a summary or a summary without children
/// (point 8: `GroupHelper.java` lines 256 to 259 and 827 to 860).
///
/// So every notification of the application is posted in the group of its
/// channel ([NotificationGroup]), with the summary of that group: the child
/// keeps the group alert behaviour "all" (it sounds and vibrates as
/// before), the summary has the behaviour "children" (it never sounds nor
/// vibrates, and that is decided before the limit of one alert per second:
/// k14-research.md, section 2, the order of the checks, and section 3).
///
/// This file is pure Dart: which summary a group needs, from what is
/// pending and shown ([planSummary]), and what the adapter of the plugin
/// writes in the payload of a notification so that it can read the group
/// of a pending notification again ([NotificationPayload]): the plugin
/// gives back the identifier, the title, the text and the payload of a
/// pending notification only (`PendingNotificationRequest` of
/// flutter_local_notifications_platform_interface 13.0.0, types.dart lines
/// 17 to 37; `pendingNotificationRequests` of
/// FlutterLocalNotificationsPlugin.java 23.0.4, lines 1775 to 1789).
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'notifications.dart';

/// The group of the notifications of one channel, and the key of its
/// summary.
///
/// One group per channel: the ends of the timers in one, the cell reminders
/// in another (decision D103 (b)); the channels of the ends of the timers
/// that differ only by their sound or their vibration share one group, the
/// group of `timer-end` ([NotificationChannel.groupId]; decision D117 (b)).
/// [channelId] is the id that names the group.
@immutable
final class NotificationGroup {
  const NotificationGroup._(this.channelId, this.summaryKey);

  /// The group of the channel [channelId].
  factory NotificationGroup.ofChannelId(String channelId) =>
      NotificationGroup._(channelId, _summaryKeyOf(channelId));

  /// The group of [channel]: the group of its [NotificationChannel.groupId]
  /// when it has one (the channels of the ends of the timers share the group
  /// of `timer-end`: decision D117 (b)), else of its own id.
  factory NotificationGroup.of(NotificationChannel channel) =>
      NotificationGroup.ofChannelId(channel.groupId ?? channel.id);

  /// The group whose [key] is [groupKey], or null when [groupKey] is not
  /// the key of a group of ours (null, or a group that Android made, such
  /// as `…|g:Aggregate_AlertingSection`).
  static NotificationGroup? fromKey(String? groupKey) {
    if (groupKey == null || !groupKey.startsWith(keyPrefix)) return null;
    return NotificationGroup.ofChannelId(groupKey.substring(keyPrefix.length));
  }

  /// What the key of every group of the application starts with.
  static const String keyPrefix = 'ccr-group:';

  /// The smallest key of a summary. Every key from this one to
  /// [NotificationKey.maximum] is kept for the summaries of the groups:
  /// above the alerts of the end of a timer (2,000,100,001 to 2,000,199,999,
  /// `StartedTimerAlerts.keyBase` + slot) and above the rows of the table
  /// of the cell notifications (1 to 1,999,999,999), so a summary never
  /// meets the key of a child; no caller gives a key of this range.
  static const int summariesMinimum = 2100000000;

  /// The keys of the summaries of the two channels of the application: the
  /// largest key for the ends of the timers (`timer-end`, the channel id of
  /// `StartedTimerAlerts` in lib/startup/timer_alerts_wiring.dart), the one
  /// below it for the cell reminders (`cell-age`, `cellAgeChannelId` of
  /// lib/reminders/cell_reminder_facts.dart). A test holds that these are
  /// the ids of the two channels.
  static const Map<String, int> shippedSummaryKeys = {
    'timer-end': NotificationKey.maximum,
    'cell-age': NotificationKey.maximum - 1,
  };

  /// The summary key of a channel that [shippedSummaryKeys] does not name
  /// (the channels of the tests): a number of the range of the summaries
  /// below the two shipped ones, from the id of the channel by FNV-1a.
  static NotificationKey _summaryKeyOf(String channelId) {
    final shipped = shippedSummaryKeys[channelId];
    if (shipped != null) return NotificationKey(shipped);
    var hash = 0x811C9DC5;
    for (final unit in channelId.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xFFFFFFFF;
    }
    const span = NotificationKey.maximum - 2 - summariesMinimum + 1;
    return NotificationKey(summariesMinimum + hash % span);
  }

  /// Whether [key] is the key of a summary (it is in the range kept for
  /// them).
  static bool isSummaryKey(NotificationKey key) =>
      key.value >= summariesMinimum;

  /// The id of the channel of the group.
  final String channelId;

  /// The key of the group, as Android is given it
  /// (`NotificationCompat.Builder.setGroup`).
  String get key => '$keyPrefix$channelId';

  /// The key of the summary of the group.
  final NotificationKey summaryKey;

  @override
  bool operator ==(Object other) =>
      other is NotificationGroup && other.channelId == channelId;

  @override
  int get hashCode => channelId.hashCode;

  @override
  String toString() => 'NotificationGroup($key, ${summaryKey.value})';
}

/// A moment at which a notification of a group is scheduled.
@immutable
final class GroupMoment {
  /// The moment [instant], [exact] or not.
  const GroupMoment(this.instant, {required this.exact});

  /// The instant, in UTC.
  final DateTime instant;

  /// Whether it is scheduled in an exact mode ([Notifications.scheduleExact])
  /// or not ([Notifications.schedule]).
  final bool exact;

  @override
  bool operator ==(Object other) =>
      other is GroupMoment &&
      other.instant.isAtSameMomentAs(instant) &&
      other.exact == exact;

  @override
  int get hashCode => Object.hash(instant.microsecondsSinceEpoch, exact);

  @override
  String toString() =>
      'GroupMoment(${instant.toUtc().toIso8601String()}, exact: $exact)';
}

/// What is pending and shown of one group.
@immutable
final class GroupState {
  /// The state of a group.
  const GroupState({
    required this.shownChildren,
    required this.summaryShown,
    required this.pendingChildren,
    required this.pendingSummary,
  });

  /// How many children of the group are in the notification shade.
  final int shownChildren;

  /// Whether its summary is in the notification shade.
  final bool summaryShown;

  /// The moments of its children that are pending.
  final List<GroupMoment> pendingChildren;

  /// The moment of its summary, when it is pending.
  final GroupMoment? pendingSummary;
}

/// What to do with the summary of a group, in this order: [cancel] it
/// (pending and shown: on Android both are the one key of the summary, and
/// the plugin's cancel removes both: `cancelNotification` of
/// FlutterLocalNotificationsPlugin.java 23.0.4, lines 2013 to 2025), then
/// [show] it, then [schedule] it.
///
/// [cancel] is asked only when no child of the group is in the shade nor
/// due ([isDue]), and never with [show]: on Android the cancel of a summary
/// by its application takes every child of its group out of the shade, and
/// stops the sound and the vibration of the one that alerts (decision D104
/// (a); the review of K14, M1: NotificationManagerService.java of
/// `android16-release`, lines 9487 to 9493, 11436 to 11466 and 10924), the
/// children still enqueued included (decision D105; the review of K14b,
/// S-A: lines 11446 to 11451).
@immutable
final class SummaryPlan {
  /// A plan.
  const SummaryPlan({this.cancel = false, this.show = false, this.schedule});

  /// Nothing to do.
  static const SummaryPlan none = SummaryPlan();

  /// Remove the summary, pending and shown.
  final bool cancel;

  /// Post the summary now.
  final bool show;

  /// Schedule the summary at this moment.
  final GroupMoment? schedule;

  /// Whether there is nothing to do.
  bool get isEmpty => !cancel && !show && schedule == null;

  @override
  bool operator ==(Object other) =>
      other is SummaryPlan &&
      other.cancel == cancel &&
      other.show == show &&
      other.schedule == schedule;

  @override
  int get hashCode => Object.hash(cancel, show, schedule);

  @override
  String toString() =>
      'SummaryPlan(cancel: $cancel, show: $show, schedule: $schedule)';
}

/// How far from "now", before it and after it, the moment of a pending
/// child makes it DUE ([isDue]): while a child is due, the key of the
/// summary of its group is not cancelled ([planSummary]; decision D105).
///
/// NOT SOURCED, and so chosen wide: how far apart Android delivers the two
/// alarms of one moment (the summary's and the child's), how late it may
/// deliver an exact alarm, how long the receiver of the plugin takes to
/// post (it may have to start the process first), and how far the clock of
/// the application and the clock of the alarms may differ. None is in
/// docs/step-7/k14-research.md, the reviews of K14 and K14b, or the source
/// of the plugin; the device reads the spacing of the two posts
/// (`posttimeElapsedMs`; the review of K14b, "FOR THE DEVICE TESTER", item
/// 7). Thirty seconds is well above the "milliseconds" that the review of
/// K14b gives for the window of the race, on both sides: after "now" for a
/// child whose alarm is about to ring, before "now" for one that rings a
/// little late. What a wide margin costs is small: a summary alone in the
/// shade, muted by its behaviour "children", stays until the next tidy
/// after the margin. It is bounded so that a child left pending long after
/// its moment (an alarm that never rang: its entry stays in the storage of
/// the plugin) does not keep a summary alone in the shade for ever.
const Duration dueMargin = Duration(seconds: 30);

/// Whether the pending child at [moment] is due at [now]: its moment is
/// neither before [now] by more than [dueMargin] nor after it by more.
bool isDue(GroupMoment moment, DateTime now) =>
    !moment.instant.isBefore(now.subtract(dueMargin)) &&
    !moment.instant.isAfter(now.add(dueMargin));

/// What to do with the summary of a group in [state], at [now]:
///
/// - it is in the shade while a child of the group is, and only then (a
///   summary without children is moved into the automatic group of
///   Android three seconds after its post: k14-research.md, section 1,
///   "Scenario 2");
/// - it is pending, at the earliest moment after [now] of the pending
///   children of the group, in the exact mode when a child of that moment
///   is exact, while such a child is pending. The summary has one key, and
///   the plugin keeps one schedule under a key (a second replaces the
///   first), so it cannot be pending at each moment of the children: it is
///   scheduled at the earliest, and once it is shown it stays while a child
///   is shown;
/// - its key is never cancelled while a child of the group is in the shade
///   (decision D104 (a); see [SummaryPlan]): a pending summary is MOVED by
///   scheduling it again under its key (the plugin replaces the entry of
///   that id, `saveScheduledNotification` of FlutterLocalNotificationsPlugin
///   .java 23.0.4, lines 898 to 910, and the alarm keeps its request code,
///   the id, with `FLAG_UPDATE_CURRENT`: `getBroadcastPendingIntent`, lines
///   748 to 754, called by `zonedScheduleNotification`, line 676); a
///   pending summary that no pending child needs any more is LEFT to ring
///   while a child is in the shade (it posts the summary again, muted by
///   its behaviour "children"), and the next tidy without a child in the
///   shade removes it; a summary, pending or shown, is cancelled only when
///   no child of the group is in the shade;
/// - nor while a child of the group is DUE ([isDue]: pending at a moment
///   within [dueMargin] of [now], before or after it; decision D105): the
///   summary and the child of one moment are two alarms, and the summary
///   may be in the shade already while the alarm of the child is being
///   delivered. The plugin still lists a child as pending while its
///   receiver posts it (ScheduledNotificationReceiver.java 23.0.4, line 61
///   posts, line 62 then takes it out of the storage:
///   `scheduleNextNotification`, FlutterLocalNotificationsPlugin.java line
///   268), and a cancel of the summary at that instant would take that
///   child out with it, also while Android still holds it enqueued (the
///   review of K14b, S-A: NotificationManagerService.java of
///   `android16-release`, lines 11446 to 11451). So the key is left alone
///   (a pending summary is still moved under it when a child needs it), and
///   the next tidy once no child is due nor shown removes the summary.
///
/// The summary and the children of one moment are given to Android as two
/// alarms: in which order they come is not in the sources (see
/// docs/step-7/cell-reminders.md, section 8).
SummaryPlan planSummary(GroupState state, DateTime now) {
  final wantShown = state.shownChildren > 0;
  GroupMoment? wantPending;
  for (final child in state.pendingChildren) {
    if (!child.instant.isAfter(now)) continue;
    final earliest = wantPending;
    if (earliest == null || child.instant.isBefore(earliest.instant)) {
      wantPending = child;
    } else if (child.instant.isAtSameMomentAs(earliest.instant) &&
        child.exact &&
        !earliest.exact) {
      wantPending = child;
    }
  }
  final pending = state.pendingSummary;
  // A summary whose moment has come and that has not rung yet (an alarm
  // is late, or rings now) is left as it is while a child of that moment
  // is pending too: they ring together; nothing can be scheduled at a
  // moment that has passed.
  final pendingRight =
      pending == wantPending ||
      (pending != null &&
          !pending.instant.isAfter(now) &&
          state.pendingChildren.contains(pending));
  if (wantShown) {
    // A child is in the shade: the key of the summary is not cancelled.
    // Moved under its key when a pending child needs it at another moment;
    // left as it is when none does.
    return SummaryPlan(
      show: !state.summaryShown,
      schedule: pendingRight ? null : wantPending,
    );
  }
  // A child whose alarm rings now, or is about to, or is a little late:
  // the key of the summary is not cancelled (decision D105).
  if (state.pendingChildren.any((child) => isDue(child, now))) {
    return SummaryPlan(schedule: pendingRight ? null : wantPending);
  }
  // No child in the shade, none due: the key may be cancelled.
  if (state.summaryShown || (!pendingRight && wantPending == null)) {
    return SummaryPlan(cancel: true, schedule: wantPending);
  }
  return SummaryPlan(schedule: pendingRight ? null : wantPending);
}

/// What the adapter of the plugin writes in the payload of a notification:
/// what a touch on it opens, and for a notification of a group, its group,
/// its channel, whether it is the summary, and the moment it is scheduled
/// at. A payload written before this round (what a touch opens, nothing
/// else) is read as it was.
@immutable
final class NotificationPayload {
  /// A payload.
  const NotificationPayload({
    required this.opens,
    this.channel,
    this.summary = false,
    this.moment,
  });

  /// What a touch on the notification opens ([NotificationContent.opens]);
  /// empty for a summary.
  final String opens;

  /// The channel of the notification, and so its group; null for a payload
  /// written before this round.
  final NotificationChannel? channel;

  /// Whether the notification is the summary of its group.
  final bool summary;

  /// The moment it is scheduled at; null for a notification shown at once.
  final GroupMoment? moment;

  /// The group of the notification, or null.
  NotificationGroup? get group {
    final c = channel;
    return c == null ? null : NotificationGroup.of(c);
  }

  /// What a payload of this version starts with: a character that no
  /// "opens" of the application starts with.
  static const String mark = '\u0001ccr1';

  /// The text given to the plugin.
  String encode() {
    final c = channel;
    if (c == null) return opens;
    final m = moment;
    return mark +
        jsonEncode({
          'o': opens,
          'c': {
            'id': c.id,
            'name': c.name,
            'description': c.description,
            'importance': c.importance.name,
            'usage': c.usage.name,
            // Written only when they differ from what every channel had
            // before decision D117, so that a payload of a channel of before
            // is written as it was.
            if (!c.sound) 'sound': false,
            if (!c.vibration) 'vibration': false,
            if (c.groupId case final String g) 'group': g,
          },
          if (summary) 's': true,
          if (m != null) 'm': m.instant.toUtc().millisecondsSinceEpoch,
          if (m != null && m.exact) 'x': true,
        });
  }

  /// The payload that [text] holds: one written before this round, or one
  /// that cannot be read, is what a touch opens and nothing else.
  static NotificationPayload decode(String? text) {
    if (text == null) return const NotificationPayload(opens: '');
    if (!text.startsWith(mark)) return NotificationPayload(opens: text);
    try {
      final map =
          jsonDecode(text.substring(mark.length)) as Map<String, Object?>;
      final c = map['c']! as Map<String, Object?>;
      final ms = map['m'] as int?;
      return NotificationPayload(
        opens: map['o']! as String,
        channel: NotificationChannel(
          id: c['id']! as String,
          name: c['name']! as String,
          description: c['description']! as String,
          importance: NotificationImportance.values.byName(
            c['importance']! as String,
          ),
          usage: NotificationUsage.values.byName(c['usage']! as String),
          sound: c['sound'] as bool? ?? true,
          vibration: c['vibration'] as bool? ?? true,
          groupId: c['group'] as String?,
        ),
        summary: map['s'] == true,
        moment: ms == null
            ? null
            : GroupMoment(
                DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
                exact: map['x'] == true,
              ),
      );
    } catch (_) {
      return NotificationPayload(opens: text);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationPayload &&
      other.opens == opens &&
      other.channel == channel &&
      other.summary == summary &&
      other.moment == moment;

  @override
  int get hashCode => Object.hash(opens, channel, summary, moment);
}
