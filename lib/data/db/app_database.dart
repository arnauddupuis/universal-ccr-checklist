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
  /// schema version: a creation that stops half way (the phone dies) leaves
  /// an empty file, created again at the next start, never tables without a
  /// version, which `checkTheFile` refuses as a database of another
  /// application. drift writes the version only after `onCreate`, outside
  /// it (`_runMigrations` in drift 2.35.4,
  /// lib/src/runtime/executor/helpers/engines.dart, lines 557 to 563).
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await customStatement('PRAGMA user_version = $currentSchemaVersion;');
    }),
  );
}
