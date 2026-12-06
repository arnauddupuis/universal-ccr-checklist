// R11 of docs/step-7/rules.md: durations. The invented default durations
// of F are 47 s, a maximum, for the negative check (GR21) and 4 min, a
// minimum, for the positive check (GR22): unlike any shipped value
// (test/rules/support/trial.dart). The numbers quoted in the sentence are
// REQUIREMENTS.md's; the test of the shipped values asserts them.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/durations.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/trial.dart';

const field10 =
    'L91: "When neither the checklist nor the manufacturer\'s manual gives a '
    'duration for the negative or the positive check, the default is 60 '
    'seconds for the negative check, as a maximum, and 3 minutes for the '
    'positive check."';
const held = 'L92: "The time a test was really held is recorded."';

/// One row of the table of [resolveDuration].
class DurationRow {
  const DurationRow(
    this.id,
    this.requirement,
    this.sentence,
    this.setup,
    this.role,
    this.expected, {
    this.rowId = 'R10',
    this.line,
  });

  final String id;
  final String requirement;
  final String sentence;
  final void Function(Trial t) setup;
  final StepRole role;
  final String expected;
  final String rowId;

  /// The row of the decision table of docs/step-7/rules.md, word for word
  /// (as [RuleRow.line]).
  final String? line;
}

String describe(DurationResolution d) => switch (d) {
  ResolvedDuration() =>
    '${d.number} ${d.unit.wire} ${d.kind.wire} ${d.keepGoing.name}'
        '${d.keepGoingQuestion == null ? '' : '(${d.keepGoingQuestion})'} '
        '${d.generalRule ?? 'row'}',
  DurationNotDecided(:final question, :final reason) =>
    'not decided ${question ?? reason!.name}',
  NoDuration() => 'none',
};

TimedDuration timed(
  String number,
  DurationKind kind,
  bool keepGoing, {
  StepRole? forRole,
  String? keepGoingQuestion,
}) => TimedDuration(
  number: Known(n(number)),
  unit: const Known(DurationUnit.seconds),
  kind: Known(kind),
  keepGoing: keepGoingQuestion == null
      ? Known(keepGoing)
      : Undecided(keepGoingQuestion),
  forRole: forRole,
  sources: src(SourceKind.printed),
);

