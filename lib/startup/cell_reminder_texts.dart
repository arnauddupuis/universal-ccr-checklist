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

import '../data/format/format_model.dart' show Quantity;
import '../l10n/app_localizations.dart';
import '../reminders/cell_reminders.dart';
import '../rules/cell_age.dart' show AgeDayGiven;
import '../ui/common/notice_box.dart' show levelWord;

/// The words of the reminders of the age of the cells, from the translation
/// files of one language ([texts]): what `CellReminderScheduler` asks at
/// each pass, in the language shown at that moment (decision D40 (l):
/// "Everything is scheduled again at each start, in the language of that
/// moment"). The scheduler itself holds no word (docs/step-7/
/// cell-reminders.md, section 1).
///
/// What a reminder says (decision D59 (d)): the unit and the position of the
/// cell in its title; in its text, the word of the level of the time before
/// the limit, as the home screen gives it ([levelWord] in `warningLine`, or
/// `warningAtLeastLine` when the level means "at least", decision D37 (c)),
/// then which age limit and the day it is reached, or the same sentence
/// without the day when the content sheet left that day open (decision
/// D41 (h)). The number of the limit is not given: [CellReminderFacts] does
/// not carry it, and the home screen gives it. A limit whose number the
/// diver edited is marked after the sentence, as the home screen marks a
/// sentence that shows no number. Each sentence is one text of the
/// translation files with its placeholders, never two texts joined here
/// (decision D56 (h)). Every text is a draft (decision D40 (o)).
///
/// Not a screen: it lives in lib/startup, which the wall of the screens
/// does not read (docs/step-7/database.md).
final class CellReminderTextsOf implements CellReminderTexts {
  /// The words of [texts].
  const CellReminderTextsOf(this.texts);

  /// The translation files of the language of the reminders.
  final AppLocalizations texts;

  @override
  String get channelName => texts.reminderChannelName;

  @override
  String get channelDescription => texts.reminderChannelDescription;

  @override
  String title(CellReminderFacts facts) =>
      texts.reminderTitle(facts.unitName, facts.position);

  @override
  String body(CellReminderFacts facts) {
    final sentence = facts.editedByUser
        ? texts.reminderEditedLine(_sentence(facts))
        : _sentence(facts);
    final word = levelWord(texts, facts.level);
    return facts.levelMayBeHigher.isEmpty
        ? texts.warningLine(word, sentence)
        : texts.warningAtLeastLine(word, sentence);
  }

  /// Which age limit, and the day it is reached when that day is decided.
  /// An age that is not counted from the manufacture date is counted from
  /// the installation date: the scheduler gives a reminder of an age limit
  /// only (`ageLimitDates` of lib/rules dates those two quantities).
  String _sentence(CellReminderFacts facts) {
    final manufacture = facts.quantity == Quantity.ageFromManufacture;
    final reached = facts.reachedFrom;
    final day = reached is AgeDayGiven ? reached.day : null;
    if (day == null) {
      return manufacture
          ? texts.reminderNearingManufactureNoDate
          : texts.reminderNearingInstallationNoDate;
    }
    return manufacture
        ? texts.reminderNearingManufacture(day.format())
        : texts.reminderNearingInstallation(day.format());
  }
}
