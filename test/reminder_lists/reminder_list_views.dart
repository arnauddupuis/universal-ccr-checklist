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

// TEST FIXTURES: reminder lists as the catalogue gives them, built in Dart
// for the fakes of the screen cases and of the widget tests (task E of wave
// 2, decision D90). EVERYTHING here is INVENTED (no shipped list is a
// reminder list): the titles, the texts, the keys, the numbers.
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show RowKind;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';

/// INVENTED: the stored definition of [inventedReminderList].
const int inventedReminderDefinition = 21;

/// INVENTED: the stored definition of [inventedReminderNotDecided].
const int inventedReminderNotDecidedDefinition = 22;

ReminderListRow _row(
  String key,
  RowKind kind,
  Decided<LocalizedText> text, {
  String? parent,
  int? number,
  List<Decided<LocalizedText>> shows = const [],
  bool appliesNotDecided = false,
}) => ReminderListRow(
  key: key,
  kind: Known(kind),
  parentKey: parent,
  text: [text],
  shows: shows,
  number: number,
  appliesNotDecided: appliesNotDecided,
);

/// INVENTED: a draft reminder list with every kind of row: a reminder with
/// a long text and a sub-row under it, a note that shows an application
/// text, a section whose title is not decided, a reminder whose text is not
/// decided, a reminder whose hardware is open. Its texts in two languages.
ReminderList inventedReminderList() => ReminderList(
  definitionId: inventedReminderDefinition,
  listKey: 'invented.L2',
  title: Known(
    LocalizedText({
      'en': 'Invented reminders after the checklist',
      'fr': 'Rappels inventés après la liste',
    }),
  ),
  defaultLanguage: 'en',
  appTextsLanguage: 'en',
  showsDraftNotice: true,
  shownAfter: const Known(['invented.L1']),
  sections: [
    ReminderListSection(
      key: 'invented.S2',
      title: Known(
        LocalizedText({
          'en': 'Invented first section with a title long enough for two lines',
        }),
      ),
      rows: [
        _row(
          'invented.R2',
          RowKind.reminder,
          Known(
            LocalizedText({
              'en':
                  'Invented first reminder, with a text long enough to be read '
                  'on two lines or more of a small phone',
              'fr': 'Premier rappel inventé, assez long pour deux lignes',
            }),
          ),
          number: 1,
        ),
        _row(
          'invented.R3',
          RowKind.subStep,
          Known(
            LocalizedText({'en': 'Invented line under the first reminder'}),
          ),
          parent: 'invented.R2',
        ),
        _row(
          'invented.R4',
          RowKind.note,
          Known(LocalizedText({'en': 'Invented note'})),
          shows: [
            Known(LocalizedText({'en': 'Invented application text.'})),
          ],
        ),
      ],
    ),
    ReminderListSection(
      key: 'invented.S3',
      title: const Undecided('invented.Q1'),
      rows: [
        _row(
          'invented.R5',
          RowKind.reminder,
          const Undecided('invented.Q2'),
          number: 2,
        ),
        _row(
          'invented.R6',
          RowKind.reminder,
          Known(LocalizedText({'en': 'Invented reminder of an option'})),
          number: 3,
          appliesNotDecided: true,
        ),
      ],
    ),
  ],
);

/// INVENTED: a reminder list whose title and the lists it follows are not
/// decided, of one row, in a validated model.
ReminderList inventedReminderNotDecided() => ReminderList(
  definitionId: inventedReminderNotDecidedDefinition,
  listKey: 'invented.L3',
  title: const Undecided('invented.Q3'),
  defaultLanguage: 'en',
  appTextsLanguage: 'en',
  showsDraftNotice: false,
  shownAfter: const Undecided('invented.Q4'),
  sections: [
    ReminderListSection(
      key: 'invented.S4',
      title: const Known(null),
      rows: [
        _row(
          'invented.R7',
          RowKind.reminder,
          Known(LocalizedText({'en': 'Invented single reminder'})),
          number: 1,
        ),
      ],
    ),
  ],
);
