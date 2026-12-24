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

// The failure text of the start ("Nothing was deleted.") is a draft: in every
// translation file its description says what the sentence means and where
// its final words are written (review of the correction round of part b,
// start-up C). The test reads the descriptions, not the texts.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['en', 'fr', 'de', 'es', 'pl']) {
    test('$language: the description of the failure text says that the '
        "diver's units and records are not deleted, and that the text is a "
        "draft for the sheet of the application's texts", () {
      final arb = jsonDecode(
        File('lib/l10n/app_$language.arb').readAsStringSync(),
      ) as Map<String, Object?>;
      final description =
          (arb['@dataFailureText']! as Map<String, Object?>)['description']!
              as String;
      expect(
        description,
        contains(
          "the diver's units and records (their cells, runs and "
          'values) are not deleted',
        ),
      );
      expect(
        description,
        contains(
          "a draft for the sheet of the application's texts "
          '(docs/content/app-texts.md)',
        ),
      );
    });
  }
}
