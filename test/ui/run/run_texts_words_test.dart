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

// Two words of the texts of the run screen (task K2 of the trip build,
// items 18 and 19), read from the five .arb files:
// - Polish says "ogniwo" for a cell in every key of the run screen, as in
//   every earlier Polish key (docs/step-7/reviews/m5/
//   wave-2-review-s-domain.md, "Should" 5), never "cela";
// - the sentence of a position with no cell at the date of the checklist
//   says that THIS VERSION cannot record the value, in the five languages:
//   REQUIREMENTS.md line 170 says "If no cell is recorded for that date,
//   the value is recorded and the cells are created on demand", which this
//   version leaves out (decision D61 (k); wave-2-review-s-domain.md,
//   "Should" 1).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

/// "cela" and its forms (cela, celi, celę, celą, cele, cel, celach,
/// celami, celom), as a whole word.
final RegExp _cela = RegExp(
  r'(^|[^\p{L}])cel(a|i|ę|ą|e|ach|ami|om)?($|[^\p{L}])',
  caseSensitive: false,
  unicode: true,
);

void main() {
  test('Polish: no key of the run screen says "cela" for a cell; the keys '
      'that name a cell say "ogniwo"', () {
    final pl = _arb('pl');
    final run = {
      for (final MapEntry(:key, :value) in pl.entries)
        if (key.startsWith('run') && value is String) key: value,
    };
    expect(run, isNotEmpty);
    expect([
      for (final MapEntry(:key, :value) in run.entries)
        if (_cela.hasMatch(value)) key,
    ], isEmpty);
    for (final key in [
      'runCellValue',
      'runCellNone',
      'runCellSeveral',
      'runCellTakesNoValue',
      'runCellAge',
      'runCellAgeNotCounted',
      'runCellAgeNoDate',
    ]) {
      expect(run[key]!.toLowerCase(), contains('ogniw'), reason: key);
    }
  });

  test('the check sees "cela" in its forms', () {
    for (final text in ['Cela 1: x', 'dla tej celi', 'kilka cel;', 'celę']) {
      expect(_cela.hasMatch(text), isTrue, reason: text);
    }
    expect(_cela.hasMatch('Ogniwo 1, celowo'), isFalse);
  });

  test('a position with no cell at the date of the checklist: the sentence '
      'says that this version of the application cannot record the value, '
      'in the five languages, with the words each language uses for "this '
      'version of the application" in its other sentences of what this '
      'version leaves out (runCannotBeTyped)', () {
    // The words of each language for "this version of the application",
    // as runCannotBeTyped writes them (decision D61 (k)).
    const version = {
      'en': 'version of the application',
      'fr': "version de l'application",
      'es': 'versión de la aplicación',
      'de': 'Version der Anwendung',
      'pl': 'wersji aplikacji',
    };
    for (final MapEntry(key: language, value: words) in version.entries) {
      final arb = _arb(language);
      expect(arb['runCannotBeTyped'] as String, contains(words));
      expect(
        (arb['runCellNone'] as String).toLowerCase(),
        contains(language == 'pl' ? 'wersja aplikacji' : words.toLowerCase()),
        reason: language,
      );
    }
  });
}
