// The notifications of the phone behind our interface (lib/platform/notifications):
//
// 1. the contract every implementation of Notifications keeps, run on
//    FakeNotifications and on PluginNotifications, so that the fake that the
//    tests and the Linux target use behaves as the adapter of the phone;
// 2. what the fake adds for a test to play the phone;
// 3. PluginNotifications, the adapter of the phone, run on this machine with
//    the plugin's own test hooks: the target platform is set to Android, the
//    Android implementation of flutter_local_notifications is registered,
//    and the two method channels that reach the Java and Kotlin code of the
//    plugins ('dexterous.com/flutter/local_notifications' and
//    'flutter_timezone') are answered by _AndroidSide below. _AndroidSide is
//    a TEST FIXTURE modelled on FlutterLocalNotificationsPlugin.java and
//    ScheduledNotificationReceiver.java of version 23.0.4 (pub cache): a
//    schedule under an identifier replaces the one stored under it, cancel()
//    removes the stored notification and the shown one, a notification
//    posted without the permission does not reach the shade (Android drops
//    it), an alarm that rings takes the notification out of the storage
//    whatever happens, and a touch gives back the payload that the
//    notification in the shade carries (extractNotificationResponseMap reads
//    it from the notification's own intent) and takes it out of the shade
//    (autoCancel, the plugin's default). What the Android system does with
//    the alarm is not seen here: integration_test/cell_notification_test.dart
//    and the device run see it.
//
// Every title, body, channel, "opens", time zone, date and time is an
// invented TEST FIXTURE, not a value or a text of the application.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/dates/clock_time.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';

abstract class Phone {
  /// The notifications to test, not started. [launchedBy] is the touch that
  /// started the application; [now] the clock of the implementation.
  Notifications build({
    required DateTime Function() now,
    NotificationTouch? launchedBy,
  });

  /// Whether the phone lets the application post notifications.
  set permitted(bool value);

  /// What the diver answers to the dialog of the phone.
  set grantsWhenAsked(bool value);

  /// The keys of the notifications in the notification shade.
  List<int> get shownKeys;

  /// The diver touches the shown notification [key]: what the touch gives
  /// back is what that notification carries.
  Future<void> touch(NotificationKey key);

  /// The alarm of the system rings for every pending notification whose
  /// moment is not after the clock given to [build].
  void fire();

  /// How many times the settings of the notifications of the application
  /// were opened in the settings of the phone.
  int get settingsOpened;
}

const fixtureChannel = NotificationChannel(
  id: 'fixture-channel',
  name: 'Fixture channel',
  description: 'A channel of the tests',
  importance: NotificationImportance.defaultImportance,
);

NotificationContent fixtureContent(int key, {String title = 'Title'}) =>
    NotificationContent(
      key: NotificationKey(key),
      title: title,
      body: 'Body of $key',
      opens: 'unit/$key',
      channel: fixtureChannel,
    );

ScheduledNotification fixtureOn(
  NotificationContent content,
  DateTime from,
  int days,
) => ScheduledNotification(
  content: content,
  day: CalendarDate.fromDateTime(
    DateTime(from.year, from.month, from.day + days),
  ),
  time: ClockTime(9, 0),
);

