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
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';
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
    Future<void> expectFailure(
      TemporaryDatabaseLocation location,
      List<ShippedFile> files,
      DataStage stage,
      String causeType,
    ) async {
      final before = _filesUnder(location.root);
      final log = RecordingLog();
      final data = _data(location, files, log);
      await expectLater(
        data.catalogue(),
        throwsA(
          isA<ApplicationDataException>()
              .having((e) => e.stage, 'stage', stage)
              .having((e) => e.causeType, 'cause', causeType),
        ),
      );
      // The same failure at the next ask: it opens once.
      await expectLater(data.open(), throwsA(isA<ApplicationDataException>()));
      await data.close();
      expect(_filesUnder(location.root), before);
      expect(log.errors, hasLength(1));
      expect(
        log.errors.single.message,
        'The data of the application could not be opened',
      );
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
