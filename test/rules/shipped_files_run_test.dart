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

// judgeRun on the REAL generated files of assets/checklists/, decoded as
// shipped, and on invented variants of them decided in part: the function
// runs on them, never throws, and returns "not judged" for exactly the
// limits and levels whose open parts the answers of the sheet do not settle
// (decision D38 (C), decisions D36 (1) and D37 of the main session), as an
// oracle written in this file finds them, and records no warning where one
// answer gives nothing. The only real values it asserts are the levels of
// the warnings of decision D39 (a timed test stopped before its duration,
// a solid state sensor that reads zero in air, a cell without installation
// date), each in a test that quotes the sentence of REQUIREMENTS.md that
// gives it. The numbers typed, the times held, the dates and the variants
// are invented fixtures.
//
// Since Arnaud answered the questions of the Sidewinder sheet (2026-12-06,
// written in two rounds, decisions D46 and D52), no shipped file leaves open
// a role, a "keep going" or the side of a printed limit. The tests that
// held those cases on the real file hold them on INVENTED COPIES of it,
// made in memory (never written), with an invented question that no sheet
// asks; and what his answers decided is held on the real generated file,
// beside the line of the sheet that gives it. Since his answers of
// 2026-12-07 (Q41 to Q46, written in a third round, decision D57), the ticks
// of R22 and R23, the level of the limit of the column C1 and the edge of
// the limits of the columns C1 and C3 are decided too, and held on the real
// file as the sheet writes them; row R12 and its two values left the list.
// The sheet is a DRAFT, not validated: those tests hold what it says today,
// not a validated fact.
//
// The whole runs compare what is not judged by key AND place (the value,
// the cell or the row), assert a warning wherever every answer of a limit
// raises one (decision D54 (b)), and assert that every warning of a limit
// or a level that they record is one that the oracle raises at that place.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/rules/computed.dart';
import 'package:universal_ccr_checklist/rules/durations.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/events.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/trial.dart';
import 'support/whole_run.dart';

const folder = 'assets/checklists';
const field35 =
    'L86: "A failed step is a warning if the step is optional and a critical '
    'warning if it is mandatory, which means every step that is not '
    'optional."';
const field39 =
    'L88: "a value outside a range printed by a checklist is a warning also '
    'for battery voltages, intermediate pressures and PO2."';
const field57 =
    'L92: "A timed test stopped before its duration is recorded and is a '
    'warning; this includes the pre-breathe."';
const field58 =
    'L92: "For the positive and negative checks, if the time defined by the '
    'checklist is not reached, it is a critical warning."';
const cell33 =
    'L135: "A cell without an installation date gets a warning that says so. '
    'It is an info (blue): if the cell is too old, the linearity check will '
    'show it."';
const cell31 =
    'L151: "So my own millivolt levels for galvanic cells, which come from '
    'no model\'s documentation, do not apply to a solid state sensor; a '
    'millivolt range printed by the model\'s checklist or manual does; the '
    'age limit and the 75% linearity limit always apply."';
const cell34 =
    'L151: "When a solid state sensor reads 0 mV in air, it is a critical '
    'warning: the potential causes are multiple (lack of power, faulty '
    'wiring, sensor failure, reversed polarity, etc.) but are all life '
    'threatening."';
// Sentences whose requirement belongs to a milestone that proves it on a
// screen or at the completion (M5, M7): quoted beside the content of the
// sheet that follows them, their numbers not named here.
const unticked =
    'L93: "The step can stay unticked when the checklist is completed"';
const reminderInPlace =
    'L100: "A reminder that is one step inside a checklist, such as the FX '
    'CCR pre-jump drill, is shown in place, without a tick."';
const depthBySetting =
    'L37: "the Imperial setting only changes depths to feet and weights to '
    'pounds (lb)."';
// The sentences of line 207 on the millivolts of the Sidewinder (Arnaud's
// yes to W10 (a), 2026-12-07), which the sheet cites beside the limits of
// the columns C1 and C3 and the notes R50 and R51; each is named only by
// the test that proves it on the shipped file.
const pre40 =
    'L207: "The millivolt steps of the Sidewinder show the ranges of the '
    'KISS manual: 9 to 13 mV in air, 35 to 60 mV in oxygen."';
const pre41 =
    'L207: "A reading above 13 mV in air is a critical warning (red): the '
    'manual says "DO NOT DIVE" outside that range."';
const pre42 = 'L207: "A reading above 60 mV in oxygen is a warning (orange)."';
const pre43 =
    'L207: "A reading of exactly 13 mV or exactly 60 mV raises nothing."';

/// The words of REQUIREMENTS.md for the three levels of a warning
/// ([redWords], [blueAndOrangeWords]), each with the level of lib/data that
/// has that name.
const redWords = 'L88: "it is a critical warning (red)."';
const blueAndOrangeWords =
    'L179: "an info (blue) during that month, then a warning (orange) at the '
    'limit"';
const levelWords = {
  'info (blue)': WarningLevel.info,
  'warning (orange)': WarningLevel.warning,
  'critical warning (red)': WarningLevel.critical,
};

/// The words between the quotes of [sentence], written `L<n>: "<quote>"`.
String quoteOf(String sentence) =>
    RegExp(r'^L\d+: "(.*)"$').firstMatch(sentence)![1]!;

/// The words of the sheet that say which side of its number raises a
/// limit (docs/content/FORMAT.md, "Limits": "`below` | smaller than the
/// number. The number itself does not raise it.", "`at or below` | smaller
/// than the number, or equal to it.", and the two of `above`): the side,
/// and whether the number itself raises it.
const limitWords = {
  'below': (LimitSide.low, false),
  'at or below': (LimitSide.low, true),
  'above': (LimitSide.high, false),
  'at or above': (LimitSide.high, true),
};

/// A limit line of a column block of the sheet whose level, side and edge
/// are decided (FORMAT.md, "Limits"): its level word, its side words (a key
/// of [limitWords]), its number and its unit.
final _decidedLimit = RegExp(
  r'^- Limit: (\w+) when (at or above|above|at or below|below) '
  r'([0-9.]+) (\S+)$',
);