void notificationsContract(String name, Phone Function() makePhone) {
  group('$name, the behaviour every implementation has:', () {
    late Phone phone;
    late DateTime now;
    late Notifications notifications;

    setUp(() async {
      phone = makePhone();
      now = DateTime.now();
      notifications = phone.build(now: () => now);
    });

    test('every method but start() throws before start()', () async {
      final calls = <Future<Object?> Function()>[
        notifications.isPermitted,
        notifications.askPermission,
        () => notifications.schedule(fixtureOn(fixtureContent(1), now, 30)),
        () => notifications.show(fixtureContent(1)),
        () => notifications.cancel(NotificationKey(1)),
        notifications.cancelAll,
        notifications.pending,
        notifications.active,
        notifications.openSettings,
      ];
      for (final call in calls) {
        await expectLater(call(), throwsStateError);
      }
      await notifications.start();
      expect(await notifications.pending(), isEmpty);
    });

    test('a notification for a day in the future is scheduled and pending, '
        'with its key, title, body and what it opens', () async {
      await notifications.start();
      final n = fixtureOn(fixtureContent(7), now, 30);
      expect(await notifications.schedule(n), ScheduleOutcome.scheduled);
      expect(await notifications.pending(), [
        PendingNotification(
          key: NotificationKey(7),
          title: 'Title',
          body: 'Body of 7',
          opens: 'unit/7',
        ),
      ]);
      expect(phone.shownKeys, isEmpty);
    });

    test('the pending list is ordered by key', () async {
      await notifications.start();
      for (final k in [9, 2, 5]) {
        await notifications.schedule(fixtureOn(fixtureContent(k), now, k));
      }
      expect(
        [for (final p in await notifications.pending()) p.key.value],
        [2, 5, 9],
      );
    });

    test(
      'a second notification under a pending key replaces the first',
      () async {
        await notifications.start();
        await notifications.schedule(fixtureOn(fixtureContent(3), now, 30));
        await notifications.schedule(
          fixtureOn(fixtureContent(3, title: 'Second'), now, 40),
        );
        final pending = await notifications.pending();
        expect(pending, hasLength(1));
        expect(pending.single.title, 'Second');
      },
    );

    test(
      'a moment that is not in the future schedules nothing and says so',
      () async {
        await notifications.start();
        expect(
          await notifications.schedule(fixtureOn(fixtureContent(4), now, -1)),
          ScheduleOutcome.momentPassed,
        );
        expect(await notifications.pending(), isEmpty);
        expect(phone.shownKeys, isEmpty);
      },
    );

    test('cancel() removes one pending notification and leaves the others; '
        'an unknown key is no error', () async {
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
      await notifications.schedule(fixtureOn(fixtureContent(2), now, 30));
      await notifications.cancel(NotificationKey(1));
      await notifications.cancel(NotificationKey(99));
      expect([for (final p in await notifications.pending()) p.key.value], [2]);
    });

    test('cancel() removes a shown notification from the shade', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.show(fixtureContent(5));
      expect(phone.shownKeys, [5]);
      await notifications.cancel(NotificationKey(5));
      expect(phone.shownKeys, isEmpty);
    });

    test('cancelAll() removes every pending and shown notification', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
      await notifications.show(fixtureContent(2));
      await notifications.cancelAll();
      expect(await notifications.pending(), isEmpty);
      expect(phone.shownKeys, isEmpty);
    });

    test('with the permission, show() puts a notification in the shade at '
        'once, says so, and replaces the pending notification of the same '
        'key', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(6), now, 30));
      expect(await notifications.show(fixtureContent(6)), ShowOutcome.shown);
      expect(phone.shownKeys, [6]);
      expect(await notifications.pending(), isEmpty);
    });

    test('active() lists the notifications in the shade, by key, with their '
        'channel, title and body, and not the pending ones (decision D59 '
        '(h))', () async {
      phone.permitted = true;
      await notifications.start();
      expect(await notifications.active(), isEmpty);
      await notifications.schedule(fixtureOn(fixtureContent(3), now, 30));
      await notifications.show(fixtureContent(7));
      await notifications.show(fixtureContent(2));
      expect(await notifications.active(), [
        ShadeNotification(
          key: NotificationKey(2),
          channelId: fixtureChannel.id,
          title: 'Title',
          body: 'Body of 2',
        ),
        ShadeNotification(
          key: NotificationKey(7),
          channelId: fixtureChannel.id,
          title: 'Title',
          body: 'Body of 7',
        ),
      ]);
      await notifications.cancel(NotificationKey(7));
      expect([for (final n in await notifications.active()) n.key.value], [2]);
    });

    test('active() after an alarm that rang without the permission is '
        'empty: Android posted nothing', () async {
      phone.permitted = false;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
      now = now.add(const Duration(days: 31));
      phone.fire();
      expect(await notifications.active(), isEmpty);
    });

    test('openSettings() opens the settings of the notifications of the '
        'application on the phone, once per call, and changes nothing else '
        '(uiux R6.14; decision D59 (h))', () async {
      await notifications.start();
      expect(phone.settingsOpened, 0);
      await notifications.openSettings();
      await notifications.openSettings();
      expect(phone.settingsOpened, 2);
      expect(await notifications.isPermitted(), isFalse);
      expect(await notifications.pending(), isEmpty);
    });

    test('scheduling needs no permission', () async {
      phone.permitted = false;
      await notifications.start();
      expect(await notifications.isPermitted(), isFalse);
      expect(
        await notifications.schedule(fixtureOn(fixtureContent(1), now, 30)),
        ScheduleOutcome.scheduled,
      );
      expect([for (final p in await notifications.pending()) p.key.value], [1]);
    });

    test('without the permission nothing reaches the shade: show() says it '
        'was not allowed and changes nothing', () async {
      phone.permitted = false;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
      expect(
        await notifications.show(fixtureContent(2)),
        ShowOutcome.notAllowed,
      );
      expect(
        await notifications.show(fixtureContent(1)),
        ShowOutcome.notAllowed,
      );
      expect(phone.shownKeys, isEmpty);
      expect([for (final p in await notifications.pending()) p.key.value], [1]);
    });

    test(
      'without the permission nothing reaches the shade: a notification '
      'whose moment comes leaves the pending list and is not shown',
      () async {
        phone.permitted = false;
        await notifications.start();
        await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
        now = now.add(const Duration(days: 31));
        phone.fire();
        expect(phone.shownKeys, isEmpty);
        expect(await notifications.pending(), isEmpty);
      },
    );

    test('with the permission, a notification whose moment comes leaves the '
        'pending list and is shown; one whose moment has not come stays '
        'pending', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
      await notifications.schedule(fixtureOn(fixtureContent(2), now, 40));
      now = now.add(const Duration(days: 31));
      phone.fire();
      expect(phone.shownKeys, [1]);
      expect([for (final p in await notifications.pending()) p.key.value], [2]);
    });

    test(
      'the permission is what the phone says, and what the diver answers',
      () async {
        phone.permitted = false;
        phone.grantsWhenAsked = true;
        await notifications.start();
        expect(await notifications.isPermitted(), isFalse);
        expect(await notifications.askPermission(), isTrue);
        expect(await notifications.isPermitted(), isTrue);
      },
    );

    test('a refusal leaves the permission refused', () async {
      phone.permitted = false;
      phone.grantsWhenAsked = false;
      await notifications.start();
      expect(await notifications.askPermission(), isFalse);
      expect(await notifications.isPermitted(), isFalse);
    });

    test('a touch on a notification shown at once gives back what it '
        'opens', () async {
      phone.permitted = true;
      await notifications.start();
      final touches = <NotificationTouch>[];
      final subscription = notifications.touches.listen(touches.add);
      await notifications.show(fixtureContent(8));
      await phone.touch(NotificationKey(8));
      await pumpEventQueue();
      expect(touches, [
        NotificationTouch(key: NotificationKey(8), opens: 'unit/8'),
      ]);
      expect(phone.shownKeys, isEmpty);
      await subscription.cancel();
    });

    test('a touch on a notification that fired after a schedule gives back '
        'what it opens', () async {
      phone.permitted = true;
      await notifications.start();
      final touches = <NotificationTouch>[];
      final subscription = notifications.touches.listen(touches.add);
      await notifications.schedule(fixtureOn(fixtureContent(9), now, 30));
      now = now.add(const Duration(days: 31));
      phone.fire();
      await phone.touch(NotificationKey(9));
      await pumpEventQueue();
      expect(touches, [
        NotificationTouch(key: NotificationKey(9), opens: 'unit/9'),
      ]);
      expect(phone.shownKeys, isEmpty);
      await subscription.cancel();
    });
  });

  group('$name, the touch that started the application:', () {
    test('touches() gives it first, once, also to a listener that comes '
        'after start()', () async {
      final phone = makePhone()..permitted = true;
      final launch = NotificationTouch(
        key: NotificationKey(12),
        opens: 'unit/12',
      );
      final notifications = phone.build(now: DateTime.now, launchedBy: launch);
      await notifications.start();
      await notifications.start();
      final touches = <NotificationTouch>[];
      final subscription = notifications.touches.listen(touches.add);
      await notifications.show(fixtureContent(13));
      await phone.touch(NotificationKey(13));
      await pumpEventQueue();
      expect(touches, [
        launch,
        NotificationTouch(key: NotificationKey(13), opens: 'unit/13'),
      ]);
      await subscription.cancel();
    });

    test('without one, touches() gives nothing at start', () async {
      final notifications = makePhone().build(now: DateTime.now);
      await notifications.start();
      final touches = <NotificationTouch>[];
      final subscription = notifications.touches.listen(touches.add);
      await pumpEventQueue();
      expect(touches, isEmpty);
      await subscription.cancel();
    });
  });
}

