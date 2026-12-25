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
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/errors/broken_part.dart';
import '../core/errors/error_handlers.dart';
import '../core/log/app_log.dart';
import '../core/log/deferred_log.dart';
import '../core/log/file_log.dart';
import '../data/seeding/asset_shipped_files.dart';
import '../data/seeding/shipped_content.dart';
import '../data/settings/settings_repository.dart';
import '../data/settings/settings_store.dart';
import '../l10n/app_localizations.dart';
import '../platform/notifications/notifications.dart';
import '../platform/notifications/plugin_notifications.dart';
import '../reminders/cell_reminder_facts.dart' show unitOpenedBy;
import '../ui/common/cell_reminders.dart' show ReminderPermission;
import '../ui/common/timer_alerts.dart' show TimerAlertReach;
import 'application_data.dart';
import 'cell_reminders_wiring.dart';
import 'database_location.dart';
import 'log_directory.dart';
import 'timer_alerts_wiring.dart';

/// The application as started by [startApplication].
class StartedApplication {
  StartedApplication._(
    this.handlers,
    this.log,
    this.ready,
    this.logAttached,
    this.data,
    this.reminders,
    this.timerAlerts,
    this.touches,
  );

  /// The error handlers installed at start. The application keeps them for
  /// its whole life; a test that starts the application calls
  /// [ErrorHandlers.restore] before it ends, so that it can start the
  /// application again, and before any expectation can fail, so that the
  /// failure reaches the test framework and not the application's handlers.
  final ErrorHandlers handlers;

  /// The log of the application. It keeps its entries in memory until the
  /// directory of the log is known, then writes them to the file
  /// ([DeferredLog.target] is then the `FileLog`).
  final DeferredLog log;

  /// Completes once the start-up has run: the application widget is given
  /// to Flutter. It completes also if the start-up failed; the failure is
  /// then reported by the handlers, like any other error.
  final Future<void> ready;

  /// Completes once the search for the directory of the log has ended: the
  /// `FileLog` is attached to [log], or the directory could not be found and
  /// the log stays in memory. Never completes while the platform does not
  /// answer, nor if the Flutter binding could not be initialised; the
  /// application runs meanwhile.
  final Future<void> logAttached;

  /// The data of the application: its database, opened and seeded at start.
  /// A test calls [StartedCellReminders.stop] of [reminders], then closes
  /// it, before it deletes its folders.
  final DatabaseApplicationData data;

  /// The reminders of the age of the cells over [data]: the one scheduler
  /// of the process, which the application gets as its `CellReminders` and
  /// as its `DiverDeletions` (decisions D55 (a) to (c), D59 (b)). Its
  /// reports and its `stop()` are for the code that is not a screen (the
  /// integration test of the gate of M4).
  final StartedCellReminders reminders;

  /// The alerts of the end of a timer over the same notifications: the one
  /// implementation of the process, which the application gets as its
  /// `TimerAlerts` and its `TimerAlertTouches` (decision D62 (e)). Its
  /// `stop()` is for the code that is not a screen (tests).
  final StartedTimerAlerts timerAlerts;

  /// The one listener of the touches of the notifications (decision
  /// D62 (e)), which hands them to [reminders] and [timerAlerts].
  final NotificationTouchRoutes touches;
}

/// The data of the application as [startApplication] builds it, in the
/// folders of [location], seeded from [shippedFiles], logging to [log],
/// with the clock [now]: its runs read the delay of the offer to redo the
/// positive check that the diver set through [phoneSettings], handed the
/// largest delay of the shipped content (general rule GR14; decision D117
/// (b), (c)). One function, so that a test reaches the very wiring that the
/// application runs (test/startup/redo_offer_wiring_test.dart; the review
/// of the R18 content round, M1).
DatabaseApplicationData startedApplicationData({
  required DatabaseLocation location,
  required ShippedFileSource shippedFiles,
  required AppLog log,
  required SettingsRepository phoneSettings,
  DateTime Function()? now,
}) => DatabaseApplicationData(
  location: location,
  shippedFiles: shippedFiles,
  log: log,
  now: now,
  redoOfferSetting: (largestHours) =>
      phoneSettings.redoOfferSetting(largestHours: largestHours),
);

