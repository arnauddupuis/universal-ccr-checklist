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
import 'application_data.dart';
import 'cell_reminders_wiring.dart';
import 'database_location.dart';
import 'log_directory.dart';

/// The application as started by [startApplication].
class StartedApplication {
  StartedApplication._(
    this.handlers,
    this.log,
    this.ready,
    this.logAttached,
    this.data,
    this.reminders,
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
}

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
/// and cells through them, always (decision D55 (c)).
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
  final data = DatabaseApplicationData(
    location: databaseLocation,
    shippedFiles: shippedFiles ?? AssetShippedFiles(rootBundle),
    log: log,
    now: databaseClock,
  );
  final reminders = StartedCellReminders(
    data: data,
    notifications: notifications ?? notificationsOfThisPlatform(),
    log: log,
  );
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
        runApp(
          UniversalCcrChecklistApp(
            settings: settings,
            data: data,
            log: log,
            locale: locale,
            settingsReadTimeLimit: settingsReadTimeLimit,
            deletions: reminders,
            reminders: reminders,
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
  );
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
