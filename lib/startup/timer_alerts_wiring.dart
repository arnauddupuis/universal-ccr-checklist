import 'dart:async';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;

import '../core/log/app_log.dart';
import '../l10n/app_localizations.dart';
import '../navigation/route_arguments.dart';
import '../platform/notifications/notifications.dart';
import '../ui/common/timer_alerts.dart';
import '../ui/run/run_join.dart' show StaleTimerAlerts;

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
///   phone still lists it pending with the same title,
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
/// - Every call is queued behind the one before it, so that a cancel at the
///   closing never runs before a schedule asked earlier. No call throws: a
///   failure of the phone is logged once, by its type, with a fixed sentence
///   (decision D59 (g)), and the call says that it did nothing.
final class StartedTimerAlerts
    implements TimerAlerts, TimerAlertTouches, StaleTimerAlerts {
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
  /// `PluginNotifications` judges the future on). Does no I/O.
  StartedTimerAlerts({
    required this._notifications,
    required Stream<NotificationTouch> touches,
    required this._runInProgress,
    required this._log,
    Future<void> Function()? dataOpened,
    Locale Function()? language,
    DateTime Function()? now,
    this._runLookupLimit = defaultRunLookupLimit,
  }) : _dataOpened = dataOpened ?? _alreadyOpen,
       _language = language ?? _phoneLanguage,
       _now = now ?? DateTime.now {
    _touches = touches.listen((touch) => unawaited(_route(touch)));
  }

  /// The key of the alert of slot 0: the key of slot n is this plus n
  /// (map-m6.md, open point O4: `othersMinimum + 100000 + row ordinal`).
  static const int keyBase = NotificationKey.othersMinimum + 100000;

  /// The largest slot that gets an alert.
  static const int slotMaximum = 99999;

  /// The identifier of the channel of the alerts. Never change it once a
  /// build is on a phone: Android would keep the old channel, with its
  /// importance and its sound, and create a second one.
  static const String channelId = 'timer-end';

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

  final Notifications _notifications;
  final Future<int?> Function() _runInProgress;
  final Future<void> Function() _dataOpened;
  final AppLog _log;
  final Locale Function() _language;
  final DateTime Function() _now;
  final Duration _runLookupLimit;

  final ValueNotifier<TimerAlertReach> _reach = ValueNotifier(
    TimerAlertReach.notAvailable,
  );
  late final StreamSubscription<NotificationTouch> _touches;
  final Set<NotificationKey> _known = {};

  /// The keys that a request of THIS process ([scheduleEnd]) asked for and
  /// that no cancel of this process has taken since ([cancel], [cancelAll],
  /// [cancelStale]): never cancelled by [cancelStale], so that a timer
  /// started while a join runs on a view read before the start keeps its
  /// alert. A new process starts with none: an alert that its start set
  /// again ([_begin]) was asked by the process before.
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

  /// The channel of the alerts, named in [_language]: high importance, and
  /// the alarm usage, so that the sound follows the volume of the alarms and
  /// the phone vibrates (decision D61 (h): fixed before the first install on
  /// a phone, since Android keeps them once the channel exists).
  NotificationChannel get channel => _channelIn(_language());

  /// The channel of [alert], named in the language the application shows,
  /// as the channel of the cell reminders is (one rule for the two
  /// channels: decision D65 (p); docs/step-7/reviews/m5/wave-2-review-a.md,
  /// "Should" 3). The caller gives the title in that language, from the one
  /// set of texts of the alert of a timer (`timerEndTitle`, decision D65
  /// (j)): the language is the one whose `timerEndTitle` is that title. A
  /// title that is in none of them (a caller of the tests) leaves the
  /// channel as [channel] names it.
  NotificationChannel channelFor(TimerAlert alert) {
    for (final locale in AppLocalizations.supportedLocales) {
      if (lookupAppLocalizations(locale).timerEndTitle == alert.title) {
        return _channelIn(Locale(locale.languageCode));
      }
    }
    return channel;
  }

  static NotificationChannel _channelIn(Locale language) {
    final texts = lookupAppLocalizations(language);
    return NotificationChannel(
      id: channelId,
      name: texts.timerAlertChannelName,
      description: texts.timerAlertChannelDescription,
      importance: NotificationImportance.high,
      usage: NotificationUsage.alarm,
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
  /// comes back to the front. The start-up calls it once, after the binding
  /// of Flutter is initialised; a second call does nothing.
  void followTheForeground() {
    if (_lifecycle != null || _stopped) return;
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(refresh()));
    unawaited(refresh());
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
  ) => NotificationContent(
    key: key,
    title: alert.title,
    body: alert.body,
    opens: opens,
    channel: channelFor(alert),
  );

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
  Future<TimerAlertScheduled> scheduleEnd(TimerAlert alert) =>
      _serial(() async {
        final key = keyOf(alert.slot);
        if (key == null || _stopped) return TimerAlertScheduled.notScheduled;
        _askedHere.add(key);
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
          // The same alert, already pending for the same moment, set by this
          // process or again by its start (decision D107 (b); D108 (c)):
          // left alone, nothing cancelled nor set again, so that a return to
          // the front just before the end does not move its alarm (and the
          // summary of its group) past the minimum delay that Android gives
          // an alarm set shortly ahead (docs/step-7/trip-release-package-13
          // .md, "SAID FIRST"; trip-release-package-14.md, P5d and P5e).
          NotificationContent? content;
          final held = _held.remove(key);
          if (held != null) {
            final opens = await _opens();
            // A lookup of the run that failed (slower than its limit): what
            // the alert opens is taken to be what the alert already pending
            // opens, so that the lookup alone never sets it again (the review
            // of K15, "Should be corrected" 2; decision D108 (c)).
            final same = _content(alert, key, opens ?? held.content.opens);
            if (held.content == same &&
                held.moment.isAtSameMomentAs(exactMomentOf(alert.endsAt)) &&
                await _stillHeld(same)) {
              _held[key] = held;
              _reach.value = TimerAlertReach.alertsWhenLocked;
              return TimerAlertScheduled.exact;
            }
            content = _content(alert, key, opens ?? opensPrefix);
          }
          // A second call for the same slot replaces the first, also when this
          // one schedules nothing.
          await _notifications.cancel(key);
          final permitted = await _notifications.isPermitted();
          if (!permitted) {
            _reach.value = TimerAlertReach.notificationsRefused;
            return TimerAlertScheduled.notScheduled;
          }
          content ??= _content(alert, key, await _opens() ?? opensPrefix);
          switch (await _notifications.scheduleExact(content, alert.endsAt)) {
            case ExactScheduleOutcome.scheduled:
              _held[key] = (
                content: content,
                moment: exactMomentOf(alert.endsAt),
              );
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
      final content = _content(alert, key, await _opens() ?? opensPrefix);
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
