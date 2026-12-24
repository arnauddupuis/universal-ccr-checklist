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

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'fake_notifications.dart';
import 'notification_groups.dart';
import 'notifications.dart';

/// The [Notifications] of this platform: [PluginNotifications] on Android,
/// [FakeNotifications] everywhere else (the Linux target of the tests; iOS
/// has no adapter yet: plan, "iOS later").
Notifications notificationsOfThisPlatform() =>
    defaultTargetPlatform == TargetPlatform.android && !kIsWeb
    ? PluginNotifications()
    : FakeNotifications();

/// [Notifications] through the plugins flutter_local_notifications,
/// timezone and flutter_timezone, on Android. The only code of the
/// application that imports them.
///
/// The small icon of the notifications is a drawing of its own, one colour
/// on a transparent ground ([icon]; decision D78 (g)), and
/// `android/app/src/main/res/raw/keep.xml` keeps it in a release build
/// (README of flutter_local_notifications 23.0.4, "Release build
/// configuration"). A [NotificationKey] is the identifier the plugin gives
/// Android, unchanged; [NotificationContent.opens] is in its payload
/// ([NotificationPayload]).
///
/// **The groups (decision D103 (b); docs/step-7/k14-research.md).** Every
/// notification is posted in the group of its channel ([NotificationGroup]),
/// with the summary of that group, by the rules of [planSummary]: [show]
/// posts the summary, then the child; [schedule] and [scheduleExact]
/// schedule the summary, by the same way of scheduling, then the child; a
/// [cancel] removes or moves the summary that the children left no longer
/// need; [start] does the same for what happened while the application did
/// not run (a child swiped away, an alarm that rang). The key of a summary
/// is never cancelled while a child of its group is in the shade: on
/// Android that cancel takes every child of the group out of the shade and
/// stops the alert of the one that sounds (decision D104 (a)); nor while a
/// child of its group is due, its alarm ringing or about to (decision D105;
/// [isDue]); a pending summary is moved by a schedule under its key, and
/// one that no child needs is left to ring while a child is shown. The
/// clock of these judgements is the `now` of the constructor. Before each
/// of these the adapter reads what the plugin holds pending and what
/// Android shows, and they run one at a time. [pending] and [active] never
/// list a summary.
/// An operation on a summary that fails is let go: the child is what
/// alerts, and its own operation goes on as before.
final class PluginNotifications
    implements Notifications, NotificationChannelStates {
  /// The adapter; [now] is the clock it judges the future on.
  PluginNotifications({DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// The small icon of the notifications, by its Android name: the box with
  /// a tick of the monochrome layer of the icon of the application, in one
  /// colour on a transparent ground (`res/drawable/ic_notification.xml`).
  /// Android draws a small icon from its shape alone: the icon of the
  /// application, which has a full background, gave a plain disc (decisions
  /// D77 (c), D78 (g)).
  static const String icon = '@drawable/ic_notification';

  final DateTime Function() _now;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<NotificationTouch> _touches = StreamController();

  Future<void>? _starting;
  bool _started = false;

  /// The operations that touch the groups, one at a time.
  Future<void> _queue = Future<void>.value();

  Future<T> _oneAtATime<T>(Future<T> Function() body) {
    final result = _queue.then((_) => body());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  /// The time zone of the phone as it is now (decision D41 (k): read at
  /// each scheduling, so that a phone that changed zone is followed), or
  /// null when the time zone database does not know the name the phone
  /// gives: the moment is then computed by the local time of this process
  /// and given to Android in UTC.
  Future<tz.Location?> _phoneLocation() async {
    final phone = await FlutterTimezone.getLocalTimezone();
    try {
      return tz.getLocation(phone.identifier);
    } on tz.LocationNotFoundException {
      return null;
    }
  }

  /// The name of the time zone a notification scheduled now is scheduled
  /// in: the phone's, or UTC (`Etc/UTC`) when the database does not know it.
  Future<String> timeZoneName() async {
    _mustBeStarted();
    return (await _phoneLocation() ?? tz.UTC).name;
  }

  AndroidFlutterLocalNotificationsPlugin get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()!;

  void _mustBeStarted() {
    if (!_started) throw StateError('Notifications.start() was not called');
  }

  /// Throws an [ArgumentError] for a key kept for the summaries.
  static void _mustBeAChild(NotificationKey key) {
    if (NotificationGroup.isSummaryKey(key)) {
      throw ArgumentError.value(
        key.value,
        'key',
        'kept for the summaries of the groups',
      );
    }
  }

  @override
  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    try {
      await _prepare();
    } catch (_) {
      _starting = null; // a later start() tries again
      rethrow;
    }
  }

  Future<void> _prepare() async {
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(icon),
      ),
      onDidReceiveNotificationResponse: _touched,
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if (launch != null && launch.didNotificationLaunchApp && response != null) {
      _touched(response);
    }
    _started = true;
    await _oneAtATime(() async {
      _setAgain = List.unmodifiable(await _setExactAlarmsAgain());
      // A summary that no child needs any more: the diver swiped its child
      // away, or a notification rang and was dismissed, while the
      // application did not run.
      await _tidy(const _Change());
    });
  }

  /// What [start] set again ([setAgainAtStart]).
  List<ExactAlarmSetAgain> _setAgain = const [];

  @override
  Future<List<ExactAlarmSetAgain>> setAgainAtStart() async {
    _mustBeStarted();
    return _setAgain;
  }

  /// Sets again, at its moment, the alarm of every notification that the
  /// plugin holds pending in an exact mode with a moment further ahead than
  /// [setAgainAtStartMargin] (the moment and the channel are in its payload:
  /// [NotificationPayload]; a summary by its own moment),
  /// the summaries first, then the children, as [scheduleExact] does; and
  /// returns the children it set again. Nothing when the phone refuses the
  /// exact alarms. The plugin stores the same entry under the same
  /// identifier (`zonedScheduleNotification` then
  /// `saveScheduledNotification`, FlutterLocalNotificationsPlugin.java
  /// 23.0.4, lines 667 to 689 and 898 to 910), and the alarm keeps its
  /// request code, the identifier (`getBroadcastPendingIntent`, lines 748
  /// to 754), so an alarm still set is replaced, not doubled
  /// (docs/step-7/cell-reminders.md, section 8, from the review of K14b:
  /// `AlarmManagerService.java` of `android16-release`, line 2271). Why
  /// (decision D108 (c); docs/step-7/trip-release-package-14.md, P5b to
  /// P5f): after a force-stop the plugin keeps the entry and the alarm is
  /// gone (docs/step-7/cell-reminders.md, section 4); after a swipe from the
  /// recents the alarm is still there; after the exact alarms were taken
  /// away and given back, the process was killed and nothing was pending;
  /// the application cannot tell which. Setting them again here, as early
  /// as the process can, lets the timer alerts leave alone, later, what
  /// this process knows it set ([setAgainAtStart]). A failure of one is let
  /// go and it is not listed: whoever asks for it again sets it. One whose
  /// moment is not further ahead than the margin is not touched and not
  /// listed (decision D111 (a)): Android delays an alarm set less than about
  /// five seconds ahead (`min_futurity=+5s0ms` on the cloud device,
  /// docs/step-7/trip-release-package-15.md, "Results to read first", 1), so
  /// setting again one that was still set made it late; whoever asks for it
  /// sets it, as before round K17.
  Future<List<ExactAlarmSetAgain>> _setExactAlarmsAgain() async {
    final setAgain = <ExactAlarmSetAgain>[];
    try {
      if (!await canScheduleExact()) return setAgain;
      final now = _now();
      final requests = await _plugin.pendingNotificationRequests();
      bool summary(PendingNotificationRequest r) =>
          NotificationGroup.isSummaryKey(NotificationKey(r.id));
      final ours = [
        for (final r in requests)
          if (r.id >= NotificationKey.minimum &&
              r.id <= NotificationKey.maximum)
            r,
      ];
      for (final r in [
        ...ours.where(summary),
        ...ours.where((r) => !summary(r)),
      ]) {
        final payload = NotificationPayload.decode(r.payload);
        final channel = payload.channel;
        final at = payload.moment;
        if (channel == null || at == null || !at.exact) continue;
        // Nearer than the margin: left as the phone has it (decision
        // D111 (a)).
        if (!at.instant.isAfter(now.add(setAgainAtStartMargin))) continue;
        final isSummary = summary(r);
        try {
          await _plugin.zonedSchedule(
            id: r.id,
            scheduledDate: tz.TZDateTime.from(at.instant, tz.UTC),
            notificationDetails: isSummary
                ? summaryDetailsOf(channel)
                : detailsOf(channel),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            title: r.title,
            body: r.body,
            payload: r.payload,
          );
        } catch (_) {
          continue; // let go: not listed, so it is set again when asked
        }
        final title = r.title;
        final body = r.body;
        if (isSummary || title == null || body == null) continue;
        setAgain.add(
          ExactAlarmSetAgain(
            content: NotificationContent(
              key: NotificationKey(r.id),
              title: title,
              body: body,
              opens: payload.opens,
              channel: channel,
            ),
            moment: at.instant,
          ),
        );
      }
    } catch (_) {
      // Let go: what is not listed is set again by whoever asks for it.
    }
    return setAgain;
  }

  void _touched(NotificationResponse response) {
    final id = response.id;
    if (id == null ||
        id < NotificationKey.minimum ||
        id > NotificationKey.maximum) {
      return;
    }
    final key = NotificationKey(id);
    // A touch on a summary is no one's: the callers know their children
    // only.
    if (NotificationGroup.isSummaryKey(key)) return;
    _touches.add(
      NotificationTouch(
        key: key,
        opens: NotificationPayload.decode(response.payload).opens,
      ),
    );
  }

  @override
  Future<bool> isPermitted() async {
    _mustBeStarted();
    return await _android.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> askPermission() async {
    _mustBeStarted();
    return await _android.requestNotificationsPermission() ?? false;
  }

  /// The moment of [n] in the time zone [location] of the phone.
  static tz.TZDateTime _moment(ScheduledNotification n, tz.Location? location) {
    if (location == null) {
      return tz.TZDateTime.from(n.localMoment, tz.UTC);
    }
    return tz.TZDateTime(
      location,
      n.day.year,
      n.day.month,
      n.day.day,
      n.time.hour,
      n.time.minute,
    );
  }

  /// The importance of the plugin for [importance], level for level.
  static Importance _importanceOf(NotificationImportance importance) =>
      switch (importance) {
        NotificationImportance.unspecified => Importance.unspecified,
        NotificationImportance.none => Importance.none,
        NotificationImportance.min => Importance.min,
        NotificationImportance.low => Importance.low,
        NotificationImportance.defaultImportance =>
          Importance.defaultImportance,
        NotificationImportance.high => Importance.high,
        NotificationImportance.max => Importance.max,
      };

  /// What is handed to the plugin for a notification of [channel] that is
  /// not a summary (a child of the group of [channel]): the channel as
  /// before, in the group of the channel, with the group alert behaviour
  /// "all" (it sounds and vibrates as it did before it had a group).
  static NotificationDetails detailsOf(NotificationChannel channel) =>
      _details(channel, summary: false);

  /// What is handed to the plugin for the summary of the group of
  /// [channel]: the same channel and group, set as the summary, with the
  /// group alert behaviour "children" (it never sounds nor vibrates:
  /// k14-research.md, section 3).
  static NotificationDetails summaryDetailsOf(NotificationChannel channel) =>
      _details(channel, summary: true);

  /// The group: `groupKey`, `setAsGroupSummary` and `groupAlertBehavior`
  /// of the plugin, which its Android side applies with a group key only
  /// (`applyGrouping`, FlutterLocalNotificationsPlugin.java 23.0.4, lines
  /// 1015 to 1030). Everything else is the same for a child and for its
  /// summary, so that the channel is created alike whichever is posted
  /// first.
  static NotificationDetails _details(
    NotificationChannel channel, {
    required bool summary,
  }) {
    final group = NotificationGroup.of(channel).key;
    final behaviour = summary
        ? GroupAlertBehavior.children
        : GroupAlertBehavior.all;
    return NotificationDetails(
      android: switch (channel.usage) {
        NotificationUsage.notification => AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: _importanceOf(channel.importance),
          groupKey: group,
          setAsGroupSummary: summary,
          groupAlertBehavior: behaviour,
        ),
        // The channel of the device probe of wave 1, which played its
        // sound with USAGE_ALARM and asked for its vibration at every
        // posting, locked and in deep idle (docs/step-7/reviews/m5/
        // wave-1-report-p0-device.md, section 6). The sound and the
        // vibration are those of the channel (decision D117 (b), R17): the
        // plugin creates a channel without a sound when playSound is false
        // (`setSound(null, null)`) and without a vibration when
        // enableVibration is false (`setupNotificationChannel`,
        // FlutterLocalNotificationsPlugin.java 23.0.4, lines 1382 to 1437).
        // audioAttributesUsage reaches the channel ONLY with a sound: with
        // playSound false the plugin calls `setSound(null, null)` and the
        // channel has no audio attributes (lines 1394 to 1407), and the
        // notification itself carries none (`setSound`, lines 1054 to 1066).
        // So the channel of the vibration only vibrates with the usage
        // "notification" (read on a device: docs/step-7/trip-release-
        // package-18.md, result 5; round K19). What Android then does with
        // a channel of the alarm category that has no sound, or no
        // vibration, is NOT SOURCED: a device run says it.
        NotificationUsage.alarm => AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: _importanceOf(channel.importance),
          priority: Priority.high,
          playSound: channel.sound,
          enableVibration: channel.vibration,
          category: AndroidNotificationCategory.alarm,
          audioAttributesUsage: AudioAttributesUsage.alarm,
          groupKey: group,
          setAsGroupSummary: summary,
          groupAlertBehavior: behaviour,
        ),
      },
    );
  }

  @override
  Future<ScheduleOutcome> schedule(ScheduledNotification notification) async {
    _mustBeStarted();
    final content = notification.content;
    _mustBeAChild(content.key);
    final moment = _moment(notification, await _phoneLocation());
    if (!moment.isAfter(_now())) return ScheduleOutcome.momentPassed;
    final at = GroupMoment(moment.toUtc(), exact: false);
    return _oneAtATime(() async {
      await _tidy(_Change.pending(content, at));
      try {
        await _plugin.zonedSchedule(
          id: content.key.value,
          scheduledDate: moment,
          notificationDetails: detailsOf(content.channel),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: content.title,
          body: content.body,
          payload: _payloadOf(content, at),
        );
      } catch (_) {
        await _tidy(const _Change());
        rethrow;
      }
      return ScheduleOutcome.scheduled;
    });
  }

  /// The code of the error that the Android side of the plugin gives for a
  /// schedule in an exact mode that the phone refuses
  /// (`EXACT_ALARMS_PERMISSION_ERROR_CODE` of
  /// FlutterLocalNotificationsPlugin.java, 23.0.4; seen on Android 16 by the
  /// device probe of wave 1).
  static const String exactAlarmsRefusedCode = 'exact_alarms_not_permitted';

  @override
  Future<ExactScheduleOutcome> scheduleExact(
    NotificationContent content,
    DateTime instant,
  ) async {
    _mustBeStarted();
    _mustBeAChild(content.key);
    final moment = exactMomentOf(instant);
    if (!instant.isAfter(_now())) return ExactScheduleOutcome.momentPassed;
    // Asked first: the Android side throws on a refused exact mode and
    // stores nothing (checkCanScheduleExactAlarms before setupAlarm), and
    // the error is caught below too, for a permission taken back between
    // the two calls.
    if (!await canScheduleExact()) {
      return ExactScheduleOutcome.exactAlarmsRefused;
    }
    final at = GroupMoment(moment, exact: true);
    return _oneAtATime(() async {
      await _tidy(_Change.pending(content, at));
      try {
        await _plugin.zonedSchedule(
          id: content.key.value,
          scheduledDate: tz.TZDateTime.from(moment, tz.UTC),
          notificationDetails: detailsOf(content.channel),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          title: content.title,
          body: content.body,
          payload: _payloadOf(content, at),
        );
      } on PlatformException catch (error) {
        await _tidy(const _Change());
        if (error.code == exactAlarmsRefusedCode) {
          return ExactScheduleOutcome.exactAlarmsRefused;
        }
        rethrow;
      } on ArgumentError {
        // validateDateIsInTheFuture of the plugin, on the clock of the phone:
        // the moment passed between the check above and the call.
        await _tidy(const _Change());
        return ExactScheduleOutcome.momentPassed;
      } catch (_) {
        await _tidy(const _Change());
        rethrow;
      }
      return ExactScheduleOutcome.scheduled;
    });
  }

  @override
  Future<bool> canScheduleExact() async {
    _mustBeStarted();
    return await _android.canScheduleExactNotifications() ?? false;
  }

  @override
  Future<void> openExactAlarmSettings() async {
    _mustBeStarted();
    // requestExactAlarmsPermission of FlutterLocalNotificationsPlugin.java
    // opens ACTION_REQUEST_SCHEDULE_EXACT_ALARM for this package when the
    // phone refuses, and answers once the diver comes back; at once when it
    // permits. Its answer is read again by canScheduleExact.
    await _android.requestExactAlarmsPermission();
  }

  @override
  Future<ShowOutcome> show(NotificationContent content) async {
    _mustBeStarted();
    _mustBeAChild(content.key);
    // Android drops a notification posted without the permission, and the
    // plugin's show() does not say so (showNotification of
    // FlutterLocalNotificationsPlugin.java returns nothing): asked first.
    if (!await isPermitted()) return ShowOutcome.notAllowed;
    return _oneAtATime(() async {
      // The plugin's show() leaves a pending notification of the same
      // identifier in its storage, and its alarm set (show() of
      // FlutterLocalNotificationsPlugin.java never calls
      // removeNotificationFromCache): cancelled first, so that a key is
      // pending or shown, never both.
      await _plugin.cancel(id: content.key.value);
      // The summary first, then the child.
      await _tidy(_Change.shown(content));
      await _plugin.show(
        id: content.key.value,
        title: content.title,
        body: content.body,
        notificationDetails: detailsOf(content.channel),
        payload: _payloadOf(content, null),
      );
      return ShowOutcome.shown;
    });
  }

  @override
  Future<void> cancel(NotificationKey key) async {
    _mustBeStarted();
    // A key kept for the summaries is no caller's notification: nothing to
    // cancel. Never handed to the plugin: on Android the cancel of a
    // summary takes every child of its group out of the shade (decision
    // D104 (a)).
    if (NotificationGroup.isSummaryKey(key)) return;
    await _oneAtATime(() async {
      await _plugin.cancel(id: key.value);
      await _tidy(_Change.cancelled(key));
    });
  }

  @override
  Future<void> cancelAll() async {
    _mustBeStarted();
    // Every notification of the application, the summaries with them
    // (cancelAllNotifications of FlutterLocalNotificationsPlugin.java).
    await _oneAtATime(_plugin.cancelAll);
  }

  @override
  Future<List<PendingNotification>> pending() async {
    _mustBeStarted();
    final requests = await _plugin.pendingNotificationRequests();
    final kept = [
      for (final r in requests)
        if (_childKey(r.id) case final key?)
          PendingNotification(
            key: key,
            title: r.title,
            body: r.body,
            opens: NotificationPayload.decode(r.payload).opens,
          ),
    ];
    return kept..sort((a, b) => a.key.compareTo(b.key));
  }

  @override
  Future<List<ShadeNotification>> active() async {
    _mustBeStarted();
    final shown = await _android.getActiveNotifications();
    final kept = [
      for (final n in shown)
        if (_childKey(n.id) case final key?)
          ShadeNotification(
            key: key,
            channelId: n.channelId,
            title: n.title,
            body: n.body,
          ),
    ];
    return kept..sort((a, b) => a.key.compareTo(b.key));
  }

  /// [id] as the key of a child: null for an identifier that is not ours
  /// and for a summary.
  static NotificationKey? _childKey(int? id) {
    if (id == null ||
        id < NotificationKey.minimum ||
        id > NotificationKey.maximum) {
      return null;
    }
    final key = NotificationKey(id);
    return NotificationGroup.isSummaryKey(key) ? null : key;
  }

  @override
  Future<void> openSettings() async {
    _mustBeStarted();
    await _android.openAppNotificationSettings();
  }

  /// The level of [importance] of the plugin, level for level.
  static NotificationImportance _levelOf(Importance importance) =>
      NotificationImportance.values.firstWhere(
        (level) => _importanceOf(level) == importance,
        orElse: () => NotificationImportance.unspecified,
      );

  /// The state of the channel [channelId] as the plugin reads it from
  /// Android (`getNotificationChannels`, FlutterLocalNotificationsPlugin.java
  /// 23.0.4, lines 2412 to 2486: the importance, `playSound` false when the
  /// channel has no sound, `enableVibration` from `shouldVibrate()`); null
  /// when Android lists no channel of that id, or gives no list (before
  /// Android 8.0 the list is empty: platform_flutter_local_notifications.dart,
  /// `getNotificationChannels`).
  @override
  Future<NotificationChannelState?> channelState(String channelId) async {
    _mustBeStarted();
    final channels = await _android.getNotificationChannels() ?? const [];
    for (final c in channels) {
      if (c.id != channelId) continue;
      return NotificationChannelState(
        importance: _levelOf(c.importance),
        sound: c.playSound,
        vibration: c.enableVibration,
      );
    }
    return null;
  }

  @override
  Stream<NotificationTouch> get touches => _touches.stream;

  static String _payloadOf(NotificationContent content, GroupMoment? at) =>
      NotificationPayload(
        opens: content.opens,
        channel: content.channel,
        moment: at,
      ).encode();

  /// Brings the summary of every group to what [planSummary] asks, from
  /// what the plugin holds pending and what Android shows now, as [change]
  /// is about to leave them or has just left them. An error is let go (see
  /// the class): the child is what alerts.
  Future<void> _tidy(_Change change) async {
    try {
      final groups = await _groupsNow(change);
      for (final MapEntry(key: group, value: state) in groups.entries) {
        await _apply(group, state);
      }
    } catch (_) {
      // Let go: the summary is not what alerts.
    }
  }

  /// What is pending and shown of each group, by the plugin and Android,
  /// with [change] applied.
  Future<Map<NotificationGroup, _GroupNow>> _groupsNow(_Change change) async {
    final groups = <NotificationGroup, _GroupNow>{};
    _GroupNow of(NotificationGroup g) => groups.putIfAbsent(g, _GroupNow.new);
    for (final r in await _plugin.pendingNotificationRequests()) {
      final id = r.id;
      if (id < NotificationKey.minimum || id > NotificationKey.maximum) {
        continue;
      }
      if (change.leaves(id)) continue;
      final payload = NotificationPayload.decode(r.payload);
      final group = payload.group;
      if (group == null) continue; // written before this round
      final now = of(group)..channel ??= payload.channel;
      if (payload.summary) {
        now
          ..channel = payload.channel
          ..pendingSummary = payload.moment;
      } else if (payload.moment case final at?) {
        now.pendingChildren.add(at);
      }
    }
    for (final n in await _android.getActiveNotifications()) {
      final id = n.id;
      if (id == null ||
          id < NotificationKey.minimum ||
          id > NotificationKey.maximum) {
        continue;
      }
      if (change.cancels(id) || change.shows(id)) continue;
      final group = NotificationGroup.fromKey(n.groupKey);
      if (group == null) continue;
      if (NotificationGroup.isSummaryKey(NotificationKey(id))) {
        of(group).summaryShown = true;
      } else {
        of(group).shownChildren++;
      }
    }
    final content = change.content;
    if (content != null) {
      final now = of(NotificationGroup.of(content.channel))
        ..channel = content.channel;
      if (change.at case final at?) {
        now.pendingChildren.add(at);
      } else {
        now.shownChildren++;
      }
    }
    return groups;
  }

  /// Does what [planSummary] asks for the summary of [group].
  Future<void> _apply(NotificationGroup group, _GroupNow now) async {
    final plan = planSummary(
      GroupState(
        shownChildren: now.shownChildren,
        summaryShown: now.summaryShown,
        pendingChildren: now.pendingChildren,
        pendingSummary: now.pendingSummary,
      ),
      _now(),
    );
    final channel = now.channel;
    if (plan.isEmpty) return;
    final key = group.summaryKey.value;
    if (plan.cancel) await _plugin.cancel(id: key);
    if (channel == null) return;
    if (plan.show) {
      try {
        await _plugin.show(
          id: key,
          title: channel.name,
          body: null,
          notificationDetails: summaryDetailsOf(channel),
          payload: NotificationPayload(
            opens: '',
            channel: channel,
            summary: true,
          ).encode(),
        );
      } catch (_) {
        // Let go: the summary is not what alerts.
      }
    }
    final at = plan.schedule;
    if (at != null) {
      try {
        await _plugin.zonedSchedule(
          id: key,
          scheduledDate: tz.TZDateTime.from(at.instant, tz.UTC),
          notificationDetails: summaryDetailsOf(channel),
          androidScheduleMode: at.exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          title: channel.name,
          body: null,
          payload: NotificationPayload(
            opens: '',
            channel: channel,
            summary: true,
            moment: at,
          ).encode(),
        );
      } catch (_) {
        // Let go: the summary is not what alerts.
      }
    }
  }
}

