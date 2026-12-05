import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../log/app_log.dart';

/// The handlers installed by [runWithErrorHandlers], and the way to put the
/// previous ones back.
class ErrorHandlers {
  ErrorHandlers._(
    this._previousFrameworkHandler,
    this._previousPlatformHandler,
    this._previousErrorWidgetBuilder,
  );

  final FlutterExceptionHandler? _previousFrameworkHandler;
  final ErrorCallback? _previousPlatformHandler;
  final ErrorWidgetBuilder _previousErrorWidgetBuilder;

  /// Puts back the handlers that were installed before. Used by tests; the
  /// application keeps its handlers for its whole life.
  void restore() {
    FlutterError.onError = _previousFrameworkHandler;
    PlatformDispatcher.instance.onError = _previousPlatformHandler;
    ErrorWidget.builder = _previousErrorWidgetBuilder;
  }
}

/// Installs the error handlers of the application, then runs [body] in a
/// guarded zone, and returns the installed handlers.
///
/// Three kinds of errors are sent to [log], at [LogLevel.error] (a framework
/// error that Flutter marks as silent at [LogLevel.warning]):
///
/// - errors of the framework, through `FlutterError.onError`;
/// - errors that reach the platform dispatcher, through
///   `PlatformDispatcher.instance.onError`;
/// - errors of the zone that runs [body], through `runZonedGuarded`.
///
/// Only the type and the stack trace of an error reach the log, because its
/// text can contain what the diver typed. When [debugMode] is true (the
/// default in a debug build), every error is also given in full to the
/// console: framework errors through [presentFrameworkError] (by default
/// `FlutterError.presentError`), the others through [console] (by default
/// `debugPrint`). No error is swallowed: each one is logged, and in debug
/// printed.
///
/// When [debugMode] is false and [releaseErrorWidget] is given, it replaces
/// `ErrorWidget.builder`, so that a part of the screen that failed to build
/// shows that widget (for example a `BrokenPart` with a translated text)
/// instead of a grey box. In debug, Flutter's own red error widget stays.
///
/// The Flutter binding must be initialised inside [body]
/// (`WidgetsFlutterBinding.ensureInitialized()` then `runApp`), so that the
/// binding and the application run in the guarded zone.
ErrorHandlers runWithErrorHandlers({
  required AppLog log,
  required void Function() body,
  bool debugMode = kDebugMode,
  ErrorWidgetBuilder? releaseErrorWidget,
  void Function(FlutterErrorDetails details)? presentFrameworkError,
  void Function(String message)? console,
}) {
  final present = presentFrameworkError ?? FlutterError.presentError;
  final printToConsole = console ?? debugPrint;
  final handlers = ErrorHandlers._(
    FlutterError.onError,
    PlatformDispatcher.instance.onError,
    ErrorWidget.builder,
  );

  FlutterError.onError = (FlutterErrorDetails details) {
    log.log(
      details.silent ? LogLevel.warning : LogLevel.error,
      'Framework error',
      fields: [LogField.flag('silent', details.silent)],
      error: details.exception,
      stackTrace: details.stack,
    );
    if (debugMode) {
      present(details);
    }
  };

  // Returning true tells the engine that the error was handled, so that it
  // does not use its own fallback (printing to stderr); the log and, in
  // debug, the console have it.
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    log.log(
      LogLevel.error,
      'Platform dispatcher error',
      error: error,
      stackTrace: stack,
    );
    if (debugMode) {
      printToConsole('Platform dispatcher error: $error\n$stack');
    }
    return true;
  };

  if (!debugMode && releaseErrorWidget != null) {
    ErrorWidget.builder = releaseErrorWidget;
  }

  runZonedGuarded(body, (Object error, StackTrace stack) {
    log.log(LogLevel.error, 'Zone error', error: error, stackTrace: stack);
    if (debugMode) {
      printToConsole('Zone error: $error\n$stack');
    }
  });

  return handlers;
}
