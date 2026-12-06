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
/// Every connection is set up by [configureConnection]. [temporaryDirectory]
/// is where SQLite writes its temporary files: on Android the system default
/// is not reachable, so the caller gives the cache folder of the application.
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
  // Opens the file now, so that a file that cannot be opened fails here.
  await db.customSelect('SELECT 1').get();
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
/// Nothing turns any of them off afterwards (docs/step-7/database.md).
void configureConnection(Database database) {
  database
    ..execute('PRAGMA journal_mode = WAL;')
    ..execute('PRAGMA synchronous = FULL;')
    ..execute('PRAGMA foreign_keys = ON;')
    ..execute('PRAGMA recursive_triggers = ON;');
}
