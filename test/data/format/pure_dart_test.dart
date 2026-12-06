// lib/data/format must stay pure Dart, so that the generator of the shipped
// files (a command-line tool of the next wave) can use the same decoder and
// encoder with `dart run`.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/json_duplicate_keys.dart';

void main() {
  test('no file of lib/data/format imports Flutter or dart:ui', () {
    final files = Directory('lib/data/format')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);
    final forbidden = RegExp(
      r'''^\s*(import|export)\s+['"](package:flutter|dart:ui)''',
      multiLine: true,
    );
    // The format may use lib/core/numbers, which is pure Dart too; nothing
    // else of the application.
    final outside = RegExp(
      r'''^\s*import\s+['"]\.\./\.\./(?!core/numbers/)''',
      multiLine: true,
    );
    for (final file in files) {
      final text = file.readAsStringSync();
      expect(forbidden.hasMatch(text), isFalse, reason: file.path);
      expect(outside.hasMatch(text), isFalse, reason: file.path);
    }
  });

  group('keys written twice', () {
    test('are found in nested objects and arrays, with their paths', () {
      expect(findDuplicateKeys('{"a": 1, "b": {"c": [1, {"d": 2, "d": 3}]}}'), [
        r'$.b.c[1].d',
      ]);
      expect(findDuplicateKeys('{"a": 1, "a": 2}'), [r'$.a']);
      expect(findDuplicateKeys('[{"a": 1}, {"a": 2}]'), isEmpty);
    });

    test('are compared as decoded, and strings may hold braces and quotes', () {
      expect(findDuplicateKeys(r'{"a\u0062": 1, "ab": 2}'), [r'$.ab']);
      expect(
        findDuplicateKeys(r'{"x": "{\"y\": 1, \"y\": 2}", "z": "]"}'),
        isEmpty,
      );
      expect(findDuplicateKeys('"just a string"'), isEmpty);
    });
  });
}
