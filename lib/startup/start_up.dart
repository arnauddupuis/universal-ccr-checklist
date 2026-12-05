import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/errors/broken_part.dart';
import '../core/errors/error_handlers.dart';
import '../core/log/app_log.dart';
import '../core/log/deferred_log.dart';
import '../core/log/file_log.dart';
import '../data/settings/settings_store.dart';
import '../l10n/app_localizations.dart';
import 'log_directory.dart';

/// The application as started by [startApplication].
class StartedApplication {
  StartedApplication._(this.handlers, this.log, this.ready);

  /// The error handlers installed at start. The application keeps them for
  /// its whole life; a test that starts the application calls
  /// [ErrorHandlers.restore] before it ends, so that it can start the
  /// application again.
  final ErrorHandlers handlers;

  /// The log of the application. It keeps its entries in memory until the
  /// directory of the log is known, then writes them to the file
  /// ([DeferredLog.target] is then the `FileLog`).
  final DeferredLog log;

  /// Completes once the application widget is given to Flutter.
  final Future<void> ready;
}

/// Starts the application: the log, the error handlers, then the
/// application on [settings].
///
/// In this order, as `runWithErrorHandlers` and `DeferredLog` ask:
///
/// 1. A [DeferredLog] is created, so that an error raised before the
///    directory of the log is known is kept, and printed to the console
///    since it is not written yet; it is handed over to the file once the
///    directory is known.
/// 2. The error handlers are installed with it, and the rest runs in their
///    guarded zone.
/// 3. The Flutter binding is initialised inside that zone, then the
///    directory comes from [logDirectory], and a [FileLog] in it is
///    attached. If the directory cannot be found, the log stays in memory
///    (up to its bound) and every error is still printed to the console by
///    the handlers. If it cannot be written, the `FileLog` says so on each
///    entry, and the handlers print every error to the console too.
/// 4. The application runs.
///
/// In a release build a part of the screen that fails to build shows
/// [TranslatedBrokenPart]. [clock], [debugMode] and [console] are given to
/// the log and the handlers; tests set them.
StartedApplication startApplication({
  required LogDirectory logDirectory,
  required SettingsStore settings,
  LogClock clock = DateTime.now,
  bool debugMode = kDebugMode,
  void Function(String message)? console,
  Locale? locale,
}) {
  final printToConsole = console ?? debugPrint;
  final log = DeferredLog(clock: clock);
  final ready = Completer<void>();
  final handlers = runWithErrorHandlers(
    log: log,
    debugMode: debugMode,
    console: printToConsole,
    releaseErrorWidget: (details) => const TranslatedBrokenPart(),
    body: () async {
      WidgetsFlutterBinding.ensureInitialized();
      await _attachFileLog(log, logDirectory, clock, debugMode, printToConsole);
      log.log(LogLevel.info, 'Application started');
      runApp(
        UniversalCcrChecklistApp(settings: settings, log: log, locale: locale),
      );
      ready.complete();
    },
  );
  return StartedApplication._(handlers, log, ready.future);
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
