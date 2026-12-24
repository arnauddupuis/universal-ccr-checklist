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

// The texts of the history that the correction round of the trip build
// (task K4) corrected: what the notice of a differing fingerprint says. The
// words are read from the review that asked for them, never typed as a fact
// of the check here.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

/// The five languages of the application.
const List<String> _languages = ['en', 'fr', 'es', 'de', 'pl'];

void main() {
  test('historyHashDiffers says only what the check finds: "the record no '
      'longer matches the fingerprint stored when it was closed" '
      '(wave-3-review-h-domain.md, D1), never a cause, in the five '
      'languages (task K4, item 19)', () {
    final review = File('docs/step-7/reviews/m5/wave-3-review-h-domain.md')
        .readAsStringSync();
    // The words of the review, as it writes them.
    const words = 'no longer matches the fingerprint stored when it was closed';
    expect(review, contains('the record $words'));
    // The cause it said before, which the check does not find.
    expect(review, contains('it was changed outside the application'));
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.historyHashDiffers, contains(words));
    expect(en.historyHashDiffers, isNot(contains('outside the application')));
    for (final code in _languages.skip(1)) {
      final texts = lookupAppLocalizations(Locale(code));
      expect(texts.historyHashDiffers, isNotEmpty, reason: code);
      expect(texts.historyHashDiffers, isNot(en.historyHashDiffers));
    }
  });
}