final class _FakePhone implements Phone {
  FakeNotifications? _fake;
  bool _permitted = false;
  bool _grants = false;

  @override
  Notifications build({
    required DateTime Function() now,
    NotificationTouch? launchedBy,
  }) => _fake = FakeNotifications(
    now: now,
    permitted: _permitted,
    grantsWhenAsked: _grants,
    launchedBy: launchedBy,
  );

  @override
  set permitted(bool value) {
    _permitted = value;
    _fake?.permitted = value;
  }

  @override
  set grantsWhenAsked(bool value) {
    _grants = value;
    _fake?.grantsWhenAsked = value;
  }

  @override
  List<int> get shownKeys => [for (final c in _fake!.shown) c.key.value];

  @override
  Future<void> touch(NotificationKey key) async => _fake!.touch(key);

  @override
  void fire() => _fake!.fire();

  @override
  int get settingsOpened => _fake!.settingsOpened;
}

void _fakeTests() {
  notificationsContract('FakeNotifications', _FakePhone.new);

  group('FakeNotifications, what a test uses to play the phone:', () {
    late DateTime now;
    late FakeNotifications fake;

    setUp(() async {
      now = DateTime(2030, 5, 10, 8, 0);
      fake = FakeNotifications(now: () => now);
      await fake.start();
    });

    test(
      'scheduled gives each pending notification with its day and time',
      () async {
        final n = ScheduledNotification(
          content: fixtureContent(1),
          day: CalendarDate(2030, 6, 1),
          time: ClockTime(9, 0),
        );
        await fake.schedule(n);
        expect(fake.scheduled, [n]);
      },
    );

    test(
      'a moment one minute ahead is in the future; the same minute is not',
      () async {
        final sameMinute = ScheduledNotification(
          content: fixtureContent(1),
          day: CalendarDate(2030, 5, 10),
          time: ClockTime(8, 0),
        );
        final nextMinute = ScheduledNotification(
          content: fixtureContent(2),
          day: CalendarDate(2030, 5, 10),
          time: ClockTime(8, 1),
        );
        expect(await fake.schedule(sameMinute), ScheduleOutcome.momentPassed);
        expect(await fake.schedule(nextMinute), ScheduleOutcome.scheduled);
      },
    );

    test('fire() shows the notifications whose moment has come, and only '
        'those', () async {
      fake.permitted = true;
      await fake.schedule(
        ScheduledNotification(
          content: fixtureContent(1),
          day: CalendarDate(2030, 5, 11),
          time: ClockTime(9, 0),
        ),
      );
      await fake.schedule(
        ScheduledNotification(
          content: fixtureContent(2),
          day: CalendarDate(2030, 5, 12),
          time: ClockTime(9, 0),
        ),
      );
      now = DateTime(2030, 5, 11, 9, 0);
      fake.fire();
      expect([for (final c in fake.shown) c.key.value], [1]);
      expect([for (final p in await fake.pending()) p.key.value], [2]);
    });

    test('touch() of a notification that is not shown is an error of the '
        'test', () {
      expect(() => fake.touch(NotificationKey(3)), throwsStateError);
    });

    test('a touch takes the notification out of the shade', () async {
      fake.permitted = true;
      await fake.show(fixtureContent(4));
      fake.touch(NotificationKey(4));
      expect(fake.shown, isEmpty);
    });

    test('askPermission() counts the dialogs shown; a permission already '
        'given stays given', () async {
      fake.permitted = true;
      fake.grantsWhenAsked = false;
      expect(await fake.askPermission(), isTrue);
      expect(fake.timesAsked, 1);
    });

    test('without a clock, the fake judges the future on the clock of the '
        'process', () async {
      final real = FakeNotifications();
      await real.start();
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(
        await real.schedule(
          ScheduledNotification(
            content: fixtureContent(1),
            day: CalendarDate.fromDateTime(yesterday),
            time: ClockTime(9, 0),
          ),
        ),
        ScheduleOutcome.momentPassed,
      );
    });
  });

  group('the values of the interface:', () {
    test('a key is between 1 and the largest 32-bit signed integer, the '
        'largest identifier Android takes', () {
      expect(NotificationKey(1).value, 1);
      expect(NotificationKey(0x7FFFFFFF).value, 0x7FFFFFFF);
      expect(() => NotificationKey(0), throwsArgumentError);
      expect(() => NotificationKey(-1), throwsArgumentError);
      expect(() => NotificationKey(0x80000000), throwsArgumentError);
    });

    test('the numbers are shared out in two ranges (decision D41 (f)): 1 to '
        '1,999,999,999 are the rows of the table that remembers the cell '
        'notifications, 2,000,000,000 and above are for notifications that '
        'are not rows', () {
      expect(NotificationKey.rowsMaximum, 1999999999);
      expect(NotificationKey.othersMinimum, 2000000000);
      expect(NotificationKey(1).isRow, isTrue);
      expect(NotificationKey(1999999999).isRow, isTrue);
      expect(NotificationKey(2000000000).isRow, isFalse);
      expect(NotificationKey(0x7FFFFFFF).isRow, isFalse);
    });

    test('keys are equal by their number and ordered by it', () {
      expect(NotificationKey(5), NotificationKey(5));
      expect(NotificationKey(5).hashCode, NotificationKey(5).hashCode);
      expect(NotificationKey(5), isNot(NotificationKey(6)));
      expect(NotificationKey(5).compareTo(NotificationKey(6)), lessThan(0));
      expect(NotificationKey(5).toString(), 'NotificationKey(5)');
    });

    test('the values are equal by what they hold', () {
      const other = NotificationChannel(
        id: 'o',
        name: 'O',
        description: 'D',
        importance: NotificationImportance.defaultImportance,
      );
      expect(fixtureChannel, isNot(other));
      expect(
        fixtureChannel.hashCode,
        const NotificationChannel(
          id: 'fixture-channel',
          name: 'Fixture channel',
          description: 'A channel of the tests',
          importance: NotificationImportance.defaultImportance,
        ).hashCode,
      );
      expect(
        fixtureChannel,
        isNot(
          const NotificationChannel(
            id: 'fixture-channel',
            name: 'Fixture channel',
            description: 'A channel of the tests',
            importance: NotificationImportance.high,
          ),
        ),
      );
      expect(fixtureContent(1), fixtureContent(1));
      expect(fixtureContent(1).hashCode, fixtureContent(1).hashCode);
      expect(fixtureContent(1), isNot(fixtureContent(1, title: 'Other')));
      final a = ScheduledNotification(
        content: fixtureContent(1),
        day: CalendarDate(2030, 1, 2),
        time: ClockTime(9, 0),
      );
      final b = ScheduledNotification(
        content: fixtureContent(1),
        day: CalendarDate(2030, 1, 2),
        time: ClockTime(9, 0),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.localMoment, DateTime(2030, 1, 2, 9, 0));
      final p = PendingNotification(
        key: NotificationKey(1),
        title: 'T',
        body: 'B',
        opens: 'o',
      );
      expect(
        p.hashCode,
        PendingNotification(
          key: NotificationKey(1),
          title: 'T',
          body: 'B',
          opens: 'o',
        ).hashCode,
      );
      expect(p.toString(), 'PendingNotification(1, T, o)');
      final t = NotificationTouch(key: NotificationKey(1), opens: 'o');
      expect(
        t.hashCode,
        NotificationTouch(key: NotificationKey(1), opens: 'o').hashCode,
      );
      expect(t.toString(), 'NotificationTouch(1, o)');
      final shade = ShadeNotification(
        key: NotificationKey(1),
        channelId: 'c',
        title: 'T',
        body: 'B',
      );
      expect(
        shade,
        ShadeNotification(
          key: NotificationKey(1),
          channelId: 'c',
          title: 'T',
          body: 'B',
        ),
      );
      expect(
        shade.hashCode,
        ShadeNotification(
          key: NotificationKey(1),
          channelId: 'c',
          title: 'T',
          body: 'B',
        ).hashCode,
      );
      expect(
        shade,
        isNot(
          ShadeNotification(
            key: NotificationKey(1),
            channelId: 'd',
            title: 'T',
            body: 'B',
          ),
        ),
      );
      expect(shade.toString(), 'ShadeNotification(1, c, T)');
    });

    test('the moment of a schedule is its day at its time in the local time '
        'zone of this process, on every day of a year, the days of a change '
        'of summer time included: run under several time zones (TZ), no day '
        'moves and no hour shifts', () {
      // TEST FIXTURES: the year and the time.
      final time = ClockTime(9, 0);
      for (
        var day = CalendarDate(2027, 1, 1);
        day.year == 2027;
        day = CalendarDate.fromDateTime(
          DateTime(day.year, day.month, day.day + 1, 12),
        )
      ) {
        final moment = ScheduledNotification(
          content: fixtureContent(1),
          day: day,
          time: time,
        ).localMoment;
        expect(CalendarDate.fromDateTime(moment), day);
        expect((moment.hour, moment.minute), (time.hour, time.minute));
        expect(moment.isUtc, isFalse);
      }
    });
  });
}