void main() {
  const negative = StepRole.negativeCheck;
  const positive = StepRole.positiveCheck;
  const min = DurationKind.minimum;
  const max = DurationKind.maximum;

  void twoRoles(Trial t) {
    t.extraRows = [
      Trial.row(
        'R12',
        roles: const [negative, positive],
        durations: [
          DefaultDuration(keepGoing: const Known(false), forRole: negative),
          timed('13', min, true, forRole: positive),
        ],
      ),
    ];
  }

  final rows = [
    DurationRow(
      'R11.1',
      'FIELD-10',
      field10,
      (t) {},
      negative,
      '47 s maximum notOffered cell-types.GR21',
      line: r'''| R11.1 | FIELD-10 | R10 (negative check), `default, keep going no` | 47 s, maximum, keep going not offered, from `cell-types.GR21` | `47 s maximum notOffered cell-types.GR21` |''',
    ),
    DurationRow(
      'R11.2',
      'FIELD-10',
      field10,
      (t) {},
      positive,
      '4 min minimum offered cell-types.GR22',
      rowId: 'R11',
      line: r'''| R11.2 | FIELD-10 | R11 (positive check), `default, keep going yes` | 4 min, minimum, keep going offered, from `cell-types.GR22` | `4 min minimum offered cell-types.GR22` |''',
    ),
    DurationRow(
      'R11.3',
      'FIELD-10',
      field10,
      (t) {
        t.ruleKind('GR21', const Known(min));
        t.r10Durations = [DefaultDuration(keepGoing: const Known(true))];
      },
      negative,
      '47 s minimum offered cell-types.GR21',
      line: r'''| R11.3 | FIELD-10 | R10's general rule GR21's kind made minimum, row `keep going yes` | 47 s, minimum, keep going offered | `47 s minimum offered cell-types.GR21` |''',
    ),
    DurationRow(
      'R11.4',
      'FIELD-10',
      field10,
      (t) {
        t.r10Durations = [timed('13', min, true)];
      },
      negative,
      '13 s minimum offered row',
      line: r'''| R11.4 | FIELD-10 | a row with `13 s, minimum, keep going yes` | 13 s, minimum, offered, from the row | `13 s minimum offered row` |''',
    ),
    DurationRow(
      'R11.5',
      'FIELD-10',
      field10,
      (t) {
        t.r10Durations = [timed('13', max, false)];
      },
      negative,
      '13 s maximum notOffered row',
      line: r'''| R11.5 | FIELD-10 | a row with `13 s, maximum, keep going no` | 13 s, maximum, not offered | `13 s maximum notOffered row` |''',
    ),
    DurationRow(
      'R11.6',
      'FIELD-10',
      field10,
      (t) {
        t.generalRules.remove('cell-types.GR22');
      },
      positive,
      'not decided generalRuleMissing',
      rowId: 'R11',
      line: r'''| R11.6 | FIELD-10 | the general rule of `positiveCheck` absent; R11 default | not decided, reason `generalRuleMissing` | `not decided generalRuleMissing` |''',
    ),
    DurationRow(
      'R11.7',
      'FIELD-10',
      field10,
      (t) {
        t.ruleValue('GR22', const Undecided('cell-types.Q29'));
      },
      positive,
      'not decided cell-types.Q29',
      rowId: 'R11',
      line: r'''| R11.7 | FIELD-10 | GR22's value undecided (`cell-types.Q29`); R11 default | not decided, question `cell-types.Q29` | `not decided cell-types.Q29` |''',
    ),
    DurationRow(
      'R11.8',
      'FIELD-10',
      field10,
      (t) {
        t.ruleKind('GR21', const Undecided('cell-types.Q30'));
      },
      negative,
      'not decided cell-types.Q30',
      line: r'''| R11.8 | FIELD-10 | GR21's kind undecided (`cell-types.Q30`); R10 default | not decided, question `cell-types.Q30` | `not decided cell-types.Q30` |''',
    ),
    DurationRow(
      'R11.9',
      'FIELD-10',
      field10,
      (t) {
        t.r10Durations = [const UndecidedDuration('trial.Q35')];
      },
      negative,
      'not decided trial.Q35',
      line: r'''| R11.9 | FIELD-10 | a row whose duration is undecided (`trial.Q35`) | not decided, question `trial.Q35` | `not decided trial.Q35` |''',
    ),
    DurationRow(
      'R11.10',
      'FIELD-10',
      field10,
      twoRoles,
      positive,
      '13 s minimum offered row',
      rowId: 'R12',
      line: r'''| R11.10 | FIELD-10 | a row with roles negative and positive, `default, keep going no, for negative check` and `13 s, minimum, keep going yes, for positive check`; asked for the positive check | 13 s, minimum, offered | `13 s minimum offered row` |''',
    ),
    DurationRow(
      'R11.11',
      'FIELD-10',
      field10,
      twoRoles,
      negative,
      '47 s maximum notOffered cell-types.GR21',
      rowId: 'R12',
      line: r'''| R11.11 | FIELD-10 | the same, asked for the negative check | 47 s, maximum, not offered, from `cell-types.GR21` | `47 s maximum notOffered cell-types.GR21` |''',
    ),
    DurationRow(
      'R11.12',
      'FIELD-10',
      field10,
      (t) {
        t.ruleValue('GR22', Known(NumberRuleValue(n('4'))));
      },
      positive,
      'not decided generalRuleForm',
      rowId: 'R11',
      line: r'''| R11.12 | FIELD-10 | GR22's value made `4` without unit | not decided, reason `generalRuleForm` | `not decided generalRuleForm` |''',
    ),
    DurationRow(
      'R11.17',
      'FIELD-10',
      field10,
      (t) {
        t.r10Durations = const [];
      },
      negative,
      '47 s maximum notOffered cell-types.GR21',
      line: r'''| R11.17 | FIELD-10 | R10 (role negative check) with no duration; asked for the negative check | 47 s, maximum, keep going not offered, from `cell-types.GR21` | `47 s maximum notOffered cell-types.GR21` |''',
    ),
    DurationRow(
      'R11.18',
      'FIELD-10',
      field10,
      (t) {
        t.r11Durations = const [];
      },
      positive,
      '4 min minimum notGiven cell-types.GR22',
      rowId: 'R11',
      line: r'''| R11.18 | FIELD-10 | R11 (role positive check) with no duration; asked for the positive check | 4 min, minimum, keep going not given, from `cell-types.GR22` | `4 min minimum notGiven cell-types.GR22` |''',
    ),
    DurationRow(
      'R11.19',
      'FIELD-10',
      field10,
      (t) => t.r10Durations = [DefaultDuration(keepGoing: const Known(true))],
      negative,
      '47 s maximum notOffered cell-types.GR21',
      line: r'''| R11.19 | FIELD-10 | R10 with `default, keep going yes` (GR21 stays a maximum) | 47 s, maximum, keep going not offered, from `cell-types.GR21`: never offered on a maximum (L91) | `47 s maximum notOffered cell-types.GR21` |''',
    ),
    DurationRow(
      'R11.20',
      'FIELD-10',
      field10,
      (t) {},
      positive,
      'none',
      line: r'''| R11.20 | FIELD-10 | R10 (role negative check), asked for the positive check | no duration: the role asked is not a role of the row, and the general rule of another role is never given | `none` |''',
    ),
    DurationRow(
      'R11.21',
      'FIELD-10',
      field10,
      (t) {
        t.r10Durations = const [];
        t.generalRules.remove('cell-types.GR21');
      },
      negative,
      'not decided generalRuleMissing',
      line: r'''| R11.21 | FIELD-10 | R10 with no duration, the general rule of `negativeCheck` (GR21) absent; asked for the negative check | not decided, reason `generalRuleMissing` | `not decided generalRuleMissing` |''',
    ),
    DurationRow(
      'R11.22',
      'FIELD-10',
      field10,
      (t) {
        t.r10Durations = [
          timed('13', min, true, keepGoingQuestion: 'trial.Q48'),
        ];
      },
      negative,
      '13 s minimum notDecided(trial.Q48) row',
      line: r'''| R11.22 | FIELD-10 | a row with `13 s, minimum`, keep going undecided (`trial.Q48`) | 13 s, minimum, keep going not decided (question `trial.Q48`), from the row: the number, the unit and the kind are returned | `13 s minimum notDecided(trial.Q48) row` |''',
    ),
    DurationRow(
      'R11.23',
      'FIELD-10',
      field10,
      (t) {
        t.r10Durations = [
          timed('13', max, true, keepGoingQuestion: 'trial.Q48'),
        ];
      },
      negative,
      '13 s maximum notOffered row',
      line: r'''| R11.23 | FIELD-10 | a row with `13 s, maximum`, keep going undecided (`trial.Q48`) | 13 s, maximum, keep going not offered: never offered on a maximum (L91), whatever the answer | `13 s maximum notOffered row` |''',
    ),
    DurationRow(
      'R11.24',
      'FIELD-10',
      field10,
      (t) {
        t.r11Durations = [
          DefaultDuration(keepGoing: const Undecided('trial.Q49')),
        ];
      },
      positive,
      '4 min minimum notDecided(trial.Q49) cell-types.GR22',
      rowId: 'R11',
      line: r'''| R11.24 | FIELD-10 | R11 with `default`, keep going undecided (`trial.Q49`) | 4 min, minimum, keep going not decided (question `trial.Q49`), from `cell-types.GR22` | `4 min minimum notDecided(trial.Q49) cell-types.GR22` |''',
    ),
    DurationRow(
      'R11.25',
      'FIELD-10',
      field10,
      (t) {
        t.extraRows = [
          ChecklistRow(
            id: 'trial.R12',
            kind: const Known(RowKind.step),
            text: [txt('Invented step')],
            tick: const Known(Tick.mandatory),
            roles: const [Undecided('trial.Q50')],
            durations: [timed('13', min, true)],
          ),
        ];
      },
      positive,
      '13 s minimum offered row',
      rowId: 'R12',
      line: r'''| R11.25 | FIELD-10 | a row whose one role is undecided (`trial.Q50`), with `13 s, minimum, keep going yes`; asked for the positive check | 13 s, minimum, offered, from the row: the role asked may be the row's, and the row's one duration given without a role is its duration whatever the answer | `13 s minimum offered row` |''',
    ),
    DurationRow(
      'R11.26',
      'FIELD-10',
      field10,
      (t) {
        t.extraRows = [
          ChecklistRow(
            id: 'trial.R12',
            kind: const Known(RowKind.step),
            text: [txt('Invented step')],
            tick: const Known(Tick.mandatory),
            roles: const [Undecided('trial.Q50')],
            durations: [DefaultDuration(keepGoing: const Known(true))],
          ),
        ];
      },
      positive,
      'not decided trial.Q50',
      rowId: 'R12',
      line: r'''| R11.26 | FIELD-10 | the same row with `default, keep going yes`; asked for the positive check | not decided, question `trial.Q50`: a default needs the role | `not decided trial.Q50` |''',
    ),
  ];

  group('R11, durations', () {
    for (final row in rows) {
      test('${row.id} ${row.requirement} ${row.sentence}', () {
        ranRows.add(RanRow(row.id, row.requirement, row.line, [row.expected]));
        expectQuoted(row.sentence);
        final t = Trial();
        row.setup(t);
        final resolved = resolveDuration(
          t.rowById(row.rowId),
          row.role,
          t.cellTypes(),
        );
        expect(describe(resolved), row.expected);
      });
    }
  });

  runTable('R11, the time a test was held (open point O7)', [
    RuleRow(
      'R11.13',
      'none',
      held,
      (t, r) {
        r.answer(
          'R11',
          AnswerState.passed,
          held: const Duration(minutes: 3, seconds: 59),
        );
      },
      ['nj trial.R11/heldBelowMinimum @R11'],
      line: r'''| R11.13 | none | R11 (positive check, default 4 min minimum) passed, held 3 min 59 s | not judged `trial.R11`, reason `heldBelowMinimum`, about the answer of R11 | `nj trial.R11/heldBelowMinimum @R11` |''',
    ),
    RuleRow(
      'R11.14',
      'none',
      held,
      (t, r) {
        r.answer('R11', AnswerState.passed, held: const Duration(minutes: 4));
      },
      [],
      line: r'''| R11.14 | none | R11 passed, held 4 min | none | none |''',
    ),
    RuleRow(
      'R11.15',
      'none',
      held,
      (t, r) {
        r.answer('R10', AnswerState.passed, held: const Duration(seconds: 29));
      },
      [],
      line: r'''| R11.15 | none | R10 (negative check, default 47 s maximum) passed, held 29 s | none: a maximum has no minimum | none |''',
    ),
    RuleRow(
      'R11.16',
      'none',
      held,
      (t, r) {
        r.answer('R11', AnswerState.passed);
      },
      [],
      line: r'''| R11.16 | none | R11 passed, no time held | none | none |''',
    ),
  ]);

  test('a duration is returned in the unit the file gives', () {
    final t = Trial();
    final d = resolveDuration(
      t.rowById('R11'),
      positive,
      t.cellTypes(),
    ) as ResolvedDuration;
    expect(d.unit, DurationUnit.minutes);
    expect(d.asDuration, const Duration(minutes: 4));
    expect(
      resolveDuration(t.rowById('R1'), negative, t.cellTypes()),
      const NoDuration(),
    );
  });
}

/// One test per row of a decision table.
void runTable(String title, List<RuleRow> rows) => group(title, () {
  for (final row in rows) {
    test(rowTitle(row), () => runRow(row));
  }
});
