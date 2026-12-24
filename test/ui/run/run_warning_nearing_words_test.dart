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

// The bare sentence of a warning of a run whose cause is a cell that nears
// an age limit (decision D101 (b), round K13b; round-k13-review.md, "Should
// be corrected" 2): a warning of a run, in progress or recorded, carries
// neither the kind of the cell nor the origin of its limit, so its sentence
// stays the neutral one, "Nearing an age limit.", in the five languages,
// and never the "end of life" words, which are said only of a galvanic cell
// and its limit from installation (decision D100 (c): REQUIREMENTS.md line
// 145, "The date of installation drives the end of life"; line 179, "It
// applies to the three age limits (installation, manufacture, solid
// state).").
//
// Both texts are read from the translation files: none is typed here.
// TEST FIXTURE, INVENTED: the warning (its level, its place, its limit).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/run_view.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/run_texts.dart'
    show warningSentence;

import 'run_fixtures.dart' show fixtureWarning;

/// CHK-45, REQUIREMENTS.md line 179.
const String _chk45 =
    'CHK-45, REQUIREMENTS.md line 179: "It applies to the three age limits '
    '(installation, manufacture, solid state)."';

/// [words] without the full stop at its end, if it has one: a full stop
/// inside the words stays (the review of K13b, "Should be corrected" 3:
/// `replaceAll('.', '')` took out every full stop).
String _withoutFinalStop(String words) =>
    words.endsWith('.') ? words.substring(0, words.length - 1) : words;

void main() {
  test('only a full stop at the END of the words is taken out, not one '
      'inside them (TEST FIXTURES, INVENTED: the words)', () {
    expect(_withoutFinalStop('Fixture a.b words.'), 'Fixture a.b words');
    expect(_withoutFinalStop('Fixture a.b words'), 'Fixture a.b words');
    expect(_withoutFinalStop('Fixture words..'), 'Fixture words.');
  });

  for (final locale in AppLocalizations.supportedLocales) {
    final code = locale.languageCode;
    testWidgets('$code: $_chk45 The sentence of a warning of a run about a '
        'cell that nears an age limit is the neutral one '
        '(cellAgeNearingLimitNoLimit), never the "end of life" words '
        '(cellAgeNearingNoLimit), decision D101 (b)', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        Localizations(
          locale: locale,
          delegates: AppLocalizations.localizationsDelegates,
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      final texts = AppLocalizations.of(context);
      expect(texts.localeName, startsWith(code));
      final endOfLife = _withoutFinalStop(texts.cellAgeNearingNoLimit);
      expect(endOfLife.trim(), isNotEmpty);
      for (final level in WarningLevel.values) {
        final sentence = warningSentence(
          context,
          fixtureWarning(level, cause: WarningCause.cellAgeNearing),
        );
        expect(sentence, texts.cellAgeNearingLimitNoLimit, reason: '$level');
        expect(sentence, isNot(contains(endOfLife)), reason: '$level');
      }
    });
  }
}
