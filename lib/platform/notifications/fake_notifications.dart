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

import 'notification_groups.dart';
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
/// [grantsExactInSettings], [touch], [swipe], [fire], [fireOne],
/// [fireSummary], [restarted], [forceStopped] and [setAgainFails]. As the
/// adapter does, [start] sets again the alarm of every pending exact
/// notification whose moment is further ahead than [setAgainAtStartMargin],
/// and lists them in [setAgainAtStart].
///
/// THE LIMIT OF THE FAKE: it knows no minimum delay of Android. An alarm
/// rings at its moment however near it was set, where Android delayed one
/// set less than about five seconds ahead (`min_futurity=+5s0ms` on the
/// cloud device: docs/step-7/trip-release-package-15.md, "Results to read
/// first", 1). A test that an alert "rings at its moment" on this fake
/// proves the order and the count of what reaches the phone, not that
/// Android is on time.
///
/// Every notification is in the group of its channel, with the summary of
/// that group, by the rules of [planSummary] (decision D103 (b)), as the
/// adapter of the plugin does it: [show] posts the summary then the child,
/// [schedule] and [scheduleExact] schedule the summary for the moment of the
/// child, a [cancel] removes the summary that no child needs any more, and
/// [start] removes a summary left without children. As on the phone, the
/// cancel of a summary in the shade takes every child of its group out of
/// the shade with it ([summaryCancels]), so the rules never cancel a
/// summary while a child of its group is shown (decision D104 (a)) nor due
/// (decision D105). As on the phone,
/// [pending] and [active] never list a summary, nor do [scheduled],
/// [scheduledExact] and [shown]: a test reads the summaries by
/// [summariesShown] and [summariesPending], and every posting and
/// scheduling, children and summaries, in [postings].
///
/// The channels (decision D117 (b)): as on Android, a channel exists once a
/// notification of it is posted, the child or the summary
/// (`createNotification` of FlutterLocalNotificationsPlugin.java 23.0.4,
/// lines 276 to 282), with the importance, the sound and the vibration that
/// it was created with, and a later posting changes none of them (the
/// channel is created only when it does not exist:
/// `canCreateNotificationChannel`, lines 510 to 525). [channelState] reads
/// it; a test plays the diver who changes it in the settings of Android with
/// [changeChannelInSettings], and a phone that fails with
/// [channelStateFails].
final class FakeNotifications
    implements Notifications, NotificationChannelStates {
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
  /// key. Never a summary.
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
  final Map<NotificationGroup, FakeSummary> _summaryShown = {};
  final Map<NotificationGroup, FakeSummary> _summaryPending = {};
  final StreamController<NotificationTouch> _touches = StreamController();

  /// The notifications in the notification shade, by key. Never a summary.
  List<NotificationContent> get shown =>
      (_shown.keys.toList()..sort()).map((k) => _shown[k]!).toList();

  /// The notifications scheduled and not shown yet, with their day and
  /// time, by key. Never a summary.
  List<ScheduledNotification> get scheduled =>
      (_pending.keys.toList()..sort()).map((k) => _pending[k]!).toList();

  /// The summaries of the groups that are in the notification shade, by
  /// key.
  List<FakeSummary> get summariesShown => _bySummaryKey(_summaryShown);

  /// The summaries of the groups that are scheduled and not shown yet, by
  /// key, each with its moment.
  List<FakeSummary> get summariesPending => _bySummaryKey(_summaryPending);

  static List<FakeSummary> _bySummaryKey(
    Map<NotificationGroup, FakeSummary> m,
  ) => m.values.toList()..sort((a, b) => a.key.compareTo(b.key));

  /// Every posting and every scheduling, of the children and of the
  /// summaries, in the order they were made.
  final List<FakePosting> postings = [];

  /// The key of the summary of a group each time it was cancelled, in
  /// order. As on Android, a cancel of a summary that is in the shade takes
  /// every child of its group out of the shade with it.
  final List<NotificationKey> summaryCancels = [];

  /// The phone of this fake as the application finds it when it starts
  /// again: what is pending and in the shade, and what the phone permits,
  /// are kept, and so are the alarms (the process was swiped from the
  /// recents: docs/step-7/trip-release-package-14.md, P5b, "the same pair
  /// still pending"); the new fake is not started, and nothing launched it.
  FakeNotifications restarted() {
    final again = FakeNotifications(
      now: _now,
      permitted: permitted,
      grantsWhenAsked: grantsWhenAsked,
      exactPermitted: exactPermitted,
      grantsExactInSettings: grantsExactInSettings,
    );
    again._pending.addAll(_pending);
    again._exact.addAll(_exact);
    again._shown.addAll(_shown);
    again._summaryShown.addAll(_summaryShown);
    again._summaryPending.addAll(_summaryPending);
    again._lost.addAll(_lost);
    again._lostSummaries.addAll(_lostSummaries);
    again._channels.addAll(_channels);
    return again;
  }

  /// The phone of this fake as the application finds it after a force-stop
  /// (or after the exact alarms were taken away in the settings of the
  /// phone, which killed the process: trip-release-package-14.md, P5f):
  /// as [restarted], but the ALARM of every pending notification and
  /// summary is gone while the plugin still lists it pending
  /// (docs/step-7/cell-reminders.md, section 4: "a force-stop removed the
  /// alarm and kept the entry"). Such a notification is listed by [pending]
  /// and never rings ([fire]) until it is scheduled again under its key.
  /// Whether Android itself sets those alarms again when the application is
  /// launched (the boot receiver of the plugin, after a force-stop:
  /// docs/step-7/reviews/m4/device-probe-of-the-restart.md, step 4, the
  /// probe's reading, not proven) is not played here: the worst case.
  FakeNotifications forceStopped() {
    final again = restarted();
    again._lost
      ..addAll(_pending.keys)
      ..addAll(_exact.keys);
    again._lostSummaries.addAll(_summaryPending.keys);
    return again;
  }

  /// The keys of the pending notifications whose alarm is gone
  /// ([forceStopped]), but the summaries: they never ring.
  List<NotificationKey> get alarmsLost => _lost.toList()..sort();

  /// The groups whose pending summary has lost its alarm ([forceStopped]).
  List<NotificationGroup> get summaryAlarmsLost => _lostSummaries.toList();

  final Set<NotificationKey> _lost = {};
  final Set<NotificationGroup> _lostSummaries = {};

  /// The keys whose alarm the phone fails to set again at [start] (the
  /// plugin throws for them): they are not set again and not listed by
  /// [setAgainAtStart].
  final Set<NotificationKey> setAgainFails = {};

  List<ExactAlarmSetAgain> _setAgain = const [];

  /// Every setting again of an alarm that [start] made, children and
  /// summaries, in order (each is in [postings] too).
  final List<FakePosting> setAgainAtStartPostings = [];

  void _mustBeStarted() {
    if (!_started) throw StateError('Notifications.start() was not called');
  }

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
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _setExactAlarmsAgain();
    _tidy();
    final launch = launchedBy;
    if (launch != null) _touches.add(launch);
  }

  /// What the adapter of the plugin does at its start: the alarm of every
  /// pending exact notification whose moment is further ahead than
  /// [setAgainAtStartMargin] is set again, the summaries first (each by its
  /// own moment), when [exactPermitted]; but those of [setAgainFails]. One
  /// nearer is left as the phone has it (decision D111 (a)).
  void _setExactAlarmsAgain() {
    final setAgain = <ExactAlarmSetAgain>[];
    if (exactPermitted) {
      final after = _now().add(setAgainAtStartMargin);
      void posted(FakePosting posting) {
        postings.add(posting);
        setAgainAtStartPostings.add(posting);
      }

      for (final summary in summariesPending) {
        final moment = summary.moment!;
        if (!moment.exact || !moment.instant.isAfter(after)) continue;
        if (setAgainFails.contains(summary.key)) continue;
        _lostSummaries.remove(summary.group);
        posted(
          FakePosting(
            key: summary.key,
            group: summary.group,
            summary: true,
            moment: moment,
          ),
        );
      }
      for (final n in scheduledExact) {
        final key = n.content.key;
        if (!n.moment.isAfter(after) || setAgainFails.contains(key)) continue;
        _lost.remove(key);
        posted(
          FakePosting(
            key: key,
            group: NotificationGroup.of(n.content.channel),
            summary: false,
            moment: GroupMoment(n.moment, exact: true),
          ),
        );
        setAgain.add(ExactAlarmSetAgain(content: n.content, moment: n.moment));
      }
    }
    _setAgain = List.unmodifiable(setAgain);
  }

  @override
  Future<List<ExactAlarmSetAgain>> setAgainAtStart() async {
    _mustBeStarted();
    return _setAgain;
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
    _mustBeAChild(notification.content.key);
    if (!notification.localMoment.isAfter(_now())) {
      return ScheduleOutcome.momentPassed;
    }
    final content = notification.content;
    _exact.remove(content.key);
    _lost.remove(content.key);
    _pending[content.key] = notification;
    _tidy();
    postings.add(
      FakePosting(
        key: content.key,
        group: NotificationGroup.of(content.channel),
        summary: false,
        moment: GroupMoment(notification.localMoment.toUtc(), exact: false),
      ),
    );
    return ScheduleOutcome.scheduled;
  }

  @override
  Future<ExactScheduleOutcome> scheduleExact(
    NotificationContent content,
    DateTime instant,
  ) async {
    _mustBeStarted();
    _mustBeAChild(content.key);
    final moment = exactMomentOf(instant);
    if (!instant.isAfter(_now())) return ExactScheduleOutcome.momentPassed;
    if (!exactPermitted) return ExactScheduleOutcome.exactAlarmsRefused;
    _pending.remove(content.key);
    _lost.remove(content.key);
    _exact[content.key] = ExactNotification(content: content, moment: moment);
    _tidy();
    postings.add(
      FakePosting(
        key: content.key,
        group: NotificationGroup.of(content.channel),
        summary: false,
        moment: GroupMoment(moment, exact: true),
      ),
    );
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
    _mustBeAChild(content.key);
    if (!permitted) return ShowOutcome.notAllowed;
    _pending.remove(content.key);
    _exact.remove(content.key);
    _lost.remove(content.key);
    _shown[content.key] = content;
    // The summary first, then the child, as the adapter posts them.
    _tidy();
    _created(content.channel);
    postings.add(
      FakePosting(
        key: content.key,
        group: NotificationGroup.of(content.channel),
        summary: false,
      ),
    );
    return ShowOutcome.shown;
  }

  @override
  Future<void> cancel(NotificationKey key) async {
    _mustBeStarted();
    // A key kept for the summaries is no caller's notification, as in the
    // adapter of the plugin (decision D104 (a)). Without this guard the
    // cancel below would do what the phone does with a summary key: take
    // the summary and every child of its group out of the shade.
    if (NotificationGroup.isSummaryKey(key)) return;
    _cancelOnPhone(key);
    _tidy();
  }

  /// What the phone does at a cancel of [key] by the application: the
  /// pending and the shown notification of that key go; for the key of a
  /// summary ([summaryCancels]), as Android does at the cancel of a summary
  /// by its application, every child of its group leaves the shade with it
  /// (the review of K14, M1: NotificationManagerService.java of
  /// android16-release, lines 9487 to 9493 and 11436 to 11466), and the
  /// alert of the one that sounds stops (line 10924). Only a summary in the
  /// shade has children to take: the cancel of a pending one finds no
  /// record.
  void _cancelOnPhone(NotificationKey key) {
    _pending.remove(key);
    _exact.remove(key);
    _lost.remove(key);
    _shown.remove(key);
    if (!NotificationGroup.isSummaryKey(key)) return;
    summaryCancels.add(key);
    for (final group in {..._summaryShown.keys, ..._summaryPending.keys}) {
      if (group.summaryKey != key) continue;
      if (_summaryShown.remove(group) != null) {
        _shown.removeWhere((_, c) => NotificationGroup.of(c.channel) == group);
      }
      _summaryPending.remove(group);
      _lostSummaries.remove(group);
    }
  }

  @override
  Future<void> cancelAll() async {
    _mustBeStarted();
    _pending.clear();
    _exact.clear();
    _shown.clear();
    _summaryShown.clear();
    _summaryPending.clear();
    _lost.clear();
    _lostSummaries.clear();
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

  final Map<String, NotificationChannelState> _channels = {};

  /// When true, [channelState] throws, as a phone that fails.
  bool channelStateFails = false;

  /// The ids of the channels that exist on the phone, in the order they were
  /// created.
  List<String> get channelIds => _channels.keys.toList();

  /// Creates [channel] on the phone when it does not exist yet, as Android
  /// does at the posting of a notification of it.
  void _created(NotificationChannel channel) => _channels.putIfAbsent(
    channel.id,
    () => NotificationChannelState(
      importance: channel.importance,
      sound: channel.sound,
      vibration: channel.vibration,
    ),
  );

  /// The phone as the application finds it: the channel [channelId] was
  /// created by an earlier run of the application and has [state] now (the
  /// diver may have changed it in the settings of Android since).
  void givenChannel(String channelId, NotificationChannelState state) =>
      _channels[channelId] = state;

  /// The diver changes the channel [channelId] in the settings of Android:
  /// it now has [state]. Throws a [StateError] when the channel does not
  /// exist (Android lists only the channels created).
  void changeChannelInSettings(
    String channelId,
    NotificationChannelState state,
  ) {
    if (!_channels.containsKey(channelId)) {
      throw StateError('no channel $channelId exists');
    }
    _channels[channelId] = state;
  }

  @override
  Future<NotificationChannelState?> channelState(String channelId) async {
    _mustBeStarted();
    if (channelStateFails) {
      throw StateError('FakeNotifications: failing on purpose');
    }
    return _channels[channelId];
  }

  /// Brings the summary of every group to what [planSummary] asks, by the
  /// children pending and shown now.
  void _tidy() {
    final channels = <NotificationGroup, NotificationChannel>{
      for (final s in _summaryShown.values) s.group: s.channel,
      for (final s in _summaryPending.values) s.group: s.channel,
      for (final n in _pending.values)
        NotificationGroup.of(n.content.channel): n.content.channel,
      for (final n in _exact.values)
        NotificationGroup.of(n.content.channel): n.content.channel,
      for (final c in _shown.values) NotificationGroup.of(c.channel): c.channel,
    };
    final now = _now();
    for (final MapEntry(key: group, value: channel) in channels.entries) {
      bool ofGroup(NotificationContent c) =>
          NotificationGroup.of(c.channel) == group;
      final plan = planSummary(
        GroupState(
          shownChildren: _shown.values.where(ofGroup).length,
          summaryShown: _summaryShown.containsKey(group),
          pendingChildren: [
            for (final n in _pending.values)
              if (ofGroup(n.content))
                GroupMoment(n.localMoment.toUtc(), exact: false),
            for (final n in _exact.values)
              if (ofGroup(n.content)) GroupMoment(n.moment, exact: true),
          ],
          pendingSummary: _summaryPending[group]?.moment,
        ),
        now,
      );
      // As on the phone, with every child of the group when the summary
      // is in the shade (_cancelOnPhone).
      if (plan.cancel) _cancelOnPhone(group.summaryKey);
      if (plan.show) {
        final summary = FakeSummary(group: group, channel: channel);
        _summaryShown[group] = summary;
        _created(channel);
        postings.add(
          FakePosting(key: summary.key, group: group, summary: true),
        );
      }
      final moment = plan.schedule;
      if (moment != null) {
        _lostSummaries.remove(group);
        _summaryPending[group] = FakeSummary(
          group: group,
          channel: channel,
          moment: moment,
        );
        postings.add(
          FakePosting(
            key: group.summaryKey,
            group: group,
            summary: true,
            moment: moment,
          ),
        );
      }
    }
  }

  /// The alarm of the system rings for every pending notification whose
  /// moment is not after [now] of the fake, summaries included: each leaves
  /// the pending list, and reaches the notification shade only when
  /// [permitted] (as ScheduledNotificationReceiver.java of
  /// flutter_local_notifications 23.0.4 does: Android drops what it posts
  /// without the permission, and the plugin removes it from its storage
  /// whatever happens). A notification whose alarm is gone ([forceStopped])
  /// does not ring: it stays pending.
  void fire() {
    final now = _now();
    final due = [
      for (final n in scheduled)
        if (!n.localMoment.isAfter(now)) n.content,
      for (final n in scheduledExact)
        if (!n.moment.isAfter(now)) n.content,
    ].where((c) => !_lost.contains(c.key));
    for (final c in due) {
      _pending.remove(c.key);
      _exact.remove(c.key);
      if (permitted) {
        _shown[c.key] = c;
        _created(c.channel);
      }
    }
    for (final summary in _summaryPending.values.toList()) {
      if (summary.moment!.instant.isAfter(now)) continue;
      if (_lostSummaries.contains(summary.group)) continue;
      _summaryPending.remove(summary.group);
      if (permitted) {
        _summaryShown[summary.group] = FakeSummary(
          group: summary.group,
          channel: summary.channel,
        );
        _created(summary.channel);
      }
    }
  }

  /// The alarm of the pending child [key] rings, alone: the alarm of the
  /// summary of its group, scheduled for the same moment, is late (in which
  /// order and how far apart Android delivers two alarms of one moment is
  /// not in the sources: docs/step-7/cell-reminders.md, section 8). It
  /// leaves the pending list and reaches the shade when [permitted]. Throws
  /// a [StateError] when [key] is not pending.
  void fireOne(NotificationKey key) {
    if (_lost.contains(key)) {
      throw StateError('the alarm of ${key.value} is gone');
    }
    final content =
        _pending.remove(key)?.content ?? _exact.remove(key)?.content;
    if (content == null) {
      throw StateError('no notification ${key.value} is pending');
    }
    if (permitted) {
      _shown[key] = content;
      _created(content.channel);
    }
  }

  /// The alarm of the pending summary of [group] rings, alone: the alarm of
  /// the child of the same moment has not run yet (the two are delivered
  /// one after the other; in which order and how far apart is not in the
  /// sources: docs/step-7/cell-reminders.md, section 8). The summary leaves
  /// the pending list and reaches the shade when [permitted]; the children
  /// stay pending. Throws a [StateError] when no summary of [group] is
  /// pending.
  void fireSummary(NotificationGroup group) {
    if (_lostSummaries.contains(group)) {
      throw StateError('the alarm of the summary of ${group.key} is gone');
    }
    final summary = _summaryPending.remove(group);
    if (summary == null) {
      throw StateError('no summary of ${group.key} is pending');
    }
    if (permitted) {
      _summaryShown[group] = FakeSummary(
        group: group,
        channel: summary.channel,
      );
      _created(summary.channel);
    }
  }

  /// The diver touches the shown notification [key]: it leaves the shade,
  /// and [touches] gives it. Throws a [StateError] when it is not shown.
  /// The summary of its group stays: what Android does with a summary when
  /// its last child leaves is not in the sources (docs/step-7/
  /// cell-reminders.md, section 8); [start] removes it.
  void touch(NotificationKey key) {
    final content = _shown.remove(key);
    if (content == null) {
      throw StateError('no notification ${key.value} is shown');
    }
    _touches.add(NotificationTouch(key: key, opens: content.opens));
  }

  /// The diver swipes the shown notification [key] away: it leaves the
  /// shade, and nothing is touched. The summary of its group stays, as at
  /// [touch]. Throws a [StateError] when it is not shown.
  void swipe(NotificationKey key) {
    if (_shown.remove(key) == null) {
      throw StateError('no notification ${key.value} is shown');
    }
  }
}

