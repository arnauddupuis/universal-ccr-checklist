import 'dart:async';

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
/// touch that started the application first. A test plays the
/// phone with [launchedBy], [permitted], [grantsWhenAsked], [touch] and
/// [fire].
final class FakeNotifications implements Notifications {
  /// A fake; [now] is the clock it judges the future on.
  FakeNotifications({
    DateTime Function()? now,
    this.permitted = false,
    this.grantsWhenAsked = false,
    this.launchedBy,
  }) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  /// Whether the phone lets the application post notifications now.
  bool permitted;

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
    _pending[notification.content.key] = notification;
    return ScheduleOutcome.scheduled;
  }

  @override
  Future<ShowOutcome> show(NotificationContent content) async {
    _mustBeStarted();
    if (!permitted) return ShowOutcome.notAllowed;
    _pending.remove(content.key);
    _shown[content.key] = content;
    return ShowOutcome.shown;
  }

  @override
  Future<void> cancel(NotificationKey key) async {
    _mustBeStarted();
    _pending.remove(key);
    _shown.remove(key);
  }

  @override
  Future<void> cancelAll() async {
    _mustBeStarted();
    _pending.clear();
    _shown.clear();
  }

  @override
  Future<List<PendingNotification>> pending() async {
    _mustBeStarted();
    return [
      for (final n in scheduled)
        PendingNotification(
          key: n.content.key,
          title: n.content.title,
          body: n.content.body,
          opens: n.content.opens,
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
        if (!n.localMoment.isAfter(_now())) n,
    ];
    for (final n in due) {
      _pending.remove(n.content.key);
      if (permitted) _shown[n.content.key] = n.content;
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