void main() {
  final cellTypes = decodeCellTypesFileText(
    File('$folder/cell-types.json').readAsStringSync(),
  ).file!;
  final appTexts = decodeAppTextsFileText(
    File('$folder/app-texts.json').readAsStringSync(),
  ).file!;
  final modelTexts = {
    for (final f in Directory(folder).listSync().whereType<File>())
      if (f.path.endsWith('.json') &&
          !f.path.endsWith('/cell-types.json') &&
          !f.path.endsWith('/app-texts.json'))
        f.path: f.readAsStringSync(),
  };
  ModelFile decodeModel(String text, [CellTypesFile? types]) =>
      decodeModelFileText(
        text,
        origin: ChecklistOrigin.shipped,
        cellTypes: types ?? cellTypes,
        appTexts: appTexts,
      ).file!.file;
  final models = [for (final text in modelTexts.values) decodeModel(text)];

  /// TEST FIXTURE: a copy in memory of each generated model file (never
  /// written), in which [change] is given every row of every list, as JSON,
  /// with the invented question of its model, and says whether it changed
  /// it. Only the copies with a row changed are given.
  List<ModelFile> inventedCopies(
    bool Function(Map<String, Object?> row, Map<String, Object?> asked) change,
  ) => [
    for (final text in modelTexts.values)
      if (_changedRows(text, change) case (final copy, final changed)
          when changed > 0)
        decodeModel(copy),
  ];

  // The real Sidewinder file: its negative check, its positive check and its
  // pre-breathe (decision D39 (1) and (2)). The times held are invented
  // fixtures; each duration is the one that the file gives the row, read by
  // resolveDuration. [model] is the real file, or an invented copy of it.
  final sidewinder = models.firstWhere((m) => m.model.id == 'sidewinder');
  ChecklistList listOf(String rowId, [ModelFile? model]) =>
      (model ?? sidewinder).lists.firstWhere(
        (l) => rowsOf(l).any((r) => r.id == rowId),
      );
  ChecklistRow rowOf(String rowId, [ModelFile? model]) =>
      rowsOf(listOf(rowId, model)).singleWhere((r) => r.id == rowId);
  List<String> heldFor(
    String rowId,
    Duration held, [
    ModelFile? model,
    bool all = false,
  ]) => summarise(
    judgeRun(
      RunJudgementInput(
        list: listOf(rowId, model),
        model: model ?? sidewinder,
        cellTypes: cellTypes,
        date: d('2024-06-15'),
        answers: [
          RunAnswer(
            answerId: 1,
            stepKey: rowId,
            state: AnswerState.passed,
            held: held,
          ),
        ],
      ),
    ),
  ).where((e) => all || e.contains('GR10') || e.contains('GR11')).toList();
  Duration durationOf(String rowId, StepRole? role, [ModelFile? model]) =>
      (resolveDuration(
        rowOf(rowId, model),
        role,
        cellTypes,
      ) as ResolvedDuration).asDuration!;
  WarningLevel levelOf(String rule) =>
      LevelRule.of(cellTypes, rule).part.answers.single as WarningLevel;
  String typeOf(CellKind kind) =>
      cellTypes.cellTypes.firstWhere((t) => t.kind.valueOrNull == kind).id;
  final galvanic = typeOf(CellKind.galvanic);
  final solid = typeOf(CellKind.solidState);

  // Invented cells: a galvanic and a solid state sensor, with both dates,
  // and a galvanic cell without manufacture date.
  final cells = <int, CellSpec>{
    1: (
      position: 1,
      typeKey: galvanic,
      installed: d('2023-03-14'),
      manufacture: const MonthDate(2022, 7),
    ),
    2: (
      position: 2,
      typeKey: solid,
      installed: d('2022-09-02'),
      manufacture: const MonthDate(2021, 11, 23),
    ),
    3: (
      position: 3,
      typeKey: galvanic,
      installed: d('2024-01-09'),
      manufacture: null,
    ),
  };

  test('the shipped files decode, and there is at least one checklist', () {
    expect(models, isNotEmpty);
    expect(models.expand((m) => m.lists), isNotEmpty);
  });

  test('the invented questions of the copies made in memory are asked by no '
      'shipped file, the cell types file included', () {
    for (final model in models) {
      final text = modelTexts.values.firstWhere(
        (t) => (jsonDecode(t) as Map)['model']['id'] == model.model.id,
      );
      for (final n in _inventedNumbers) {
        final q = _inventedQuestion(model.model.id, n);
        expect(text, isNot(contains('"$q"')));
        expect(questionsIn(model), isNot(contains(q)));
      }
    }
    final typesText = File('$folder/cell-types.json').readAsStringSync();
    expect(typesText, isNot(contains('"$_inventedTypesQuestion"')));
    expect(questionsIn(cellTypes), isNot(contains(_inventedTypesQuestion)));
  });

  test('FIELD-35 $field35 On an invented file: no shipped file leaves a tick '
      'open since 2026-12-07 (the Sidewinder R22 and R23, sidewinder.Q44, '
      'answered). On a copy of each shipped file whose ticks are all made '
      'undecided, and on the shipped files, a failed step whose tick the '
      'sheet has not decided records the lower of the two levels, and what '
      'is left waits for the question of the tick (decision D36 (1))', () {
    expectQuoted(field35);
    final levels = [
      for (final rule in [failedOptionalLevelRule, failedMandatoryLevelRule])
        LevelRule.of(cellTypes, rule).part.answers.single as WarningLevel,
    ]..sort((a, b) => a.index.compareTo(b.index));
    final copies = inventedCopies((row, asked) {
      if (!const {'optional', 'mandatory'}.contains(row['tick'])) return false;
      row['tick'] = asked;
      return true;
    });
    expect(copies, isNotEmpty);
    var met = 0;
    for (final model in [...models, ...copies]) {
      for (final list in model.lists) {
        for (final row in rowsOf(list)) {
          final tick = row.tick;
          if (tick is! Undecided<Tick>) continue;
          met++;
          final judged = judgeRun(
            RunJudgementInput(
              list: list,
              model: model,
              cellTypes: cellTypes,
              date: d('2024-06-15'),
              answers: [
                RunAnswer(
                  answerId: 1,
                  stepKey: row.id,
                  state: AnswerState.failed,
                ),
              ],
            ),
          );
          final failed = judged.warnings
              .where((w) => w.cause == WarningCause.failedStep)
              .toList();
          expect(failed, hasLength(1), reason: row.id);
          expect(failed.single.level, levels.first, reason: row.id);
          expect(
            judged.notJudged.where((n) => n.question == tick.question),
            hasLength(levels.first == levels.last ? 0 : 1),
            reason: row.id,
          );
        }
      }
    }
    // Not an empty loop: the copies leave every tick undecided.
    expect(met, isPositive);
  });

  test('FIELD-35 $field35 On the real Sidewinder file (draft sheet, not '
      'validated), the rows R15, R16 and R17 (sidewinder.Q14, answered) and '
      'R46 (sidewinder.Q27, answered) are optional, as their sheet line '
      '"- Step: optional" says: each, failed, records one warning, at the '
      'level of the general rule of a failed optional step, and nothing of '
      'it is left not judged', () {
    expectQuoted(field35);
    // REQUIREMENTS.md beside the pre-breathe R46 (sheet: "Origin: REQ "The
    // step can stay unticked when the checklist is completed""); its
    // requirement is proven by the completion (M7), not here.
    expectQuoted(unticked);
    final optional =
        LevelRule.of(cellTypes, failedOptionalLevelRule).part.answers.single
            as WarningLevel;
    for (final code in ['R15', 'R16', 'R17', 'R46']) {
      final line = sheetLine(code, '- Step: ');
      expect(line, '- Step: optional', reason: code);
      final tick = Tick.values.singleWhere(
        (t) => t.wire == line.substring('- Step: '.length),
      );
      final rowId = 'sidewinder.$code';
      expect(rowOf(rowId).tick, Known(tick), reason: rowId);
      final judged = judgeRun(
        RunJudgementInput(
          list: listOf(rowId),
          model: sidewinder,
          cellTypes: cellTypes,
          date: d('2024-06-15'),
          answers: [
            RunAnswer(answerId: 1, stepKey: rowId, state: AnswerState.failed),
          ],
        ),
      );
      expect(summarise(judged), [
        '${optional.wire}/failedStep/$failedOptionalLevelRule @$rowId',
      ], reason: rowId);
    }
  });

  test('On the real Sidewinder file (draft sheet, not validated), R47 is a '
      'reminder, as its sheet line "- Kind: reminder" says (sidewinder.Q29, '
      'answered): it has no tick, and an answer failed and held short on it '
      'is judged nothing, where the same on the step R46 is judged', () {
    // REQUIREMENTS.md beside R47 on the sheet; its requirement is proven by
    // the run screen (M5), not here.
    expectQuoted(reminderInPlace);
    final line = sheetLine('R47', '- Kind: ');
    expect(line, '- Kind: reminder');
    const rowId = 'sidewinder.R47';
    final row = rowOf(rowId);
    expect(
      row.kind,
      Known(
        RowKind.values.singleWhere(
          (k) => k.wire == line.substring('- Kind: '.length),
        ),
      ),
    );
    expect(row.tick, isNull);
    // The time held is an invented fixture.
    List<String> failedAndShort(String id) => summarise(
      judgeRun(
        RunJudgementInput(
          list: listOf(id),
          model: sidewinder,
          cellTypes: cellTypes,
          date: d('2024-06-15'),
          answers: [
            RunAnswer(
              answerId: 1,
              stepKey: id,
              state: AnswerState.failed,
              held: const Duration(seconds: 1),
            ),
          ],
        ),
      ),
    );
    expect(failedAndShort(rowId), isEmpty);
    expect(failedAndShort('sidewinder.R46'), isNotEmpty);
  });

  test('FIELD-39 $field39 On an invented file: no shipped file leaves this '
      'open since 2026-12-06. On copies of each shipped file whose bounds of '
      'a battery have their side made undecided, alone or with their edge, '
      'and on the shipped files, a printed limit whose side the sheet has '
      'not decided stays not judged, also far below and far above its '
      'number: the answers differ (decision D36 (1))', () {
    expectQuoted(field39);
    final copies = [
      for (final alsoTheEdge in [false, true])
        ...inventedCopies((row, asked) {
          var changed = false;
          for (final v in (row['values'] as List<Object?>?) ?? const []) {
            if (v case {
              'battery': final Object _,
              'limits': final List<Object?> limits,
            }) {
              for (final l in limits) {
                if (l case final Map<String, Object?> m
                    when m['number'] != null) {
                  m['side'] = asked;
                  if (alsoTheEdge) m['numberRaises'] = asked;
                  changed = true;
                }
              }
            }
          }
          return changed;
        }),
    ];
    expect(copies, isNotEmpty);
    var met = 0;
    for (final model in [...models, ...copies]) {
      for (final list in model.lists) {
        for (final row in rowsOf(list)) {
          for (final value in row.values?.valueOrNull ?? const <RowValue>[]) {
            for (final (i, limit) in value.limits.indexed) {
              if (limit is! BoundLimit || limit.side is! Undecided) continue;
              final number = limit.number.valueOrNull;
              if (number == null || value.battery == null) continue;
              met++;
              // Invented readings: half and twice the number of the sheet.
              for (final reading in [
                number * ExactDecimal.parse('0.5'),
                number * ExactDecimal.parse('2'),
              ]) {
                final judged = judgeRun(
                  RunJudgementInput(
                    list: list,
                    model: model,
                    cellTypes: cellTypes,
                    date: d('2024-06-15'),
                    answers: [
                      RunAnswer(
                        answerId: 1,
                        stepKey: row.id,
                        state: AnswerState.passed,
                      ),
                    ],
                    values: [
                      RunValue(
                        valueId: 1,
                        answerId: 1,
                        stepKey: row.id,
                        valueKey: value.id,
                        subject: AboutBattery(value.battery!),
                        number: reading,
                      ),
                    ],
                  ),
                );
                final key = '${value.id}#limits[$i]';
                expect(
                  judged.warnings.where((w) => w.limit.key == key),
                  isEmpty,
                );
                expect(
                  judged.notJudged.where((n) => n.what == key).single.question,
                  (limit.side as Undecided<LimitSide>).question,
                );
              }
            }
          }
        }
      }
    }
    expect(met, isPositive);
  });

  test('FIELD-39 $field39 On the real Sidewinder file (draft sheet, not '
      'validated), the limit of the battery V14 of R20 is its sheet line '
      '"- Limit V14: warning when at or below 1.25 V" (sidewinder.Q17, '
      'answered): a reading below its number records one warning at its '
      'level, a reading on its number follows its edge, a reading above it '
      'records nothing, and nothing of it is left not judged', () {
    expectQuoted(field39);
    final line = sheetLine('R20', '- Limit V14: ');
    expect(line, '- Limit V14: warning when at or below 1.25 V');
    final words = RegExp(r'^- Limit V14: (\w+) when (.+) ([0-9.]+) (\S+)$')
        .firstMatch(line)!;
    final level = WarningLevel.values.singleWhere((l) => l.wire == words[1]);
    final (side, edge) = limitWords[words[2]]!;
    final number = ExactDecimal.parse(words[3]!);
    final unit = FormatUnit.values.singleWhere((u) => u.wire == words[4]);
    const rowId = 'sidewinder.R20';
    final value = rowOf(rowId).values!.valueOrNull!
        .singleWhere((v) => v.id == 'sidewinder.V14');
    final limit = value.limits.single as BoundLimit;
    expect(limit.level, Known(level));
    expect(limit.side, Known(side));
    expect(limit.numberRaises, Known(edge));
    expect(limit.number, Known(number));
    expect(limit.unit, Known(unit));
    expect(value.unit, Known<FormatUnit?>(unit));
    // Invented readings: half the number, the number, twice the number.
    final raised = <bool>[];
    for (final reading in [
      number * ExactDecimal.parse('0.5'),
      number,
      number * ExactDecimal.parse('2'),
    ]) {
      final judged = judgeRun(
        RunJudgementInput(
          list: listOf(rowId),
          model: sidewinder,
          cellTypes: cellTypes,
          date: d('2024-06-15'),
          answers: [
            RunAnswer(answerId: 1, stepKey: rowId, state: AnswerState.passed),
          ],
          values: [
            RunValue(
              valueId: 1,
              answerId: 1,
              stepKey: rowId,
              valueKey: value.id,
              subject: AboutBattery(value.battery!),
              number: reading,
            ),
          ],
        ),
      );
      expect(judged.notJudged, isEmpty, reason: '$reading');
      final raises = side == LimitSide.low
          ? reading < number || (edge && reading == number)
          : reading > number || (edge && reading == number);
      raised.add(raises);
      expect(summarise(judged), [
        if (raises)
          '${level.wire}/valueLimit/${value.id}#limits[0] '
              '@$rowId.${value.id} ${value.battery}',
      ], reason: '$reading');
    }
    // What the line says: below and on the number raise, above does not.
    expect(raised, [true, true, false]);
  });

  test('On an invented file: no shipped file leaves this open since '
      '2026-12-06. On copies of each shipped file whose durations have '
      '"keep going" made undecided, one with the roles of their rows as the '
      'file gives them and one with those roles made undecided with a '
      'question of their own, and on the '
      'shipped files, a duration whose only open part is "keep going" is '
      'the number, the unit and the kind of the file, with "keep going" not '
      'decided, whatever role is asked while the role of its row is open; '
      'and a check asked for a role that its row does not have has no '
      'duration (rules.md, R11)', () {
    final copies = [
      for (final rolesToo in [false, true])
        ...inventedCopies((row, asked) {
          final durations = row['durations'] as List<Object?>? ?? const [];
          final timed = [
            for (final t in durations)
              if (t case final Map<String, Object?> m
                  when m['number'] != null && m['for'] == null)
                m,
          ];
          if (timed.isEmpty || timed.length != durations.length) return false;
          for (final t in timed) {
            t['keepGoing'] = asked;
          }
          // The roles wait for a question of their own, as the role and the
          // "keep going" of the draft R46 did (Q27 and Q28): which question
          // each open part carries can then be told.
          if (row['roles'] case final List<Object?> roles when rolesToo) {
            row['roles'] = [for (final _ in roles) _another(asked, 98)];
          }
          return true;
        }),
    ];
    expect(copies, isNotEmpty);
    var open = 0;
    var openRole = 0;
    var bothQuestions = 0;
    var other = 0;
    for (final model in [...models, ...copies]) {
      for (final list in model.lists) {
        for (final row in rowsOf(list)) {
          final single = row.durations.singleOrNull;
          if (single is TimedDuration &&
              single.forRole == null &&
              single.keepGoing is Undecided<bool> &&
              single.number.isKnown &&
              single.unit.isKnown &&
              single.kind.isKnown) {
            open++;
            final kind = single.kind.valueOrNull!;
            final maximum = kind == DurationKind.maximum;
            final expected = ResolvedDuration(
              number: single.number.valueOrNull!,
              unit: single.unit.valueOrNull!,
              kind: kind,
              keepGoing: maximum ? KeepGoing.notOffered : KeepGoing.notDecided,
              keepGoingQuestion: maximum
                  ? null
                  : (single.keepGoing as Undecided<bool>).question,
            );
            expect(resolveDuration(row, null, cellTypes), expected);
            final roleOpen = row.roles.any((r) => r is Undecided<StepRole>);
            if (roleOpen) {
              openRole++;
              // Two open parts, two questions: the "keep going" of a
              // duration that is not a maximum must carry its own.
              final roleQuestions = {
                for (final r in row.roles)
                  if (r is Undecided<StepRole>) r.question,
              };
              expect(
                roleQuestions,
                isNot(contains(expected.keepGoingQuestion)),
                reason: row.id,
              );
              if (!maximum) bothQuestions++;
            }
            for (final role in StepRole.values) {
              if (!roleOpen && !row.roles.contains(Known<StepRole>(role))) {
                continue;
              }
              expect(
                resolveDuration(row, role, cellTypes),
                expected,
                reason: '${row.id} asked for ${role.wire}',
              );
            }
          }
          final roles = {
            for (final r in row.roles)
              if (r is Known<StepRole>) r.value,
          };
          if (roles.length != row.roles.length) continue;
          for (final (has, asked) in [
            (StepRole.negativeCheck, StepRole.positiveCheck),
            (StepRole.positiveCheck, StepRole.negativeCheck),
          ]) {
            if (!roles.contains(has) || roles.contains(asked)) continue;
            other++;
            expect(
              resolveDuration(row, asked, cellTypes),
              const NoDuration(),
              reason: '${row.id} asked for ${asked.wire}',
            );
          }
        }
      }
    }
    // Not empty loops: the copies have such rows, a row whose role is open
    // among them, and the shipped files have checks whose roles are decided.
    expect(open, isPositive);
    expect(openRole, isPositive);
    expect(bothQuestions, isPositive);
    expect(other, isPositive);
  });

  test('FIELD-57 $field57 On the real Sidewinder file (draft sheet, not '
      'validated), R46 is the pre-breathe, its sheet line "- Role: '
      'pre-breathe" (sidewinder.Q27, answered), and its duration is its '
      'sheet line "- Duration: 5 min, minimum, keep going yes" '
      '(sidewinder.Q28, answered), with "keep going" offered; held 3 min, '
      'below that duration, it records one warning at the level of the '
      'general rule of a timed test stopped before its duration, and nothing '
      'is left not judged; held exactly its duration, nothing', () {
    expectQuoted(field57);
    const rowId = 'sidewinder.R46';
    final row = rowOf(rowId);
    final roleLine = sheetLine('R46', '- Role: ');
    expect(roleLine, '- Role: pre-breathe');
    final role = StepRole.values.singleWhere(
      (r) =>
          r.wire.toLowerCase() ==
          roleLine.substring('- Role: '.length).replaceAll('-', ''),
    );
    expect(row.roles, [Known(role)]);
    final durationLine = sheetLine('R46', '- Duration: ');
    expect(durationLine, '- Duration: 5 min, minimum, keep going yes');
    final words = RegExp(
      r'^- Duration: ([0-9.]+) (\S+), (\w+), keep going (yes|no)$',
    ).firstMatch(durationLine)!;
    final resolved = ResolvedDuration(
      number: ExactDecimal.parse(words[1]!),
      unit: DurationUnit.values.singleWhere((u) => u.wire == words[2]),
      kind: DurationKind.values.singleWhere((k) => k.wire == words[3]),
      keepGoing: words[4] == 'yes' ? KeepGoing.offered : KeepGoing.notOffered,
    );
    expect(resolveDuration(row, role, cellTypes), resolved);
    expect(resolveDuration(row, null, cellTypes), resolved);
    expect(resolved.keepGoing, KeepGoing.offered);
    final duration = durationOf(rowId, role);
    const short = Duration(minutes: 3);
    expect(short < duration, isTrue);
    // Everything the run gives, not only the entries of GR10 and GR11.
    expect(heldFor(rowId, short, null, true), [
      '${levelOf(stoppedTestLevelRule).wire}/timedTestStopped/'
          '$stoppedTestLevelRule @$rowId',
    ]);
    expect(heldFor(rowId, duration, null, true), isEmpty);
    expect(
      heldFor(rowId, duration - const Duration(microseconds: 1), null, true),
      hasLength(1),
    );
  });

  test('FIELD-58 $field58 On the real Sidewinder file, the negative check '
      'R35 held 40 s and the positive check R37 held 2 min 59 s, each below '
      'its duration, are each one critical warning; held exactly their '
      'durations, nothing (decision D39 (1) and (2))', () {
    expectQuoted(field58);
    for (final (rowId, role, short) in [
      ('sidewinder.R35', StepRole.negativeCheck, const Duration(seconds: 40)),
      (
        'sidewinder.R37',
        StepRole.positiveCheck,
        const Duration(minutes: 2, seconds: 59),
      ),
    ]) {
      final duration = durationOf(rowId, role);
      expect(short < duration, isTrue, reason: rowId);
      expect(heldFor(rowId, short), [
        'critical/timedTestStopped/cell-types.GR11 @$rowId',
      ]);
      expect(heldFor(rowId, duration), isEmpty, reason: rowId);
    }
  });

  test('FIELD-57 $field57 On an invented file: no shipped file leaves this '
      'open since 2026-12-06. On a copy of the real Sidewinder file whose '
      'pre-breathe R46 has its role and its "keep going" made undecided, '
      'each with its own question, as the draft had them, R46 held 3 min of '
      'its duration records the level of a timed test, the lowest that every '
      'answer of its role gives, and "is it higher?" waits for the question '
      'of the role (decision D37 (c)); held exactly its duration, '
      'nothing', () {
    expectQuoted(field57);
    const rowId = 'sidewinder.R46';
    final question = _inventedQuestion(sidewinder.model.id, 98);
    final copy = inventedCopies((row, asked) {
      if (row['id'] != rowId) return false;
      row['roles'] = [_another(asked, 98)];
      for (final d in row['durations']! as List<Object?>) {
        (d! as Map<String, Object?>)['keepGoing'] = asked;
      }
      return true;
    }).single;
    expect(rowOf(rowId, copy).roles, [Undecided<StepRole>(question)]);
    expect(
      (rowOf(rowId, copy).durations.single as TimedDuration).keepGoing,
      Undecided<bool>(_inventedQuestion(sidewinder.model.id)),
    );
    final duration = durationOf(rowId, StepRole.preBreathe, copy);
    const short = Duration(minutes: 3);
    expect(short < duration, isTrue);
    // The level of a timed test is below the level of a check (GR10 below
    // GR11, read from the cell types file): the lowest is GR10's.
    final test = levelOf(stoppedTestLevelRule);
    expect(test.index, lessThan(levelOf(stoppedCheckLevelRule).index));
    expect(heldFor(rowId, short, copy, true), [
      '${test.wire}/timedTestStopped/$stoppedTestLevelRule @$rowId',
      'nj $stoppedCheckLevelRule/$question raise @$rowId',
    ]);
    expect(heldFor(rowId, duration, copy, true), isEmpty);
    expect(
      heldFor(rowId, duration - const Duration(microseconds: 1), copy, true),
      hasLength(2),
    );
  });

  test('FIELD-35 $field35 On the real Sidewinder file (draft sheet, not '
      'validated), the ticks of R22 and R23 are their sheet line "- Step: '
      'optional" (sidewinder.Q44, answered on 2026-12-07; decision D57). '
      'Failed, each records one warning, at the level of the general rule of '
      'the tick that the line gives, and nothing of it is left not judged; '
      'passed, nothing', () {
    expectQuoted(field35);
    for (final code in ['R22', 'R23']) {
      final line = sheetLine(code, '- Step: ');
      expect(line, '- Step: optional', reason: code);
      final tick = Tick.values.singleWhere(
        (t) => t.wire == line.substring('- Step: '.length),
      );
      final rule = tick == Tick.optional
          ? failedOptionalLevelRule
          : failedMandatoryLevelRule;
      final rowId = 'sidewinder.$code';
      expect(rowOf(rowId).tick, Known(tick), reason: rowId);
      List<String> judged(AnswerState state) => summarise(
        judgeRun(
          RunJudgementInput(
            list: listOf(rowId),
            model: sidewinder,
            cellTypes: cellTypes,
            date: d('2024-06-15'),
            answers: [RunAnswer(answerId: 1, stepKey: rowId, state: state)],
          ),
        ),
      );
      expect(judged(AnswerState.failed), [
        '${levelOf(rule).wire}/failedStep/$rule @$rowId',
      ], reason: rowId);
      expect(judged(AnswerState.passed), isEmpty, reason: rowId);
    }
  });

  // One reading of the column [columnId] of the real Sidewinder worksheet,
  // about the invented cell [cell] of [cells], typed at the row that fills
  // that column, the step passed (TEST FIXTURE: the reading is invented).
  RunJudgement columnReading(String columnId, ExactDecimal reading, int cell) {
    bool fillsIt(ChecklistRow r) =>
        r.fills.any((f) => f.columns.contains(columnId));
    final list = sidewinder.lists.firstWhere((l) => rowsOf(l).any(fillsIt));
    final row = rowsOf(list).singleWhere(fillsIt);
    final c = cells[cell]!;
    return judgeRun(
      RunJudgementInput(
        list: list,
        model: sidewinder,
        cellTypes: cellTypes,
        date: d('2024-06-15'),
        answers: [
          RunAnswer(answerId: 1, stepKey: row.id, state: AnswerState.passed),
        ],
        values: [
          RunValue(
            valueId: 1,
            answerId: 1,
            stepKey: row.id,
            valueKey: columnId,
            subject: AboutCell(cell),
            number: reading,
            cellTypeKey: c.typeKey,
          ),
        ],
        cells: {
          cell: RunCell(
            cellId: cell,
            position: c.position,
            installationDate: c.installed,
            manufacture: c.manufacture,
          ),
        },
      ),
    );
  }

  WorksheetColumn columnOf(String id) => sidewinder.worksheets
      .expand((w) => w.columns)
      .singleWhere((c) => c.id == id);

  /// The limit line of the block "### Column [code]" of the sheet, read
  /// with the words of FORMAT.md, and compared with the one limit of that
  /// column in the generated file.
  ({
    WarningLevel level,
    LimitSide side,
    bool edge,
    ExactDecimal number,
    FormatUnit unit,
  })
  columnLimitOf(String code, String expectedLine) {
    final line = sheetBlockLine('### Column $code', '- Limit: ');
    expect(line, expectedLine);
    final m = _decidedLimit.firstMatch(line);
    expect(m, isNotNull, reason: line);
    final (side, edge) = limitWords[m![2]]!;
    final words = (
      level: WarningLevel.values.singleWhere((l) => l.wire == m[1]),
      side: side,
      edge: edge,
      number: ExactDecimal.parse(m[3]!),
      unit: FormatUnit.values.singleWhere((u) => u.wire == m[4]),
    );
    final model = sidewinder.model.id;
    final limit = columnOf('$model.$code').limits.single as BoundLimit;
    expect(limit.level, Known(words.level));
    expect(limit.side, Known(words.side));
    expect(limit.numberRaises, Known(words.edge));
    expect(limit.number, Known(words.number));
    expect(limit.unit, Known(words.unit));
    return words;
  }

  /// The warnings of the limits about the one reading of [judged].
  List<JudgedWarning> aboutTheReading(RunJudgement judged) => [
    for (final w in judged.warnings)
      if (w.cause == WarningCause.valueLimit && w.place.valueId == 1) w,
  ];

  /// The column [code] of the worksheet W1, whose limit line is
  /// [expectedLine], decided: for the galvanic cell 1 and the solid state
  /// sensor 2, a reading past its number on its side records one warning at
  /// the level of the line, keyed by the column of the model file, about
  /// that reading; a reading on its number follows the edge of the line; a
  /// reading on the other side records nothing of the column; and nothing
  /// of the column is ever left not judged. Returns the words of the line.
  ({
    WarningLevel level,
    LimitSide side,
    bool edge,
    ExactDecimal number,
    FormatUnit unit,
  })
  holdsDecidedColumn(String code, String expectedLine) {
    final words = columnLimitOf(code, expectedLine);
    final columnId = '${sidewinder.model.id}.$code';
    final key = '$columnId#limits[0]';
    // Invented readings: half the number, the number, twice the number.
    final factors = ['0.5', '1', '2'];
    for (final cell in [1, 2]) {
      final raised = <bool>[];
      for (final factor in factors) {
        final reading = words.number * ExactDecimal.parse(factor);
        final judged = columnReading(columnId, reading, cell);
        final raises = words.side == LimitSide.low
            ? reading < words.number || (words.edge && reading == words.number)
            : reading > words.number || (words.edge && reading == words.number);
        raised.add(raises);
        final ofColumn = judged.warnings.where((w) => w.limit.key == key);
        if (raises) {
          final warned = aboutTheReading(judged);
          expect(warned.map((w) => (w.level, w.limit.key)), [
            (words.level, key),
          ], reason: 'cell $cell, $reading');
          final w = warned.single;
          expect(w.place.valueKey, columnId);
          expect(w.place.cellId, cell);
          expect(w.limit.side, words.side);
          expect(w.limit.number, words.number);
          expect(w.limit.numberRaises, words.edge);
          expect(w.limit.unit, words.unit);
        } else {
          expect(ofColumn, isEmpty, reason: 'cell $cell, $reading');
        }
        expect(
          judged.notJudged.where((e) => e.what == key),
          isEmpty,
          reason: 'cell $cell, $reading',
        );
      }
      // What a line "above" with the number itself not raising says: only
      // twice the number raises.
      if (words.side == LimitSide.high && !words.edge) {
        expect(raised, [false, false, true], reason: 'cell $cell');
      }
    }
    return words;
  }

  test('CELL-31 $cell31 (the part "a millivolt range printed by the '
      'model\'s checklist or manual does", for a solid state sensor as for a '
      'galvanic cell) On the real Sidewinder file (draft sheet, not '
      'validated), the column C3 of the worksheet W1 (the reading in oxygen) '
      'has its sheet line "- Limit: warning when above 60 mV" (the range of '
      'the KISS manual, sidewinder.Q31 answered; its edge by sidewinder.Q46, '
      'answered on 2026-12-07; decision D57). For a galvanic cell and for a '
      'solid state sensor, a reading strictly above its number records one '
      'warning at the level of the line, keyed by the column of the model '
      'file; exactly on it and under it, nothing of the column; nothing is '
      'left not judged (rules.md, R14, rules 3 and 4)', () {
    expectQuoted(cell31);
    holdsDecidedColumn('C3', '- Limit: warning when above 60 mV');
  });

  test('CELL-31 $cell31 (the part "a millivolt range printed by the '
      'model\'s checklist or manual does", for a solid state sensor as for a '
      'galvanic cell) On the real Sidewinder file (draft sheet, not '
      'validated), the column C1 of the worksheet W1 (the reading in air) has '
      'its sheet line "- Limit: critical when above 13 mV" (its level by '
      'sidewinder.Q45 and its edge by sidewinder.Q46, answered on 2026-12-07; '
      'decision D57; until then an open level and an open edge, decisions '
      'D37, D52 (a) and D54 (a); its level and its number are those of the '
      'sentence of line 207 that the sheet cites, held by the test of that '
      'sentence '
      'below). For a galvanic cell and for a solid state sensor, a reading '
      'strictly above its number records one warning at the decided level of '
      'the line, never an "at least" level: nothing is left not judged beside '
      'it; exactly on its number and under it, nothing of the column', () {
    expectQuoted(cell31);
    holdsDecidedColumn('C1', '- Limit: critical when above 13 mV');
  });

  /// The one column of the worksheets of the real Sidewinder file that
  /// shows a part the diver fills with [type] and that carries limits.
  WorksheetColumn columnHolding(PartType type) {
    final parts = {
      for (final def in cellTypes.definitions)
        for (final part in def.parts)
          if (part.body.holds?.valueOrNull?.type == Known(type)) part.id,
    };
    final columns = [
      for (final w in sidewinder.worksheets)
        for (final c in w.columns)
          if (parts.contains(c.part?.valueOrNull) && c.limits.isNotEmpty) c,
    ];
    expect(columns, hasLength(1), reason: '$type');
    return columns.single;
  }

  /// The code of the sheet of an identifier of the Sidewinder file
  /// (`sidewinder.C1` gives `C1`).
  String codeOf(String id) => id.substring(id.indexOf('.') + 1);

  /// What [sentence] ([pre41] or [pre42]) says of the readings of [type]:
  /// "A reading above <number> <unit> in <gas> is a <level words>". On the
  /// real file, the one column of [type] with limits cites the sentence
  /// beside its limit line, and that line is the sentence read with the
  /// words of FORMAT.md ("above": the number itself does not raise it); for
  /// the galvanic cell 1 and the solid state sensor 2, a reading above the
  /// number records one warning at the level of the sentence, of that
  /// column; nothing is left not judged.
  void holdsAbove(String sentence, String gas, PartType type) {
    expectQuoted(sentence);
    expectQuoted(redWords);
    expectQuoted(blueAndOrangeWords);
    final quote = quoteOf(sentence);
    final m = RegExp(
      '^A reading above ([0-9.]+) (\\S+) in $gas is an? '
      '(${levelWords.keys.map(RegExp.escape).join('|')})',
    ).firstMatch(quote);
    expect(m, isNotNull, reason: quote);
    final level = levelWords[m![3]]!;
    final column = columnHolding(type);
    final code = codeOf(column.id);
    // The sheet cites the sentence beside the limit of the column.
    sheetBlockLine('### Column $code', '  - Origin: REQ "$quote"');
    final words = holdsDecidedColumn(
      code,
      '- Limit: ${level.wire} when above ${m[1]} ${m[2]}',
    );
    expect(words.level, level);
    expect(words.side, LimitSide.high);
    expect(words.edge, isFalse);
    expect(words.number, ExactDecimal.parse(m[1]!));
    expect(words.unit.wire, m[2]);
  }

  test('PRE-41 $pre41 On the real Sidewinder file (draft sheet, not '
      'validated), the one column of its worksheets that holds the '
      'millivolts in air and carries a limit (C1) cites this sentence beside '
      'its limit, whose line is the sentence: critical, above its number, in '
      'its unit; for a galvanic cell and for a solid state sensor, a reading '
      'above that number records one critical warning (red) of that column, '
      'and nothing is left not judged', () {
    holdsAbove(pre41, 'air', PartType.cellMillivoltsInAir);
  });

  test('PRE-42 $pre42 On the real Sidewinder file (draft sheet, not '
      'validated), the one column of its worksheets that holds the '
      'millivolts in oxygen and carries a limit (C3) cites this sentence '
      'beside its limit, whose line is the sentence: warning, above its '
      'number, in its unit; for a galvanic cell and for a solid state '
      'sensor, a reading above that number records one warning (orange) of '
      'that column, and nothing is left not judged', () {
    holdsAbove(pre42, 'oxygen', PartType.cellMillivoltsInOxygen);
  });

  test('PRE-43 $pre43 On the real Sidewinder file (draft sheet, not '
      'validated), the columns of the millivolts in air (C1) and in oxygen '
      '(C3) cite this sentence beside their limits, whose numbers are those '
      'of the sentence; a reading of exactly the number in air, typed in C1, '
      'and of exactly the number in oxygen, typed in C3, for each invented '
      'cell (two galvanic cells and a solid state sensor), records no '
      'warning of a limit or a level of the millivolts about that reading '
      'and leaves none of them not judged (the age of the cell is judged '
      'apart)', () {
    expectQuoted(pre43);
    final quote = quoteOf(pre43);
    final m = RegExp(
      r'^A reading of exactly ([0-9.]+) (\S+) or exactly ([0-9.]+) (\S+) '
      r'raises nothing\.$',
    ).firstMatch(quote);
    expect(m, isNotNull, reason: quote);
    for (final (type, number, unit) in [
      (PartType.cellMillivoltsInAir, m![1]!, m[2]!),
      (PartType.cellMillivoltsInOxygen, m[3]!, m[4]!),
    ]) {
      final column = columnHolding(type);
      sheetBlockLine(
        '### Column ${codeOf(column.id)}',
        '  - Origin: REQ "$quote"',
      );
      final limit = column.limits.single as BoundLimit;
      final reading = ExactDecimal.parse(number);
      expect(limit.number, Known(reading), reason: column.id);
      expect(limit.unit.valueOrNull?.wire, unit, reason: column.id);
      // The limits and levels that judge a reading in millivolts: those of
      // the column and the levels of the cell types for that quantity (the
      // age of the cell is judged apart, rules.md, R13).
      final ofTheReading = {
        for (final (i, _) in column.limits.indexed) '${column.id}#limits[$i]',
        for (final l in cellTypes.levels)
          if (l.quantity == Quantity.millivoltsInAir ||
              l.quantity == Quantity.millivoltsInOxygen)
            l.id,
      };
      for (final cell in cells.keys) {
        final judged = columnReading(column.id, reading, cell);
        expect(
          aboutTheReading(judged).map(summary),
          isEmpty,
          reason: '${column.id}, cell $cell, $reading',
        );
        expect(
          judged.notJudged.where((n) => ofTheReading.contains(n.what)),
          isEmpty,
          reason: '${column.id}, cell $cell, $reading',
        );
      }
    }
  });

  test('PRE-40 $pre40 On the real Sidewinder file (draft sheet, not '
      'validated), the step that fills the column of the millivolts in air '
      '(C1) has one note (R50), and the step that fills the column of the '
      'millivolts in oxygen (C3) has one note (R51); each cites this '
      'sentence, and its English text shows both numbers of the range of its '
      'gas and its unit; the upper number of each range is the number of '
      'the limit of its column', () {
    expectQuoted(pre40);
    final quote = quoteOf(pre40);
    final m = RegExp(
      r'the KISS manual: ([0-9.]+) to ([0-9.]+) (\S+) in air, '
      r'([0-9.]+) to ([0-9.]+) (\S+) in oxygen\.$',
    ).firstMatch(quote);
    expect(m, isNotNull, reason: quote);
    final rows = [for (final l in sidewinder.lists) ...rowsOf(l)];
    for (final (type, low, high, unit) in [
      (PartType.cellMillivoltsInAir, m![1]!, m[2]!, m[3]!),
      (PartType.cellMillivoltsInOxygen, m[4]!, m[5]!, m[6]!),
    ]) {
      final column = columnHolding(type);
      final step = rows.singleWhere(
        (r) => r.fills.any((f) => f.columns.contains(column.id)),
      );
      final notes = [
        for (final r in rows)
          if (r.parent == step.id && r.kind == const Known(RowKind.note)) r,
      ];
      expect(notes, hasLength(1), reason: step.id);
      final note = notes.single;
      sheetLine(codeOf(note.id), '  - Origin: REQ "$quote"');
      final text = note.text.single.valueOrNull!['en']!;
      for (final number in [low, high]) {
        expect(
          RegExp('(?<![0-9.])${RegExp.escape(number)}(?![0-9.])')
              .hasMatch(text),
          isTrue,
          reason: '${note.id}: "$text" and $number',
        );
      }
      expect(text, contains(unit), reason: note.id);
      final limit = column.limits.single as BoundLimit;
      expect(limit.number, Known(ExactDecimal.parse(high)), reason: column.id);
      expect(limit.unit.valueOrNull?.wire, unit, reason: column.id);
    }
  });

  test('On the real Sidewinder file (draft sheet, not validated), a reading '
      'of a galvanic cell far under the levels of its cell type, in the '
      'column C1 (in air) and in the column C3 (in oxygen), whose own limits '
      'are above their numbers: the limit of the column and the levels of '
      'the cell type judge the one reading, and one warning is recorded, at '
      'the highest level raised, the level of the cell type; nothing of the '
      'column is recorded or left not judged (rules.md, R14, rules 1 and '
      '2)', () {
    for (final (columnId, quantity) in [
      ('sidewinder.C1', Quantity.millivoltsInAir),
      ('sidewinder.C3', Quantity.millivoltsInOxygen),
    ]) {
      final column = columnOf(columnId).limits.single as BoundLimit;
      expect(column.side, const Known(LimitSide.high));
      final levels = [
        for (final l in cellTypes.levels)
          if (l.quantity == quantity &&
              (l.cellType == Known<String?>(galvanic) ||
                  l.cellType == const Known<String?>(null)))
            if (l.limit case final BoundLimit b
                when b.side == const Known(LimitSide.low) &&
                    b.number.isKnown &&
                    b.level.isKnown)
              (l.id, b.level.valueOrNull!, b.number.valueOrNull!),
      ];
      expect(levels, isNotEmpty, reason: columnId);
      // Invented reading: half the lowest number of those levels, so that
      // every one of them raises its level.
      final reading =
          levels.map((l) => l.$3).reduce((a, b) => a < b ? a : b) *
          ExactDecimal.parse('0.5');
      expect(reading < column.number.valueOrNull!, isTrue);
      final highest = levels
          .map((l) => l.$2)
          .reduce((a, b) => a.index >= b.index ? a : b);
      final first = levels.firstWhere((l) => l.$2 == highest).$1;
      final judged = columnReading(columnId, reading, 1);
      expect(aboutTheReading(judged).map((w) => (w.level, w.limit.key)), [
        (highest, first),
      ], reason: columnId);
      final key = '$columnId#limits[0]';
      expect(judged.warnings.where((w) => w.limit.key == key), isEmpty);
      expect(judged.notJudged.where((e) => e.what == key), isEmpty);
    }
  });

  test('On the real Sidewinder file (draft sheet, not validated), V5 of R10 '
      'is its sheet line "- Value V5: cell age from installation, months, '
      'filled by the application, per cell" (sidewinder.Q11, answered): the '
      'file says it is not required and gives it no limit; a number stored '
      'for it is never judged as a number, whatever it is, and its absence '
      'is judged nothing; the age of the cell is judged once, by the age '
      'levels of its cell type, as judgeCellAge judges it', () {
    final line = sheetLine('R10', '- Value V5: ');
    expect(
      line,
      '- Value V5: cell age from installation, months, filled by the '
      'application, per cell',
    );
    expect(sheetLine('R10', '- Limit V5: '), '- Limit V5: none');
    const rowId = 'sidewinder.R10';
    final value = rowOf(rowId).values!.valueOrNull!.single;
    expect(value.id, 'sidewinder.V5');
    expect(value.type, const Known(ValueType.cellAgeFromInstallation));
    expect(
      value.unit,
      Known<FormatUnit?>(
        FormatUnit.values.singleWhere((u) => u.wire == line.split(', ')[1]),
      ),
    );
    expect(value.perCell, isTrue);
    // FORMAT.md, "Values": "`filled by the application` ... It is never
    // required."
    expect(value.required, const Known(false));
    expect(value.limits, isEmpty);
    expect(quantityOfValue(ValueType.cellAgeFromInstallation), isNull);
    // The invented galvanic cell 1, on an invented date past the age
    // levels of its type: the age is judged by those levels.
    final c = cells[1]!;
    final runCell = RunCell(
      cellId: 1,
      position: c.position,
      installationDate: c.installed,
      manufacture: c.manufacture,
    );
    final date = d('2024-06-15');
    final alone = judgeCellAge(runCell, c.typeKey, cellTypes, date);
    expect(
      alone.warnings.where((w) => w.cause == WarningCause.cellAge),
      isNotEmpty,
    );
    RunJudgement run(String? stored) => judgeRun(
      RunJudgementInput(
        list: listOf(rowId),
        model: sidewinder,
        cellTypes: cellTypes,
        date: date,
        answers: [
          RunAnswer(answerId: 1, stepKey: rowId, state: AnswerState.passed),
        ],
        values: [
          if (stored != null)
            RunValue(
              valueId: 1,
              answerId: 1,
              stepKey: rowId,
              valueKey: value.id,
              subject: const AboutCell(1),
              number: ExactDecimal.parse(stored),
              cellTypeKey: c.typeKey,
            ),
        ],
        cells: {1: runCell},
      ),
    );
    // Nothing is asked of a value that the application fills.
    expect(summarise(run(null)), isEmpty);
    // Invented numbers stored for the age: none is judged as a number.
    final judged = [
      for (final stored in ['0', '999']) run(stored),
    ];
    expect(judged.first, judged.last);
    final j = judged.first;
    expect(
      [
        ...j.warnings.map((w) => w.limit.key),
        ...j.notJudged.map((e) => e.what ?? ''),
      ].where((k) => k.startsWith('${value.id}#')),
      isEmpty,
    );
    // Once: the warnings of the run are those of the age of the cell.
    expect(
      j.warnings.map((w) => (w.level, w.cause, w.limit.key)),
      alone.warnings.map((w) => (w.level, w.cause, w.limit.key)),
    );
    expect(
      j.notJudged.map((e) => (e.what, e.question, e.reason, e.wouldRaise)),
      alone.notJudged.map((e) => (e.what, e.question, e.reason, e.wouldRaise)),
    );
  });

  test('On the real Sidewinder file (draft sheet, not validated), V15 of R22 '
      'is its sheet line "- Value V15: hours and minutes, none, optional" '
      '(sidewinder.Q19, answered) and V1 of the header R4 its sheet line '
      '"- Value V1: number, m or ft, optional" (sidewinder.Q41, answered on '
      '2026-12-07), a depth that follows the Metric or Imperial setting and '
      'that the file says is not required: neither is a quantity of a cell '
      'or has a '
      'limit, and a number stored for either is judged nothing; R9 has the '
      'sheet line "- Value: none" and shows V1 in its text, with no value of '
      'its own (sidewinder.Q6, answered)', () {
    expectQuoted(depthBySetting);
    // V15.
    expect(
      sheetLine('R22', '- Value V15: '),
      '- Value V15: hours and minutes, none, optional',
    );
    expect(sheetLine('R22', '- Limit V15: '), '- Limit V15: none');
    final v15 = rowOf('sidewinder.R22').values!.valueOrNull!.single;
    expect(v15.id, 'sidewinder.V15');
    expect(v15.type, const Known(ValueType.hoursAndMinutes));
    expect(v15.unit, const Known<FormatUnit?>(null));
    expect(v15.required, const Known(false));
    expect(v15.limits, isEmpty);
    expect(quantityOfValue(ValueType.hoursAndMinutes), isNull);
    // V1.
    final v1Line = sheetLine('R4', '- Value V1: ');
    expect(v1Line, '- Value V1: number, m or ft, optional');
    final v1 = rowOf('sidewinder.R4').values!.valueOrNull!.single;
    expect(v1.id, 'sidewinder.V1');
    expect(v1.type, const Known(ValueType.number));
    expect(v1.unit, const Known<FormatUnit?>(null));
    expect(v1.unitBySetting, UnitBySetting.depth);
    // FORMAT.md, "Values": the last word, `required` or `optional`.
    final v1Word = v1Line.split(', ').last;
    expect(const ['required', 'optional'], contains(v1Word));
    expect(v1.required, Known(v1Word == 'required'));
    expect(v1.limits, isEmpty);
    expect(quantityOfValue(ValueType.number), isNull);
    // An invented number stored for each: nothing.
    for (final (rowId, value) in [
      ('sidewinder.R22', v15),
      ('sidewinder.R4', v1),
    ]) {
      final row = rowOf(rowId);
      final judged = judgeRun(
        RunJudgementInput(
          list: listOf(rowId),
          model: sidewinder,
          cellTypes: cellTypes,
          date: d('2024-06-15'),
          answers: [
            RunAnswer(
              answerId: 1,
              stepKey: rowId,
              state: row.tick == null
                  ? AnswerState.notAnswered
                  : AnswerState.passed,
            ),
          ],
          values: [
            RunValue(
              valueId: 1,
              answerId: 1,
              stepKey: rowId,
              valueKey: value.id,
              subject: const AboutNothing(),
              number: ExactDecimal.parse('1000'),
            ),
          ],
        ),
      );
      expect(summarise(judged), isEmpty, reason: rowId);
    }
    // R9: no value of its own, V1 in its text.
    expect(sheetLine('R9', '- Value: '), '- Value: none');
    expect(sheetLine('R9', '- Text: '), contains('{V1}'));
    final r9 = rowOf('sidewinder.R9');
    expect(r9.values, const Known(<RowValue>[]));
    expect(r9.text.single.valueOrNull!['en'], contains('{${v1.id}}'));
  });

  test('On the real Sidewinder file (draft sheet, not validated), R50 and R51 '
      'are notes, their sheet lines "- Kind: note" under "- Parent: R11" and '
      '"- Parent: R42" (the ranges of the KISS manual, sidewinder.Q31): they '
      'have no tick, no value, no limit, no rule and no duration, and an '
      'answer failed and held short on either is judged nothing', () {
    for (final (code, parent) in [('R50', 'R11'), ('R51', 'R42')]) {
      final kind = sheetLine(code, '- Kind: ');
      expect(kind, '- Kind: note', reason: code);
      expect(sheetLine(code, '- Parent: '), '- Parent: $parent');
      final rowId = 'sidewinder.$code';
      final row = rowOf(rowId);
      expect(
        row.kind,
        Known(
          RowKind.values.singleWhere(
            (k) => k.wire == kind.substring('- Kind: '.length),
          ),
        ),
      );
      expect(row.parent, 'sidewinder.$parent');
      expect(row.tick, isNull, reason: rowId);
      expect(row.values?.valueOrNull ?? const <RowValue>[], isEmpty);
      expect(row.limitsWithoutValue, isEmpty);
      expect(row.rules, isEmpty);
      expect(row.durations, isEmpty);
      // The time held is an invented fixture.
      final judged = judgeRun(
        RunJudgementInput(
          list: listOf(rowId),
          model: sidewinder,
          cellTypes: cellTypes,
          date: d('2024-06-15'),
          answers: [
            RunAnswer(
              answerId: 1,
              stepKey: rowId,
              state: AnswerState.failed,
              held: const Duration(seconds: 1),
            ),
          ],
        ),
      );
      expect(summarise(judged), isEmpty, reason: rowId);
    }
  });

  test('CELL-33 $cell33 With the shipped cell types file, a cell of each type '
      'without installation date gets the info, once, and no level of its age '
      'from installation is judged or left not judged', () {
    expectQuoted(cell33);
    for (final type in [galvanic, solid]) {
      final judged = judgeCellAge(
        RunCell(cellId: 1, position: 1, manufacture: MonthDate(2024, 5, 10)),
        type,
        cellTypes,
        d('2024-06-15'),
      );
      expect(judged.warnings.map(summary), [
        'info/cellInstallationDateMissing/cell-types.GR12 @- c1',
      ], reason: type);
      final fromInstallation = {
        for (final l in cellTypes.levels)
          if (l.quantity == Quantity.ageFromInstallation) l.id,
      };
      expect(fromInstallation, isNotEmpty);
      expect(
        judged.notJudged.where((n) => fromInstallation.contains(n.what)),
        isEmpty,
        reason: type,
      );
    }
  });

  test('CELL-34 $cell34 On the real Sidewinder file, every reading in air of '
      'the solid state sensor typed 0 is one critical warning, about that '
      'cell; a galvanic cell at 0, or any cell at 0.01, gets nothing from it; '
      'its linearity still cannot be computed', () {
    expectQuoted(cell34);
    // What is the reading in air: a value of a row that holds the millivolts
    // in air, or a column of a worksheet whose part holds them.
    final airParts = {
      for (final def in cellTypes.definitions)
        for (final part in def.parts)
          if (part.body.holds?.valueOrNull?.type ==
              const Known(PartType.cellMillivoltsInAir))
            part.id,
    };
    final airKeys = {
      for (final l in sidewinder.lists)
        for (final r in rowsOf(l))
          for (final v in r.values?.valueOrNull ?? const <RowValue>[])
            if (v.type == const Known(ValueType.cellMillivoltsInAir)) v.id,
      for (final w in sidewinder.worksheets)
        for (final c in w.columns)
          if (airParts.contains(c.part?.valueOrNull)) c.id,
    };
    expect(airKeys, isNotEmpty);
    for (final list in sidewinder.lists) {
      for (final (numbers, solidZero) in [
        (const ['0'], true),
        (const ['0.00'], true),
        (const ['0.01'], false),
      ]) {
        final input = wholeRun(
          model: sidewinder,
          list: list,
          cellTypes: cellTypes,
          date: d('2024-06-15'),
          numbers: numbers,
          cells: cells,
          state: AnswerState.passed,
        );
        final judged = judgeRun(input);
        final zero = judged.warnings
            .where((w) => w.cause == WarningCause.solidStateReadsZero)
            .toList();
        final airOfSolid = [
          for (final v in input.values)
            if (v.subject == const AboutCell(2) && airKeys.contains(v.valueKey))
              v.valueId,
        ];
        for (final w in zero) {
          expect(w.place.cellId, 2, reason: '${list.id} $numbers');
          expect(w.level, WarningLevel.critical);
          expect(w.limit.key, 'cell-types.GR13');
        }
        if (!solidZero) expect(zero, isEmpty);
        // Each typed value of the air of the solid state sensor has one.
        if (solidZero) {
          for (final id in airOfSolid) {
            expect(
              zero.where((w) => w.place.valueId == id),
              hasLength(1),
              reason: '${list.id} value $id',
            );
          }
        }
        if (solidZero && list.id == listOf('sidewinder.R35').id) {
          expect(zero, isNotEmpty, reason: list.id);
          // The linearity of that cell cannot be computed: not judged.
          expect(
            judged.notJudged.where(
              (n) =>
                  n.place.cellId == 2 &&
                  n.reason == NotJudgedReason.zeroDivisor,
            ),
            isNotEmpty,
          );
        }
      }
    }
  });

  /// The whole runs of [list] of [model] with [file], on three dates and
  /// two states of the steps, each compared with the oracle [undecidedMet];
  /// [shipped] for the files as generated, which leave an age level of the
  /// solid state type undecided today; [meets] for an invented file whose
  /// open parts every run of [list] meets, on every date; [alsoHolds], what
  /// else each run must give the oracle (that its comparison is not empty).
  void wholeRuns(
    ModelFile model,
    ChecklistList list,
    CellTypesFile file, {
    required bool shipped,
    bool meets = false,
    Map<String, String> fixed = const {},
    void Function(Oracle oracle)? alsoHolds,
  }) {
    for (final date in ['2024-06-15', '2030-01-31', '2000-02-29']) {
      for (final state in [AnswerState.failed, AnswerState.passed]) {
        test('runs on $date with every step ${state.name}, and is not '
            'judged exactly where the answers of what the sheets leave '
            'open differ (decision D37)', () {
          final input = wholeRun(
            model: model,
            list: list,
            cellTypes: file,
            date: d(date),
            numbers: const ['12.3', '4.56', '78.9', '0'],
            fixed: fixed,
            cells: cells,
            state: state,
            held: const Duration(seconds: 1),
          );
          final judged = judgeRun(input);
          expect(judgeRun(input), judged);
          final asked = {...questionsIn(model), ...questionsIn(file)};
          for (final n in judged.notJudged) {
            if (n.question != null) expect(asked, contains(n.question));
          }
          // Each entry not judged with a question, by key and place
          // (decision D54 (b)): `key@v<value id>`, `key@c<cell id>` or
          // `key@r<row id>`.
          final found = <String, Set<String>>{};
          for (final n in judged.notJudged) {
            if (n.question != null && _isLimitKey(n.what, file)) {
              final at = '${n.what}@${_placeOf(n.what!, n.place, file)}';
              (found[at] ??= {}).add(n.question!);
            }
          }
          final oracle = undecidedMet(model, list, file, cells, input);
          final (:expected, :nothing, :raised) = oracle;
          printOnFailure('expected $expected, found $found, raised $raised');
          // A recorded warning is one that every answer gives: none carries
          // the key of a limit, for the same value or cell, under which some
          // answer of its open parts gives nothing (decision D37 (a), (d)).
          for (final w in judged.warnings) {
            if (!_isLimitKey(w.limit.key, file)) continue;
            expect(
              nothing,
              isNot(contains('${w.limit.key}@${_placeOfWarning(w)}')),
              reason: summary(w),
            );
          }
          // A recorded warning of a limit or a level is one that the oracle
          // raises, by key AND place: a limit judged where the files do not
          // put it (for example the limit of the column C1 also applied to
          // the column C3) fails here (the review of the tests of the third
          // round on the Sidewinder answers, "Should be corrected", 1).
          for (final w in judged.warnings) {
            if (!_isLimitKey(w.limit.key, file)) continue;
            expect(
              raised.keys,
              contains('${w.limit.key}@${_placeOfWarning(w)}'),
              reason:
                  'a warning that no limit of the files raises there: '
                  '${summary(w)}',
            );
          }
          // A warning wherever every answer of a limit raises one (decision
          // D37 (b) and (c); D54 (b)): at its place, one warning at its
          // lowest level or higher (one thing judged records the highest
          // level raised, rules.md, R14); if it is the one recorded, at
          // exactly that lowest level.
          for (final MapEntry(key: at, value: level) in raised.entries) {
            final i = at.lastIndexOf('@');
            final key = at.substring(0, i);
            final place = at.substring(i + 1);
            final here = [
              for (final w in judged.warnings)
                if (_isLimitKey(w.limit.key, file) &&
                    _placeOfWarning(w) == place)
                  w,
            ];
            expect(
              here.map((w) => w.level.index),
              contains(greaterThanOrEqualTo(level.index)),
              reason: 'no warning for $at, which every answer raises',
            );
            for (final w in here.where((w) => w.limit.key == key)) {
              expect(w.level, level, reason: at);
            }
          }
          expect(found.keys.toSet(), expected.keys.toSet());
          for (final MapEntry(:key, value: questions) in found.entries) {
            expect(expected[key], containsAll(questions), reason: key);
          }
          alsoHolds?.call(oracle);
          // Not an empty comparison, on an invented file that leaves open
          // what its runs meet: on 2000-02-29, before the dates of the
          // cells, it is the one proof that the comparison is not empty
          // (until 2026-12-06 the shipped Sidewinder file gave it, with the
          // side and the edge of its battery limit open; Arnaud's answer to
          // sidewinder.Q17 decided them).
          if (meets) expect(expected, isNotEmpty);
          if (!shipped) return;
          // Not an empty comparison: after the dates of the cells, the
          // drafts leave an age level of the solid state type undecided.
          if (date != '2000-02-29') {
            expect(expected, isNotEmpty);
            final ageLevels = {
              for (final l in file.levels)
                if (l.quantity == Quantity.ageFromInstallation ||
                    l.quantity == Quantity.ageFromManufacture)
                  l.id,
            };
            expect(
              expected.keys.map((k) => k.substring(0, k.lastIndexOf('@'))),
              contains(isIn(ageLevels)),
            );
          }
        });
      }
    }
  }

  for (final model in models) {
    for (final list in model.lists) {
      group('${list.id} of ${model.model.id}', () {
        wholeRuns(model, list, cellTypes, shipped: true);
      });
    }
  }

  // The whole runs of the real Sidewinder file (draft sheet, not validated)
  // with every reading of a column that carries limits typed exactly on the
  // number of its first limit, then at twice that number (TEST FIXTURES):
  // the limits of the columns C1 and C3, decided since 2026-12-07
  // (sidewinder.Q45 and Q46, decision D57), are met by every run, on every
  // date, for every cell, and compared with the oracle: on the numbers,
  // every answer gives nothing; at twice the numbers, every answer raises,
  // and the warning is asserted (decision D54 (b)).
  final columnNumbers = {
    for (final w in sidewinder.worksheets)
      for (final c in w.columns)
        if (c.limits.firstOrNull case BoundLimit(:final number)
            when number.isKnown)
          c.id: number.valueOrNull!,
  };
  test('the real Sidewinder file has columns with limits, each of them a '
      'bound with its number, above it, and each filled by a row of a '
      'list', () {
    expect(columnNumbers.keys, containsAll(['sidewinder.C1', 'sidewinder.C3']));
    for (final id in columnNumbers.keys) {
      final limit = columnOf(id).limits.first as BoundLimit;
      // The guards of the runs below hold for a limit above its number.
      expect(limit.side, const Known(LimitSide.high), reason: id);
      expect(limit.numberRaises, const Known(false), reason: id);
      expect(
        sidewinder.lists.expand(rowsOf).expand((r) => r.fills),
        contains(predicate<Fill>((f) => f.columns.contains(id))),
        reason: id,
      );
    }
  });
  for (final (name, factor) in [
    ('on the numbers', '1'),
    ('at twice the numbers', '2'),
  ]) {
    for (final list in sidewinder.lists) {
      // Each column with limits that this list fills, with how many readings
      // a whole run types in it: one per cell, at each row that fills it.
      final filledHere = <String, int>{};
      for (final r in rowsOf(list)) {
        for (final f in r.fills) {
          for (final c in f.columns) {
            if (!columnNumbers.containsKey(c)) continue;
            filledHere[c] = (filledHere[c] ?? 0) + cells.length;
          }
        }
      }
      group('${list.id} of sidewinder, the readings of its columns with '
          'limits $name (draft sheet, not validated)', () {
        wholeRuns(
          sidewinder,
          list,
          cellTypes,
          shipped: true,
          fixed: {
            for (final MapEntry(:key, :value) in columnNumbers.entries)
              key: '${value * ExactDecimal.parse(factor)}',
          },
          // Not an empty comparison: each column limit is met for each cell,
          // nothing on its number, raised at twice its number.
          alsoHolds: (oracle) {
            for (final MapEntry(key: id, value: readings)
                in filledHere.entries) {
              final key = '$id#limits[0]';
              bool ofKey(String at) => at.startsWith('$key@');
              final raisedHere = oracle.raised.keys.where(ofKey);
              final nothingHere = oracle.nothing.where(ofKey);
              expect(oracle.expected.keys.where(ofKey), isEmpty, reason: key);
              if (factor == '1') {
                expect(raisedHere, isEmpty, reason: key);
                expect(nothingHere, hasLength(readings), reason: key);
              } else {
                expect(raisedHere, hasLength(readings), reason: key);
                expect(nothingHere, isEmpty, reason: key);
              }
            }
          },
        );
      });
    }
  }

  // The whole runs on a copy of the real Sidewinder file in the shape of
  // its draft before Arnaud's answers of 2026-12-06 (TEST FIXTURE, in
  // memory, never written; the forms are those that the generator wrote
  // from the sheet of commit a339bbb): the printed limits without value of
  // every row open, and the list of values of the two loop checks R35 and
  // R37; the ticks of R15, R16, R17 and R46; the role and the "keep going"
  // of R46; the kind of R47. Each open part waits for an invented question
  // of its own, so that the whole runs also hold which question each entry
  // not judged names.
  final draftQuestions = <String>[];
  final (draftText, _) = _changedRows(
    modelTexts.values.firstWhere(_isSidewinder),
    (row, asked) {
      Map<String, Object?> next() {
        final q = _another(asked, 70 + draftQuestions.length);
        draftQuestions.add(q['undecided']! as String);
        return q;
      }

      final id = row['id'];
      var changed = false;
      if (row['limitsWithoutValue'] case final List<Object?> limits) {
        row['limitsWithoutValue'] = [
          for (final l in limits)
            {...next(), 'printed': (l! as Map<String, Object?>)['printed']},
        ];
        changed = true;
      }
      if (id == 'sidewinder.R35' || id == 'sidewinder.R37') {
        row['values'] = next();
        changed = true;
      }
      if (const [
        'sidewinder.R15',
        'sidewinder.R16',
        'sidewinder.R17',
        'sidewinder.R46',
      ].contains(id)) {
        row['tick'] = next();
        changed = true;
      }
      if (id == 'sidewinder.R46') {
        row['roles'] = [next()];
        final keepGoing = next();
        for (final d in row['durations']! as List<Object?>) {
          (d! as Map<String, Object?>)['keepGoing'] = keepGoing;
        }
        changed = true;
      }
      if (id == 'sidewinder.R47') {
        row['kind'] = next();
        changed = true;
      }
      return changed;
    },
  );
  final draftShape = decodeModel(draftText);
  const draftName =
      'the shape of the Sidewinder draft until 2026-12-06 (on an invented '
      'file: no shipped file leaves this open since 2026-12-06)';
  test('$draftName: every part made open is open, each with its own '
      'question, and the questions are among the invented ones', () {
    expect(draftQuestions, isNotEmpty);
    expect(draftQuestions.toSet(), hasLength(draftQuestions.length));
    expect(questionsIn(draftShape), containsAll(draftQuestions));
    for (final q in draftQuestions) {
      expect(
        _inventedNumbers.map((n) => _inventedQuestion('sidewinder', n)),
        contains(q),
      );
    }
    final rows = {
      for (final l in draftShape.lists)
        for (final r in rowsOf(l)) r.id: r,
    };
    expect(
      rows.values.expand((r) => r.limitsWithoutValue),
      everyElement(isA<UndecidedLimit>()),
    );
    expect(rows.values.expand((r) => r.limitsWithoutValue), isNotEmpty);
    for (final id in ['sidewinder.R35', 'sidewinder.R37']) {
      expect(rows[id]!.values, isA<Undecided<List<RowValue>>>(), reason: id);
    }
    for (final id in ['R15', 'R16', 'R17', 'R46']) {
      expect(rows['sidewinder.$id']!.tick, isA<Undecided<Tick>>(), reason: id);
    }
    final r46 = rows['sidewinder.R46']!;
    expect(r46.roles.single, isA<Undecided<StepRole>>());
    expect(
      (r46.durations.single as TimedDuration).keepGoing,
      isA<Undecided<bool>>(),
    );
    expect(rows['sidewinder.R47']!.kind, isA<Undecided<RowKind>>());
  });
  for (final list in draftShape.lists) {
    group('$draftName: ${list.id}', () {
      wholeRuns(draftShape, list, cellTypes, shipped: false, meets: true);
    });
  }

  // The oracle stays right when a sheet decides in part what it leaves
  // open today: invented variants of the generated files, made in memory
  // (TEST FIXTURES; no file is written). Each limit of a value of a battery
  // is given its side alone, its level or its hardware open, or its side
  // and its edge open in one word; each level of the cell types file its
  // level, its side or its edge open, or its cell type; and each run is
  // made once with the cycled numbers and once with every such value typed
  // exactly on the number of its first limit.
  group('variants decided in part', () {
    const open = {'undecided': _inventedTypesQuestion};
    const oneWord =
        'its side and its edge open in one word, as the Sidewinder draft '
        'wrote V14 until 2026-12-06 (on an invented file: no shipped file '
        'leaves this open since 2026-12-06)';
    final variants = <String, (String, String)>{};
    final cellTypesText = File('$folder/cell-types.json').readAsStringSync();
    void eachBoundOfABattery(
      Object? json,
      void Function(Map<String, Object?> limit) change,
    ) {
      switch (json) {
        case {'battery': final Object _, 'limits': final List<Object?> ls}:
          for (final l in ls) {
            if (l case final Map<String, Object?> m when m['number'] != null) {
              change(m);
            }
          }
        case final Map<String, Object?> m:
          for (final v in m.values) {
            eachBoundOfABattery(v, change);
          }
        case final List<Object?> l:
          for (final v in l) {
            eachBoundOfABattery(v, change);
          }
      }
    }

    for (final MapEntry(key: path, value: text) in modelTexts.entries) {
      for (final (name, change) in [
        (
          'the side alone decided, low, its edge open',
          (Map<String, Object?> l, Object asked) => l
            ..['side'] = 'low'
            ..['numberRaises'] = asked,
        ),
        (
          'its level open, its side low and its edge decided',
          (Map<String, Object?> l, Object asked) => l
            ..['level'] = asked
            ..['side'] = 'low'
            ..['numberRaises'] = false,
        ),
        (
          'its hardware open, its side low and its edge decided',
          (Map<String, Object?> l, Object asked) => l
            ..['hardware'] = asked
            ..['side'] = 'low'
            ..['numberRaises'] = false,
        ),
        (
          oneWord,
          (Map<String, Object?> l, Object asked) => l
            ..['side'] = asked
            ..['numberRaises'] = asked,
        ),
      ]) {
        final json = jsonDecode(text) as Map<String, Object?>;
        final modelId = (json['model']! as Map<String, Object?>)['id']!;
        var changed = 0;
        eachBoundOfABattery(json, (l) {
          // The question of the variant is one that the limit already asks,
          // its open side; or, when the sheet decided the side (every shipped
          // file since 2026-12-06), the invented question of the copies.
          final asked = l['side'] is Map
              ? l['side']!
              : {'undecided': _inventedQuestion('$modelId')};
          change(l, asked);
          changed++;
        });
        if (changed > 0) {
          variants['$path, $name'] = (jsonEncode(json), cellTypesText);
        }
      }
    }
    final ct = jsonDecode(cellTypesText) as Map<String, Object?>;
    for (final level in ct['levels']! as List<Object?>) {
      final id = (level! as Map<String, Object?>)['id'];
      for (final (part, value) in [
        ('level', open),
        ('side', open),
        ('numberRaises', open),
        ('cellType', open),
      ]) {
        final copy = jsonDecode(cellTypesText) as Map<String, Object?>;
        final l = (copy['levels']! as List<Object?>)
            .cast<Map<String, Object?>>()
            .singleWhere((x) => x['id'] == id);
        final limit = l['limit'];
        if (part == 'cellType') {
          l['cellType'] = value;
        } else if (limit is Map<String, Object?> &&
            limit.containsKey(part) &&
            limit[part] is! Map) {
          limit[part] = value;
        } else {
          continue;
        }
        variants['$id, its $part open'] = (
          modelTexts.values.first,
          jsonEncode(copy),
        );
      }
    }
    for (final definition
        in (ct['worksheetDefinitions']! as List<Object?>)
            .cast<Map<String, Object?>>()) {
      for (final part
          in (definition['parts']! as List<Object?>)
              .cast<Map<String, Object?>>()) {
        final limits = part['limits'] as List<Object?>? ?? const [];
        for (final (i, limit) in limits.indexed) {
          if (limit is! Map<String, Object?> || limit['level'] is Map) continue;
          final copy = jsonDecode(cellTypesText) as Map<String, Object?>;
          final copied =
              ((copy['worksheetDefinitions']! as List<Object?>)
                          .cast<Map<String, Object?>>()
                          .singleWhere(
                            (d) => d['id'] == definition['id'],
                          )['parts']!
                      as List<Object?>)
                  .cast<Map<String, Object?>>()
                  .singleWhere((x) => x['id'] == part['id']);
          (copied['limits']! as List<Object?>)[i] = {...limit, 'level': open};
          variants['${part['id']}#limits[$i], its level open'] = (
            modelTexts.values.first,
            jsonEncode(copy),
          );
        }
      }
    }
    // Every variant decodes: a variant is a file that a draft sheet could
    // give.
    test('the variants decode, and there are some of each kind', () {
      expect(variants.keys.where((k) => k.contains('side alone')), isNotEmpty);
      expect(
        variants.keys.where((k) => k.contains('hardware open')),
        isNotEmpty,
      );
      expect(variants.keys.where((k) => k.contains('cellType')), isNotEmpty);
      expect(variants.keys.where((k) => k.endsWith(oneWord)), isNotEmpty);
    });
    for (final MapEntry(key: name, value: (modelText, typesText))
        in variants.entries) {
      final file = decodeCellTypesFileText(typesText).file!;
      final texts = name.startsWith('cell-types.')
          ? modelTexts.values.toList()
          : [modelText];
      for (final text in texts) {
        final model = decodeModelFileText(
          text,
          origin: ChecklistOrigin.shipped,
          cellTypes: file,
          appTexts: appTexts,
        ).file!.file;
        // Every value of a battery on the number of its first limit.
        final onTheNumber = <String, String>{
          for (final l in model.lists)
            for (final r in rowsOf(l))
              for (final v in r.values?.valueOrNull ?? const <RowValue>[])
                if (v.limits.firstOrNull case BoundLimit(:final number)
                    when number.isKnown && v.battery != null)
                  v.id: '${number.valueOrNull}',
        };
        for (final list in model.lists) {
          // A side open with its edge meets every number typed: every run of
          // a list that holds such a limit must expect "not judged".
          final meets =
              name.endsWith(oneWord) &&
              rowsOf(list).any(
                (r) => (r.values?.valueOrNull ?? const <RowValue>[]).any(
                  (v) =>
                      v.battery != null &&
                      v.limits.any(
                        (l) => l is BoundLimit && l.side is Undecided,
                      ),
                ),
              );
          group('$name: ${list.id}', () {
            wholeRuns(model, list, file, shipped: false, meets: meets);
          });
          group('$name: ${list.id}, on the number', () {
            wholeRuns(
              model,
              list,
              file,
              shipped: false,
              meets: meets,
              fixed: onTheNumber,
            );
          });
        }
      }
    }
  });
}

