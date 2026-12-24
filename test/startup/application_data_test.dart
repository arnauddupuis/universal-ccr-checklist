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

// The data of the application at start: the shipped files decoded, the
// database opened in the folders given and seeded; and what happens when it
// cannot be: the file stays as it is, and the log gets the stage and the
// type of the error, never its text (docs/step-7/seeding.md, "When the data
// cannot be opened"). Every folder is a temporary folder of this machine:
// no test opens the database of the application installed on it. Every
// file is an invented TEST FIXTURE.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/core/log/app_log.dart';
import 'package:universal_ccr_checklist/core/log/file_log.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart'
    show DatabaseLevelEditor;
import 'package:universal_ccr_checklist/data/seeding/seeding.dart'
    show shippedRowsOf;
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/startup/database_location.dart';

import '../data/seeding/support.dart';
import '../support/app_fixtures.dart';

/// Test fixture: temporary folders of the database.
class TemporaryDatabaseLocation implements DatabaseLocation {
  /// The folders `data` and `cache` of [root].
  TemporaryDatabaseLocation(this.root);

  /// Where they are.
  final Directory root;

  /// The folder of the database file.
  Directory get data => Directory('${root.path}/data');

  /// The database file.
  File get file => File('${data.path}/$databaseFileName');

  @override
  Future<DatabaseFolders> find() async =>
      DatabaseFolders(data: data, temporary: Directory('${root.path}/cache'));
}

/// Test fixture: a platform that cannot give the folders.
class _NoFolders implements DatabaseLocation {
  @override
  Future<DatabaseFolders> find() async =>
      throw StateError('fixture: invented text of an error');
}

Directory _temporaryFolder() {
  final dir = Directory.systemTemp.createTempSync('application_data_test');
  addTearDown(() => dir.deleteSync(recursive: true));
  return dir;
}

/// The names and contents of every file under [dir].
Map<String, List<int>> _filesUnder(Directory dir) => {
  if (dir.existsSync())
    for (final f in dir.listSync(recursive: true).whereType<File>())
      f.path: f.readAsBytesSync(),
};

/// The data of the application in [location], seeded from [files].
DatabaseApplicationData _data(
  DatabaseLocation location,
  List<ShippedFile> files,
  AppLog log,
) {
  final data = DatabaseApplicationData(
    location: location,
    shippedFiles: GivenShippedFiles(files),
    log: log,
  );
  addTearDown(data.close);
  return data;
}