/// Starts the application: the log, the error handlers, then the
/// application on [settings], with its database in the folders that
/// [databaseLocation] gives, seeded from [shippedFiles] (the assets of the
/// application when null).
///
/// In this order, as `runWithErrorHandlers` and `DeferredLog` ask:
///
/// 1. A [DeferredLog] is created, so that an error raised before the
///    directory of the log is known is kept, and printed to the console
///    since it is not written yet; it is handed over to the file once the
///    directory is known.
/// 2. The error handlers are installed with it, and the rest runs in their
///    guarded zone.
/// 3. The Flutter binding is initialised inside that zone, and the
///    application runs at once: it never waits for the directory of the
///    log, so that a platform that does not answer cannot leave the screen
///    blank.
/// 4. Meanwhile the directory comes from [logDirectory], and a [FileLog] in
///    it is attached. If the directory cannot be found, the log stays in
///    memory (up to its bound) and every error is still printed to the
///    console by the handlers; the same holds while the platform has not
///    answered. If it cannot be written, the `FileLog` says so on each
///    entry, and the handlers print every error to the console too.
/// 5. The application opens its data as it starts, beside the disclaimer,
///    which never waits for it: the shipped files are decoded, the database
///    is opened in the folders of [databaseLocation] and seeded
///    ([DatabaseApplicationData]). A failure shows a failure screen in place
///    of the home screen, and the file is left as it was.
///
/// A read of [settings] at start that takes longer than
/// [settingsReadTimeLimit] counts as failed: the disclaimer is shown, and a
/// warning is logged (see `SettingsRepository` and
/// [defaultSettingsReadTimeLimit], an engineering default). The theme and
/// the language chosen by the diver are read at start too, at the same time
/// and within the same limit, under the same empty page (`ShellSettings`;
/// decision D43 (b)); one that cannot be read in time follows the phone.
/// Nothing is written to [settings] at start.
///
/// [locale] forces a language, winning over the language chosen in the
/// settings; it is for tests, and `lib/main.dart` never gives it (decision
/// D43 (c)).
///
/// The reminders of the age of the cells ([StartedApplication.reminders])
/// reach the phone through [notifications], the notifications of this
/// platform when null (`notificationsOfThisPlatform`); a test gives a
/// `FakeNotifications`. Their passes start once the application has loaded
/// its settings (`CellRemindersRunner`), and the application deletes units
/// and cells through them, always (decision D55 (c)). The alerts of the end
/// of a timer ([StartedApplication.timerAlerts]) reach the phone through
/// the SAME [notifications], and one dispatcher listens to its touches from
/// the start ([StartedApplication.touches]; decision D62 (e)); what the
/// phone permits for the alerts is read once the binding is initialised,
/// and again each time the application comes back to the front.
///
/// In a release build a part of the screen that fails to build shows
/// [TranslatedBrokenPart]. [clock], [debugMode] and [console] are given to
/// the log and the handlers; tests set them.
StartedApplication startApplication({
  required LogDirectory logDirectory,
  required SettingsStore settings,
  required DatabaseLocation databaseLocation,
  ShippedFileSource? shippedFiles,
  DateTime Function()? databaseClock,
  LogClock clock = DateTime.now,
  bool debugMode = kDebugMode,
  void Function(String message)? console,
  Locale? locale,
  Duration settingsReadTimeLimit = defaultSettingsReadTimeLimit,
  Notifications? notifications,
}) {
  final printToConsole = console ?? debugPrint;
  final log = DeferredLog(clock: clock);
  final ready = Completer<void>();
  final logAttached = Completer<void>();
  // The settings of the phone that the data and the timer alerts read
  // (decision D117 (b)): the same store as the application's, each read
  // within the time limit of the settings, never throwing.
  final phoneSettings = SettingsRepository(
    store: settings,
    log: log,
    readTimeLimit: settingsReadTimeLimit,
  );
  final data = startedApplicationData(
    location: databaseLocation,
    shippedFiles: shippedFiles ?? AssetShippedFiles(rootBundle),
    log: log,
    now: databaseClock,
    phoneSettings: phoneSettings,
  );
  // ONE instance of the notifications for the process, shared by the cell
  // reminders and the timer alerts, and ONE listener of its touches, from
  // the start (decision D62 (e)).
  final phone = notifications ?? notificationsOfThisPlatform();
  final touches = NotificationTouchRoutes(phone.touches);
  final reminders = StartedCellReminders(
    data: data,
    notifications: phone,
    log: log,
    unitTouches: touches.unitTouches,
  );
  final timerAlerts = StartedTimerAlerts(
    notifications: phone,
    touches: touches.timerTouches,
    // The opening of the data has no limit; the query of the run in
    // progress has the limit of the lookup (decision D65 (p)).
    dataOpened: () async {
      await data.open();
    },
    runInProgress: () async =>
        (await (await data.open()).database.runInProgress())?.id,
    log: log,
    // The read that tells a failure (null) from a choice: a read that fails
    // must not move the alerts a new process adopted (round K19).
    timerEndChoice: phoneSettings.keptTimerEndChoice,
  );
  followOnePermission(reminders, timerAlerts);
  final handlers = runWithErrorHandlers(
    log: log,
    debugMode: debugMode,
    console: printToConsole,
    releaseErrorWidget: (details) => const TranslatedBrokenPart(),
    body: () {
      try {
        WidgetsFlutterBinding.ensureInitialized();
        // Not awaited: the application runs while the directory is found.
        unawaited(
          _attachFileLog(
            log,
            logDirectory,
            clock,
            debugMode,
            printToConsole,
          ).whenComplete(logAttached.complete),
        );
        log.log(LogLevel.info, 'Application started');
        timerAlerts.followTheForeground();
        runApp(
          UniversalCcrChecklistApp(
            settings: settings,
            data: data,
            log: log,
            locale: locale,
            settingsReadTimeLimit: settingsReadTimeLimit,
            deletions: reminders,
            reminders: reminders,
            timerAlerts: timerAlerts,
            timerAlertTouches: timerAlerts,
          ),
        );
      } finally {
        ready.complete();
      }
    },
  );
  return StartedApplication._(
    handlers,
    log,
    ready.future,
    logAttached.future,
    data,
    reminders,
    timerAlerts,
    touches,
  );
}

