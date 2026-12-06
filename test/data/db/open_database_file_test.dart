// A database file that the application must not open is refused before
// anything is written to it, and left exactly as it was: never deleted,
// renamed or created again (docs/step-7/database.md, "The file and its
// connection"). Every file here is an invented TEST FIXTURE.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';

import 'support.dart';

/// The names and contents of every file of [dir].
Map<String, List<int>> filesOf(Directory dir) => {
  for (final f in dir.listSync().whereType<File>())
    f.uri.pathSegments.last: f.readAsBytesSync(),
};

/// Opens [file] and expects it refused for [problem], with the folder of
/// the file exactly as it was, byte for byte, and no file beside it.
Future<void> expectRefusedAsIs(File file, DatabaseFileProblem problem) async {
  final before = filesOf(file.parent);
  await expectLater(
    openLocalDatabase(file),
    throwsA(
      isA<DatabaseFileRefusedException>().having(
        (e) => e.problem,
        'problem',
        problem,
      ),
    ),
  );
  expect(filesOf(file.parent), before);
}

/// A database of the layer in [dir], closed, whose schema version is then
/// set to [version] by another tool, in the journal mode [journal].
Future<File> databaseOfVersion(
  Directory dir,
  int version, {
  String journal = 'WAL',
}) async {
  final file = databaseFile(dir);
  final db = await openIn(dir);
  await seed(db);
  await db.close();
  raw.sqlite3.open(file.path)
    ..execute('PRAGMA journal_mode = $journal')
    ..execute('PRAGMA user_version = $version')
    ..close();
  return file;
}

void main() {
  test('the version that the check of the file knows is the version of the '
      'schema', () async {
    final db = AppDriftDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(currentSchemaVersion, db.schemaVersion);
  });

  test('a file that is not a SQLite database', () async {
    final file = databaseFile(testFolder())
      ..writeAsBytesSync([for (var i = 0; i < 5000; i++) (i * 7) % 251]);
    await expectRefusedAsIs(file, DatabaseFileProblem.notADatabase);
  });

  test('a SQLite database that this application did not write', () async {
    final file = databaseFile(testFolder());
    raw.sqlite3.open(file.path)
      ..execute('CREATE TABLE invented_table (id INTEGER PRIMARY KEY)')
      ..execute('INSERT INTO invented_table VALUES (7)')
      ..close();
    await expectRefusedAsIs(file, DatabaseFileProblem.notThisApplication);
  });

  for (final journal in ['WAL', 'DELETE']) {
    test('a database of a schema version that this application does not '
        'know, in journal mode $journal: the journal mode is not set on '
        'it either', () async {
      final file = await databaseOfVersion(testFolder(), 99, journal: journal);
      await expectRefusedAsIs(file, DatabaseFileProblem.unknownSchemaVersion);
    });
  }

  test('the error names the problem and the version, and nothing of the '
      'content of the file', () async {
    final file = await databaseOfVersion(testFolder(), 99);
    final error = await openLocalDatabase(file)
        .then<Object?>((db) => db, onError: (Object e) => e);
    expect('$error', contains('unknownSchemaVersion'));
    expect('$error', contains('99'));
    expect('$error', isNot(contains('Invented')));
  });

  test('a new file and an empty file are created as usual, and a file of '
      'the version of this application opens', () async {
    final dir = testFolder();
    final empty = databaseFile(dir)..writeAsBytesSync(const []);
    final db = await openLocalDatabase(empty);
    await seed(db);
    await db.close();
    final again = await openLocalDatabase(empty);
    expect(await again.models(), hasLength(1));
    await again.close();
  });

  test('the engine of the connection: its version and its compile '
      'options, read from SQLite', () async {
    final db = await openIn(testFolder());
    final engine = await db.databaseEngine();
    final parts = engine.version.split('.').map(int.parse).toList();
    expect(
      engine.versionNumber,
      parts[0] * 1000000 + parts[1] * 1000 + parts[2],
    );
    expect(engine.sourceId, isNotEmpty);
    // The library of package:sqlite3 is built with TEMP_STORE=2
    // (docs/step-7/database.md); the test of the device checks the rest.
    expect(engine.compileOptions, contains('TEMP_STORE=2'));
    expect(engine, await db.databaseEngine());
    await db.close();
  });
}
