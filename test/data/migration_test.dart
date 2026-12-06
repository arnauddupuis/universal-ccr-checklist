// Migrations of the database (docs/step-7/database.md, "Adding a schema
// version"). The plan, "Upgrades": "Every change of the schema is a migration
// with a test that upgrades a database holding completed and aborted runs,
// recreates the triggers and checks every hash." The hash of a run is written
// by the next wave of M2, which adds its check here.
//
// The schema of each version is kept in drift_schemas/; tools/check.sh
// generates test/data/db/generated/ from it. Every value is an invented TEST
// FIXTURE (db/support.dart).
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/app_database.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/open_local_database.dart';

import 'db/generated/schema.dart';
import 'db/support.dart';

void main() {
  final verifier = SchemaVerifier(GeneratedHelper());

  test('a schema is kept for every version up to the current one', () {
    final db = AppDriftDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final current = db.schemaVersion;
    expect(GeneratedHelper.versions, [for (var v = 1; v <= current; v++) v]);
  });

  for (final version in GeneratedHelper.versions) {
    test('a database of version $version upgrades to the current schema, '
        'triggers included', () async {
      final schema = await verifier.schemaAt(version);
      final db = AppDriftDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, db.schemaVersion);
      await db.close();
    });
  }

  test('CHK-14 CHK-37 a version 1 database holding a completed and an aborted '
      'run is reopened with its runs, its schema and its triggers', () async {
    final dir = testFolder();
    var db = await openIn(dir);
    final s = await seed(db);
    final completed = await closedRun(db, s, aborted: false);
    final aborted = await closedRun(db, s, aborted: true);
    final before = [
      for (final id in [completed, aborted]) ...[
        (await db.run(id))!.contentHash,
        (await db.valuesOf(id)).map((v) => '${v.subject} ${v.number}').join(),
        (await db.warningsOf(id)).length,
      ],
    ];
    await db.close();

    final file = raw.sqlite3.open(databaseFile(dir).path);
    expect(file.userVersion, 1);
    file.close();

    // The schema of the file is the one drift expects.
    final drift = AppDriftDatabase(
      NativeDatabase(databaseFile(dir), setup: configureConnection),
    );
    await drift.validateDatabaseSchema();
    await drift.close();

    db = await openIn(dir);
    expect([
      for (final id in [completed, aborted]) ...[
        (await db.run(id))!.contentHash,
        (await db.valuesOf(id)).map((v) => '${v.subject} ${v.number}').join(),
        (await db.warningsOf(id)).length,
      ],
    ], before);
    expect((await db.run(completed))!.status, RunStatus.completed);
    expect((await db.run(aborted))!.status, RunStatus.aborted);
    for (final id in [completed, aborted]) {
      await expectLater(db.cancelRun(id), throwsA(isA<ClosedRunException>()));
    }
    await db.close();
  });
}
