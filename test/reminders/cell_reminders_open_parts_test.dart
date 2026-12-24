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

// Decision D42 (f): "one test for each open part of a schedule that goes
// through the scheduler's own reading of ageLimitDates (open edge, GR4, GR5
// absent, a level of 0 months, the low side); nearingFrom given is never
// without a day; the scheduler uses only the default importance."
//
// Each case changes the invented file "F" as its row of R13
// (docs/step-7/rules.md) does, and runs the scheduler over a real database
// and the fake phone: what is remembered and what the phone holds are the
// scheduler's reading of ageLimitDates, not a copy of it. TEST FIXTURES,
// INVENTED: the cells, the dates and the moments. The cell is installed
// 2023-07-31 with no manufacture date (LV22 then has no day), so that only
// LV21 can call for a reminder: by R13.1 to R13.10 its time before starts
// 2023-12-29 and its limit date is 2024-02-29.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as ldb;
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/platform/notifications/notifications.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import '../rules/support/shipped.dart';
import '../rules/support/trial.dart';
import 'support.dart';

void main() {
  final now = at(d('2023-12-01'), 12, 0);

  /// The scheduler of a bench on [t] at [moment], with one cell of CT21
  /// installed on [installed] on a unit with [options]; what it remembered
  /// and the texts that it called.
  Future<(Bench, List<String>, FixtureTexts)> pass(
    Trial t, {
    DateTime? moment,
    String installed = '2023-07-31',
    Set<String> options = const {},
  }) async {
    final b = await Bench.open(
      moment ?? now,
      file: t.cellTypes(),
      options: options,
    );
    final texts = FixtureTexts();
    b.texts = texts;
    await b.addCell(installed: installed);
    await b.scheduler.run();
    for (final n in [
      ...b.phone.scheduled.map((s) => s.content),
      ...b.phone.shown,
    ]) {
      expect(n.channel.importance, NotificationImportance.defaultImportance);
    }
    return (b, await b.remembered(), texts);
  }

  group('D42 (f), through the scheduler:', () {
    test('the file as it is: scheduled on 2023-12-29 (R13)', () async {
      final (b, rows, _) = await pass(Trial());
      expect(rows, [matches(r'^c\d+ LV21 2023-12-29 scheduled$')]);
      expect(b.phone.scheduled.single.day, d('2023-12-29'));
    });

    test('an open edge (R13.10): the day is given under both answers, so '
        'it is scheduled (D41 (h))', () async {
      final t = Trial()
        ..levelLimit(
          'LV21',
          lv21('7', numberRaises: const Undecided('cell-types.Q53')),
        );
      final (_, rows, texts) = await pass(t);
      expect(rows, [matches(r'^c\d+ LV21 2023-12-29 scheduled$')]);
      expect(
        texts.written.single.reachedFrom,
        const AgeDayNotDecided(WaitsFor('cell-types.Q53')),
      );
    });

    test('an open edge: shown at once the day before the limit date, and '
        'not on the limit date, the first day one answer reaches the limit '
        '(rules.md, 2.9)', () async {
      final t = Trial()
        ..levelLimit(
          'LV21',
          lv21('7', numberRaises: const Undecided('cell-types.Q53')),
        );
      final (dayBefore, rowsBefore, _) = await pass(
        t,
        moment: at(d('2024-02-28'), 23, 59),
      );
      expect(rowsBefore, [matches(r'^c\d+ LV21 2023-12-29 shown$')]);
      expect(dayBefore.shade(), hasLength(1));
      final (onLimit, rowsOn, _) = await pass(
        t,
        moment: at(d('2024-02-29'), 0, 0),
      );
      expect(rowsOn, isEmpty);
      expect(onLimit.shade(), isEmpty);
    });

    test('the edge decided "above" (R13.21): still shown on the limit date, '
        'whose level starts the day after', () async {
      final t = Trial()
        ..levelLimit('LV21', lv21('7', numberRaises: const Known(false)));
      final (_, rows, _) = await pass(t, moment: at(d('2024-02-29'), 12, 0));
      expect(rows, [matches(r'^c\d+ LV21 2023-12-29 shown$')]);
    });

    test('GR4 open (R13.18): nothing', () async {
      final t = Trial()..ruleValue('GR4', const Undecided('cell-types.Q26'));
      final (b, rows, _) = await pass(t);
      expect(rows, isEmpty);
      expect(b.phone.scheduled, isEmpty);
    });

    test('GR4 absent (R13.32): nothing', () async {
      final t = Trial()..generalRules.remove('cell-types.GR4');
      expect((await pass(t)).$2, isEmpty);
    });

    test('GR5 absent (R13.31): the day is given but its level is not '
        'decided, nothing (D43 (aa))', () async {
      final t = Trial()..generalRules.remove('cell-types.GR5');
      final (b, rows, _) = await pass(t, moment: at(d('2024-01-10'), 12, 0));
      expect(rows, isEmpty);
      expect(b.shade(), isEmpty);
    });

    test('GR5 open (R13.19): scheduled as "at least" its lowest level, '
        'with the question in the facts (D37 (c))', () async {
      final t = Trial()..ruleValue('GR5', const Undecided('cell-types.Q41'));
      final (_, rows, texts) = await pass(t);
      expect(rows, [matches(r'^c\d+ LV21 2023-12-29 scheduled$')]);
      final dated =
          ageLimitDates(
                Run.cell(1, 1, installed: '2023-07-31', manufacture: null),
                'cell-types.CT21',
                t.cellTypes(),
              ).limits.first.schedule
              as AgeDated;
      final level = dated.nearingLevel! as AgeWarningLevel;
      final facts = texts.written.single;
      expect(facts.level, level.level);
      expect(facts.levelMayBeHigher, const [WaitsFor('cell-types.Q41')]);
    });

    test('a level of 0 months (R13.28): no time before, nothing', () async {
      final t = Trial()..levelLimit('LV21', lv21('0', source: SourceKind.user));
      expect((await pass(t)).$2, isEmpty);
    });

    test('a level of 0 months with an open edge (R13.30): the day is not '
        'decided, nothing', () async {
      final t = Trial()
        ..levelLimit(
          'LV21',
          lv21(
            '0',
            numberRaises: const Undecided('cell-types.Q53'),
            source: SourceKind.user,
          ),
        );
      expect((await pass(t)).$2, isEmpty);
    });

    test('the low side (R13.22): nothing to announce', () async {
      final t = Trial()
        ..levelLimit('LV21', lv21('7', side: const Known(LimitSide.low)));
      expect((await pass(t)).$2, isEmpty);
    });

    test('the low side with an open edge (R13.36): nothing', () async {
      final t = Trial()
        ..levelLimit(
          'LV21',
          lv21(
            '7',
            side: const Known(LimitSide.low),
            numberRaises: const Undecided('cell-types.Q53'),
          ),
        );
      expect((await pass(t)).$2, isEmpty);
    });

    test('the side open (R13.11), the hardware open (R13.16), the cell type '
        'of the level open (R13.23): nothing', () async {
      for (final t in [
        Trial()..levelLimit(
          'LV21',
          lv21('7', side: const Undecided('cell-types.Q66')),
        ),
        Trial()..levelLimit(
          'LV21',
          lv21('7', hardware: const Undecided('cell-types.Q55')),
        ),
        Trial()..levelType('LV21', const Undecided('cell-types.Q54')),
      ]) {
        expect((await pass(t)).$2, isEmpty);
      }
    });

    test(
      'a level that needs a hardware option: scheduled only on a unit '
      'that has it (R13.14, R13.15): the options of the unit are read',
      () async {
        Trial t() => Trial()
          ..levelLimit(
            'LV21',
            lv21(
              '7',
              hardware: const Known(OptionHardware('trial.O1', present: true)),
            ),
          );
        expect((await pass(t(), options: {'trial.O1'})).$2, [
          matches(r'^c\d+ LV21 2023-12-29 scheduled$'),
        ]);
        expect((await pass(t())).$2, isEmpty);
      },
    );

    test('never reached (R13.29): nothing', () async {
      final (_, rows, _) = await pass(Trial(), installed: '9999-06-01');
      expect(rows, isEmpty);
    });

    test('a cell type that the file does not have (R13.20): nothing', () async {
      final b = await Bench.open(now);
      final unknown = await b.db.addCellType(
        typeKey: 'cell-types.CT99',
        technology: ldb.CellTechnology.galvanic,
        levels: const [],
      );
      await b.db.addCell(
        ldb.NewCell(
          unitId: b.unitId,
          cellTypeId: unknown,
          position: 1,
          installationDate: d('2023-07-31'),
        ),
      );
      await b.scheduler.run();
      expect(await b.remembered(), isEmpty);
      expect(b.phone.scheduled, isEmpty);
    });

    test('present behaviour, not decided (Q2): the age from manufacture of '
        'the solid state type left open (R13.17, R13.37, as LV8 of the '
        'draft sheet) schedules nothing, with or without the date; its '
        'age from installation is scheduled', () async {
      for (final manufactured in [ManufactureDate.day(d('2020-01-10')), null]) {
        final t = Trial()
          ..levelLimit('LV28', const UndecidedLimit('cell-types.Q21'));
        final b = await Bench.open(
          at(d('2022-12-01'), 12, 0),
          file: t.cellTypes(),
        );
        await b.addCell(
          installed: '2020-02-29',
          manufactured: manufactured,
          solid: true,
        );
        await b.scheduler.run();
        expect(await b.remembered(), [
          matches(r'^c\d+ LV27 2022-12-28 scheduled$'),
        ]);
      }
    });
  });

  group('nearingFrom given is never without a day', () {
    /// Every AgeDated of [dates] whose time before is given without a day.
    List<String> withoutDay(CellAgeDates dates) => [
      for (final e in dates.limits)
        if (e.schedule case AgeDated(nearingFrom: AgeDayGiven(day: null)))
          e.levelKey,
    ];

    final days = [
      for (var y = 2019; y <= 2027; y++)
        for (final m in [1, 2, 3, 6, 8, 12])
          for (final dd in [1, 15, 28, 29, 30, 31])
            ?CalendarDate.tryCreate(y, m, dd),
      CalendarDate.minimum,
      d('9997-12-31'),
      d('9998-06-01'),
      d('9999-06-01'),
      d('9999-11-30'),
      CalendarDate.maximum,
    ];

    test('the shipped file, every type, over the dates of R13 and the '
        'edges of the calendar', () {
      final file = shippedCellTypes();
      var dated = 0;
      for (final type in file.cellTypes) {
        for (final day in days) {
          for (final manufacture in [
            null,
            MonthDate(day.year, day.month),
            MonthDate(day.year, day.month, day.day),
          ]) {
            final dates = ageLimitDates(
              RunCell(
                cellId: 1,
                position: 1,
                installationDate: day,
                manufacture: manufacture,
              ),
              type.id,
              file,
            );
            dated += dates.limits.where((e) => e.schedule is AgeDated).length;
            expect(withoutDay(dates), isEmpty, reason: '${type.id} $day');
          }
        }
      }
      expect(dated, greaterThan(0));
    });

    test('the invented file F and the variants of R13', () {
      final variants = <Trial>[
        Trial(),
        Trial()..levelLimit(
          'LV21',
          lv21('7', numberRaises: const Undecided('cell-types.Q53')),
        ),
        Trial()
          ..levelLimit('LV21', lv21('7', numberRaises: const Known(false))),
        Trial()..levelLimit('LV21', lv21('0', source: SourceKind.user)),
        Trial()..levelLimit(
          'LV21',
          lv21(
            '0',
            numberRaises: const Undecided('cell-types.Q53'),
            source: SourceKind.user,
          ),
        ),
        Trial()..levelLimit(
          'LV21',
          lv21('0', numberRaises: const Known(false), source: SourceKind.user),
        ),
        Trial()..levelLimit('LV21', lv21('1', source: SourceKind.user)),
        Trial()..ruleValue('GR4', const Undecided('cell-types.Q26')),
        Trial()..generalRules.remove('cell-types.GR4'),
        Trial()..generalRules.remove('cell-types.GR5'),
        Trial()..ruleValue('GR5', const Undecided('cell-types.Q41')),
      ];
      for (final t in variants) {
        final file = t.cellTypes();
        for (final type in ['cell-types.CT21', 'cell-types.CT22']) {
          for (final day in days) {
            final dates = ageLimitDates(
              RunCell(
                cellId: 1,
                position: 1,
                installationDate: day,
                manufacture: MonthDate(day.year, day.month, day.day),
              ),
              type,
              file,
            );
            expect(withoutDay(dates), isEmpty, reason: '$type $day');
          }
        }
      }
    });
  });
}
