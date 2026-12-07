// The translation files hold each key once. `flutter gen-l10n` reads them
// with a JSON parser that keeps the last of two equal keys without a word,
// and tools/check.sh compares the sets of keys only, so a key written twice
// by two tasks that add their texts at the same time (decision D44 (a): each
// task after its own anchor) would lose one text silently. No requirement of
// REQUIREMENTS.md is proven here.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/json_duplicate_keys.dart';

void main() {
  final files =
      Directory('lib/l10n')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.arb'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('there are the five translation files', () {
    expect(files, hasLength(5));
  });

  for (final file in files) {
    test('${file.uri.pathSegments.last}: no key is written twice', () {
      expect(findDuplicateKeys(file.readAsStringSync()), isEmpty);
    });
  }

  test('a key written twice is found (the check can fail)', () {
    // TEST FIXTURE: an invented translation file with a key twice.
    const text =
        '{"fixtureKey": "one", "@fixtureKey": {}, "fixtureKey": "two"}';
    expect(findDuplicateKeys(text), isNotEmpty);
  });
}
