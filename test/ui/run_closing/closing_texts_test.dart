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

// The texts of docs/content/app-texts.md that the closing screens show
// outside the rows (TX4 to TX7, TX14 to TX19) are keys of the five files of
// lib/l10n; their English is, word for word, the text of the same
// identifier in the shipped application texts file
// (assets/checklists/app-texts.json, generated from the sheet by
// tools/check.sh), so that the two never drift apart (the pattern of
// test/startup/draft_notice_test.dart). Each test names the TX and its
// "Shown" line.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The English of each text of the shipped application texts file, by its
/// identifier.
Map<String, String> _shipped() {
  final file = jsonDecode(
    File('assets/checklists/app-texts.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final out = <String, String>{};
  for (final entry in file['texts']! as List<Object?>) {
    final text = entry! as Map<String, Object?>;
    final words = text['text']! as Map<String, Object?>;
    out[text['id']! as String] = words['en']! as String;
  }
  return out;
}

/// The English file of the application, as written.
Map<String, Object?> _arb() =>
    jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
        as Map<String, Object?>;

/// Each key, its text, and the "Shown" line of its text on the sheet.
final List<(String, String, String, String)> _texts = [
  (
    'closingQuestion',
    'TX4',
    _en.closingQuestion,
    'Shown: the final question, before the checklist is marked as completed '
        '(REQUIREMENTS.md, line 171); written on the big button at the end of '
        'the checklist (Q19, Q24)',
  ),
  (
    'closingBubbleCheck',
    'TX5',
    _en.closingBubbleCheck,
    'Shown: the first of the two closing lines, shown for every CCR when a '
        'checklist run in the application is completed (REQUIREMENTS.md, '
        'line 172; Q11); not after an abort (REQUIREMENTS.md, line 173)',
  ),
  (
    'closingKnowYourPo2',
    'TX6',
    _en.closingKnowYourPo2,
    'Shown: the second of the two closing lines, shown for every CCR when a '
        'checklist run in the application is completed (REQUIREMENTS.md, '
        'line 172; Q11); not after an abort (REQUIREMENTS.md, line 173)',
  ),
  (
    'closingAbortedOutcome',
    'TX7',
    _en.closingAbortedOutcome,
    'Shown: the name of the outcome (REQUIREMENTS.md, line 173); a button of '
        'the final confirmation, under its list, with the same big button '
        '(TX4) (Q24); offered first when the checklist has a critical warning',
  ),
  (
    'closingAbortAction',
    'TX14',
    _en.closingAbortAction,
    'Shown: the control that aborts a checklist, reachable during the whole '
        'checklist (Q18)',
  ),
  (
    'closingAbortTitle',
    'TX15',
    _en.closingAbortTitle,
    'Shown: the title of the second confirmation of the control that aborts '
        '(TX14) (Q18, and REQUIREMENTS.md, line 173); also opened by the '
        'button "Aborted / Do not dive" of the final confirmation (TX7) (Q23)',
  ),
  (
    'closingAbortLine',
    'TX16',
    _en.closingAbortLine,
    'Shown: a line of the second confirmation of the control that aborts, '
        'with its title (TX15) (Q18)',
  ),
  (
    'closingAbortReason',
    'TX17',
    _en.closingAbortReason,
    'Shown: the reason field of the second confirmation of the control that '
        'aborts (Q18); also on the screen opened by the button "Aborted / Do '
        'not dive" of the final confirmation (TX7) (Q23); the reason is '
        'optional (REQUIREMENTS.md, line 173)',
  ),
  (
    'closingAbortConfirm',
    'TX18',
    _en.closingAbortConfirm,
    'Shown: one of the two buttons of the second confirmation of the control '
        'that aborts (Q18); by its words, the button that aborts',
  ),
  (
    'closingAbortBack',
    'TX19',
    _en.closingAbortBack,
    'Shown: one of the two buttons of the second confirmation of the control '
        'that aborts (Q18); by its words, the button that goes back to the '
        'checklist',
  ),
];

/// The "Shown" line of the section "### Text [tx]" of the sheet [sheet],
/// without its leading "- ".
String _shownLine(String sheet, String tx) {
  final lines = sheet.split('\n');
  final at = lines.indexOf('### Text $tx');
  expect(at, isNot(-1), reason: 'the section of $tx on the sheet');
  for (final line in lines.skip(at + 1)) {
    if (line.startsWith('### ')) break;
    if (line.startsWith('- Shown: ')) return line.substring(2);
  }
  fail('no "Shown" line in the section of $tx');
}

void main() {
  final shipped = _shipped();
  final arb = _arb();
  final sheet = File('docs/content/app-texts.md').readAsStringSync();
  for (final (key, tx, english, shown) in _texts) {
    test('the English of $key is the text $tx of the shipped application '
        'texts file, word for word ($tx, "$shown")', () {
      final text = shipped['app-texts.$tx'];
      expect(text, isNotNull, reason: tx);
      expect(arb[key], text);
      expect(english, text);
      // The "Shown" line quoted here is, whole, in the "Shown" line of the
      // section of the same text on the sheet (the review of task C,
      // domain, "Should" 3: characters 7 to 60 alone let a clause drop).
      expect(_shownLine(sheet, tx), contains(shown));
    });
  }

  test('decision D67 (c): one outcome, one name: the history '
      '(historyOutcomeAborted) and the closing (closingAbortedOutcome) say the '
      'same draft of TX7 in each of the five languages', () {
    for (final code in ['en', 'fr', 'es', 'de', 'pl']) {
      final texts = lookupAppLocalizations(Locale(code));
      expect(
        texts.historyOutcomeAborted,
        texts.closingAbortedOutcome,
        reason: code,
      );
    }
  });

  test(
    'in German, a checklist already closed is never said "completed" '
    'when it was aborted: closingAlreadyClosed does not use the word of '
    'Completed (wave-3-review-c-domain.md, "Should" 5; task K4, item 22)',
    () {
      final de = lookupAppLocalizations(const Locale('de'));
      final completed = de.historyOutcomeCompleted.toLowerCase();
      expect(completed, de.closingCompletedOutcome.toLowerCase());
      final said = de.closingAlreadyClosed(de.closingAbortedOutcome);
      expect(said, contains(de.closingAbortedOutcome));
      expect(
        said.replaceAll(de.closingAbortedOutcome, '').toLowerCase(),
        isNot(contains(completed)),
      );
    },
  );

  test('every closing text of the sheet is in the five languages', () {
    for (final code in ['en', 'fr', 'es', 'de', 'pl']) {
      final texts = lookupAppLocalizations(Locale(code));
      expect(texts.closingQuestion, isNotEmpty, reason: code);
      expect(texts.closingAbortTitle, isNotEmpty, reason: code);
      if (code != 'en') {
        expect(texts.closingQuestion, isNot(_en.closingQuestion));
      }
    }
  });
}
