// judgeRun on the REAL generated files of assets/checklists/, decoded as
// shipped. This test asserts no real value: only that the function runs on
// them, never throws, and returns "not judged" for exactly the limits and
// levels that the draft sheets leave undecided (decision C of milestone
// M3). The numbers typed and the dates are invented fixtures.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/rules/durations.dart';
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

void main() {
  final cellTypes = decodeCellTypesFileText(
    File('$folder/cell-types.json').readAsStringSync(),
  ).file!;
  final appTexts = decodeAppTextsFileText(
    File('$folder/app-texts.json').readAsStringSync(),
  ).file!;
  final models = [
    for (final f in Directory(folder).listSync().whereType<File>())
      if (f.path.endsWith('.json') &&
          !f.path.endsWith('/cell-types.json') &&
          !f.path.endsWith('/app-texts.json'))
        decodeModelFileText(
          f.readAsStringSync(),
          origin: ChecklistOrigin.shipped,
          cellTypes: cellTypes,
          appTexts: appTexts,
        ).file!.file,
  ];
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

  test('FIELD-35 $field35 On the shipped files, a failed step whose tick '
      'the sheet has not decided records the lower of the two levels, and '
      'what is left waits for the question of the tick (decision D36 (1))', () {
    expectQuoted(field35);
    final optional = readLevelRule(cellTypes, failedOptionalLevelRule);
    final mandatory = readLevelRule(cellTypes, failedMandatoryLevelRule);
    final levels = [
      (optional as RuleUsable<WarningLevel>).value,
      (mandatory as RuleUsable<WarningLevel>).value,
    ]..sort((a, b) => a.index.compareTo(b.index));
    var met = 0;
    for (final model in models) {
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
    // Not an empty loop: the drafts leave ticks undecided today.
    expect(met, isPositive);
  });

  test('FIELD-39 $field39 On the shipped files, a printed limit whose side '
      'the sheet has not decided stays not judged, also far below and far '
      'above its number: the answers differ (decision D36 (1))', () {
    expectQuoted(field39);
    var met = 0;
    for (final model in models) {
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

  test('On the shipped files, a duration whose only open part is "keep '
      'going" is the number, the unit and the kind of the file, with "keep '
      'going" not decided, whatever role is asked while the role of its row '
      'is open; and a check asked for a role that its row does not have has '
      'no duration (rules.md, R11)', () {
    var open = 0;
    var other = 0;
    for (final model in models) {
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
    // Not empty loops: the drafts have such rows today.
    expect(open, isPositive);
    expect(other, isPositive);
  });

  for (final model in models) {
    for (final list in model.lists) {
      group('${list.id} of ${model.model.id}', () {
        for (final date in ['2024-06-15', '2030-01-31', '2000-02-29']) {
          for (final state in [AnswerState.failed, AnswerState.passed]) {
            test('runs on $date with every step ${state.name}, and is not '
                'judged exactly where the sheets are undecided', () {
              final input = wholeRun(
                model: model,
                list: list,
                cellTypes: cellTypes,
                date: d(date),
                numbers: const ['12.3', '4.56', '78.9', '0'],
                cells: cells,
                state: state,
                held: const Duration(seconds: 1),
              );
              final judged = judgeRun(input);
              expect(judgeRun(input), judged);
              final asked = {...questionsIn(model), ...questionsIn(cellTypes)};
              for (final n in judged.notJudged) {
                if (n.question != null) expect(asked, contains(n.question));
              }
              final found = {
                for (final n in judged.notJudged)
                  if (n.question != null && _isLimitKey(n.what, cellTypes))
                    (n.what!, n.question!),
              };
              final expected = undecidedMet(
                model,
                list,
                cellTypes,
                cells,
                date,
              );
              printOnFailure('$expected');
              expect(found, expected);
              // Not an empty comparison: the drafts leave limits undecided,
              // and after the dates of the cells, an age level of the solid
              // state type.
              expect(expected, isNotEmpty);
              if (date != '2000-02-29') {
                final ageLevels = {
                  for (final l in cellTypes.levels)
                    if (l.quantity == Quantity.ageFromInstallation ||
                        l.quantity == Quantity.ageFromManufacture)
                      l.id,
                };
                expect(
                  expected.where((e) => ageLevels.contains(e.$1)),
                  isNotEmpty,
                );
              }
            });
          }
        }
      });
    }
  }
}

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

/// The limits and levels with an undecided part that the run of [list]
/// meets, each with its question, found by walking the decoded files: the
/// limits of every value typed, the levels of the cell quantities of the
/// cells of the run, and the printed limits of the rows. A limit that is
/// decided but judges a value whose unit is undecided waits for the
/// question of that unit.
Set<(String, String)> undecidedMet(
  ModelFile model,
  ChecklistList list,
  CellTypesFile cellTypes,
  Map<int, CellSpec> cells,
  String date,
) {
  final out = <(String, String)>{};
  final types = {for (final c in cells.values) c.typeKey};
  final rows = {for (final r in rowsOf(list)) r.id: r};
  bool rowApplies(ChecklistRow row) {
    final own = row.hardware;
    if (own != null) return _applies(own) != false;
    final parent = rows[row.parent];
    return parent == null || rowApplies(parent);
  }

  Iterable<CellLevel> levelsOf(Quantity q) =>
      cellTypes.levels.where((l) => l.quantity == q);
  void level(CellLevel l, String? unitQuestion) {
    final type = l.cellType;
    final applies =
        type is Undecided ||
        types.contains(type.valueOrNull) ||
        type.valueOrNull == null;
    if (!applies) return;
    final q = firstQuestionIn(type) ?? firstQuestionIn(l.limit);
    if (q != null) {
      out.add((l.id, q));
    } else if (unitQuestion != null && l.limit is! NoLimit) {
      out.add((l.id, unitQuestion));
    }
  }

  void limits(String owner, List<Limit> list, String? unitQuestion) {
    for (final (i, limit) in list.indexed) {
      if (_applies(limit.hardware) == false || limit is NoLimit) continue;
      final q = firstQuestionIn(limit) ?? unitQuestion;
      if (q != null) out.add(('$owner#limits[$i]', q));
    }
  }

  for (final row in rowsOf(list)) {
    if (!rowApplies(row)) continue;
    for (final (i, limit) in row.limitsWithoutValue.indexed) {
      if (_applies(limit.hardware) == false) continue;
      final q = firstQuestionIn(limit);
      if (q != null) out.add(('${row.id}#limitsWithoutValue[$i]', q));
    }
    for (final value in row.values?.valueOrNull ?? const <RowValue>[]) {
      if (_applies(value.hardware) == false) continue;
      final type = value.type.valueOrNull;
      if (type != null && !type.isNumeric) continue;
      final unitQuestion = firstQuestionIn(value.unit);
      limits(value.id, value.limits, unitQuestion);
      final quantity = switch (type) {
        ValueType.cellMillivoltsInAir => Quantity.millivoltsInAir,
        ValueType.cellMillivoltsInOxygen => Quantity.millivoltsInOxygen,
        _ => null,
      };
      if (quantity != null) {
        for (final l in levelsOf(quantity)) {
          level(l, unitQuestion);
        }
      }
    }
  }
  // The ages: every age level that names a type of the run, once the run is
  // after the start of the cell, for the cells that have the date.
  for (final q in [Quantity.ageFromInstallation, Quantity.ageFromManufacture]) {
    for (final l in levelsOf(q)) {
      final question = firstQuestionIn(l.limit) ?? firstQuestionIn(l.cellType);
      if (question == null) continue;
      for (final c in cells.values) {
        final named = l.cellType.valueOrNull;
        if (l.cellType.isKnown && named != null && named != c.typeKey) continue;
        final m = c.manufacture;
        final started = q == Quantity.ageFromInstallation
            ? c.installed != null && !d(date).isBefore(c.installed!)
            : m != null &&
                  d(
                    date,
                  ).isAfter(d('${m.year}-${'${m.month}'.padLeft(2, '0')}-01'));
        if (started) out.add((l.id, question));
      }
    }
  }
  // The worksheet parts and the linearity levels, when the run fills a
  // worksheet: their undecided limits.
  final filled = {
    for (final r in rowsOf(list))
      for (final f in r.fills) f.worksheet,
  };
  for (final w in model.worksheets) {
    if (!filled.contains(w.id)) continue;
    final def = cellTypes.definitions
        .where((x) => x.id == w.definition.valueOrNull)
        .firstOrNull;
    for (final p in def?.parts ?? const <WorksheetPart>[]) {
      limits(p.id, p.limits, null);
    }
    for (final l in levelsOf(Quantity.linearity)) {
      if (l.limit is! PartLimit) level(l, null);
    }
  }
  return out;
}

extension on WorksheetPart {
  List<Limit> get limits => body.limits;
}
