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

// What the adapter of the plugin hands to flutter_local_notifications for a
// notification of each channel of the application (decision D103 (b) and
// (d); docs/step-7/k14-research.md), read without a phone through
// PluginNotifications.detailsOf, field by field.
//
// FIELD-42. REQUIREMENTS.md, line 92, "End of a timer": "the application
// shows it, vibrates and plays a sound… The phone also alerts when the
// application is in the background or the phone is locked." Android 16
// silenced the end of a timer that had no group of its own while another
// notification of the application was in the shade (decision D102 (c),
// D103 (a)); what the phone does with these details is seen on a device
// only (integration_test/timer_background_test.dart, its header).
//
// The fields of today are PINNED here, as they were before the round K14,
// from the code of lib/platform/notifications/plugin_notifications.dart at
// a315f81: a child keeps every one of them.
import 'dart:ui' show Locale;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/platform/notifications/fake_notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/notification_groups.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/platform/notifications/plugin_notifications.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminder_facts.dart';
import 'package:universal_ccr_checklist/startup/cell_reminder_texts.dart';
import 'package:universal_ccr_checklist/startup/timer_alerts_wiring.dart';

import '../../support/app_fixtures.dart' show RecordingLog;

/// Every field of [d], by the name of the plugin (notification_details.dart
/// of flutter_local_notifications 23.0.4, lines 169 to 460).
Map<String, Object?> fieldsOf(AndroidNotificationDetails d) => {
  'icon': d.icon,
  'channelId': d.channelId,
  'channelName': d.channelName,
  'channelDescription': d.channelDescription,
  'channelShowBadge': d.channelShowBadge,
  'importance': d.importance,
  'channelBypassDnd': d.channelBypassDnd,
  'priority': d.priority,
  'playSound': d.playSound,
  'sound': d.sound,
  'enableVibration': d.enableVibration,
  'enableLights': d.enableLights,
  'vibrationPattern': d.vibrationPattern,
  'styleInformation': d.styleInformation,
  'groupKey': d.groupKey,
  'setAsGroupSummary': d.setAsGroupSummary,
  'groupAlertBehavior': d.groupAlertBehavior,
  'autoCancel': d.autoCancel,
  'ongoing': d.ongoing,
  'requestPromotedOngoing': d.requestPromotedOngoing,
  'shortCriticalText': d.shortCriticalText,
  'silent': d.silent,
  'color': d.color,
  'largeIcon': d.largeIcon,
  'onlyAlertOnce': d.onlyAlertOnce,
  'showWhen': d.showWhen,
  'when': d.when,
  'usesChronometer': d.usesChronometer,
  'chronometerCountDown': d.chronometerCountDown,
  'showProgress': d.showProgress,
  'maxProgress': d.maxProgress,
  'progress': d.progress,
  'indeterminate': d.indeterminate,
  'ledColor': d.ledColor,
  'ledOnMs': d.ledOnMs,
  'ledOffMs': d.ledOffMs,
  'ticker': d.ticker,
  'channelAction': d.channelAction,
  'visibility': d.visibility,
  'timeoutAfter': d.timeoutAfter,
  'category': d.category,
  'fullScreenIntent': d.fullScreenIntent,
  'shortcutId': d.shortcutId,
  'additionalFlags': d.additionalFlags,
  'actions': d.actions,
  'subText': d.subText,
  'tag': d.tag,
  'colorized': d.colorized,
  'number': d.number,
  'audioAttributesUsage': d.audioAttributesUsage,
  'dismissIsolate': d.dismissIsolate,
};

