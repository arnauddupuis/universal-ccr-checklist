import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/errors/broken_part.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/core/log/app_log.dart';

/// Test fixture: one entry received by [_RecordingLog].
class _Entry {
  _Entry(this.level, this.message, this.fields, this.error, this.stackTrace);
  final LogLevel level;
  final String message;
  final List<LogField> fields;
  final Object? error;
  final StackTrace? stackTrace;
}

/// Test fixture: a log that keeps its entries in memory.
class _RecordingLog implements AppLog {
  final List<_Entry> entries = [];

  @override
  void log(
    LogLevel level,
    String message, {
    List<LogField> fields = const [],
    Object? error,
    StackTrace? stackTrace,
  }) => entries.add(_Entry(level, message, fields, error, stackTrace));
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
  }) {
    final handlers = runWithErrorHandlers(
      log: log,
      body: body ?? () {},
      debugMode: debugMode,
      releaseErrorWidget: releaseErrorWidget,
      presentFrameworkError: presented.add,
      console: console.add,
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
}
