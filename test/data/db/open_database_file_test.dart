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

// A database file that the application must not open is refused before
// anything is written to it, and left exactly as it was: never deleted,
// renamed or created again (docs/step-7/database.md, "The file and its
// connection"). Every file here is an invented TEST FIXTURE.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/app_database.dart';
import 'package:universal_ccr_checklist/data/db/drift_local_database.dart'
    show guardDatabase;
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

/// Opens [file] and expects a failure of the database, not a refusal of the
/// file: [DatabaseFailureException], with the folder of the file exactly as
/// it was.
Future<void> expectFailureAsIs(File file) async {
  final before = filesOf(file.parent);
  await expectLater(
    openLocalDatabase(file),
    throwsA(isA<DatabaseFailureException>()),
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

/// The fingerprint of the schema of the file [file], read by a raw
/// connection.
String fingerprintOf(File file) {
  final db = raw.sqlite3.open(file.path);
  try {
    return schemaFingerprint(db);
  } finally {
    db.close();
  }
}

/// A closed database file of the layer in [dir], with invented rows.
Future<File> databaseOfTheLayer(Directory dir) async {
  final db = await openIn(dir);
  await seed(db);
  await db.close();
  return databaseFile(dir);
}

/// Every row of every table of [file], by table, read by a raw connection
/// that is closed again.
Map<String, List<List<Object?>>> _everyRow(File file) {
  final db = raw.sqlite3.open(file.path);
  try {
    return {
      for (final t in db.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' ORDER BY name",
      ))
        t['name'] as String: [
          for (final r in db.select('SELECT * FROM "${t['name']}" ORDER BY 1'))
            r.values,
        ],
    };
  } finally {
    db.close();
  }
}

void main() {
  test('the version that the check of the file knows is the version of the '
      'schema', () async {
    final db = AppDriftDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(currentSchemaVersion, db.schemaVersion);
  });

  test('the kept fingerprint of the current version is that of a file the '
      'schema creates; every version up to it has one', () async {
    final file = await databaseOfTheLayer(testFolder());
    expect(
      keptSchemaFingerprints[currentSchemaVersion],
      contains(fingerprintOf(file)),
      reason:
          'a new version keeps its fingerprint (docs/step-7/database.md, '
          '"Adding a schema version")',
    );
    expect(keptSchemaFingerprints.keys.toList()..sort(), [
      for (var v = 1; v <= currentSchemaVersion; v++) v,
    ]);
  });

  test('the kept file of each version carries the identifier of this '
      'application and the kept fingerprint of its version', () {
    for (final version in keptSchemaFingerprints.keys) {
      final kept = File('test/data/db/kept/closed_runs_v$version.sqlite');
      expect(kept.existsSync(), isTrue, reason: kept.path);
      // A copy: the kept file itself is never opened.
      final copy = kept.copySync(databaseFile(testFolder()).path);
      final db = raw.sqlite3.open(copy.path);
      addTearDown(db.close);
      expect(db.userVersion, version);
      expect(
        db.select('PRAGMA application_id').single.values.single,
        applicationId,
      );
      expect(keptSchemaFingerprints[version], contains(schemaFingerprint(db)));
    }
  });

  test('a new file carries the identifier of this application, written with '
      'its schema version', () async {
    final file = await databaseOfTheLayer(testFolder());
    final db = raw.sqlite3.open(file.path);
    addTearDown(db.close);
    expect(
      db.select('PRAGMA application_id').single.values.single,
      applicationId,
    );
    expect(db.userVersion, currentSchemaVersion);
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

  group('a file of a known version is ours only if it says so and has our '
      'schema (review of part b, database S4 and start-up 2)', () {
    test('a SQLite file of another application at schema version 1, in '
        'rollback journal mode', () async {
      final file = databaseFile(testFolder());
      raw.sqlite3.open(file.path)
        ..execute('PRAGMA journal_mode = DELETE')
        ..execute('CREATE TABLE t (x)')
        ..execute('INSERT INTO t VALUES (7)')
        ..execute('PRAGMA user_version = 1')
        ..close();
      await expectRefusedAsIs(file, DatabaseFileProblem.notThisApplication);
    });

    test('a file of this schema at version 1 that does not carry the '
        'identifier of this application, and an empty database that carries '
        'the identifier of another one', () async {
      final file = await databaseOfTheLayer(testFolder());
      raw.sqlite3.open(file.path)
        ..execute('PRAGMA application_id = 0')
        ..close();
      await expectRefusedAsIs(file, DatabaseFileProblem.notThisApplication);
      final other = databaseFile(testFolder());
      raw.sqlite3.open(other.path)
        ..execute('PRAGMA application_id = 7')
        ..close();
      await expectRefusedAsIs(other, DatabaseFileProblem.notThisApplication);
    });

    for (final journal in ['WAL', 'DELETE']) {
      test(
        'the schema of this application with one table dropped, or one '
        'trigger changed, by another tool, in journal mode $journal',
        () async {
          for (final change in [
            'DROP TABLE answer_values',
            'DROP TRIGGER runs_closed_no_update',
            'DROP TRIGGER runs_closed_no_update; '
                'CREATE TRIGGER runs_closed_no_update BEFORE UPDATE ON runs '
                "WHEN 0 BEGIN SELECT RAISE(ABORT, 'x'); END",
            'CREATE TABLE invented_more (x)',
          ]) {
            final file = await databaseOfTheLayer(testFolder());
            raw.sqlite3.open(file.path)
              ..execute('PRAGMA journal_mode = $journal')
              ..execute(change)
              ..close();
            await expectRefusedAsIs(file, DatabaseFileProblem.schemaNotKept);
          }
        },
      );
    }
  });

  group('only what SQLite reads as no database or a damaged one is "not a '
      'database"; a locked file and a folder that cannot be written are a '
      'failure of the database (review of part b, start-up 3)', () {
    test('a file whose schema SQLite reads as damaged', () async {
      final file = await databaseOfTheLayer(testFolder());
      final bytes = file.readAsBytesSync();
      // The first page after its header of 100 bytes: the schema.
      for (var i = 100; i < 4096; i++) {
        bytes[i] = (i * 31) % 256;
      }
      file.writeAsBytesSync(bytes);
      await expectRefusedAsIs(file, DatabaseFileProblem.notADatabase);
    });

    test('a file that another connection holds locked: a failure, the file '
        'as it was, and it opens once the lock is released', () async {
      final file = await databaseOfTheLayer(testFolder());
      final holder = raw.sqlite3.open(file.path)
        ..execute('PRAGMA journal_mode = DELETE')
        ..execute('BEGIN EXCLUSIVE')
        ..execute("UPDATE models SET name = 'Invented held'");
      await expectFailureAsIs(file);
      holder
        ..execute('ROLLBACK')
        ..close();
      final db = await openLocalDatabase(file);
      expect(await db.models(), hasLength(1));
      await db.close();
    });

    test('a file in a folder that cannot be written', () async {
      final dir = testFolder();
      final file = await databaseOfTheLayer(dir);
      final bytes = Uint8List.fromList(file.readAsBytesSync());
      expect(bytes, isNotEmpty);
      final chmod = await Process.run('chmod', ['555', dir.path]);
      expect(chmod.exitCode, 0);
      addTearDown(() => Process.runSync('chmod', ['755', dir.path]));
      await expectFailureAsIs(file);
      expect(file.readAsBytesSync(), bytes);
    });
  });

  group('the check runs on a connection opened read-only, before the '
      'connection of the application: a refused file with a -wal that holds '
      'changes not yet written into it keeps the bytes of both (review of '
      'the correction round of part b, start-up A)', () {
    /// Copies the file of [source] and its -wal, and its -shm when [shm],
    /// into a new folder, while a connection holds them open with changes
    /// in the -wal only: the files a phone leaves when the application stops
    /// before a checkpoint.
    File liveCopy(Directory source, {required bool shm}) {
      final into = testFolder();
      final from = databaseFile(source).path;
      expect(File('$from-wal').lengthSync(), greaterThan(0));
      for (final suffix in ['', '-wal', if (shm) '-shm']) {
        File('$from$suffix').copySync('${databaseFile(into).path}$suffix');
      }
      return databaseFile(into);
    }

    /// Opens [file], expects it refused for [problem], with the file and its
    /// -wal byte for byte as they were and no file added or removed beside
    /// them; a -shm that was there may be written by SQLite.
    Future<void> expectRefusedWithItsWal(
      File file,
      DatabaseFileProblem problem,
    ) async {
      final wal = File('${file.path}-wal');
      final bytes = file.readAsBytesSync();
      final walBytes = wal.readAsBytesSync();
      final names = filesOf(file.parent).keys.toSet();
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
      expect(file.readAsBytesSync(), bytes);
      expect(wal.existsSync(), isTrue, reason: 'the -wal is kept');
      expect(wal.readAsBytesSync(), walBytes);
      expect(filesOf(file.parent).keys.toSet(), names);
    }

    for (final shm in [false, true]) {
      test('the schema of this application with a table dropped in the -wal '
          '(${shm ? 'with' : 'without'} its -shm)', () async {
        final source = testFolder();
        await databaseOfTheLayer(source);
        final writer = raw.sqlite3.open(databaseFile(source).path)
          ..execute('PRAGMA journal_mode = WAL')
          ..execute('PRAGMA wal_autocheckpoint = 0')
          ..execute('DROP TABLE answer_values');
        addTearDown(writer.close);
        await expectRefusedWithItsWal(
          liveCopy(source, shm: shm),
          DatabaseFileProblem.schemaNotKept,
        );
      });

      test('a database of another application whose rows are in the -wal '
          '(${shm ? 'with' : 'without'} its -shm)', () async {
        final source = testFolder();
        final writer = raw.sqlite3.open(databaseFile(source).path)
          ..execute('PRAGMA journal_mode = WAL')
          ..execute('PRAGMA wal_autocheckpoint = 0')
          ..execute('CREATE TABLE invented_table (id INTEGER PRIMARY KEY)')
          ..execute('INSERT INTO invented_table VALUES (7)');
        addTearDown(writer.close);
        await expectRefusedWithItsWal(
          liveCopy(source, shm: shm),
          DatabaseFileProblem.notThisApplication,
        );
      });
    }

    test('a file of this application whose -wal holds changes not yet '
        'written into it opens, with them', () async {
      final source = testFolder();
      await databaseOfTheLayer(source);
      final writer = raw.sqlite3.open(databaseFile(source).path)
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('PRAGMA wal_autocheckpoint = 0')
        ..execute("UPDATE units SET name = 'Invented in the wal'");
      addTearDown(writer.close);
      final db = await openLocalDatabase(liveCopy(source, shm: false));
      expect((await db.units()).single.name, 'Invented in the wal');
      await db.close();
    });

    test('a file of this application left with a transaction half written '
        'by another tool in rollback journal mode (a hot journal), which a '
        'read-only connection cannot roll back: the connection of the '
        'application rolls it back, checks the file, and opens it', () async {
      final source = testFolder();
      await databaseOfTheLayer(source);
      final from = databaseFile(source).path;
      final tool = raw.sqlite3.open(from)
        ..execute('PRAGMA journal_mode = DELETE')
        ..execute('PRAGMA cache_size = 1')
        ..execute('BEGIN')
        ..execute('CREATE TABLE invented_half_written (x)')
        ..execute(
          'INSERT INTO invented_half_written SELECT randomblob(2000) FROM '
          '(WITH RECURSIVE c(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM c '
          'WHERE i < 200) SELECT i FROM c)',
        );
      final into = testFolder();
      for (final suffix in ['', '-journal']) {
        File('$from$suffix').copySync('${databaseFile(into).path}$suffix');
      }
      tool
        ..execute('ROLLBACK')
        ..close();
      final file = databaseFile(into);
      // The read-only connection cannot read it.
      final readOnly = raw.sqlite3.open(file.path, mode: raw.OpenMode.readOnly);
      expect(
        () => readOnly.select('PRAGMA user_version'),
        throwsA(
          isA<raw.SqliteException>().having(
            (e) => e.extendedResultCode,
            'code',
            raw.SqlExtendedError.SQLITE_READONLY_ROLLBACK,
          ),
        ),
      );
      readOnly.close();
      final db = await openLocalDatabase(file);
      expect(await db.models(), hasLength(1));
      await db.close();
      final check = raw.sqlite3.open(file.path);
      addTearDown(check.close);
      expect(
        check
            .select(
              "SELECT count(*) AS n FROM sqlite_master "
              "WHERE name = 'invented_half_written'",
            )
            .single['n'],
        0,
      );
    });

    test('a file that must be refused, left with a hot journal: the check '
        'on the connection of the application refuses it, after SQLite has '
        'rolled the journal back', () async {
      final source = testFolder();
      await databaseOfTheLayer(source);
      final from = databaseFile(source).path;
      final tool = raw.sqlite3.open(from)
        ..execute('PRAGMA journal_mode = DELETE')
        // Committed: the schema is no longer the kept one.
        ..execute('CREATE TABLE invented_more (x)')
        ..execute('PRAGMA cache_size = 1')
        ..execute('BEGIN')
        ..execute(
          'INSERT INTO invented_more SELECT randomblob(2000) FROM '
          '(WITH RECURSIVE c(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM c '
          'WHERE i < 200) SELECT i FROM c)',
        );
      final into = testFolder();
      for (final suffix in ['', '-journal']) {
        File('$from$suffix').copySync('${databaseFile(into).path}$suffix');
      }
      tool
        ..execute('ROLLBACK')
        ..close();
      // The rollback of the journal writes the file: only the refusal is
      // asserted.
      await expectLater(
        openLocalDatabase(databaseFile(into)),
        throwsA(
          isA<DatabaseFileRefusedException>().having(
            (e) => e.problem,
            'problem',
            DatabaseFileProblem.schemaNotKept,
          ),
        ),
      );
    });

    test('an accepted file in WAL mode: the -shm that the check created is '
        'left for the connection of the application, which opens the file '
        'with every committed row and, once closed, leaves nothing beside it '
        'that was not there before (review of the second correction round '
        'of part b, start-up, finding 1)', () async {
      final dir = testFolder();
      final file = await databaseOfTheLayer(dir);
      final names = filesOf(dir).keys.toSet();
      expect(names, {databaseFileName}, reason: 'closed cleanly');
      final rows = _everyRow(file);
      checkTheFileReadOnly(file);
      expect(
        filesOf(dir).keys,
        contains('$databaseFileName-shm'),
        reason: 'not deleted after an accepted file',
      );
      final db = await openLocalDatabase(file);
      expect(await db.models(), hasLength(1));
      await db.close();
      expect(filesOf(dir).keys.toSet(), names);
      expect(_everyRow(file), rows);
    });

    test('a second connection that opens an accepted file during its check '
        'and writes after it: its rows are kept (review of the second '
        'correction round of part b, start-up, finding 1)', () async {
      final dir = testFolder();
      final file = await databaseOfTheLayer(dir);
      final names = filesOf(dir).keys.toSet();
      raw.Database? second;
      checkTheFileReadOnly(
        file,
        check: (database) {
          checkTheFile(database);
          second = raw.sqlite3.open(file.path)
            ..execute('PRAGMA journal_mode = WAL');
        },
      );
      addTearDown(() => second?.close());
      second!.execute("UPDATE units SET name = 'Invented by a second one'");
      final db = await openLocalDatabase(file);
      expect((await db.units()).single.name, 'Invented by a second one');
      await db.close();
      second!.close();
      second = null;
      expect(filesOf(dir).keys.toSet(), names);
      final again = await openLocalDatabase(file);
      expect((await again.units()).single.name, 'Invented by a second one');
      await again.close();
    });

    test('a -wal whose index the read-only connection cannot rebuild '
        '(SQLITE_READONLY_RECOVERY) is a failure of the database, the file '
        'and its -wal as they were; only a hot journal '
        '(SQLITE_READONLY_ROLLBACK) is left to the connection of the '
        'application (review of the second correction round of part b, '
        'start-up, finding 2)', () async {
      // SQLite gives this code only when it cannot write the -shm, which no
      // test of this machine reached (the review): the check given to the
      // read-only connection throws it, after SQLite has opened the file.
      final source = testFolder();
      await databaseOfTheLayer(source);
      final writer = raw.sqlite3.open(databaseFile(source).path)
        ..execute('PRAGMA journal_mode = WAL')
        ..execute('PRAGMA wal_autocheckpoint = 0')
        ..execute('DROP TABLE answer_values');
      addTearDown(writer.close);
      final into = testFolder();
      final from = databaseFile(source).path;
      for (final suffix in ['', '-wal']) {
        File('$from$suffix').copySync('${databaseFile(into).path}$suffix');
      }
      final file = databaseFile(into);
      final wal = File('${file.path}-wal');
      final bytes = file.readAsBytesSync();
      final walBytes = wal.readAsBytesSync();
      final names = filesOf(into).keys.toSet();
      // The check reads the file, as checkTheFile does, then throws.
      void Function(raw.Database) throwing(int code) => (database) {
        expect(database.userVersion, isNonZero);
        throw raw.SqliteException(
          extendedResultCode: code,
          message: 'invented by the test',
        );
      };
      await expectLater(
        guardDatabase(
          () async => checkTheFileReadOnly(
            file,
            check: throwing(raw.SqlExtendedError.SQLITE_READONLY_RECOVERY),
          ),
        ),
        throwsA(isA<DatabaseFailureException>()),
      );
      expect(file.readAsBytesSync(), bytes);
      expect(wal.readAsBytesSync(), walBytes);
      // A failure deletes nothing: the -shm that the read-only connection
      // created stays beside the file.
      expect(filesOf(into).keys.toSet(), {...names, '$databaseFileName-shm'});
      // At the next start the file is refused, with its -wal: the -wal was
      // never written into the file.
      await expectLater(
        openLocalDatabase(file),
        throwsA(
          isA<DatabaseFileRefusedException>().having(
            (e) => e.problem,
            'problem',
            DatabaseFileProblem.schemaNotKept,
          ),
        ),
      );
      expect(file.readAsBytesSync(), bytes);
      expect(wal.readAsBytesSync(), walBytes);
      // A hot journal is not a failure here.
      checkTheFileReadOnly(
        file,
        check: throwing(raw.SqlExtendedError.SQLITE_READONLY_ROLLBACK),
      );
    });

    test("the application's own file is accepted at the next start after a "
        'tool ran ANALYZE, PRAGMA optimize and VACUUM on it: the statistics '
        'tables of SQLite are not part of the schema (review of the '
        'correction round of part b, start-up B)', () async {
      final dir = testFolder();
      final file = await databaseOfTheLayer(dir);
      final tool = raw.sqlite3.open(file.path)
        ..execute('ANALYZE')
        ..execute('PRAGMA optimize')
        ..execute('VACUUM');
      expect(
        tool
            .select(
              "SELECT name FROM sqlite_master WHERE name LIKE 'sqlite_stat%'",
            )
            .map((r) => r['name']),
        contains('sqlite_stat1'),
      );
      tool.close();
      final db = await openLocalDatabase(file);
      expect(await db.models(), hasLength(1));
      await db.close();
    });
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