/// The summary of a group in the fake ([FakeNotifications.summariesShown],
/// [FakeNotifications.summariesPending]).
@immutable
final class FakeSummary {
  /// The summary of [group], on [channel]; [moment] when it is pending.
  const FakeSummary({required this.group, required this.channel, this.moment});

  /// Its group.
  final NotificationGroup group;

  /// Its channel: the channel of the children of its group.
  final NotificationChannel channel;

  /// When it is pending, the moment it rings at.
  final GroupMoment? moment;

  /// Its key.
  NotificationKey get key => group.summaryKey;

  /// Its title: the name of its channel (decision D103 (b)).
  String get title => channel.name;

  @override
  bool operator ==(Object other) =>
      other is FakeSummary &&
      other.group == group &&
      other.channel == channel &&
      other.moment == moment;

  @override
  int get hashCode => Object.hash(group, channel, moment);

  @override
  String toString() => 'FakeSummary(${key.value}, ${group.key}, $moment)';
}

/// One posting or scheduling in the fake ([FakeNotifications.postings]).
@immutable
final class FakePosting {
  /// The notification [key] of [group], a [summary] or a child, shown at
  /// once when [moment] is null, else scheduled at [moment].
  const FakePosting({
    required this.key,
    required this.group,
    required this.summary,
    this.moment,
  });

  /// Its key.
  final NotificationKey key;

  /// Its group.
  final NotificationGroup group;

  /// Whether it is the summary of its group.
  final bool summary;

  /// The moment it is scheduled at, or null when it is shown at once.
  final GroupMoment? moment;

  @override
  bool operator ==(Object other) =>
      other is FakePosting &&
      other.key == key &&
      other.group == group &&
      other.summary == summary &&
      other.moment == moment;

  @override
  int get hashCode => Object.hash(key, group, summary, moment);

  @override
  String toString() =>
      'FakePosting(${key.value}, ${group.key}, '
      '${summary ? 'summary' : 'child'}, $moment)';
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