/// Makes the two users of the ONE permission to post notifications follow
/// each other (decision D78 (e)): the cell reminders ask for it from the
/// screen of a unit or the settings ([StartedCellReminders.askPermission]),
/// the timer alerts from a timed step of a checklist
/// ([StartedTimerAlerts.askNotifications]), and each reads what the phone
/// permits only by its own calls, at a pass of the reminders or a read of
/// the alerts, and at a return to the foreground. So that neither says a
/// stale permission until then:
///
/// - when what the timer alerts read says otherwise than the status of the
///   reminders (notifications refused, against permitted, or the other
///   way), the reminders run a pass, which reads the phone again and
///   schedules what waited ([StartedCellReminders.readThePermissionAgain]:
///   nothing before their first pass);
/// - when the permission of the status of the reminders says otherwise
///   than what the timer alerts read, the alerts read the phone again
///   ([StartedTimerAlerts.refresh]).
///
/// Each side acts only when the two differ, and a status or a reach that is
/// not known (a failure, or not read yet) moves nothing: two reads that
/// agree end it.
void followOnePermission(
  StartedCellReminders reminders,
  StartedTimerAlerts timerAlerts,
) {
  bool? permittedByAlerts() => switch (timerAlerts.reach.value) {
    TimerAlertReach.notAvailable => null,
    TimerAlertReach.notificationsRefused => false,
    TimerAlertReach.exactAlarmsRefused ||
    TimerAlertReach.alertsWhenLocked => true,
  };
  bool? permittedByReminders() => switch (reminders.status.value.permission) {
    ReminderPermission.unknown => null,
    ReminderPermission.notPermitted => false,
    ReminderPermission.permitted => true,
  };
  timerAlerts.reach.addListener(() {
    final alerts = permittedByAlerts();
    final status = permittedByReminders();
    if (alerts != null && status != null && alerts != status) {
      unawaited(reminders.readThePermissionAgain());
    }
  });
  reminders.status.addListener(() {
    final alerts = permittedByAlerts();
    final status = permittedByReminders();
    if (alerts != null && status != null && alerts != status) {
      unawaited(timerAlerts.refresh());
    }
  });
}