void main() {
  group('the folders of the database on the phone', () {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestWidgetsFlutterBinding.ensureInitialized();

    test('the file in the application support directory, the temporary '
        'files of SQLite in the cache directory', () async {
      final calls = <String>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call.method);
            return '/invented/${call.method}';
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      final folders = await const ApplicationSupportDatabaseLocation().find();
      expect(folders.data.path, '/invented/getApplicationSupportDirectory');
      expect(folders.temporary.path, '/invented/getApplicationCacheDirectory');
      expect(calls, [
        'getApplicationSupportDirectory',
        'getApplicationCacheDirectory',
      ]);
    });
  });

  test('the diver\'s data for the screens of milestone M4: the units and '
      'cells, the settings of the diver\'s data and the editor of the levels, '
      'each over the opened database and what the application ships, never '
      'the database itself (decision D43 (p)); none when the folders cannot '
      'be found', () async {
    final location = TemporaryDatabaseLocation(_temporaryFolder());
    final data = _data(location, inventedFiles(), RecordingLog());
    final DiverData diver = data;
    final opened = await data.open();
    final units = await diver.units();
    final settings = await diver.diverSettings();
    expect(identical(units, opened.units), isTrue);
    expect(identical(settings, opened.diverSettings), isTrue);
    expect(identical(await diver.levelEditor(), opened.levelEditor), isTrue);
    // The editor gives neither the database nor the shipped content
    // (decision D45 (d)): it is seen at work on both. It lists the levels of
    // the content of this start, and its edit is in the opened database.
    final editor = await diver.levelEditor();
    expect(editor, isA<DatabaseLevelEditor>());
    final listed = await editor.levels();
    expect(
      {for (final l in listed) l.stored.levelKey},
      {for (final l in shippedRowsOf(opened.content).levels) l.levelKey},
    );
    final editable = listed.firstWhere((l) => l.editable);
    // TEST FIXTURE: the shipped number of an invented level, plus one.
    final number =
        (editable.shipped!.limit as BoundLevel).value + ExactDecimal.parse('1');
    await editor.editNumber(editable.stored.id!, number);
    final stored = (await opened.database.levels()).singleWhere(
      (l) => l.id == editable.stored.id,
    );
    expect(stored.edited, isTrue);
    expect((stored.limit as BoundLevel).value, number);
    // The units and the settings keep the database and the content private
    // too (decision D48 (a)): they are seen at work on the opened ones. The
    // cell types offered are the rows of the opened database, in the order
    // of the content of this start.
    expect(units, isA<DatabaseUnitsRepository>());
    expect(settings, isA<DatabaseDiverSettingsRepository>());
    final typeRows = {
      for (final t in await opened.database.cellTypes()) t.typeKey: t.id,
    };
    expect(
      [for (final t in await units.cellTypesOffered()) (t.typeKey, t.id)],
      [
        for (final t in opened.content.cellTypes.cellTypes)
          if (typeRows[t.id] case final id?) (t.id, id),
      ],
    );
    expect(await units.cellTypesOffered(), isNotEmpty);
    // A new file: no unit, no setting.
    final read = await settings.read();
    expect(read.name, isNull);
    expect(read.measurementSystem, isNull);
    expect(read.choosableUnits, isEmpty);
    expect((await units.unitsToday(CalendarDate(2026, 1, 2))).units, isEmpty);
    // The settings write in the opened database. TEST FIXTURE: a name.
    await settings.setName('Test fixture name');
    expect(
      (await opened.database.diverSettings()).diverName,
      'Test fixture name',
    );

    final failing = _data(_NoFolders(), inventedFiles(), RecordingLog());
    await expectLater(
      failing.units(),
      throwsA(isA<ApplicationDataException>()),
    );
    await expectLater(
      failing.diverSettings(),
      throwsA(isA<ApplicationDataException>()),
    );
    await expectLater(
      failing.levelEditor(),
      throwsA(isA<ApplicationDataException>()),
    );
  });

  test('DATA-05 "The data needs to be saved locally on the device as a '
      'sqlite or json database.": the database is opened in the folder '
      'given, created when it does not exist, and seeded; the catalogue '
      'lists what is shipped', () async {
    final location = TemporaryDatabaseLocation(_temporaryFolder());
    final log = RecordingLog();
    final data = _data(location, inventedFiles(), log);
    final opened = await data.open();
    expect(identical(await data.open(), opened), isTrue);
    expect(location.file.existsSync(), isTrue);
    expect(Directory('${location.root.path}/cache').existsSync(), isTrue);
    expect(opened.seeding.inserted, greaterThan(0));
    final models = await (await data.catalogue()).shippedModels();
    expect(models.map((m) => m.modelKey), ['mini', 'trial']);
    expect(log.errors, isEmpty);
    expect(
      log.entries.map((e) => e.message),
      contains('The database is open and the shipped content is written'),
    );
    await data.close();
    // A file any SQLite tool reads.
    final tool = raw.sqlite3.open(location.file.path);
    addTearDown(tool.close);
    expect(
      tool
          .select('SELECT model_key FROM models ORDER BY model_key')
          .map((r) => r['model_key']),
      ['mini', 'trial'],
    );
  });

  test('the shipped cell types reach the rules outside a run through '
      'CellRulesData: the file as it applies now, once the database is open '
      'and seeded', () async {
    final location = TemporaryDatabaseLocation(_temporaryFolder());
    final data = _data(location, inventedFiles(), RecordingLog());
    final CellRulesData rules = data;
    final current = await rules.currentCellTypes();
    final opened = await data.open();
    expect(identical(current, opened.currentCellTypes), isTrue);
    // No level is edited: the shipped file itself.
    expect(await current.asTheyApplyNow(), opened.content.cellTypes);
  });

  test('a second start with the same files writes nothing', () async {
    final location = TemporaryDatabaseLocation(_temporaryFolder());
    final first = _data(location, inventedFiles(), RecordingLog());
    await first.open();
    await first.close();
    final before = _filesUnder(location.data);
    final second = _data(location, inventedFiles(), RecordingLog());
    expect((await second.open()).seeding.isEmpty, isTrue);
    await second.close();
    expect(_filesUnder(location.data), before);
  });

  group('when the data cannot be opened, the file is left as it was', () {
    // Each case shows the failure screen, whose text says "Nothing was
    // deleted": every file under the folders is still there, byte for byte.
    Future<void> expectFailure(
      TemporaryDatabaseLocation location,
      List<ShippedFile> files,
      DataStage stage,
      String causeType, {
      DatabaseFileProblem? problem,
    }) async {
      final before = _filesUnder(location.root);
      final log = RecordingLog();
      final data = _data(location, files, log);
      await expectLater(
        data.catalogue(),
        throwsA(
          isA<ApplicationDataException>()
              .having((e) => e.stage, 'stage', stage)
              .having((e) => e.causeType, 'cause', causeType)
              .having((e) => e.problem, 'problem', problem),
        ),
      );
      // The same failure at the next ask: it opens once.
      await expectLater(data.open(), throwsA(isA<ApplicationDataException>()));
      await data.close();
      expect(_filesUnder(location.root), before);
      expect(log.errors, hasLength(1));
      final entry = log.errors.single;
      expect(entry.message, 'The data of the application could not be opened');
      // The kind of the refusal, as the word of an enum (decision D7).
      expect(entry.fields.map((f) => '${f.name}=${f.text}'), [
        'stage=${stage.name}',
        if (problem != null) 'problem=${problem.name}',
      ]);
    }

    test('a file that is not a database', () async {
      final location = TemporaryDatabaseLocation(_temporaryFolder());
      location.data.createSync(recursive: true);
      location.file.writeAsBytesSync([
        for (var i = 0; i < 4096; i++) (i * 13) % 256,
      ]);
      await expectFailure(
        location,
        inventedFiles(),
        DataStage.database,
        'DatabaseFileRefusedException',
        problem: DatabaseFileProblem.notADatabase,
      );
    });

    test(
      'a file of a schema version that the application does not know',
      () async {
        final location = TemporaryDatabaseLocation(_temporaryFolder());
        final first = _data(location, inventedFiles(), RecordingLog());
        await first.open();
        await first.close();
        raw.sqlite3.open(location.file.path)
          ..execute('PRAGMA user_version = 99')
          ..close();
        await expectFailure(
          location,
          inventedFiles(),
          DataStage.database,
          'DatabaseFileRefusedException',
          problem: DatabaseFileProblem.unknownSchemaVersion,
        );
      },
    );

    test('a shipped file that the decoder refuses: the database is not '
        'even opened', () async {
      final location = TemporaryDatabaseLocation(_temporaryFolder());
      final first = _data(location, inventedFiles(), RecordingLog());
      await first.open();
      await first.close();
      await expectFailure(
        location,
        inventedFiles(
          models: {
            'trial.json': mutate(fullModelJson(), r'$.lists[0].version', '2'),
          },
        ),
        DataStage.shippedFiles,
        'ShippedFilesException',
      );
    });

    test('a shipped file that the decoder refuses at the first start: no '
        'database file is created', () async {
      final location = TemporaryDatabaseLocation(_temporaryFolder());
      await expectFailure(
        location,
        inventedFiles(
          models: {
            'trial.json': mutate(fullModelJson(), r'$.lists[0].version', '2'),
          },
        ),
        DataStage.shippedFiles,
        'ShippedFilesException',
      );
      expect(location.data.existsSync(), isFalse);
      expect(location.file.existsSync(), isFalse);
    });

    test('a seeding that the database refuses', () async {
      final location = TemporaryDatabaseLocation(_temporaryFolder());
      location.data.createSync(recursive: true);
      final db = await openLocalDatabase(location.file);
      await db.addModel(
        NewModel(
          modelKey: 'trial',
          name: 'Invented model of the user',
          origin: Origin.created,
          cellCounts: {3},
        ),
      );
      await db.close();
      await expectFailure(
        location,
        inventedFiles(),
        DataStage.seeding,
        'StateError',
      );
    });

    test(
      'a SQLite file of another application at schema version 1, in '
      'rollback journal mode: refused, and the log says why with a word, '
      'never a text (review of part b, database S4 and start-up 2)',
      () async {
        final location = TemporaryDatabaseLocation(_temporaryFolder());
        location.data.createSync(recursive: true);
        raw.sqlite3.open(location.file.path)
          ..execute('PRAGMA journal_mode = DELETE')
          ..execute('CREATE TABLE t (x)')
          ..execute("INSERT INTO t VALUES ('invented text of another file')")
          ..execute('PRAGMA user_version = 1')
          ..close();
        await expectFailure(
          location,
          inventedFiles(),
          DataStage.database,
          'DatabaseFileRefusedException',
          problem: DatabaseFileProblem.notThisApplication,
        );
      },
    );

    test('the schema of this application with one table dropped by another '
        'tool: refused before anything is written', () async {
      final location = TemporaryDatabaseLocation(_temporaryFolder());
      final first = _data(location, inventedFiles(), RecordingLog());
      await first.open();
      await first.close();
      raw.sqlite3.open(location.file.path)
        ..execute('PRAGMA journal_mode = DELETE')
        ..execute('DROP TABLE answer_values')
        ..close();
      await expectFailure(
        location,
        inventedFiles(),
        DataStage.database,
        'DatabaseFileRefusedException',
        problem: DatabaseFileProblem.schemaNotKept,
      );
    });

    test(
      'a database that another connection holds locked is a failure of '
      'the database, not a refused file (review of part b, start-up 3)',
      () async {
        final location = TemporaryDatabaseLocation(_temporaryFolder());
        final first = _data(location, inventedFiles(), RecordingLog());
        await first.open();
        await first.close();
        final holder = raw.sqlite3.open(location.file.path)
          ..execute('PRAGMA journal_mode = DELETE')
          ..execute('BEGIN EXCLUSIVE')
          ..execute("UPDATE models SET name = 'Invented held'");
        addTearDown(holder.close);
        await expectFailure(
          location,
          inventedFiles(),
          DataStage.database,
          'DatabaseFailureException',
        );
        holder.execute('ROLLBACK');
      },
    );

    test('folders that the platform cannot give', () async {
      final log = RecordingLog();
      final data = _data(_NoFolders(), inventedFiles(), log);
      await expectLater(
        data.catalogue(),
        throwsA(
          isA<ApplicationDataException>().having(
            (e) => e.stage,
            'stage',
            DataStage.location,
          ),
        ),
      );
      expect(log.errors.single.error, isA<StateError>());
    });

    test(
      'the log gets the stage and the type of the error, never its text',
      () async {
        final logs = _temporaryFolder();
        final log = FileLog(
          directory: logs,
          clock: () => DateTime.utc(2026, 1, 2),
          debugMode: false,
          console: (_) {},
        );
        final data = _data(_NoFolders(), inventedFiles(), log);
        await expectLater(
          data.open(),
          throwsA(isA<ApplicationDataException>()),
        );
        final text = log.readAll();
        expect(text, contains('ERROR The data of the application could not'));
        expect(text, contains('stage=location'));
        expect(text, contains('StateError'));
        expect(text, isNot(contains('invented text of an error')));
        expect(
          '${const ApplicationDataException(DataStage.seeding, 'StateError')}',
          'ApplicationDataException(seeding, StateError)',
        );
      },
    );
  });
}
