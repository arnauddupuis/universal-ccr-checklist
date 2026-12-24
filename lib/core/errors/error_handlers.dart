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
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../log/app_log.dart';

/// The handlers installed by [runWithErrorHandlers], and the way to put the
/// previous ones back.
///
/// Only one set of handlers can be installed at a time: [runWithErrorHandlers]
/// throws a [StateError] while [installed] is not null. This keeps [restore]
/// safe, since a second set would otherwise take the first as its previous
/// handlers, and restoring them out of order would leave stale handlers.
class ErrorHandlers {
  ErrorHandlers._(
    this._previousFrameworkHandler,
    this._previousPlatformHandler,
    this._previousErrorWidgetBuilder,
  );

  final FlutterExceptionHandler? _previousFrameworkHandler;
  final ErrorCallback? _previousPlatformHandler;
  final ErrorWidgetBuilder _previousErrorWidgetBuilder;

  static ErrorHandlers? _installed;

  /// The handlers installed now, or null if none are (never installed, or
  /// restored). A test that started the application can restore them
  /// through this.
  static ErrorHandlers? get installed => _installed;

  /// Puts back the handlers that were installed before, and allows a new
  /// install. Calling it again, or on handlers that are no longer the
  /// installed ones, does nothing. Used by tests; the application keeps its
  /// handlers for its whole life.
  void restore() {
    if (!identical(_installed, this)) {
      return;
    }
    FlutterError.onError = _previousFrameworkHandler;
    PlatformDispatcher.instance.onError = _previousPlatformHandler;
    ErrorWidget.builder = _previousErrorWidgetBuilder;
    _installed = null;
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
/// `debugPrint`).
///
/// No error is swallowed. When the log does not write an error (it returns
/// false or throws), the handler prints the type and the stack trace of the
/// error to [console], in release too, and the platform dispatcher handler
/// returns false, so that the engine also prints the error by its own
/// fallback. The engine prints the full text of the error, and that text can
/// contain what the diver typed: it can then reach the system log of the
/// phone, also in a release build. The code lets it, because an error must
/// never be swallowed, and that log stays on the phone. The record of this
/// decision is `docs/step-7/decisions.md`. Otherwise the platform handler
/// returns true. A handler never
/// throws: a failure of the console, or an error whose text cannot be built,
/// is met by a shorter console line.
///
/// When [debugMode] is false and [releaseErrorWidget] is given, it replaces
/// `ErrorWidget.builder`, so that a part of the screen that failed to build
/// shows that widget (for example a `BrokenPart` with a translated text)
/// instead of a grey box. In debug, Flutter's own red error widget stays.
///
/// The Flutter binding must be initialised inside [body]
/// (`WidgetsFlutterBinding.ensureInitialized()` then `runApp`), so that the
/// binding and the application run in the guarded zone. [body] may be
/// asynchronous: a log whose directory is known only after an `await` is a
/// `DeferredLog`, created before this call and attached inside [body].
///
/// Throws a [StateError], before installing anything, if handlers are
/// already installed (see [ErrorHandlers.installed]).
ErrorHandlers runWithErrorHandlers({
  required AppLog log,
  required void Function() body,
  bool debugMode = kDebugMode,
  ErrorWidgetBuilder? releaseErrorWidget,
  void Function(FlutterErrorDetails details)? presentFrameworkError,
  void Function(String message)? console,
}) {
  if (ErrorHandlers._installed != null) {
    throw StateError(
      'runWithErrorHandlers: handlers are already installed; restore them '
      'first',
    );
  }
  final present = presentFrameworkError ?? FlutterError.presentError;
  final printToConsole = console ?? debugPrint;
  final handlers = ErrorHandlers._(
    FlutterError.onError,
    PlatformDispatcher.instance.onError,
    ErrorWidget.builder,
  );
  ErrorHandlers._installed = handlers;

  // Writes the error to the log, prints it in full in debug, and prints its
  // type and stack trace when the log did not write it. Returns whether the
  // log wrote it. Never throws.
  bool report(
    String kind,
    Object error,
    StackTrace? stack, {
    LogLevel level = LogLevel.error,
    List<LogField> fields = const [],
    void Function()? presentInDebug,
  }) {
    var written = false;
    try {
      written = log.log(
        level,
        kind,
        fields: fields,
        error: error,
        stackTrace: stack,
      );
    } catch (_) {
      written = false;
    }
    if (debugMode) {
      _safely(
        presentInDebug ??
            () => printToConsole('$kind: ${_describe(error)}\n$stack'),
        () => printToConsole('$kind: ${error.runtimeType}\n$stack'),
      );
    }
    if (!written) {
      _safely(
        () => printToConsole(
          '$kind, not written to the log: ${error.runtimeType}\n$stack',
        ),
        () => printToConsole('$kind, not written to the log'),
      );
    }
    return written;
  }

  FlutterError.onError = (FlutterErrorDetails details) {
    report(
      'Framework error',
      details.exception,
      details.stack,
      level: details.silent ? LogLevel.warning : LogLevel.error,
      fields: [LogField.flag('silent', details.silent)],
      presentInDebug: () => present(details),
    );
  };

  // Returning true tells the engine that the error was handled, so that it
  // does not use its own fallback (printing to stderr). It is true only when
  // the log wrote the error.
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) =>
      report('Platform dispatcher error', error, stack);

  if (!debugMode && releaseErrorWidget != null) {
    ErrorWidget.builder = releaseErrorWidget;
  }

  runZonedGuarded(body, (Object error, StackTrace stack) {
    report('Zone error', error, stack);
  });

  return handlers;
}

/// The text of [error], or its type if building the text throws.
String _describe(Object error) {
  try {
    return '$error';
  } catch (_) {
    return '${error.runtimeType} (its text could not be built)';
  }
}

/// Runs [action]; if it throws, runs [fallback]; if that throws too, gives up,
/// since nothing is left to report with.
void _safely(void Function() action, void Function() fallback) {
  try {
    action();
  } catch (_) {
    try {
      fallback();
    } catch (_) {
      // Nothing is left to report with.
    }
  }
}
