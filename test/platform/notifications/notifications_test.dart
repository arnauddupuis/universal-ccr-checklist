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
//    (autoCancel, the plugin's default); a schedule in an exact mode while
//    the phone refuses exact alarms throws `exact_alarms_not_permitted` and
//    stores nothing (checkCanScheduleExactAlarms before setupAlarm; what the
//    device probe of wave 1 saw on Android 16), and the settings of the
//    exact alarms open only while they are refused
//    (requestExactAlarmsPermission); and, as Android does, the cancel of a
//    group summary that is in the shade takes every child of its group out
//    of the shade with it (decision D104 (a); the review of K14, M1:
//    NotificationManagerService.java of android16-release, lines 9487 to
//    9493 and 11436 to 11466). What the Android system does with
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
import 'package:universal_ccr_checklist/platform/notifications/notification_groups.dart';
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

  /// The keys of the notifications in the notification shade, but the
  /// summaries of the groups (read by [shownSummaryKeys]).
  List<int> get shownKeys;

  /// The keys of the summaries of the groups in the notification shade
  /// (decision D103 (b)).
  List<int> get shownSummaryKeys;

  /// Every pending notification, the summaries included: its key and the
  /// instant (UTC) its alarm rings at.
  Map<int, DateTime> get pendingMoments;

  /// Every posting and scheduling the phone was asked for, children and
  /// summaries, in order.
  List<Posting> get postings;

  /// The diver swipes the shown notification [key] away (no touch).
  void swipe(NotificationKey key);

  /// The application starts again on the same phone: new notifications of
  /// the application, not started, over what the phone keeps.
  Notifications restart({required DateTime Function() now});

  /// The diver touches the shown notification [key]: what the touch gives
  /// back is what that notification carries.
  Future<void> touch(NotificationKey key);

  /// The alarm of the system rings for every pending notification whose
  /// moment is not after the clock given to [build].
  void fire();

  /// The alarm of the pending child [key] alone rings: the alarm of the
  /// summary of its group is late.
  void fireOne(NotificationKey key);

  /// The alarm of the pending summary of [group] alone rings: the alarm of
  /// the child of the same moment has not run yet, and the child is still
  /// pending (decision D105).
  void fireSummary(NotificationGroup group);

  /// The keys of the summaries the phone was asked to cancel, in order
  /// (decision D104 (a)). On the phone, the cancel of a summary in the
  /// shade takes every child of its group out of the shade with it.
  List<int> get summaryCancels;

  /// How many times the settings of the notifications of the application
  /// were opened in the settings of the phone.
  int get settingsOpened;

  /// Whether the phone lets the application set alarms at an exact time.
  set exactPermitted(bool value);

  /// What the diver chooses in the settings of the exact alarms.
  set grantsExactInSettings(bool value);

  /// How many times the settings of the exact alarms were opened.
  int get exactSettingsOpened;
}

/// One posting or scheduling that the phone was asked for.
typedef Posting = ({int key, String? group, bool summary, bool scheduled});

/// A second channel of the tests: another group.
const otherChannel = NotificationChannel(
  id: 'fixture-other',
  name: 'Fixture other',
  description: 'Another channel of the tests',
  importance: NotificationImportance.high,
  usage: NotificationUsage.alarm,
);

final fixtureGroup = NotificationGroup.of(fixtureChannel);
final otherGroup = NotificationGroup.of(otherChannel);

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

