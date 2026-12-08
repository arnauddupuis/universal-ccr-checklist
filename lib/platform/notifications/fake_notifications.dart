import 'dart:async';

import 'package:flutter/foundation.dart';

import 'notifications.dart';

/// [Notifications] kept in memory: for the unit and widget tests, and for
/// every target where the application does not use the plugin (the Linux
/// target of `tools/check.sh`).
///
/// It behaves as `PluginNotifications` does: a key replaces the pending or
/// shown notification of the same key, a moment that is not in the future
/// schedules nothing, scheduling needs no permission but nothing reaches the
/// notification shade without it (neither [show] nor [fire]), every method
/// but [start] throws a [StateError] before [start], and [touches] gives the
/// touch that started the application first. An exact schedule is refused,
/// and schedules nothing, while [exactPermitted] is false (the state of a
/// fresh install on Android 14 and later). A test plays the phone with
/// [launchedBy], [permitted], [grantsWhenAsked], [exactPermitted],
/// [grantsExactInSettings], [touch] and [fire].
final class FakeNotifications implements Notifications {
  /// A fake; [now] is the clock it judges the future on.
  FakeNotifications({
    DateTime Function()? now,
    this.permitted = false,
    this.grantsWhenAsked = false,
    this.exactPermitted = false,
    this.grantsExactInSettings = false,
    this.launchedBy,
  }) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  /// Whether the phone lets the application post notifications now.
  bool permitted;

  /// Whether the phone lets the application set alarms at an exact time.
  bool exactPermitted;

  /// What the diver chooses in the settings of the exact alarms.
  bool grantsExactInSettings;

  /// How many times the settings of the exact alarms were opened.
  int exactSettingsOpened = 0;

  final Map<NotificationKey, ExactNotification> _exact = {};

  /// The notifications scheduled at an exact moment and not shown yet, by
  /// key.
  List<ExactNotification> get scheduledExact =>
      (_exact.keys.toList()..sort()).map((k) => _exact[k]!).toList();

  /// What the diver answers to the dialog of the phone.
  bool grantsWhenAsked;

  /// The touch that started the application, if one did.
  final NotificationTouch? launchedBy;

  /// How many times the dialog of the phone was shown.
  int timesAsked = 0;

  bool _started = false;
  final Map<NotificationKey, ScheduledNotification> _pending = {};
  final Map<NotificationKey, NotificationContent> _shown = {};
  final StreamController<NotificationTouch> _touches = StreamController();

  /// The notifications in the notification shade, by key.
  List<NotificationContent> get shown =>
      (_shown.keys.toList()..sort()).map((k) => _shown[k]!).toList();

  /// The notifications scheduled and not shown yet, with their day and
  /// time, by key.
  List<ScheduledNotification> get scheduled =>
      (_pending.keys.toList()..sort()).map((k) => _pending[k]!).toList();

