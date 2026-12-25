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

// The test that the gate of milestone M4 names (docs/step-7/gates.md, M4:
// "Tests of each warning date, for today and for a run in the past"): the
// dates of the age warnings of a cell, on the REAL generated cell types file
// of assets/checklists/, decoded as shipped.
//
// No number, level or unit of a rebreather is typed here. Each expected
// number of months or years and each expected level is read out of the
// quoted sentence of REQUIREMENTS.md at test time (the way of
// test/rules/shipped_levels_test.dart): a pattern holds no digit of its own.
// The dates of the cells and of the runs are TEST FIXTURES, invented; the
// expected days are computed here from those fixtures and the numbers of the
// sentences, with the calendar of decision D35 (a day that does not exist in
// its month is the last day of that month), independently of lib/rules.
//
// The sentence of L179 that the warning "is shown on the home screen,
// during the checklist and as a notification" is quoted below without the
// number of its requirement: a rule shows nothing and sends nothing, so the
// test of the home screen and the test of the scheduler will name it
// (decision D41 (m)).
//
// "Today" is an input of the rules (judgeCellAge with the date of the day,
// docs/step-7/rules.md, 2.9): each day below stands for a today. The
// judgement of a run dated in the past is DECIDED by his answer to the
// follow-up FU2 of docs/step-7/questions-for-arnaud.md (line 59: "For a
// paper checklist that you type today and that is dated 2026-03-15, the
// application judges: a) the age of the cell on 2026-03-15, the date written
// on the checklist; b) the age of the cell on the day you type it. a or
// b."; his words, line 61: "a"), which settles his R4: the age is judged at
// the date of the run. Its tests name no requirement: REQUIREMENTS.md has
// no sentence that says which day is used (docs/step-7/reviews/
// answers-2026-12-25/check-of-the-readings.md, FU2).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import '../rules/support/age_dates.dart';
import '../rules/support/shipped.dart';
import '../rules/support/trial.dart';

// ------------------------------------------------- the sentences quoted

const endOfLife =
    'L179: "We need to display a warning when the cells are nearing '
    'their end of life. The warning is shown on the home screen, during the '
    'checklist and as a notification."';
const startsBefore =
    'L179: "It starts 1 month before the limit, which seems sufficient to '
    'order new cells:"';
const twoLevels =
    'L179: "an info (blue) during that month, then a warning (orange) at the '
    'limit."';
const threeLimits =
    'L179: "It applies to the three age limits (installation, manufacture, '
    'solid state)."';
const notification =
    'L179: "The notification is sent once per cell and per limit, when the '
    'month before the limit starts."';
const installationLimit =
    'L146: "The limit is 12 months from the date of installation by '
    'default"';
const manufactureLimit =
    'L147: "Age from the date of manufacture: a second warning at 18 months '
    'from the date of manufacture."';
const solidLimit =
    'L151: "we start with a 5 year limit, counted from the date of '
    'installation."';
const noDay =
    'L135: "When the date has no day, the limit counts from the 28 of that '
    'month."';
const noManufacture =
    'L135: "When a cell has no manufacture date, the warning from the '
    'manufacture date cannot be shown: a warning tells the user that the '
    'cell is missing its manufacture date,"';
const staysWhileEmpty = 'L135: "and it stays as long as the date is empty."';
const noManufactureInfo =
    'L135: "it stays as long as the date is empty. It is an info (blue)."';
const noInstallation =
    'L135: "A cell without an installation date gets a warning that says so. '
    'It is an info (blue)"';

/// The quote of [sentence], after checking that its line of
/// REQUIREMENTS.md holds it word for word.
String quote(String sentence) {
  expectQuoted(sentence);
  return RegExp(r'^L\d+: "(.*)"$').firstMatch(sentence)!.group(1)!;
}

/// The match of [pattern] in the quote of [sentence]. The pattern holds no
/// digit: what it reads is in the sentence.
RegExpMatch read(String sentence, String pattern) {
  expect(
    pattern.replaceAll(r'\d', ''),
    isNot(contains(RegExp('(?<![A-Za-z])[0-9]'))),
    reason: 'a pattern holds no digit: the number comes from the sentence',
  );
  final m = RegExp(pattern).firstMatch(quote(sentence));
  expect(m, isNotNull, reason: '$pattern does not read $sentence');
  return m!;
}

