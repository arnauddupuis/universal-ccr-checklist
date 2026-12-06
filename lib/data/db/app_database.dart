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
  @override
  int get schemaVersion => currentSchemaVersion;
}
