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

// R7 of docs/step-7/rules.md: the age of a cell. Every number and date is
// an invented fixture (test/rules/support/trial.dart): the levels of F are
// 7 and 23 months for the type CT21, 3 years for CT22; the time before a
// level is 2 months, the day of a date without day is the 17th.
//
// The rows whose requirement column says M4 pin the warning of the month
// before a limit and of a missing manufacture date: their requirements
// belong to milestone M4, whose own test names them.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/calendar.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/trial.dart';

const cell10 =
    'L145: "The date of installation drives the end of life: most divers '
    'count from when the bag is opened."';
const cell11a = 'L146: "A cell past its age limit is a warning."';
const cell12 =
    'L147: "Age from the date of manufacture: a second warning at 18 months '
    'from the date of manufacture."';
const cell23 =
    'L135: "When the date has no day, the limit counts from the 28 of that '
    'month."';
const nearing =
    'L179: "It starts 1 month before the limit, which seems sufficient to '
    'order new cells: an info (blue) during that month, then a warning '
    '(orange) at the limit."';
const cell27 = 'L151: "A solid state sensor past its limit is a warning."';
const missingDate =
    'L135: "When a cell has no manufacture date, the warning from the '
    'manufacture date cannot be shown"';
const cell33 =
    'L135: "A cell without an installation date gets a warning that says so. '
    'It is an info (blue): if the cell is too old, the linearity check will '
    'show it."';

/// LV21 with its edge (whether its limit date itself raises it) left
/// undecided by the invented question cell-types.Q53.
BoundLimit edgeUndecided() => BoundLimit(
  level: const Known(WarningLevel.critical),
  side: const Known(LimitSide.high),
  numberRaises: const Undecided('cell-types.Q53'),
  number: Known(n('7')),
  unit: const Known(FormatUnit.months),
  sources: src(SourceKind.requirements),
);

/// LV21 (critical when at or above 7 months), with the parts given in
/// place of its own: each may be left undecided.
BoundLimit lv21Limit({
  Decided<WarningLevel> level = const Known(WarningLevel.critical),
  Decided<LimitSide> side = const Known(LimitSide.high),
  Decided<bool> numberRaises = const Known(true),
}) => BoundLimit(
  level: level,
  side: side,
  numberRaises: numberRaises,
  number: Known(n('7')),
  unit: const Known(FormatUnit.months),
  sources: src(SourceKind.requirements),
);

/// LV21 with its hardware condition left undecided by the invented
/// question cell-types.Q55.
BoundLimit hardwareUndecided() => BoundLimit(
  level: const Known(WarningLevel.critical),
  side: const Known(LimitSide.high),
  numberRaises: const Known(true),
  number: Known(n('7')),
  unit: const Known(FormatUnit.months),
  hardware: const Undecided('cell-types.Q55'),
  sources: src(SourceKind.requirements),
);

