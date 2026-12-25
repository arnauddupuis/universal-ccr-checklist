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
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;

import '../core/log/app_log.dart';
import '../data/settings/timer_end_choice.dart';
import '../l10n/app_localizations.dart';
import '../navigation/route_arguments.dart';
import '../platform/notifications/notification_groups.dart'
    show NotificationGroup;
import '../platform/notifications/notifications.dart';
import '../ui/common/stale_timer_alerts.dart';
import '../ui/common/timer_alerts.dart';

/// The alerts of the end of a timer, wired into the application by the
/// start-up (decisions D61 (h), D62 (e), D63 (f)): the implementation of the
/// interfaces of the frame [TimerAlerts] and [TimerAlertTouches] over the ONE
/// [Notifications] of the process, which the cell reminders share.
/// `startApplication` builds one and hands it to `UniversalCcrChecklistApp`
/// as both; the screens never see this class (the wall: no screen imports a
/// file of lib/startup but application_data.dart).
///
/// - **Exact or nothing.** The end of a timer is scheduled at its instant, in
///   UTC, in an exact mode that rings also while the phone is idle
///   ([Notifications.scheduleExact]). When the phone refuses the alarms at
///   an exact time (the state of a fresh install on Android 14 and later),
///   NOTHING is scheduled and the outcome says so: never an inexact alarm,
///   which the device probe saw about 67 seconds late (decision D63 (f);
///   docs/step-7/reviews/m5/wave-1-report-p0-device.md, its table), an alert
///   the diver would trust and that would come after the end. Without the
///   permission to post notifications nothing is scheduled either: Android
///   would drop the alert when it rings.
/// - **The keys.** The alert of the timer [TimerAlert.slot] (the number of
///   its row, from 1) has the key [keyBase] + slot, between [keyBase] + 1 and
///   [keyBase] + [slotMaximum]: in the range of the notifications that are
///   not rows of the cell reminders (2,000,000,000 and above, decision
///   D41 (f)), which their scheduler never touches. A slot outside 1 to
///   [slotMaximum] gets no alert.
/// - **An alert already pending for the same moment is left alone**
///   (decision D107 (b)). The run screen asks again for the alert of every
///   running timer when it opens and each time the application comes back
///   to the front (`RunTimersJoin.settle`). When THIS process scheduled the
///   same content (title, text, what it opens, channel) for the same moment
///   under the key, or set its alarm again at its start
///   (`Notifications.setAgainAtStart`: a new process, after a swipe from the
///   recents, a force-stop or a kill; decision D108 (c), round K17), the
///   channel aside while the choice of the diver is not known yet (see
///   below: the one read has not answered), the phone still lists it
///   pending with the same title,
///   text and what it opens, and still permits the notifications and the
///   exact alarms, nothing is cancelled nor scheduled, for the alert and for
///   the summary of its group, and the outcome is exact. Otherwise the alert
///   is set as before: cancelled, then scheduled. A cancel and a new alarm
///   set less than five seconds ahead made Android deliver the alert late
///   (`min_futurity=+5s0ms`; docs/step-7/trip-release-package-13.md, "SAID
///   FIRST"). When the lookup of the run in progress fails (slower than its
///   limit), what the alert opens is taken to be what the alert remembered
///   opens, so that the lookup alone never sets it again (decision
///   D108 (c)).
/// - **A moment that has passed changes nothing.** A request whose end is
///   not after the clock of the constructor (`now`; a request queued before
///   the end and run after it) cancels nothing and schedules nothing, and
///   says that nothing is scheduled: the cancel would take the alert that
///   has just rung out of the shade and cut its sound (decision D108 (c)).
/// - **Only timer alerts are cancelled.** [cancel] cancels the key of one
///   slot; [cancelAll] cancels every key of the timer range that the phone
///   lists as pending or in the shade, and those this process scheduled or
///   showed; never `Notifications.cancelAll`, never a cell reminder.
/// - **What no timer may still ring for is cancelled at the join** (round
///   K18; the review of K17, "Should be corrected" 3). [cancelStale] cancels
///   the timer alerts that the phone lists pending, that open the run the
///   join settles (`timer/<run>`: the key alone does not tell the run), and
///   whose slot the join does not keep (`RunTimersJoin.keptSlots`: a timer
///   running or past its end); never one in the shade (a notification
///   posted is not pending any more: ScheduledNotificationReceiver.java and
///   FlutterLocalNotificationsPlugin.java 23.0.4, lines 258 to 274, the
///   receiver shows it, then takes its entry out of the list;
///   docs/step-7/cell-reminders.md, section 4), never one that this process
///   asked for and has not cancelled since, never one of another run or of
///   no known run (`timer/`), never a cell reminder nor any other key. The
///   summary of its group follows the cancel of the child, as at every
///   cancel (`Notifications.cancel`).
/// - **What no run in progress may ring for is cancelled at the start**
///   (round K20; the review of K18, S6). [cancelAlertsOfClosedRuns], ONE pass
///   started by [followTheForeground] once the data is open, cancels the
///   timer alerts that the phone lists pending and whose run is not the run
///   in progress (a run closed whose process was killed before its cancel
///   of every alert reached the phone), and those of no known run
///   (`timer/`) only while no run is in progress; with the same "never" as
///   the join.
/// - **The touches.** A notification of a timer opens `timer/<run>`, the run
///   in progress when it was scheduled ([opensPrefix]); the touches that the
///   dispatcher of the start-up routes here are given on [runsTouched] as the
///   route of that run ([RunRoute]), only while that run is still the run in
///   progress: a touch on the alert of a run that is closed or gone opens
///   nothing.
/// - **What the phone permits** ([reach]) is read when the start-up calls
///   [followTheForeground], again each time the application comes back to
///   the front (the diver may have changed a permission in the settings of
///   the phone), at each [refresh], and by each schedule.
/// - **The choice of the diver** (decision D117 (b); REQUIREMENTS.md, line
///   92: "In the settings the diver can turn off either the sound or the
///   vibration; both cannot be off at the same time (both can be on)";
///   Arnaud's answer to R17). An alert is posted on the channel of the [TimerEndChoice] in
///   force WHEN IT IS SET ([channelIdOf]: `timer-end` for the sound and the
///   vibration, as before; one channel that sounds and does not vibrate, one
///   that vibrates and does not sound), since Android fixes the sound and
///   the vibration of a channel when it creates it. The three channels share
///   one group, the group of `timer-end`. THE CHOICE IN FORCE IS A FIELD,
///   and the path of an alert never reads the settings (the review of round
///   1 of the answers of 2026-12-23, M1 and M2): the kept choice is read ONCE,
///   started by the first call that reaches the phone (the read that
///   [followTheForeground] starts once the binding of Flutter is
///   initialised), and NOT awaited by any alert. Until it answers, the
///   choice in force is the sound and the vibration (REQUIREMENTS.md, line
///   92), so an alert asked before is set at once on `timer-end`; a read
///   that fails, or that the settings give up on after their time limit,
///   leaves that default for every new alert, logged once, and moves
///   nothing (round K19, below). IN A NEW PROCESS (after a swipe from
///   the recents or a force-stop) the start sets the alarms again on the
///   channel each alert was kept on, the channel of the choice of the
///   process before, and the alerts take them as theirs (D108 (c)): while
///   the read has not answered, a request of the join for such an alert,
///   which differs from it by its channel alone (the channel of another
///   choice, in the timers' group; the same title, text, what it opens and
///   moment), leaves it
///   alone, however far ahead, with nothing cancelled nor set again (the
///   review of round 1b of the answers of 2026-12-23, M1). An alert that
///   differs by its moment or its words is set as before. When the read
///   answers, every alert this process holds on the channel of another
///   choice is set again on the channel in force by the rule of a change
///   below, and nothing reaches the phone when none is; when one is, the
///   rule of a change also sets again every other alert held whose content
///   differs from the one it would ask now (for example the same channel
///   named in another language), with no cancel (the review of round 1c,
///   S4); a choice the screen gave before it answered wins over it. When
///   the read FAILS or times out
///   (round K19; the review of round 1c of the answers of 2026-12-23, S1),
///   nothing is moved: such an alert stays on the channel it was kept on,
///   and the join leaves it so for the whole process, as while the choice
///   is not known, until the screen gives a choice, also through a request
///   to the diver, the settings of the exact alarms or a read that finds a
///   permission refused, after which the join sets it again on THAT channel
///   (round K20; the review of round K19, S2); a new alert goes on
///   `timer-end`. When the
///   diver changes the choice
///   ([followTimerEndChoice]), the field changes at once, and every alert
///   that THIS process set and still holds is set again, under its key and
///   at its moment, on the channel of the new choice, with no cancel: the
///   plugin replaces the entry and the alarm of a key, so it rings once. One
///   whose moment is not further ahead than [setAgainAtStartMargin] keeps
///   the channel it was set on, and a request of the join leaves it so:
///   Android delays an alarm set less than about five seconds ahead
///   (decision D111 (a)).
/// - Every call is queued behind the one before it, so that a cancel at the
///   closing never runs before a schedule asked earlier. No call throws: a
///   failure of the phone is logged once, by its type, with a fixed sentence
///   (decision D59 (g)), and the call says that it did nothing.
final class StartedTimerAlerts
    implements
        TimerAlerts,
        TimerAlertTouches,
        StaleTimerAlerts,
        TimerEndChoiceFollower {
  /// The alerts over [notifications], whose timer touches come from
  /// [touches] (the dispatcher of the start-up; listened to at once).
  /// [runInProgress] gives the identifier of the run in progress, or null;
  /// a lookup that takes longer than [runLookupLimit] counts as failed.
  /// [dataOpened] completes once the data of the application is open: the
  /// lookup of a touch waits for it with NO limit, and only the query of
  /// the run in progress has the limit (decision D65 (p): a touch that
  /// launched the application on a slow phone is not dropped while the data
  /// opens); by default the data is taken as open. The names of the channel
  /// are in [language] when the title of an alert is in none of the
  /// languages of the application (see [channelFor]; by default the
  /// language of the phone). [now] is the clock on which a moment asked is
  /// judged to have passed (by default the clock of the phone, the one
  /// `PluginNotifications` judges the future on). [timerEndChoice] reads the
  /// choice of the diver kept in the settings (`SettingsRepository.
  /// keptTimerEndChoice`, which answers null when the read failed or timed
  /// out, having logged it): called ONCE, by the first call that reaches the
  /// phone, and never awaited by an alert; a null, or a read that throws,
  /// is a read that FAILED (round K19); by default the sound and the
  /// vibration. Does no I/O.
  StartedTimerAlerts({
    required this._notifications,
    required Stream<NotificationTouch> touches,
    required this._runInProgress,
    required this._log,
    Future<void> Function()? dataOpened,
    Locale Function()? language,
    DateTime Function()? now,
    Future<TimerEndChoice?> Function()? timerEndChoice,
    this._runLookupLimit = defaultRunLookupLimit,
  }) : _dataOpened = dataOpened ?? _alreadyOpen,
       _language = language ?? _phoneLanguage,
       _now = now ?? DateTime.now,
       _readChoice = timerEndChoice ?? _defaultChoice {
    _touches = touches.listen((touch) => unawaited(_route(touch)));
  }

  /// The key of the alert of slot 0: the key of slot n is this plus n
  /// (map-m6.md, open point O4: `othersMinimum + 100000 + row ordinal`).
  static const int keyBase = NotificationKey.othersMinimum + 100000;

  /// The largest slot that gets an alert.
  static const int slotMaximum = 99999;

  /// The identifier of the channel of the alerts with the sound and the
  /// vibration ([TimerEndChoice.soundAndVibration]), and the id of the group
  /// of the three channels. Never change it once a build is on a phone:
  /// Android would keep the old channel, with its importance and its sound,
  /// and create a second one.
  static const String channelId = 'timer-end';

  /// The identifier of the channel of the alerts with the sound and no
  /// vibration ([TimerEndChoice.soundOnly]; decision D117 (b)). Never change
  /// it once a build is on a phone.
  ///
  /// It is kept as it is in round K19 although that round looked again at
  /// what the channels are created with: no package given to a diver has
  /// held it (the package on Arnaud's phone, e231f67, creates `timer-end`
  /// only; the package 4ee1902 that created it ran on cloud devices alone,
  /// docs/step-7/trip-release-package-18.md). From the first package given
  /// with this channel, a change of what it is created with (its sound, its
  /// vibration, its usage, its importance) needs a NEW identifier: Android
  /// keeps a channel as it was first created (docs/step-7/cell-reminders.md,
  /// section 7).
  static const String soundOnlyChannelId = 'timer-end-sound-only';

  /// The identifier of the channel of the alerts with the vibration and no
  /// sound ([TimerEndChoice.vibrationOnly]; decision D117 (b)). Never change
  /// it once a build is on a phone.
  ///
  /// Kept as it is in round K19, for the reason given at
  /// [soundOnlyChannelId]: no package given to a diver has held it. That
  /// round found that this channel is created with NO audio attributes, so
  /// that the device run read its vibration with the usage "notification",
  /// not "alarm" (trip-release-package-18.md, result 5): the plugin sets the
  /// audio attributes of a channel only together with a sound
  /// (`setupNotificationChannel`, FlutterLocalNotificationsPlugin.java
  /// 23.0.4, lines 1394 to 1407: `playSound` false gives
  /// `setSound(null, null)`), and nothing else of the plugin sets them. A
  /// channel with no sound and the usage of an alarm cannot be created
  /// through the plugin as it is; nothing was changed (the options are with
  /// the main session).
  static const String vibrationOnlyChannelId = 'timer-end-vibration-only';

  /// The identifier of the channel of [choice].
  static String channelIdOf(TimerEndChoice choice) => switch (choice) {
    TimerEndChoice.soundAndVibration => channelId,
    TimerEndChoice.soundOnly => soundOnlyChannelId,
    TimerEndChoice.vibrationOnly => vibrationOnlyChannelId,
  };

  static Future<TimerEndChoice> _defaultChoice() async =>
      TimerEndChoice.soundAndVibration;

  /// What a notification of a timer opens: this, then the identifier of the
  /// run in progress when it was scheduled, or nothing when it was not known.
  static const String opensPrefix = 'timer/';

  /// How long the lookup of the run in progress may take: an engineering
  /// limit, so that a database that does not answer never holds an alert.
  /// For a touch it counts from the moment the data is open: the opening
  /// itself has no limit (decision D65 (p)).
  static const Duration defaultRunLookupLimit = Duration(seconds: 2);

  static Future<void> _alreadyOpen() async {}

  /// The fixed sentence of a failure of the phone while the reach is read.
  static const String readFailed =
      'What the phone permits for the timer alerts could not be read';

  /// The fixed sentence of a failure of the phone while what its start set
  /// again is read.
  static const String setAgainReadFailed =
      'What the start of the notifications set again could not be read';

  /// The fixed sentence of a schedule that failed.
  static const String scheduleFailed = 'A timer alert could not be scheduled';

  /// The fixed sentence of a show that failed.
  static const String showFailed = 'A timer alert could not be shown';

  /// The fixed sentence of a cancel that failed.
  static const String cancelFailed = 'A timer alert could not be cancelled';

  /// The fixed sentence of a request to the diver that failed.
  static const String askFailed =
      'The permission for the timer alerts could not be asked';

  /// The fixed sentence of a lookup of the run in progress that failed.
  static const String runLookupFailed =
      'The run in progress could not be read for a timer alert';

  /// The fixed sentence of a read of the choice of the diver that failed.
  static const String choiceReadFailed =
      'The choice of the end of a timer could not be read';

  /// The fixed sentence of a read of the state of a channel that failed.
  static const String channelReadFailed =
      'The state of the channel of the timer alerts could not be read';

  final Notifications _notifications;
  final Future<int?> Function() _runInProgress;
  final Future<void> Function() _dataOpened;
  final AppLog _log;
  final Locale Function() _language;
  final DateTime Function() _now;
  final Duration _runLookupLimit;
  final Future<TimerEndChoice?> Function() _readChoice;

  /// The choice the settings screen gave in this process, which wins over
  /// what the settings keep (a choice that could not be kept stays applied
  /// until the application closes, as every choice of the settings).
  TimerEndChoice? _chosen;

  /// Whether the one read of the kept choice FAILED (or timed out, or found
  /// a word this version does not know): the choice kept is then not known
  /// for the whole process (round K19; the review of round 1c of the
  /// answers of 2026-12-23, S1).
  bool _choiceReadFailed = false;

  /// Whether an alert that this process holds on the channel of another
  /// choice (one that the start set again on the channel it was kept on)
  /// stays there, left alone by a request of the join that differs from it
  /// by that channel alone: while the choice is not known, and, after the
  /// one read FAILED, for the whole process until the screen gives a choice
  /// (round K19: the read that fails no longer moves an adopted alert to
  /// the default channel, which made an alert kept as "vibration only"
  /// sound). A new alert still goes on the channel of [_choiceNow], the
  /// sound and the vibration (REQUIREMENTS.md, line 92).
  bool get _keptChannelsStay =>
      !_choiceKnown || (_choiceReadFailed && _chosen == null);

  /// THE CHOICE IN FORCE: the channel of every alert built is the channel
  /// of this choice. The sound and the vibration (REQUIREMENTS.md, line 92)
  /// until the one read of the settings answers or the screen gives one.
  /// Nothing on the path of an alert reads the settings: only
  /// [_readTheChoiceOnce] and [followTimerEndChoice] change it.
  TimerEndChoice _choiceNow = TimerEndChoice.soundAndVibration;

  /// Whether the one read of the kept choice has been started.
  bool _choiceReadStarted = false;

  /// Whether [_choiceNow] is known: the one read answered (or failed, and the
  /// default stays for every new alert: [_choiceReadFailed]), or the screen
  /// gave a choice.
  bool _choiceKnown = false;

  /// Starts, the first time only, the one read of the kept choice, and does
  /// NOT wait for it: the alert that is being set goes on with the choice in
  /// force now. When the read answers (and the screen has given no choice),
  /// what it read is put in force, and every alert this process holds on
  /// another channel (one set before it answered, on the channel of the
  /// sound and the vibration, or one that the start set again on the
  /// channel it was kept on and that the join left alone) is set again on
  /// the channel in force by the rule of a change ([_followTheChoiceKnown]).
  /// A read that fails (a null: the settings logged it; or a read that
  /// throws, logged here once) leaves the sound and the vibration in force
  /// for every NEW alert (REQUIREMENTS.md, line 92), and moves NOTHING: an
  /// alert that the start set again on the channel it was kept on stays
  /// there, and the join leaves it so ([_keptChannelsStay]; round K19; the
  /// review of round 1c of the answers of 2026-12-23, S1).
  void _readTheChoiceOnce() {
    if (_choiceReadStarted) return;
    _choiceReadStarted = true;
    unawaited(
      Future<TimerEndChoice?>.sync(_readChoice).then(
        (read) {
          if (_chosen != null || _stopped) return;
          _choiceKnown = true;
          if (read == null) {
            _choiceReadFailed = true;
            return;
          }
          _choiceNow = read;
          unawaited(_serial(_followTheChoiceKnown));
        },
        onError: (Object error, StackTrace stackTrace) {
          if (_chosen != null || _stopped) return;
          _choiceKnown = true;
          _choiceReadFailed = true;
          _log.log(
            LogLevel.warning,
            choiceReadFailed,
            error: error,
            stackTrace: stackTrace,
          );
        },
      ),
    );
  }

  final ValueNotifier<TimerAlertReach> _reach = ValueNotifier(
    TimerAlertReach.notAvailable,
  );
  late final StreamSubscription<NotificationTouch> _touches;
  final Set<NotificationKey> _known = {};

  /// The keys that a request of THIS process ([scheduleEnd]) asked for and
  /// that no cancel of this process has taken since ([cancel], [cancelAll],
  /// [cancelStale], [cancelAlertsOfClosedRuns]): never cancelled by
  /// [cancelStale] nor by [cancelAlertsOfClosedRuns], so that a timer
  /// started while a join runs on a view read before the start keeps its
  /// alert. A request whose cancel of the key threw (nothing of it reached
  /// the phone) gives back what this held before it (round K20). A new
  /// process starts with none: an alert that its start set again ([_begin])
  /// was asked by the process before.
  final Set<NotificationKey> _askedHere = {};

  /// What THIS process scheduled under each key, and its moment
  /// ([exactMomentOf] the end asked), while nothing since may have taken it
  /// off the phone: forgotten at a cancel, a show, a schedule that set
  /// nothing, a failure, a reading of the phone that refuses the
  /// notifications or the exact alarms, and a request to the diver. In a
  /// new process it starts with what the start of the notifications set
  /// again, an alarm that this process set itself ([_begin]), and with
  /// nothing else: after a force-stop the plugin keeps the entry of a
  /// notification but the alarm is gone (docs/step-7/cell-reminders.md,
  /// section 4, the device probe of 2026-12-06), so an alert is never left
  /// alone on the word of the pending list alone.
  final Map<NotificationKey, ({NotificationContent content, DateTime moment})>
  _held = {};

  /// What the start of the notifications set again, as it was adopted
  /// ([_begin]): the content, its channel included, and the moment. Kept
  /// through the clears of [_held] (a request to the diver, the settings of
  /// the exact alarms, a read of the phone that refuses a permission or
  /// fails), so that the channel an alert was kept on is kept too while the
  /// kept choice is not known or its one read failed ([_keptChannelsStay];
  /// round K20; the review of round K19, S2). Forgotten when the key is
  /// cancelled or shown, or set on another content.
  final Map<NotificationKey, ({NotificationContent content, DateTime moment})>
  _adoptedAt = {};

  /// Whether what the start of the notifications set again has been taken
  /// into [_held] ([_begin]).
  bool _adopted = false;

  /// Starts the notifications, then, the first time, remembers the timer
  /// alerts whose alarm that start set again
  /// (`Notifications.setAgainAtStart`), as if this process had scheduled
  /// them: their content and their moment. Every call that reaches the
  /// phone begins with it, before it changes what is remembered. A failure
  /// to read that list remembers nothing (every alert is then set again
  /// when it is asked).
  Future<void> _begin() async {
    _readTheChoiceOnce();
    await _notifications.start();
    if (_adopted) return;
    _adopted = true;
    final List<ExactAlarmSetAgain> setAgain;
    try {
      setAgain = await _notifications.setAgainAtStart();
    } catch (error, stackTrace) {
      _fail(setAgainReadFailed, error, stackTrace);
      return;
    }
    for (final s in setAgain) {
      final key = s.content.key;
      if (!isTimerKey(key)) continue;
      _known.add(key);
      _held[key] = (content: s.content, moment: s.moment);
      _adoptedAt[key] = (content: s.content, moment: s.moment);
    }
  }

  final List<RunRoute> _unheard = [];
  StreamController<RunRoute>? _listener;
  AppLifecycleListener? _lifecycle;
  Future<void> _queue = Future<void>.value();
  bool _stopped = false;

  /// The key of the alert of [slot], or null when the slot gets none.
  static NotificationKey? keyOf(int slot) =>
      slot < 1 || slot > slotMaximum ? null : NotificationKey(keyBase + slot);

  /// Whether [key] is the key of a timer alert.
  static bool isTimerKey(NotificationKey key) =>
      key.value > keyBase && key.value <= keyBase + slotMaximum;

  /// The run that [opens] names, or null: anything that this class does not
  /// write, and a notification scheduled when the run was not known.
  static int? runOpenedBy(String opens) {
    final m = _opensRun.firstMatch(opens);
    return m == null ? null : int.parse(m.group(1)!);
  }

  static final RegExp _opensRun = RegExp(r'^timer/([1-9][0-9]{0,17})$');

  /// The language of the phone, when the application has it; else English
  /// (Arnaud's answer to question U12: "Yes, English is the default.").
  static Locale _phoneLanguage() {
    final phone = PlatformDispatcher.instance.locale;
    return AppLocalizations.supportedLocales.any(
          (l) => l.languageCode == phone.languageCode,
        )
        ? Locale(phone.languageCode)
        : const Locale('en');
  }

  /// The channel of the alerts of the choice in force now ([_choiceNow]:
  /// the sound and the vibration until it is known), named in [_language]:
  /// high importance, and the alarm usage, so that the sound follows the
  /// volume of the alarms (decision D61 (h): fixed before the first install
  /// on a phone, since Android keeps them once the channel exists).
  NotificationChannel get channel => _channelIn(_language(), _choiceNow);

  /// The channel of [alert], named in the language the application shows,
  /// as the channel of the cell reminders is (one rule for the two
  /// channels: decision D65 (p); docs/step-7/reviews/m5/wave-2-review-a.md,
  /// "Should" 3). The caller gives the title in that language, from the one
  /// set of texts of the alert of a timer (`timerEndTitle`, decision D65
  /// (j)): the language is the one whose `timerEndTitle` is that title. A
  /// title that is in none of them (a caller of the tests) leaves the
  /// channel as [channel] names it.
  NotificationChannel channelFor(TimerAlert alert) =>
      _channelOfTitle(alert.title, _choiceNow);

  /// The channel of [choice], named in the language whose `timerEndTitle`
  /// is [title], else in [_language].
  NotificationChannel _channelOfTitle(String title, TimerEndChoice choice) {
    for (final locale in AppLocalizations.supportedLocales) {
      if (lookupAppLocalizations(locale).timerEndTitle == title) {
        return _channelIn(Locale(locale.languageCode), choice);
      }
    }
    return _channelIn(_language(), choice);
  }

  /// The channel of [choice] named in [language]: its own id, the sound and
  /// the vibration of [choice], in the group of [channelId] (the ends of the
  /// timers stay in one group: decision D117 (b)). The channel of the sound
  /// and the vibration is the channel of before, field for field.
  static NotificationChannel _channelIn(
    Locale language,
    TimerEndChoice choice,
  ) {
    final texts = lookupAppLocalizations(language);
    return switch (choice) {
      TimerEndChoice.soundAndVibration => NotificationChannel(
        id: channelId,
        name: texts.timerAlertChannelName,
        description: texts.timerAlertChannelDescription,
        importance: NotificationImportance.high,
        usage: NotificationUsage.alarm,
        sound: choice.sound,
        vibration: choice.vibration,
      ),
      TimerEndChoice.soundOnly => NotificationChannel(
        id: soundOnlyChannelId,
        name: texts.timerAlertChannelSoundOnlyName,
        description: texts.timerAlertChannelSoundOnlyDescription,
        importance: NotificationImportance.high,
        usage: NotificationUsage.alarm,
        sound: choice.sound,
        vibration: choice.vibration,
        groupId: channelId,
      ),
      TimerEndChoice.vibrationOnly => NotificationChannel(
        id: vibrationOnlyChannelId,
        name: texts.timerAlertChannelVibrationOnlyName,
        description: texts.timerAlertChannelVibrationOnlyDescription,
        importance: NotificationImportance.high,
        usage: NotificationUsage.alarm,
        sound: choice.sound,
        vibration: choice.vibration,
        groupId: channelId,
      ),
    };
  }

  /// What Android changed of [choice], from the [state] of its channel:
  /// the sound when the channel has no sound any more, or an importance
  /// below the default one (below it Android plays no sound: "LOW makes no
  /// sound", docs/step-5/research/uiux.md, line 1031; "the reminders no
  /// longer sound", docs/step-7/k14-research.md, line 119, from
  /// `NotificationAttentionHelper.java` lines 442 to 445); the vibration
  /// when the channel no longer vibrates. Only the parts that [choice] asks
  /// for. Then (round K19; docs/step-7/trip-release-package-18.md, result
  /// 6): a sound GIVEN, when [choice] asks for none (the vibration only)
  /// and the channel has a sound at an importance at which Android plays
  /// one (the default or above, by the same sources); and the importance
  /// LOWERED, when it is below the one the channel of [choice] is created
  /// with (high, at which Android's table says that it "appears on screen":
  /// docs/step-5/research/uiux.md, finding F6.29). What a channel of an
  /// importance below the default does with its vibration, and whether a
  /// channel of the importance "none" is shown at all, are NOT SOURCED:
  /// nothing is said of them beyond its importance.
  static TimerEndSilence silenceIn(
    TimerEndChoice choice,
    NotificationChannelState state,
  ) {
    final quiet =
        state.importance.index < NotificationImportance.defaultImportance.index;
    final created = _channelIn(const Locale('en'), choice).importance;
    return TimerEndSilence(
      soundOff: choice.sound && (!state.sound || quiet),
      vibrationOff: choice.vibration && !state.vibration,
      soundGiven: !choice.sound && state.sound && !quiet,
      importanceLowered: state.importance.index < created.index,
    );
  }

  @override
  ValueListenable<TimerAlertReach> get reach => _reach;

  @override
  Stream<RunRoute> get runsTouched {
    late final StreamController<RunRoute> out;
    out = StreamController<RunRoute>(
      onListen: () {
        _listener = out;
        _unheard.forEach(out.add);
        _unheard.clear();
      },
      onCancel: () {
        if (identical(_listener, out)) _listener = null;
      },
    );
    return out.stream;
  }

  /// Reads what the phone permits now, and again each time the application
  /// comes back to the front, and starts the ONE pass of the start that
  /// cancels the alerts of the runs no longer in progress
  /// ([cancelAlertsOfClosedRuns]; round K20). The start-up calls it once,
  /// after the binding of Flutter is initialised; a second call does
  /// nothing.
  void followTheForeground() {
    if (_lifecycle != null || _stopped) return;
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(refresh()));
    unawaited(refresh());
    unawaited(cancelAlertsOfClosedRuns());
  }

  /// The pass of the start (round K20; the review of K18, S6): a run closed
  /// (completed, aborted or cancelled) whose process was killed after the
  /// closing was written and before its `cancelAll` reached the phone left
  /// the alert of a timer pending, and its alarm rang later for a checklist
  /// that was no longer in progress (the join cancels only the alerts of
  /// the run it shows, and only of a run in progress).
  ///
  /// It waits until the data is open (with no limit, as the lookup of a
  /// touch, and OUTSIDE the queue of the calls, so that no call waits for
  /// the opening), then, in the queue of the calls: starts the notifications
  /// (the start sets again what it sets again: decision D111 (a)), reads the
  /// run in progress (within [defaultRunLookupLimit]), the timer alerts in
  /// the shade, then the pending ones, and cancels each PENDING timer alert
  /// whose run is not the run in progress:
  ///
  /// - one that opens `timer/<run>` of another run than the run in progress
  ///   (or of any run, when none is in progress);
  /// - one that opens `timer/` (scheduled while the lookup of the run had
  ///   failed: its run is not known) ONLY when no run is in progress: a
  ///   timer alert is the alert of a timer of the run in progress
  ///   (`TimerAlert.slot`: one run is in progress at a time), so with no run
  ///   in progress no timer runs and no end is to come; while a run is in
  ///   progress it may be that run's, and it is left (the join of its screen
  ///   leaves it too).
  ///
  /// Never: an alert of the run in progress (adopted at the start or not, on
  /// the channel it was kept on); a key that the phone shows in the shade
  /// (the cancel would take it out and cut its sound: decision D108 (c));
  /// a key that this process asked for and has not cancelled since; a cell
  /// reminder, or any key that is not a timer alert; an alert whose payload
  /// names nothing that this class writes. A lookup of the run that fails
  /// or is slower than its limit cancels nothing (logged once, as a
  /// warning). Never throws.
  Future<void> cancelAlertsOfClosedRuns() async {
    if (_stopped) return;
    try {
      await _dataOpened();
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        runLookupFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    await _serial(() async {
      if (_stopped) return;
      try {
        await _begin();
        final int? inProgress;
        try {
          inProgress = await _runInProgress().timeout(_runLookupLimit);
        } catch (error, stackTrace) {
          _log.log(
            LogLevel.warning,
            runLookupFailed,
            error: error,
            stackTrace: stackTrace,
          );
          return;
        }
        final inShade = {
          for (final a in await _notifications.active())
            if (isTimerKey(a.key)) a.key,
        };
        final closed = [
          for (final p in await _notifications.pending())
            if (isTimerKey(p.key) &&
                !inShade.contains(p.key) &&
                !_askedHere.contains(p.key) &&
                _ofNoRunInProgress(p.opens, inProgress))
              p.key,
        ];
        for (final key in closed) {
          _held.remove(key);
          _adoptedAt.remove(key);
          await _notifications.cancel(key);
          _known.remove(key);
        }
      } catch (error, stackTrace) {
        _fail(cancelFailed, error, stackTrace);
      }
    });
  }

  /// Whether a timer alert that opens [opens] belongs to no run in progress,
  /// [inProgress] being the run in progress (null: none). See
  /// [cancelAlertsOfClosedRuns].
  static bool _ofNoRunInProgress(String opens, int? inProgress) {
    if (opens == opensPrefix) return inProgress == null;
    final run = runOpenedBy(opens);
    return run != null && run != inProgress;
  }

  /// Stops following the foreground and the touches, and waits for the call
  /// in progress; nothing reaches the phone after it. A test calls it before
  /// it ends. Never throws.
  Future<void> stop() async {
    _stopped = true;
    _lifecycle?.dispose();
    _lifecycle = null;
    await _touches.cancel();
    await _queue;
  }

  /// Runs [work] after every call asked before it.
  Future<T> _serial<T>(Future<T> Function() work) {
    final result = _queue.then((_) => work());
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  void _fail(String sentence, Object error, StackTrace stackTrace) {
    _log.log(LogLevel.error, sentence, error: error, stackTrace: stackTrace);
  }

  static TimerAlertReach _reachOf({
    required bool permitted,
    required bool exact,
  }) => !permitted
      ? TimerAlertReach.notificationsRefused
      : !exact
      ? TimerAlertReach.exactAlarmsRefused
      : TimerAlertReach.alertsWhenLocked;

  @override
  Future<void> refresh() => _serial(_read);

  Future<void> _read() async {
    if (_stopped) return;
    try {
      await _begin();
      final permitted = await _notifications.isPermitted();
      final exact = await _notifications.canScheduleExact();
      _reach.value = _reachOf(permitted: permitted, exact: exact);
      // The phone refused one of the two since an alert was scheduled: what
      // it did with the pending alarms is not in the sources, so every
      // alert is set again at its next request.
      if (!permitted || !exact) _held.clear();
    } catch (error, stackTrace) {
      _fail(readFailed, error, stackTrace);
      _reach.value = TimerAlertReach.notAvailable;
      _held.clear();
    }
  }

  /// What a notification of the timer of the run in progress opens, or null
  /// when the lookup of the run failed (an alert scheduled then opens
  /// [opensPrefix]: no run).
  Future<String?> _opens() async {
    try {
      final run = await _runInProgress().timeout(_runLookupLimit);
      return run == null ? opensPrefix : '$opensPrefix$run';
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        runLookupFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  NotificationContent _content(
    TimerAlert alert,
    NotificationKey key,
    String opens,
    TimerEndChoice choice,
  ) => NotificationContent(
    key: key,
    title: alert.title,
    body: alert.body,
    opens: opens,
    channel: _channelOfTitle(alert.title, choice),
  );

  /// Whether [held] differs from [wanted] by its channel alone, a channel of
  /// the same group (the channels of the three choices: decision D117 (b)):
  /// the same key, title, text and what it opens.
  static bool _onlyItsChannelDiffers(
    NotificationContent held,
    NotificationContent wanted,
  ) =>
      held.key == wanted.key &&
      held.title == wanted.title &&
      held.body == wanted.body &&
      held.opens == wanted.opens &&
      held.channel != wanted.channel &&
      NotificationGroup.of(held.channel) ==
          NotificationGroup.of(wanted.channel);

  /// Whether [held] differs from [wanted] by its channel alone
  /// ([_onlyItsChannelDiffers]), and that channel is the one of another
  /// choice (another id). A channel of the same id named in another
  /// language is not: the whole content is compared, as before (D107 (b)).
  static bool _ofAnotherChoice(
    NotificationContent held,
    NotificationContent wanted,
  ) =>
      held.channel.id != wanted.channel.id &&
      _onlyItsChannelDiffers(held, wanted);

  /// Whether [held] differs from [wanted] by its channel alone
  /// ([_onlyItsChannelDiffers]) and its moment is not further ahead than
  /// [setAgainAtStartMargin]: the alert keeps the channel it was set on,
  /// since an alarm set again that near rings late (decision D111 (a)).
  bool _nearOnItsChannel(
    ({NotificationContent content, DateTime moment}) held,
    NotificationContent wanted,
  ) =>
      _onlyItsChannelDiffers(held.content, wanted) &&
      !held.moment.isAfter(_now().add(setAgainAtStartMargin));

  /// Whether the phone still holds [content] pending under its key, and
  /// would schedule it now the way it was ([_held]): it lets the
  /// application post notifications and set alarms at an exact time, and
  /// its pending list has the key with the same title, text and what it
  /// opens.
  Future<bool> _stillHeld(NotificationContent content) async {
    if (!await _notifications.isPermitted()) return false;
    if (!await _notifications.canScheduleExact()) return false;
    for (final p in await _notifications.pending()) {
      if (p.key == content.key) {
        return p.title == content.title &&
            p.body == content.body &&
            p.opens == content.opens;
      }
    }
    return false;
  }

  @override
  Future<TimerAlertScheduled> scheduleEnd(
    TimerAlert alert,
  ) => _serial(() async {
    final key = keyOf(alert.slot);
    if (key == null || _stopped) return TimerAlertScheduled.notScheduled;
    // Whether an earlier request of this process asked for the key, so that
    // a cancel that throws below gives back what [_askedHere] held.
    final askedBefore = !_askedHere.add(key);
    try {
      await _begin();
      _known.add(key);
      // A moment that has passed (a request queued before the end and run
      // after it, the review of K15, "Should be corrected" 4; decision
      // D108 (c)): nothing is cancelled and nothing is scheduled. The
      // cancel would take the alert that has just rung out of the shade
      // and cut its sound (the plugin's cancelNotification removes the
      // posted notification: FlutterLocalNotificationsPlugin.java 23.0.4,
      // lines 2013 to 2025), and nothing can be scheduled at a moment
      // that has passed (Notifications.scheduleExact). What is remembered
      // of the slot stays: an alert pending at another moment ("Run
      // again" asked after this request) is still the one this process
      // set, and one that has rung is no longer listed pending, which
      // the next request reads (_stillHeld).
      if (!alert.endsAt.isAfter(_now())) {
        return TimerAlertScheduled.notScheduled;
      }
      // The channel of the choice in force now (decision D117 (b)): a
      // field, never a read of the settings on the path of an alert.
      final choice = _choiceNow;
      // Whether an alert kept on the channel of another choice stays there
      // (the choice not known yet, or its one read failed: round K19),
      // taken with it.
      final keptStays = _keptChannelsStay;
      // The same alert, already pending for the same moment, set by this
      // process or again by its start (decision D107 (b); D108 (c)):
      // left alone, nothing cancelled nor set again, so that a return to
      // the front just before the end does not move its alarm (and the
      // summary of its group) past the minimum delay that Android gives
      // an alarm set shortly ahead (docs/step-7/trip-release-package-13
      // .md, "SAID FIRST"; trip-release-package-14.md, P5d and P5e).
      // While the choice is not known yet, an alert that differs from the
      // one asked by its channel alone, the channel of another choice in
      // the timers' group, is the same alert too, however far ahead: in a new process the
      // start set it again on the channel of the choice kept, which the
      // one read has not given yet (the review of round 1b of the answers
      // of 2026-12-23, M1). When the read answers, the rule of a change
      // moves it, or not ([_followTheChoiceKnown]). When the read FAILS,
      // it stays so for the whole process, until the screen gives a choice
      // (round K19; the review of round 1c, S1).
      NotificationContent? content;
      // What the lookup of the run in progress gave (null: it failed), once
      // it was asked.
      String? opens;
      var looked = false;
      final held = _held.remove(key);
      if (held != null) {
        opens = await _opens();
        looked = true;
        // A lookup of the run that failed (slower than its limit): what
        // the alert opens is taken to be what the alert already pending
        // opens, so that the lookup alone never sets it again (the review
        // of K15, "Should be corrected" 2; decision D108 (c)).
        final same = _content(alert, key, opens ?? held.content.opens, choice);
        // The same alert, or the same on the channel of a choice made
        // since, too near its end to be set again on time.
        if ((held.content == same ||
                (keptStays && _ofAnotherChoice(held.content, same)) ||
                _nearOnItsChannel(held, same)) &&
            held.moment.isAtSameMomentAs(exactMomentOf(alert.endsAt)) &&
            await _stillHeld(same)) {
          _held[key] = held;
          _reach.value = TimerAlertReach.alertsWhenLocked;
          return TimerAlertScheduled.exact;
        }
        content = _content(alert, key, opens ?? opensPrefix, choice);
      }
      // A second call for the same slot replaces the first, also when this
      // one schedules nothing.
      try {
        await _notifications.cancel(key);
      } catch (_) {
        // Nothing of this request reached the phone: an entry still pending
        // under the key is one this request did not set (an alert of a
        // timer stopped whose cancel never reached the phone, from the
        // process before). It is not protected from [cancelStale] on the
        // word of this request (round K20; the review of K18, S6, probe
        // P5b: the join left it pending).
        if (!askedBefore) _askedHere.remove(key);
        rethrow;
      }
      final permitted = await _notifications.isPermitted();
      if (!permitted) {
        _reach.value = TimerAlertReach.notificationsRefused;
        return TimerAlertScheduled.notScheduled;
      }
      if (!looked) opens = await _opens();
      content ??= _content(alert, key, opens ?? opensPrefix, choice);
      // An alert that the start set again on the channel it was kept on,
      // asked again for the same moment and words while the kept choice is
      // not known (or its one read failed), but no longer left alone (what
      // this process held of it was forgotten: a request to the diver, the
      // settings of the exact alarms opened, a permission read refused or a
      // failed read; or the phone no longer lists it): set again on THAT
      // channel, not on the channel of the default (round K20; the review of
      // round K19, S2: a diver who kept "vibration only" heard a sound).
      if (keptStays) {
        final adopted = _adoptedAt[key];
        if (adopted != null &&
            adopted.moment.isAtSameMomentAs(exactMomentOf(alert.endsAt)) &&
            _ofAnotherChoice(
              adopted.content,
              _content(alert, key, opens ?? adopted.content.opens, choice),
            )) {
          content = adopted.content;
        }
      }
      switch (await _notifications.scheduleExact(content, alert.endsAt)) {
        case ExactScheduleOutcome.scheduled:
          // Set on another content than the one adopted: the channel it was
          // kept on no longer holds for it.
          if (_adoptedAt[key]?.content != content) _adoptedAt.remove(key);
          _held[key] = (content: content, moment: exactMomentOf(alert.endsAt));
          _reach.value = TimerAlertReach.alertsWhenLocked;
          return TimerAlertScheduled.exact;
        case ExactScheduleOutcome.exactAlarmsRefused:
          _reach.value = TimerAlertReach.exactAlarmsRefused;
          return TimerAlertScheduled.notScheduled;
        case ExactScheduleOutcome.momentPassed:
          return TimerAlertScheduled.notScheduled;
      }
    } catch (error, stackTrace) {
      _fail(scheduleFailed, error, stackTrace);
      return TimerAlertScheduled.notScheduled;
    }
  });

  @override
  Future<bool> showNow(TimerAlert alert) => _serial(() async {
    final key = keyOf(alert.slot);
    if (key == null || _stopped) return false;
    try {
      await _begin();
      _known.add(key);
      // Shown at once, it is no longer pending (Notifications.show).
      _held.remove(key);
      _adoptedAt.remove(key);
      // The channel of the choice in force now: a field, no read.
      final choice = _choiceNow;
      final content = _content(
        alert,
        key,
        await _opens() ?? opensPrefix,
        choice,
      );
      final outcome = await _notifications.show(content);
      if (outcome == ShowOutcome.notAllowed) {
        _reach.value = TimerAlertReach.notificationsRefused;
      }
      return outcome == ShowOutcome.shown;
    } catch (error, stackTrace) {
      _fail(showFailed, error, stackTrace);
      return false;
    }
  });

  @override
  Future<void> cancel(int slot) => _serial(() async {
    final key = keyOf(slot);
    if (key == null) return;
    try {
      await _begin();
    } catch (error, stackTrace) {
      _fail(cancelFailed, error, stackTrace);
      return;
    } finally {
      _held.remove(key);
      _adoptedAt.remove(key);
      _askedHere.remove(key);
    }
    try {
      await _notifications.cancel(key);
      _known.remove(key);
    } catch (error, stackTrace) {
      _fail(cancelFailed, error, stackTrace);
    }
  });

  @override
  Future<void> cancelAll() => _serial(() async {
    try {
      await _begin();
    } catch (error, stackTrace) {
      _fail(cancelFailed, error, stackTrace);
      return;
    } finally {
      _held.clear();
      _adoptedAt.clear();
      _askedHere.clear();
    }
    try {
      final keys = <NotificationKey>{
        ..._known,
        for (final p in await _notifications.pending())
          if (isTimerKey(p.key)) p.key,
        for (final a in await _notifications.active())
          if (isTimerKey(a.key)) a.key,
      };
      for (final key in keys.toList()..sort()) {
        await _notifications.cancel(key);
        _known.remove(key);
      }
    } catch (error, stackTrace) {
      _fail(cancelFailed, error, stackTrace);
    }
  });

  @override
  Future<void> cancelStale({required int runId, required Set<int> keptSlots}) =>
      _serial(() async {
        if (_stopped) return;
        try {
          await _begin();
          final inShade = {
            for (final a in await _notifications.active())
              if (isTimerKey(a.key)) a.key,
          };
          final stale = [
            for (final p in await _notifications.pending())
              if (isTimerKey(p.key) &&
                  runOpenedBy(p.opens) == runId &&
                  !keptSlots.contains(p.key.value - keyBase) &&
                  !inShade.contains(p.key) &&
                  !_askedHere.contains(p.key))
                p.key,
          ];
          for (final key in stale) {
            _held.remove(key);
            _adoptedAt.remove(key);
            await _notifications.cancel(key);
            _known.remove(key);
          }
        } catch (error, stackTrace) {
          _fail(cancelFailed, error, stackTrace);
        }
      });

  @override
  Future<void> askNotifications() => _serial(() async {
    if (_stopped) return;
    // The diver may change what the phone permits: every alert is set again
    // at its next request.
    try {
      try {
        await _begin();
      } finally {
        _held.clear();
      }
      await _notifications.askPermission();
    } catch (error, stackTrace) {
      _fail(askFailed, error, stackTrace);
    }
    await _read();
  });

  @override
  Future<void> openExactAlarmSettings() => _serial(() async {
    if (_stopped) return;
    // The diver may take the exact alarms away there and give them back:
    // every alert is set again at its next request.
    try {
      try {
        await _begin();
      } finally {
        _held.clear();
      }
      await _notifications.openExactAlarmSettings();
    } catch (error, stackTrace) {
      _fail(askFailed, error, stackTrace);
    }
    await _read();
  });

  @override
  TimerEndChoice? get timerEndInForce => _choiceKnown ? _choiceNow : null;

  @override
  TimerEndChoice? get timerEndGivenHere => _chosen;

  @override
  bool get timerEndReadFailed => _choiceReadFailed && _chosen == null;

  @override
  Future<void> followTimerEndChoice(TimerEndChoice choice) {
    if (_stopped) return Future<void>.value();
    _chosen = choice;
    _choiceKnown = true;
    _choiceNow = choice;
    return _serial(_setAgainOnTheChoice);
  }

  /// Once the choice in force is known from the one read: when an alert
  /// that this process holds is on the channel of another choice, the rule of a change ([_setAgainOnTheChoice]); otherwise
  /// nothing reaches the phone.
  Future<void> _followTheChoiceKnown() async {
    if (_stopped || !_anyHeldOffTheChoice()) return;
    await _setAgainOnTheChoice();
  }

  /// Whether an alert this process holds is on the channel of a choice
  /// other than the one in force (another of the three channel ids). An
  /// alert under a timer key on a channel that is none of the three (none
  /// that this class writes) does not count.
  bool _anyHeldOffTheChoice() {
    final inForce = channelIdOf(_choiceNow);
    return _held.values.any((held) {
      final id = held.content.channel.id;
      return id != inForce &&
          TimerEndChoice.values.any((c) => channelIdOf(c) == id);
    });
  }

  /// Sets again on the channel of the choice in force every alert that THIS
  /// process set and still holds on another channel, under its key, at its
  /// moment, with no cancel: the entry and the alarm of the key are
  /// replaced, and nothing rings twice. One whose moment is not further
  /// ahead than [setAgainAtStartMargin] keeps its channel (decision
  /// D111 (a)), and so does one that has rung (its moment has passed): it
  /// is never set again nor cancelled, so it stays in the shade (decision
  /// D108 (c)). When the phone sets nothing (the exact alarms refused since,
  /// or the moment passed), the alert set before is left as it is, on its
  /// channel.
  Future<void> _setAgainOnTheChoice() async {
    if (_stopped) return;
    try {
      await _begin();
      final choice = _choiceNow;
      final after = _now().add(setAgainAtStartMargin);
      for (final MapEntry(key: key, value: held) in _held.entries.toList()) {
        final c = held.content;
        final wanted = NotificationContent(
          key: key,
          title: c.title,
          body: c.body,
          opens: c.opens,
          channel: _channelOfTitle(c.title, choice),
        );
        if (c == wanted) continue;
        // Too near its end, or past it: it keeps its channel (decision
        // D111 (a); D108 (c)).
        if (!held.moment.isAfter(after)) continue;
        final outcome = await _notifications.scheduleExact(wanted, held.moment);
        if (outcome == ExactScheduleOutcome.scheduled) {
          _held[key] = (content: wanted, moment: held.moment);
        }
      }
    } catch (error, stackTrace) {
      _fail(scheduleFailed, error, stackTrace);
    }
  }

  @override
  Future<TimerEndSilence?> silenceOf(TimerEndChoice choice) =>
      _serial(() async {
        if (_stopped) return null;
        if (_notifications case final NotificationChannelStates phone) {
          return _silenceOn(phone, choice);
        }
        // A phone that does not tell the state of its channels.
        return null;
      });

  Future<TimerEndSilence?> _silenceOn(
    NotificationChannelStates phone,
    TimerEndChoice choice,
  ) async {
    try {
      await _begin();
      final state = await phone.channelState(channelIdOf(choice));
      return state == null ? null : silenceIn(choice, state);
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        channelReadFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// A touch on a notification of a timer: the route of its run, when that
  /// run is still the run in progress.
  Future<void> _route(NotificationTouch touch) async {
    final run = runOpenedBy(touch.opens);
    if (run == null) return;
    final int? inProgress;
    try {
      // The opening of the data has no limit (a launch from the touch on a
      // slow phone); the query has it.
      await _dataOpened();
      if (_stopped) return;
      inProgress = await _runInProgress().timeout(_runLookupLimit);
    } catch (error, stackTrace) {
      _log.log(
        LogLevel.warning,
        runLookupFailed,
        error: error,
        stackTrace: stackTrace,
      );
      return;
    }
    if (inProgress != run || _stopped) return;
    final route = RunRoute(run);
    final listener = _listener;
    if (listener != null) {
      listener.add(route);
    } else {
      _unheard.add(route);
    }
  }
}
