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

/// The drift database: its tables, indexes, view and triggers are those of
/// schema.drift. Only `lib/data/db` uses this class; the rest of the code
/// sees `LocalDatabase` (local_database.dart).
library;

import 'package:drift/drift.dart';

import 'schema_upgrade.dart';
import 'schema_versions.g.dart';

part 'app_database.g.dart';

/// The version of the schema that this application writes and reads. Each
/// new version keeps its schema in `drift_schemas/` and has a migration
/// with a test (docs/step-7/database.md, "Adding a schema version").
const int currentSchemaVersion = 2;

/// The application identifier that every database file of this application
/// carries in its header (`PRAGMA application_id`, offset 68 of the file:
/// https://sqlite.org/fileformat2.html#application_id), written in the
/// transaction that creates the file. The four bytes of the ASCII text
/// `CCRc`, 0x43435263, so that the file says whose it is to anyone who
/// reads its header. It is not registered with SQLite: a file of another
/// application that happened to carry it would still be refused by the
/// check of its schema (`checkTheFile`). Never change it: every file written
/// since version 1 of the schema carries it.
const int applicationId = 0x43435263;

/// The fingerprint of the schema of each version that this application
/// knows (`schemaFingerprint` of open_local_database.dart): the tables,
/// indexes, triggers and views of a file, with their SQL. `checkTheFile`
/// refuses a file of version N whose fingerprint is not one of those kept for
/// N. A kept fingerprint is never changed, as the kept schema of
/// `drift_schemas/` and the kept file of `test/data/db/kept/` are not: a test
/// holds the fingerprint of the current version equal to that of a file the
/// schema creates and to that of the kept file. A later version that
/// migrates a file to a schema whose SQL text differs from the one it
/// creates (an `ALTER TABLE` writes other SQL than a `CREATE TABLE`) keeps
/// both fingerprints for its version (docs/step-7/database.md, "Adding a
/// schema version").
const Map<int, Set<String>> keptSchemaFingerprints = {
  1: {'35eaecafb8f4fe0f6a55a77d8242000253ac2832051077460f2c617ec17c5bd5'},
  // Version 2 creates no table by `ALTER TABLE`: a file migrated from
  // version 1 holds the SQL that a new file holds (a test checks it).
  2: {'1a9a588fa6aea17574276ace32404ce96c49a4000ec9a3a4f7cf5ea60a171c06'},
};

/// The generated database of schema.drift.
@DriftDatabase(include: {'schema.drift'})
class AppDriftDatabase extends _$AppDriftDatabase {
  /// The database on [executor].
  AppDriftDatabase(super.executor);

  /// The version of the schema. Each new version keeps its schema in
  /// `drift_schemas/` and has a migration with a test
  /// (docs/step-7/database.md, "Adding a schema version").
  ///
  /// A literal, which `drift_dev schema dump` reads from the source; a test
  /// holds it equal to [currentSchemaVersion].
  @override
  int get schemaVersion => 2;

  /// A new file is created in one transaction, which also writes its
  /// schema version and the identifier of this application
  /// ([applicationId]): a creation that stops half way (the phone dies)
  /// leaves an empty file, created again at the next start, never tables
  /// without a version or without the identifier, which `checkTheFile`
  /// refuses as a database of another application. drift writes the version
  /// only after `onCreate`, outside it (`_runMigrations` in drift 2.35.4,
  /// lib/src/runtime/executor/helpers/engines.dart, lines 557 to 563).
  ///
  /// A file of an older version is upgraded in one transaction with the
  /// foreign keys off (`upgradeSchema`), which ends by creating again every
  /// trigger and view of the current version and by writing the new version
  /// itself, inside that transaction, so that a file is never left with the
  /// tables of version 2 under the version 1, which `checkTheFile` would
  /// refuse for ever. drift 2.35.4 writes the version twice: after each step
  /// of `runMigrationSteps`, on the connection of the migration, so inside
  /// this transaction (`VersionedSchema.runMigrationSteps`,
  /// lib/internal/versioned_schema.dart, lines 109 to 122, which ignores an
  /// error of that write); and once more after `onUpgrade` returns, outside
  /// it (`_runMigrations`, lib/src/runtime/executor/helpers/engines.dart,
  /// lines 557 to 563). Our own write does not rest on the first one
  /// (docs/step-7/database.md, "Adding a schema version" and "Version 2").
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await _writeVersionAndIdentifier();
    }),
    onUpgrade: (m, from, to) => upgradeSchema(this, () async {
      await m.runMigrationSteps(
        from: from,
        to: to,
        steps: migrationSteps(from1To2: _from1To2),
      );
      await recreateTriggersAndViews(m);
      await _writeVersionAndIdentifier();
    }),
  );

  /// Version 2 (decision D40 (a)): three tables and an index, no table of
  /// version 1 rebuilt, no row of version 1 written. The triggers that
  /// change (the number of cells of a unit against its installed cells, the
  /// position of a cell whose removal date is cleared, the copy of the cell
  /// types file that a run in progress keeps) and the new ones are created
  /// by `recreateTriggersAndViews`.
  Future<void> _from1To2(Migrator m, Schema2 schema) async {
    await m.createTable(schema.diverSettings);
    await m.createTable(schema.unitArchives);
    await m.createTable(schema.cellNotifications);
    await m.createIndex(schema.cellsOfAUnit);
  }

  /// Writes the version of the schema and the identifier of this
  /// application, in the transaction of the caller.
  Future<void> _writeVersionAndIdentifier() async {
    await customStatement('PRAGMA user_version = $currentSchemaVersion;');
    await customStatement('PRAGMA application_id = $applicationId;');
  }
}
