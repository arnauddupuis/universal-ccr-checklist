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

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/core/errors/broken_part.dart';
import 'package:universal_ccr_checklist/core/errors/error_handlers.dart';
import 'package:universal_ccr_checklist/core/log/file_log.dart';
import 'package:universal_ccr_checklist/data/settings/settings_repository.dart';
import 'package:universal_ccr_checklist/data/settings/settings_store.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/startup/database_location.dart';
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

/// Test fixture: folders of the database that the platform never gives, so
/// that these tests of the log and the handlers open no database (the
/// database at start is test/startup/application_data_test.dart).
class _NoDatabaseYet implements DatabaseLocation {
  @override
  Future<DatabaseFolders> find() => Completer<DatabaseFolders>().future;
}

/// Test fixture: a fixed instant.
DateTime _clock() => DateTime.utc(2026, 12, 5, 10);

Directory _temporaryDirectory() {
  final directory = Directory.systemTemp.createTempSync('start_up_test');
  addTearDown(() => directory.deleteSync(recursive: true));
  return directory;
}

/// Test fixture: a store whose reads never answer.
class _SilentStore extends InMemorySettingsStore {
  @override
  Future<int?> readInt(SettingKey key) => Completer<int?>().future;
}

/// Starts the application. A test runs its checks inside [_whileStarted],
/// which puts the handlers back before a failed expectation leaves it.
StartedApplication _start(
  LogDirectory directory,
  List<String> console, {
  bool debugMode = false,
  SettingsStore? settings,
  Duration? settingsReadTimeLimit,
}) {
  final started = settingsReadTimeLimit == null
      ? startApplication(
          logDirectory: directory,
          settings: settings ?? InMemorySettingsStore(),
          databaseLocation: _NoDatabaseYet(),
          clock: _clock,
          debugMode: debugMode,
          console: console.add,
        )
      : startApplication(
          logDirectory: directory,
          settings: settings ?? InMemorySettingsStore(),
          databaseLocation: _NoDatabaseYet(),
          clock: _clock,
          debugMode: debugMode,
          console: console.add,
          settingsReadTimeLimit: settingsReadTimeLimit,
        );
  // A net only: each test restores them itself, before its checks can fail.
  addTearDown(started.handlers.restore);
  return started;
}

/// Runs [body] while the handlers of [started] are installed, and puts them
/// back before anything [body] throws (a failed expectation) leaves it, so
/// that the failure reaches the test framework with its own message instead
/// of the application's handlers.
Future<void> _whileStarted(
  StartedApplication started,
  Future<void> Function() body,
) async {
  try {
    await body();
  } finally {
    started.handlers.restore();
  }
}

FlutterErrorDetails _fixtureError() =>
    FlutterErrorDetails(exception: StateError('fixture: an error'));

