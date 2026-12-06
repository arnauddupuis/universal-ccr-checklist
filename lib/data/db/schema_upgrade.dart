/// The one place where a migration of the schema may turn the foreign keys
/// off, rebuild a table, and drop and recreate the triggers and the views
/// (docs/step-7/database.md, "Adding a schema version"; storage.md section 3,
/// point 4: a migration may drop and recreate the triggers). The test "no
/// bypass" of test/data/immutability_test.dart names this file, and only it.
///
/// Nothing here is called while the application runs: only from the
/// `onUpgrade` of a migration, where drift runs no other statement until it
/// ends. Nothing outside lib/data/db may import this file.
library;

import 'package:drift/drift.dart';

/// Runs the [steps] of a migration of [db] with the foreign keys off, in one
/// transaction, and sets them on again, also when a step fails.
///
/// Why off: with foreign keys on, `DROP TABLE` first deletes every row of the
/// table, and any row that points to one makes it fail (the run tables have
/// no `ON DELETE CASCADE`, so that this fails loudly instead of wiping the
/// closed runs). drift's own `alterTable` turns them off for the same reason
/// (drift 2.35.4, lib/src/runtime/query_builder/migration.dart, lines
/// 161-171 and 311-314), and its doc comment of `runMigrationSteps` gives the
/// pattern followed here (lines 594-614).
///
/// Before the transaction commits, `PRAGMA foreign_key_check` must find no
/// row that points to nothing; else a [StateError] is thrown and nothing of
/// the migration is kept. `PRAGMA foreign_keys` does nothing inside a
/// transaction, so it is read back after each change, and a [StateError] is
/// thrown when it did not take.
Future<void> upgradeSchema(
  GeneratedDatabase db,
  Future<void> Function() steps,
) async {
  await db.customStatement('PRAGMA foreign_keys = OFF;');
  try {
    if (await _foreignKeysOn(db)) {
      throw StateError('the foreign keys could not be turned off');
    }
    await db.transaction(() async {
      await steps();
      final broken = await db.customSelect('PRAGMA foreign_key_check;').get();
      if (broken.isNotEmpty) {
        throw StateError(
          'the migration leaves ${broken.length} rows that point to nothing: '
          '${broken.map((r) => r.data).toList()}',
        );
      }
    });
  } finally {
    await db.customStatement('PRAGMA foreign_keys = ON;');
  }
  if (!await _foreignKeysOn(db)) {
    throw StateError('the foreign keys could not be turned on again');
  }
}

Future<bool> _foreignKeysOn(GeneratedDatabase db) async =>
    (await db.customSelect('PRAGMA foreign_keys;').getSingle())
        .data
        .values
        .single ==
    1;

/// Rebuilds [table] with the columns and constraints of the current schema,
/// keeping every row, as a step of [upgradeSchema]: drift's `alterTable`
/// (the 12 steps of https://www.sqlite.org/lang_altertable.html#otheralter).
///
/// Every view is dropped first, so as not to rest on how `alterTable` keeps
/// them (it sets `legacy_alter_table` around the rename, lines 259-300, and
/// its doc says it "does not reliably handle views", lines 156-157).
/// [recreateTriggersAndViews] must end the migration.
Future<void> rebuildTable(Migrator m, TableInfo table) async {
  for (final view in m.database.allSchemaEntities.whereType<ViewInfo>()) {
    await m.drop(view);
  }
  await m.alterTable(TableMigration(table));
}

/// Drops and creates again every trigger and every view of the current
/// schema, as the last step of [upgradeSchema], so that the file holds them
/// as the current version writes them.
Future<void> recreateTriggersAndViews(Migrator m) async {
  for (final entity in m.database.allSchemaEntities) {
    if (entity is Trigger || entity is ViewInfo) {
      await m.drop(entity);
      await m.create(entity);
    }
  }
}