/// TEST FIXTURES: the questions of the copies made in memory of the file of
/// model [modelId], one number of [_inventedNumbers] for each open part that
/// must be told apart (99 by default); no sheet asks them (a test holds that
/// no shipped file names them).
String _inventedQuestion(String modelId, [int n = 99]) => '$modelId.Q$n';
final _inventedNumbers = [for (var n = 70; n < 90; n++) n, 98, 99];

/// Whether [text], a generated model file, is the Sidewinder's.
bool _isSidewinder(String text) =>
    ((jsonDecode(text) as Map<String, Object?>)['model']!
        as Map<String, Object?>)['id'] ==
    'sidewinder';

/// [asked], the marker of the invented question 99 of a model, with the
/// invented question [n] of the same model in its place.
Map<String, Object?> _another(Map<String, Object?> asked, int n) => {
  'undecided': (asked['undecided']! as String).replaceFirst(
    RegExp(r'Q99$'),
    'Q$n',
  ),
};

/// TEST FIXTURE: the question of the copies made in memory of the cell
/// types file; no sheet asks it (the same test holds it).
const _inventedTypesQuestion = 'cell-types.Q99';

/// [text], a generated model file, as JSON, with [change] given every row
/// of its lists (headers and the rows of the sections) and the marker of
/// the invented question; the copy encoded, and how many rows it changed.
(String, int) _changedRows(
  String text,
  bool Function(Map<String, Object?> row, Map<String, Object?> asked) change,
) {
  final json = jsonDecode(text) as Map<String, Object?>;
  final modelId = (json['model']! as Map<String, Object?>)['id']! as String;
  var changed = 0;
  for (final list in json['lists']! as List<Object?>) {
    final l = list! as Map<String, Object?>;
    final rows = [
      ...(l['headers'] as List<Object?>? ?? const []),
      for (final s in l['sections'] as List<Object?>? ?? const [])
        ...((s! as Map<String, Object?>)['rows'] as List<Object?>? ?? const []),
    ];
    for (final row in rows) {
      if (change(row! as Map<String, Object?>, {
        'undecided': _inventedQuestion(modelId),
      })) {
        changed++;
      }
    }
  }
  return (jsonEncode(json), changed);
}

