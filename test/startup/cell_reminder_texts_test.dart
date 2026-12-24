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

// The words of a reminder of the age of a cell (lib/startup/
// cell_reminder_texts.dart; decision D59 (d)), in the five languages: each
// is one text of the translation files with its placeholders, filled with
// what the facts of the reminder give. No word is typed here: every
// expected text is built from the generated translation files. TEST
// FIXTURES, INVENTED: the facts of the reminders (unit, position, keys,
// days, level).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show Quantity, WarningLevel;
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/reminders/cell_reminders.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart' show WaitsFor;
import 'package:universal_ccr_checklist/startup/cell_reminder_texts.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart'
    show levelWord;

/// Test fixture: the facts of an invented reminder.
CellReminderFacts _facts({
  Quantity quantity = Quantity.ageFromInstallation,
  AgeDay reached = const AgeDayGiven(null),
  WarningLevel level = WarningLevel.info,
  bool atLeast = false,
  bool edited = false,
}) => CellReminderFacts(
  unitId: 4,
  unitName: 'Invented unit',
  cellId: 9,
  position: 2,
  typeKey: 'invented.CT1',
  levelKey: 'invented.LV1',
  quantity: quantity,
  day: CalendarDate(2031, 3, 4),
  level: level,
  levelMayBeHigher: [if (atLeast) const WaitsFor('invented.Q1')],
  limitDate: CalendarDate(2031, 4, 4),
  reachedFrom: reached,
  editedByUser: edited,
);

void main() {
  // Test fixture: the day a limit is reached.
  final reachedDay = CalendarDate(2031, 4, 4);
  final reached = AgeDayGiven(reachedDay);
  const notDecided = AgeDayNotDecided(WaitsFor('invented.Q2'));

  for (final locale in AppLocalizations.supportedLocales) {
    final t = lookupAppLocalizations(locale);
    final words = CellReminderTextsOf(t);
    final code = locale.languageCode;

    test('$code: the channel is named and described by the translation '
        'files', () {
      expect(words.channelName, t.reminderChannelName);
      expect(words.channelDescription, t.reminderChannelDescription);
      expect(words.channelName, isNotEmpty);
      expect(words.channelDescription, isNotEmpty);
    });

    test('$code: the title gives the unit as the diver typed it and the '
        'position of the cell', () {
      expect(words.title(_facts()), t.reminderTitle('Invented unit', 2));
      expect(words.title(_facts()), contains('Invented unit'));
      expect(words.title(_facts()), contains('2'));
      // One title for every age limit, from the installation date or from
      // the manufacture date (decision D62 (c)).
      expect(
        words.title(_facts(quantity: Quantity.ageFromManufacture)),
        words.title(_facts()),
      );
    });

    test('$code: the mark of an edited limit says that the LIMIT was edited '
        'by the diver, in the words of the screens of the dates of a cell '
        '(decisions D44 (h), D62 (c))', () {
      final mark = t.reminderEditedLine('').trim();
      expect(mark, isNotEmpty);
      expect(t.cellDatesFromInstallationEdited, endsWith(mark));
      expect(t.cellDatesFromManufactureEdited, endsWith(mark));
    });

    test('$code: the text gives the word of the level, which age limit, and '
        'the day it is reached, as one text of each (decision D59 (d))', () {
      for (final level in WarningLevel.values) {
        expect(
          words.body(_facts(reached: reached, level: level)),
          t.warningLine(
            levelWord(t, level),
            t.reminderNearingInstallation(reachedDay.format()),
          ),
          reason: level.name,
        );
      }
      expect(
        words.body(
          _facts(quantity: Quantity.ageFromManufacture, reached: reached),
        ),
        t.warningLine(
          t.warningLevelInfo,
          t.reminderNearingManufacture(reachedDay.format()),
        ),
      );
      expect(
        words.body(_facts(reached: reached)),
        contains(reachedDay.format()),
      );
    });

    test('$code: a day that the sheet left open, or that is never reached, '
        'gives the sentence without a day', () {
      for (final day in <AgeDay>[notDecided, const AgeDayGiven(null)]) {
        expect(
          words.body(_facts(reached: day)),
          t.warningLine(
            t.warningLevelInfo,
            t.reminderNearingInstallationNoDate,
          ),
        );
        expect(
          words.body(
            _facts(quantity: Quantity.ageFromManufacture, reached: day),
          ),
          t.warningLine(t.warningLevelInfo, t.reminderNearingManufactureNoDate),
        );
      }
    });

    test('$code: a level that means "at least" is said so, as on the home '
        'screen (decision D37 (c))', () {
      expect(
        words.body(_facts(reached: reached, atLeast: true)),
        t.warningAtLeastLine(
          t.warningLevelInfo,
          t.reminderNearingInstallation(reachedDay.format()),
        ),
      );
    });

    test('$code: a limit that the diver edited is marked after the sentence, '
        'by one text with its placeholder', () {
      expect(
        words.body(_facts(reached: reached, edited: true)),
        t.warningLine(
          t.warningLevelInfo,
          t.reminderEditedLine(
            t.reminderNearingInstallation(reachedDay.format()),
          ),
        ),
      );
      expect(
        words.body(_facts(reached: notDecided, edited: true)),
        t.warningLine(
          t.warningLevelInfo,
          t.reminderEditedLine(t.reminderNearingInstallationNoDate),
        ),
      );
    });
  }

  test('the five languages give five different titles and texts: each is '
      'its own translation', () {
    final titles = {
      for (final l in AppLocalizations.supportedLocales)
        CellReminderTextsOf(lookupAppLocalizations(l)).title(_facts()),
    };
    final bodies = {
      for (final l in AppLocalizations.supportedLocales)
        CellReminderTextsOf(lookupAppLocalizations(l))
            .body(_facts(reached: reached, edited: true)),
    };
    expect(titles, hasLength(AppLocalizations.supportedLocales.length));
    expect(bodies, hasLength(AppLocalizations.supportedLocales.length));
    expect(
      CellReminderTextsOf(lookupAppLocalizations(const Locale('fr'))).texts,
      isA<AppLocalizations>(),
    );
  });

  test('the adapter writes no text of its own: no string literal and no '
      'interpolation outside its comments and imports, so that a sentence is '
      'never two texts joined in the code (decision D56 (h))', () {
    final code = [
      for (final line in File(
        'lib/startup/cell_reminder_texts.dart',
      ).readAsLinesSync())
        if (!line.trimLeft().startsWith('//') &&
            !line.trimLeft().startsWith('import '))
          line,
    ].join('\n');
    expect(code, isNot(contains("'")));
    expect(code, isNot(contains('"')));
    expect(code, isNot(contains(r'$')));
    expect(code, isNot(contains(' + ')));
  });
}
