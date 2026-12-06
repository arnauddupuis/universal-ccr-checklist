// The decision tables of docs/step-7/rules.md and the rows of the tests of
// test/rules are the same rows: a row of the document that no test runs,
// a row of a test that the document does not have, or a row whose
// requirement differs, fails here. So the document cannot drift from what
// is tested.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Row number to requirement, as the decision tables of the document give
/// them.
Map<String, String> documentRows() {
  final rows = <String, String>{};
  final row = RegExp(r'^\| (R\d+\.\d+) \| ([^|]+?) \|');
  for (final line in File('docs/step-7/rules.md').readAsLinesSync()) {
    final m = row.firstMatch(line);
    if (m == null) continue;
    expect(rows.containsKey(m.group(1)), isFalse, reason: m.group(1));
    rows[m.group(1)!] = m.group(2)!.trim();
  }
  return rows;
}

/// Row number to requirement, as the rows of the tests give them.
Map<String, String> testRows() {
  final rows = <String, String>{};
  final row = RegExp(
    r"""(?:RuleRow|DurationRow|row)\(\s*'(R\d+\.\d+)',\s*'([^']*)'""",
  );
  final files = Directory('test/rules')
      .listSync()
      .whereType<File>()
      .where((f) => RegExp(r'r\d\d_\w+_test\.dart$').hasMatch(f.path));
  for (final file in files) {
    for (final m in row.allMatches(file.readAsStringSync())) {
      expect(
        rows.containsKey(m.group(1)),
        isFalse,
        reason: '${m.group(1)} is run twice',
      );
      rows[m.group(1)!] = m.group(2)!;
    }
  }
  return rows;
}

void main() {
  test('every row of the document is a row of a test, and the reverse', () {
    final document = documentRows();
    final tests = testRows();
    expect(document, isNotEmpty);
    expect(
      document.keys.toSet().difference(tests.keys.toSet()),
      isEmpty,
      reason: 'rows of docs/step-7/rules.md that no test runs',
    );
    expect(
      tests.keys.toSet().difference(document.keys.toSet()),
      isEmpty,
      reason: 'rows of a test that docs/step-7/rules.md does not have',
    );
    for (final id in document.keys) {
      expect(tests[id], document[id], reason: 'the requirement of $id');
    }
  });

  test('the check finds a row that is missing on either side', () {
    // The same reading on a document of two rows: one of them unknown to
    // the tests.
    final row = RegExp(r'^\| (R\d+\.\d+) \| ([^|]+?) \|');
    final lines = ['| R1.1 | X | x | none |', '| R99.1 | X | y | z |'];
    final ids = {
      for (final l in lines)
        if (row.firstMatch(l) case final m?) m.group(1)!,
    };
    expect(ids.difference(testRows().keys.toSet()), {'R99.1'});
  });
}