/// The ONE listener of the touches of the notifications of the process
/// (decision D62 (e); `Notifications.touches` takes one listener, and the
/// cell reminders held it alone until the timer alerts came). It listens
/// from the start of the application, before any pass of the reminders,
/// and hands each touch to one user by what the notification opens
/// (`NotificationContent.opens`):
///
/// - `unit/<id>` (`unitOpenedBy` of the cell reminders) to [unitTouches],
///   which the cell reminders listen to from their first pass;
/// - `timer/...` (`StartedTimerAlerts.opensPrefix`) to [timerTouches], which
///   the timer alerts listen to from their construction;
/// - anything else (a text of an older build, the probe of a test) is
///   dropped.
///
/// Each of the two streams takes one listener, and keeps for it the touches
/// that come before it listens: the touch that launched the application is
/// given once, to its user, whenever that user starts to listen.
final class NotificationTouchRoutes {
  /// The dispatcher of [touches], which it listens to at once.
  NotificationTouchRoutes(Stream<NotificationTouch> touches) {
    _subscription = touches.listen(_route);
  }

  late final StreamSubscription<NotificationTouch> _subscription;
  final StreamController<NotificationTouch> _units = StreamController();
  final StreamController<NotificationTouch> _timers = StreamController();

  /// The touches on the reminders of the cells.
  Stream<NotificationTouch> get unitTouches => _units.stream;

  /// The touches on the alerts of the timers.
  Stream<NotificationTouch> get timerTouches => _timers.stream;

  void _route(NotificationTouch touch) {
    if (unitOpenedBy(touch.opens) != null) {
      _units.add(touch);
    } else if (touch.opens.startsWith(StartedTimerAlerts.opensPrefix)) {
      _timers.add(touch);
    }
  }

  /// Stops listening to the touches of the phone. A test calls it before
  /// it ends.
  Future<void> stop() => _subscription.cancel();
}

Future<void> _attachFileLog(
  DeferredLog log,
  LogDirectory logDirectory,
  LogClock clock,
  bool debugMode,
  void Function(String message) console,
) async {
  try {
    final directory = await logDirectory.find();
    log.attach(
      FileLog(
        directory: directory,
        clock: clock,
        debugMode: debugMode,
        console: console,
      ),
    );
  } catch (error, stackTrace) {
    const message =
        'The directory of the log is not known; the log stays '
        'in memory';
    if (!log.log(
      LogLevel.error,
      message,
      error: error,
      stackTrace: stackTrace,
    )) {
      // Not written anywhere: printed, as the handlers do, with the type of
      // the error only.
      console('$message: ${error.runtimeType}\n$stackTrace');
    }
  }
}

/// A [BrokenPart] with its text in the language of the application, or in
/// English where no language is known (above the application widget).
class TranslatedBrokenPart extends StatelessWidget {
  /// Creates it.
  const TranslatedBrokenPart({super.key});

  @override
  Widget build(BuildContext context) {
    final texts =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        lookupAppLocalizations(const Locale('en'));
    return BrokenPart(message: texts.brokenPartMessage);
  }
}
