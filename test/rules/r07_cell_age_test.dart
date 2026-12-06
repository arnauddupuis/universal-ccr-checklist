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
const cell27 = 'L151: "A solid state sensor past its limit is a warning."';
const missingDate =
    'L135: "When a cell has no manufacture date, the warning from the '
    'manufacture date cannot be shown"';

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
    row('R7.1', 'CELL-11a', cell11a, (t, r) {
      r71(t, r);
      r.date = d('2024-02-29');
    }, ['critical/cellAge/cell-types.LV21 $lv21']),
    row('R7.2', 'CELL-11a', cell11a, (t, r) {
      r71(t, r);
      r.date = d('2024-02-28');
    }, ['warning/cellAgeNearing/cell-types.LV21 $lv21']),
    row('R7.3', 'CELL-11a', cell11a, (t, r) {
      r71(t, r);
      r.date = d('2023-12-28');
    }, []),
    row('R7.4', 'CELL-11a', cell11a, (t, r) {
      r71(t, r);
      r.date = d('2023-12-29');
    }, ['warning/cellAgeNearing/cell-types.LV21 $lv21']),
    row('R7.5', 'CELL-11a', cell11a, (t, r) {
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
    }, ['warning/cellAgeNearing/cell-types.LV21 $lv21']),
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
    ),
    row('R7.8', 'CELL-10', cell10, (t, r) {
      r.dates(1, installed: '2024-07-01');
    }, []),
    row('R7.9', 'CELL-10', cell10, (t, r) {
      r.dates(1, noInstallation: true);
    }, ['nj cell-types.LV21/noInstallationDate $lv21']),
    row('R7.10', 'CELL-23', cell23, (t, r) {
      r.dates(1, manufacture: const MonthDate(2022, 11));
      r.date = d('2024-10-17');
    }, ['critical/cellAge/cell-types.LV22 $lv21']),
    row('R7.11', 'CELL-23', cell23, (t, r) {
      r.dates(1, manufacture: const MonthDate(2022, 11));
      r.date = d('2024-10-16');
    }, ['warning/cellAgeNearing/cell-types.LV22 $lv21']),
    row('R7.12', 'CELL-23', cell23, (t, r) {
      t.ruleValue('GR6', Known(NumberRuleValue(n('31'))));
      r.dates(
        1,
        installed: '2024-12-01',
        manufacture: const MonthDate(2023, 4),
      );
      r.date = d('2025-03-29');
    }, ['warning/cellAgeNearing/cell-types.LV22 $lv21']),
    row('R7.13', 'CELL-12', cell12, (t, r) {
      r.dates(1, manufacture: const MonthDate(2022, 11, 30));
      r.date = d('2024-10-30');
    }, ['critical/cellAge/cell-types.LV22 $lv21']),
    row('R7.14', 'CELL-12', cell12, (t, r) {
      r.dates(1, manufacture: const MonthDate(2022, 11, 30));
      r.date = d('2024-10-29');
    }, ['warning/cellAgeNearing/cell-types.LV22 $lv21']),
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
    ),
    row('R7.16', 'CELL-23', cell23, (t, r) {
      t.ruleValue('GR6', const Undecided('cell-types.Q25'));
      r.dates(1, manufacture: const MonthDate(2022, 11));
    }, ['nj cell-types.LV22/cell-types.Q25 $lv21']),
    row('R7.17', 'CELL-23', cell23, (t, r) {
      t.ruleValue('GR6', const Undecided('cell-types.Q25'));
      r.dates(1, manufacture: const MonthDate(2022, 11, 30));
      r.date = d('2024-10-30');
    }, ['critical/cellAge/cell-types.LV22 $lv21']),
    row('R7.18', 'CELL-23', cell23, (t, r) {
      t.ruleValue('GR6', Known(NumberRuleValue(n('17.5'))));
      r.dates(1, manufacture: const MonthDate(2022, 11));
    }, ['nj cell-types.LV22/generalRuleForm $lv21']),
    row('R7.19', 'CELL-27', cell27, (t, r) {
      r.dates(2, installed: '2020-02-29');
      r.date = d('2023-02-28');
    }, ['critical/cellAge/cell-types.LV27 @R1.V1 c2']),
    row('R7.20', 'CELL-27', cell27, (t, r) {
      r.dates(2, installed: '2020-02-29');
      r.date = d('2023-02-27');
    }, ['warning/cellAgeNearing/cell-types.LV27 @R1.V1 c2']),
    row('R7.21', 'CELL-27', cell27, (t, r) {
      t.levelLimit('LV28', const UndecidedLimit('cell-types.Q21'));
      r.dates(2, manufacture: const MonthDate(2020, 1, 10));
    }, ['nj cell-types.LV28/cell-types.Q21 @R1.V1 c2']),
    row('R7.22', 'M4', missingDate, (t, r) {
      r.dates(2, noManufacture: true);
    }, ['warning/cellManufactureDateMissing/cell-types.GR7 @R1.V1 c2']),
    row('R7.23', 'CELL-11a', cell11a, (t, r) {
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
    }, ['nj cell-types.LV21/notWholeCalendarCount $lv21']),
    row('R7.24', 'CELL-11a', cell11a, (t, r) {
      t.ruleValue('GR4', const Undecided('cell-types.Q26'));
      r.dates(1, installed: '2023-07-31');
      r.date = d('2024-02-28');
    }, ['nj cell-types.LV21/cell-types.Q26 $lv21']),
    row('R7.25', 'CELL-11a', cell11a, (t, r) {
      t.ruleValue('GR4', const Undecided('cell-types.Q26'));
      r.dates(1, installed: '2023-07-31');
      r.date = d('2024-02-29');
    }, ['critical/cellAge/cell-types.LV21 $lv21']),
    row('R7.26', 'CELL-11a', cell11a, (t, r) {
      r.value('R2', 'V2', '58.3', cell: 1, typeKey: 'cell-types.CT22');
    }, ['nj -/cellTypesDiffer $lv21']),
    row('R7.27', 'CELL-11a', cell11a, (t, r) {
      r.dates(
        1,
        installed: '2023-01-15',
        manufacture: const MonthDate(2023, 1, 1),
      );
      r.value('R8', 'C1', '45', cell: 1);
      r.date = d('2023-08-15');
    }, ['critical/cellAge/cell-types.LV21 $lv21']),
    row('R7.28', 'CELL-23', cell23, (t, r) {
      t.ruleValue('GR6', Known(NumberRuleValue(n('31'))));
      r.dates(
        1,
        installed: '2024-12-01',
        manufacture: const MonthDate(2023, 4),
      );
      r.date = d('2025-03-30');
    }, ['critical/cellAge/cell-types.LV22 $lv21']),
    row('R7.29', 'CELL-11a', cell11a, (t, r) {
      t.levelLimit(
        'LV21',
        tolerance(WarningLevel.critical, '7', '1', false, FormatUnit.months),
      );
      r.dates(1, installed: '2023-01-15');
    }, ['nj cell-types.LV21/ageNotABound $lv21']),
    row('R7.30', 'CELL-11a', cell11a, (t, r) {
      t.ruleValue('GR5', const Undecided('cell-types.Q41'));
    }, []),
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
  });
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
