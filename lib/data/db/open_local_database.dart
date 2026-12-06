/// Opens the database file. Only `lib/data/db` imports drift and sqlite3.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart';

import 'app_database.dart';
import 'drift_local_database.dart';
import 'local_database.dart';

/// The name of the database file in the folder the caller gives.
const String databaseFileName = 'universal_ccr_checklist.sqlite';

/// Opens, or creates, the database in the file [file], on the SQLite library
/// that ships with the application (package:sqlite3), in a background
/// isolate.
///
/// Every connection is set up by [configureConnection], which throws when a
/// setting does not take. A file that cannot be opened fails here, with a
/// [DatabaseFailureException].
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
    NativeDatabase.createInBackground(file, setup: configureConnection),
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
