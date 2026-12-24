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

// lib/data/format must stay pure Dart, so that the generator of the shipped
// files (a command-line tool of the next wave) can use the same decoder and
// encoder with `dart run`; it holds no number of a content sheet; and the
// two scans of the text of a file never throw.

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

    test('are found deep in a file, with the path of each step', () {
      final text =
          '{"a":${'[' * 50}{"k":1,"k":2}${']' * 50},'
          '"b":[0,{"c":[{},{"d":1,"d":2}]}]}';
      expect(findDuplicateKeys(text), [
        '\$.a${'[0]' * 50}.k',
        r'$.b[1].c[1].d',
      ]);
    });

    test('the scans never throw, on any text', () {
      for (final text in [
        '{"a',
        '"abc',
        ',',
        '}]',
        '{"a":1,',
        r'{"\',
        '[,,,]',
        '',
      ]) {
        expect(() => findDuplicateKeys(text), returnsNormally, reason: text);
        expect(() => nestsDeeperThan(text, 2), returnsNormally, reason: text);
      }
    });

    test('the depth is counted outside strings, and the scan stops past the '
        'bound', () {
      expect(nestsDeeperThan('[[["[[[[[[["]]]', 3), isFalse);
      expect(nestsDeeperThan('[[[[]]]]', 3), isTrue);
      expect(nestsDeeperThan('{"a":{"b":{}}}', 3), isFalse);
      expect(nestsDeeperThan('[' * 1000000, 64), isTrue);
    });
  });

  test('no number of a limit, a rule, a duration, a formula or a count of '
      'cells of a content sheet is written in lib/data/format', () {
    // The numbers are read from the lines of docs/content that give a
    // limit, a rule between two answers, a duration, a general rule, a
    // formula or the numbers of cells (a number written ".18" is looked for
    // as "0.18" too):
    // the quoted printed words, and the decisions once their `? (Qn)` are
    // removed. A whole number below 10 is looked for only as an example of
    // a message ("such as 3", "3" between quotes): such numbers are counts
    // and indexes everywhere in the code.
    final number = RegExp(r'[0-9]*\.?[0-9]+');
    final numbers = <String>{};
    for (final sheet in Directory(
      'docs/content',
    ).listSync().whereType<File>()) {
      final name = sheet.uri.pathSegments.last;
      if (!name.endsWith('.md') ||
          name == 'FORMAT.md' ||
          name == 'VALIDATIONS.md') {
        continue;
      }
      for (final line in sheet.readAsLinesSync()) {
        final m = RegExp(
          r'^\s*- (Printed limit|Printed duration|Limit|Limit V\d+|Duration|'
          r'Value|Formula|Cells allowed|Cells by default|Rule): (.*)$',
        ).firstMatch(line);
        if (m == null) continue;
        final printed = m[1]!.startsWith('Printed');
        final value = m[2]!;
        var part = printed
            ? (value.contains('"') ? value.substring(value.indexOf('"')) : '')
            : value.replaceAll(RegExp(r'\? \(Q\d+\)'), '');
        // A rule names two values or columns: their identifiers are not
        // numbers of the sheet.
        if (m[1] == 'Rule') part = part.replaceAll(RegExp(r'\b[VC]\d+\b'), '');
        for (final n in number.allMatches(part)) {
          numbers.add(n[0]!);
          // ".18" is also written "0.18" (REQUIREMENTS.md writes it so).
          if (n[0]!.startsWith('.')) numbers.add('0${n[0]}');
        }
      }
    }
    expect(numbers, isNotEmpty);
    final code = Directory('lib/data/format')
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => (f.path, f.readAsStringSync()));
    for (final n in numbers) {
      final small = !n.contains('.') && int.parse(n) < 10;
      final token = small
          ? RegExp(
              r'(such as |")'
              '$n'
              r'(?![0-9]|\.[0-9])',
            )
          : RegExp('(?<![0-9.])${RegExp.escape(n)}(?![0-9])');
      for (final (path, text) in code) {
        expect(
          token.hasMatch(text),
          isFalse,
          reason:
              '$n in $path: when a number of a sheet meets the digits of an '
              'example or of a comment, reword that example or comment; never '
              'add the number to an exception',
        );
      }
    }
  });
}