/// English to the levels of the format.
const levelWords = {
  'info': WarningLevel.info,
  'warning': WarningLevel.warning,
  'critical warning': WarningLevel.critical,
};

/// A number of months read out of a sentence: "`n` month(s)" or "`n`
/// year(s)", a year being the months of Dart's calendar.
int monthsOf(RegExpMatch m) {
  final count = int.parse(m.namedGroup('n')!);
  return switch (m.namedGroup('unit')!) {
    'month' || 'months' => count,
    'year' || 'years' => count * DateTime.monthsPerYear,
    final unit => throw ArgumentError(unit),
  };
}

/// [start] plus [months] on the calendar; a day that does not exist in the
/// month reached is the last day of that month (decision D35). Computed
/// here with Dart's own DateTime, not with lib/rules.
CalendarDate plusMonths(CalendarDate start, int months) {
  final first = DateTime(start.year, start.month + months);
  final length = DateTime(first.year, first.month + 1, 0).day;
  return CalendarDate.fromDateTime(
    DateTime(first.year, first.month, start.day < length ? start.day : length),
  );
}

/// The day after [day].
CalendarDate next(CalendarDate day) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day + 1));

/// The day before [day].
CalendarDate previous(CalendarDate day) =>
    CalendarDate.fromDateTime(DateTime(day.year, day.month, day.day - 1));

/// A cell (fixture) installed on [installed] and made on [manufacture].
RunCell cellOf({String? installed, MonthDate? manufacture}) => RunCell(
  cellId: 1,
  position: 1,
  installationDate: installed == null ? null : d(installed),
  manufacture: manufacture,
);

