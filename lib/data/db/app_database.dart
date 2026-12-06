/// The drift database: its tables, indexes, view and triggers are those of
/// schema.drift. Only `lib/data/db` uses this class; the rest of the code
/// sees `LocalDatabase` (local_database.dart).
library;

import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// The version of the schema that this application writes and reads. Each
/// new version keeps its schema in `drift_schemas/` and has a migration
/// with a test (docs/step-7/database.md, "Adding a schema version").
const int currentSchemaVersion = 1;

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
  int get schemaVersion => 1;

  /// A new file is created in one transaction, which also writes its
  /// schema version and the identifier of this application
  /// ([applicationId]): a creation that stops half way (the phone dies)
  /// leaves an empty file, created again at the next start, never tables
  /// without a version or without the identifier, which `checkTheFile`
  /// refuses as a database of another application. drift writes the version
  /// only after `onCreate`, outside it (`_runMigrations` in drift 2.35.4,
  /// lib/src/runtime/executor/helpers/engines.dart, lines 557 to 563).
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await customStatement('PRAGMA user_version = $currentSchemaVersion;');
      await customStatement('PRAGMA application_id = $applicationId;');
    }),
  );
}