/// What an operation is about to do to the notifications, or has just
/// done, that the lists of the plugin and of Android may not show yet: a
/// child [content] about to be scheduled at [at] or shown (when [at] is
/// null), or a key [cancelled].
final class _Change {
  const _Change() : content = null, at = null, cancelled = null;

  const _Change.pending(NotificationContent this.content, GroupMoment this.at)
    : cancelled = null;

  const _Change.shown(NotificationContent this.content)
    : at = null,
      cancelled = null;

  const _Change.cancelled(NotificationKey this.cancelled)
    : content = null,
      at = null;

  final NotificationContent? content;
  final GroupMoment? at;
  final NotificationKey? cancelled;

  /// Whether the pending entry [id] is replaced or removed by the change.
  bool leaves(int id) => cancelled?.value == id || content?.key.value == id;

  /// Whether the change removes [id] from the shade.
  bool cancels(int id) => cancelled?.value == id;

  /// Whether the change puts [id] in the shade (counted from the change).
  bool shows(int id) => at == null && content?.key.value == id;
}

/// What is pending and shown of one group ([PluginNotifications]).
final class _GroupNow {
  NotificationChannel? channel;
  int shownChildren = 0;
  bool summaryShown = false;
  final List<GroupMoment> pendingChildren = [];
  GroupMoment? pendingSummary;
}
