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

// The texts of a start and of a checklist in progress that the correction
// round of the trip build (task K4) corrected. The words are read from the
// review or the report that asked for them, never typed as a fact here.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

/// The five languages of the application.
const List<String> _languages = ['en', 'fr', 'es', 'de', 'pl'];

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The text of [path], a document of the repository.
String _doc(String path) => File(path).readAsStringSync();

void main() {
  test('runStartRefusedCells says "installed on the date of the checklist", '
      'the suggestion of wave-3-review-e-domain.md, "Should" 1, never "on its '
      'date" (task K4, item 20)', () {
    final review = _doc('docs/step-7/reviews/m5/wave-3-review-e-domain.md');
    // The reviewer's suggestion, as it writes it.
    const suggested =
        'holds exactly one cell installed on the date of the checklist: '
        'enter or correct the cells first.';
    expect(review, contains('...$suggested'));
    expect(review, contains('installed on its date'));
    final sentence = _en.runStartRefusedCells('{date}', '{positions}');
    expect(sentence, endsWith(suggested));
    expect(sentence, isNot(contains('on its date')));
    for (final code in _languages.skip(1)) {
      final texts = lookupAppLocalizations(Locale(code));
      final said = texts.runStartRefusedCells('{date}', '{positions}');
      expect(said, contains('{date}'), reason: code);
      expect(said, contains('{positions}'), reason: code);
    }
  });

  test('unitInProgressNotice and refusalRunInProgress name the three ways '
      'to end a checklist, completed, aborted or cancelled, in the English '
      'of wave-3-report-e.md, "Changes I need" 1 and 2, word for word (task '
      'K4, item 21)', () {
    final report = _doc('docs/step-7/reviews/m5/wave-3-report-e.md');
    String asked(String key) {
      final line = report
          .split('\n')
          .singleWhere((l) => l.contains('`lib/l10n/app_en.arb`, `$key`'));
      return RegExp(r': "(.*)"$').firstMatch(line)!.group(1)!;
    }

    expect(_en.unitInProgressNotice, asked('unitInProgressNotice'));
    expect(_en.refusalRunInProgress, asked('refusalRunInProgress'));
  });

  test('in German, the word of "cancelled" in unitInProgressNotice and '
      'refusalRunInProgress is not the word of "aborted" (wave-3-review-e-'
      'domain.md, "Remarks" 5; task K4, item 21)', () {
    final de = lookupAppLocalizations(const Locale('de'));
    // The German word of "aborted", as the closing says it (TX7 and its
    // action), and of "cancelled", as the cancel of a run says it.
    final aborted = de.closingAborted.split(' ').last.replaceAll('.', '');
    final cancelled = de.closingCancelConfirm.split(' ').last;
    expect(aborted, isNotEmpty);
    expect(cancelled, isNot(aborted));
    // The notice says "aborted" once, and "cancelled" by the participle of
    // the word of the cancel; the refusal says cancel by that word.
    expect(RegExp(aborted).allMatches(de.unitInProgressNotice), hasLength(1));
    expect(de.unitInProgressNotice, contains('verworfen'));
    expect(de.refusalRunInProgress, contains(cancelled));
  });
}
