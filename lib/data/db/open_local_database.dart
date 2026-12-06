/// Opens the database file. Only `lib/data/db` imports drift and sqlite3.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'app_database.dart';
import 'drift_local_database.dart';
import 'local_database.dart';
import 'run_hash.dart' show canonicalJson;

/// The name of the database file in the folder the caller gives.
const String databaseFileName = 'universal_ccr_checklist.sqlite';

/// Opens, or creates, the database in the file [file], on the SQLite library
/// that ships with the application (package:sqlite3), in a background
/// isolate.
///
/// Every connection is set up by [configureConnection], which first refuses
/// a file that this application must not open ([checkTheFile]: a
/// [DatabaseFileRefusedException], nothing written), then throws when a
/// setting does not take. A file that cannot be opened fails here, with a
/// [DatabaseFailureException]; a file of an older version of the schema is
/// upgraded here, and an upgrade that fails is rolled back and fails here.
///
/// drift does not keep its prepared statements between two uses
/// (`cachePreparedStatements: false`): a statement that failed while SQLite
/// stepped (a text that is not UTF-8, written by another tool) is then
/// finished at once, and never holds a read of the file that would make the
/// next write fail with "database is locked" once another connection has
/// written (review of part b of the second wave, database, S1).
///
/// [temporaryDirectory], when given, is set as `sqlite3.tempDirectory`: the
/// folder where SQLite writes a temporary file when it needs one. It is one
/// global of the native library for the whole process (the last opener
/// wins), not a setting of this connection. The library that package:sqlite3
/// ships is built with `TEMP_STORE=2`, so its temporary tables and indexes
/// stay in memory unless a connection asks for files; the folder is a safe
/// place for the files that SQLite would still write. On Android the caller
/// gives the cache folder of the application, as drift_flutter does.
/// [now] gives the time of each change (tests give a fixed clock).
Future<LocalDatabase> openLocalDatabase(
  File file, {
  String? temporaryDirectory,
  DateTime Function()? now,
}) async {
  if (temporaryDirectory != null) {
    sqlite3.tempDirectory = temporaryDirectory;
  }
  final db = AppDriftDatabase(
    NativeDatabase.createInBackground(
      file,
      setup: configureConnection,
      cachePreparedStatements: false,
    ),
  );
  try {
    // Opens the file now, so that a file that cannot be opened fails here.
    await guardDatabase(() => db.customSelect('SELECT 1').get());
  } on LocalDatabaseException {
    await db.close();
    rethrow;
  }
  return DriftLocalDatabase(db, now: now);
}

/// The fingerprint of the schema of [database]: the SHA-256, as 64 lowercase
/// hexadecimal digits, of the canonical JSON text ([canonicalJson]) of the
/// list of its tables, indexes, triggers and views, each as its type, its
/// name, its table and its SQL, sorted by type and name. The objects that
/// SQLite names itself (`sqlite_...`: the indexes of a unique key, the
/// statistics of `ANALYZE`) are left out. It reads and writes nothing else.
String schemaFingerprint(Database database) {
  final rows = database.select(
    "SELECT type, name, tbl_name, sql FROM sqlite_master WHERE substr(name, 1, 7) <> 'sqlite_' ORDER BY type, name;",
  );
  final listing = [
    for (final r in rows)
      [r['type'], r['name'], r['tbl_name'], r['sql']] as List<Object?>,
  ];
  return sha256.convert(utf8.encode(canonicalJson(listing))).toString();
}

