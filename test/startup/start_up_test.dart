import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/errors/broken_part.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/core/log/file_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/startup/log_directory.dart';
import 'package:universal_ccr_checklist/startup/start_up.dart';
import 'package:universal_ccr_checklist/ui/disclaimer/disclaimer_screen.dart';

/// Test fixture: a log directory given by the test, when the test says so.
class _GivenDirectory implements LogDirectory {
  _GivenDirectory(Directory directory) {
    _found.complete(directory);
  }

  _GivenDirectory.later();

  final Completer<Directory> _found = Completer<Directory>();

  void give(Directory directory) => _found.complete(directory);

  @override
  Future<Directory> find() => _found.future;
}

/// Test fixture: a platform that cannot give the directory.
class _NoDirectory implements LogDirectory {
  @override
  Future<Directory> find() async => throw StateError('fixture: no directory');
}

/// Test fixture: a fixed instant.
DateTime _clock() => DateTime.utc(2026, 12, 5, 10);

Directory _temporaryDirectory() {
  final directory = Directory.systemTemp.createTempSync('start_up_test');
  addTearDown(() => directory.deleteSync(recursive: true));
  return directory;
}

/// Starts the application, and puts the handlers back when the test ends.
StartedApplication _start(
  LogDirectory directory,
  List<String> console, {
  bool debugMode = false,
}) {
  final started = startApplication(
    logDirectory: directory,
    settings: InMemorySettingsStore(),
    clock: _clock,
    debugMode: debugMode,
    console: console.add,
  );
  addTearDown(started.handlers.restore);
  return started;
}

FlutterErrorDetails _fixtureError() =>
    FlutterErrorDetails(exception: StateError('fixture: an error'));

void main() {
  testWidgets('the log is written in the directory given, the handlers are '
      'installed, and the application runs on the disclaimer', (tester) async {
    final directory = _temporaryDirectory();
    final console = <String>[];
    final started = _start(_GivenDirectory(directory), console);
    await tester.pumpAndSettle();

    expect(ErrorHandlers.installed, same(started.handlers));
    expect(find.byType(DisclaimerScreen), findsOneWidget);
    final fileLog = started.log.target! as FileLog;
    expect(fileLog.directory.path, directory.path);
    FlutterError.reportError(_fixtureError());
    expect(fileLog.readAll(), contains('INFO Application started'));
    expect(fileLog.readAll(), contains('ERROR Framework error'));
    expect(console, isEmpty);
  });

  testWidgets('an error raised before the directory is known is printed, '
      'then written to the log once the directory is known', (tester) async {
    final directory = _temporaryDirectory();
    final later = _GivenDirectory.later();
    final console = <String>[];
    final started = _start(later, console);
    await tester.pump();
    expect(find.byType(UniversalCcrChecklistApp), findsNothing);

    FlutterError.reportError(_fixtureError());
    expect(console.single, startsWith('Framework error, not written'));

    later.give(directory);
    await tester.pumpAndSettle();
    final fileLog = started.log.target! as FileLog;
    expect(fileLog.readAll(), contains('ERROR Framework error'));
    expect(find.byType(DisclaimerScreen), findsOneWidget);
  });

  testWidgets('with a log directory that cannot be written, the application '
      'still starts, and every error is printed', (tester) async {
    final temporary = _temporaryDirectory();
    // A directory whose parent is a regular file cannot be created.
    final file = File('${temporary.path}/a-file')..writeAsStringSync('');
    final unwritable = Directory('${file.path}/logs');
    final console = <String>[];
    final started = _start(_GivenDirectory(unwritable), console);
    await tester.pumpAndSettle();

    expect(find.byType(DisclaimerScreen), findsOneWidget);
    final fileLog = started.log.target! as FileLog;
    expect(fileLog.failedWrites, greaterThan(0));

    FlutterError.reportError(_fixtureError());
    expect(console.last, startsWith('Framework error, not written'));
  });

  testWidgets('with no log directory, the application still starts, and it '
      'says so on the console', (tester) async {
    final console = <String>[];
    final started = _start(_NoDirectory(), console);
    await tester.pumpAndSettle();

    expect(find.byType(DisclaimerScreen), findsOneWidget);
    expect(started.log.target, isNull);
    expect(
      console.first,
      startsWith(
        'The directory of the log is not known; the log stays in '
        'memory: StateError',
      ),
    );
    FlutterError.reportError(_fixtureError());
    expect(console.last, startsWith('Framework error, not written'));
  });

  testWidgets('the application can be started again once the handlers are '
      'put back', (tester) async {
    final directory = _temporaryDirectory();
    final first = _start(_GivenDirectory(directory), []);
    await tester.pumpAndSettle();
    expect(() => _start(_GivenDirectory(directory), []), throwsStateError);
    first.handlers.restore();
    expect(ErrorHandlers.installed, isNull);

    final second = _start(_GivenDirectory(directory), []);
    await tester.pumpAndSettle();
    expect(ErrorHandlers.installed, same(second.handlers));
    expect(find.byType(DisclaimerScreen), findsOneWidget);
  });

  group('a part of the screen that fails to build', () {
    testWidgets('in release, shows the translated message', (tester) async {
      final started = _start(_GivenDirectory(_temporaryDirectory()), []);
      await tester.pumpAndSettle();
      expect(ErrorWidget.builder(_fixtureError()), isA<TranslatedBrokenPart>());
      started.handlers.restore();
    });

    testWidgets('in debug, keeps the error widget of Flutter', (tester) async {
      final before = ErrorWidget.builder;
      _start(_GivenDirectory(_temporaryDirectory()), [], debugMode: true);
      await tester.pumpAndSettle();
      expect(ErrorWidget.builder, same(before));
    });

    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('the message is in the language of the application: '
          '${locale.languageCode}', (tester) async {
        await tester.pumpWidget(
          Localizations(
            locale: locale,
            delegates: applicationLocalizationsDelegates,
            child: const TranslatedBrokenPart(),
          ),
        );
        await tester.pumpAndSettle();
        final message = lookupAppLocalizations(locale).brokenPartMessage;
        expect(
          tester.widget<BrokenPart>(find.byType(BrokenPart)).message,
          message,
        );
        expect(find.text(message), findsOneWidget);
      });
    }

    testWidgets('above the application, the message is in English', (
      tester,
    ) async {
      await tester.pumpWidget(const TranslatedBrokenPart());
      expect(
        find.text(lookupAppLocalizations(const Locale('en')).brokenPartMessage),
        findsOneWidget,
      );
    });
  });

  group('the directory of the log on the phone', () {
    const channel = MethodChannel('plugins.flutter.io/path_provider');

    testWidgets('is the folder "logs" of the application support directory', (
      tester,
    ) async {
      final support = _temporaryDirectory();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        expect(call.method, 'getApplicationSupportDirectory');
        return support.path;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      final found = await const ApplicationSupportLogDirectory().find();
      expect(
        found.path,
        '${support.path}${Platform.pathSeparator}'
        '${ApplicationSupportLogDirectory.folderName}',
      );
    });
  });
}
