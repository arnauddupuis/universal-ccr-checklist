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

// The drafts of the translations, as the review of part b of the second wave
// asked (start-up R4): the French typography of the older keys kept by the
// newer ones, and the note "to be reviewed by independent agents" (plan, gate
// 1, "Translations") on every German, Spanish and Polish text that an agent
// translated. These tests read the translation files, not the texts: they
// hold whatever the words become.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _arb(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, Object?>;

void main() {
  test('French: a colon follows a non-breaking space, never a plain one, and '
      "every apostrophe is the one of the older keys, '", () {
    final texts = {
      for (final MapEntry(:key, :value) in _arb('fr').entries)
        if (!key.startsWith('@')) key: value! as String,
    };
    expect(texts, isNotEmpty);
    for (final MapEntry(:key, :value) in texts.entries) {
      expect(value, isNot(contains(' :')), reason: key);
      expect(value, isNot(contains('’')), reason: key);
      if (value.contains(':')) {
        expect(value, contains(' :'), reason: key);
      }
    }
    expect(texts.values.where((t) => t.contains(' :')), isNotEmpty);
  });

  for (final language in ['de', 'es', 'pl']) {
    test('$language: every text that the implementing agent translated says '
        'that it is to be reviewed by independent agents', () {
      final descriptions = [
        for (final MapEntry(:key, :value) in _arb(language).entries)
          if (key.startsWith('@') && key != '@@locale')
            (key, (value! as Map<String, Object?>)['description'] as String),
      ];
      final translated = [
        for (final (key, d) in descriptions)
          if (d.contains('made by the implementing agent')) (key, d),
      ];
      expect(translated, isNotEmpty);
      for (final (key, d) in translated) {
        expect(
          d,
          contains('to be reviewed by independent agents'),
          reason: key,
        );
      }
    });
  }
}
