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
import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/errors/broken_part.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/core/log/deferred_log.dart';
import 'package:universal_ccr_checklist/core/log/file_log.dart';

/// Test fixture: one entry received by [_RecordingLog].
class _Entry {
  _Entry(this.level, this.message, this.fields, this.error, this.stackTrace);
  final LogLevel level;
  final String message;
  final List<LogField> fields;
  final Object? error;
  final StackTrace? stackTrace;
}

/// Test fixture: a log that keeps its entries in memory, and reports them
/// written unless [fails] is set.
class _RecordingLog implements AppLog {
  final List<_Entry> entries = [];
  bool fails = false;
  bool throws = false;

  @override
  bool log(
    LogLevel level,
    String message, {
    List<LogField> fields = const [],
    Object? error,
    StackTrace? stackTrace,
    DateTime? time,
  }) {
    if (throws) {
      throw StateError('fixture: the log broke');
    }
    entries.add(_Entry(level, message, fields, error, stackTrace));
    return !fails;
  }
}

/// Test fixture: an error whose text cannot be built.
class _UnprintableError extends Error {
  @override
  String toString() => throw StateError('fixture: no text');
}

void main() {
  late _RecordingLog log;
  late List<String> console;
  late List<FlutterErrorDetails> presented;

  setUp(() {
    log = _RecordingLog();
    console = [];
    presented = [];
  });

  ErrorHandlers install({
    required bool debugMode,
    void Function()? body,
    ErrorWidgetBuilder? releaseErrorWidget,
    AppLog? into,
    void Function(String message)? toConsole,
  }) {
    final handlers = runWithErrorHandlers(
      log: into ?? log,
      body: body ?? () {},
      debugMode: debugMode,
      releaseErrorWidget: releaseErrorWidget,
      presentFrameworkError: presented.add,
      console: toConsole ?? console.add,
    );
    addTearDown(handlers.restore);
    return handlers;
  }

  test('a framework error reaches the log, and the console in debug', () {
    install(debugMode: true);
    final error = StateError('broken');
    final stack = StackTrace.current;
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack),
    );

    expect(log.entries, hasLength(1));
    final entry = log.entries.single;
    expect(entry.level, LogLevel.error);
    expect(entry.message, 'Framework error');
    expect(entry.error, same(error));
    expect(entry.stackTrace, same(stack));
    expect(presented.single.exception, same(error));
  });

  test('a silent framework error is logged as a warning', () {
    install(debugMode: true);
    FlutterError.reportError(
      FlutterErrorDetails(exception: StateError('quiet'), silent: true),
    );
    expect(log.entries.single.level, LogLevel.warning);
    expect(log.entries.single.fields.single.toString(), 'silent=true');
  });

  test('in release, a framework error reaches the log only', () {
    install(debugMode: false);
    FlutterError.reportError(FlutterErrorDetails(exception: StateError('x')));
    expect(log.entries, hasLength(1));
    expect(presented, isEmpty);
  });

  test('a platform dispatcher error reaches the log and is handled', () {
    install(debugMode: true);
    final error = StateError('platform');
    final stack = StackTrace.current;

    final handled = PlatformDispatcher.instance.onError!(error, stack);

    expect(handled, isTrue);
    final entry = log.entries.single;
    expect(entry.level, LogLevel.error);
    expect(entry.message, 'Platform dispatcher error');
    expect(entry.error, same(error));
    expect(entry.stackTrace, same(stack));
    expect(console.single, startsWith('Platform dispatcher error: '));
  });

  test('in release, a platform dispatcher error reaches the log only', () {
    install(debugMode: false);
    PlatformDispatcher.instance.onError!(StateError('p'), StackTrace.current);
    expect(log.entries, hasLength(1));
    expect(console, isEmpty);
  });

  test('an error thrown in the body reaches the log', () {
    final error = StateError('in body');
    install(debugMode: true, body: () => throw error);
    final entry = log.entries.single;
    expect(entry.level, LogLevel.error);
    expect(entry.message, 'Zone error');
    expect(entry.error, same(error));
    expect(entry.stackTrace, isNotNull);
    expect(console.single, startsWith('Zone error: '));
  });

  test('an asynchronous error of the zone reaches the log', () async {
    final error = StateError('later');
    final done = Completer<void>();
    install(
      debugMode: false,
      body: () {
        Future<void>(() {
          scheduleMicrotask(done.complete);
          throw error;
        });
      },
    );
    await done.future;
    expect(log.entries.single.message, 'Zone error');
    expect(log.entries.single.error, same(error));
    expect(console, isEmpty);
  });

  test('restore puts the previous handlers back', () {
    void previousFramework(FlutterErrorDetails details) {}
    bool previousPlatform(Object error, StackTrace stack) => false;
    Widget previousBuilder(FlutterErrorDetails details) => const SizedBox();
    final savedFramework = FlutterError.onError;
    final savedPlatform = PlatformDispatcher.instance.onError;
    final savedBuilder = ErrorWidget.builder;
    addTearDown(() {
      FlutterError.onError = savedFramework;
      PlatformDispatcher.instance.onError = savedPlatform;
      ErrorWidget.builder = savedBuilder;
    });
    FlutterError.onError = previousFramework;
    PlatformDispatcher.instance.onError = previousPlatform;
    ErrorWidget.builder = previousBuilder;

    final handlers = runWithErrorHandlers(
      log: log,
      body: () {},
      debugMode: false,
      releaseErrorWidget: (_) => const BrokenPart(message: 'fixture'),
    );
    expect(FlutterError.onError, isNot(previousFramework));
    expect(ErrorWidget.builder, isNot(previousBuilder));

    handlers.restore();
    expect(FlutterError.onError, previousFramework);
    expect(PlatformDispatcher.instance.onError, previousPlatform);
    expect(ErrorWidget.builder, previousBuilder);
  });

  test('in release, the given widget replaces the error widget', () {
    final before = ErrorWidget.builder;
    // Test fixture: the text is given by the caller, here a placeholder.
    install(
      debugMode: false,
      releaseErrorWidget: (_) => const BrokenPart(message: 'fixture'),
    );
    final widget = ErrorWidget.builder(
      FlutterErrorDetails(exception: StateError('build')),
    );
    expect(widget, isA<BrokenPart>());
    expect((widget as BrokenPart).message, 'fixture');
    expect(ErrorWidget.builder, isNot(before));
  });

  test('in debug, Flutter keeps its own error widget', () {
    final before = ErrorWidget.builder;
    install(
      debugMode: true,
      releaseErrorWidget: (_) => const BrokenPart(message: 'fixture'),
    );
    expect(ErrorWidget.builder, same(before));
  });

  group('an error the log did not write is not swallowed', () {
    test('in release, a framework error goes to the console', () {
      log.fails = true;
      install(debugMode: false);
      FlutterError.reportError(FlutterErrorDetails(exception: StateError('f')));
      expect(log.entries, hasLength(1));
      expect(
        console.single,
        startsWith('Framework error, not written to the log: StateError\n'),
      );
    });

    test('in release, a platform error goes to the console and to the '
        'engine', () {
      log.fails = true;
      install(debugMode: false);
      final handled = PlatformDispatcher.instance.onError!(
        StateError('p'),
        StackTrace.current,
      );
      expect(handled, isFalse);
      expect(
        console.single,
        startsWith('Platform dispatcher error, not written to the log: '),
      );
    });

    test('in release, a zone error goes to the console', () {
      log.fails = true;
      install(debugMode: false, body: () => throw StateError('z'));
      expect(
        console.single,
        startsWith('Zone error, not written to the log: StateError\n'),
      );
    });

    test('in debug, the error is printed in full and the fallback added', () {
      log.fails = true;
      install(debugMode: true);
      final handled = PlatformDispatcher.instance.onError!(
        StateError('p'),
        StackTrace.current,
      );
      expect(handled, isFalse);
      expect(console, hasLength(2));
      expect(console.first, startsWith('Platform dispatcher error: Bad state'));
      expect(console.last, contains('not written to the log'));
    });

    test('with a FileLog that cannot write, in release', () {
      final temp = Directory.systemTemp.createTempSync('error_handlers_test');
      addTearDown(() => temp.deleteSync(recursive: true));
      // A path below a regular file can never be created.
      final blocker = File('${temp.path}/blocker')..writeAsStringSync('x');
      final fileLog = FileLog(
        directory: Directory('${blocker.path}/logs'),
        // Test fixture: a fixed instant.
        clock: () => DateTime.utc(2026, 12, 5),
        debugMode: false,
        console: (_) {},
      );
      install(debugMode: false, into: fileLog);

      FlutterError.reportError(FlutterErrorDetails(exception: StateError('f')));
      final handled = PlatformDispatcher.instance.onError!(
        StateError('p'),
        StackTrace.current,
      );

      expect(fileLog.failedWrites, 2);
      expect(handled, isFalse);
      expect(console, hasLength(2));
      expect(console, everyElement(contains('not written to the log')));
    });
  });

  group('a handler never throws', () {
    test('when the log throws', () {
      log.throws = true;
      install(debugMode: false);
      expect(
        () => FlutterError.reportError(
          FlutterErrorDetails(exception: StateError('f')),
        ),
        returnsNormally,
      );
      final handled = PlatformDispatcher.instance.onError!(
        StateError('p'),
        StackTrace.current,
      );
      expect(handled, isFalse);
      expect(console, hasLength(2));
      expect(console, everyElement(contains('not written to the log')));
    });

    test('when the log throws on a zone error', () {
      log.throws = true;
      expect(
        () => install(debugMode: true, body: () => throw StateError('z')),
        returnsNormally,
      );
      expect(console.last, startsWith('Zone error, not written to the log'));
    });

    test('when the text of an error cannot be built, in debug', () {
      late ErrorHandlers handlers;
      expect(() {
        handlers = install(
          debugMode: true,
          body: () => throw _UnprintableError(),
        );
      }, returnsNormally);
      expect(handlers, same(ErrorHandlers.installed));
      expect(log.entries.single.error, isA<_UnprintableError>());
      expect(
        console.single,
        startsWith('Zone error: _UnprintableError (its text could not be '),
      );
    });

    test('when the console throws', () {
      log.fails = true;
      install(
        debugMode: true,
        toConsole: (_) => throw StateError('fixture: console broke'),
      );
      expect(
        PlatformDispatcher.instance.onError!(
          StateError('p'),
          StackTrace.current,
        ),
        isFalse,
      );
    });

    test('when presenting a framework error throws, in debug', () {
      final handlers = runWithErrorHandlers(
        log: log,
        body: () {},
        debugMode: true,
        presentFrameworkError: (_) => throw StateError('fixture: broke'),
        console: console.add,
      );
      addTearDown(handlers.restore);
      expect(
        () => FlutterError.reportError(
          FlutterErrorDetails(exception: StateError('f')),
        ),
        returnsNormally,
      );
      expect(console.single, startsWith('Framework error: StateError\n'));
    });
  });

  group('one install at a time', () {
    test('a second install is refused and changes nothing', () {
      final first = install(debugMode: true);
      final frameworkHandler = FlutterError.onError;
      final platformHandler = PlatformDispatcher.instance.onError;
      var ran = false;

      expect(
        () => install(debugMode: true, body: () => ran = true),
        throwsStateError,
      );

      expect(ran, isFalse);
      expect(ErrorHandlers.installed, same(first));
      expect(FlutterError.onError, same(frameworkHandler));
      expect(PlatformDispatcher.instance.onError, same(platformHandler));
    });

    test('after restore, handlers can be installed again', () {
      final before = FlutterError.onError;
      final first = install(debugMode: true);
      first.restore();
      expect(ErrorHandlers.installed, isNull);
      expect(FlutterError.onError, same(before));

      final second = install(debugMode: true);
      expect(ErrorHandlers.installed, same(second));
      // Restoring the first again does nothing.
      first.restore();
      expect(ErrorHandlers.installed, same(second));
      expect(FlutterError.onError, isNot(same(before)));
    });
  });

  group('with a DeferredLog attached inside an asynchronous body', () {
    test('an error raised before attach reaches the file after it', () async {
      final temp = Directory.systemTemp.createTempSync('error_handlers_test');
      addTearDown(() => temp.deleteSync(recursive: true));
      // Test fixture: a fixed instant.
      DateTime clock() => DateTime.utc(2026, 12, 5);
      final deferred = DeferredLog(clock: clock);
      final fileLog = FileLog(directory: temp, clock: clock);
      final attached = Completer<void>();
      bool? earlyHandled;
      install(
        debugMode: false,
        into: deferred,
        body: () async {
          earlyHandled = PlatformDispatcher.instance.onError!(
            StateError('early'),
            StackTrace.current,
          );
          await Future<void>.delayed(Duration.zero);
          deferred.attach(fileLog);
          attached.complete();
        },
      );
      await attached.future;
      // Not written yet when it happened: the engine printed it too.
      expect(earlyHandled, isFalse);

      final handled = PlatformDispatcher.instance.onError!(
        StateError('late'),
        StackTrace.current,
      );
      expect(handled, isTrue);
      final lines = fileLog
          .readAll()
          .split('\n')
          .where((line) => line.contains('ERROR'))
          .toList();
      expect(lines, hasLength(2));
      expect(console, hasLength(1));
    });
  });
}
