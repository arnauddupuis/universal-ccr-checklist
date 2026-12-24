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

// R13 of docs/step-7/rules.md: the dates of the age levels of a cell
// (ageLimitDates). Every number and date is an invented fixture
// (test/rules/support/trial.dart): the levels of F are 7 and 23 months for
// the type CT21, 3 years and 29 months for CT22; the time before a level is
// 2 months (GR4), at the level warning (GR5); the day of a date without day
// is the 17th (GR6).
//
// Each row gives the whole result of ageLimitDates, and then walks every day
// of its window and compares it with judgeCellAge (expectAgeDatesAgree). The
// requirements of these rows are of milestone M4: the test of the gate of M4
// (test/cells/warning_dates_test.dart) names them; these titles do not.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/age_dates.dart';
import 'support/trial.dart';

const notification =
    'L179: "The notification is sent once per cell and per limit, when the '
    'month before the limit starts."';
const startsBefore =
    'L179: "It starts 1 month before the limit, which seems sufficient to '
    'order new cells: an info (blue) during that month, then a warning '
    '(orange) at the limit."';
const threeLimits =
    'L179: "It applies to the three age limits (installation, manufacture, '
    'solid state)."';
const noDay =
    'L135: "When the date has no day, the limit counts from the 28 of that '
    'month."';
const missingManufacture =
    'L135: "When a cell has no manufacture date, the warning from the '
    'manufacture date cannot be shown"';
const missingInstallation =
    'L135: "A cell without an installation date gets a warning that says '
    'so."';
const configurable =
    'L146: "The limit is 12 months from the date of installation by default, '
    'and it is a configurable setting."';

/// The cell of a row: by default cell 1 of type CT21 with the dates of
/// [Run.cell], on a unit with no hardware option.
class AgeCase {
  RunCell cell = Run.cell(1, 1);
  String typeKey = 'cell-types.CT21';
  Set<String> options = {};

  /// Cell [id] of [Run.cell] with these dates; [installed] null: none.
  void dates({
    int id = 1,
    String? installed = '2024-06-01',
    MonthDate? manufacture = const MonthDate(2024, 5, 10),
  }) {
    cell = Run.cell(id, id, installed: installed, manufacture: manufacture);
    typeKey = id == 1 ? 'cell-types.CT21' : 'cell-types.CT22';
  }
}

/// One row of the table R13.
class AgeRow {
  const AgeRow(
    this.id,
    this.requirement,
    this.sentence,
    this.setup,
    this.expected, {
    required this.line,
    this.from = '2019-01-01',
    this.to = '2027-12-31',
  });

  final String id;
  final String requirement;
  final String sentence;
  final void Function(Trial t, AgeCase c) setup;
  final List<String> expected;

  /// The row of the table of docs/step-7/rules.md, word for word.
  final String line;

  /// The window of days compared with judgeCellAge, both included.
  final String from;
  final String to;
}

BoundLimit lv21(
  String number, {
  Decided<WarningLevel> level = const Known(WarningLevel.critical),
  Decided<LimitSide> side = const Known(LimitSide.high),
  Decided<bool> numberRaises = const Known(true),
  Decided<Hardware>? hardware,
  SourceKind source = SourceKind.requirements,
}) => BoundLimit(
  level: level,
  side: side,
  numberRaises: numberRaises,
  number: Known(n(number)),
  unit: const Known(FormatUnit.months),
  hardware: hardware,
  sources: src(source),
);

