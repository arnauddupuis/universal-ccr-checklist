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
  });

  final String id;
  final String requirement;
  final String sentence;
  final void Function(Trial t) setup;
  final StepRole role;
  final String expected;
  final String rowId;
}

String describe(DurationResolution d) => switch (d) {
  ResolvedDuration() =>
    '${d.number} ${d.unit.wire} ${d.kind.wire} ${d.keepGoing.name} '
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
}) => TimedDuration(
  number: Known(n(number)),
  unit: const Known(DurationUnit.seconds),
  kind: Known(kind),
  keepGoing: Known(keepGoing),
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
    ),
    DurationRow(
      'R11.2',
      'FIELD-10',
      field10,
      (t) {},
      positive,
      '4 min minimum offered cell-types.GR22',
      rowId: 'R11',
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
    ),
    DurationRow(
      'R11.10',
      'FIELD-10',
      field10,
      twoRoles,
      positive,
      '13 s minimum offered row',
      rowId: 'R12',
    ),
    DurationRow(
      'R11.11',
      'FIELD-10',
      field10,
      twoRoles,
      negative,
      '47 s maximum notOffered cell-types.GR21',
      rowId: 'R12',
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
    ),
    DurationRow(
      'R11.19',
      'FIELD-10',
      field10,
      (t) => t.r10Durations = [DefaultDuration(keepGoing: const Known(true))],
      negative,
      '47 s maximum notOffered cell-types.GR21',
    ),
  ];

  group('R11, durations', () {
    for (final row in rows) {
      test('${row.id} ${row.requirement} ${row.sentence}', () {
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
    RuleRow('R11.13', 'none', held, (t, r) {
      r.answer(
        'R11',
        AnswerState.passed,
        held: const Duration(minutes: 3, seconds: 59),
      );
    }, ['nj trial.R11/heldBelowMinimum @R11']),
    RuleRow('R11.14', 'none', held, (t, r) {
      r.answer('R11', AnswerState.passed, held: const Duration(minutes: 4));
    }, []),
    RuleRow('R11.15', 'none', held, (t, r) {
      r.answer('R10', AnswerState.passed, held: const Duration(seconds: 29));
    }, []),
    RuleRow('R11.16', 'none', held, (t, r) {
      r.answer('R11', AnswerState.passed);
    }, []),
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
