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
}