void main() {
  /// The values of every row: V1 = 45 about each cell.
  void both(Run r) {
    r.value('R1', 'V1', '45', cell: 1);
    r.value('R1', 'V1', '45', cell: 2);
  }

  RuleRow row(
    String id,
    String requirement,
    String sentence,
    void Function(Trial t, Run r) setup,
    List<String> expected, {
    void Function(RunJudgement j, Trial t, Run r)? check,
    String? line,
  }) => RuleRow(
    id,
    requirement,
    sentence,
    (t, r) {
      setup(t, r);
      both(r);
    },
    expected,
    check: check,
    line: line,
  );

  void r71(Trial t, Run r) {
    r.dates(
      1,
      installed: '2023-07-31',
      manufacture: const MonthDate(2023, 6, 5),
    );
  }

  const lv21 = '@R1.V1 c1';
  runTable('R7, the age of a cell', [
    row(
      'R7.1',
      'CELL-11a',
      cell11a,
      (t, r) {
        r71(t, r);
        r.date = d('2024-02-29');
      },
      ['critical/cellAge/cell-types.LV21 $lv21'],
      line: r'''| R7.1 | CELL-11a | cell 1 installed 2023-07-31, manufacture 2023-06-05; run 2024-02-29 | critical / cellAge / `cell-types.LV21`: 2023-07-31 plus 7 months is 2024-02-31, which does not exist: 2024-02-29 | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.2',
      'CELL-11a',
      cell11a,
      (t, r) {
        r71(t, r);
        r.date = d('2024-02-28');
      },
      ['warning/cellAgeNearing/cell-types.LV21 $lv21'],
      line: r'''| R7.2 | CELL-11a | the same; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21` (M4) | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.3',
      'CELL-11a',
      cell11a,
      (t, r) {
        r71(t, r);
        r.date = d('2023-12-28');
      },
      [],
      line: r'''| R7.3 | CELL-11a | the same; run 2023-12-28 | none: the time before LV21 starts 2023-12-29 | none |''',
    ),
    row(
      'R7.4',
      'CELL-11a',
      cell11a,
      (t, r) {
        r71(t, r);
        r.date = d('2023-12-29');
      },
      ['warning/cellAgeNearing/cell-types.LV21 $lv21'],
      line: r'''| R7.4 | CELL-11a | the same; run 2023-12-29 | warning / cellAgeNearing / `cell-types.LV21` (M4) | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.5',
      'CELL-11a',
      cell11a,
      (t, r) {
        r71(t, r);
        t.levelLimit(
          'LV21',
          bound(
            WarningLevel.critical,
            LimitSide.high,
            false,
            '7',
            FormatUnit.months,
          ),
        );
        r.date = d('2024-02-29');
      },
      ['warning/cellAgeNearing/cell-types.LV21 $lv21'],
      line: r'''| R7.5 | CELL-11a | LV21 made "above" (numberRaises false); run 2024-02-29 | warning / cellAgeNearing / `cell-types.LV21` (M4) | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.6',
      'CELL-11a',
      cell11a,
      (t, r) {
        r71(t, r);
        t.levelLimit(
          'LV21',
          bound(
            WarningLevel.critical,
            LimitSide.high,
            false,
            '7',
            FormatUnit.months,
          ),
        );
        r.date = d('2024-03-01');
      },
      ['critical/cellAge/cell-types.LV21 $lv21'],
      check: (j, t, r) => expect(j.warnings.single.limit.numberRaises, isFalse),
      line: r'''| R7.6 | CELL-11a | the same; run 2024-03-01 | critical / cellAge / `cell-types.LV21`, numberRaises false | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.7',
      'CELL-10',
      cell10,
      (t, r) {
        r.dates(
          1,
          installed: '2023-01-15',
          manufacture: const MonthDate(2023, 1, 1),
        );
        r.date = d('2023-08-15');
      },
      ['critical/cellAge/cell-types.LV21 $lv21'],
      check: (j, t, r) {
        final l = j.warnings.single.limit;
        expect(l.form, LimitForm.bound);
        expect(l.side, LimitSide.high);
        expect(l.number, n('7'));
        expect(l.unit, FormatUnit.months);
        expect(l.numberRaises, isTrue);
      },
      line: r'''| R7.7 | CELL-10 | cell 1 installed 2023-01-15, manufactured 2023-01-01; run 2023-08-15 | critical / cellAge / `cell-types.LV21`, bound high 7 months, numberRaises true | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.8',
      'CELL-10',
      cell10,
      (t, r) {
        r.dates(1, installed: '2024-07-01');
      },
      [],
      line: r'''| R7.8 | CELL-10 | cell 1 installed 2024-07-01; run 2024-06-15 | none | none |''',
    ),
    row(
      'R7.9',
      'CELL-33',
      cell33,
      (t, r) {
        r.dates(1, noInstallation: true);
      },
      ['critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1'],
      check: (j, t, r) {
        final w = j.warnings.single;
        expect(w.limit.form, LimitForm.none);
        expect(w.limit.number, isNull);
        expect(w.place.valueId, isNotNull);
      },
      line: r'''| R7.9 | CELL-33 | cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12` (the level of GR12 in F), form none, about V1 of cell 1; the levels of the age from installation have nothing to judge for cell 1 (decision D39 (4)) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |''',
    ),
    row(
      'R7.10',
      'CELL-23',
      cell23,
      (t, r) {
        r.dates(1, manufacture: const MonthDate(2022, 11));
        r.date = d('2024-10-17');
      },
      ['critical/cellAge/cell-types.LV22 $lv21'],
      line: r'''| R7.10 | CELL-23 | cell 1 manufactured `2022-11` (no day), installed 2024-06-01; run 2024-10-17 | critical / cellAge / `cell-types.LV22`: from 2022-11-17 (GR6), plus 23 months | `critical/cellAge/cell-types.LV22 @R1.V1 c1` |''',
    ),
    row(
      'R7.11',
      'CELL-23',
      cell23,
      (t, r) {
        r.dates(1, manufacture: const MonthDate(2022, 11));
        r.date = d('2024-10-16');
      },
      ['warning/cellAgeNearing/cell-types.LV22 $lv21'],
      line: r'''| R7.11 | CELL-23 | the same; run 2024-10-16 | warning / cellAgeNearing / `cell-types.LV22` (M4) | `warning/cellAgeNearing/cell-types.LV22 @R1.V1 c1` |''',
    ),
    row(
      'R7.12',
      'CELL-23',
      cell23,
      (t, r) {
        t.ruleValue('GR6', Known(NumberRuleValue(n('31'))));
        r.dates(
          1,
          installed: '2024-12-01',
          manufacture: const MonthDate(2023, 4),
        );
        r.date = d('2025-03-29');
      },
      ['warning/cellAgeNearing/cell-types.LV22 $lv21'],
      line: r'''| R7.12 | CELL-23 | GR6 made 31; cell 1 manufactured `2023-04`, installed 2024-12-01; run 2025-03-29 | warning / cellAgeNearing / `cell-types.LV22` (M4): from 2023-04-30, the last day of a month of 30 days, the limit is 2025-03-30 (a code that holds the day 28 gives 2025-03-28 and a critical warning) | `warning/cellAgeNearing/cell-types.LV22 @R1.V1 c1` |''',
    ),
    row(
      'R7.13',
      'CELL-12',
      cell12,
      (t, r) {
        r.dates(1, manufacture: const MonthDate(2022, 11, 30));
        r.date = d('2024-10-30');
      },
      ['critical/cellAge/cell-types.LV22 $lv21'],
      line: r'''| R7.13 | CELL-12 | cell 1 manufactured 2022-11-30, installed 2024-06-01; run 2024-10-30 | critical / cellAge / `cell-types.LV22` | `critical/cellAge/cell-types.LV22 @R1.V1 c1` |''',
    ),
    row(
      'R7.14',
      'CELL-12',
      cell12,
      (t, r) {
        r.dates(1, manufacture: const MonthDate(2022, 11, 30));
        r.date = d('2024-10-29');
      },
      ['warning/cellAgeNearing/cell-types.LV22 $lv21'],
      line: r'''| R7.14 | CELL-12 | the same; run 2024-10-29 | warning / cellAgeNearing / `cell-types.LV22` (M4) | `warning/cellAgeNearing/cell-types.LV22 @R1.V1 c1` |''',
    ),
    row(
      'R7.15',
      'M4',
      missingDate,
      (t, r) => r.dates(1, noManufacture: true),
      ['warning/cellManufactureDateMissing/cell-types.GR7 $lv21'],
      check: (j, t, r) {
        final l = j.warnings.single.limit;
        expect(l.form, LimitForm.none);
        expect(l.number, isNull);
        expect(l.side, isNull);
      },
      line: r'''| R7.15 | M4 | cell 1 with no manufacture date | warning / cellManufactureDateMissing / `cell-types.GR7`, form `none` | `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1` |''',
    ),
    row(
      'R7.16',
      'CELL-23',
      cell23,
      (t, r) {
        t.ruleValue('GR6', const Undecided('cell-types.Q25'));
        r.dates(1, manufacture: const MonthDate(2022, 11));
      },
      ['nj cell-types.LV22/cell-types.Q25 $lv21'],
      line: r'''| R7.16 | CELL-23 | GR6 undecided (`cell-types.Q25`); cell 1 manufactured `2022-11` | not judged `cell-types.LV22`, question `cell-types.Q25`, wouldRaise false | `nj cell-types.LV22/cell-types.Q25 @R1.V1 c1` |''',
    ),
    row(
      'R7.17',
      'CELL-23',
      cell23,
      (t, r) {
        t.ruleValue('GR6', const Undecided('cell-types.Q25'));
        r.dates(1, manufacture: const MonthDate(2022, 11, 30));
        r.date = d('2024-10-30');
      },
      ['critical/cellAge/cell-types.LV22 $lv21'],
      line: r'''| R7.17 | CELL-23 | the same; cell 1 manufactured 2022-11-30; run 2024-10-30 | critical / cellAge / `cell-types.LV22`, as R7.13: GR6 is not needed | `critical/cellAge/cell-types.LV22 @R1.V1 c1` |''',
    ),
    row(
      'R7.18',
      'CELL-23',
      cell23,
      (t, r) {
        t.ruleValue('GR6', Known(NumberRuleValue(n('17.5'))));
        r.dates(1, manufacture: const MonthDate(2022, 11));
      },
      ['nj cell-types.LV22/generalRuleForm $lv21'],
      line: r'''| R7.18 | CELL-23 | GR6 made 17.5; cell 1 manufactured `2022-11` | not judged `cell-types.LV22`, reason `generalRuleForm` | `nj cell-types.LV22/generalRuleForm @R1.V1 c1` |''',
    ),
    row(
      'R7.19',
      'CELL-27',
      cell27,
      (t, r) {
        r.dates(2, installed: '2020-02-29');
        r.date = d('2023-02-28');
      },
      ['critical/cellAge/cell-types.LV27 @R1.V1 c2'],
      line: r'''| R7.19 | CELL-27 | cell 2 installed 2020-02-29; run 2023-02-28 | critical / cellAge / `cell-types.LV27`: 2020-02-29 plus 3 years is 2023-02-29, which does not exist: 2023-02-28 | `critical/cellAge/cell-types.LV27 @R1.V1 c2` |''',
    ),
    row(
      'R7.20',
      'CELL-27',
      cell27,
      (t, r) {
        r.dates(2, installed: '2020-02-29');
        r.date = d('2023-02-27');
      },
      ['warning/cellAgeNearing/cell-types.LV27 @R1.V1 c2'],
      line: r'''| R7.20 | CELL-27 | the same; run 2023-02-27 | warning / cellAgeNearing / `cell-types.LV27` (M4) | `warning/cellAgeNearing/cell-types.LV27 @R1.V1 c2` |''',
    ),
    row(
      'R7.21',
      'CELL-27',
      cell27,
      (t, r) {
        t.levelLimit('LV28', const UndecidedLimit('cell-types.Q21'));
        r.dates(2, manufacture: const MonthDate(2020, 1, 10));
      },
      ['nj cell-types.LV28/cell-types.Q21 @R1.V1 c2'],
      line: r'''| R7.21 | CELL-27 | LV28 made undecided (`cell-types.Q21`); cell 2 manufactured 2020-01-10 | not judged `cell-types.LV28`, question `cell-types.Q21` | `nj cell-types.LV28/cell-types.Q21 @R1.V1 c2` |''',
    ),
    row(
      'R7.22',
      'M4',
      missingDate,
      (t, r) {
        r.dates(2, noManufacture: true);
      },
      ['warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c2'],
      line: r'''| R7.22 | M4 | cell 2 with no manufacture date | warning / cellManufactureDateMissing / `cell-types.GR7` | `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c2` |''',
    ),
    row(
      'R7.23',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit(
          'LV21',
          bound(
            WarningLevel.critical,
            LimitSide.high,
            true,
            '7.5',
            FormatUnit.months,
            sources: src(SourceKind.user),
          ),
        );
        r.dates(1, installed: '2023-01-15');
      },
      ['nj cell-types.LV21/notWholeCalendarCount $lv21'],
      line: r'''| R7.23 | CELL-11a | LV21 edited to 7.5 months (source `user`); cell 1 installed 2023-01-15 | not judged `cell-types.LV21`, reason `notWholeCalendarCount` | `nj cell-types.LV21/notWholeCalendarCount @R1.V1 c1` |''',
    ),
    row(
      'R7.24',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.ruleValue('GR4', const Undecided('cell-types.Q26'));
        r.dates(1, installed: '2023-07-31');
        r.date = d('2024-02-28');
      },
      ['nj cell-types.LV21/cell-types.Q26 $lv21'],
      line: r'''| R7.24 | CELL-11a | GR4 undecided (`cell-types.Q26`); cell 1 installed 2023-07-31; run 2024-02-28 | not judged `cell-types.LV21` (its time before), question `cell-types.Q26`, wouldRaise false | `nj cell-types.LV21/cell-types.Q26 @R1.V1 c1` |''',
    ),
    row(
      'R7.25',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.ruleValue('GR4', const Undecided('cell-types.Q26'));
        r.dates(1, installed: '2023-07-31');
        r.date = d('2024-02-29');
      },
      ['critical/cellAge/cell-types.LV21 $lv21'],
      line: r'''| R7.25 | CELL-11a | the same; run 2024-02-29 | critical / cellAge / `cell-types.LV21` (GR4 not needed) | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.26',
      'CELL-11a',
      cell11a,
      (t, r) {
        r.value('R2', 'V2', '58.3', cell: 1, typeKey: 'cell-types.CT22');
      },
      ['nj -/cellTypesDiffer $lv21'],
      line: r'''| R7.26 | CELL-11a | V1 = 45 about cell 1 froze CT21; V2 (row R2) = 58.3 about cell 1 froze CT22 | not judged, reason `cellTypesDiffer`, about cell 1, `what` null; V1 and V2 raise nothing (V2 by its own frozen type CT22, which has no oxygen level) | `nj -/cellTypesDiffer @R1.V1 c1` |''',
    ),
    row(
      'R7.27',
      'CELL-11a',
      cell11a,
      (t, r) {
        r.dates(
          1,
          installed: '2023-01-15',
          manufacture: const MonthDate(2023, 1, 1),
        );
        r.value('R8', 'C1', '45', cell: 1);
        r.date = d('2023-08-15');
      },
      ['critical/cellAge/cell-types.LV21 $lv21'],
      line: r'''| R7.27 | CELL-11a | cell 1 installed 2023-01-15, manufactured 2023-01-01, values V1 (R1) = 45 and C1 (R8) = 45 about it; run 2023-08-15 | one critical / cellAge, attached to V1 of R1 (the first value about the cell) | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.28',
      'CELL-23',
      cell23,
      (t, r) {
        t.ruleValue('GR6', Known(NumberRuleValue(n('31'))));
        r.dates(
          1,
          installed: '2024-12-01',
          manufacture: const MonthDate(2023, 4),
        );
        r.date = d('2025-03-30');
      },
      ['critical/cellAge/cell-types.LV22 $lv21'],
      line: r'''| R7.28 | CELL-23 | as R7.12; run 2025-03-30 | critical / cellAge / `cell-types.LV22` (a code that moves the 31st of April to the 1st of May gives 2025-04-01 and no critical warning) | `critical/cellAge/cell-types.LV22 @R1.V1 c1` |''',
    ),
    row(
      'R7.29',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit(
          'LV21',
          tolerance(WarningLevel.critical, '7', '1', false, FormatUnit.months),
        );
        r.dates(1, installed: '2023-01-15');
      },
      ['nj cell-types.LV21/ageNotABound $lv21'],
      line: r'''| R7.29 | CELL-11a | LV21 made a tolerance (centre 7 months, distance 1 month); cell 1 installed 2023-01-15 | not judged `cell-types.LV21`, reason `ageNotABound` | `nj cell-types.LV21/ageNotABound @R1.V1 c1` |''',
    ),
    row(
      'R7.30',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.ruleValue('GR5', const Undecided('cell-types.Q41'));
      },
      [],
      line: r'''| R7.30 | CELL-11a | GR5 made undecided (`cell-types.Q41`); the default dates, run 2024-06-15: no cell is in the time before a level | none: the level of the time before is needed only inside that time | none |''',
    ),
    row(
      'R7.31',
      'CELL-11a',
      cell11a,
      (t, r) {
        r.cells.remove(1);
      },
      ['nj -/cellNotInInput @R1.V1 c1'],
      line: r'''| R7.31 | CELL-11a | cell 1 not in the cells of the input | not judged, `what` null, reason `cellNotInInput`, about V1 of cell 1 | `nj -/cellNotInInput @R1.V1 c1` |''',
    ),
    row(
      'R7.32',
      'CELL-12',
      cell12,
      (t, r) {
        r.dates(1, manufacture: const MonthDate(2023, 2, 31));
      },
      ['nj -/manufactureDateNotADate $lv21'],
      line: r'''| R7.32 | CELL-12 | cell 1 manufactured 2023-02-31 | not judged, `what` null, reason `manufactureDateNotADate`, about V1 of cell 1 | `nj -/manufactureDateNotADate @R1.V1 c1` |''',
    ),
    row(
      'R7.33',
      'CELL-23',
      cell23,
      (t, r) {
        r.dates(1, manufacture: const MonthDate(2023, 13));
      },
      ['nj -/manufactureDateNotADate $lv21'],
      line: r'''| R7.33 | CELL-23 | cell 1 manufactured `2023-13` (no day) | not judged, `what` null, reason `manufactureDateNotADate`, about V1 of cell 1 | `nj -/manufactureDateNotADate @R1.V1 c1` |''',
    ),
    row(
      'R7.34',
      'CELL-33',
      cell33,
      (t, r) {
        t.levelType('LV21', const Undecided('cell-types.Q46'));
        r.dates(1, noInstallation: true);
      },
      ['critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1'],
      line: r'''| R7.34 | CELL-33 | LV21's `cellType` made undecided (`cell-types.Q46`); cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`, and nothing not judged: whatever type LV21 names, cell 1 has no date to count its age from (before decision D39 (4): not judged, with the question of its cell type) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |''',
    ),
    row(
      'R7.35',
      'M4',
      nearing,
      (t, r) {
        t.levels['cell-types.LV30'] = Trial.level(
          'LV30',
          'CT21',
          Quantity.ageFromInstallation,
          bound(
            WarningLevel.warning,
            LimitSide.high,
            true,
            '5',
            FormatUnit.months,
          ),
        );
        r71(t, r);
        r.date = d('2024-02-28');
      },
      ['warning/cellAge/cell-types.LV30 $lv21'],
      line: r'''| R7.35 | M4 | a level LV30 added: CT21, `ageFromInstallation`, warning when at or above 5 months; cell 1 installed 2023-07-31; run 2024-02-28 | warning / cellAge / `cell-types.LV30`: LV30 is reached and LV21 is neared, both at the level warning; at equal levels a level reached wins | `warning/cellAge/cell-types.LV30 @R1.V1 c1` |''',
    ),
    row(
      'R7.36',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit(
          'LV21',
          bound(
            WarningLevel.critical,
            LimitSide.low,
            true,
            '7',
            FormatUnit.months,
          ),
        );
        r71(t, r);
        r.date = d('2024-02-29');
      },
      ['critical/cellAge/cell-types.LV21 $lv21'],
      line: r'''| R7.36 | CELL-11a | LV21 made "at or below 7 months" (a bound low, the number raising); cell 1 installed 2023-07-31; run 2024-02-29 | critical / cellAge / `cell-types.LV21`: the limit date itself raises a low bound whose number raises | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.37',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit('LV21', edgeUndecided());
        r71(t, r);
        r.date = d('2024-03-01');
      },
      ['critical/cellAge/cell-types.LV21 $lv21'],
      check: (j, t, r) => expect(j.warnings.single.limit.numberRaises, isNull),
      line: r'''| R7.37 | CELL-11a | LV21 with `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31; run 2024-03-01 | critical / cellAge / `cell-types.LV21`, numberRaises null: after the limit date every answer raises it (decision D36 (1)) | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.38',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit('LV21', edgeUndecided());
        r71(t, r);
        r.date = d('2024-02-29');
      },
      [
        'warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1',
      ],
      check: (j, t, r) {
        expect(j.warnings.single.limit.numberRaises, isNull);
      },
      line: r'''| R7.38 | CELL-11a | the same; run 2024-02-29 | warning / cellAgeNearing / `cell-types.LV21`, numberRaises null: on the limit date one answer reaches the level (critical) and the other gives the time before (GR5, a warning), and the lower is recorded (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q53`, wouldRaise true: the limit may be reached | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.39',
      'M4',
      nearing,
      (t, r) {
        t.levelLimit('LV21', edgeUndecided());
        r71(t, r);
        r.date = d('2024-02-28');
      },
      ['warning/cellAgeNearing/cell-types.LV21 $lv21'],
      line: r'''| R7.39 | M4 | the same; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21`: before the limit date no answer raises it, and the time before has begun | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.40',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelType('LV21', const Undecided('cell-types.Q54'));
        r71(t, r);
        r.date = d('2024-02-29');
      },
      ['nj cell-types.LV21/cell-types.Q54 $lv21'],
      line: r'''| R7.40 | CELL-11a | LV21's `cellType` made undecided (`cell-types.Q54`); cell 1 installed 2023-07-31; run 2024-02-29 | not judged `cell-types.LV21`, question `cell-types.Q54`: the level is reached, and an answer that names CT22 would raise nothing | `nj cell-types.LV21/cell-types.Q54 @R1.V1 c1` |''',
    ),
    row(
      'R7.41',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit('LV21', hardwareUndecided());
        r71(t, r);
        r.date = d('2024-02-29');
      },
      ['nj cell-types.LV21/cell-types.Q55 $lv21'],
      line: r'''| R7.41 | CELL-11a | LV21's hardware made undecided (`cell-types.Q55`); cell 1 installed 2023-07-31; run 2024-02-29 | not judged `cell-types.LV21`, question `cell-types.Q55`: reached where it applies, nothing where it does not | `nj cell-types.LV21/cell-types.Q55 @R1.V1 c1` |''',
    ),
    row(
      'R7.42',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit('LV21', hardwareUndecided());
        r71(t, r);
        r.date = d('2023-09-01');
      },
      [],
      line: r'''| R7.42 | CELL-11a | the same; run 2023-09-01 | none: neither reached nor near, whether it applies or not | none |''',
    ),
    row(
      'R7.43',
      'CELL-12',
      cell12,
      (t, r) {
        t.levels.remove('cell-types.LV28');
        r.dates(2, manufacture: const MonthDate(2023, 2, 31));
      },
      [],
      line: r'''| R7.43 | CELL-12 | LV28 removed (CT22 has no level of the age from manufacture); cell 2 manufactured 2023-02-31 | none: no level would read that date | none |''',
    ),
    row(
      'R7.44',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit(
          'LV21',
          lv21Limit(
            level: const Known(WarningLevel.warning),
            numberRaises: const Undecided('cell-types.Q53'),
          ),
        );
        r71(t, r);
        r.date = d('2024-02-29');
      },
      [
        'warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1',
      ],
      line: r'''| R7.44 | CELL-11a | LV21 made a warning, its `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31; run 2024-02-29 | warning / cellAgeNearing / `cell-types.LV21`: the level reached and the time before are both warnings, and at equal levels the time before, the weaker claim, is recorded (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q53`, wouldRaise true | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.45',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit(
          'LV21',
          lv21Limit(
            level: const Known(WarningLevel.info),
            numberRaises: const Undecided('cell-types.Q53'),
          ),
        );
        r71(t, r);
        r.date = d('2024-02-29');
      },
      [
        'info/cellAge/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1',
      ],
      check: (j, t, r) {
        expect(j.warnings.single.limit.numberRaises, isNull);
      },
      line: r'''| R7.45 | CELL-11a | LV21 made an info, its `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31; run 2024-02-29 | info / cellAge / `cell-types.LV21`, numberRaises null: the level reached is lower than the time before (a warning), so it is recorded with its own cause (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q53`, wouldRaise true | `info/cellAge/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.46',
      'M4',
      nearing,
      (t, r) {
        t.levelLimit(
          'LV21',
          lv21Limit(level: const Undecided('cell-types.Q63')),
        );
        r71(t, r);
        r.date = d('2024-02-28');
      },
      ['warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1'],
      line: r'''| R7.46 | M4 | LV21's `level` undecided (`cell-types.Q63`); cell 1 installed 2023-07-31; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21`, and nothing not judged: the time before has the level of GR5 whatever the level of LV21 (decision D37 (b)) | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.47',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit(
          'LV21',
          lv21Limit(level: const Undecided('cell-types.Q63')),
        );
        r71(t, r);
        r.date = d('2024-03-01');
      },
      [
        'info/cellAge/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q63 raise @R1.V1 c1',
      ],
      line: r'''| R7.47 | CELL-11a | the same; run 2024-03-01 | info / cellAge / `cell-types.LV21`: reached under every answer, and info is the lowest level (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q63`, wouldRaise true | `info/cellAge/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q63 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.48',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.levelLimit(
          'LV21',
          lv21Limit(side: const Undecided('cell-types.Q66')),
        );
        r71(t, r);
        r.date = d('2024-02-29');
      },
      ['critical/cellAge/cell-types.LV21 @R1.V1 c1'],
      check: (j, t, r) {
        expect(j.warnings.single.limit.side, isNull);
      },
      line: r'''| R7.48 | CELL-11a | LV21's `side` undecided (`cell-types.Q66`), `numberRaises` true; cell 1 installed 2023-07-31; run 2024-02-29 | critical / cellAge / `cell-types.LV21`, side null: on the limit date both sides raise it (decision D37 (b)) | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.49',
      'M4',
      nearing,
      (t, r) {
        t.levelLimit(
          'LV21',
          lv21Limit(side: const Undecided('cell-types.Q66')),
        );
        r71(t, r);
        r.date = d('2024-02-28');
      },
      [
        'warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1',
      ],
      line: r'''| R7.49 | M4 | the same; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21`: a high side gives the time before, a low side reaches the level, and the lower is recorded (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q66`, wouldRaise true | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.50',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.kinds.remove('cell-types.CT22');
        r.typeOfCell[2] = 'cell-types.CT21';
        t.levelType('LV21', const Undecided('cell-types.Q54'));
        r71(t, r);
        r.date = d('2024-02-29');
      },
      ['critical/cellAge/cell-types.LV21 @R1.V1 c1'],
      line: r'''| R7.50 | CELL-11a | the file with one cell type, CT21, and cell 2 of that type; LV21's `cellType` undecided (`cell-types.Q54`); cell 1 installed 2023-07-31; run 2024-02-29 | critical / cellAge / `cell-types.LV21`, as a decided level: every answer of its cell type applies to cell 1 (decision D37 (b)); cell 2, installed after the run, gets nothing | `critical/cellAge/cell-types.LV21 @R1.V1 c1` |''',
    ),
    row(
      'R7.51',
      'CELL-33',
      cell33,
      (t, r) {
        t.kinds.remove('cell-types.CT22');
        r.typeOfCell[2] = 'cell-types.CT21';
        t.levelType('LV21', const Undecided('cell-types.Q54'));
        r.dates(1, noInstallation: true);
      },
      ['critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1'],
      line: r'''| R7.51 | CELL-33 | the same file; cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`, as R7.9: the cell type is not what is missing | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |''',
    ),
    row(
      'R7.52',
      'M4',
      nearing,
      (t, r) {
        t.levelLimit(
          'LV21',
          lv21Limit(
            level: const Known(WarningLevel.warning),
            side: const Undecided('cell-types.Q66'),
          ),
        );
        r71(t, r);
        r.date = d('2024-02-28');
      },
      [
        'warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1',
      ],
      line: r'''| R7.52 | M4 | LV21 made a warning, its `side` undecided (`cell-types.Q66`); cell 1 installed 2023-07-31; run 2024-02-28 | warning / cellAgeNearing / `cell-types.LV21`: a low side reaches the level (a warning, the first answer worked out), a high side gives the time before (a warning); at equal levels the time before is recorded, whatever the order of the answers (decision D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q66`, wouldRaise true | `warning/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.53',
      'CELL-33',
      cell33,
      (t, r) {
        r.dates(2, noInstallation: true);
      },
      ['critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c2'],
      line: r'''| R7.53 | CELL-33 | cell 2 (CT22, of the kind solid state) with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`, about V1 of cell 2: whatever the type of the cell (decision D39 (4)) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c2` |''',
    ),
    row(
      'R7.54',
      'CELL-33',
      cell33,
      (t, r) {
        r.dates(1, noInstallation: true, noManufacture: true);
      },
      [
        'critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1',
        'warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1',
      ],
      line: r'''| R7.54 | CELL-33 | cell 1 with no installation date and no manufacture date | critical / cellInstallationDateMissing / `cell-types.GR12`, and warning / cellManufactureDateMissing / `cell-types.GR7`: both warnings that a date is missing, each at the level of its own general rule | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1`; `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1` |''',
    ),
    row(
      'R7.55',
      'CELL-33',
      cell33,
      (t, r) {
        t.ruleValue('GR12', const Undecided('cell-types.Q71'));
        r.dates(1, noInstallation: true);
      },
      [
        'info/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1',
        'nj cell-types.GR12/cell-types.Q71 raise @R1.V1 c1',
      ],
      line: r'''| R7.55 | CELL-33 | GR12 undecided (`cell-types.Q71`); cell 1 with no installation date | info / cellInstallationDateMissing / `cell-types.GR12`: every answer of GR12 is a level, and info is the lowest (decisions D39 (6) and D37 (c)); and not judged `cell-types.GR12`, question `cell-types.Q71`, wouldRaise true | `info/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1`; `nj cell-types.GR12/cell-types.Q71 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.56',
      'CELL-33',
      cell33,
      (t, r) {
        t.generalRules.remove('cell-types.GR12');
        r.dates(1, noInstallation: true);
      },
      ['nj cell-types.GR12/generalRuleMissing @R1.V1 c1'],
      line: r'''| R7.56 | CELL-33 | GR12 absent from the file; cell 1 with no installation date | not judged `cell-types.GR12`, reason `generalRuleMissing` | `nj cell-types.GR12/generalRuleMissing @R1.V1 c1` |''',
    ),
    row(
      'R7.57',
      'CELL-33',
      cell33,
      (t, r) {
        t.ruleValue('GR12', Known(NumberRuleValue(n('17'), FormatUnit.months)));
        r.dates(1, noInstallation: true);
      },
      ['nj cell-types.GR12/generalRuleForm @R1.V1 c1'],
      line: r'''| R7.57 | CELL-33 | GR12's value made 17 months; cell 1 with no installation date | not judged `cell-types.GR12`, reason `generalRuleForm`: the rule needs a level | `nj cell-types.GR12/generalRuleForm @R1.V1 c1` |''',
    ),
    row(
      'R7.58',
      'CELL-33',
      cell33,
      (t, r) {
        r.dates(1, noInstallation: true);
        r.value('R8', 'C1', '45', cell: 1);
      },
      ['critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1'],
      line: r'''| R7.58 | CELL-33 | cell 1 with no installation date, and values V1 (R1) = 45 and C1 (R8) = 45 about it | one critical / cellInstallationDateMissing / `cell-types.GR12`, attached to V1 of R1: once per cell | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |''',
    ),
    row(
      'R7.59',
      'M4',
      nearing,
      (t, r) {
        t.ruleValue('GR5', const Undecided('cell-types.Q41'));
        r71(t, r);
        r.date = d('2024-02-28');
      },
      [
        'info/cellAgeNearing/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q41 raise @R1.V1 c1',
      ],
      line: r'''| R7.59 | M4 | GR5 undecided (`cell-types.Q41`); cell 1 installed 2023-07-31; run 2024-02-28 | info / cellAgeNearing / `cell-types.LV21`: inside the time before, every answer of GR5 is a level, and info is the lowest (decisions D39 (6) and D37 (c)); and not judged `cell-types.LV21`, question `cell-types.Q41`, wouldRaise true | `info/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q41 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.60',
      'CELL-11a',
      cell11a,
      (t, r) {
        t.ruleValue('GR5', const Undecided('cell-types.Q41'));
        t.levelLimit('LV21', edgeUndecided());
        r71(t, r);
        r.date = d('2024-02-29');
      },
      [
        'info/cellAgeNearing/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q41 raise @R1.V1 c1',
      ],
      line: r'''| R7.60 | CELL-11a | GR5 undecided (`cell-types.Q41`) and LV21's `numberRaises` undecided (`cell-types.Q53`); cell 1 installed 2023-07-31; run 2024-02-29 | info / cellAgeNearing / `cell-types.LV21`: on the limit date one answer of the edge reaches the level (critical), the other gives the time before at one of the three levels of GR5, and info is the lowest; and not judged `cell-types.LV21` twice, wouldRaise true: question `cell-types.Q53` (the part named by decision 9.34) and question `cell-types.Q41` (the general rule, decision 9.40) | `info/cellAgeNearing/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q53 raise @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q41 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.61',
      'M4',
      missingDate,
      (t, r) {
        t.ruleValue('GR7', const Undecided('cell-types.Q72'));
        r.dates(1, noManufacture: true);
      },
      [
        'info/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1',
        'nj cell-types.GR7/cell-types.Q72 raise @R1.V1 c1',
      ],
      line: r'''| R7.61 | M4 | GR7 undecided (`cell-types.Q72`); cell 1 with no manufacture date | info / cellManufactureDateMissing / `cell-types.GR7`, and not judged `cell-types.GR7`, question `cell-types.Q72`, wouldRaise true (decisions D39 (6) and D37 (c)) | `info/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1`; `nj cell-types.GR7/cell-types.Q72 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.62',
      'M4',
      nearing,
      (t, r) {
        t.levelLimit(
          'LV21',
          lv21Limit(
            level: const Known(WarningLevel.info),
            side: const Undecided('cell-types.Q66'),
          ),
        );
        r71(t, r);
        r.date = d('2024-02-28');
      },
      [
        'info/cellAge/cell-types.LV21 @R1.V1 c1',
        'nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1',
      ],
      line: r'''| R7.62 | M4 | LV21 made an info, its `side` undecided (`cell-types.Q66`); cell 1 installed 2023-07-31; run 2024-02-28, inside the time before and before the limit date | info / cellAge / `cell-types.LV21`, side null: a low side reaches the level (info), a high side gives the time before (GR5, a warning), and the lower is recorded with its own cause, which the high side does not give (decision D39 (7)); and not judged `cell-types.LV21`, question `cell-types.Q66`, wouldRaise true | `info/cellAge/cell-types.LV21 @R1.V1 c1`; `nj cell-types.LV21/cell-types.Q66 raise @R1.V1 c1` |''',
    ),
    row(
      'R7.63',
      'CELL-33',
      cell33,
      (t, r) {
        t.levels.remove('cell-types.LV21');
        r.dates(1, noInstallation: true);
      },
      ['critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1'],
      line: r'''| R7.63 | CELL-33 | LV21 removed (CT21 has no level of the age from installation); cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`: the warning does not depend on a level of the age from installation ("whatever its type", decision D39 (4)) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1` |''',
    ),
    row(
      'R7.64',
      'CELL-33',
      cell33,
      (t, r) {
        r.typeOfCell[1] = 'cell-types.CT99';
        r.dates(1, noInstallation: true);
      },
      [
        'critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1',
        'nj -/cellTypeUnknown @R1.V1 c1',
      ],
      line: r'''| R7.64 | CELL-33 | V1 = 45 about cell 1 froze `cell-types.CT99`, a type the file does not have; cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`, and not judged, reason `cellTypeUnknown`, once: the warning of a missing date is given from the dates of the cell alone, whatever its type (decision D39 (4); before this row, only the entry not judged) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1`; `nj -/cellTypeUnknown @R1.V1 c1` |''',
    ),
    row(
      'R7.65',
      'CELL-33',
      cell33,
      (t, r) {
        r.value('R2', 'V2', '58.3', cell: 1, typeKey: 'cell-types.CT22');
        r.dates(1, noInstallation: true);
      },
      [
        'critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1',
        'nj -/cellTypesDiffer @R1.V1 c1',
      ],
      line: r'''| R7.65 | CELL-33 | as R7.26 (cell 1 froze CT21 and CT22); cell 1 with no installation date | critical / cellInstallationDateMissing / `cell-types.GR12`, and not judged, reason `cellTypesDiffer`: whatever its type (decision D39 (4); before this row, only the entry not judged) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1`; `nj -/cellTypesDiffer @R1.V1 c1` |''',
    ),
    row(
      'R7.66',
      'M4',
      missingDate,
      (t, r) {
        r.typeOfCell[1] = 'cell-types.CT99';
        r.dates(1, noManufacture: true);
      },
      [
        'warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1',
        'nj -/cellTypeUnknown @R1.V1 c1',
      ],
      line: r'''| R7.66 | M4 | V1 = 45 about cell 1 froze `cell-types.CT99`; cell 1 with no manufacture date | warning / cellManufactureDateMissing / `cell-types.GR7`, and not judged, reason `cellTypeUnknown`, once: for every cell (rule 6) | `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1`; `nj -/cellTypeUnknown @R1.V1 c1` |''',
    ),
    row(
      'R7.67',
      'M4',
      missingDate,
      (t, r) {
        r.value('R2', 'V2', '58.3', cell: 1, typeKey: 'cell-types.CT22');
        r.dates(1, noManufacture: true);
      },
      [
        'warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1',
        'nj -/cellTypesDiffer @R1.V1 c1',
      ],
      line: r'''| R7.67 | M4 | as R7.26 (cell 1 froze CT21 and CT22); cell 1 with no manufacture date | warning / cellManufactureDateMissing / `cell-types.GR7`, and not judged, reason `cellTypesDiffer`: for every cell (rule 6) | `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1`; `nj -/cellTypesDiffer @R1.V1 c1` |''',
    ),
    row(
      'R7.68',
      'CELL-33',
      cell33,
      (t, r) {
        r.typeOfCell[1] = 'cell-types.CT99';
        r.value('R2', 'V2', '58.3', cell: 1);
        r.dates(1, noInstallation: true, noManufacture: true);
      },
      [
        'critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1',
        'warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1',
        'nj -/cellTypeUnknown @R1.V1 c1',
        'nj -/cellTypeUnknown @R2.V2 c1',
      ],
      line: r'''| R7.68 | CELL-33 | V1 = 45 and V2 = 58.3 about cell 1 froze `cell-types.CT99`; cell 1 with no installation date and no manufacture date | critical / cellInstallationDateMissing / `cell-types.GR12` and warning / cellManufactureDateMissing / `cell-types.GR7`, each once for the cell, about its first value, though two values are about it (rules 6 and 7); and not judged, reason `cellTypeUnknown`, at each value, whose levels cannot be chosen (R4) | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1`; `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1`; `nj -/cellTypeUnknown @R1.V1 c1`; `nj -/cellTypeUnknown @R2.V2 c1` |''',
    ),
    row(
      'R7.69',
      'CELL-33',
      cell33,
      (t, r) {
        r.value('R2', 'V2', '58.3', cell: 1, typeKey: 'cell-types.CT22');
        r.dates(1, noInstallation: true, noManufacture: true);
      },
      [
        'critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1',
        'warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1',
        'nj -/cellTypesDiffer @R1.V1 c1',
      ],
      line: r'''| R7.69 | CELL-33 | as R7.26 (V1 about cell 1 froze CT21, V2 about cell 1 froze CT22); cell 1 with no installation date and no manufacture date | critical / cellInstallationDateMissing / `cell-types.GR12` and warning / cellManufactureDateMissing / `cell-types.GR7`, each once for the cell, about its first value, though two values are about it (rules 6 and 7); and not judged, reason `cellTypesDiffer`, once | `critical/cellInstallationDateMissing/cell-types.GR12 @R1.V1 c1`; `warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c1`; `nj -/cellTypesDiffer @R1.V1 c1` |''',
    ),
  ]);

  group('the calendar of decision E', () {
    CalendarCount months(int count) =>
        CalendarCount(BigInt.from(count), years: false);
    CalendarCount years(int count) =>
        CalendarCount(BigInt.from(count), years: true);

    test('a day that does not exist becomes the last day of its month', () {
      expect(addCount(d('2023-08-31'), months(18)), d('2025-02-28'));
      expect(addCount(d('2023-07-31'), months(7)), d('2024-02-29'));
      expect(addCount(d('2020-02-29'), years(3)), d('2023-02-28'));
      expect(addCount(d('2024-02-29'), years(4)), d('2028-02-29'));
      expect(addCount(d('2024-03-31'), months(-1)), d('2024-02-29'));
      expect(addCount(d('2024-01-31'), months(11)), d('2024-12-31'));
      expect(addCount(d('2024-12-15'), months(1)), d('2025-01-15'));
    });

    test('a date out of what YYYY-MM-DD writes is null, never a throw', () {
      expect(addCount(CalendarDate.maximum, months(1)), isNull);
      expect(addCount(CalendarDate.minimum, months(-1)), isNull);
      expect(addCount(d('2024-01-01'), years(1 << 40)), isNull);
    });

    test('a count is whole months or whole years only', () {
      expect(CalendarCount.of(n('7'), FormatUnit.months), months(7));
      expect(CalendarCount.of(n('7.0'), FormatUnit.years), years(7));
      expect(CalendarCount.of(n('7.5'), FormatUnit.months), isNull);
      expect(CalendarCount.of(n('7'), FormatUnit.seconds), isNull);
    });

    test('judgeCellAge reads the date it is given, never a clock', () {
      final t = Trial();
      final cell = Run.cell(1, 1, installed: '2023-07-31');
      final past = judgeCellAge(
        cell,
        'cell-types.CT21',
        t.cellTypes(),
        d('2023-09-01'),
      );
      final later = judgeCellAge(
        cell,
        'cell-types.CT21',
        t.cellTypes(),
        d('2024-03-01'),
      );
      expect(past.warnings, isEmpty);
      expect(later.warnings.single.cause, WarningCause.cellAge);
      expect(later.warnings.single.place, const RunPlace(cellId: 1));
    });

    test('judgeCellAge with a type key that the file does not have gives '
        'the warning of a missing date, whatever its type (CELL-33, $cell33; '
        'decision D39 (4)), and says once that its ages are not judged '
        '(rules.md, R7, rules 7 and 11)', () {
      final judged = judgeCellAge(
        Run.cell(1, 1, installed: null, manufacture: null),
        'cell-types.CT99',
        Trial().cellTypes(),
        d('2024-06-15'),
      );
      expect(
        [for (final w in judged.warnings) (w.level, w.cause, w.limit.key)],
        [
          (
            WarningLevel.critical,
            WarningCause.cellInstallationDateMissing,
            'cell-types.GR12',
          ),
          (
            WarningLevel.warning,
            WarningCause.cellManufactureDateMissing,
            'cell-types.GR7',
          ),
        ],
      );
      expect(judged.notJudged, [
        const NotJudged(
          place: RunPlace(cellId: 1),
          what: null,
          why: Because(NotJudgedReason.cellTypeUnknown),
        ),
      ]);
    });

    test('judgeCellAge with a type key that the file does not have says so, '
        'once, and judges nothing else for a cell with both dates (rules.md, '
        'R7, rule 11)', () {
      final judged = judgeCellAge(
        Run.cell(1, 1, installed: '2020-01-01'),
        'cell-types.CT99',
        Trial().cellTypes(),
        d('2024-06-15'),
      );
      expect(judged.warnings, isEmpty);
      expect(judged.notJudged, [
        const NotJudged(
          place: RunPlace(cellId: 1),
          what: null,
          why: Because(NotJudgedReason.cellTypeUnknown),
        ),
      ]);
    });
  });
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