void main() {
  testWidgets('the log is written in the directory given, the handlers are '
      'installed, and the application runs on the disclaimer', (tester) async {
    final directory = _temporaryDirectory();
    final console = <String>[];
    final started = _start(_GivenDirectory(directory), console);
    await _whileStarted(started, () async {
      await started.ready;
      await tester.pumpAndSettle();
      await started.logAttached;

      expect(ErrorHandlers.installed, same(started.handlers));
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      final fileLog = started.log.target! as FileLog;
      expect(fileLog.directory.path, directory.path);
      FlutterError.reportError(_fixtureError());
      expect(fileLog.readAll(), contains('INFO Application started'));
      expect(fileLog.readAll(), contains('ERROR Framework error'));
      expect(console, isEmpty);
    });
  });

  testWidgets('the application runs before the directory of the log is '
      'known; an error raised meanwhile is printed, then written to the log '
      'once the directory is known', (tester) async {
    final directory = _temporaryDirectory();
    final later = _GivenDirectory.later();
    final console = <String>[];
    final started = _start(later, console);
    await _whileStarted(started, () async {
      await started.ready;
      await tester.pumpAndSettle();
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      expect(started.log.target, isNull);

      FlutterError.reportError(_fixtureError());
      expect(console.single, startsWith('Framework error, not written'));

      later.give(directory);
      await started.logAttached;
      final fileLog = started.log.target! as FileLog;
      expect(fileLog.readAll(), contains('INFO Application started'));
      expect(fileLog.readAll(), contains('ERROR Framework error'));
      expect(find.byType(DisclaimerScreen), findsOneWidget);
    });
  });

  testWidgets('a platform that never gives the directory of the log does '
      'not keep the application from running', (tester) async {
    final console = <String>[];
    final started = _start(_GivenDirectory.later(), console);
    await _whileStarted(started, () async {
      await tester.pumpAndSettle();
      // Test fixture: a long wait.
      await tester.pump(const Duration(minutes: 10));
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      expect(started.log.target, isNull);
      FlutterError.reportError(_fixtureError());
      expect(console.single, startsWith('Framework error, not written'));
    });
  });

  testWidgets('a read of the settings that does not answer within the time '
      'limit given shows the disclaimer, with a warning in the log', (
    tester,
  ) async {
    final directory = _temporaryDirectory();
    // Test fixture: a time limit.
    const limit = Duration(seconds: 2);
    final started = _start(
      _GivenDirectory(directory),
      [],
      settings: _SilentStore(),
      settingsReadTimeLimit: limit,
    );
    await _whileStarted(started, () async {
      await started.logAttached;
      await tester.pump(limit - const Duration(milliseconds: 1));
      expect(find.byType(DisclaimerScreen), findsNothing);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(DisclaimerScreen), findsOneWidget);
      final fileLog = started.log.target! as FileLog;
      expect(fileLog.readAll(), contains('WARNING The disclaimer setting was'));
    });
  });

  testWidgets('without a time limit given, the read of the settings is '
      'bounded by the engineering default', (tester) async {
    final started = _start(
      _GivenDirectory(_temporaryDirectory()),
      [],
      settings: _SilentStore(),
    );
    await _whileStarted(started, () async {
      await tester.pump(defaultSettingsReadTimeLimit);
      await tester.pumpAndSettle();
      expect(find.byType(DisclaimerScreen), findsOneWidget);
    });
  });

  testWidgets('with a log directory that cannot be written, the application '
      'still starts, and every error is printed', (tester) async {
    final temporary = _temporaryDirectory();
    // A directory whose parent is a regular file cannot be created.
    final file = File('${temporary.path}/a-file')..writeAsStringSync('');
    final unwritable = Directory('${file.path}/logs');
    final console = <String>[];
    final started = _start(_GivenDirectory(unwritable), console);
    await _whileStarted(started, () async {
      await started.logAttached;
      await tester.pumpAndSettle();

      expect(find.byType(DisclaimerScreen), findsOneWidget);
      final fileLog = started.log.target! as FileLog;
      expect(fileLog.failedWrites, greaterThan(0));

      FlutterError.reportError(_fixtureError());
      expect(console.last, startsWith('Framework error, not written'));
    });
  });

  testWidgets('with no log directory, the application still starts, and it '
      'says so on the console', (tester) async {
    final console = <String>[];
    final started = _start(_NoDirectory(), console);
    await _whileStarted(started, () async {
      await started.logAttached;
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
  });

  testWidgets('the application can be started again once the handlers are '
      'put back', (tester) async {
    final directory = _temporaryDirectory();
    final first = _start(_GivenDirectory(directory), []);
    Object? second;
    // The handlers are put back also when the pump itself throws: a failure
    // must never reach the handlers of the application under test.
    try {
      await tester.pumpAndSettle();
      try {
        _start(_GivenDirectory(directory), []);
      } catch (error) {
        second = error;
      }
    } finally {
      first.handlers.restore();
    }
    // Put back whatever is still installed before any check can fail.
    final stillInstalled = ErrorHandlers.installed;
    stillInstalled?.restore();
    expect(second, isStateError);
    expect(stillInstalled, isNull);

    final again = _start(_GivenDirectory(directory), []);
    await _whileStarted(again, () async {
      await tester.pumpAndSettle();
      expect(ErrorHandlers.installed, same(again.handlers));
      expect(find.byType(DisclaimerScreen), findsOneWidget);
    });
  });

  group('a part of the screen that fails to build', () {
    testWidgets('in release, shows the translated message', (tester) async {
      final started = _start(_GivenDirectory(_temporaryDirectory()), []);
      late final ErrorWidgetBuilder builder;
      try {
        await tester.pumpAndSettle();
        builder = ErrorWidget.builder;
      } finally {
        started.handlers.restore();
      }
      expect(builder(_fixtureError()), isA<TranslatedBrokenPart>());
    });

    testWidgets('in debug, keeps the error widget of Flutter', (tester) async {
      final before = ErrorWidget.builder;
      final started = _start(
        _GivenDirectory(_temporaryDirectory()),
        [],
        debugMode: true,
      );
      late final ErrorWidgetBuilder during;
      try {
        await tester.pumpAndSettle();
        during = ErrorWidget.builder;
      } finally {
        started.handlers.restore();
      }
      expect(during, same(before));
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