/// A notification of [otherChannel] (TEST FIXTURE).
NotificationContent otherContent(int key) => NotificationContent(
  key: NotificationKey(key),
  title: 'Other',
  body: 'Other body of $key',
  opens: 'timer/$key',
  channel: otherChannel,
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
        () => notifications.scheduleExact(
          fixtureContent(1),
          now.add(const Duration(minutes: 1)),
        ),
        notifications.canScheduleExact,
        notifications.openExactAlarmSettings,
        () => notifications.show(fixtureContent(1)),
        () => notifications.cancel(NotificationKey(1)),
        notifications.cancelAll,
        notifications.pending,
        notifications.active,
        notifications.openSettings,
        notifications.setAgainAtStart,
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

  group('$name, an alert at an exact moment (the end of a timer):', () {
    late Phone phone;
    late DateTime now;
    late Notifications notifications;

    setUp(() async {
      phone = makePhone();
      // TEST FIXTURE: a moment of the clock that is not a whole second, in
      // the future of the real clock (the plugin judges the future on it).
      now = DateTime.now().add(const Duration(days: 1, milliseconds: 250));
      notifications = phone.build(now: () => now);
    });

    List<int> pendingKeys(List<PendingNotification> p) => [
      for (final n in p) n.key.value,
    ];

    test('with exact alarms permitted it is scheduled and pending, and '
        'rings at its moment: never before the instant asked, and within '
        'one second after it', () async {
      phone.permitted = true;
      phone.exactPermitted = true;
      await notifications.start();
      // TEST FIXTURE: an instant 90.3 s ahead.
      final instant = now.add(const Duration(seconds: 90, milliseconds: 300));
      expect(
        await notifications.scheduleExact(fixtureContent(41), instant),
        ExactScheduleOutcome.scheduled,
      );
      expect(pendingKeys(await notifications.pending()), [41]);
      now = instant.subtract(const Duration(microseconds: 1));
      phone.fire();
      expect(phone.shownKeys, isEmpty);
      now = instant;
      phone.fire();
      expect(phone.shownKeys, isEmpty, reason: 'rounded up to the second');
      now = instant.add(const Duration(seconds: 1));
      phone.fire();
      expect(phone.shownKeys, [41]);
      expect(await notifications.pending(), isEmpty);
    });

    test('what the cancel at the join relies on (round K18): an alert that '
        'has rung is in the shade and no longer pending (the receiver posts '
        'it, then takes its entry out of the list: ScheduledNotification'
        'Receiver.java and FlutterLocalNotificationsPlugin.java 23.0.4, '
        'lines 258 to 274); the cancel of ANOTHER pending alert takes its '
        'alarm off, nothing rings at its moment, and the alert that has rung '
        'stays in the shade', () async {
      phone.permitted = true;
      phone.exactPermitted = true;
      await notifications.start();
      // TEST FIXTURES: two instants, 60 s and 180 s ahead.
      final first = now.add(const Duration(seconds: 60));
      final second = now.add(const Duration(seconds: 180));
      await notifications.scheduleExact(fixtureContent(41), first);
      await notifications.scheduleExact(fixtureContent(42), second);
      now = first.add(const Duration(seconds: 1));
      phone.fire();
      expect(phone.shownKeys, [41]);
      expect(pendingKeys(await notifications.pending()), [42]);
      expect([for (final a in await notifications.active()) a.key.value], [41]);
      await notifications.cancel(NotificationKey(42));
      expect(await notifications.pending(), isEmpty);
      expect(phone.pendingMoments.keys, isNot(contains(42)));
      now = second.add(const Duration(seconds: 1));
      phone.fire();
      expect(phone.shownKeys, [41]);
    });

    test('with exact alarms refused NOTHING is scheduled, never an inexact '
        'alarm instead, and a pending notification of the same key stays as '
        'it was', () async {
      phone.permitted = true;
      phone.exactPermitted = false;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(43), now, 30));
      final instant = now.add(const Duration(minutes: 3));
      expect(
        await notifications.scheduleExact(fixtureContent(42), instant),
        ExactScheduleOutcome.exactAlarmsRefused,
      );
      expect(
        await notifications.scheduleExact(
          fixtureContent(43, title: 'Other'),
          instant,
        ),
        ExactScheduleOutcome.exactAlarmsRefused,
      );
      final pending = await notifications.pending();
      expect(pendingKeys(pending), [43]);
      expect(pending.single.title, 'Title');
      now = instant.add(const Duration(minutes: 10));
      phone.fire();
      expect(phone.shownKeys, isEmpty);
    });

    test('an instant that is not after now is not scheduled; one second '
        'ahead is', () async {
      phone.exactPermitted = true;
      await notifications.start();
      expect(
        await notifications.scheduleExact(fixtureContent(44), now),
        ExactScheduleOutcome.momentPassed,
      );
      expect(
        await notifications.scheduleExact(
          fixtureContent(44),
          now.subtract(const Duration(seconds: 5)),
        ),
        ExactScheduleOutcome.momentPassed,
      );
      expect(await notifications.pending(), isEmpty);
      expect(
        await notifications.scheduleExact(
          fixtureContent(44),
          now.add(const Duration(seconds: 1)),
        ),
        ExactScheduleOutcome.scheduled,
      );
    });

    test('it needs no permission to post notifications, and without it '
        'nothing reaches the shade when its moment comes', () async {
      phone.permitted = false;
      phone.exactPermitted = true;
      await notifications.start();
      final instant = now.add(const Duration(seconds: 30));
      expect(
        await notifications.scheduleExact(fixtureContent(45), instant),
        ExactScheduleOutcome.scheduled,
      );
      now = instant.add(const Duration(seconds: 2));
      phone.fire();
      expect(phone.shownKeys, isEmpty);
      expect(await notifications.pending(), isEmpty);
    });

    test('a key replaces what is pending under it, of either kind, and '
        'cancel() takes it off; show() replaces it too', () async {
      phone.permitted = true;
      phone.exactPermitted = true;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(46), now, 30));
      await notifications.scheduleExact(
        fixtureContent(46, title: 'Exact'),
        now.add(const Duration(minutes: 1)),
      );
      var pending = await notifications.pending();
      expect(pendingKeys(pending), [46]);
      expect(pending.single.title, 'Exact');
      await notifications.schedule(
        fixtureOn(fixtureContent(46, title: 'Day'), now, 30),
      );
      pending = await notifications.pending();
      expect(pendingKeys(pending), [46]);
      expect(pending.single.title, 'Day');
      await notifications.scheduleExact(
        fixtureContent(47),
        now.add(const Duration(minutes: 1)),
      );
      await notifications.scheduleExact(
        fixtureContent(48),
        now.add(const Duration(minutes: 1)),
      );
      await notifications.cancel(NotificationKey(47));
      expect(pendingKeys(await notifications.pending()), [46, 48]);
      await notifications.show(fixtureContent(48));
      expect(pendingKeys(await notifications.pending()), [46]);
      expect(phone.shownKeys, [48]);
      now = now.add(const Duration(minutes: 2));
      phone.fire();
      expect(phone.shownKeys, [48]);
    });

    test('whether exact alarms are permitted is what the phone says; their '
        'settings open only while they are refused, and what the diver '
        'chooses there is read again', () async {
      phone.exactPermitted = false;
      phone.grantsExactInSettings = true;
      await notifications.start();
      expect(await notifications.canScheduleExact(), isFalse);
      await notifications.openExactAlarmSettings();
      expect(phone.exactSettingsOpened, 1);
      expect(await notifications.canScheduleExact(), isTrue);
      await notifications.openExactAlarmSettings();
      expect(phone.exactSettingsOpened, 1);
    });

    test(
      'a diver who refuses in the settings leaves exact alarms refused',
      () async {
        phone.exactPermitted = false;
        phone.grantsExactInSettings = false;
        await notifications.start();
        await notifications.openExactAlarmSettings();
        expect(phone.exactSettingsOpened, 1);
        expect(await notifications.canScheduleExact(), isFalse);
      },
    );

    // A new process (decision D108 (c), round K17): the pending list of the
    // plugin does not prove that the alarm of an entry is set (after a
    // force-stop the entry is kept and the alarm is gone:
    // docs/step-7/cell-reminders.md, section 4), so the start sets again
    // what it holds in an exact mode, and says what it set.
    test('FIELD-44 REQUIREMENTS.md, line 92: "The phone also alerts when the '
        'application is in the background or the phone is locked." A new '
        'process: start() sets again, at its moment, the alarm of each '
        'notification scheduled exact and still pending further ahead than '
        'the margin (decision D111 (a): THE MARGIN below), the '
        'summary of its group first, and lists each in setAgainAtStart() '
        'with its content and its moment; not one scheduled inexact, not '
        'one whose moment has passed; once only', () async {
      phone.permitted = true;
      phone.exactPermitted = true;
      await notifications.start();
      expect(await notifications.setAgainAtStart(), isEmpty);
      // TEST FIXTURES: a first end 2 s ahead, a second 3 min 0.4 s ahead.
      final soon = now.add(const Duration(seconds: 2));
      final later = now.add(const Duration(minutes: 3, milliseconds: 400));
      await notifications.scheduleExact(fixtureContent(51), soon);
      await notifications.scheduleExact(otherContent(52), later);
      await notifications.schedule(fixtureOn(fixtureContent(53), now, 3));
      final pending = phone.pendingMoments;
      // The first end passes while no process runs; its alarm has not rung.
      now = now.add(const Duration(seconds: 5));
      final again = phone.restart(now: () => now);
      final from = phone.postings.length;
      await again.start();
      final other = otherGroup.key;
      expect(phone.postings.sublist(from), [
        (
          key: otherGroup.summaryKey.value,
          group: other,
          summary: true,
          scheduled: true,
        ),
        (key: 52, group: other, summary: false, scheduled: true),
      ]);
      expect(await again.setAgainAtStart(), [
        ExactAlarmSetAgain(
          content: otherContent(52),
          moment: exactMomentOf(later),
        ),
      ]);
      expect(phone.pendingMoments, pending, reason: 'the same moments');
      await again.start();
      expect(phone.postings, hasLength(from + 2), reason: 'once only');
      now = later.add(const Duration(seconds: 1));
      phone.fire();
      expect(phone.shownKeys, [51, 52]);
    });

    // THE MARGIN (decision D111 (a), round K17b): Android delayed an alarm
    // set less than about five seconds ahead, whoever set it
    // (`min_futurity=+5s0ms`, docs/step-7/trip-release-package-15.md,
    // "Results to read first", 1), and the start of K17 made late an alarm
    // that was still set and would have rung on time. At its start the layer
    // sets again only what is further ahead than setAgainAtStartMargin.
    test('the margin of the start is ten seconds (decision D111 (a): twice '
        'the min_futurity=+5s0ms that the cloud device read, '
        'trip-release-package-15.md)', () {
      expect(setAgainAtStartMargin, const Duration(seconds: 10));
    });

    // The moment of the new process, before the end of the alert (TEST
    // FIXTURES): further ahead than the margin, then at it, nearer, at the
    // end itself and after it.
    for (final (before, setAgain) in const [
      (Duration(seconds: 30), true),
      (Duration(seconds: 10, milliseconds: 1), true),
      (Duration(seconds: 10), false),
      (Duration(seconds: 9), false),
      (Duration(seconds: 3), false),
      (Duration(milliseconds: 500), false),
      (Duration.zero, false),
      (Duration(seconds: -1), false),
    ]) {
      test('FIELD-44 REQUIREMENTS.md, line 92: "The phone also alerts when '
          'the application is in the background or the phone is locked." A '
          'new process started $before before the end of an exact '
          'notification still pending: ${setAgain ? 'start() sets its alarm '
                    'again, and its summary\'s, and lists it' : 'NOTHING '
                    'reaches the phone for it nor for its summary, and '
                    'setAgainAtStart() is empty'} (decision D111 (a)); '
          '${before > Duration.zero ? 'it then rings once, at its moment '
                    '(on this side of the phone, which knows no minimum '
                    'delay of Android)' : 'nothing is set at a moment that '
                    'has passed'}', () async {
        phone.permitted = true;
        phone.exactPermitted = true;
        await notifications.start();
        final end = now.add(const Duration(minutes: 3));
        await notifications.scheduleExact(otherContent(57), end);
        final moment = exactMomentOf(end);
        final pending = phone.pendingMoments;
        now = moment.subtract(before);
        final again = phone.restart(now: () => now);
        final from = phone.postings.length;
        await again.start();
        if (setAgain) {
          expect(phone.postings.sublist(from), [
            (
              key: otherGroup.summaryKey.value,
              group: otherGroup.key,
              summary: true,
              scheduled: true,
            ),
            (key: 57, group: otherGroup.key, summary: false, scheduled: true),
          ]);
          expect(await again.setAgainAtStart(), [
            ExactAlarmSetAgain(content: otherContent(57), moment: moment),
          ]);
        } else {
          expect(phone.postings.sublist(from), isEmpty);
          expect(await again.setAgainAtStart(), isEmpty);
        }
        expect(phone.pendingMoments, pending, reason: 'the same moments');
        if (before > Duration.zero) {
          now = moment.subtract(const Duration(milliseconds: 1));
          phone.fire();
          expect(phone.shownKeys, isEmpty, reason: 'never before its moment');
        }
        if (now.isBefore(moment)) now = moment;
        phone.fire();
        expect(phone.shownKeys, [57]);
        phone.fire();
        expect(phone.shownKeys, [57], reason: 'once');
      });
    }

    test('FIELD-44 REQUIREMENTS.md, line 92: "The phone also alerts when the '
        'application is in the background or the phone is locked." The '
        'summary follows the margin by its own moment: a group with one end '
        '3 s ahead and one 30 s ahead at the start of a new process: the '
        'child 30 s ahead is set again and listed; the summary, pending at '
        'the nearer end, and the child 3 s ahead are not touched (decision '
        'D111 (a))', () async {
      phone.permitted = true;
      phone.exactPermitted = true;
      await notifications.start();
      // TEST FIXTURES: two ends of one group.
      final near = exactMomentOf(now.add(const Duration(minutes: 3)));
      final far = near.add(const Duration(seconds: 27));
      await notifications.scheduleExact(otherContent(58), near);
      await notifications.scheduleExact(otherContent(59), far);
      final pending = phone.pendingMoments;
      expect(pending[otherGroup.summaryKey.value], near);
      now = near.subtract(const Duration(seconds: 3));
      final again = phone.restart(now: () => now);
      final from = phone.postings.length;
      await again.start();
      expect(phone.postings.sublist(from), [
        (key: 59, group: otherGroup.key, summary: false, scheduled: true),
      ]);
      expect(await again.setAgainAtStart(), [
        ExactAlarmSetAgain(content: otherContent(59), moment: far),
      ]);
      expect(phone.pendingMoments, pending, reason: 'the same moments');
    });

    test('a new process while the phone refuses the exact alarms: nothing is '
        'set again, and setAgainAtStart() is empty', () async {
      phone.exactPermitted = true;
      await notifications.start();
      await notifications.scheduleExact(
        otherContent(54),
        now.add(const Duration(minutes: 3)),
      );
      phone.exactPermitted = false;
      final again = phone.restart(now: () => now);
      final from = phone.postings.length;
      await again.start();
      expect(phone.postings.sublist(from), isEmpty);
      expect(await again.setAgainAtStart(), isEmpty);
      expect((await again.pending()).single.key, NotificationKey(54));
    });
  });

  group('$name, the groups of the notifications (decision D103 (b); '
      'FIELD-42, REQUIREMENTS.md line 92: "End of a timer: the application '
      'shows it, vibrates and plays a sound"):', () {
    late Phone phone;
    late DateTime now;
    late Notifications notifications;

    setUp(() async {
      phone = makePhone();
      now = DateTime.now();
      notifications = phone.build(now: () => now);
    });

    final summary = fixtureGroup.summaryKey.value;

    List<int> pendingKeys(List<PendingNotification> p) => [
      for (final n in p) n.key.value,
    ];

    Posting child(int key, {bool scheduled = false}) => (
      key: key,
      group: fixtureGroup.key,
      summary: false,
      scheduled: scheduled,
    );
    Posting summaryOf(NotificationGroup g, {bool scheduled = false}) => (
      key: g.summaryKey.value,
      group: g.key,
      summary: true,
      scheduled: scheduled,
    );

    test('show() posts the summary of the group of the channel, then the '
        'child, both in that group; active() lists the child only', () async {
      phone.permitted = true;
      await notifications.start();
      expect(await notifications.show(fixtureContent(5)), ShowOutcome.shown);
      expect(phone.postings, [summaryOf(fixtureGroup), child(5)]);
      expect(phone.shownKeys, [5]);
      expect(phone.shownSummaryKeys, [summary]);
      expect([for (final a in await notifications.active()) a.key.value], [5]);
      // A second child: the summary is in the shade already.
      await notifications.show(fixtureContent(6));
      expect(phone.postings.last, child(6));
      expect(phone.shownSummaryKeys, [summary]);
    });

    test('without the permission show() posts nothing: no summary', () async {
      phone.permitted = false;
      await notifications.start();
      expect(
        await notifications.show(fixtureContent(5)),
        ShowOutcome.notAllowed,
      );
      expect(phone.postings, isEmpty);
      expect(phone.shownSummaryKeys, isEmpty);
    });

    test('schedule() schedules the summary for the same moment, then the '
        'child; pending() does not list the summary', () async {
      await notifications.start();
      final n = fixtureOn(fixtureContent(7), now, 30);
      expect(await notifications.schedule(n), ScheduleOutcome.scheduled);
      expect(phone.postings, [
        summaryOf(fixtureGroup, scheduled: true),
        child(7, scheduled: true),
      ]);
      expect(phone.pendingMoments.keys.toSet(), {7, summary});
      expect(phone.pendingMoments[summary], phone.pendingMoments[7]);
      expect(pendingKeys(await notifications.pending()), [7]);
    });

    test('scheduleExact() schedules the summary for the same moment, then '
        'the child; refused, it schedules neither', () async {
      phone.exactPermitted = true;
      await notifications.start();
      final instant = now.add(const Duration(seconds: 90, milliseconds: 300));
      expect(
        await notifications.scheduleExact(fixtureContent(41), instant),
        ExactScheduleOutcome.scheduled,
      );
      expect(phone.postings, [
        summaryOf(fixtureGroup, scheduled: true),
        child(41, scheduled: true),
      ]);
      expect(phone.pendingMoments, {
        41: exactMomentOf(instant),
        summary: exactMomentOf(instant),
      });
      expect(pendingKeys(await notifications.pending()), [41]);
      await notifications.cancel(NotificationKey(41));
      expect(phone.pendingMoments, isEmpty);
      phone.exactPermitted = false;
      expect(
        await notifications.scheduleExact(fixtureContent(42), instant),
        ExactScheduleOutcome.exactAlarmsRefused,
      );
      expect(phone.pendingMoments, isEmpty);
    });

    test('the cancel of the last child of a group removes its summary, '
        'pending and shown; the cancel of one child of two keeps it', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
      await notifications.schedule(fixtureOn(fixtureContent(2), now, 30));
      await notifications.cancel(NotificationKey(1));
      expect(phone.pendingMoments.keys.toSet(), {2, summary});
      await notifications.cancel(NotificationKey(2));
      expect(phone.pendingMoments, isEmpty);
      await notifications.show(fixtureContent(3));
      await notifications.show(fixtureContent(4));
      await notifications.cancel(NotificationKey(3));
      expect(phone.shownKeys, [4]);
      expect(phone.shownSummaryKeys, [summary]);
      await notifications.cancel(NotificationKey(4));
      expect(phone.shownKeys, isEmpty);
      expect(phone.shownSummaryKeys, isEmpty);
    });

    test('a child shown and one pending: the cancel of the shown one takes '
        'the summary out of the shade and keeps it pending for the other; '
        'the cancel of the pending one keeps it in the shade', () async {
      phone.permitted = true;
      await notifications.start();
      final later = fixtureOn(fixtureContent(2), now, 30);
      await notifications.show(fixtureContent(1));
      await notifications.schedule(later);
      expect(phone.shownSummaryKeys, [summary]);
      expect(phone.pendingMoments[summary], phone.pendingMoments[2]);
      await notifications.cancel(NotificationKey(1));
      expect(phone.shownSummaryKeys, isEmpty);
      expect(phone.pendingMoments[summary], phone.pendingMoments[2]);
      await notifications.show(fixtureContent(1));
      final at = phone.pendingMoments[2];
      await notifications.cancel(NotificationKey(2));
      expect(phone.shownSummaryKeys, [summary]);
      // Decision D104 (a): left to ring while a child is in the shade.
      expect(phone.pendingMoments, {summary: at});
    });

    test('children at several moments: the summary is pending at the '
        'earliest, and moves to the next when that child is '
        'cancelled', () async {
      await notifications.start();
      final last = fixtureOn(fixtureContent(1), now, 30);
      final first = fixtureOn(fixtureContent(2), now, 10);
      final middle = fixtureOn(fixtureContent(3), now, 20);
      await notifications.schedule(last);
      expect(phone.pendingMoments[summary], phone.pendingMoments[1]);
      await notifications.schedule(first);
      expect(phone.pendingMoments[summary], phone.pendingMoments[2]);
      await notifications.schedule(middle);
      expect(phone.pendingMoments[summary], phone.pendingMoments[2]);
      await notifications.cancel(NotificationKey(2));
      expect(phone.pendingMoments[summary], phone.pendingMoments[3]);
    });

    test('two channels: two groups, each with its summary; a cancel in one '
        'leaves the other', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.show(fixtureContent(8));
      await notifications.show(otherContent(9));
      expect(phone.postings, [
        summaryOf(fixtureGroup),
        child(8),
        summaryOf(otherGroup),
        (key: 9, group: otherGroup.key, summary: false, scheduled: false),
      ]);
      expect(phone.shownSummaryKeys.toSet(), {
        summary,
        otherGroup.summaryKey.value,
      });
      await notifications.cancel(NotificationKey(8));
      expect(phone.shownSummaryKeys, [otherGroup.summaryKey.value]);
      expect(phone.shownKeys, [9]);
    });

    test('cancelAll() removes the summaries too', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(1), now, 30));
      await notifications.show(fixtureContent(2));
      await notifications.cancelAll();
      expect(phone.pendingMoments, isEmpty);
      expect(phone.shownKeys, isEmpty);
      expect(phone.shownSummaryKeys, isEmpty);
    });

    test('pending() and active() never list a summary, also once the alarms '
        'of the child and of the summary have rung', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.schedule(fixtureOn(fixtureContent(3), now, 1));
      expect(pendingKeys(await notifications.pending()), [3]);
      now = now.add(const Duration(days: 2));
      phone.fire();
      expect(await notifications.pending(), isEmpty);
      expect([for (final a in await notifications.active()) a.key.value], [3]);
      expect(phone.shownSummaryKeys, [summary]);
    });

    test('start() removes a summary that no child needs any more (the diver '
        'swiped its child away while the application did not run), and '
        'keeps the summary of a group that has a child', () async {
      phone.permitted = true;
      await notifications.start();
      await notifications.show(fixtureContent(1));
      await notifications.show(otherContent(2));
      phone.swipe(NotificationKey(1));
      expect(phone.shownSummaryKeys.toSet(), {
        summary,
        otherGroup.summaryKey.value,
      });
      final again = phone.restart(now: () => now);
      await again.start();
      expect(phone.shownSummaryKeys, [otherGroup.summaryKey.value]);
      expect(phone.shownKeys, [2]);
    });

    test('a key of the range kept for the summaries is refused to a '
        'caller', () async {
      phone.permitted = true;
      phone.exactPermitted = true;
      await notifications.start();
      final kept = fixtureContent(NotificationGroup.summariesMinimum);
      await expectLater(notifications.show(kept), throwsArgumentError);
      await expectLater(
        notifications.schedule(fixtureOn(kept, now, 3)),
        throwsArgumentError,
      );
      await expectLater(
        notifications.scheduleExact(kept, now.add(const Duration(minutes: 1))),
        throwsArgumentError,
      );
      expect(phone.postings, isEmpty);
    });
  });

  group('$name, a summary is never cancelled while a child of its group is '
      'in the shade (decision D104 (a); the review of K14, M1: on Android '
      'the cancel of a summary takes every child of its group out of the '
      'shade and stops the alert of the one that sounds). FIELD-42, '
      'REQUIREMENTS.md line 92: "End of a timer: the application shows it, '
      'vibrates and plays a sound"; CHK-46, REQUIREMENTS.md line 179: "The '
      'notification is sent once per cell and per limit":', () {
    late Phone phone;
    late DateTime now;
    late Notifications notifications;

    setUp(() async {
      phone = makePhone()
        ..permitted = true
        ..exactPermitted = true;
      now = DateTime.now();
      notifications = phone.build(now: () => now);
    });

    final reminders = fixtureGroup.summaryKey.value;
    final timers = otherGroup.summaryKey.value;

    /// The end of the timer [key] (a TEST FIXTURE of [otherChannel], the
    /// channel of an alarm) rings and is left in the shade.
    Future<void> timerEnded(int key) async {
      await notifications.scheduleExact(
        otherContent(key),
        now.add(const Duration(minutes: 2)),
      );
      now = now.add(const Duration(minutes: 3));
      phone.fire();
      expect(phone.shownKeys, contains(key));
      expect(phone.shownSummaryKeys, [timers]);
    }

    test('timers: the end of a first timer in the shade, a second timer '
        'stopped: the first is still in the shade with its summary, nothing '
        'was cancelled under the key of the summary, and the pending summary '
        'is left to ring', () async {
      await notifications.start();
      await timerEnded(21);
      final ends = now.add(const Duration(minutes: 5));
      await notifications.scheduleExact(otherContent(22), ends);
      expect(phone.pendingMoments[timers], exactMomentOf(ends));
      // Stop (TimerAlerts.cancel of lib/startup/timer_alerts_wiring.dart).
      await notifications.cancel(NotificationKey(22));
      expect(phone.shownKeys, [21]);
      expect(phone.shownSummaryKeys, [timers]);
      expect(phone.summaryCancels, isEmpty);
      expect(phone.pendingMoments, {timers: exactMomentOf(ends)});
    });

    test('timers: a pending summary LEFT ALONE rings while a child is shown '
        '(the review of K14b, S-C): the end of a first timer in the shade, a '
        'second timer stopped, its moment comes and the summary left for it '
        'rings: the first end and the summary are still in the shade, '
        'nothing was cancelled under the key of the summary', () async {
      await notifications.start();
      await timerEnded(11);
      final ends = now.add(const Duration(minutes: 5));
      await notifications.scheduleExact(otherContent(12), ends);
      await notifications.cancel(NotificationKey(12));
      expect(phone.pendingMoments, {timers: exactMomentOf(ends)});
      now = now.add(const Duration(minutes: 6));
      phone.fire();
      expect(phone.pendingMoments, isEmpty);
      expect(phone.shownKeys, [11]);
      expect(phone.shownSummaryKeys, [timers]);
      expect(phone.summaryCancels, isEmpty);
    });

    test('timers: "Run again" on a second timer (a cancel of its key, then '
        'an exact schedule under it: scheduleEnd of lib/startup/'
        'timer_alerts_wiring.dart) while the end of a first is in the '
        'shade: the first stays with its summary; the summary is pending at '
        'the new end, moved under its key without a cancel', () async {
      await notifications.start();
      await timerEnded(21);
      await notifications.scheduleExact(
        otherContent(22),
        now.add(const Duration(minutes: 5)),
      );
      final again = now.add(const Duration(minutes: 9));
      await notifications.cancel(NotificationKey(22));
      await notifications.scheduleExact(otherContent(22), again);
      expect(phone.shownKeys, [21]);
      expect(phone.shownSummaryKeys, [timers]);
      expect(phone.summaryCancels, isEmpty);
      expect(phone.pendingMoments, {
        22: exactMomentOf(again),
        timers: exactMomentOf(again),
      });
    });

    test('cell reminders: one in the shade, one pending; the pending one '
        'cancelled (a cell changed): the one in the shade stays with its '
        'summary, nothing was cancelled under the key of the summary, and '
        'the pending summary is left to ring', () async {
      await notifications.start();
      await notifications.show(fixtureContent(1));
      await notifications.schedule(fixtureOn(fixtureContent(2), now, 10));
      final at = phone.pendingMoments[2];
      await notifications.cancel(NotificationKey(2));
      expect(phone.shownKeys, [1]);
      expect(phone.shownSummaryKeys, [reminders]);
      expect(phone.summaryCancels, isEmpty);
      expect(phone.pendingMoments, {reminders: at});
    });

    test('cell reminders: one in the shade; the EARLIEST pending one '
        'cancelled, a later one stays pending: the pending summary is now '
        'for the later moment, the one in the shade is untouched, nothing '
        'was cancelled under the key of the summary', () async {
      await notifications.start();
      await notifications.show(fixtureContent(1));
      await notifications.schedule(fixtureOn(fixtureContent(3), now, 20));
      await notifications.schedule(fixtureOn(fixtureContent(2), now, 10));
      expect(phone.pendingMoments[reminders], phone.pendingMoments[2]);
      await notifications.cancel(NotificationKey(2));
      expect(phone.shownKeys, [1]);
      expect(phone.shownSummaryKeys, [reminders]);
      expect(phone.summaryCancels, isEmpty);
      expect(phone.pendingMoments.keys.toSet(), {3, reminders});
      expect(phone.pendingMoments[reminders], phone.pendingMoments[3]);
    });

    test('a start with a child in the shade, its summary in the shade and '
        'no child pending cancels nothing', () async {
      await notifications.start();
      await notifications.show(fixtureContent(1));
      final again = phone.restart(now: () => now);
      await again.start();
      expect(phone.shownKeys, [1]);
      expect(phone.shownSummaryKeys, [reminders]);
      expect(phone.summaryCancels, isEmpty);
    });

    test('a start with a summary alone in the shade (its child swiped away, '
        'none pending) removes it', () async {
      await notifications.start();
      await notifications.show(fixtureContent(1));
      phone.swipe(NotificationKey(1));
      final again = phone.restart(now: () => now);
      await again.start();
      expect(phone.shownSummaryKeys, isEmpty);
      expect(phone.summaryCancels, [reminders]);
    });

    test(
      'cancel() of a key kept for the summaries cancels nothing: it is '
      'no caller\'s notification, and the summary and its children stay',
      () async {
        await notifications.start();
        await notifications.show(fixtureContent(1));
        await notifications.schedule(fixtureOn(fixtureContent(2), now, 10));
        final pending = phone.pendingMoments;
        await notifications.cancel(fixtureGroup.summaryKey);
        expect(phone.shownKeys, [1]);
        expect(phone.shownSummaryKeys, [reminders]);
        expect(phone.pendingMoments, pending);
        expect(phone.summaryCancels, isEmpty);
      },
    );

    test('a pending summary whose alarm is late, with children in the shade: '
        'the start leaves it; when it rings the summary is in the shade '
        'again and no child is lost', () async {
      await notifications.start();
      await notifications.show(fixtureContent(1));
      await notifications.schedule(fixtureOn(fixtureContent(2), now, 1));
      final at = phone.pendingMoments[reminders];
      now = now.add(const Duration(days: 2));
      phone.fireOne(NotificationKey(2));
      expect(phone.shownKeys, [1, 2]);
      final again = phone.restart(now: () => now);
      await again.start();
      expect(phone.shownKeys, [1, 2]);
      expect(phone.shownSummaryKeys, [reminders]);
      expect(phone.summaryCancels, isEmpty);
      expect(phone.pendingMoments, {reminders: at});
      phone.fire();
      expect(phone.pendingMoments, isEmpty);
      expect(phone.shownKeys, [1, 2]);
      expect(phone.shownSummaryKeys, [reminders]);
      expect(phone.summaryCancels, isEmpty);
    });
  });

  group('$name, a summary is not cancelled while a child of its group is '
      'due (decision D105; the review of K14b, S-A: the summary and the '
      'child of one moment ring as two alarms, and a cancel of the summary '
      'between the two takes the child that is being posted out of the '
      'shade, with its sound). FIELD-42, REQUIREMENTS.md line 92: "End of a '
      'timer: the application shows it, vibrates and plays a sound"; '
      'CHK-46, REQUIREMENTS.md line 179: "The notification is sent once per '
      'cell and per limit":', () {
    late Phone phone;
    late DateTime now;
    late Notifications notifications;

    setUp(() async {
      phone = makePhone()
        ..permitted = true
        ..exactPermitted = true;
      now = DateTime.now();
      notifications = phone.build(now: () => now);
    });

    final reminders = fixtureGroup.summaryKey.value;
    final timers = otherGroup.summaryKey.value;

    /// The operations of the layer that may run between the two alarms:
    /// the application starts (a process started again); the cancel of
    /// another key (a button of another timer); a schedule of another one
    /// of the same group (another timer started; the pass of the reminders
    /// at a return to the front schedules again what is pending).
    final operations = <String, Future<void> Function({required bool timer})>{
      'a start': ({required timer}) async {
        notifications = phone.restart(now: () => now);
        await notifications.start();
      },
      'the cancel of another key': ({required timer}) =>
          notifications.cancel(NotificationKey(99)),
      'a schedule of another one': ({required timer}) async {
        if (timer) {
          await notifications.scheduleExact(
            otherContent(33),
            now.add(const Duration(minutes: 30)),
          );
        } else {
          await notifications.schedule(fixtureOn(fixtureContent(3), now, 10));
        }
      },
    };

    // How long after the moment of the child the operation runs: at the
    // moment itself, 2 s after it, and near the end of dueMargin (the review
    // of K14c, S-4: the contract tests tried only 2 s). TEST FIXTURES,
    // INVENTED.
    for (final after in const [
      Duration.zero,
      Duration(seconds: 2),
      Duration(seconds: 29),
    ]) {
      for (final MapEntry(key: what, value: operation) in operations.entries) {
        test('timers: the summary of the end of a timer has rung, the alarm of '
            'the timer has not run yet (its end still pending), and $what '
            'runs ${after.inSeconds} s after its moment: the summary is not '
            'cancelled; then the end is posted, in the shade with its '
            'summary; later, the end swiped away, the next operation removes '
            'the lone summary', () async {
          await notifications.start();
          final ends = now.add(const Duration(minutes: 2));
          await notifications.scheduleExact(otherContent(31), ends);
          now = exactMomentOf(ends).add(after);
          phone.fireSummary(otherGroup);
          expect(phone.shownSummaryKeys, [timers]);
          expect(phone.shownKeys, isEmpty);
          expect(phone.pendingMoments.keys, contains(31));
          await operation(timer: true);
          expect(phone.summaryCancels, isEmpty);
          expect(phone.shownSummaryKeys, [timers]);
          phone.fireOne(NotificationKey(31));
          expect(phone.shownKeys, [31]);
          expect(phone.shownSummaryKeys, [timers]);
          expect(phone.summaryCancels, isEmpty);
          phone.swipe(NotificationKey(31));
          now = now.add(const Duration(minutes: 1));
          await notifications.cancel(NotificationKey(98));
          expect(phone.shownSummaryKeys, isEmpty);
          expect(phone.summaryCancels, [timers]);
        });

        test('cell reminders: the summary of a reminder has rung, the alarm of '
            'the reminder has not run yet, and $what runs ${after.inSeconds} s '
            'after its moment: the summary is not cancelled; then the '
            'reminder is posted, in the shade with its summary; later, the '
            'reminder swiped away, the next operation removes the lone '
            'summary', () async {
          await notifications.start();
          await notifications.schedule(fixtureOn(fixtureContent(1), now, 1));
          now = phone.pendingMoments[1]!.add(after);
          phone.fireSummary(fixtureGroup);
          expect(phone.shownSummaryKeys, [reminders]);
          expect(phone.shownKeys, isEmpty);
          expect(phone.pendingMoments.keys, contains(1));
          await operation(timer: false);
          expect(phone.summaryCancels, isEmpty);
          expect(phone.shownSummaryKeys, [reminders]);
          phone.fireOne(NotificationKey(1));
          expect(phone.shownKeys, [1]);
          expect(phone.shownSummaryKeys, [reminders]);
          expect(phone.summaryCancels, isEmpty);
          phone.swipe(NotificationKey(1));
          now = now.add(const Duration(minutes: 1));
          await notifications.cancel(NotificationKey(98));
          expect(phone.shownSummaryKeys, isEmpty);
          expect(phone.summaryCancels, [reminders]);
        });
      }
    }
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
  bool _exact = false;
  bool _grantsExact = false;

  @override
  Notifications build({
    required DateTime Function() now,
    NotificationTouch? launchedBy,
  }) => _fake = FakeNotifications(
    now: now,
    permitted: _permitted,
    grantsWhenAsked: _grants,
    exactPermitted: _exact,
    grantsExactInSettings: _grantsExact,
    launchedBy: launchedBy,
  );

  @override
  set exactPermitted(bool value) {
    _exact = value;
    _fake?.exactPermitted = value;
  }

  @override
  set grantsExactInSettings(bool value) {
    _grantsExact = value;
    _fake?.grantsExactInSettings = value;
  }

  @override
  int get exactSettingsOpened => _fake!.exactSettingsOpened;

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
  List<int> get shownSummaryKeys => [
    for (final s in _fake!.summariesShown) s.key.value,
  ];

  @override
  Map<int, DateTime> get pendingMoments => {
    for (final n in _fake!.scheduled)
      n.content.key.value: n.localMoment.toUtc(),
    for (final n in _fake!.scheduledExact) n.content.key.value: n.moment,
    for (final s in _fake!.summariesPending) s.key.value: s.moment!.instant,
  };

  @override
  List<Posting> get postings => [
    for (final p in _fake!.postings)
      (
        key: p.key.value,
        group: p.group.key,
        summary: p.summary,
        scheduled: p.moment != null,
      ),
  ];

  @override
  void swipe(NotificationKey key) => _fake!.swipe(key);

  @override
  Notifications restart({required DateTime Function() now}) =>
      _fake = _fake!.restarted();

  @override
  Future<void> touch(NotificationKey key) async => _fake!.touch(key);

  @override
  void fire() => _fake!.fire();

  @override
  void fireOne(NotificationKey key) => _fake!.fireOne(key);

  @override
  void fireSummary(NotificationGroup group) => _fake!.fireSummary(group);

  @override
  List<int> get summaryCancels => [
    for (final k in _fake!.summaryCancels) k.value,
  ];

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

    test('forceStopped(): the phone after a force-stop keeps every entry '
        'pending and has lost every alarm (docs/step-7/cell-reminders.md, '
        'section 4): nothing rings until it is set again; the start sets '
        'again the exact ones further ahead than the margin, but those of '
        'setAgainFails; a '
        'schedule, a show or a cancel under the key ends the loss', () async {
      fake.exactPermitted = true;
      fake.permitted = true;
      // TEST FIXTURES: three ends 1 min ahead.
      final end = now.add(const Duration(minutes: 1));
      for (final key in [61, 62, 63]) {
        await fake.scheduleExact(otherContent(key), end);
      }
      await fake.schedule(fixtureOn(fixtureContent(64), now, 1));
      final stopped = fake.forceStopped();
      expect(stopped.alarmsLost, [
        for (final k in [61, 62, 63, 64]) NotificationKey(k),
      ]);
      expect(stopped.summaryAlarmsLost, hasLength(2));
      stopped.setAgainFails.add(NotificationKey(62));
      await stopped.start();
      expect(
        [for (final s in await stopped.setAgainAtStart()) s.content.key.value],
        [61, 63],
      );
      expect(stopped.alarmsLost, [NotificationKey(62), NotificationKey(64)]);
      expect(stopped.summaryAlarmsLost, [fixtureGroup]);
      expect(
        [for (final p in stopped.setAgainAtStartPostings) p.key.value],
        [otherGroup.summaryKey.value, 61, 63],
      );
      expect(() => stopped.fireOne(NotificationKey(62)), throwsStateError);
      expect(() => stopped.fireSummary(fixtureGroup), throwsStateError);
      now = now.add(const Duration(days: 2));
      stopped.fire();
      expect([for (final c in stopped.shown) c.key.value], [61, 63]);
      expect(
        [for (final p in await stopped.pending()) p.key.value],
        [62, 64],
        reason: 'listed pending, never rung',
      );
      await stopped.cancel(NotificationKey(62));
      expect(stopped.alarmsLost, [NotificationKey(64)]);
    });

    test('FIELD-44 REQUIREMENTS.md, line 92: "The phone also alerts when the '
        'application is in the background or the phone is locked." '
        'forceStopped() then a start 3 s before the end (nearer than the '
        'margin, decision D111 (a)): nothing is set again, the alarm and '
        'the summary\'s stay lost, setAgainAtStart() is empty; a schedule '
        'under the key ends the loss and it rings once (at its moment on '
        'this fake, which knows no minimum delay of Android)', () async {
      fake.exactPermitted = true;
      fake.permitted = true;
      // TEST FIXTURE: an end 1 min ahead.
      final end = exactMomentOf(now.add(const Duration(minutes: 1)));
      await fake.scheduleExact(otherContent(66), end);
      now = end.subtract(const Duration(seconds: 3));
      final stopped = fake.forceStopped();
      final from = stopped.postings.length;
      await stopped.start();
      expect(stopped.setAgainAtStartPostings, isEmpty);
      expect(stopped.postings, hasLength(from));
      expect(await stopped.setAgainAtStart(), isEmpty);
      expect(stopped.alarmsLost, [NotificationKey(66)]);
      expect(stopped.summaryAlarmsLost, [otherGroup]);
      await stopped.scheduleExact(otherContent(66), end);
      expect(stopped.alarmsLost, isEmpty);
      now = end;
      stopped.fire();
      expect([for (final c in stopped.shown) c.key.value], [66]);
      stopped.fire();
      expect(stopped.shown, hasLength(1));
    });

    test('restarted() keeps the alarms: the start sets the exact ones again '
        'all the same, once, and each rings once', () async {
      fake.exactPermitted = true;
      fake.permitted = true;
      final end = now.add(const Duration(minutes: 1));
      await fake.scheduleExact(otherContent(65), end);
      final again = fake.restarted();
      expect(again.alarmsLost, isEmpty);
      await again.start();
      await again.start();
      expect(again.setAgainAtStartPostings, hasLength(2));
      now = end.add(const Duration(seconds: 1));
      again.fire();
      expect([for (final c in again.shown) c.key.value], [65]);
      again.fire();
      expect(again.shown, hasLength(1));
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

  group('the moment of an exact alert, and the values it adds:', () {
    test('exactMomentOf gives the instant in UTC rounded UP to the whole '
        'second: never before the instant asked, less than one second '
        'after it; a whole second stays as it is (run under several values '
        'of TZ)', () {
      // TEST FIXTURES: the instants.
      final whole = DateTime.utc(2030, 5, 10, 8, 0, 30);
      expect(exactMomentOf(whole), whole);
      expect(exactMomentOf(whole).isUtc, isTrue);
      expect(
        exactMomentOf(whole.add(const Duration(milliseconds: 1))),
        whole.add(const Duration(seconds: 1)),
      );
      expect(
        exactMomentOf(whole.add(const Duration(microseconds: 1))),
        whole.add(const Duration(seconds: 1)),
      );
      expect(
        exactMomentOf(whole.add(const Duration(milliseconds: 999))),
        whole.add(const Duration(seconds: 1)),
      );
      final local = DateTime(2030, 7, 1, 9, 15, 2, 283);
      final moment = exactMomentOf(local);
      expect(moment.isUtc, isTrue);
      expect(moment.isBefore(local), isFalse);
      expect(moment.difference(local), lessThan(const Duration(seconds: 1)));
      expect(moment.millisecondsSinceEpoch % 1000, 0);
      expect(
        moment.millisecondsSinceEpoch,
        local.millisecondsSinceEpoch - 283 + 1000,
      );
    });

    test('a channel is compared by its usage too; the default usage is that '
        'of a notification', () {
      expect(fixtureChannel.usage, NotificationUsage.notification);
      const alarm = NotificationChannel(
        id: 'fixture-channel',
        name: 'Fixture channel',
        description: 'A channel of the tests',
        importance: NotificationImportance.defaultImportance,
        usage: NotificationUsage.alarm,
      );
      expect(alarm, isNot(fixtureChannel));
      expect(alarm.hashCode, isNot(fixtureChannel.hashCode));
    });

    test('an exact notification of the fake is compared by its content and '
        'its moment', () {
      final at = DateTime.utc(2030, 5, 10, 8);
      final a = ExactNotification(content: fixtureContent(1), moment: at);
      expect(
        a,
        ExactNotification(content: fixtureContent(1), moment: at.toLocal()),
      );
      expect(
        a.hashCode,
        ExactNotification(
          content: fixtureContent(1),
          moment: at.toLocal(),
        ).hashCode,
      );
      expect(
        a,
        isNot(
          ExactNotification(
            content: fixtureContent(1),
            moment: at.add(const Duration(seconds: 1)),
          ),
        ),
      );
      expect('$a', 'ExactNotification(1, 2030-05-10 08:00:00.000Z)');
    });

    test('the fake keeps each exact alert with its moment, and the alarms '
        'of both kinds ring', () async {
      var now = DateTime.utc(2030, 5, 10, 8);
      final fake = FakeNotifications(
        now: () => now,
        permitted: true,
        exactPermitted: true,
      );
      await fake.start();
      await fake.scheduleExact(
        fixtureContent(2),
        now.add(const Duration(seconds: 59, milliseconds: 1)),
      );
      expect(fake.scheduledExact, [
        ExactNotification(
          content: fixtureContent(2),
          moment: now.add(const Duration(seconds: 60)),
        ),
      ]);
      await fake.schedule(fixtureOn(fixtureContent(1), now, 1));
      now = DateTime.utc(2030, 5, 12);
      fake.fire();
      expect([for (final c in fake.shown) c.key.value], [1, 2]);
      expect(fake.scheduledExact, isEmpty);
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
        final mode =
            ((args as Map<Object?, Object?>)['platformSpecifics']
                    as Map<Object?, Object?>)['scheduleMode']
                as String;
        // checkCanScheduleExactAlarms of FlutterLocalNotificationsPlugin
        // .java throws before setupAlarm stores anything.
        if ((mode.startsWith('exact') || mode == 'alarmClock') &&
            (!_exact || refusesExactAtSchedule)) {
          throw PlatformException(
            code: 'exact_alarms_not_permitted',
            message: 'Exact alarms are not permitted',
          );
        }
        if (failsAtSchedule) throw PlatformException(code: 'fixture');
        if (failsForSummaries && _isSummary(args)) {
          throw PlatformException(code: 'fixture');
        }
        stored[_id(args)] = args;
        return null;
      case 'canScheduleExactNotifications':
        return _exact;
      case 'requestExactAlarmsPermission':
        // requestExactAlarmsPermission of the Java side: the settings of
        // the exact alarms only when the phone refuses them.
        if (!_exact) {
          exactSettingsOpened++;
          _exact = _grantsExact;
        }
        return _exact;
      case 'show':
        if (failsForSummaries && _isSummary(args)) {
          throw PlatformException(code: 'fixture');
        }
        // showNotification calls NotificationManagerCompat.notify, which
        // Android drops without the permission.
        if (_permitted) inShade[_id(args)] = args as Map<Object?, Object?>;
        return null;
      case 'cancel':
        stored.remove(_id(args));
        final gone = inShade.remove(_id(args));
        // Android, at the cancel of a group summary by its application:
        // every child of its group leaves the shade with it, and the
        // alert of the one that sounds stops (the review of K14, M1:
        // NotificationManagerService.java of android16-release, lines 9487
        // to 9493, 11436 to 11466 and 10924). A summary that is only
        // pending has no record in the shade: nothing more goes.
        final specifics = gone?['platformSpecifics'] as Map<Object?, Object?>?;
        if (specifics != null && specifics['setAsGroupSummary'] == true) {
          inShade.removeWhere(
            (_, n) =>
                (n['platformSpecifics']
                    as Map<Object?, Object?>?)?['groupKey'] ==
                specifics['groupKey'],
          );
        }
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
              // notification.getGroup() (getActiveNotifications of the
              // Java side, 23.0.4, line 1811).
              'groupKey':
                  (n['platformSpecifics']
                      as Map<Object?, Object?>?)?['groupKey'],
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

  @override
  List<int> get shownSummaryKeys => [
    for (final k in inShade.keys.toList()..sort())
      if (NotificationGroup.isSummaryKey(NotificationKey(k))) k,
  ];

  @override
  Map<int, DateTime> get pendingMoments => {
    for (final MapEntry(:key, :value) in stored.entries)
      key: _momentOf(value).toUtc(),
  };

  @override
  List<Posting> get postings => [
    for (final c in calls)
      if (c.method == 'show' || c.method == 'zonedSchedule')
        if (c.arguments case final Map<Object?, Object?> args)
          if (args['platformSpecifics'] case final Map<Object?, Object?> a)
            (
              key: args['id']! as int,
              group: a['groupKey'] as String?,
              summary: a['setAsGroupSummary'] == true,
              scheduled: c.method == 'zonedSchedule',
            ),
  ];

  @override
  void swipe(NotificationKey key) {
    if (inShade.remove(key.value) == null) {
      throw StateError('no notification ${key.value} is shown');
    }
  }

  @override
  Notifications restart({required DateTime Function() now}) {
    _now = now;
    launchDetails = null;
    return PluginNotifications(now: now);
  }

  bool _exact = false;
  bool _grantsExact = false;

  /// The Java side refuses the exact mode at the schedule although it said
  /// that the phone permits it (a permission taken back between the two).
  bool refusesExactAtSchedule = false;

  /// The Java side fails a schedule with another error.
  bool failsAtSchedule = false;

  /// The Java side fails every show and schedule of a summary of a group.
  bool failsForSummaries = false;

  static bool _isSummary(Object? arguments) =>
      NotificationGroup.isSummaryKey(NotificationKey(_id(arguments)));

  @override
  int exactSettingsOpened = 0;

  @override
  set exactPermitted(bool value) => _exact = value;

  @override
  set grantsExactInSettings(bool value) => _grantsExact = value;

  /// Notifications in the shade that the plugin did not post: no identifier
  /// (one of another code of the phone), or one that is not ours.
  final List<Map<String, Object?>> othersInShade = [];

  @override
  set permitted(bool value) => _permitted = value;

  @override
  set grantsWhenAsked(bool value) => _grants = value;

  /// The children in the shade; the summaries of the groups are read by
  /// [shownSummaryKeys] (decision D103 (b)).
  @override
  List<int> get shownKeys => [
    for (final k in inShade.keys.toList()..sort())
      if (!NotificationGroup.isSummaryKey(NotificationKey(k))) k,
  ];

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

  @override
  void fireOne(NotificationKey key) {
    final details = stored.remove(key.value);
    if (details == null) {
      throw StateError('no notification ${key.value} is pending');
    }
    if (_permitted) inShade[key.value] = details;
  }

  /// ScheduledNotificationReceiver.onReceive for the summary of [group]
  /// alone (see [fire]).
  @override
  void fireSummary(NotificationGroup group) => fireOne(group.summaryKey);

  @override
  List<int> get summaryCancels => [
    for (final c in calls)
      if (c.method == 'cancel' &&
          NotificationGroup.isSummaryKey(NotificationKey(_id(c.arguments))))
        _id(c.arguments),
  ];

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

    test('start() initialises the plugin with the small icon of the '
        'notifications (decision D78 (g))', () async {
      final side = _AndroidSide();
      final n = side.build(now: DateTime.now);
      await n.start();
      expect(side.lastCall('initialize'), {
        'defaultIcon': '@drawable/ic_notification',
      });
      expect(await (n as PluginNotifications).timeZoneName(), 'Europe/Paris');
    });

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
        expect(
          NotificationPayload.decode(args['payload'] as String?).opens,
          'unit/21',
        );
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

  group('PluginNotifications, the alert of the end of a timer:', () {
    // TEST FIXTURE: an instant 90.3 s after the real clock (the plugin
    // judges the future on it), given as a local time of this process.
    DateTime ahead() =>
        DateTime.now().add(const Duration(seconds: 90, milliseconds: 300));

    const alarmChannel = NotificationChannel(
      id: 'fixture-alarm',
      name: 'Fixture alarm',
      description: 'A channel of the tests',
      importance: NotificationImportance.high,
      usage: NotificationUsage.alarm,
    );

    test('it is given to the plugin in an EXACT mode that rings also while '
        'the phone is idle, at the instant in UTC rounded up to the whole '
        'second, whatever the time zone of the phone and of this process '
        '(run under several values of TZ)', () async {
      for (final zone in [
        'Europe/Paris',
        'Pacific/Auckland',
        'America/New_York',
        'Nowhere/Fixture',
      ]) {
        final side = _AndroidSide(zone: zone).._exact = true;
        final n = side.build(now: DateTime.now);
        await n.start();
        final instant = ahead();
        expect(instant.isUtc, isFalse);
        expect(
          await n.scheduleExact(fixtureContent(51), instant),
          ExactScheduleOutcome.scheduled,
        );
        final args = side.lastCall('zonedSchedule');
        final specifics = args['platformSpecifics'] as Map<Object?, Object?>;
        expect(specifics['scheduleMode'], 'exactAllowWhileIdle', reason: zone);
        expect(args['timeZoneName'], tz.UTC.name, reason: zone);
        expect(tz.UTC.currentTimeZone.offset, Duration.zero);
        final asked = DateTime.parse('${args['scheduledDateTime']}Z');
        expect(asked.isBefore(instant), isFalse, reason: zone);
        expect(
          asked.difference(instant),
          lessThan(const Duration(seconds: 1)),
          reason: zone,
        );
        expect(asked.millisecondsSinceEpoch % 1000, 0, reason: zone);
        expect(asked, exactMomentOf(instant), reason: zone);
        expect(args['id'], 51);
        expect(
          NotificationPayload.decode(args['payload'] as String?).opens,
          'unit/51',
        );
      }
    });

    test('with exact alarms refused the plugin is asked to schedule nothing: '
        'no inexact alarm in its place', () async {
      final side = _AndroidSide().._exact = false;
      final n = side.build(now: DateTime.now);
      await n.start();
      expect(
        await n.scheduleExact(fixtureContent(52), ahead()),
        ExactScheduleOutcome.exactAlarmsRefused,
      );
      expect([
        for (final c in side.calls) c.method,
      ], isNot(contains('zonedSchedule')));
      expect(side.stored, isEmpty);
    });

    test('a refusal of the exact mode by the Android side at the schedule '
        '(a permission taken back between two calls) says that exact '
        'alarms are refused, and stores nothing; another error goes on to '
        'the caller', () async {
      final side = _AndroidSide()
        .._exact = true
        ..refusesExactAtSchedule = true;
      final n = side.build(now: DateTime.now);
      await n.start();
      expect(
        await n.scheduleExact(fixtureContent(53), ahead()),
        ExactScheduleOutcome.exactAlarmsRefused,
      );
      expect(side.stored, isEmpty);
      side
        ..refusesExactAtSchedule = false
        ..failsAtSchedule = true;
      await expectLater(
        n.scheduleExact(fixtureContent(53), ahead()),
        throwsA(isA<PlatformException>()),
      );
      expect(side.stored, isEmpty);
    });

    test('a new process: the alarm set again at the start is the same '
        'schedule, under the same identifier, in the exact mode that rings '
        'while idle, with the same title, text and payload; one that the '
        'Android side fails to set again is NOT listed, and the start still '
        'completes', () async {
      final side = _AndroidSide().._exact = true;
      final n = side.build(now: DateTime.now);
      await n.start();
      final end = ahead();
      await n.scheduleExact(otherContent(55), end);
      await n.scheduleExact(otherContent(56), end);
      final stored = Map.of(side.stored);
      var again = side.restart(now: DateTime.now);
      side.calls.clear();
      await again.start();
      final setAgain = [
        for (final c in side.calls)
          if (c.method == 'zonedSchedule') c.arguments as Map<Object?, Object?>,
      ];
      expect(
        [for (final a in setAgain) a['id']],
        [otherGroup.summaryKey.value, 55, 56],
      );
      for (final a in setAgain) {
        final before = stored[a['id']]!;
        for (final field in [
          'title',
          'body',
          'payload',
          'scheduledDateTime',
          'timeZoneName',
          'platformSpecifics',
        ]) {
          expect(a[field], before[field], reason: '${a['id']} $field');
        }
        expect(
          (a['platformSpecifics']! as Map<Object?, Object?>)['scheduleMode'],
          'exactAllowWhileIdle',
        );
      }
      expect(
        [for (final s in await again.setAgainAtStart()) s.content],
        [otherContent(55), otherContent(56)],
      );
      expect(side.calls.where((c) => c.method == 'cancel'), isEmpty);

      side.failsAtSchedule = true;
      again = side.restart(now: DateTime.now);
      await again.start();
      expect(await again.setAgainAtStart(), isEmpty);
      expect([for (final p in await again.pending()) p.key.value], [55, 56]);
    });

    test('an instant that the clock of the plugin finds passed (after our '
        'clock found it ahead) is not scheduled', () async {
      final side = _AndroidSide().._exact = true;
      // Our clock is a day behind the clock of the phone: TEST FIXTURE.
      final n = side.build(
        now: () => DateTime.now().subtract(const Duration(days: 1)),
      );
      await n.start();
      expect(
        await n.scheduleExact(
          fixtureContent(54),
          DateTime.now().subtract(const Duration(hours: 1)),
        ),
        ExactScheduleOutcome.momentPassed,
      );
      expect(side.stored, isEmpty);
    });

    test('FIELD-42, the part "vibrates and plays a sound", as the alert asks '
        'it of the phone (heard and felt on a device only): REQUIREMENTS.md, '
        'line 92: "the application shows it, vibrates and plays a sound". A '
        'channel of the alarm usage asks for its sound with the alarm usage '
        'of Android, its vibration, the category alarm and the high '
        'importance given (decision D61 (h)); a channel of the default '
        'usage (the cell reminders) is given as before', () async {
      final side = _AndroidSide()
        .._exact = true
        ..permitted = true;
      final n = side.build(now: DateTime.now);
      await n.start();
      final content = NotificationContent(
        key: NotificationKey(55),
        title: 'Title',
        body: 'Body',
        opens: 'timer/1',
        channel: alarmChannel,
      );
      await n.scheduleExact(content, ahead());
      await n.show(content);
      for (final method in ['zonedSchedule', 'show']) {
        final specifics =
            side.lastCall(method)['platformSpecifics'] as Map<Object?, Object?>;
        expect(specifics['channelId'], 'fixture-alarm', reason: method);
        expect(
          specifics['audioAttributesUsage'],
          AudioAttributesUsage.alarm.value,
          reason: method,
        );
        expect(specifics['playSound'], isTrue, reason: method);
        expect(specifics['enableVibration'], isTrue, reason: method);
        expect(specifics['category'], 'alarm', reason: method);
        expect(specifics['importance'], Importance.high.value, reason: method);
        expect(specifics['priority'], Priority.high.value, reason: method);
      }
      await n.show(fixtureContent(56));
      final reminder =
          side.lastCall('show')['platformSpecifics'] as Map<Object?, Object?>;
      expect(
        reminder['audioAttributesUsage'],
        AudioAttributesUsage.notification.value,
      );
      expect(reminder['category'], isNull);
      expect(reminder['priority'], Priority.defaultPriority.value);
    });

    test('whether exact alarms are permitted, and their settings, are asked '
        'of the plugin', () async {
      final side = _AndroidSide();
      final n = side.build(now: DateTime.now);
      await n.start();
      expect(await n.canScheduleExact(), isFalse);
      expect(side.calls.last.method, 'canScheduleExactNotifications');
      await n.openExactAlarmSettings();
      expect(side.calls.last.method, 'requestExactAlarmsPermission');
    });
  });

  group('PluginNotifications, the groups as the plugin is asked for them '
      '(decision D103 (b)):', () {
    const alarmChannel = NotificationChannel(
      id: 'fixture-alarm',
      name: 'Fixture alarm',
      description: 'A channel of the tests',
      importance: NotificationImportance.high,
      usage: NotificationUsage.alarm,
    );

    Map<Object?, Object?> specificsOf(MethodCall c) =>
        (c.arguments as Map<Object?, Object?>)['platformSpecifics']!
            as Map<Object?, Object?>;

    test('FIELD-42, REQUIREMENTS.md line 92 ("End of a timer: the '
        'application shows it, vibrates and plays a sound"): show() hands '
        'the plugin the summary, then the child, of the group of the '
        'channel: the summary is set as the summary with the behaviour '
        '"children" and the title of the name of the channel; the child has '
        'the behaviour "all"; every other field is the same', () async {
      for (final channel in [fixtureChannel, alarmChannel]) {
        final side = _AndroidSide()..permitted = true;
        final n = side.build(now: DateTime.now);
        await n.start();
        await n.show(
          NotificationContent(
            key: NotificationKey(61),
            title: 'Title',
            body: 'Body',
            opens: 'timer/61',
            channel: channel,
          ),
        );
        final shows = [
          for (final c in side.calls)
            if (c.method == 'show') c,
        ];
        expect(shows, hasLength(2), reason: channel.id);
        final group = NotificationGroup.of(channel);
        final summary = shows.first.arguments as Map<Object?, Object?>;
        final child = shows.last.arguments as Map<Object?, Object?>;
        expect(summary['id'], group.summaryKey.value);
        expect(summary['title'], channel.name);
        expect(summary['body'], isNull);
        expect(child['id'], 61);
        final s = specificsOf(shows.first);
        final c = specificsOf(shows.last);
        expect(s['groupKey'], group.key, reason: channel.id);
        expect(s['setAsGroupSummary'], isTrue, reason: channel.id);
        expect(
          s['groupAlertBehavior'],
          GroupAlertBehavior.children.index,
          reason: channel.id,
        );
        expect(c['groupKey'], group.key, reason: channel.id);
        expect(c['setAsGroupSummary'], isFalse, reason: channel.id);
        expect(
          c['groupAlertBehavior'],
          GroupAlertBehavior.all.index,
          reason: channel.id,
        );
        Map<Object?, Object?> rest(Map<Object?, Object?> m) => {
          for (final MapEntry(:key, :value) in m.entries)
            if (key != 'setAsGroupSummary' && key != 'groupAlertBehavior')
              key: value,
        };
        expect(rest(s), rest(c), reason: channel.id);
        expect(
          NotificationPayload.decode(summary['payload'] as String?).summary,
          isTrue,
        );
      }
    });

    test('the summary of an exact alert is scheduled in the exact mode, the '
        'summary of a schedule() in the inexact mode, each for the moment of '
        'its child', () async {
      final side = _AndroidSide().._exact = true;
      final n = side.build(now: DateTime.now);
      await n.start();
      await n.scheduleExact(
        NotificationContent(
          key: NotificationKey(62),
          title: 'Title',
          body: 'Body',
          opens: 'timer/62',
          channel: alarmChannel,
        ),
        DateTime.now().add(const Duration(minutes: 2)),
      );
      await n.schedule(fixtureOn(fixtureContent(63), DateTime.now(), 5));
      final schedules = [
        for (final c in side.calls)
          if (c.method == 'zonedSchedule') c,
      ];
      expect(
        [
          for (final c in schedules)
            (c.arguments as Map<Object?, Object?>)['id'],
        ],
        [
          NotificationGroup.of(alarmChannel).summaryKey.value,
          62,
          fixtureGroup.summaryKey.value,
          63,
        ],
      );
      expect(
        [for (final c in schedules) specificsOf(c)['scheduleMode']],
        [
          'exactAllowWhileIdle',
          'exactAllowWhileIdle',
          'inexactAllowWhileIdle',
          'inexactAllowWhileIdle',
        ],
      );
      expect(
        side.pendingMoments[NotificationGroup.of(alarmChannel)
            .summaryKey
            .value],
        side.pendingMoments[62],
      );
      expect(
        side.pendingMoments[fixtureGroup.summaryKey.value],
        side.pendingMoments[63],
      );
    });

    test('a notification that the plugin stored before this round (its '
        'payload is what it opens, nothing else) is listed as it was, and '
        'is in no group: no summary is made for it', () async {
      final side = _AndroidSide();
      final n = side.build(now: DateTime.now);
      side.stored[17] = {
        'id': 17,
        'title': 'Old',
        'body': 'Old body',
        'payload': 'unit/17',
        'timeZoneName': 'Europe/Paris',
        'scheduledDateTime': '2099-01-01T09:00:00',
      };
      await n.start();
      expect(await n.pending(), [
        PendingNotification(
          key: NotificationKey(17),
          title: 'Old',
          body: 'Old body',
          opens: 'unit/17',
        ),
      ]);
      expect(side.stored.keys, [17]);
      await n.cancel(NotificationKey(17));
      expect(side.stored, isEmpty);
    });

    test('a touch on a summary is given to no one', () async {
      final side = _AndroidSide()..permitted = true;
      final n = side.build(now: DateTime.now);
      await n.start();
      final touches = <NotificationTouch>[];
      final subscription = n.touches.listen(touches.add);
      await n.show(fixtureContent(64));
      await side.touch(fixtureGroup.summaryKey);
      await side.touch(NotificationKey(64));
      await pumpEventQueue();
      expect(touches, [
        NotificationTouch(key: NotificationKey(64), opens: 'unit/64'),
      ]);
      await subscription.cancel();
    });

    test('an error of the plugin on a summary is let go: the child is shown '
        'and scheduled as before', () async {
      final side = _AndroidSide()
        ..permitted = true
        .._exact = true
        ..failsForSummaries = true;
      final n = side.build(now: DateTime.now);
      await n.start();
      expect(await n.show(fixtureContent(65)), ShowOutcome.shown);
      expect(
        await n.scheduleExact(
          fixtureContent(66),
          DateTime.now().add(const Duration(minutes: 1)),
        ),
        ExactScheduleOutcome.scheduled,
      );
      expect(
        await n.schedule(fixtureOn(fixtureContent(67), DateTime.now(), 3)),
        ScheduleOutcome.scheduled,
      );
      expect(side.shownKeys, [65]);
      expect(side.shownSummaryKeys, isEmpty);
      expect(side.pendingMoments.keys.toSet(), {66, 67});
      await n.cancel(NotificationKey(65));
      expect(side.shownKeys, isEmpty);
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