/// Refuses, before anything is written to it, a file that this application
/// must not open (docs/step-7/database.md, "The file and its connection"):
///
/// - a file that is not a SQLite database, or whose header or schema SQLite
///   reads as damaged: the result codes `SQLITE_NOTADB` and `SQLITE_CORRUPT`
///   only ([DatabaseFileProblem.notADatabase]); any other error of SQLite
///   (the file is locked by another connection, its folder cannot be
///   written) passes on, and the caller reports a failure of the database;
/// - a database that is not empty and does not carry the identifier of this
///   application ([applicationId]; [DatabaseFileProblem.notThisApplication]);
/// - a database of a schema version that this application does not know,
///   written by a later version of it
///   ([DatabaseFileProblem.unknownSchemaVersion]);
/// - a database of a version it knows whose tables, indexes, triggers and
///   views are not, with their SQL, the kept schema of that version
///   ([keptSchemaFingerprints]; [DatabaseFileProblem.schemaNotKept]): a
///   table dropped, a trigger changed by another tool.
///
/// The file is left exactly as it was, and it is never deleted, renamed or
/// created again: the caller says so and stops. It reads, and writes nothing.
/// An empty file (no schema object, no version, and no identifier other than
/// this application's) is created by the schema as usual.
void checkTheFile(Database database) {
  final int version;
  final int identifier;
  final int objects;
  final String fingerprint;
  try {
    version =
        database.select('PRAGMA user_version;').single.values.single! as int;
    identifier =
        database.select('PRAGMA application_id;').single.values.single! as int;
    objects =
        database
                .select('SELECT count(*) FROM sqlite_master;')
                .single
                .values
                .single!
            as int;
    fingerprint = schemaFingerprint(database);
  } on SqliteException catch (e) {
    if (e.resultCode == SqlError.SQLITE_NOTADB ||
        e.resultCode == SqlError.SQLITE_CORRUPT) {
      throw const DatabaseFileRefusedException(
        DatabaseFileProblem.notADatabase,
        'the file is not a SQLite database, or SQLite reads it as damaged',
      );
    }
    rethrow;
  }
  final empty =
      version == 0 &&
      objects == 0 &&
      (identifier == 0 || identifier == applicationId);
  if (empty) return;
  if (identifier != applicationId) {
    throw const DatabaseFileRefusedException(
      DatabaseFileProblem.notThisApplication,
      'the file is a SQLite database that this application did not write',
    );
  }
  if (version > currentSchemaVersion) {
    throw DatabaseFileRefusedException(
      DatabaseFileProblem.unknownSchemaVersion,
      'the file has schema version $version; this application knows up to '
      '$currentSchemaVersion',
    );
  }
  if (!(keptSchemaFingerprints[version]?.contains(fingerprint) ?? false)) {
    throw DatabaseFileRefusedException(
      DatabaseFileProblem.schemaNotKept,
      'the schema of the file is not the kept schema of its version $version',
    );
  }
}

/// The settings of every connection to the file, before any statement:
///
/// - the durable write mode of docs/step-5/research/storage.md, section 2:
///   "WAL mode with `synchronous=FULL`", so that a value typed just before
///   the phone dies is kept;
/// - foreign keys, which SQLite leaves off on each new connection;
/// - recursive triggers, so that a row replaced by `INSERT OR REPLACE` fires
///   the triggers of immutability (storage.md, section 3).
///
/// SQLite answers a refused journal mode with the mode it kept, not with an
/// error, and ignores a pragma it does not know: each setting is read back,
/// and a [StateError] is thrown when it did not take. Nothing turns any of
/// them off afterwards (docs/step-7/database.md).
void configureConnection(Database database) {
  checkTheFile(database);
  database
    ..execute('PRAGMA journal_mode = WAL;')
    ..execute('PRAGMA synchronous = FULL;')
    ..execute('PRAGMA foreign_keys = ON;')
    ..execute('PRAGMA recursive_triggers = ON;');
  Object? read(String pragma) =>
      database.select('PRAGMA $pragma;').single.values.single;
  final settings = {
    'journal_mode': read('journal_mode'),
    'synchronous': read('synchronous'),
    'foreign_keys': read('foreign_keys'),
    'recursive_triggers': read('recursive_triggers'),
  };
  const wanted = {
    'journal_mode': 'wal',
    'synchronous': 2,
    'foreign_keys': 1,
    'recursive_triggers': 1,
  };
  for (final entry in wanted.entries) {
    if (settings[entry.key] != entry.value) {
      throw StateError(
        'the connection did not take ${entry.key} = ${entry.value}: '
        '${settings[entry.key]}',
      );
    }
  }
}