/// The Sidewinder content sheet: a DRAFT, not validated by Arnaud.
const _sheetPath = 'docs/content/sidewinder.md';
final List<String> _sheet = File(_sheetPath).readAsLinesSync();

/// The one line of the block of row [code] (for example R46) of the
/// Sidewinder sheet that starts with [start]: the block runs from its title
/// "#### [code]" to the next title. Fails unless there is exactly one.
String sheetLine(String code, String start) =>
    sheetBlockLine('#### $code', start);

/// The one line that starts with [start] of the block of the Sidewinder
/// sheet whose title line is [title] (for example "### Column C1"): the
/// block runs from its title to the next title. Fails unless there is
/// exactly one.
String sheetBlockLine(String title, String start) {
  final at = _sheet.indexOf(title);
  expect(at, isNonNegative, reason: '$_sheetPath has no block "$title"');
  final block = _sheet
      .skip(at + 1)
      .takeWhile((l) => !l.startsWith('#'))
      .where((l) => l.startsWith(start))
      .toList();
  expect(block, hasLength(1), reason: '$_sheetPath, "$title": "$start"');
  return block.single;
}

/// What the oracle [undecidedMet] finds for one run, each entry keyed
/// `key@place`, the place being `v<value id>` for a number typed, `c<cell
/// id>` for what is judged once per cell (a computed part, an age) and
/// `r<row id>` for a row: [expected], the entries not judged with the
/// questions they may name; [nothing], the limits for which some answer of
/// their open parts gives nothing; [raised], the limits that every answer
/// raises, with the lowest level they raise.
typedef Oracle = ({
  Map<String, Set<String>> expected,
  Set<String> nothing,
  Map<String, WarningLevel> raised,
});

