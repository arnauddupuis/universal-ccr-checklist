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
const field57 =
    'L92: "A timed test stopped before its duration is recorded and is a '
    'warning; this includes the pre-breathe."';
const field58 =
    'L92: "For the positive and negative checks, if the time defined by the '
    'checklist is not reached, it is a critical warning."';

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

/// A row R12 added to the list: [roles] decided, [openRole] the question
/// of a role left open (and [moreOpenRoles], of more), with one duration of
/// 13 s, a minimum, unless [durations] says otherwise.
void r12(
  Trial t, {
  List<StepRole> roles = const [],
  String? openRole,
  List<String> moreOpenRoles = const [],
  Decided<Tick> tick = const Known(Tick.mandatory),
  List<StepDuration>? durations,
}) {
  t.extraRows = [
    ChecklistRow(
      id: 'trial.R12',
      kind: const Known(RowKind.step),
      text: [txt('Invented step')],
      tick: tick,
      roles: [
        for (final role in roles) Known(role),
        if (openRole != null) Undecided(openRole),
        for (final question in moreOpenRoles) Undecided(question),
      ],
      durations: durations ?? [timed('13', DurationKind.minimum, true)],
    ),
  ];
}

void main() {
  const negative = StepRole.negativeCheck;
  const positive = StepRole.positiveCheck;
  const min = DurationKind.minimum;
  const max = DurationKind.maximum;

  /// The row R12 with the roles negative check and pre-breathe: the
  /// default of the negative check (GR21, 47 s, a maximum), or [negative]
  /// in its place, and 20 s, a minimum, for the pre-breathe, or
  /// [preBreathe] in its place.
  void checkAndPreBreathe(
    Trial t, {
    StepDuration? negative,
    StepDuration? preBreathe,
  }) => r12(
    t,
    roles: const [StepRole.negativeCheck, StepRole.preBreathe],
    durations: [
      negative ??
          DefaultDuration(
            keepGoing: const Known(false),
            forRole: StepRole.negativeCheck,
          ),
      preBreathe ??
          timed('20', DurationKind.minimum, true, forRole: StepRole.preBreathe),
    ],
  );

  void level(Trial t, String rule, WarningLevel level) =>
      t.ruleValue(rule, Known(LevelRuleValue(level)));

  /// The row R12 with the roles negative check and pre-breathe: 100 min, a
  /// minimum, for the negative check, and the number 7 with its unit left
  /// open by the invented question trial.Q81, a minimum, for the
  /// pre-breathe (fixtures).
  void unitOpenPreBreathe(Trial t) => checkAndPreBreathe(
    t,
    negative: TimedDuration(
      number: Known(n('100')),
      unit: const Known(DurationUnit.minutes),
      kind: const Known(DurationKind.minimum),
      keepGoing: const Known(true),
      forRole: StepRole.negativeCheck,
      sources: src(SourceKind.printed),
    ),
    preBreathe: TimedDuration(
      number: Known(n('7')),
      unit: const Undecided('trial.Q81'),
      kind: const Known(DurationKind.minimum),
      keepGoing: const Known(true),
      forRole: StepRole.preBreathe,
      sources: src(SourceKind.printed),
    ),
  );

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
    DurationRow(
      'R11.54',
      'FIELD-10',
      field10,
      (t) => r12(t, roles: const [StepRole.preBreathe], durations: const []),
      StepRole.preBreathe,
      'none',
      rowId: 'R12',
      line: r'''| R11.54 | FIELD-10 | the row R12 with the role `preBreathe` and no duration; asked for the pre-breathe | no duration: the default of a general rule is for the negative and the positive check only (rule 1; the format gives `defaultFor` these two roles only; before: not decided, reason `generalRuleMissing`) | `none` |''',
    ),
    DurationRow(
      'R11.65',
      'FIELD-10',
      field10,
      (t) => r12(
        t,
        roles: const [StepRole.negativeCheck, StepRole.preBreathe],
        durations: [DefaultDuration(keepGoing: const Known(false))],
      ),
      StepRole.preBreathe,
      'none',
      rowId: 'R12',
      line: r'''| R11.65 | FIELD-10 | the row R12 with the roles negative check and pre-breathe and one `default, keep going no` without `for` (the row of R11.57); asked for the pre-breathe | no duration: the one `default` is the check's, since a pre-breathe takes no default (rule 1), as for the time held (R11.57), so that a timer and the record of the row agree (before: not decided, reason `generalRuleMissing`) | `none` |''',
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

  runTable('R11, a timed test stopped before its duration', [
    RuleRow(
      'R11.13',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer(
          'R11',
          AnswerState.passed,
          held: const Duration(minutes: 3, seconds: 59),
        );
      },
      ['warning/timedTestStopped/cell-types.GR11 @R11'],
      line: r'''| R11.13 | FIELD-58 | R11 (positive check, default 4 min minimum) passed, held 3 min 59 s | warning / timedTestStopped / `cell-types.GR11` (the level of GR11 in F), form none, about the answer of R11 | `warning/timedTestStopped/cell-types.GR11 @R11` |''',
    ),
    RuleRow(
      'R11.14',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer('R11', AnswerState.passed, held: const Duration(minutes: 4));
      },
      [],
      line: r'''| R11.14 | FIELD-58 | R11 passed, held 4 min | none: a time held equal to the duration has reached it | none |''',
    ),
    RuleRow(
      'R11.15',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer('R10', AnswerState.passed, held: const Duration(seconds: 29));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R10'],
      line: r'''| R11.15 | FIELD-58 | R10 (negative check, default 47 s maximum) passed, held 29 s | warning / timedTestStopped / `cell-types.GR11`: the duration is a maximum, and it is not reached (decision D39 (1)) | `warning/timedTestStopped/cell-types.GR11 @R10` |''',
    ),
    RuleRow(
      'R11.16',
      'FIELD-57',
      field57,
      (t, r) {
        r.answer('R11', AnswerState.passed);
      },
      [],
      line: r'''| R11.16 | FIELD-57 | R11 passed, no time held | none: the timer is offered, not imposed (decision D39 (1)) | none |''',
    ),
    RuleRow(
      'R11.27',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer('R10', AnswerState.passed, held: const Duration(seconds: 47));
      },
      [],
      line: r'''| R11.27 | FIELD-58 | R10 passed, held 47 s | none: held exactly its duration | none |''',
    ),
    RuleRow(
      'R11.28',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer(
          'R10',
          AnswerState.passed,
          held: const Duration(seconds: 46, milliseconds: 999),
        );
      },
      ['warning/timedTestStopped/cell-types.GR11 @R10'],
      line: r'''| R11.28 | FIELD-58 | R10 passed, held 46.999 s | warning / timedTestStopped / `cell-types.GR11`: compared exactly | `warning/timedTestStopped/cell-types.GR11 @R10` |''',
    ),
    RuleRow(
      'R11.29',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer('R10', AnswerState.passed, held: const Duration(seconds: 50));
      },
      [],
      line: r'''| R11.29 | FIELD-58 | R10 passed, held 50 s | none: longer than its duration, it was not stopped before it | none |''',
    ),
    RuleRow(
      'R11.30',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer('R11', AnswerState.passed, held: const Duration(minutes: 6));
      },
      [],
      line: r'''| R11.30 | FIELD-58 | R11 passed, held 6 min | none | none |''',
    ),
    RuleRow(
      'R11.31',
      'FIELD-57',
      field57,
      (t, r) {
        r12(t);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['info/timedTestStopped/cell-types.GR10 @R12'],
      line: r'''| R11.31 | FIELD-57 | a row R12 with no role and `13 s, minimum, keep going yes`, passed, held 12 s | info / timedTestStopped / `cell-types.GR10` (the level of GR10 in F): a timed test that is neither check | `info/timedTestStopped/cell-types.GR10 @R12` |''',
    ),
    RuleRow(
      'R11.32',
      'FIELD-57',
      field57,
      (t, r) {
        r12(
          t,
          roles: const [StepRole.preBreathe],
          tick: const Known(Tick.optional),
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['info/timedTestStopped/cell-types.GR10 @R12'],
      line: r'''| R11.32 | FIELD-57 | the row R12 with the role `preBreathe`, its tick optional, `13 s, minimum`, passed, held 12 s | info / timedTestStopped / `cell-types.GR10`: the pre-breathe takes the level of the other timed tests | `info/timedTestStopped/cell-types.GR10 @R12` |''',
    ),
    RuleRow(
      'R11.33',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer('R11', AnswerState.failed, held: const Duration(minutes: 3));
      },
      [
        'warning/failedStep/cell-types.GR9 @R11',
        'warning/timedTestStopped/cell-types.GR11 @R11',
      ],
      line: r'''| R11.33 | FIELD-58 | R11 failed, held 3 min | two warnings: warning / failedStep / `cell-types.GR9` and warning / timedTestStopped / `cell-types.GR11`: a failed step and its time held are judged apart, as a failed step and its values | `warning/failedStep/cell-types.GR9 @R11`; `warning/timedTestStopped/cell-types.GR11 @R11` |''',
    ),
    RuleRow(
      'R11.34',
      'FIELD-58',
      field58,
      (t, r) {
        r12(t, openRole: 'trial.Q50');
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'info/timedTestStopped/cell-types.GR10 @R12',
        'nj cell-types.GR11/trial.Q50 raise @R12',
      ],
      line: r'''| R11.34 | FIELD-58 | the row R12 with its one role undecided (`trial.Q50`), `13 s, minimum`, passed, held 12 s | info / timedTestStopped / `cell-types.GR10`: a pre-breathe gives GR10 (info), a negative or positive check GR11 (a warning), and the lower is recorded (decision D37 (c)); and not judged `cell-types.GR11`, question `trial.Q50`, wouldRaise true | `info/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/trial.Q50 raise @R12` |''',
    ),
    RuleRow(
      'R11.35',
      'FIELD-58',
      field58,
      (t, r) {
        r12(
          t,
          roles: const [StepRole.negativeCheck],
          durations: [UndecidedDuration('trial.Q35')],
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 5));
      },
      ['nj cell-types.GR11/trial.Q35 @R12'],
      line: r'''| R11.35 | FIELD-58 | the row R12 with the role `negativeCheck` and its duration undecided (`trial.Q35`), passed, held 5 s | not judged `cell-types.GR11`, question `trial.Q35`: the duration it would be compared with is not decided | `nj cell-types.GR11/trial.Q35 @R12` |''',
    ),
    RuleRow(
      'R11.36',
      'FIELD-58',
      field58,
      (t, r) {
        r12(
          t,
          roles: const [StepRole.negativeCheck],
          durations: [UndecidedDuration('trial.Q35')],
        );
        r.answer('R12', AnswerState.passed);
      },
      [],
      line: r'''| R11.36 | FIELD-58 | the same row, passed, no time held | none | none |''',
    ),
    RuleRow(
      'R11.37',
      'FIELD-58',
      field58,
      (t, r) {
        t.ruleValue('GR11', const Undecided('cell-types.Q74'));
        r.answer('R10', AnswerState.passed, held: const Duration(seconds: 29));
      },
      [
        'info/timedTestStopped/cell-types.GR11 @R10',
        'nj cell-types.GR11/cell-types.Q74 raise @R10',
      ],
      line: r'''| R11.37 | FIELD-58 | GR11 undecided (`cell-types.Q74`); R10 passed, held 29 s | info / timedTestStopped / `cell-types.GR11`, and not judged `cell-types.GR11`, question `cell-types.Q74`, wouldRaise true (decisions D39 (6) and D37 (c)) | `info/timedTestStopped/cell-types.GR11 @R10`; `nj cell-types.GR11/cell-types.Q74 raise @R10` |''',
    ),
    RuleRow(
      'R11.38',
      'FIELD-58',
      field58,
      (t, r) {
        t.generalRules.remove('cell-types.GR11');
        r.answer('R10', AnswerState.passed, held: const Duration(seconds: 29));
      },
      ['nj cell-types.GR11/generalRuleMissing @R10'],
      line: r'''| R11.38 | FIELD-58 | GR11 absent from the file; R10 passed, held 29 s | not judged `cell-types.GR11`, reason `generalRuleMissing` | `nj cell-types.GR11/generalRuleMissing @R10` |''',
    ),
    RuleRow(
      'R11.39',
      'FIELD-57',
      field57,
      (t, r) {
        t.ruleValue('GR10', const Undecided('cell-types.Q75'));
        r12(t, openRole: 'trial.Q50');
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'info/timedTestStopped/cell-types.GR10 @R12',
        'nj cell-types.GR11/trial.Q50 raise @R12',
        'nj cell-types.GR10/cell-types.Q75 raise @R12',
      ],
      line: r'''| R11.39 | FIELD-57 | GR10 undecided (`cell-types.Q75`); the row R12 with its one role undecided (`trial.Q50`), `13 s, minimum`, passed, held 12 s | info / timedTestStopped / `cell-types.GR10`; not judged `cell-types.GR11`, question `trial.Q50`, and not judged `cell-types.GR10`, question `cell-types.Q75`, both wouldRaise true (decisions 9.34 and 9.40) | `info/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/trial.Q50 raise @R12`; `nj cell-types.GR10/cell-types.Q75 raise @R12` |''',
    ),
    RuleRow(
      'R11.40',
      'FIELD-58',
      field58,
      (t, r) {
        t.ruleKind('GR21', const Undecided('cell-types.Q30'));
        r.answer('R10', AnswerState.passed, held: const Duration(seconds: 29));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R10'],
      line: r'''| R11.40 | FIELD-58 | GR21's kind undecided (`cell-types.Q30`); R10 passed, held 29 s | warning / timedTestStopped / `cell-types.GR11`: 29 s is below the 47 s of GR21 whether it is a minimum or a maximum, so both answers of its kind give the warning (decision D39 (1): "whatever the kind of that duration"; before: not judged, question `cell-types.Q30`) | `warning/timedTestStopped/cell-types.GR11 @R10` |''',
    ),
    RuleRow(
      'R11.41',
      'FIELD-58',
      field58,
      (t, r) {
        twoRoles(t);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 20));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.41 | FIELD-58 | a row R12 with the roles negative and positive, `default, keep going no, for negative check` and `13 s, minimum, keep going yes, for positive check`; passed, held 20 s | one warning / timedTestStopped / `cell-types.GR11`: 20 s does not reach the 47 s of the negative check, and reaches the 13 s of the positive one | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.42',
      'FIELD-58',
      field58,
      (t, r) {
        r.answer('R11', AnswerState.skipped, held: const Duration(minutes: 1));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R11'],
      line: r'''| R11.42 | FIELD-58 | R11 skipped, held 1 min | warning / timedTestStopped / `cell-types.GR11`: a time held is judged whatever the state of the step | `warning/timedTestStopped/cell-types.GR11 @R11` |''',
    ),
    RuleRow(
      'R11.43',
      'FIELD-58',
      field58,
      (t, r) {
        r12(t, roles: StepRole.values, openRole: 'trial.Q50');
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.43 | FIELD-58 | the row R12 with the three roles decided and a fourth role undecided (`trial.Q50`), `13 s, minimum`, passed, held 12 s | warning / timedTestStopped / `cell-types.GR11`, and nothing not judged: every answer of the open role is a role the row already has, and the checks give GR11; the function never throws | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.44',
      'FIELD-58',
      field58,
      (t, r) {
        t.ruleKind('GR21', const Undecided('cell-types.Q30'));
        r.answer('R10', AnswerState.passed, held: const Duration(seconds: 47));
      },
      [],
      line: r'''| R11.44 | FIELD-58 | GR21's kind undecided (`cell-types.Q30`); R10 passed, held 47 s | none: at or above its number, neither kind gives the warning (decision D39 (1)) | none |''',
    ),
    RuleRow(
      'R11.45',
      'FIELD-58',
      field58,
      (t, r) {
        r12(
          t,
          roles: const [StepRole.negativeCheck],
          durations: [
            TimedDuration(
              number: Known(n('13')),
              unit: const Known(DurationUnit.seconds),
              kind: const Undecided('trial.Q57'),
              keepGoing: const Known(false),
              sources: src(SourceKind.printed),
            ),
          ],
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.45 | FIELD-58 | the row R12 with the role `negativeCheck` and `13 s`, its kind undecided (`trial.Q57`), passed, held 12 s | warning / timedTestStopped / `cell-types.GR11`: below its number, whether a minimum or a maximum (decision D39 (1)) | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.46',
      'FIELD-58',
      field58,
      (t, r) {
        r12(
          t,
          roles: const [StepRole.negativeCheck],
          durations: [
            TimedDuration(
              number: Known(n('13')),
              unit: const Known(DurationUnit.seconds),
              kind: const Undecided('trial.Q57'),
              keepGoing: const Known(false),
              sources: src(SourceKind.printed),
            ),
          ],
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 13));
      },
      [],
      line: r'''| R11.46 | FIELD-58 | the same row, held 13 s | none: held its number, whatever its kind | none |''',
    ),
    RuleRow(
      'R11.47',
      'FIELD-57',
      field57,
      (t, r) {
        level(t, 'GR10', WarningLevel.critical);
        checkAndPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['critical/timedTestStopped/cell-types.GR10 @R12'],
      line: r'''| R11.47 | FIELD-57 | GR10 made critical; a row R12 with the roles negative check and pre-breathe, `default, keep going no, for negative check` and `20 s, minimum, keep going yes, for pre-breathe`; passed, held 12 s | critical / timedTestStopped / `cell-types.GR10`: both roles are short, and the higher of their levels is recorded, here that of GR10 (rule 6; before: the warning of GR11) | `critical/timedTestStopped/cell-types.GR10 @R12` |''',
    ),
    RuleRow(
      'R11.48',
      'FIELD-58',
      field58,
      (t, r) {
        level(t, 'GR10', WarningLevel.warning);
        t.ruleValue('GR11', const Undecided('cell-types.Q74'));
        checkAndPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'warning/timedTestStopped/cell-types.GR10 @R12',
        'nj cell-types.GR11/cell-types.Q74 raise @R12',
      ],
      line: r'''| R11.48 | FIELD-58 | GR10 made a warning, GR11 undecided (`cell-types.Q74`); the row of R11.47, held 12 s | warning / timedTestStopped / `cell-types.GR10`: under each answer of GR11 the higher of the two levels, so at least the warning of GR10 (at GR11 info, GR10 is recorded); and not judged `cell-types.GR11`, question `cell-types.Q74`, wouldRaise true (before: info / `cell-types.GR11`) | `warning/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/cell-types.Q74 raise @R12` |''',
    ),
    RuleRow(
      'R11.49',
      'FIELD-58',
      field58,
      (t, r) {
        checkAndPreBreathe(
          t,
          negative: const UndecidedDuration(
            'trial.Q35',
            forRole: StepRole.negativeCheck,
          ),
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'info/timedTestStopped/cell-types.GR10 @R12',
        'nj cell-types.GR11/trial.Q35 raise @R12',
      ],
      line: r'''| R11.49 | FIELD-58 | the row of R11.47, the duration of the negative check undecided (`trial.Q35`), held 12 s | info / timedTestStopped / `cell-types.GR10`: the pre-breathe is short; and not judged `cell-types.GR11`, question `trial.Q35`, wouldRaise true: the check may be short too, and its level is higher (decision D37 (c); before: the warning alone) | `info/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/trial.Q35 raise @R12` |''',
    ),
    RuleRow(
      'R11.50',
      'FIELD-58',
      field58,
      (t, r) {
        level(t, 'GR10', WarningLevel.warning);
        checkAndPreBreathe(
          t,
          negative: const UndecidedDuration(
            'trial.Q35',
            forRole: StepRole.negativeCheck,
          ),
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR10 @R12'],
      line: r'''| R11.50 | FIELD-58 | GR10 made a warning; the row of R11.49, held 12 s | warning / timedTestStopped / `cell-types.GR10`, and nothing not judged: the check, a warning too, cannot make it higher, so every answer gives this level | `warning/timedTestStopped/cell-types.GR10 @R12` |''',
    ),
    RuleRow(
      'R11.51',
      'FIELD-57',
      field57,
      (t, r) {
        r12(t, roles: const [StepRole.preBreathe], durations: const []);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [],
      line: r'''| R11.51 | FIELD-57 | the row R12 with the role `preBreathe` and no duration, passed, held 12 s | none: rule 1 gives a default to the two checks only, so the pre-breathe has no duration to stop before (before: not judged `cell-types.GR10`, reason `generalRuleMissing`) | none |''',
    ),
    RuleRow(
      'R11.52',
      'FIELD-58',
      field58,
      (t, r) {
        r12(t, openRole: 'trial.Q50', durations: const []);
        r.answer('R12', AnswerState.passed, held: const Duration(minutes: 5));
      },
      [],
      line: r'''| R11.52 | FIELD-58 | the row R12 with its one role undecided (`trial.Q50`) and no duration, passed, held 5 min | none: a pre-breathe has no duration, and 5 min reaches the 47 s of GR21 and the 4 min of GR22, so no answer gives anything (before: not judged) | none |''',
    ),
    RuleRow(
      'R11.53',
      'FIELD-58',
      field58,
      (t, r) {
        r12(t, openRole: 'trial.Q50', moreOpenRoles: const ['trial.Q58']);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.53 | FIELD-58 | the row R12 with two roles undecided (`trial.Q50`, `trial.Q58`), `13 s, minimum`, passed, held 12 s | warning / timedTestStopped / `cell-types.GR11`, and nothing not judged: no answer names one role twice (the format: "none twice"), so every answer holds a check (before: info / `cell-types.GR10`, from the answer pre-breathe twice) | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.55',
      'FIELD-58',
      field58,
      (t, r) {
        r12(
          t,
          roles: const [StepRole.negativeCheck, StepRole.positiveCheck],
          openRole: 'trial.Q50',
          moreOpenRoles: const ['trial.Q58'],
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.55 | FIELD-58 | the row R12 with the roles negative and positive decided and two roles undecided (`trial.Q50`, `trial.Q58`), `13 s, minimum`, passed, held 12 s | warning / timedTestStopped / `cell-types.GR11`, and nothing not judged: one role is left for two open roles, so no answer names each role once (a shape that a draft may hold: the decoder refuses only a role written twice), and every answer is judged, each taking the higher level of its short roles; the checks give GR11, the higher level; the function never throws | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.56',
      'FIELD-58',
      field58,
      (t, r) {
        t.generalRules.remove('cell-types.GR21');
        checkAndPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'info/timedTestStopped/cell-types.GR10 @R12',
        'nj cell-types.GR11/generalRuleMissing raise @R12',
      ],
      line: r'''| R11.56 | FIELD-58 | GR21 absent from the file (the default of the negative check); the row of R11.47 at the levels of F, held 12 s | info / timedTestStopped / `cell-types.GR10`: the pre-breathe is short; and not judged `cell-types.GR11`, reason `generalRuleMissing`, wouldRaise true: the check may be short too, and its level is higher (decision 9.48) | `info/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/generalRuleMissing raise @R12` |''',
    ),
    RuleRow(
      'R11.57',
      'FIELD-58',
      field58,
      (t, r) {
        level(t, 'GR10', WarningLevel.critical);
        r12(
          t,
          roles: const [StepRole.negativeCheck, StepRole.preBreathe],
          durations: [DefaultDuration(keepGoing: const Known(false))],
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.57 | FIELD-58 | GR10 made critical; the row R12 with the roles negative check and pre-breathe and one `default, keep going no` without `for`, passed, held 12 s | warning / timedTestStopped / `cell-types.GR11`, and nothing not judged: 12 s does not reach the 47 s of GR21, the default of the negative check; the pre-breathe takes no default (rule 1), so it has no duration to stop before and nothing that could make the warning higher | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.58',
      'FIELD-58',
      field58,
      (t, r) {
        t.generalRules.remove('cell-types.GR11');
        checkAndPreBreathe(
          t,
          negative: const UndecidedDuration(
            'trial.Q35',
            forRole: StepRole.negativeCheck,
          ),
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'info/timedTestStopped/cell-types.GR10 @R12',
        'nj cell-types.GR11/trial.Q35 raise @R12',
      ],
      line: r'''| R11.58 | FIELD-58 | GR11 absent from the file; the row of R11.49 (the duration of the negative check undecided, `trial.Q35`), held 12 s | info / timedTestStopped / `cell-types.GR10`: the pre-breathe is short; and not judged `cell-types.GR11`, question `trial.Q35`, wouldRaise true: under the answers where the check is short, its level cannot be told (decision D37 (d)), so the warning recorded is not the level of every answer (decision 9.48; before: the warning alone) | `info/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/trial.Q35 raise @R12` |''',
    ),
    RuleRow(
      'R11.59',
      'FIELD-57',
      field57,
      (t, r) {
        t.generalRules.remove('cell-types.GR10');
        checkAndPreBreathe(
          t,
          preBreathe: const UndecidedDuration(
            'trial.Q37',
            forRole: StepRole.preBreathe,
          ),
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'warning/timedTestStopped/cell-types.GR11 @R12',
        'nj cell-types.GR10/trial.Q37 raise @R12',
      ],
      line: r'''| R11.59 | FIELD-57 | GR10 absent from the file; the row of R11.47 with the duration of the pre-breathe undecided (`trial.Q37`), held 12 s | warning / timedTestStopped / `cell-types.GR11`: the negative check is short (the 47 s of GR21); and not judged `cell-types.GR10`, question `trial.Q37`, wouldRaise true: the mirror of R11.58 (decision 9.48; before: the warning alone) | `warning/timedTestStopped/cell-types.GR11 @R12`; `nj cell-types.GR10/trial.Q37 raise @R12` |''',
    ),
    RuleRow(
      'R11.60',
      'FIELD-58',
      field58,
      (t, r) {
        t.generalRules.remove('cell-types.GR10');
        level(t, 'GR11', WarningLevel.critical);
        checkAndPreBreathe(
          t,
          preBreathe: const UndecidedDuration(
            'trial.Q37',
            forRole: StepRole.preBreathe,
          ),
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'critical/timedTestStopped/cell-types.GR11 @R12',
        'nj cell-types.GR10/trial.Q37 raise @R12',
      ],
      line: r'''| R11.60 | FIELD-58 | GR11 made critical; the file and the row of R11.59, held 12 s | critical / timedTestStopped / `cell-types.GR11`; and not judged `cell-types.GR10`, question `trial.Q37`, wouldRaise true, also at the highest level: under the answers where the pre-breathe is short, its rule cannot be read and nothing can be told (a short role whose general rule cannot be read is not judged, rule 6), so the critical warning is not what every answer gives (decision 9.48) | `critical/timedTestStopped/cell-types.GR11 @R12`; `nj cell-types.GR10/trial.Q37 raise @R12` |''',
    ),
    RuleRow(
      'R11.61',
      'FIELD-10',
      field10,
      (t, r) {
        r12(t, roles: const [StepRole.negativeCheck], durations: const []);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.61 | FIELD-10 | the row R12 with the role `negativeCheck` and no duration, passed, held 12 s | warning / timedTestStopped / `cell-types.GR11`: with no duration, the negative check takes the default of its general rule (the 47 s of GR21; rule 1), and 12 s does not reach it (decision D39 (1): "also when the duration is the default of a general rule") | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.62',
      'FIELD-10',
      field10,
      (t, r) {
        r12(t, roles: const [StepRole.positiveCheck], durations: const []);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.62 | FIELD-10 | the row R12 with the role `positiveCheck` and no duration, passed, held 12 s | warning / timedTestStopped / `cell-types.GR11`: with no duration, the positive check takes the default of its general rule (the 4 min of GR22; rule 1), and 12 s does not reach it | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.63',
      'FIELD-58',
      field58,
      (t, r) {
        level(t, 'GR10', WarningLevel.warning);
        checkAndPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.63 | FIELD-58 | GR10 made a warning, as GR11; the row of R11.47, held 12 s | warning / timedTestStopped / `cell-types.GR11`: both roles are short at equal levels, and the check's rule keeps the key (rule 6; decision 9.43) | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.64',
      'FIELD-57',
      field57,
      (t, r) {
        r12(
          t,
          roles: const [
            StepRole.negativeCheck,
            StepRole.positiveCheck,
            StepRole.preBreathe,
          ],
          durations: [
            const UndecidedDuration(
              'trial.Q35',
              forRole: StepRole.negativeCheck,
            ),
            const UndecidedDuration(
              'trial.Q36',
              forRole: StepRole.positiveCheck,
            ),
            timed(
              '20',
              DurationKind.minimum,
              true,
              forRole: StepRole.preBreathe,
            ),
          ],
        );
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'info/timedTestStopped/cell-types.GR10 @R12',
        'nj cell-types.GR11/trial.Q35 raise @R12',
        'nj cell-types.GR11/trial.Q36 raise @R12',
      ],
      line: r'''| R11.64 | FIELD-57 | the row R12 with the roles negative check, positive check and pre-breathe, the durations of the two checks undecided (`trial.Q35`, `trial.Q36`) and `20 s, minimum, keep going yes, for pre-breathe`; passed, held 12 s | info / timedTestStopped / `cell-types.GR10`: the pre-breathe is short; and not judged `cell-types.GR11` twice, wouldRaise true, question `trial.Q35` and question `trial.Q36`: one entry for each question, also when two questions share one general rule (decision 9.48) | `info/timedTestStopped/cell-types.GR10 @R12`; `nj cell-types.GR11/trial.Q35 raise @R12`; `nj cell-types.GR11/trial.Q36 raise @R12` |''',
    ),
    // The rows of milestone M4 for the review of the gate of M3 (findings
    // 1 and 2) name no requirement: theirs are of milestone M3.
    RuleRow(
      'R11.66',
      'none',
      field58,
      (t, r) {
        t.generalRules.remove('cell-types.GR10');
        level(t, 'GR11', WarningLevel.critical);
        checkAndPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      [
        'critical/timedTestStopped/cell-types.GR11 @R12',
        'nj cell-types.GR10/generalRuleMissing raise @R12',
      ],
      line: r'''| R11.66 | none | GR10 absent from the file, GR11 made critical; the row of R11.47, held 12 s | critical / timedTestStopped / `cell-types.GR11`: the negative check is short and its rule, which can be read, is at the top level, which no reading of GR10 can exceed; and not judged `cell-types.GR10`, reason `generalRuleMissing`, wouldRaise true, beside it (review of the gate of M3, finding 1; decision 9.55; before: the entry not judged alone) | `critical/timedTestStopped/cell-types.GR11 @R12`; `nj cell-types.GR10/generalRuleMissing raise @R12` |''',
    ),
    RuleRow(
      'R11.67',
      'none',
      field58,
      (t, r) {
        t.generalRules.remove('cell-types.GR10');
        checkAndPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(seconds: 12));
      },
      ['nj cell-types.GR10/generalRuleMissing @R12'],
      line: r'''| R11.67 | none | GR10 absent from the file; the row of R11.47 at the levels of F, held 12 s | not judged `cell-types.GR10`, reason `generalRuleMissing`: both roles are short, and the level of the pre-breathe, which cannot be read, may be above the warning of GR11 (decision 9.55) | `nj cell-types.GR10/generalRuleMissing @R12` |''',
    ),
    RuleRow(
      'R11.68',
      'none',
      field57,
      (t, r) {
        level(t, 'GR10', WarningLevel.critical);
        unitOpenPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(minutes: 30));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.68 | none | GR10 made critical; the row R12 with the roles negative check and pre-breathe, `100 min, minimum, keep going yes, for negative check` and the number 7 with its unit undecided (`trial.Q81`), minimum, for pre-breathe; passed, held 30 min | warning / timedTestStopped / `cell-types.GR11`, and nothing not judged: the negative check is short, and 30 min reaches 7 s and 7 min, so no answer of the open unit can make the pre-breathe short (review of the gate of M3, finding 2; decision 9.56; before: also not judged `cell-types.GR10`, question `trial.Q81`, wouldRaise true) | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.69',
      'none',
      field57,
      (t, r) {
        t.generalRules.remove('cell-types.GR10');
        unitOpenPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(minutes: 30));
      },
      ['warning/timedTestStopped/cell-types.GR11 @R12'],
      line: r'''| R11.69 | none | GR10 absent from the file; the row of R11.68, held 30 min | warning / timedTestStopped / `cell-types.GR11`, and nothing not judged: the pre-breathe is never short, so its rule is never needed (decision 9.56; before: also not judged `cell-types.GR10`, question `trial.Q81`, wouldRaise true) | `warning/timedTestStopped/cell-types.GR11 @R12` |''',
    ),
    RuleRow(
      'R11.70',
      'none',
      field57,
      (t, r) {
        level(t, 'GR10', WarningLevel.critical);
        unitOpenPreBreathe(t);
        r.answer('R12', AnswerState.passed, held: const Duration(minutes: 3));
      },
      [
        'warning/timedTestStopped/cell-types.GR11 @R12',
        'nj cell-types.GR10/trial.Q81 raise @R12',
      ],
      line: r'''| R11.70 | none | GR10 made critical; the row of R11.68, held 3 min | warning / timedTestStopped / `cell-types.GR11`; and not judged `cell-types.GR10`, question `trial.Q81`, wouldRaise true: 3 min reaches 7 s but not 7 min, so one answer of the open unit makes the pre-breathe short, at a higher level (decision 9.56) | `warning/timedTestStopped/cell-types.GR11 @R12`; `nj cell-types.GR10/trial.Q81 raise @R12` |''',
    ),
    RuleRow(
      'R11.71',
      'FIELD-58',
      field58,
      (t, r) {
        r12(t, openRole: 'trial.Q50', durations: const []);
        r.answer('R12', AnswerState.passed, held: const Duration(minutes: 1));
      },
      ['nj cell-types.GR11/trial.Q50 @R12'],
      line: r'''| R11.71 | FIELD-58 | the row of R11.52 (its one role undecided, `trial.Q50`, no duration), passed, held 1 min | not judged `cell-types.GR11`, question `trial.Q50`, wouldRaise false: the answer pre-breathe has no duration, 1 min reaches the 47 s of GR21 (the answer negative check), and only the answer positive check is short (the 4 min of GR22), so some answers raise and others do not (decision D37 (d)); review of the tests of the Sidewinder answers, finding 3 | `nj cell-types.GR11/trial.Q50 @R12` |''',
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
