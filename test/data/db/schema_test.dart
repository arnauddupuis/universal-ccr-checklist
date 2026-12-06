// Rules of the schema itself, read from a database file of this machine.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

import 'support.dart';

void main() {
  late raw.Database db;

  setUp(() async {
    final dir = testFolder();
    await (await openIn(dir)).close();
    db = raw.sqlite3.open(databaseFile(dir).path);
    addTearDown(db.close);
  });

  List<String> tables() => [
    for (final r in db.select(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%'",
    ))
      r['name'] as String,
  ];

  test('every table is STRICT: a column holds only its own type', () {
    expect(tables(), isNotEmpty);
    final strict = {
      for (final r in db.select('PRAGMA table_list'))
        if (r['type'] == 'table') r['name'] as String: r['strict'] == 1,
    };
    for (final t in tables()) {
      expect(strict[t], isTrue, reason: t);
    }
  });

  test('no column is a floating point number (plan, row "Numbers": typed '
      'values are exact decimals, stored as scaled integers)', () {
    for (final t in tables()) {
      for (final c in db.select('PRAGMA table_info("$t")')) {
        expect(
          ['INTEGER', 'TEXT'],
          contains((c['type'] as String).toUpperCase()),
          reason: '$t.${c['name']}',
        );
      }
    }
  });

  test('every number of the domain is a scaled integer with its scale', () {
    for (final t in tables()) {
      final columns = [
        for (final c in db.select('PRAGMA table_info("$t")'))
          c['name'] as String,
      ];
      for (final c in columns.where((c) => c.endsWith('_unscaled'))) {
        final scale = '${c.substring(0, c.length - '_unscaled'.length)}_scale';
        expect(columns, contains(scale), reason: '$t.$c');
      }
    }
  });

  test('only lib/data/db imports the database packages', () {
    final imports = RegExp(r'''import\s+['"]package:(drift|sqlite3)[/_]''');
    final offenders = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.startsWith('lib/data/db/') &&
            imports.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty);
  });

  test('the interface imports no database package', () {
    final api = File('lib/data/db/local_database.dart').readAsStringSync();
    expect(api, isNot(contains('package:drift')));
    expect(api, isNot(contains('package:sqlite3')));
  });
}