/// The place of the oracle of an entry not judged whose key is [key], at
/// [place]: a printed limit without value is about its row; an age level, a
/// linearity level and a limit of a part that the diver does not fill are
/// judged once per cell; the rest, once per number typed.
String _placeOf(String key, RunPlace place, CellTypesFile cellTypes) {
  if (key.contains('#limitsWithoutValue[')) return 'r${place.stepKey}';
  final level = cellTypes.levels.where((l) => l.id == key).firstOrNull;
  final owner = key.split('#').first;
  final part = cellTypes.definitions
      .expand((d) => d.parts)
      .where((p) => p.id == owner)
      .firstOrNull;
  final byCell = level != null
      ? !{
          Quantity.millivoltsInAir,
          Quantity.millivoltsInOxygen,
        }.contains(level.quantity)
      : part != null && part.body.filled.valueOrNull != FilledBy.diver;
  return byCell ? 'c${place.cellId}' : 'v${place.valueId}';
}

/// The place of the oracle of the warning [w]: by cell for a computed part
/// and an age, by number typed otherwise.
String _placeOfWarning(JudgedWarning w) =>
    {
      WarningCause.computedLimit,
      WarningCause.cellAge,
      WarningCause.cellAgeNearing,
    }.contains(w.cause)
    ? 'c${w.place.cellId}'
    : 'v${w.place.valueId}';