  void _mustBeStarted() {
    if (!_started) throw StateError('Notifications.start() was not called');
  }

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    final launch = launchedBy;
    if (launch != null) _touches.add(launch);
  }

  @override
  Future<bool> isPermitted() async {
    _mustBeStarted();
    return permitted;
  }

  @override
  Future<bool> askPermission() async {
    _mustBeStarted();
    timesAsked++;
    permitted = permitted || grantsWhenAsked;
    return permitted;
  }

  @override
  Future<ScheduleOutcome> schedule(ScheduledNotification notification) async {
    _mustBeStarted();
    if (!notification.localMoment.isAfter(_now())) {
      return ScheduleOutcome.momentPassed;
    }
    _exact.remove(notification.content.key);
    _pending[notification.content.key] = notification;
    return ScheduleOutcome.scheduled;
  }

  @override
  Future<ExactScheduleOutcome> scheduleExact(
    NotificationContent content,
    DateTime instant,
  ) async {
    _mustBeStarted();
    final moment = exactMomentOf(instant);
    if (!instant.isAfter(_now())) return ExactScheduleOutcome.momentPassed;
    if (!exactPermitted) return ExactScheduleOutcome.exactAlarmsRefused;
    _pending.remove(content.key);
    _exact[content.key] = ExactNotification(content: content, moment: moment);
    return ExactScheduleOutcome.scheduled;
  }

  @override
  Future<bool> canScheduleExact() async {
    _mustBeStarted();
    return exactPermitted;
  }

  @override
  Future<void> openExactAlarmSettings() async {
    _mustBeStarted();
    if (exactPermitted) return;
    exactSettingsOpened++;
    exactPermitted = grantsExactInSettings;
  }

  @override
  Future<ShowOutcome> show(NotificationContent content) async {
    _mustBeStarted();
    if (!permitted) return ShowOutcome.notAllowed;
    _pending.remove(content.key);
    _exact.remove(content.key);
    _shown[content.key] = content;
    return ShowOutcome.shown;
  }

  @override
  Future<void> cancel(NotificationKey key) async {
    _mustBeStarted();
    _pending.remove(key);
    _exact.remove(key);
    _shown.remove(key);
  }

  @override
  Future<void> cancelAll() async {
    _mustBeStarted();
    _pending.clear();
    _exact.clear();
    _shown.clear();
  }

  @override
  Future<List<PendingNotification>> pending() async {
    _mustBeStarted();
    final contents = [
      for (final n in scheduled) n.content,
      for (final n in scheduledExact) n.content,
    ]..sort((a, b) => a.key.compareTo(b.key));
    return [
      for (final c in contents)
        PendingNotification(
          key: c.key,
          title: c.title,
          body: c.body,
          opens: c.opens,
        ),
    ];
  }

  @override
  Future<List<ShadeNotification>> active() async {
    _mustBeStarted();
    return [
      for (final c in shown)
        ShadeNotification(
          key: c.key,
          channelId: c.channel.id,
          title: c.title,
          body: c.body,
        ),
    ];
  }

  /// How many times the settings of the notifications of the phone were
  /// opened.
  int settingsOpened = 0;

  @override
  Future<void> openSettings() async {
    _mustBeStarted();
    settingsOpened++;
  }

  @override
  Stream<NotificationTouch> get touches => _touches.stream;

  /// The alarm of the system rings for every pending notification whose
  /// moment is not after [now] of the fake: each leaves the pending list,
  /// and reaches the notification shade only when [permitted] (as
  /// ScheduledNotificationReceiver.java of flutter_local_notifications
  /// 23.0.4 does: Android drops what it posts without the permission, and
  /// the plugin removes it from its storage whatever happens).
  void fire() {
    final due = [
      for (final n in scheduled)
        if (!n.localMoment.isAfter(_now())) n.content,
      for (final n in scheduledExact)
        if (!n.moment.isAfter(_now())) n.content,
    ];
    for (final c in due) {
      _pending.remove(c.key);
      _exact.remove(c.key);
      if (permitted) _shown[c.key] = c;
    }
  }

  /// The diver touches the shown notification [key]: it leaves the shade,
  /// and [touches] gives it. Throws a [StateError] when it is not shown.
  void touch(NotificationKey key) {
    final content = _shown.remove(key);
    if (content == null) {
      throw StateError('no notification ${key.value} is shown');
    }
    _touches.add(NotificationTouch(key: key, opens: content.opens));
  }
}

/// A notification scheduled at an exact [moment] in the fake
/// ([FakeNotifications.scheduledExact]).
@immutable
final class ExactNotification {
  /// The notification [content], at [moment].
  const ExactNotification({required this.content, required this.moment});

  /// What it says.
  final NotificationContent content;

  /// When its alarm rings: [exactMomentOf] the instant asked, in UTC.
  final DateTime moment;

  @override
  bool operator ==(Object other) =>
      other is ExactNotification &&
      other.content == content &&
      other.moment.isAtSameMomentAs(moment);

  @override
  int get hashCode => Object.hash(content, moment.microsecondsSinceEpoch);

  @override
  String toString() => 'ExactNotification(${content.key.value}, $moment)';
}
