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

// The decision tables of docs/step-7/rules.md and the rows of the tests of
// test/rules are the same rows. This test runs every table itself (each
// file of a table is imported below, and its main called), records each row
// as it RUNS, and then compares, row by row, what ran with the document:
// - a row of the document that did not run (commented out, moved into a
//   list that is never run, or never written) fails;
// - a row that ran and that the document does not have fails;
// - each row that ran holds a copy of its line of the document, word for
//   word: a change of the input, of the expected output or of the
//   requirement written in the document alone fails;
// - the last column of the line, "Result", holds the result that the test
//   expects, as the test writes it: the expected output of the document is
//   the one that ran.
// So the document cannot drift from what is tested.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'r01_bound_test.dart' as r01;
import 'r02_tolerance_test.dart' as r02;
import 'r03_levels_test.dart' as r03;
import 'r04_cell_types_test.dart' as r04;
import 'r05_undecided_test.dart' as r05;
import 'r06_hardware_test.dart' as r06;
import 'r07_cell_age_test.dart' as r07;
import 'r08_linearity_test.dart' as r08;
import 'r09_answer_rules_test.dart' as r09;
import 'r10_failed_step_test.dart' as r10;
import 'r11_durations_test.dart' as r11;
import 'r12_confirm_and_record_test.dart' as r12;
import 'r13_age_dates_test.dart' as r13;
import 'r14_column_limits_test.dart' as r14;
import 'support/trial.dart';

/// The files of the tables, each with its main: every file of test/rules
/// whose name is that of a table must be here.
final tables = <String, void Function()>{
  'r01_bound_test.dart': r01.main,
  'r02_tolerance_test.dart': r02.main,
  'r03_levels_test.dart': r03.main,
  'r04_cell_types_test.dart': r04.main,
  'r05_undecided_test.dart': r05.main,
  'r06_hardware_test.dart': r06.main,
  'r07_cell_age_test.dart': r07.main,
  'r08_linearity_test.dart': r08.main,
  'r09_answer_rules_test.dart': r09.main,
  'r10_failed_step_test.dart': r10.main,
  'r11_durations_test.dart': r11.main,
  'r12_confirm_and_record_test.dart': r12.main,
  'r13_age_dates_test.dart': r13.main,
  'r14_column_limits_test.dart': r14.main,
};

final _rowLine = RegExp(r'^\| (R\d+\.\d+) \| ([^|]+?) \|');

/// The rows of the decision tables of [lines]: number to line.
Map<String, String> documentRows(List<String> lines) {
  final rows = <String, String>{};
  for (final line in lines) {
    final m = _rowLine.firstMatch(line);
    if (m == null) continue;
    expect(rows.containsKey(m.group(1)), isFalse, reason: m.group(1));
    rows[m.group(1)!] = line;
  }
  return rows;
}

/// The cells of a row of a Markdown table.
List<String> cellsOf(String line) {
  final inner = line.trim();
  return inner
      .substring(1, inner.length - 1)
      .split('|')
      .map((c) => c.trim())
      .toList();
}

/// The result that the last cell of a row writes: each entry between
/// backquotes; "none" for no entry.
List<String> resultOf(String line) {
  final cell = cellsOf(line).last;
  final entries = [
    for (final m in RegExp('`([^`]*)`').allMatches(cell)) m.group(1)!,
  ];
  if (entries.isEmpty) expect(cell, 'none', reason: line);
  return entries;
}

/// What is wrong between the rows that ran, [ran], and the rows of the
/// document, [document]: an empty list when they are the same rows.
List<String> differences(List<RanRow> ran, Map<String, String> document) {
  final out = <String>[];
  final byId = <String, RanRow>{};
  for (final r in ran) {
    if (byId.containsKey(r.id)) out.add('${r.id} ran twice');
    byId[r.id] = r;
  }
  for (final id in document.keys) {
    if (!byId.containsKey(id)) out.add('$id of the document did not run');
  }
  for (final r in byId.values) {
    final line = document[r.id];
    if (line == null) {
      out.add('${r.id} ran and is not in the document');
      continue;
    }
    if (r.line != line) {
      out.add(
        '${r.id}: the document says\n  $line\nthe test holds\n  ${r.line}',
      );
      continue;
    }
    if (cellsOf(line)[1] != r.requirement) {
      out.add('${r.id}: the requirement of the test is ${r.requirement}');
    }
    if (resultOf(line).join('\n') != r.expected.join('\n')) {
      out.add(
        '${r.id}: the document expects ${resultOf(line)}, the test '
        '${r.expected}',
      );
    }
  }
  return out;
}

void main() {
  for (final MapEntry(:key, :value) in tables.entries) {
    group(key, value);
  }

  test('every table file of test/rules is run here', () {
    final files = {
      for (final f in Directory('test/rules').listSync().whereType<File>())
        if (RegExp(r'/r\d\d_\w+_test\.dart$').hasMatch(f.path))
          f.uri.pathSegments.last,
    };
    expect(files, tables.keys.toSet());
  });

  test('the rows that ran are the rows of the document, each with its line, '
      'its requirement and its expected result', () {
    final document = documentRows(
      File('docs/step-7/rules.md').readAsLinesSync(),
    );
    expect(document, isNotEmpty);
    expect(ranRows, isNotEmpty);
    expect(differences(ranRows, document), isEmpty);
  });

  group('the comparison finds', () {
    const line = '| R1.1 | X | an input | `a` `b` |';
    const ran = RanRow('R1.1', 'X', line, ['a', 'b']);
    test('nothing when the two sides agree', () {
      expect(differences([ran], {'R1.1': line}), isEmpty);
    });
    test('a row of the document that did not run', () {
      expect(differences([], {'R1.1': line}), hasLength(1));
    });
    test('a row that ran twice', () {
      expect(differences([ran, ran], {'R1.1': line}), isNotEmpty);
    });
    test('a row that ran and the document does not have', () {
      expect(differences([ran], {}), hasLength(1));
    });
    test('an input changed in the document alone', () {
      expect(
        differences([ran], {'R1.1': '| R1.1 | X | another input | `a` `b` |'}),
        hasLength(1),
      );
    });
    test('an expected result changed in the test alone', () {
      expect(
        differences(
          [
            const RanRow('R1.1', 'X', line, ['a', 'c']),
          ],
          {'R1.1': line},
        ),
        hasLength(1),
      );
    });
    test('a requirement of the test that the line does not give', () {
      expect(
        differences(
          [
            const RanRow('R1.1', 'Y', line, ['a', 'b']),
          ],
          {'R1.1': line},
        ),
        hasLength(1),
      );
    });
  });
}