/// The fields of a notification of [channel] as the adapter gave them
/// BEFORE the round K14, but its group: the same for every field the
/// plugin has.
Map<String, Object?> before(NotificationChannel channel) {
  final alarm = channel.usage == NotificationUsage.alarm;
  return {
    'icon': null,
    'channelId': channel.id,
    'channelName': channel.name,
    'channelDescription': channel.description,
    'channelShowBadge': true,
    'importance': alarm ? Importance.high : Importance.defaultImportance,
    'channelBypassDnd': false,
    'priority': alarm ? Priority.high : Priority.defaultPriority,
    'playSound': true,
    'sound': null,
    'enableVibration': true,
    'enableLights': false,
    'vibrationPattern': null,
    'styleInformation': null,
    'autoCancel': true,
    'ongoing': false,
    'requestPromotedOngoing': false,
    'shortCriticalText': null,
    'silent': false,
    'color': null,
    'largeIcon': null,
    'onlyAlertOnce': false,
    'showWhen': true,
    'when': null,
    'usesChronometer': false,
    'chronometerCountDown': false,
    'showProgress': false,
    'maxProgress': 0,
    'progress': 0,
    'indeterminate': false,
    'ledColor': null,
    'ledOnMs': null,
    'ledOffMs': null,
    'ticker': null,
    'channelAction': AndroidNotificationChannelAction.createIfNotExists,
    'visibility': null,
    'timeoutAfter': null,
    'category': alarm ? AndroidNotificationCategory.alarm : null,
    'fullScreenIntent': false,
    'shortcutId': null,
    'additionalFlags': null,
    'actions': null,
    'subText': null,
    'tag': null,
    'colorized': false,
    'number': null,
    'audioAttributesUsage': alarm
        ? AudioAttributesUsage.alarm
        : AudioAttributesUsage.notification,
    'dismissIsolate': null,
  };
}

const _groupFields = {'groupKey', 'setAsGroupSummary', 'groupAlertBehavior'};

Map<String, Object?> withoutGroup(Map<String, Object?> fields) => {
  for (final MapEntry(:key, :value) in fields.entries)
    if (!_groupFields.contains(key)) key: value,
};

/// The two channels of the application, in English: the ends of the
/// timers and the cell reminders.
({NotificationChannel timer, NotificationChannel reminders}) shippedChannels() {
  final alerts = StartedTimerAlerts(
    notifications: FakeNotifications(),
    touches: const Stream.empty(),
    runInProgress: () async => null,
    log: RecordingLog(),
    language: () => const Locale('en'),
  );
  addTearDown(alerts.stop);
  return (
    timer: alerts.channel,
    reminders: cellAgeChannel(
      CellReminderTextsOf(lookupAppLocalizations(const Locale('en'))),
    ),
  );
}