void main() {
  final rows = <AgeRow>[
    AgeRow(
      'R13.1',
      'M4',
      threeLimits,
      (t, c) => c.dates(
        installed: '2023-01-15',
        manufacture: const MonthDate(2023, 1, 1),
      ),
      [
        'cell-types.LV21 nearing 2023-06-15 warning; reached 2023-08-15 critical',
        'cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical',
      ],
      line: r'''| R13.1 | M4 | cell 1 (CT21) installed 2023-01-15, manufactured 2023-01-01 | the age from installation: from 2023-01-15 plus 7 months, the limit 2023-08-15, its time before from 2023-06-15 (2 months before, GR4) at the level of GR5; the age from manufacture: from 2023-01-01 plus 23 months, 2024-12-01, its time before from 2024-10-01 | `cell-types.LV21 nearing 2023-06-15 warning; reached 2023-08-15 critical`; `cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical` |''',
    ),
    AgeRow(
      'R13.2',
      'M4',
      threeLimits,
      (t, c) => c.dates(
        id: 2,
        installed: '2020-02-29',
        manufacture: const MonthDate(2020, 1, 10),
      ),
      [
        'cell-types.LV27 nearing 2022-12-28 warning; reached 2023-02-28 critical',
        'cell-types.LV28 nearing 2022-04-10 warning; reached 2022-06-10 warning',
      ],
      line: r'''| R13.2 | M4 | cell 2 (CT22, of the kind solid state) installed 2020-02-29, manufactured 2020-01-10 | the solid state limit: 2020-02-29 plus 3 years is 2023-02-29, which does not exist: 2023-02-28 (decision D35), its time before from 2022-12-28; the age from manufacture of CT22: 2022-06-10, its time before from 2022-04-10, both at the level warning | `cell-types.LV27 nearing 2022-12-28 warning; reached 2023-02-28 critical`; `cell-types.LV28 nearing 2022-04-10 warning; reached 2022-06-10 warning` |''',
    ),
    AgeRow(
      'R13.3',
      'M4',
      noDay,
      (t, c) => c.dates(
        installed: '2024-06-01',
        manufacture: const MonthDate(2022, 11),
      ),
      [
        'cell-types.LV21 nearing 2024-11-01 warning; reached 2025-01-01 critical',
        'cell-types.LV22 nearing 2024-08-17 warning; reached 2024-10-17 critical',
      ],
      line: r'''| R13.3 | M4 | cell 1 manufactured `2022-11` (no day), installed 2024-06-01 | the age from manufacture counts from 2022-11-17 (GR6): reached 2024-10-17, its time before from 2024-08-17 (as R7.10 and R7.11) | `cell-types.LV21 nearing 2024-11-01 warning; reached 2025-01-01 critical`; `cell-types.LV22 nearing 2024-08-17 warning; reached 2024-10-17 critical` |''',
    ),
    AgeRow(
      'R13.4',
      'M4',
      startsBefore,
      (t, c) => c.dates(
        installed: '2023-07-31',
        manufacture: const MonthDate(2023, 6, 5),
      ),
      [
        'cell-types.LV21 nearing 2023-12-29 warning; reached 2024-02-29 critical',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.4 | M4 | cell 1 installed 2023-07-31, manufactured 2023-06-05 | 2023-07-31 plus 7 months is 2024-02-31, which does not exist: 2024-02-29 (decision D35); 2 months before it, 2023-12-29 (as R7.1 to R7.4) | `cell-types.LV21 nearing 2023-12-29 warning; reached 2024-02-29 critical`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.5',
      'M4',
      noDay,
      (t, c) {
        t.ruleValue('GR6', Known(NumberRuleValue(n('31'))));
        c.dates(installed: '2024-12-01', manufacture: const MonthDate(2023, 4));
      },
      [
        'cell-types.LV21 nearing 2025-05-01 warning; reached 2025-07-01 critical',
        'cell-types.LV22 nearing 2025-01-30 warning; reached 2025-03-30 critical',
      ],
      line: r'''| R13.5 | M4 | GR6 made 31; cell 1 manufactured `2023-04`, installed 2024-12-01 | the age from manufacture counts from 2023-04-30, the last day of a month of 30 days (decision E): reached 2025-03-30 (as R7.12 and R7.28), its time before from 2025-01-30 | `cell-types.LV21 nearing 2025-05-01 warning; reached 2025-07-01 critical`; `cell-types.LV22 nearing 2025-01-30 warning; reached 2025-03-30 critical` |''',
    ),
    AgeRow(
      'R13.6',
      'M4',
      startsBefore,
      (t, c) => c.dates(
        installed: '2023-09-30',
        manufacture: const MonthDate(2023, 9, 1),
      ),
      [
        'cell-types.LV21 nearing 2024-02-29 warning; reached 2024-04-30 critical',
        'cell-types.LV22 nearing 2025-06-01 warning; reached 2025-08-01 critical',
      ],
      line: r'''| R13.6 | M4 | cell 1 installed 2023-09-30, manufactured 2023-09-01 | the limit 2024-04-30; 2 months before it is 2024-02-30, which does not exist: the time before starts on 2024-02-29, the last day of that month (decision D35), the earlier day | `cell-types.LV21 nearing 2024-02-29 warning; reached 2024-04-30 critical`; `cell-types.LV22 nearing 2025-06-01 warning; reached 2025-08-01 critical` |''',
    ),
    AgeRow(
      'R13.7',
      'M4',
      missingInstallation,
      (t, c) =>
          c.dates(installed: null, manufacture: const MonthDate(2023, 1, 1)),
      [
        'cell-types.LV21 no date cellInstallationDateMissing',
        'cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical',
      ],
      line: r'''| R13.7 | M4 | cell 1 with no installation date, manufactured 2023-01-01 | the age from installation has no date to count from: the warning of GR12 says so on every day (R7, rule 7), and nothing is scheduled for LV21; the age from manufacture is dated | `cell-types.LV21 no date cellInstallationDateMissing`; `cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical` |''',
    ),
    AgeRow(
      'R13.8',
      'M4',
      missingManufacture,
      (t, c) => c.dates(installed: '2023-01-15', manufacture: null),
      [
        'cell-types.LV21 nearing 2023-06-15 warning; reached 2023-08-15 critical',
        'cell-types.LV22 no date cellManufactureDateMissing',
      ],
      line: r'''| R13.8 | M4 | cell 1 installed 2023-01-15, with no manufacture date | the age from installation is dated; the age from manufacture has no date: the warning of GR7 says so on every day (R7, rule 6), and nothing is scheduled for LV22 | `cell-types.LV21 nearing 2023-06-15 warning; reached 2023-08-15 critical`; `cell-types.LV22 no date cellManufactureDateMissing` |''',
    ),
    AgeRow(
      'R13.9',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21('7', level: const Undecided('cell-types.Q63')),
        );
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-12-29 warning; reached 2024-02-29 at least info (cell-types.Q63)',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.9 | M4 | LV21's `level` undecided (`cell-types.Q63`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | the open level moves no date: the time before at the level of GR5 (R7.46), and from the limit at least info, the lowest level, with its question (R7.47; decision D37 (c)) | `cell-types.LV21 nearing 2023-12-29 warning; reached 2024-02-29 at least info (cell-types.Q63)`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.10',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21('7', numberRaises: const Undecided('cell-types.Q53')),
        );
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-12-29 warning; reached not decided (cell-types.Q53) critical',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.10 | M4 | LV21's `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | the edge moves the day the limit is reached only: 2024-02-29 under one answer, 2024-03-01 under the other (R7.38), so that day is not decided, with its question; the time before is counted from the limit date, which does not depend on the edge, and starts on 2023-12-29 under every answer, so it is given (decision D37; decision D41 (h)) | `cell-types.LV21 nearing 2023-12-29 warning; reached not decided (cell-types.Q53) critical`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.11',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21('7', side: const Undecided('cell-types.Q66')),
        );
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 not dated cell-types.Q66',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.11 | M4 | LV21's `side` undecided (`cell-types.Q66`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | not dated, question `cell-types.Q66`: a low side is reached from the installation, a high side from the limit (R7.48, R7.49) | `cell-types.LV21 not dated cell-types.Q66`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.12',
      'M4',
      configurable,
      (t, c) {
        t.levelLimit('LV21', lv21('9', source: SourceKind.user));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2024-02-29 warning; reached 2024-04-30 critical; edited',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.12 | M4 | LV21 edited to 9 months (source `user`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | the dates of the edited number: 2023-07-31 plus 9 months is 2024-04-30 (the 31st does not exist), its time before from 2024-02-29; marked edited | `cell-types.LV21 nearing 2024-02-29 warning; reached 2024-04-30 critical; edited`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.13',
      'M4',
      configurable,
      (t, c) {
        t.levelLimit('LV21', lv21('7.5', source: SourceKind.user));
        c.dates(
          installed: '2023-01-15',
          manufacture: const MonthDate(2023, 1, 1),
        );
      },
      [
        'cell-types.LV21 not dated notWholeCalendarCount',
        'cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical',
      ],
      line: r'''| R13.13 | M4 | LV21 edited to 7.5 months (source `user`); cell 1 installed 2023-01-15, manufactured 2023-01-01 | not dated, reason `notWholeCalendarCount`: the calendar cannot count it (as R7.23) | `cell-types.LV21 not dated notWholeCalendarCount`; `cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical` |''',
    ),
    AgeRow(
      'R13.14',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21(
            '7',
            hardware: const Known(OptionHardware('trial.O1', present: true)),
          ),
        );
        c.dates(
          installed: '2023-01-15',
          manufacture: const MonthDate(2023, 1, 1),
        );
        c.options = {'trial.O1'};
      },
      [
        'cell-types.LV21 nearing 2023-06-15 warning; reached 2023-08-15 critical',
        'cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical',
      ],
      line: r'''| R13.14 | M4 | LV21 applies only with the option `trial.O1`; the unit has it; cell 1 installed 2023-01-15, manufactured 2023-01-01 | dated as R13.1: the hardware options of the unit are an input | `cell-types.LV21 nearing 2023-06-15 warning; reached 2023-08-15 critical`; `cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical` |''',
    ),
    AgeRow(
      'R13.15',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21(
            '7',
            hardware: const Known(OptionHardware('trial.O1', present: true)),
          ),
        );
        c.dates(
          installed: '2023-01-15',
          manufacture: const MonthDate(2023, 1, 1),
        );
      },
      [
        'cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical',
      ],
      line: r'''| R13.15 | M4 | the same; the unit has no option | LV21 does not apply to the cell, and has no entry | `cell-types.LV22 nearing 2024-10-01 warning; reached 2024-12-01 critical` |''',
    ),
    AgeRow(
      'R13.16',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21('7', hardware: const Undecided('cell-types.Q55')),
        );
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 not dated cell-types.Q55',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.16 | M4 | LV21's hardware undecided (`cell-types.Q55`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | not dated, question `cell-types.Q55`: dated where it applies, nothing where it does not (R7.41) | `cell-types.LV21 not dated cell-types.Q55`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.17',
      'M4',
      threeLimits,
      (t, c) {
        t.levelLimit('LV28', const UndecidedLimit('cell-types.Q21'));
        c.dates(
          id: 2,
          installed: '2020-02-29',
          manufacture: const MonthDate(2020, 1, 10),
        );
      },
      [
        'cell-types.LV27 nearing 2022-12-28 warning; reached 2023-02-28 critical',
        'cell-types.LV28 not dated cell-types.Q21',
      ],
      line: r'''| R13.17 | M4 | LV28 undecided (`cell-types.Q21`, as the draft's LV8); cell 2 as R13.2 | the solid state limit is dated; LV28 is not dated, question `cell-types.Q21` (as R7.21) | `cell-types.LV27 nearing 2022-12-28 warning; reached 2023-02-28 critical`; `cell-types.LV28 not dated cell-types.Q21` |''',
    ),
    AgeRow(
      'R13.18',
      'M4',
      startsBefore,
      (t, c) {
        t.ruleValue('GR4', const Undecided('cell-types.Q26'));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing not decided (cell-types.Q26) warning; reached 2024-02-29 critical',
        'cell-types.LV22 nearing not decided (cell-types.Q26) warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.18 | M4 | GR4 undecided (`cell-types.Q26`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | for each level, the day the time before starts is not decided, with the question of GR4 (as R7.24); the day the limit is reached does not depend on GR4 and is given (decision D41 (h)) | `cell-types.LV21 nearing not decided (cell-types.Q26) warning; reached 2024-02-29 critical`; `cell-types.LV22 nearing not decided (cell-types.Q26) warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.19',
      'M4',
      startsBefore,
      (t, c) {
        t.ruleValue('GR5', const Undecided('cell-types.Q41'));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-12-29 at least info (cell-types.Q41); reached 2024-02-29 critical',
        'cell-types.LV22 nearing 2025-03-05 at least info (cell-types.Q41); reached 2025-05-05 critical',
      ],
      line: r'''| R13.19 | M4 | GR5 undecided (`cell-types.Q41`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | the open level of GR5 moves no date: the time before at least info, with its question (R7.59) | `cell-types.LV21 nearing 2023-12-29 at least info (cell-types.Q41); reached 2024-02-29 critical`; `cell-types.LV22 nearing 2025-03-05 at least info (cell-types.Q41); reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.20',
      'M4',
      notification,
      (t, c) => c.typeKey = 'cell-types.CT99',
      ['not dated cellTypeUnknown'],
      line: r'''| R13.20 | M4 | cell 1 of the type `cell-types.CT99`, which the file does not have | not dated, reason `cellTypeUnknown`, and no entry (R7, rule 11) | `not dated cellTypeUnknown` |''',
    ),
    AgeRow(
      'R13.21',
      'M4',
      startsBefore,
      (t, c) {
        t.levelLimit('LV21', lv21('7', numberRaises: const Known(false)));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-12-29 warning; reached 2024-03-01 critical',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.21 | M4 | LV21 made "above" (numberRaises false); cell 1 installed 2023-07-31, manufactured 2023-06-05 | reached the day after its limit date, 2024-03-01 (as R7.5 and R7.6) | `cell-types.LV21 nearing 2023-12-29 warning; reached 2024-03-01 critical`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.22',
      'M4',
      notification,
      (t, c) {
        t.levelLimit('LV21', lv21('7', side: const Known(LimitSide.low)));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 low from 2023-07-31 to 2024-02-29 critical',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.22 | M4 | LV21 made "at or below 7 months"; cell 1 installed 2023-07-31, manufactured 2023-06-05 | a low side: reached from the installation to its limit date, with no time before (R7, rule 4; R7.36); nothing to announce | `cell-types.LV21 low from 2023-07-31 to 2024-02-29 critical`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.23',
      'M4',
      notification,
      (t, c) {
        t.levelType('LV21', const Undecided('cell-types.Q54'));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 not dated cell-types.Q54',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.23 | M4 | LV21's `cellType` undecided (`cell-types.Q54`) in the file of two cell types; cell 1 installed 2023-07-31, manufactured 2023-06-05 | not dated, question `cell-types.Q54`: an answer that names CT22 gives the cell no level (R7.40) | `cell-types.LV21 not dated cell-types.Q54`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.24',
      'M4',
      notification,
      (t, c) {
        t.kinds.remove('cell-types.CT22');
        t.levels.remove('cell-types.LV27');
        t.levels.remove('cell-types.LV28');
        t.levelType('LV21', const Undecided('cell-types.Q54'));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-12-29 warning; reached 2024-02-29 critical',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.24 | M4 | the file with one cell type, CT21; LV21's `cellType` undecided (`cell-types.Q54`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | dated as a decided level: every answer of its cell type names CT21 (as R7.50) | `cell-types.LV21 nearing 2023-12-29 warning; reached 2024-02-29 critical`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.25',
      'M4',
      notification,
      (t, c) => c.dates(
        installed: '2023-07-31',
        manufacture: const MonthDate(2023, 2, 31),
      ),
      [
        'cell-types.LV21 nearing 2023-12-29 warning; reached 2024-02-29 critical',
        'cell-types.LV22 not dated manufactureDateNotADate',
      ],
      line: r'''| R13.25 | M4 | cell 1 installed 2023-07-31, manufactured 2023-02-31 | LV22 not dated, reason `manufactureDateNotADate` (as R7.32) | `cell-types.LV21 nearing 2023-12-29 warning; reached 2024-02-29 critical`; `cell-types.LV22 not dated manufactureDateNotADate` |''',
    ),
    AgeRow(
      'R13.26',
      'M4',
      noDay,
      (t, c) {
        t.ruleValue('GR6', const Undecided('cell-types.Q25'));
        c.dates(
          installed: '2024-06-01',
          manufacture: const MonthDate(2022, 11),
        );
      },
      [
        'cell-types.LV21 nearing 2024-11-01 warning; reached 2025-01-01 critical',
        'cell-types.LV22 not dated cell-types.Q25',
      ],
      line: r'''| R13.26 | M4 | GR6 undecided (`cell-types.Q25`); cell 1 manufactured `2022-11`, installed 2024-06-01 | LV22 not dated, question `cell-types.Q25`: the day its age counts from is not known (as R7.16) | `cell-types.LV21 nearing 2024-11-01 warning; reached 2025-01-01 critical`; `cell-types.LV22 not dated cell-types.Q25` |''',
    ),
    AgeRow(
      'R13.27',
      'M4',
      configurable,
      (t, c) {
        t.levelLimit('LV21', lv21('1', source: SourceKind.user));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-07-31 warning; reached 2023-08-31 critical; edited',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.27 | M4 | LV21 edited to 1 month (source `user`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | 2 months before the limit 2023-08-31 is before the installation: the time before starts on the installation date (R7, rule 4: "on or after the start") | `cell-types.LV21 nearing 2023-07-31 warning; reached 2023-08-31 critical; edited`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.28',
      'M4',
      configurable,
      (t, c) {
        t.levelLimit('LV21', lv21('0', source: SourceKind.user));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing none; reached 2023-07-31 critical; edited',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.28 | M4 | LV21 edited to 0 months (source `user`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | its limit date is the installation date itself, which raises it: reached from the installation, and no day is left for a time before | `cell-types.LV21 nearing none; reached 2023-07-31 critical; edited`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.29',
      'M4',
      notification,
      (t, c) => c.dates(
        installed: '9999-06-01',
        manufacture: const MonthDate(9999, 1, 1),
      ),
      ['cell-types.LV21 never', 'cell-types.LV22 never'],
      from: '9999-01-01',
      to: '9999-12-31',
      line: r'''| R13.29 | M4 | cell 1 installed 9999-06-01, manufactured 9999-01-01 | never: each limit date is after the last date that YYYY-MM-DD can write, so no day reaches it or its time before | `cell-types.LV21 never`; `cell-types.LV22 never` |''',
    ),
    AgeRow(
      'R13.30',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21(
            '0',
            numberRaises: const Undecided('cell-types.Q53'),
            source: SourceKind.user,
          ),
        );
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing not decided (cell-types.Q53) warning; reached not decided (cell-types.Q53) critical; edited',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.30 | M4 | LV21 edited to 0 months (source `user`) and its `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | the limit date is the installation date: one answer of the edge reaches the level on it and leaves no day for a time before (as R13.28), the other has the time before on that day and reaches the level the day after; neither day is the same under every answer, so both are not decided, with the question of the edge | `cell-types.LV21 nearing not decided (cell-types.Q53) warning; reached not decided (cell-types.Q53) critical; edited`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.31',
      'M4',
      startsBefore,
      (t, c) {
        t.generalRules.remove('cell-types.GR5');
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-12-29 level not decided (generalRuleMissing); reached 2024-02-29 critical',
        'cell-types.LV22 nearing 2025-03-05 level not decided (generalRuleMissing); reached 2025-05-05 critical',
      ],
      line: r'''| R13.31 | M4 | GR5 absent from the file; cell 1 installed 2023-07-31, manufactured 2023-06-05 | the days do not depend on GR5 and are given; the level of the time before is not decided, reason `generalRuleMissing` (judgeCellAge says the same on those days, R7, rule 4) (decision D41 (h)) | `cell-types.LV21 nearing 2023-12-29 level not decided (generalRuleMissing); reached 2024-02-29 critical`; `cell-types.LV22 nearing 2025-03-05 level not decided (generalRuleMissing); reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.32',
      'M4',
      startsBefore,
      (t, c) {
        t.generalRules.remove('cell-types.GR4');
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing not decided (generalRuleMissing) warning; reached 2024-02-29 critical',
        'cell-types.LV22 nearing not decided (generalRuleMissing) warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.32 | M4 | GR4 absent from the file; cell 1 installed 2023-07-31, manufactured 2023-06-05 | as R13.18, with the reason `generalRuleMissing`: the day the time before starts is not decided, the day the limit is reached is given | `cell-types.LV21 nearing not decided (generalRuleMissing) warning; reached 2024-02-29 critical`; `cell-types.LV22 nearing not decided (generalRuleMissing) warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.33',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21('7', numberRaises: const Undecided('cell-types.Q53')),
        );
        t.generalRules.remove('cell-types.GR5');
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-12-29 level not decided (generalRuleMissing); reached not decided (cell-types.Q53) critical',
        'cell-types.LV22 nearing 2025-03-05 level not decided (generalRuleMissing); reached 2025-05-05 critical',
      ],
      line: r'''| R13.33 | M4 | LV21's `numberRaises` undecided (`cell-types.Q53`) and GR5 absent; cell 1 installed 2023-07-31, manufactured 2023-06-05 | each part leaves open what it moves, and only that: the day the time before starts is given, its level is not decided (`generalRuleMissing`), the day the limit is reached is not decided (`cell-types.Q53`) | `cell-types.LV21 nearing 2023-12-29 level not decided (generalRuleMissing); reached not decided (cell-types.Q53) critical`; `cell-types.LV22 nearing 2025-03-05 level not decided (generalRuleMissing); reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.34',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21('7', numberRaises: const Undecided('cell-types.Q53')),
        );
        t.ruleValue('GR4', const Undecided('cell-types.Q26'));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing not decided (cell-types.Q26) warning; reached not decided (cell-types.Q53) critical',
        'cell-types.LV22 nearing not decided (cell-types.Q26) warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.34 | M4 | LV21's `numberRaises` undecided (`cell-types.Q53`) and GR4 undecided (`cell-types.Q26`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | the day the time before starts is not decided, with the question of GR4; the day the limit is reached is not decided, with the question of the edge | `cell-types.LV21 nearing not decided (cell-types.Q26) warning; reached not decided (cell-types.Q53) critical`; `cell-types.LV22 nearing not decided (cell-types.Q26) warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.35',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21(
            '7',
            level: const Known(WarningLevel.info),
            numberRaises: const Undecided('cell-types.Q53'),
          ),
        );
        t.ruleValue('GR5', const Known(LevelRuleValue(WarningLevel.critical)));
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 nearing 2023-12-29 critical; reached not decided (cell-types.Q53) info',
        'cell-types.LV22 nearing 2025-03-05 critical; reached 2025-05-05 critical',
      ],
      line: r'''| R13.35 | M4 | LV21 at the level info, its `numberRaises` undecided (`cell-types.Q53`); GR5 made critical; cell 1 installed 2023-07-31, manufactured 2023-06-05 | the days as R13.10; on the limit date judgeCellAge gives the lower of its two answers, the level info reached, "is it higher?" beside it (R7, decision D37 (c)) | `cell-types.LV21 nearing 2023-12-29 critical; reached not decided (cell-types.Q53) info`; `cell-types.LV22 nearing 2025-03-05 critical; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.36',
      'M4',
      notification,
      (t, c) {
        t.levelLimit(
          'LV21',
          lv21(
            '7',
            side: const Known(LimitSide.low),
            numberRaises: const Undecided('cell-types.Q53'),
          ),
        );
        c.dates(
          installed: '2023-07-31',
          manufacture: const MonthDate(2023, 6, 5),
        );
      },
      [
        'cell-types.LV21 not dated cell-types.Q53',
        'cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical',
      ],
      line: r'''| R13.36 | M4 | LV21 made "at or below 7 months" with its `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31, manufactured 2023-06-05 | a low side, which REQUIREMENTS.md gives no meaning for an age, is not dated when its edge is open: its last day moves (decision 9.57) | `cell-types.LV21 not dated cell-types.Q53`; `cell-types.LV22 nearing 2025-03-05 warning; reached 2025-05-05 critical` |''',
    ),
    AgeRow(
      'R13.37',
      'M4',
      'present behaviour, not decided (Q2, Q4)',
      (t, c) {
        t.levelLimit('LV28', const UndecidedLimit('cell-types.Q21'));
        c.dates(id: 2, installed: '2020-02-29', manufacture: null);
      },
      [
        'cell-types.LV27 nearing 2022-12-28 warning; reached 2023-02-28 critical',
        'cell-types.LV28 not dated cell-types.Q21',
      ],
      line: r'''| R13.37 | M4 | LV28 undecided (`cell-types.Q21`, as the draft's LV8); cell 2 installed 2020-02-29, with no manufacture date | present behaviour, not decided (Q2, Q4): a level that the sheet left open is not dated, with its question, also when the cell has no date to count it from (decision D41 (o)); judgeCellAge gives the info of GR7 on every day and says nothing of LV28 (R7, rule 6) | `cell-types.LV27 nearing 2022-12-28 warning; reached 2023-02-28 critical`; `cell-types.LV28 not dated cell-types.Q21` |''',
    ),
  ];

  group('R13, the dates of the age levels of a cell', () {
    for (final row in rows) {
      test('${row.id} ${row.sentence}', () {
        ranRows.add(RanRow(row.id, row.requirement, row.line, row.expected));
        // A row of present behaviour quotes no sentence (decision D40 (p)).
        if (!row.sentence.startsWith('present behaviour, not decided')) {
          expectQuoted(row.sentence);
        }
        final t = Trial();
        final c = AgeCase();
        row.setup(t, c);
        final file = t.cellTypes();
        final dates = expectAgeDatesAgree(
          c.cell,
          c.typeKey,
          file,
          options: c.options,
          from: d(row.from),
          to: d(row.to),
        );
        expect(describeAgeDates(dates), row.expected);
        expect(
          ageLimitDates(c.cell, c.typeKey, file, hardwareOptions: c.options),
          dates,
          reason: 'the same twice',
        );
      });
    }
  });

  test('the dates do not depend on the day they are asked: no clock is an '
      'input, and two calls give equal values', () {
    final file = Trial().cellTypes();
    final cell = Run.cell(1, 1, installed: '2023-07-31');
    expect(
      ageLimitDates(cell, 'cell-types.CT21', file),
      ageLimitDates(cell, 'cell-types.CT21', file),
    );
  });

  test('a limit date that does not raise, on the last date YYYY-MM-DD can '
      'write, is reached on no day', () {
    final t = Trial()
      ..levelLimit('LV21', lv21('7', numberRaises: const Known(false)));
    final cell = Run.cell(1, 1, installed: '9999-05-31');
    final dates = expectAgeDatesAgree(
      cell,
      'cell-types.CT21',
      t.cellTypes(),
      from: d('9999-01-01'),
      to: CalendarDate.maximum,
    );
    expect(
      describeAgeDates(dates).first,
      'cell-types.LV21 nearing 9999-10-31 warning; reached never critical',
    );
  });
}
