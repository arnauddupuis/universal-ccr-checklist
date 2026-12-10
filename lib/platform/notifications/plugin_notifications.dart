import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'fake_notifications.dart';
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
/// Android, unchanged; [NotificationContent.opens] is its payload.
final class PluginNotifications implements Notifications {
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
  }

  void _touched(NotificationResponse response) {
    final id = response.id;
    if (id == null ||
        id < NotificationKey.minimum ||
        id > NotificationKey.maximum) {
      return;
    }
    _touches.add(
      NotificationTouch(
        key: NotificationKey(id),
        opens: response.payload ?? '',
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

  /// What is handed to the plugin for a notification of [channel]: the
  /// door through which a test reads it without a phone.
  static NotificationDetails detailsOf(NotificationChannel channel) =>
      _details(channel);

  static NotificationDetails _details(NotificationChannel channel) =>
      NotificationDetails(
        android: switch (channel.usage) {
          NotificationUsage.notification => AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: _importanceOf(channel.importance),
          ),
          // The channel of the device probe of wave 1, which played its
          // sound with USAGE_ALARM and asked for its vibration at every
          // posting, locked and in deep idle (docs/step-7/reviews/m5/
          // wave-1-report-p0-device.md, section 6).
          NotificationUsage.alarm => AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: _importanceOf(channel.importance),
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            category: AndroidNotificationCategory.alarm,
            audioAttributesUsage: AudioAttributesUsage.alarm,
          ),
        },
      );

  @override
  Future<ScheduleOutcome> schedule(ScheduledNotification notification) async {
    _mustBeStarted();
    final moment = _moment(notification, await _phoneLocation());
    if (!moment.isAfter(_now())) return ScheduleOutcome.momentPassed;
    final content = notification.content;
    await _plugin.zonedSchedule(
      id: content.key.value,
      scheduledDate: moment,
      notificationDetails: _details(content.channel),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: content.title,
      body: content.body,
      payload: content.opens,
    );
    return ScheduleOutcome.scheduled;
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
    final moment = exactMomentOf(instant);
    if (!instant.isAfter(_now())) return ExactScheduleOutcome.momentPassed;
    // Asked first: the Android side throws on a refused exact mode and
    // stores nothing (checkCanScheduleExactAlarms before setupAlarm), and
    // the error is caught below too, for a permission taken back between
    // the two calls.
    if (!await canScheduleExact()) {
      return ExactScheduleOutcome.exactAlarmsRefused;
    }
    try {
      await _plugin.zonedSchedule(
        id: content.key.value,
        scheduledDate: tz.TZDateTime.from(moment, tz.UTC),
        notificationDetails: _details(content.channel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: content.title,
        body: content.body,
        payload: content.opens,
      );
    } on PlatformException catch (error) {
      if (error.code == exactAlarmsRefusedCode) {
        return ExactScheduleOutcome.exactAlarmsRefused;
      }
      rethrow;
    } on ArgumentError {
      // validateDateIsInTheFuture of the plugin, on the clock of the phone:
      // the moment passed between the check above and the call.
      return ExactScheduleOutcome.momentPassed;
    }
    return ExactScheduleOutcome.scheduled;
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
    // Android drops a notification posted without the permission, and the
    // plugin's show() does not say so (showNotification of
    // FlutterLocalNotificationsPlugin.java returns nothing): asked first.
    if (!await isPermitted()) return ShowOutcome.notAllowed;
    // The plugin's show() leaves a pending notification of the same
    // identifier in its storage, and its alarm set (show() of
    // FlutterLocalNotificationsPlugin.java never calls
    // removeNotificationFromCache): cancelled first, so that a key is
    // pending or shown, never both.
    await _plugin.cancel(id: content.key.value);
    await _plugin.show(
      id: content.key.value,
      title: content.title,
      body: content.body,
      notificationDetails: _details(content.channel),
      payload: content.opens,
    );
    return ShowOutcome.shown;
  }

  @override
  Future<void> cancel(NotificationKey key) async {
    _mustBeStarted();
    await _plugin.cancel(id: key.value);
  }

  @override
  Future<void> cancelAll() async {
    _mustBeStarted();
    await _plugin.cancelAll();
  }

  @override
  Future<List<PendingNotification>> pending() async {
    _mustBeStarted();
    final requests = await _plugin.pendingNotificationRequests();
    final kept = [
      for (final r in requests)
        if (r.id >= NotificationKey.minimum && r.id <= NotificationKey.maximum)
          PendingNotification(
            key: NotificationKey(r.id),
            title: r.title,
            body: r.body,
            opens: r.payload ?? '',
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
        if (n.id case final id?
            when id >= NotificationKey.minimum && id <= NotificationKey.maximum)
          ShadeNotification(
            key: NotificationKey(id),
            channelId: n.channelId,
            title: n.title,
            body: n.body,
          ),
    ];
    return kept..sort((a, b) => a.key.compareTo(b.key));
  }

  @override
  Future<void> openSettings() async {
    _mustBeStarted();
    await _android.openAppNotificationSettings();
  }

  @override
  Stream<NotificationTouch> get touches => _touches.stream;
}
