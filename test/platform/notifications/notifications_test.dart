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
//    a TEST FIXTURE modelled on FlutterLocalNotificationsPlugin.java of
//    version 23.0.4 (pub cache): a schedule under an identifier replaces the
//    one stored under it, cancel() removes the stored notification and the
//    shown one, a touch on a shown notification takes it out of the shade
//    (autoCancel, the plugin's default). What the Android system does with
//    the alarm is not seen here: integration_test/cell_notification_test.dart
//    and the device run see it.
//
// Every title, body, channel, "opens", time zone, date and time is an
// invented TEST FIXTURE, not a value or a text of the application.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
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

  /// The diver touches the shown notification [key].
  Future<void> touch(NotificationKey key, String opens);
}

const fixtureChannel = NotificationChannel(
  id: 'fixture-channel',
  name: 'Fixture channel',
  description: 'A channel of the tests',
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
      await notifications.start();
      await notifications.show(fixtureContent(5));
      expect(phone.shownKeys, [5]);
      await notifications.cancel(NotificationKey(5));
      expect(phone.shownKeys, isEmpty);
    });

    test('cancelAll() removes every pending and shown notification', () async {
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
      await notifications.show(fixtureContent(2));
      await notifications.cancelAll();
      expect(await notifications.pending(), isEmpty);
      expect(phone.shownKeys, isEmpty);
    });

    test('show() puts a notification in the shade at once and replaces the '
        'pending notification of the same key', () async {
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(6), now, 30));
      await notifications.show(fixtureContent(6));
      expect(phone.shownKeys, [6]);
      expect(await notifications.pending(), isEmpty);
    });

    test('scheduling and showing need no permission', () async {
      phone.permitted = false;
      await notifications.start();
      expect(await notifications.isPermitted(), isFalse);
      expect(
        await notifications.schedule(fixtureOn(fixtureContent(1), now, 30)),
        ScheduleOutcome.scheduled,
      );
      await notifications.show(fixtureContent(2));
      expect(phone.shownKeys, [2]);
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

    test('a touch on a shown notification comes through touches()', () async {
      await notifications.start();
      final touches = <NotificationTouch>[];
      final subscription = notifications.touches.listen(touches.add);
      await notifications.show(fixtureContent(8));
      await phone.touch(NotificationKey(8), 'unit/8');
      await pumpEventQueue();
      expect(touches, [
        NotificationTouch(key: NotificationKey(8), opens: 'unit/8'),
      ]);
      await subscription.cancel();
    });
  });

  group('$name, the touch that started the application:', () {
    test('touches() gives it first, once, also to a listener that comes '
        'after start()', () async {
      final phone = makePhone();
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
      await phone.touch(NotificationKey(13), 'unit/13');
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
  Future<void> touch(NotificationKey key, String opens) async =>
      _fake!.touch(key);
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

    test('keys are equal by their number and ordered by it', () {
      expect(NotificationKey(5), NotificationKey(5));
      expect(NotificationKey(5).hashCode, NotificationKey(5).hashCode);
      expect(NotificationKey(5), isNot(NotificationKey(6)));
      expect(NotificationKey(5).compareTo(NotificationKey(6)), lessThan(0));
      expect(NotificationKey(5).toString(), 'NotificationKey(5)');
    });

    test('the values are equal by what they hold', () {
      const other = NotificationChannel(id: 'o', name: 'O', description: 'D');
      expect(fixtureChannel, isNot(other));
      expect(
        fixtureChannel.hashCode,
        const NotificationChannel(
          id: 'fixture-channel',
          name: 'Fixture channel',
          description: 'A channel of the tests',
        ).hashCode,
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

  static Map<String, Object?> _response(int id, String payload) => {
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
        return true;
      case 'getNotificationAppLaunchDetails':
        return launchDetails ?? {'notificationLaunchedApp': false};
      case 'zonedSchedule':
        stored[_id(args)] = args as Map<Object?, Object?>;
        return null;
      case 'show':
        inShade[_id(args)] = args as Map<Object?, Object?>;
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
    }
    throw MissingPluginException(call.method);
  }

  @override
  set permitted(bool value) => _permitted = value;

  @override
  set grantsWhenAsked(bool value) => _grants = value;

  @override
  List<int> get shownKeys => inShade.keys.toList()..sort();

  @override
  Future<void> touch(NotificationKey key, String opens) async {
    inShade.remove(key.value);
    await _fromAndroid(
      'didReceiveNotificationResponse',
      _response(key.value, opens),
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
        expect((n as PluginNotifications).timeZoneName, 'Europe/Paris');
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
      },
    );

    test('a time zone that the time zone database does not know: the moment '
        'is the local time of the process, given in UTC', () async {
      final side = _AndroidSide(zone: 'Nowhere/Fixture');
      final n = side.build(now: DateTime.now);
      await n.start();
      expect((n as PluginNotifications).timeZoneName, 'Etc/UTC');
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

    test('the time zone is not known before start()', () {
      final side = _AndroidSide();
      final n = side.build(now: DateTime.now) as PluginNotifications;
      expect(n.timeZoneName, isNull);
    });

    test('a start() that fails can be tried again', () async {
      final side = _AndroidSide()..zoneFails = true;
      final n = side.build(now: DateTime.now);
      await expectLater(n.start(), throwsA(isA<PlatformException>()));
      expect(n.pending, throwsStateError);
      side.zoneFails = false;
      await n.start();
      expect(await n.pending(), isEmpty);
    });

    test('a notification of another identifier (0, not one of ours) is left '
        'out of pending() and of touches()', () async {
      final side = _AndroidSide();
      final n = side.build(now: DateTime.now);
      await n.start();
      side.stored[0] = {'id': 0, 'title': 't', 'body': 'b', 'payload': 'p'};
      expect(await n.pending(), isEmpty);
      final touches = <NotificationTouch>[];
      final subscription = n.touches.listen(touches.add);
      await side.touch(NotificationKey(1), 'unit/1');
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
