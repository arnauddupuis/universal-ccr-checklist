// The kept file of the current version of the schema:
// test/data/db/kept/closed_runs_v<version>.sqlite, a database written by the
// layer of that version, holding a completed, an aborted and an open run in
// which every hashed field holds a value, with the hashes that this code
// stored (docs/step-7/database.md, "Adding a schema version", point 5). The
// migration test of every later version starts from it, and never computes
// its hashes again.
//
// At each run of the tests, this file only checks that the kept file of the
// current version exists. It writes it on request only, once per version of
// the schema, from the root of the project:
//
//   flutter test --dart-define=WRITE_KEPT_FILE=true test/data/db/kept/kept_file_test.dart
//
// and never over a kept file. Every value is an invented TEST FIXTURE
// (support.dart).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/app_database.dart';

import '../../immutability_test.dart' show makeFixture;
import '../support.dart';

/// Whether this run was asked to write the kept file.
const bool _write = bool.fromEnvironment('WRITE_KEPT_FILE');

void main() {
  test('the kept file of the current version of the schema exists, written '
      'once on request, never over itself', () async {
    final drift = AppDriftDatabase(NativeDatabase.memory());
    final version = drift.schemaVersion;
    await drift.close();
    final kept = File('test/data/db/kept/closed_runs_v$version.sqlite');
    if (!_write) {
      expect(
        kept.existsSync(),
        isTrue,
        reason:
            'write it: flutter test --dart-define=WRITE_KEPT_FILE=true '
            'test/data/db/kept/kept_file_test.dart',
      );
      return;
    }
    if (kept.existsSync()) {
      fail(
        '${kept.path} exists: a kept file is never written again '
        '(docs/step-7/database.md, "Adding a schema version")',
      );
    }
    final f = await makeFixture();
    final file = databaseFile(f.dir);
    // The layer closed the file: everything is in it, no journal beside it.
    for (final suffix in ['-wal', '-shm', '-journal']) {
      expect(File('${file.path}$suffix').existsSync(), isFalse);
    }
    file.copySync(kept.path);
  });
}