bool _isLimitKey(String? key, CellTypesFile cellTypes) =>
    key != null &&
    (key.contains('#limits[') ||
        key.contains('#limitsWithoutValue[') ||
        cellTypes.levels.any((l) => l.id == key));

/// Whether [hardware] applies to a unit without options.
bool? _applies(Decided<Hardware>? hardware) => switch (hardware) {
  null => true,
  Known(value: AlwaysHardware()) => true,
  Known(value: OptionHardware(:final present)) => !present,
  _ => null,
};

/// The answers of a part: its own when decided, [all] when open.
List<T> _answers<T>(Decided<T> part, List<T> all) =>
    part is Known<T> ? [part.value] : all;

/// The answers of whether a level of cell type [type] applies to a cell of
/// type [typeKey], as decision D37 lists them: decided, its one answer;
/// open, the cell types of [file] and all.
List<bool> _typeAnswers(
  Decided<String?> type,
  String typeKey,
  CellTypesFile file,
) {
  if (type is Undecided<String?>) {
    return [true, if (file.cellTypes.any((t) => t.id != typeKey)) false];
  }
  final named = type.valueOrNull;
  return [named == null || named == typeKey];
}

/// What the answers of the open parts of [limit] give to [value] (D37):
/// null when a part with no list of answers is open (a number, a unit, a
/// centre, a distance, the whole limit, or the unit of the value), so that
/// the limit is not judged whatever the value; otherwise the set of what
/// each answer gives ('-' for nothing, the level otherwise). Written here,
/// apart from lib/rules: only the comparisons of numbers are shared.
Set<String>? _outcomes(
  Limit limit,
  ExactDecimal value,
  Decided<FormatUnit?> valueUnit,
  List<bool> typeAnswers,
) {
  final hardware = _applies(limit.hardware);
  if (hardware == false) return {'-'};
  final gates = [
    for (final h in hardware == null ? [true, false] : [true])
      for (final t in typeAnswers) h && t,
  ];
  switch (limit) {
    case NoLimit() || PartLimit():
      return {'-'};
    case UndecidedLimit():
      return null;
    case BoundLimit():
      if (!limit.number.isKnown || !limit.unit.isKnown) return null;
      if (!valueUnit.isKnown) return null;
      if (valueUnit.valueOrNull != limit.unit.valueOrNull) return {'-'};
      final number = limit.number.valueOrNull!;
      return {
        for (final level in _answers(limit.level, WarningLevel.values))
          for (final side in _answers(limit.side, LimitSide.values))
            for (final edge in _answers(limit.numberRaises, [false, true]))
              for (final gate in gates)
                gate &&
                        (side == LimitSide.low
                            ? value < number || (edge && value == number)
                            : value > number || (edge && value == number))
                    ? level.wire
                    : '-',
      };
    case ToleranceLimit():
      if (!limit.centre.isKnown ||
          !limit.distance.isKnown ||
          !limit.unit.isKnown) {
        return null;
      }
      if (!valueUnit.isKnown) return null;
      if (valueUnit.valueOrNull != limit.unit.valueOrNull) return {'-'};
      final away = (value - limit.centre.valueOrNull!).abs();
      final distance = limit.distance.valueOrNull!;
      return {
        for (final level in _answers(limit.level, WarningLevel.values))
          for (final edge in _answers(limit.distanceRaises, [false, true]))
            for (final gate in gates)
              gate && (away > distance || (edge && away == distance))
                  ? level.wire
                  : '-',
      };
  }
}