void main() {
  final file = shippedCellTypes();
  final galvanic = typeOfKind(file, CellKind.galvanic);
  final solid = typeOfKind(file, CellKind.solidState);

  /// The one level of [type] and [quantity] of the shipped file.
  CellLevel levelOf(String type, Quantity quantity) => file.levels.singleWhere(
    (l) => l.cellType == Known<String?>(type) && l.quantity == quantity,
  );

  /// The month before a limit, read from L179.
  int monthBefore() => monthsOf(
    read(startsBefore, r'It starts (?<n>\d+) (?<unit>month) before the limit'),
  );

  /// The level during the month before, and at the limit, read from L179.
  ({WarningLevel during, WarningLevel at}) levelsOfL179() {
    final m = read(
      twoLevels,
      r'an? (?<during>info) \(blue\) during that month, then an? '
      r'(?<at>warning) \(orange\) at the limit',
    );
    return (
      during: levelWords[m.namedGroup('during')]!,
      at: levelWords[m.namedGroup('at')]!,
    );
  }

  /// The age warning of [level] that judgeCellAge gives [cell] on [today],
  /// as (cause, level), or null.
  (WarningCause, WarningLevel)? ageWarningOn(
    RunCell cell,
    String type,
    CellLevel level,
    CalendarDate today,
  ) {
    final found = [
      for (final w in judgeCellAge(cell, type, file, today).warnings)
        if (w.limit.key == level.id) (w.cause, w.level),
    ];
    expect(found.length, lessThanOrEqualTo(1));
    return found.firstOrNull;
  }

  /// Checks one age limit of [cell] of [type]: its level [level] is reached
  /// on [limit]; the month before starts [monthBefore] months earlier.
  /// Nothing the day before the time before starts; the info from its first
  /// day to the day before the limit; the warning on the limit day, the day
  /// after, a month after and a year after; the same days from
  /// ageLimitDates; and the two functions agree on every day from a month
  /// before the time before to a year after the limit.
  void expectWarningDates(
    RunCell cell,
    String type,
    CellLevel level,
    CalendarDate limit,
  ) {
    final levels = levelsOfL179();
    final starts = plusMonths(limit, -monthBefore());
    expect(ageWarningOn(cell, type, level, previous(starts)), isNull);
    for (final day in [starts, next(starts), previous(limit)]) {
      expect(ageWarningOn(cell, type, level, day), (
        WarningCause.cellAgeNearing,
        levels.during,
      ), reason: 'on $day');
    }
    final yearAfter = plusMonths(limit, DateTime.monthsPerYear);
    for (final day in [
      limit,
      next(limit),
      plusMonths(limit, monthBefore()),
      yearAfter,
    ]) {
      expect(ageWarningOn(cell, type, level, day), (
        WarningCause.cellAge,
        levels.at,
      ), reason: 'on $day');
    }
    final dates = expectAgeDatesAgree(
      cell,
      type,
      file,
      from: plusMonths(starts, -monthBefore()),
      to: yearAfter,
    );
    final entries = [
      for (final e in dates.limits)
        if (e.levelKey == level.id) e,
    ];
    expect(entries, hasLength(1), reason: 'one entry per cell and limit');
    expect(
      entries.single.schedule,
      isA<AgeDated>()
          .having(
            (s) => s.nearingFrom,
            'the first day of the month',
            AgeDayGiven(starts),
          )
          .having(
            (s) => s.nearingLevel,
            'its level',
            AgeWarningLevel(levels.during),
          )
          .having((s) => s.reachedFrom, 'the limit day', AgeDayGiven(limit))
          .having(
            (s) => s.reachedLevel,
            'its level',
            AgeWarningLevel(levels.at),
          ),
    );
  }

  final installed = levelOf(galvanic, Quantity.ageFromInstallation);
  final manufactured = levelOf(galvanic, Quantity.ageFromManufacture);
  final solidInstalled = levelOf(solid, Quantity.ageFromInstallation);
  final solidManufactured = levelOf(solid, Quantity.ageFromManufacture);

  group('the warning dates of a galvanic cell', () {
    // Fixture: installed on the 31st, so that 12 months later is a 31st
    // and the month before is a month of 31 days.
    final cell = cellOf(
      installed: '2024-01-31',
      manufacture: const MonthDate(2023, 8, 31),
    );

    test('CHK-43 $startsBefore CHK-44 $twoLevels the age from installation: '
        'nothing the day before the month before the limit of the sentence '
        '($installationLimit), the info from its first day to the day before '
        'the limit, the warning on the limit day and after', () {
      final limit = plusMonths(
        cell.installationDate!,
        monthsOf(
          read(
            installationLimit,
            r'The limit is (?<n>\d+) (?<unit>months) from the date of '
            r'installation',
          ),
        ),
      );
      expectWarningDates(cell, galvanic, installed, limit);
    });

    test('CHK-43 $startsBefore CHK-44 $twoLevels the age from manufacture: '
        'the same, from the limit of the sentence ($manufactureLimit); a '
        'limit on a day that the month does not have falls on its last day '
        '(decision D35)', () {
      final limit = plusMonths(
        d('2023-08-31'),
        monthsOf(
          read(
            manufactureLimit,
            r'a second warning at (?<n>\d+) (?<unit>months) from the date of '
            r'manufacture',
          ),
        ),
      );
      expectWarningDates(cell, galvanic, manufactured, limit);
    });

    test('CHK-43 $startsBefore CHK-44 $twoLevels the age from a manufacture '
        'date without day counts from the day of the sentence ($noDay)', () {
      final day = int.parse(
        read(
          noDay,
          r'the limit counts from the (?<n>\d+) of that month',
        ).namedGroup('n')!,
      );
      final noDayCell = cellOf(
        installed: '2024-01-31',
        manufacture: const MonthDate(2023, 8),
      );
      final limit = plusMonths(
        CalendarDate.fromDateTime(DateTime(2023, 8, day)),
        monthsOf(
          read(
            manufactureLimit,
            r'a second warning at (?<n>\d+) (?<unit>months) from the date of '
            r'manufacture',
          ),
        ),
      );
      expectWarningDates(noDayCell, galvanic, manufactured, limit);
    });

    test('$endOfLife (the number of its requirement is named by the test '
        'of the home screen and the test of the scheduler, decision D41 (m)) '
        'inside the month before its limit, the cell '
        'gets the info of a cell nearing its end of life from the function '
        'of the home screen (judgeCellAge, with the date of the day), from '
        'the function of a checklist (judgeRun, with the date of the run), '
        'and the day of its notification from ageLimitDates', () {
      read(endOfLife, r'when the (?<who>cells) are nearing');
      final limit = plusMonths(
        cell.installationDate!,
        monthsOf(
          read(
            installationLimit,
            r'The limit is (?<n>\d+) (?<unit>months) from the date of '
            r'installation',
          ),
        ),
      );
      final starts = plusMonths(limit, -monthBefore());
      final levels = levelsOfL179();
      expect(ageWarningOn(cell, galvanic, installed, starts), (
        WarningCause.cellAgeNearing,
        levels.during,
      ));
      final run = Run()
        ..date = starts
        ..cells = {1: cell}
        ..typeOfCell = {1: galvanic}
        ..value('R1', 'V1', null, cell: 1);
      final inRun = [
        for (final w in judgeRun(
          inputWith(run, probeTrial(file), file),
        ).warnings)
          if (w.limit.key == installed.id) (w.cause, w.level),
      ];
      expect(inRun, [(WarningCause.cellAgeNearing, levels.during)]);
      final dated = ageLimitDates(
        cell,
        galvanic,
        file,
      ).limits.singleWhere((e) => e.levelKey == installed.id);
      expect((dated.schedule as AgeDated).nearingFrom, AgeDayGiven(starts));
    });
  });

  group('the warning dates of a solid state sensor', () {
    // Fixture: installed on the 29th of February, so that whole years
    // later the day does not exist.
    final cell = cellOf(
      installed: '2020-02-29',
      manufacture: const MonthDate(2019, 12, 1),
    );

    test('CHK-43 $startsBefore CHK-44 $twoLevels the limit of the sentence '
        '($solidLimit): nothing the day before the month before it, the info '
        'during that month, the warning on the limit day and after', () {
      final limit = plusMonths(
        cell.installationDate!,
        monthsOf(
          read(
            solidLimit,
            r'we start with a (?<n>\d+) (?<unit>year) limit, counted from the '
            r'date of installation',
          ),
        ),
      );
      expectWarningDates(cell, solid, solidInstalled, limit);
    });

    test('present behaviour, not decided (Q2): its age from manufacture is '
        'left open by the draft sheet, so nothing is dated or scheduled for '
        'it, with the question of the sheet', () {
      final question = (solidManufactured.limit as UndecidedLimit).question;
      final dated = ageLimitDates(
        cell,
        solid,
        file,
      ).limits.singleWhere((e) => e.levelKey == solidManufactured.id);
      expect(dated.schedule, AgeNotDated(WaitsFor(question)));
      expectAgeDatesAgree(
        cell,
        solid,
        file,
        from: d('2019-12-01'),
        to: d('2026-12-31'),
      );
    });
  });

  test('CHK-45 $threeLimits CHK-46 $notification each of the three age '
      'limits gives one dated entry per cell, whose first day of the month '
      'before is the day of its notification, computed here from the '
      'sentences', () {
    final words = read(
      threeLimits,
      r'the three age limits \((?<a>installation), (?<b>manufacture), '
      r'(?<c>solid state)\)',
    );
    final g = cellOf(
      installed: '2024-01-31',
      manufacture: const MonthDate(2023, 8, 31),
    );
    final s = cellOf(
      installed: '2020-02-29',
      manufacture: const MonthDate(2019, 12, 1),
    );
    // Each limit of the sentence of L179, with its cell, its level and its
    // limit day, computed from its own sentence and the dates of the cell.
    final limits = {
      'installation': (
        g,
        galvanic,
        installed,
        plusMonths(
          g.installationDate!,
          monthsOf(
            read(
              installationLimit,
              r'The limit is (?<n>\d+) (?<unit>months) from the date of '
              r'installation',
            ),
          ),
        ),
      ),
      'manufacture': (
        g,
        galvanic,
        manufactured,
        plusMonths(
          d('2023-08-31'),
          monthsOf(
            read(
              manufactureLimit,
              r'a second warning at (?<n>\d+) (?<unit>months) from the date '
              r'of manufacture',
            ),
          ),
        ),
      ),
      'solid state': (
        s,
        solid,
        solidInstalled,
        plusMonths(
          s.installationDate!,
          monthsOf(
            read(
              solidLimit,
              r'we start with a (?<n>\d+) (?<unit>year) limit, counted from '
              r'the date of installation',
            ),
          ),
        ),
      ),
    };
    for (final word in [
      words.namedGroup('a')!,
      words.namedGroup('b')!,
      words.namedGroup('c')!,
    ]) {
      final (cell, type, level, limit) = limits[word]!;
      final entries = ageLimitDates(
        cell,
        type,
        file,
      ).limits.where((e) => e.levelKey == level.id);
      expect(entries, hasLength(1), reason: word);
      final schedule = entries.single.schedule as AgeDated;
      expect(
        schedule.nearingFrom,
        AgeDayGiven(plusMonths(limit, -monthBefore())),
        reason: word,
      );
      expect(schedule.reachedFrom, AgeDayGiven(limit), reason: word);
    }
  });

  group('the info of a missing date', () {
    WarningLevel levelOfInfo() =>
        levelWords[read(
          noManufactureInfo,
          r'It is an? (?<level>info) \(blue\)\.',
        ).namedGroup('level')]!;

    /// The warnings of [cause] that judgeCellAge gives [cell] on [today].
    List<WarningLevel> missing(
      RunCell cell,
      String type,
      WarningCause cause,
      CalendarDate today,
    ) => [
      for (final w in judgeCellAge(cell, type, file, today).warnings)
        if (w.cause == cause) w.level,
    ];

    test('CELL-24 $noManufacture CELL-25 $staysWhileEmpty CELL-26 '
        '$noManufactureInfo a galvanic cell without manufacture date gets '
        'the info that says so on every day, and no date of its age from '
        'manufacture; with its date, the info is gone', () {
      final cell = cellOf(installed: '2024-01-31');
      for (final today in ['2020-01-01', '2024-01-31', '2030-06-15']) {
        expect(
          missing(
            cell,
            galvanic,
            WarningCause.cellManufactureDateMissing,
            d(today),
          ),
          [levelOfInfo()],
          reason: today,
        );
        expect([
          for (final w in judgeCellAge(cell, galvanic, file, d(today)).warnings)
            if (w.limit.key == manufactured.id) w,
        ], isEmpty);
      }
      final dated = ageLimitDates(
        cell,
        galvanic,
        file,
      ).limits.singleWhere((e) => e.levelKey == manufactured.id);
      expect(
        dated.schedule,
        const AgeNoDate(WarningCause.cellManufactureDateMissing),
      );
      final withDate = cellOf(
        installed: '2024-01-31',
        manufacture: const MonthDate(2023, 8),
      );
      expect(
        missing(
          withDate,
          galvanic,
          WarningCause.cellManufactureDateMissing,
          d('2024-01-31'),
        ),
        isEmpty,
      );
    });

    test('present behaviour, not decided (Q4): a solid state sensor without '
        'manufacture date gets the same info (rules.md, open point O2, the '
        'reading that warns more)', () {
      final cell = cellOf(installed: '2024-01-31');
      expect(
        missing(
          cell,
          solid,
          WarningCause.cellManufactureDateMissing,
          d('2024-06-01'),
        ),
        missing(
          cell,
          galvanic,
          WarningCause.cellManufactureDateMissing,
          d('2024-06-01'),
        ),
      );
    });

    test('present behaviour, not decided (Q2, Q4): for a solid state '
        'sensor without manufacture date, the function of the dates says '
        'that its age from manufacture waits for the question of the sheet, '
        'not that the date is missing; the function of the home screen gives '
        'the info of the missing date and nothing of that level', () {
      final question = (solidManufactured.limit as UndecidedLimit).question;
      final cell = cellOf(installed: '2024-01-31');
      final dated = ageLimitDates(
        cell,
        solid,
        file,
      ).limits.singleWhere((e) => e.levelKey == solidManufactured.id);
      expect(dated.schedule, AgeNotDated(WaitsFor(question)));
      for (final today in ['2020-01-01', '2024-06-01', '2030-06-15']) {
        final judged = judgeCellAge(cell, solid, file, d(today));
        expect(
          [
            for (final w in judged.warnings)
              if (w.cause == WarningCause.cellManufactureDateMissing) w.level,
          ],
          [levelOfInfo()],
          reason: today,
        );
        expect(
          [
            for (final w in judged.warnings)
              if (w.limit.key == solidManufactured.id) w,
            for (final j in judged.notJudged)
              if (j.what == solidManufactured.id) j,
          ],
          isEmpty,
          reason: today,
        );
      }
      expectAgeDatesAgree(
        cell,
        solid,
        file,
        from: d('2023-12-01'),
        to: d('2030-12-31'),
      );
    });

    test('$noInstallation a galvanic cell and a solid state sensor without '
        'installation date get that info on every day, and no date of their '
        'age from installation', () {
      final level =
          levelWords[read(
            noInstallation,
            r'It is an? (?<level>info) \(blue\)',
          ).namedGroup('level')]!;
      final cell = cellOf(manufacture: const MonthDate(2023, 8, 31));
      for (final (type, age) in [
        (galvanic, installed),
        (solid, solidInstalled),
      ]) {
        for (final today in ['2020-01-01', '2024-01-31', '2030-06-15']) {
          expect(
            missing(
              cell,
              type,
              WarningCause.cellInstallationDateMissing,
              d(today),
            ),
            [level],
            reason: '$type $today',
          );
        }
        final dated = ageLimitDates(
          cell,
          type,
          file,
        ).limits.singleWhere((e) => e.levelKey == age.id);
        expect(
          dated.schedule,
          const AgeNoDate(WarningCause.cellInstallationDateMissing),
        );
      }
    });
  });

  group('a run dated in the past', () {
    // Fixture: a galvanic cell installed on 2024-01-31; the dates of its
    // warnings are those of the first group.
    final cell = cellOf(
      installed: '2024-01-31',
      manufacture: const MonthDate(2023, 8, 31),
    );

    List<(WarningCause, WarningLevel)> ageInRun(CalendarDate date) {
      final run = Run()
        ..date = date
        ..cells = {1: cell}
        ..typeOfCell = {1: galvanic}
        ..value('R1', 'V1', null, cell: 1);
      return [
        for (final w in judgeRun(
          inputWith(run, probeTrial(file), file),
        ).warnings)
          if (w.limit.key == installed.id) (w.cause, w.level),
      ];
    }

    test('decided by FU2 (his "a", questions-for-arnaud.md line 61: the age '
        'on the date written on the checklist): a run is judged at its own '
        'date, not at the date it is typed: a run dated before the month '
        'before the limit of its cell records no age warning, though the '
        'same cell is past its limit on the day the run is typed', () {
      final dates = ageLimitDates(
        cell,
        galvanic,
        file,
      ).limits.singleWhere((e) => e.levelKey == installed.id);
      final schedule = dates.schedule as AgeDated;
      final typedOn = next((schedule.reachedFrom as AgeDayGiven).day!);
      expect(
        ageWarningOn(cell, galvanic, installed, typedOn)?.$1,
        WarningCause.cellAge,
      );
      expect(
        ageInRun(previous((schedule.nearingFrom! as AgeDayGiven).day!)),
        isEmpty,
      );
    });

    test('decided by FU2 (his "a", questions-for-arnaud.md line 61): a run '
        'dated inside the month before the limit records the warning of that month, and a run dated '
        'on the limit day records the warning of the limit, each at its own '
        'date, whatever the day it is typed', () {
      final schedule =
          ageLimitDates(
                cell,
                galvanic,
                file,
              ).limits.singleWhere((e) => e.levelKey == installed.id).schedule
              as AgeDated;
      expect(ageInRun((schedule.nearingFrom! as AgeDayGiven).day!), [
        (
          WarningCause.cellAgeNearing,
          (schedule.nearingLevel! as AgeWarningLevel).level,
        ),
      ]);
      expect(ageInRun((schedule.reachedFrom as AgeDayGiven).day!), [
        (WarningCause.cellAge, schedule.reachedLevel.level),
      ]);
    });
  });
}