const _plugin = MethodChannel('dexterous.com/flutter/local_notifications');
const _timezone = MethodChannel('flutter_timezone');

final class _AndroidSide implements Phone {
  _AndroidSide({this.zone = 'Europe/Paris'}) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_plugin, _handle);
    messenger.setMockMethodCallHandler(_timezone, _handleZone);
  }

  /// The identifier of the time zone of the phone.
  String zone;

  /// Makes the time zone channel fail, as a broken platform side would.
  bool zoneFails = false;

  /// Makes the initialisation of the plugin fail.
  bool initializeFails = false;

  /// The clock given to [build].
  DateTime Function() _now = DateTime.now;

  final List<MethodCall> calls = [];
  final Map<int, Map<Object?, Object?>> stored = {};
  final Map<int, Map<Object?, Object?>> inShade = {};
  bool _permitted = false;
  bool _grants = false;
  Map<String, Object?>? launchDetails;

  @override
  Notifications build({
    required DateTime Function() now,
    NotificationTouch? launchedBy,
  }) {
    _now = now;
    if (launchedBy != null) {
      launchDetails = {
        'notificationLaunchedApp': true,
        'notificationResponse': _response(
          launchedBy.key.value,
          launchedBy.opens,
        ),
      };
    }
    return PluginNotifications(now: now);
  }

  static Map<String, Object?> _response(int id, String? payload) => {
    'notificationId': id,
    'actionId': null,
    'input': null,
    'payload': payload,
    'notificationResponseType':
        NotificationResponseType.selectedNotification.index,
  };

  Future<Object?> _handleZone(MethodCall call) async {
    if (zoneFails) throw PlatformException(code: 'fixture');
    return {'identifier': zone, 'localizedName': null, 'locale': null};
  }

  static int _id(Object? arguments) =>
      arguments is Map ? arguments['id'] as int : arguments as int;

  Future<Object?> _handle(MethodCall call) async {
    calls.add(call);
    final args = call.arguments;
    switch (call.method) {
      case 'initialize':
        if (initializeFails) throw PlatformException(code: 'fixture');
        return true;
      case 'getNotificationAppLaunchDetails':
        return launchDetails ?? {'notificationLaunchedApp': false};
      case 'zonedSchedule':
        stored[_id(args)] = args as Map<Object?, Object?>;
        return null;
      case 'show':
        // showNotification calls NotificationManagerCompat.notify, which
        // Android drops without the permission.
        if (_permitted) inShade[_id(args)] = args as Map<Object?, Object?>;
        return null;
      case 'cancel':
        stored.remove(_id(args));
        inShade.remove(_id(args));
        return null;
      case 'cancelAll':
        stored.clear();
        inShade.clear();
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
      case 'areNotificationsEnabled':
        return _permitted;
      case 'requestNotificationsPermission':
        _permitted = _permitted || _grants;
        return _permitted;
      case 'getActiveNotifications':
        // getActiveNotifications of FlutterLocalNotificationsPlugin.java:
        // what Android shows, with the channel of each.
        return [
          ...othersInShade,
          for (final MapEntry(key: id, value: n) in inShade.entries)
            {
              'id': id,
              'channelId':
                  (n['platformSpecifics']
                      as Map<Object?, Object?>?)?['channelId'],
              'title': n['title'],
              'body': n['body'],
            },
        ];
      case 'openAppNotificationSettings':
        settingsOpened++;
        return true;
    }
    throw MissingPluginException(call.method);
  }

  @override
  int settingsOpened = 0;

  /// Notifications in the shade that the plugin did not post: no identifier
  /// (one of another code of the phone), or one that is not ours.
  final List<Map<String, Object?>> othersInShade = [];

  @override
  set permitted(bool value) => _permitted = value;

  @override
  set grantsWhenAsked(bool value) => _grants = value;

  @override
  List<int> get shownKeys => inShade.keys.toList()..sort();

  /// The moment of a stored schedule: its local date and time, in its time
  /// zone (what the Java side computes from the same two values).
  static tz.TZDateTime _momentOf(Map<Object?, Object?> stored) {
    final local = DateTime.parse(stored['scheduledDateTime']! as String);
    return tz.TZDateTime(
      tz.getLocation(stored['timeZoneName']! as String),
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
      local.second,
    );
  }

  /// ScheduledNotificationReceiver.onReceive: showNotification (dropped by
  /// Android without the permission), then the notification leaves the
  /// storage (scheduleNextNotification removes it from the cache when it does
  /// not repeat).
  @override
  void fire() {
    final due = [
      for (final e in stored.entries)
        if (!_momentOf(e.value).isAfter(_now())) e.key,
    ];
    for (final id in due) {
      final details = stored.remove(id)!;
      if (_permitted) inShade[id] = details;
    }
  }

  /// A touch on the notification [key] in the shade: the response carries
  /// what that notification carries (extractNotificationResponseMap reads
  /// the payload from the notification's own intent).
  @override
  Future<void> touch(NotificationKey key) async {
    final shown = inShade.remove(key.value);
    if (shown == null) {
      throw StateError('no notification ${key.value} is shown');
    }
    await _fromAndroid(
      'didReceiveNotificationResponse',
      _response(key.value, shown['payload'] as String?),
    );
  }

  /// A call that the Android side of the plugin makes to Dart. The reply of
  /// the Dart side is decoded: an error thrown by a handler of ours, which
  /// the method channel would otherwise turn into an error envelope that
  /// nobody reads, fails the test (decodeEnvelope throws it as a
  /// PlatformException).
  Future<void> _fromAndroid(String method, Object? arguments) async {
    ByteData? reply;
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          _plugin.name,
          _plugin.codec.encodeMethodCall(MethodCall(method, arguments)),
          (data) => reply = data,
        );
    final answer = reply;
    if (answer != null) _plugin.codec.decodeEnvelope(answer);
  }

  Map<Object?, Object?> lastCall(String method) =>
      calls.lastWhere((c) => c.method == method).arguments
          as Map<Object?, Object?>;
}