void main() {
  group('a child of each channel of the application', () {
    test('the channels are the two of the application: the ends of the '
        'timers (alarm usage, high importance) and the cell reminders', () {
      final c = shippedChannels();
      expect(c.timer.id, StartedTimerAlerts.channelId);
      expect(c.timer.usage, NotificationUsage.alarm);
      expect(c.timer.importance, NotificationImportance.high);
      expect(c.reminders.id, cellAgeChannelId);
      expect(c.reminders.usage, NotificationUsage.notification);
      expect(c.reminders.importance, cellAgeImportance);
    });

    test('FIELD-42: every field but the group is what it was before the '
        'round K14, field by field', () {
      final c = shippedChannels();
      for (final channel in [c.timer, c.reminders]) {
        final fields = fieldsOf(
          PluginNotifications.detailsOf(channel).android!,
        );
        expect(fields.keys.toSet(), {...before(channel).keys, ..._groupFields});
        expect(withoutGroup(fields), before(channel), reason: channel.id);
        // Before the round: no group, and the defaults of the plugin. The
        // round K14 gives the child the group of its channel (D103 (b)).
        expect(
          fields['groupKey'],
          'ccr-group:${channel.id}',
          reason: channel.id,
        );
        expect(fields['setAsGroupSummary'], isFalse, reason: channel.id);
        expect(
          fields['groupAlertBehavior'],
          GroupAlertBehavior.all,
          reason: channel.id,
        );
      }
    });
  });

  group('the summary of each channel of the application', () {
    test('FIELD-42: set as the summary of the group of its channel, with the '
        'behaviour "children" (it never sounds nor vibrates: '
        'k14-research.md, section 3); every other field is the field of the '
        'child', () {
      final c = shippedChannels();
      for (final channel in [c.timer, c.reminders]) {
        final summary = fieldsOf(
          PluginNotifications.summaryDetailsOf(channel).android!,
        );
        final child = fieldsOf(PluginNotifications.detailsOf(channel).android!);
        expect(summary['groupKey'], child['groupKey'], reason: channel.id);
        expect(summary['groupKey'], NotificationGroup.of(channel).key);
        expect(summary['setAsGroupSummary'], isTrue, reason: channel.id);
        expect(
          summary['groupAlertBehavior'],
          GroupAlertBehavior.children,
          reason: channel.id,
        );
        expect(summary['autoCancel'], isTrue, reason: channel.id);
        expect(withoutGroup(summary), withoutGroup(child), reason: channel.id);
        expect(withoutGroup(summary), before(channel), reason: channel.id);
      }
    });
  });

  group('the keys of the groups and of their summaries', () {
    test('the two channels of the application have two groups, and their '
        'summaries the two largest keys; the table names exactly their two '
        'channels', () {
      final c = shippedChannels();
      final timer = NotificationGroup.of(c.timer);
      final reminders = NotificationGroup.of(c.reminders);
      expect(timer.key, isNot(reminders.key));
      expect(timer.key, 'ccr-group:timer-end');
      expect(reminders.key, 'ccr-group:cell-age');
      expect(timer.summaryKey, NotificationKey(NotificationKey.maximum));
      expect(
        reminders.summaryKey,
        NotificationKey(NotificationKey.maximum - 1),
      );
      expect(NotificationGroup.shippedSummaryKeys.keys.toSet(), {
        StartedTimerAlerts.channelId,
        cellAgeChannelId,
      });
      expect(NotificationGroup.fromKey(timer.key), timer);
      expect(NotificationGroup.fromKey(reminders.key), reminders);
      expect(
        NotificationGroup.fromKey(
          '0|io.github.arnauddupuis.universalccrchecklist|'
          'g:Aggregate_AlertingSection',
        ),
        isNull,
      );
      expect(NotificationGroup.fromKey(null), isNull);
    });

    test('a summary key never meets the key of a timer (every slot) nor of a '
        'row of the cell notifications', () {
      final summaries = [
        for (final v in NotificationGroup.shippedSummaryKeys.values)
          NotificationKey(v),
        NotificationGroup.ofChannelId('fixture-channel').summaryKey,
        NotificationGroup.ofChannelId('').summaryKey,
      ];
      for (final s in summaries) {
        expect(NotificationGroup.isSummaryKey(s), isTrue, reason: '$s');
        expect(s.isRow, isFalse, reason: '$s');
        expect(StartedTimerAlerts.isTimerKey(s), isFalse, reason: '$s');
      }
      for (var slot = 1; slot <= StartedTimerAlerts.slotMaximum; slot++) {
        final key = StartedTimerAlerts.keyOf(slot)!;
        if (NotificationGroup.isSummaryKey(key)) fail('slot $slot: $key');
      }
      expect(
        StartedTimerAlerts.keyBase + StartedTimerAlerts.slotMaximum,
        lessThan(NotificationGroup.summariesMinimum),
      );
      expect(
        NotificationKey.rowsMaximum,
        lessThan(NotificationGroup.summariesMinimum),
      );
      for (final v in [
        NotificationKey.minimum,
        NotificationKey.rowsMaximum,
        NotificationKey.othersMinimum,
        NotificationKey.othersMinimum + 4242,
        NotificationGroup.summariesMinimum - 1,
      ]) {
        expect(NotificationGroup.isSummaryKey(NotificationKey(v)), isFalse);
      }
    });

    test('a channel that the table does not name (a channel of the tests) '
        'gets a summary key of the range, below the two of the '
        'application', () {
      for (final id in ['fixture-channel', 'fixture-other', 'x', '']) {
        final key = NotificationGroup.ofChannelId(id).summaryKey.value;
        expect(key, greaterThanOrEqualTo(NotificationGroup.summariesMinimum));
        expect(key, lessThanOrEqualTo(NotificationKey.maximum - 2));
        expect(NotificationGroup.ofChannelId(id).summaryKey.value, key);
      }
    });
  });

  group('the summary a group needs (planSummary)', () {
    final now = DateTime.utc(2030, 1, 1, 12);
    GroupMoment at(int minutes, {bool exact = false}) =>
        GroupMoment(now.add(Duration(minutes: minutes)), exact: exact);
    GroupState state({
      int shown = 0,
      bool summaryShown = false,
      List<GroupMoment> pending = const [],
      GroupMoment? pendingSummary,
    }) => GroupState(
      shownChildren: shown,
      summaryShown: summaryShown,
      pendingChildren: pending,
      pendingSummary: pendingSummary,
    );

    test('nothing for a group with nothing', () {
      expect(planSummary(state(), now), SummaryPlan.none);
    });
    test('a child shown: the summary is shown', () {
      expect(planSummary(state(shown: 1), now), const SummaryPlan(show: true));
      expect(
        planSummary(state(shown: 2, summaryShown: true), now),
        SummaryPlan.none,
      );
    });
    test('no child shown: a shown summary is removed (and a pending one '
        'scheduled again)', () {
      expect(
        planSummary(state(summaryShown: true), now),
        const SummaryPlan(cancel: true),
      );
      expect(
        planSummary(
          state(summaryShown: true, pending: [at(5)], pendingSummary: at(5)),
          now,
        ),
        SummaryPlan(cancel: true, schedule: at(5)),
      );
    });
    test('children pending: the summary at the earliest moment after now, '
        'exact when a child of that moment is', () {
      expect(
        planSummary(state(pending: [at(30), at(10), at(20)]), now),
        SummaryPlan(schedule: at(10)),
      );
      expect(
        planSummary(state(pending: [at(10), at(10, exact: true)]), now),
        SummaryPlan(schedule: at(10, exact: true)),
      );
      expect(
        planSummary(state(pending: [at(10)], pendingSummary: at(30)), now),
        SummaryPlan(schedule: at(10)),
      );
      expect(
        planSummary(state(pending: [at(10)], pendingSummary: at(10)), now),
        SummaryPlan.none,
      );
      expect(
        planSummary(state(pendingSummary: at(10)), now),
        const SummaryPlan(cancel: true),
      );
    });
    test('a moment that has come and not rung yet: the summary of that '
        'moment is left; none is scheduled in the past', () {
      expect(
        planSummary(state(pending: [at(-1)], pendingSummary: at(-1)), now),
        SummaryPlan.none,
      );
      expect(planSummary(state(pending: [at(-1)]), now), SummaryPlan.none);
      expect(
        planSummary(state(pending: [at(-1), at(5)]), now),
        SummaryPlan(schedule: at(5)),
      );
    });
    test('a child shown and the summary pending at another moment: moved by '
        'a schedule under its key, never cancelled (decision D104 (a))', () {
      expect(
        planSummary(
          state(
            shown: 1,
            summaryShown: true,
            pending: [at(10)],
            pendingSummary: at(20),
          ),
          now,
        ),
        SummaryPlan(schedule: at(10)),
      );
    });
    test('decision D104 (a): a child shown, a pending summary that no '
        'pending child needs any more is left to ring; a summary not shown '
        'is shown, its pending one moved, without a cancel', () {
      expect(
        planSummary(
          state(shown: 1, summaryShown: true, pendingSummary: at(20)),
          now,
        ),
        SummaryPlan.none,
      );
      expect(
        planSummary(
          state(shown: 2, summaryShown: true, pendingSummary: at(-5)),
          now,
        ),
        SummaryPlan.none,
      );
      expect(
        planSummary(state(shown: 1, pendingSummary: at(20)), now),
        const SummaryPlan(show: true),
      );
      expect(
        planSummary(
          state(shown: 1, pending: [at(30)], pendingSummary: at(20)),
          now,
        ),
        SummaryPlan(show: true, schedule: at(30)),
      );
      expect(
        planSummary(state(pending: [at(30)], pendingSummary: at(20)), now),
        SummaryPlan(schedule: at(30)),
      );
    });
    test('decision D105, FIELD-42 (REQUIREMENTS.md line 92: "End of a '
        'timer: the application shows it, vibrates and plays a sound"): '
        'with no child shown, the key of the summary is not cancelled while '
        'a child is pending at a moment within dueMargin of now, on either '
        'side (its alarm rings now, is about to, or is a little late); it '
        'is cancelled as before for a child before now by more than the '
        'margin, or after it by more', () {
      const m = dueMargin;
      const second = Duration(seconds: 1);
      GroupMoment off(Duration d) => GroupMoment(now.add(d), exact: true);
      final summaryAlone = state(summaryShown: true);
      // Inside the margin, before now and at it: no summary to schedule
      // (the moment has come), and no cancel.
      for (final d in [-m, -m + second, -const Duration(seconds: 2), m * 0]) {
        expect(
          planSummary(state(summaryShown: true, pending: [off(d)]), now),
          SummaryPlan.none,
          reason: '$d',
        );
        // A pending summary that no child needs: left too.
        expect(
          planSummary(state(pending: [off(d)], pendingSummary: at(-5)), now),
          SummaryPlan.none,
          reason: '$d',
        );
      }
      // Inside the margin, after now: the summary is scheduled for it,
      // without a cancel.
      for (final d in [second, const Duration(seconds: 2), m - second, m]) {
        expect(
          planSummary(state(summaryShown: true, pending: [off(d)]), now),
          SummaryPlan(schedule: off(d)),
          reason: '$d',
        );
      }
      // Outside the margin: as with no child due.
      expect(planSummary(summaryAlone, now), const SummaryPlan(cancel: true));
      for (final d in [-m - second, -const Duration(minutes: 5)]) {
        expect(
          planSummary(state(summaryShown: true, pending: [off(d)]), now),
          const SummaryPlan(cancel: true),
          reason: '$d',
        );
        expect(
          planSummary(state(pending: [off(d)], pendingSummary: at(-5)), now),
          const SummaryPlan(cancel: true),
          reason: '$d',
        );
      }
      for (final d in [m + second, const Duration(minutes: 5)]) {
        expect(
          planSummary(state(summaryShown: true, pending: [off(d)]), now),
          SummaryPlan(cancel: true, schedule: off(d)),
          reason: '$d',
        );
      }
      expect(isDue(off(-m), now), isTrue);
      expect(isDue(off(m), now), isTrue);
      expect(isDue(off(-m - second), now), isFalse);
      expect(isDue(off(m + second), now), isFalse);
    });
    test('decision D105, FIELD-42 (REQUIREMENTS.md line 92: "End of a '
        'timer: the application shows it, vibrates and plays a sound"): '
        'no child shown, a child due after now and its summary ALREADY '
        'pending at that moment, in the same mode: nothing to do, the '
        'summary is not scheduled again (the review of K14c, S-3: its fault '
        'F2, a due branch that schedules the right summary again)', () {
      // TEST FIXTURES, INVENTED: the moments, within dueMargin after now.
      for (final d in [
        const Duration(seconds: 1),
        const Duration(seconds: 2),
        dueMargin - const Duration(seconds: 1),
        dueMargin,
      ]) {
        for (final exact in [true, false]) {
          final child = GroupMoment(now.add(d), exact: exact);
          expect(isDue(child, now), isTrue, reason: '$d');
          expect(
            planSummary(state(pending: [child], pendingSummary: child), now),
            SummaryPlan.none,
            reason: '$d, exact: $exact',
          );
        }
      }
    });
    test('decision D104 (a): the key of a summary is never cancelled while a '
        'child of its group is in the shade, whatever is pending; with no '
        'child in the shade it is cancelled only to take a summary out of '
        'the shade or a pending one that no child needs', () {
      final moments = <GroupMoment?>[null, at(-5), at(10), at(20)];
      for (final shown in [0, 1, 2]) {
        for (final summaryShown in [false, true]) {
          for (final pendingSummary in moments) {
            for (final pending in <List<GroupMoment>>[
              [],
              [at(-5)],
              [at(10)],
              [at(20), at(10, exact: true)],
            ]) {
              final s = state(
                shown: shown,
                summaryShown: summaryShown,
                pending: pending,
                pendingSummary: pendingSummary,
              );
              final plan = planSummary(s, now);
              final what = '$shown $summaryShown $pendingSummary $pending';
              if (shown > 0) {
                expect(plan.cancel, isFalse, reason: what);
              } else if (plan.cancel) {
                expect(plan.show, isFalse, reason: what);
                expect(
                  summaryShown ||
                      (pendingSummary != null &&
                          !pending.any(
                            (m) =>
                                m.instant.isAfter(now) || m == pendingSummary,
                          )),
                  isTrue,
                  reason: what,
                );
              }
            }
          }
        }
      }
    });
  });

  group('the payload that the adapter gives the plugin', () {
    const channel = NotificationChannel(
      id: 'fixture-channel',
      name: 'Fixture channel',
      description: 'A channel of the tests',
      importance: NotificationImportance.high,
      usage: NotificationUsage.alarm,
    );
    test('it is read back whole: what it opens, the channel, whether it is a '
        'summary, the moment', () {
      for (final p in [
        const NotificationPayload(opens: 'timer/3', channel: channel),
        NotificationPayload(
          opens: 'unit/4',
          channel: channel,
          moment: GroupMoment(DateTime.utc(2030, 1, 2, 3, 4, 5), exact: true),
        ),
        NotificationPayload(
          opens: '',
          channel: channel,
          summary: true,
          moment: GroupMoment(DateTime.utc(2030), exact: false),
        ),
      ]) {
        expect(NotificationPayload.decode(p.encode()), p);
        expect(p.encode(), startsWith(NotificationPayload.mark));
      }
    });
    test('one written before this round, or one that cannot be read, is what '
        'it opens and nothing else', () {
      for (final text in [
        'unit/7',
        'timer/',
        '',
        '${NotificationPayload.mark}{',
      ]) {
        final p = NotificationPayload.decode(text);
        expect(p.opens, text);
        expect(p.group, isNull);
        expect(p.summary, isFalse);
      }
      expect(NotificationPayload.decode(null).opens, '');
    });
  });

  group('the fake keeps the groups as the adapter does, and shows them by '
      'another door', () {
    const channel = NotificationChannel(
      id: 'fixture-channel',
      name: 'Fixture channel',
      description: 'A channel of the tests',
      importance: NotificationImportance.defaultImportance,
    );
    NotificationContent content(int key) => NotificationContent(
      key: NotificationKey(key),
      title: 'Title',
      body: 'Body',
      opens: 'unit/$key',
      channel: channel,
    );
    final group = NotificationGroup.of(channel);

    test('every posting and scheduling is recorded with its group and '
        'whether it is a summary; the summaries are read by their own '
        'door, with the channel and its name as title', () async {
      var now = DateTime.utc(2030, 1, 1, 12);
      final fake = FakeNotifications(
        now: () => now,
        permitted: true,
        exactPermitted: true,
      );
      await fake.start();
      await fake.show(content(1));
      await fake.scheduleExact(content(2), now.add(const Duration(minutes: 3)));
      final at = GroupMoment(now.add(const Duration(minutes: 3)), exact: true);
      expect(fake.postings, [
        FakePosting(key: group.summaryKey, group: group, summary: true),
        FakePosting(key: NotificationKey(1), group: group, summary: false),
        FakePosting(
          key: group.summaryKey,
          group: group,
          summary: true,
          moment: at,
        ),
        FakePosting(
          key: NotificationKey(2),
          group: group,
          summary: false,
          moment: at,
        ),
      ]);
      expect(fake.summariesShown, [
        FakeSummary(group: group, channel: channel),
      ]);
      expect(fake.summariesShown.single.title, 'Fixture channel');
      expect(fake.summariesPending, [
        FakeSummary(group: group, channel: channel, moment: at),
      ]);
      expect([for (final c in fake.shown) c.key.value], [1]);
      expect([for (final n in fake.scheduledExact) n.content.key.value], [2]);
      now = now.add(const Duration(minutes: 5));
      fake.fire();
      expect(fake.summariesPending, isEmpty);
      expect(fake.summariesShown, hasLength(1));
      expect([for (final c in fake.shown) c.key.value], [1, 2]);
    });

    test('restarted() keeps what the phone holds; swipe() takes a child out '
        'of the shade with no touch', () async {
      final fake = FakeNotifications(permitted: true);
      await fake.start();
      await fake.show(content(1));
      final touches = <NotificationTouch>[];
      final subscription = fake.touches.listen(touches.add);
      fake.swipe(NotificationKey(1));
      expect(() => fake.swipe(NotificationKey(1)), throwsStateError);
      await pumpEventQueue();
      expect(touches, isEmpty);
      expect(fake.summariesShown, hasLength(1));
      final again = fake.restarted();
      expect(again.summariesShown, hasLength(1));
      await again.start();
      expect(again.summariesShown, isEmpty);
      await subscription.cancel();
    });
  });
}