/// [date] plus [count] months (or years), on the calendar, the last day of
/// the month when the day does not exist (decision E), written here.
CalendarDate _addMonths(CalendarDate date, int months) {
  final total = date.year * 12 + date.month - 1 + months;
  final year = total ~/ 12;
  final month = total % 12 + 1;
  final last = CalendarDate.daysInMonth(year, month);
  return CalendarDate(year, month, date.day < last ? date.day : last);
}

/// The general rule [id] of [file], or null.
Object? _rule(CellTypesFile file, String id) =>
    file.generalRules.where((g) => g.id == id).firstOrNull?.value.valueOrNull;

/// The keys of the limits and levels that the run [input] of [list] does
/// not judge with a question of the sheets, each with the questions that
/// may be named, found by walking the decoded files apart from lib/rules,
/// under decision D37: a limit is expected when a part with no list of
/// answers is open, or when, for one number it judges, the answers of its
/// open parts do not all give the same (cases (c) and (d)). The limits of
/// every value typed, the levels of the cell quantities of its cells, the
/// limits and levels of the worksheets, the age levels of the cells, the
/// printed limits of the rows. The value of a computed part is the one of
/// computePart and shownForLimits (their arithmetic has its own test, R8);
/// the judgement of what is open is written here.
Oracle undecidedMet(
  ModelFile model,
  ChecklistList list,
  CellTypesFile cellTypes,
  Map<int, CellSpec> cells,
  RunJudgementInput input,
) {
  final out = <String, Set<String>>{};
  // `key@v<value id>` or `key@c<cell id>`: some answer of the open parts of
  // the limit or level gives nothing for that value or that cell.
  final nothing = <String>{};
  // `key@v<value id>` or `key@c<cell id>`: every answer raises, at least
  // the level given.
  final raised = <String, WarningLevel>{};
  void met(String key, String place, Iterable<Object?> sources) =>
      (out['$key@$place'] ??= {}).addAll(questionsIn(sources));
  final rows = {for (final r in rowsOf(list)) r.id: r};
  bool rowApplies(ChecklistRow row) {
    final own = row.hardware;
    if (own != null) return _applies(own) != false;
    final parent = rows[row.parent];
    return parent == null || rowApplies(parent);
  }

  List<RunValue> valuesAt(String step, String key) => [
    for (final v in input.values)
      if (v.stepKey == step && v.valueKey == key && v.number != null) v,
  ];

  /// [limit] named [key] against the numbers [judged], each with the
  /// answers of the cell type of its level and where it is (`v<value id>`
  /// or `c<cell id>`).
  void judge(
    String key,
    Limit limit,
    Iterable<(ExactDecimal, List<bool>, String)> judged,
    Decided<FormatUnit?> unit, [
    Decided<String?>? type,
  ]) {
    for (final (value, types, place) in judged) {
      final outcomes = _outcomes(limit, value, unit, types);
      if (outcomes == null || outcomes.length > 1) {
        met(key, place, [limit, unit, type]);
      }
      if (outcomes != null && outcomes.contains('-')) {
        nothing.add('$key@$place');
      }
      if (outcomes != null && outcomes.isNotEmpty && !outcomes.contains('-')) {
        final lowest = WarningLevel.values.firstWhere(
          (l) => outcomes.contains(l.wire),
        );
        final at = '$key@$place';
        final before = raised[at];
        if (before == null || lowest.index < before.index) raised[at] = lowest;
      }
    }
  }

  /// The numbers of [values] about cells, with the answers of [type] for
  /// the type of each cell; a value of a type the file does not have is
  /// not judged by a level (cellTypeUnknown).
  Iterable<(ExactDecimal, List<bool>, String)> byCell(
    Iterable<RunValue> values,
    Decided<String?> type,
  ) sync* {
    for (final v in values) {
      final typeKey = v.cellTypeKey;
      if (v.subject is! AboutCell ||
          typeKey == null ||
          !cellTypes.cellTypes.any((t) => t.id == typeKey)) {
        continue;
      }
      final answers = _typeAnswers(type, typeKey, cellTypes);
      if (answers.contains(true)) yield (v.number!, answers, 'v${v.valueId}');
    }
  }

  Iterable<CellLevel> levelsOf(Quantity q) =>
      cellTypes.levels.where((l) => l.quantity == q);
  void levels(
    Quantity? quantity,
    List<RunValue> values,
    Decided<FormatUnit?> unit,
  ) {
    if (quantity == null) return;
    for (final l in levelsOf(quantity)) {
      judge(l.id, l.limit, byCell(values, l.cellType), unit, l.cellType);
    }
  }

  for (final row in rowsOf(list)) {
    if (!rowApplies(row)) continue;
    for (final (i, limit) in row.limitsWithoutValue.indexed) {
      if (_applies(limit.hardware) == false) continue;
      if (questionsIn(limit).isNotEmpty) {
        met('${row.id}#limitsWithoutValue[$i]', 'r${row.id}', [limit]);
      }
    }
    for (final value in row.values?.valueOrNull ?? const <RowValue>[]) {
      if (_applies(value.hardware) == false) continue;
      final type = value.type.valueOrNull;
      if (type != null && !type.isNumeric) continue;
      final values = valuesAt(row.id, value.id);
      for (final (i, limit) in value.limits.indexed) {
        judge('${value.id}#limits[$i]', limit, [
          for (final v in values) (v.number!, const [true], 'v${v.valueId}'),
        ], value.unit);
      }
      levels(
        switch (type) {
          ValueType.cellMillivoltsInAir => Quantity.millivoltsInAir,
          ValueType.cellMillivoltsInOxygen => Quantity.millivoltsInOxygen,
          _ => null,
        },
        values,
        value.unit,
      );
    }
  }

  // The worksheets: the limits of the parts that the diver fills and the
  // levels of their quantity, the limits of the computed parts and the
  // linearity levels, for each cell with readings.
  final filled = {
    for (final r in rowsOf(list))
      if (rowApplies(r))
        for (final f in r.fills) ...{for (final c in f.columns) c: r.id},
  };
  for (final w in model.worksheets) {
    final def = cellTypes.definitions
        .where((x) => x.id == w.definition.valueOrNull)
        .firstOrNull;
    if (def == null) continue;
    final bodies = {for (final p in def.parts) p.id: p.body};
    final typed = <int, Map<String, RunValue>>{};
    for (final c in w.columns) {
      final part = c.part?.valueOrNull;
      final step = filled[c.id];
      if (part == null || step == null || !bodies.containsKey(part)) continue;
      for (final v in valuesAt(step, c.id)) {
        if (v.subject case AboutCell(:final cellId)) {
          (typed[cellId] ??= {})[part] = v;
        }
      }
    }
    // The limits of a column that shows a part that the diver fills
    // (decision D47; rules.md, R14): they judge each reading typed in that
    // column, in the unit of the part, as the limits of a value do.
    for (final c in w.columns) {
      final part = c.part?.valueOrNull;
      final step = filled[c.id];
      final body = part == null ? null : bodies[part];
      if (c.limits.isEmpty || step == null || body == null) continue;
      if (body.filled.valueOrNull != FilledBy.diver) continue;
      final unit = body.holds?.valueOrNull?.unit ?? const Known(null);
      final values = [
        for (final v in valuesAt(step, c.id))
          if (v.subject is AboutCell) v,
      ];
      for (final (i, limit) in c.limits.indexed) {
        judge('${c.id}#limits[$i]', limit, [
          for (final v in values) (v.number!, const [true], 'v${v.valueId}'),
        ], unit);
      }
    }
    if (typed.isEmpty) continue;
    for (final p in def.parts) {
      final body = p.body;
      final unit = body.holds?.valueOrNull?.unit ?? const Known(null);
      if (body.filled.valueOrNull == FilledBy.diver) {
        final values = [
          for (final t in typed.values)
            if (t[p.id] != null) t[p.id]!,
        ];
        for (final (i, limit) in body.limits.indexed) {
          judge('${p.id}#limits[$i]', limit, [
            for (final v in values) (v.number!, const [true], 'v${v.valueId}'),
          ], unit);
        }
        levels(
          switch (body.holds?.valueOrNull?.type.valueOrNull) {
            PartType.cellMillivoltsInAir => Quantity.millivoltsInAir,
            PartType.cellMillivoltsInOxygen => Quantity.millivoltsInOxygen,
            _ => null,
          },
          values,
          unit,
        );
        continue;
      }
      // A computed part: its value as shown, for each cell, with the type
      // of the cell; a value that cannot be shown for a question of the
      // sheet leaves every limit of the part waiting for that question.
      final linearity = holdsLinearity(body);
      final partLevels = [
        if (linearity)
          for (final l in levelsOf(Quantity.linearity))
            if (l.limit is! PartLimit) l,
      ];
      final shown = <(ExactDecimal, String?, int)>[];
      for (final MapEntry(key: cellId, value: t) in typed.entries) {
        final computation = computePart(p.id, bodies, t);
        if (computation is! Computed) continue;
        final s = shownForLimits(computation, body);
        if (s is ShownNumber) {
          shown.add((s.value, t.values.first.cellTypeKey, cellId));
        } else if (s is ComputationNotDone && s.why.question != null) {
          for (final (i, limit) in body.limits.indexed) {
            met('${p.id}#limits[$i]', 'c$cellId', [limit, body]);
          }
          for (final l in partLevels) {
            met(l.id, 'c$cellId', [l.limit, l.cellType, body]);
          }
        }
      }
      for (final (i, limit) in body.limits.indexed) {
        judge('${p.id}#limits[$i]', limit, [
          for (final (value, _, cellId) in shown)
            (value, const [true], 'c$cellId'),
        ], unit);
      }
      for (final l in partLevels) {
        judge(
          l.id,
          l.limit,
          [
            for (final (value, typeKey, cellId) in shown)
              if (typeKey != null &&
                  cellTypes.cellTypes.any((t) => t.id == typeKey))
                if (_typeAnswers(l.cellType, typeKey, cellTypes)
                    case final answers when answers.contains(true))
                  (value, answers, 'c$cellId'),
          ],
          unit,
          l.cellType,
        );
      }
    }
  }

  // The ages: every age level of the type of a cell of the run, from the
  // start of the cell, judged on the date of the run under every answer.
  final date = input.date;
  final nearing = _rule(cellTypes, 'cell-types.GR4');
  // The levels of the time before: one, or the three when the sheet left
  // GR5 open (decision D39 (6)); none when it cannot be read.
  final gr5 = cellTypes.generalRules
      .where((g) => g.id == 'cell-types.GR5')
      .firstOrNull;
  final nearingLevels = switch (gr5?.value) {
    Undecided() => WarningLevel.values,
    Known(value: LevelRuleValue(:final level)) => [level],
    _ => const <WarningLevel>[],
  };
  final day = _rule(cellTypes, 'cell-types.GR6');
  final ageRules = [
    for (final g in cellTypes.generalRules)
      if (['cell-types.GR4', 'cell-types.GR5', 'cell-types.GR6'].contains(g.id))
        g,
  ];
  for (final q in [Quantity.ageFromInstallation, Quantity.ageFromManufacture]) {
    for (final l in levelsOf(q)) {
      for (final MapEntry(key: cellId, value: c) in cells.entries) {
        final types = _typeAnswers(l.cellType, c.typeKey, cellTypes);
        if (!types.contains(true)) continue;
        void expectAge() =>
            met(l.id, 'c$cellId', [l.limit, l.cellType, ...ageRules]);
        final CalendarDate start;
        if (q == Quantity.ageFromInstallation) {
          // No installation date: the info of GR12, and no level of this
          // age has anything to judge (decision D39 (4)).
          if (c.installed == null) continue;
          start = c.installed!;
        } else {
          final m = c.manufacture;
          if (m == null) continue;
          final first = CalendarDate(m.year, m.month, 1);
          if (date.isBefore(first)) continue;
          if (m.day != null) {
            start = CalendarDate(m.year, m.month, m.day!);
          } else if (day is NumberRuleValue && day.unit == null) {
            final last = CalendarDate.daysInMonth(m.year, m.month);
            final wanted = day.number.unscaled.toInt();
            start = CalendarDate(
              m.year,
              m.month,
              wanted < last ? wanted : last,
            );
          } else {
            expectAge();
            continue;
          }
        }
        if (date.isBefore(start)) continue;
        final limit = l.limit;
        if (_applies(limit.hardware) == false) continue;
        if (limit is UndecidedLimit) {
          expectAge();
          continue;
        }
        if (limit is! BoundLimit) continue;
        if (!limit.number.isKnown || !limit.unit.isKnown) {
          expectAge();
          continue;
        }
        final count = limit.number.valueOrNull!.unscaled.toInt();
        final months = limit.unit.valueOrNull == FormatUnit.years
            ? count * 12
            : count;
        final limitDate = _addMonths(start, months);
        final outcomes = <String>{};
        for (final level in _answers(limit.level, WarningLevel.values)) {
          for (final side in _answers(limit.side, LimitSide.values)) {
            for (final edge in _answers(limit.numberRaises, [false, true])) {
              for (final h
                  in _applies(limit.hardware) == null
                      ? [true, false]
                      : [true]) {
                for (final t in types) {
                  if (!h || !t) {
                    outcomes.add('-');
                    continue;
                  }
                  final reached = side == LimitSide.high
                      ? date.isAfter(limitDate) || (edge && date == limitDate)
                      : date.isBefore(limitDate) || (edge && date == limitDate);
                  if (reached) {
                    outcomes.add('age ${level.wire}');
                  } else if (side == LimitSide.low) {
                    outcomes.add('-');
                  } else if (nearing is! NumberRuleValue) {
                    outcomes.add('cannot tell');
                  } else {
                    final ahead =
                        nearing.number.unscaled.toInt() *
                        (nearing.unit == FormatUnit.years ? 12 : 1);
                    if (date.isBefore(_addMonths(limitDate, -ahead))) {
                      outcomes.add('-');
                    } else if (nearingLevels.isEmpty) {
                      outcomes.add('cannot tell');
                    } else {
                      outcomes.addAll([
                        for (final n in nearingLevels) 'near ${n.wire}',
                      ]);
                    }
                  }
                }
              }
            }
          }
        }
        if (outcomes.length > 1 || outcomes.contains('cannot tell')) {
          expectAge();
        }
        if (outcomes.contains('-')) nothing.add('${l.id}@c$cellId');
        // Every answer raises the age or its time before: at least the
        // lowest level they give.
        if (outcomes.isNotEmpty &&
            !outcomes.contains('-') &&
            !outcomes.contains('cannot tell')) {
          final given = {for (final o in outcomes) o.split(' ').last};
          final lowest = WarningLevel.values.firstWhere(
            (w) => given.contains(w.wire),
          );
          final at = '${l.id}@c$cellId';
          final before = raised[at];
          if (before == null || lowest.index < before.index) {
            raised[at] = lowest;
          }
        }
      }
    }
  }
  return (expected: out, nothing: nothing, raised: raised);
}