void _pluginTests() {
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

  notificationsContract('PluginNotifications', _AndroidSide.new);

  group('PluginNotifications, what it asks of the plugin:', () {
    final day = CalendarDate.fromDateTime(
      DateTime.now().add(const Duration(days: 60)),
    );
    String dayText() =>
        '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';

    test(
      'start() initialises the plugin with the icon of the application',
      () async {
        final side = _AndroidSide();
        final n = side.build(now: DateTime.now);
        await n.start();
        expect(side.lastCall('initialize'), {
          'defaultIcon': '@mipmap/ic_launcher',
        });
        expect(await (n as PluginNotifications).timeZoneName(), 'Europe/Paris');
      },
    );

    test(
      'a schedule is inexact but shown while the phone is idle, on the day '
      'and at the time in the time zone of the phone, with its channel',
      () async {
        final side = _AndroidSide();
        final n = side.build(now: DateTime.now);
        await n.start();
        await n.schedule(
          ScheduledNotification(
            content: fixtureContent(21),
            day: day,
            time: ClockTime(9, 0),
          ),
        );
        final args = side.lastCall('zonedSchedule');
        expect(args['id'], 21);
        expect(args['title'], 'Title');
        expect(args['body'], 'Body of 21');
        expect(args['payload'], 'unit/21');
        expect(args['timeZoneName'], 'Europe/Paris');
        expect(args['scheduledDateTime'], '${dayText()}T09:00:00');
        final specifics = args['platformSpecifics'] as Map<Object?, Object?>;
        expect(specifics['scheduleMode'], 'inexactAllowWhileIdle');
        expect(specifics['channelId'], 'fixture-channel');
        expect(specifics['channelName'], 'Fixture channel');
        expect(specifics['channelDescription'], 'A channel of the tests');
        expect(specifics['importance'], Importance.defaultImportance.value);
      },
    );

    test('a schedule at a time whose minute is not zero keeps its minute '
        '(09:30)', () async {
      final side = _AndroidSide();
      final n = side.build(now: DateTime.now);
      await n.start();
      await n.schedule(
        ScheduledNotification(
          content: fixtureContent(23),
          day: day,
          time: ClockTime(9, 30),
        ),
      );
      expect(
        side.lastCall('zonedSchedule')['scheduledDateTime'],
        '${dayText()}T09:30:00',
      );
    });

    test('the time zone of the phone is read at each scheduling: a phone '
        'that changes zone between two schedules gets the second in its new '
        'zone (decision D41 (k))', () async {
      final side = _AndroidSide(zone: 'Europe/Paris');
      final n = side.build(now: DateTime.now) as PluginNotifications;
      await n.start();
      await n.schedule(
        ScheduledNotification(
          content: fixtureContent(24),
          day: day,
          time: ClockTime(9, 0),
        ),
      );
      expect(side.lastCall('zonedSchedule')['timeZoneName'], 'Europe/Paris');
      side.zone = 'America/New_York';
      expect(await n.timeZoneName(), 'America/New_York');
      await n.schedule(
        ScheduledNotification(
          content: fixtureContent(25),
          day: day,
          time: ClockTime(9, 0),
        ),
      );
      final args = side.lastCall('zonedSchedule');
      expect(args['id'], 25);
      expect(args['timeZoneName'], 'America/New_York');
      expect(args['scheduledDateTime'], '${dayText()}T09:00:00');
    });

    test('the future is judged on the instant in the zone of the phone, '
        'summer time included: 09:00 in Paris is 07:00 UTC in July and '
        '08:00 UTC in January', () async {
      final side = _AndroidSide(zone: 'Europe/Paris');
      late DateTime now;
      final n = side.build(now: () => now);
      await n.start();
      ScheduledNotification on(CalendarDate d) => ScheduledNotification(
        content: fixtureContent(26),
        day: d,
        time: ClockTime(9, 0),
      );
      final july = CalendarDate(2031, 7, 1);
      final january = CalendarDate(2031, 1, 15);
      now = DateTime.utc(2031, 7, 1, 6, 59);
      expect(await n.schedule(on(july)), ScheduleOutcome.scheduled);
      now = DateTime.utc(2031, 7, 1, 7, 0);
      expect(await n.schedule(on(july)), ScheduleOutcome.momentPassed);
      now = DateTime.utc(2031, 1, 15, 7, 59);
      expect(await n.schedule(on(january)), ScheduleOutcome.scheduled);
      now = DateTime.utc(2031, 1, 15, 8, 0);
      expect(await n.schedule(on(january)), ScheduleOutcome.momentPassed);
    });

    test('a time zone that fails to be read at a scheduling fails that '
        'scheduling, and schedules nothing', () async {
      final side = _AndroidSide();
      final n = side.build(now: DateTime.now);
      await n.start();
      side.zoneFails = true;
      await expectLater(
        n.schedule(
          ScheduledNotification(
            content: fixtureContent(27),
            day: day,
            time: ClockTime(9, 0),
          ),
        ),
        throwsA(isA<PlatformException>()),
      );
      expect(side.stored, isEmpty);
    });

    test('the importance of a channel is given to the plugin level for level '
        '(decision D41 (j)), and the interface offers every level the plugin '
        'has', () async {
      expect(
        [for (final i in NotificationImportance.values) i.name],
        [for (final i in Importance.values) i.name],
      );
      final side = _AndroidSide()..permitted = true;
      final n = side.build(now: DateTime.now);
      await n.start();
      for (final importance in NotificationImportance.values) {
        final content = NotificationContent(
          key: NotificationKey(28),
          title: 'Title',
          body: 'Body',
          opens: 'unit/28',
          channel: NotificationChannel(
            id: 'fixture-${importance.name}',
            name: 'Fixture',
            description: 'A channel of the tests',
            importance: importance,
          ),
        );
        await n.schedule(
          ScheduledNotification(
            content: content,
            day: day,
            time: ClockTime(9, 0),
          ),
        );
        final scheduled =
            side.lastCall('zonedSchedule')['platformSpecifics']
                as Map<Object?, Object?>;
        expect(
          scheduled['importance'],
          Importance.values.byName(importance.name).value,
          reason: importance.name,
        );
        await n.show(content);
        final shown =
            side.lastCall('show')['platformSpecifics'] as Map<Object?, Object?>;
        expect(
          shown['importance'],
          Importance.values.byName(importance.name).value,
          reason: importance.name,
        );
      }
    });

    test('show() without the permission does not ask the plugin to show '
        'anything', () async {
      final side = _AndroidSide()..permitted = false;
      final n = side.build(now: DateTime.now);
      await n.start();
      expect(await n.show(fixtureContent(29)), ShowOutcome.notAllowed);
      expect([for (final c in side.calls) c.method], isNot(contains('show')));
      expect([for (final c in side.calls) c.method], isNot(contains('cancel')));
    });

    test('a time zone that the time zone database does not know: the moment '
        'is the local time of the process, given in UTC', () async {
      final side = _AndroidSide(zone: 'Nowhere/Fixture');
      final n = side.build(now: DateTime.now);
      await n.start();
      expect(await (n as PluginNotifications).timeZoneName(), 'Etc/UTC');
      final s = ScheduledNotification(
        content: fixtureContent(22),
        day: day,
        time: ClockTime(9, 0),
      );
      await n.schedule(s);
      final args = side.lastCall('zonedSchedule');
      expect(args['timeZoneName'], 'Etc/UTC');
      expect(
        args['scheduledDateTime'],
        s.localMoment.toUtc().toIso8601String().split('.').first,
      );
    });

    test(
      'active() leaves out a notification of the shade with no identifier '
      'or with one that is not ours, and asks the plugin nothing else',
      () async {
        final side = _AndroidSide()..permitted = true;
        side.othersInShade.addAll([
          {'id': null, 'channelId': 'other', 'title': 'Other', 'body': null},
          {'id': 0, 'channelId': 'other', 'title': 'Zero', 'body': null},
        ]);
        final n = side.build(now: DateTime.now);
        await n.start();
        await n.show(fixtureContent(31));
        expect([for (final a in await n.active()) a.key.value], [31]);
        expect(side.calls.last.method, 'getActiveNotifications');
        await n.openSettings();
        expect(side.calls.last.method, 'openAppNotificationSettings');
      },
    );

    test('the time zone is not read before start()', () async {
      final side = _AndroidSide();
      final n = side.build(now: DateTime.now) as PluginNotifications;
      await expectLater(n.timeZoneName(), throwsStateError);
    });

    test('a start() that fails can be tried again', () async {
      final side = _AndroidSide()..initializeFails = true;
      final n = side.build(now: DateTime.now);
      await expectLater(n.start(), throwsA(isA<PlatformException>()));
      expect(n.pending, throwsStateError);
      side.initializeFails = false;
      await n.start();
      expect(await n.pending(), isEmpty);
    });

    test('a notification of another identifier (0, not one of ours) is left '
        'out of pending() and of touches()', () async {
      final side = _AndroidSide()..permitted = true;
      final n = side.build(now: DateTime.now);
      await n.start();
      side.stored[0] = {'id': 0, 'title': 't', 'body': 'b', 'payload': 'p'};
      expect(await n.pending(), isEmpty);
      final touches = <NotificationTouch>[];
      final subscription = n.touches.listen(touches.add);
      await n.show(fixtureContent(1));
      await side.touch(NotificationKey(1));
      side.inShade[0] = {};
      await side._fromAndroid(
        'didReceiveNotificationResponse',
        _AndroidSide._response(0, 'p'),
      );
      await pumpEventQueue();
      expect(touches, [
        NotificationTouch(key: NotificationKey(1), opens: 'unit/1'),
      ]);
      await subscription.cancel();
    });

    test('a launch by a notification of another identifier (0, not one of '
        'ours) gives no touch, and start() succeeds', () async {
      final side = _AndroidSide();
      side.launchDetails = {
        'notificationLaunchedApp': true,
        'notificationResponse': _AndroidSide._response(0, 'p'),
      };
      final n = side.build(now: DateTime.now);
      await n.start();
      final touches = <NotificationTouch>[];
      final subscription = n.touches.listen(touches.add);
      await pumpEventQueue();
      expect(touches, isEmpty);
      expect(await n.pending(), isEmpty);
      await subscription.cancel();
    });

    test('a launch that the plugin reports without a response gives no '
        'touch', () async {
      final side = _AndroidSide();
      side.launchDetails = {'notificationLaunchedApp': true};
      final n = side.build(now: DateTime.now);
      await n.start();
      final touches = <NotificationTouch>[];
      final subscription = n.touches.listen(touches.add);
      await pumpEventQueue();
      expect(touches, isEmpty);
      await subscription.cancel();
    });
  });

  group('the plugins stay behind our interface:', () {
    test('the adapter is the only file of lib/ that imports '
        'flutter_local_notifications, flutter_timezone or timezone', () {
      // A directive, from its keyword to its semicolon, that names one of
      // the packages anywhere: also in the "if (...)" clause of a
      // conditional import or export (wave-2-review-f-scheduler.md, S2).
      final imports = RegExp(
        r'''^\s*(?:import|export)\b[^;]*?['"]package:(flutter_local_notifications|flutter_timezone|timezone)/''',
        multiLine: true,
      );
      // Fixture texts: a conditional import names the package in its
      // second address, on one line or on two.
      expect(
        imports.hasMatch(
          "import 'dart:core' if (dart.library.io) "
          "'package:timezone/timezone.dart';",
        ),
        isTrue,
      );
      expect(
        imports.hasMatch(
          "import 'stub.dart'\n"
          "    if (dart.library.io) 'package:flutter_timezone/x.dart';",
        ),
        isTrue,
      );
      expect(
        imports.hasMatch(
          "export 'stub.dart' if (dart.library.io) "
          "'package:flutter_local_notifications/x.dart';",
        ),
        isTrue,
      );
      expect(
        imports.hasMatch(
          "import 'stub.dart' if (dart.library.io) "
          "'package:universal_ccr_checklist/x.dart';\n"
          "// package:timezone/ in a comment\n",
        ),
        isFalse,
      );
      // An export of the packages is seen as an import is
      // (correction-review-c-notifications.md, S1); a fixture text.
      expect(
        imports.hasMatch("export 'package:timezone/timezone.dart';"),
        isTrue,
      );
      expect(
        imports.hasMatch(
          "export 'package:flutter_local_notifications/x.dart' show X;",
        ),
        isTrue,
      );
      expect(
        imports.hasMatch(
          "export 'package:universal_ccr_checklist/platform/x.dart';",
        ),
        isFalse,
      );
      final importers = [
        for (final f in Directory('lib').listSync(recursive: true))
          if (f is File &&
              f.path.endsWith('.dart') &&
              imports.hasMatch(f.readAsStringSync()))
            f.path,
      ];
      expect(importers, [
        'lib/platform/notifications/plugin_notifications.dart',
      ]);
    });
  });

  group('the notifications of this platform:', () {
    test('Android: the adapter of the plugin', () {
      expect(notificationsOfThisPlatform(), isA<PluginNotifications>());
    });

    test('Linux: the fake, which has no notification', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      expect(notificationsOfThisPlatform(), isA<FakeNotifications>());
    });
  });
}

void main() {
  group('FakeNotifications:', _fakeTests);
  group('PluginNotifications on a simulated Android:', _pluginTests);
}
