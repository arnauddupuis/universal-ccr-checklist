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

// Gate 2 of the plan, second mechanical check: "a test that changes one
// value in a data file and expects the warning to move with it"
// (docs/step-7/rules.md, section 6).
//
// The generated cell types file of assets/checklists/ is decoded as
// shipped. For EACH of its levels, each general rule, each limit of a part
// and each number of a formula, one number (or level, or kind) is changed
// in a copy in memory, by a fixed step, in both directions; the judgement of
// values placed just on each side of the old and of the new number must
// move with it. Each level and each limit of a part is also changed into
// every other level, into the other side, and into the other answer of
// whether its number itself raises it: the warning must take the level, the
// side and the edge of the copy, and a value exactly on the number must
// follow the edge. Each probe first asserts the judgement with the file as
// shipped, so that a code that ignores the file fails, and a rule that kept
// the old number somewhere fails after the change. A level, a rule or a
// part limit for which no probe exists fails here: a new kind of value in
// the file needs its probe.
//
// No shipped number is written in this file: each is read from the file.
// The readings, the dates and the steps are INVENTED TEST FIXTURES.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/computed.dart';
import 'package:universal_ccr_checklist/rules/durations.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/shipped.dart';
import 'support/trial.dart';

/// The general rules that no function of lib/rules reads, each with the
/// milestone that does.
const _readByNoRule = <String, String>{};

/// One unit of the last decimal place of [n]: the fixed step of a change.
ExactDecimal _step(ExactDecimal n) =>
    ExactDecimal.fromBigInt(BigInt.one, n.scale);

/// A tenth of [_step]: a value placed "just" on one side of a number.
ExactDecimal _eps(ExactDecimal n) =>
    ExactDecimal.fromBigInt(BigInt.one, n.scale + 1);

/// Whether a value [v], never equal to [n], is beyond a bound on [side].
bool _beyond(ExactDecimal v, LimitSide side, ExactDecimal n) =>
    side == LimitSide.low ? v < n : v > n;

/// [file] with [levels], [definitions] or [rules] in place of its own.
CellTypesFile _copy(
  CellTypesFile file, {
  List<CellLevel>? levels,
  List<WorksheetDefinition>? definitions,
  List<GeneralRule>? rules,
}) => CellTypesFile(
  defaultLanguage: file.defaultLanguage,
  sheet: file.sheet,
  version: file.version,
  cellTypes: file.cellTypes,
  levels: levels ?? file.levels,
  definitions: definitions ?? file.definitions,
  generalRules: rules ?? file.generalRules,
);

/// [b] with the parts given in place of its own.
BoundLimit _with(
  BoundLimit b, {
  ExactDecimal? number,
  WarningLevel? level,
  LimitSide? side,
  bool? numberRaises,
}) => BoundLimit(
  level: level == null ? b.level : Known(level),
  side: side == null ? b.side : Known(side),
  numberRaises: numberRaises == null ? b.numberRaises : Known(numberRaises),
  number: number == null ? b.number : Known(number),
  unit: b.unit,
  printed: b.printed,
  hardware: b.hardware,
  sources: b.sources,
);

/// Every change of [b] that a probe makes in the copy: its number one step
/// up and one step down, its level into every other level, its side into
/// the other one, and whether its number itself raises it into the other
/// answer. The first is [b] as shipped.
List<BoundLimit> _changes(BoundLimit b) {
  final n = b.number.valueOrNull!;
  final level = b.level.valueOrNull!;
  final side = b.side.valueOrNull!;
  return [
    b,
    _with(b, number: n + _step(n)),
    _with(b, number: n - _step(n)),
    for (final other in WarningLevel.values)
      if (other != level) _with(b, level: other),
    _with(b, side: side == LimitSide.low ? LimitSide.high : LimitSide.low),
    _with(b, numberRaises: !b.numberRaises.valueOrNull!),
  ];
}

/// Whether [v] raises [b], as the probe reads the bound: below its number
/// (low) or above it (high), or equal to it when its number raises it.
bool _raises(ExactDecimal v, BoundLimit b) {
  final n = b.number.valueOrNull!;
  final equal = v == n && b.numberRaises.valueOrNull!;
  return b.side.valueOrNull! == LimitSide.low ? v < n || equal : v > n || equal;
}

/// The same for a date [d] and a limit date [limit].
bool _reached(DateTime d, DateTime limit, BoundLimit b) {
  final equal = d.isAtSameMomentAs(limit) && b.numberRaises.valueOrNull!;
  return b.side.valueOrNull! == LimitSide.low
      ? d.isBefore(limit) || equal
      : d.isAfter(limit) || equal;
}

CellLevel _withLimit(CellLevel l, Limit limit) => CellLevel(
  id: l.id,
  cellType: l.cellType,
  quantity: l.quantity,
  limit: limit,
  questions: l.questions,
);

GeneralRule _withRule(
  GeneralRule g, {
  Decided<RuleValue>? value,
  Decided<DurationKind>? kind,
}) => GeneralRule(
  id: g.id,
  what: g.what,
  value: value ?? g.value,
  kind: kind ?? g.kind,
  defaultFor: g.defaultFor,
  sources: g.sources,
  questions: g.questions,
);

/// [file] with the part [id] of its one worksheet definition changed.
CellTypesFile _withPart(
  CellTypesFile file,
  String id,
  PartBody Function(PartBody) change,
) {
  final d = file.definitions.single;
  return _copy(
    file,
    definitions: [
      WorksheetDefinition(
        id: d.id,
        what: d.what,
        shows: d.shows,
        questions: d.questions,
        parts: [
          for (final p in d.parts)
            p.id == id
                ? WorksheetPart(
                    id: p.id,
                    body: change(p.body),
                    questions: p.questions,
                  )
                : p,
        ],
      ),
    ],
  );
}

PartBody _body(
  PartBody b, {
  Decided<Formula>? formula,
  Decided<Shown>? shown,
  List<Limit>? limits,
}) => PartBody(
  filled: b.filled,
  content: b.content,
  holds: b.holds,
  formula: formula ?? b.formula,
  shown: shown ?? b.shown,
  limits: limits ?? b.limits,
);

/// A fixture date, a day in the middle of a month so that adding months
/// never meets the end of a month.
final _start = DateTime.utc(2020, 1, 15);

CalendarDate _date(DateTime d) => CalendarDate.fromDateTime(d);

/// [from] plus [count] months or years, by the calendar.
DateTime _plus(DateTime from, int count, FormatUnit unit) {
  final months = unit == FormatUnit.years
      ? count * DateTime.monthsPerYear
      : count;
  return DateTime.utc(from.year, from.month + months, from.day);
}

const _day = Duration(days: 1);

void main() {
  final file = shippedCellTypes();
  final galvanic = typeOfKind(file, CellKind.galvanic);
  final solid = typeOfKind(file, CellKind.solidState);
  final parts = ShippedParts(file);

  /// The warnings of a reading [v] of [quantity] on a cell of [type],
  /// judged with [f].
  List<JudgedWarning> reading(
    CellTypesFile f,
    String type,
    Quantity quantity,
    ExactDecimal v,
  ) {
    final t = probeTrial(f);
    final r = Run()..typeOfCell = {1: type, 2: type};
    switch (quantity) {
      case Quantity.millivoltsInAir:
        r.value('R1', 'V1', '$v', cell: 1);
      case Quantity.millivoltsInOxygen:
        r.value('R2', 'V2', '$v', cell: 1);
      default:
        fail('no reading of $quantity');
    }
    return judgeRun(inputWith(r, t, f)).warnings;
  }

  /// The warnings of a linearity computed from readings [air] and [oxygen]
  /// of a galvanic cell, judged with [f].
  RunJudgement linearityOf(
    CellTypesFile f,
    ExactDecimal air,
    ExactDecimal oxygen,
  ) {
    final t = probeTrial(f);
    final r = Run()
      ..typeOfCell = {1: galvanic, 2: solid}
      ..value('R8', 'C1', '$air', cell: 1)
      ..value('R9', 'C3', '$oxygen', cell: 1);
    return judgeRun(inputWith(r, t, f));
  }

  /// The theoretical value is a hundred when the reading in air is the
  /// divisor of the formula times a hundred: the linearity is then the
  /// reading in oxygen, in per cent (fixture).
  final hundred = ExactDecimal.parse('100');
  ExactDecimal airForHundred(CellTypesFile f) =>
      ShippedParts(f).theoretical.body.formula!.valueOrNull!.divisorNumber! *
      hundred;

  final linearityKey = '${parts.linearity.id}#limits[0]';

  // ------------------------------------------------------------ the levels

  void probeMillivolts(CellLevel level) {
    final type = level.cellType.valueOrNull ?? galvanic;
    final b = level.limit as BoundLimit;
    final n = b.number.valueOrNull!;
    // Only this level judges this reading of this type in the copy.
    final alone = _copy(
      file,
      levels: [
        for (final l in file.levels)
          if (l.id == level.id ||
              l.quantity != level.quantity ||
              !appliesTo(l, type))
            l,
      ],
    );
    for (final changed in _changes(b)) {
      final f = _copy(
        alone,
        levels: [
          for (final l in alone.levels)
            l.id == level.id ? _withLimit(l, changed) : l,
        ],
      );
      final m = changed.number.valueOrNull!;
      for (final at in {n, m}) {
        for (final v in [at - _eps(n), at, at + _eps(n)]) {
          final raised = reading(f, type, level.quantity, v)
              .where(
                (w) =>
                    w.limit.key == level.id &&
                    w.cause == WarningCause.valueLimit,
              )
              .toList();
          final reason = '${level.id} changed to $changed, a reading of $v';
          expect(
            raised,
            hasLength(_raises(v, changed) ? 1 : 0),
            reason: reason,
          );
          for (final w in raised) {
            expect(w.level, changed.level.valueOrNull, reason: reason);
            expect(w.limit.side, changed.side.valueOrNull, reason: reason);
            expect(w.limit.number, m, reason: reason);
            expect(
              w.limit.numberRaises,
              changed.numberRaises.valueOrNull,
              reason: reason,
            );
          }
        }
      }
    }
  }

  void probeAge(CellLevel level) {
    final type = level.cellType.valueOrNull ?? galvanic;
    final b = level.limit as BoundLimit;
    final unit = b.unit.valueOrNull!;
    final count = int.parse('${b.number.valueOrNull!}');
    final manufacture = level.quantity == Quantity.ageFromManufacture;
    final cell = RunCell(
      cellId: 1,
      position: 1,
      installationDate: manufacture ? null : _date(_start),
      manufacture: manufacture
          ? MonthDate(_start.year, _start.month, _start.day)
          : null,
    );
    for (final changed in _changes(b)) {
      final f = _copy(
        file,
        levels: [
          for (final l in file.levels)
            l.id == level.id ? _withLimit(l, changed) : l,
        ],
      );
      final now = int.parse('${changed.number.valueOrNull!}');
      final limit = _plus(_start, now, unit);
      for (final at in {count, now}) {
        final atLimit = _plus(_start, at, unit);
        for (final d in [atLimit.subtract(_day), atLimit, atLimit.add(_day)]) {
          final raised = judgeCellAge(cell, type, f, _date(d)).warnings
              .where(
                (w) =>
                    w.limit.key == level.id && w.cause == WarningCause.cellAge,
              )
              .toList();
          final reason = '${level.id} changed to $changed, judged on $d';
          expect(
            raised,
            hasLength(_reached(d, limit, changed) ? 1 : 0),
            reason: reason,
          );
          for (final w in raised) {
            expect(w.level, changed.level.valueOrNull, reason: reason);
            expect(w.limit.side, changed.side.valueOrNull, reason: reason);
            expect(
              w.limit.numberRaises,
              changed.numberRaises.valueOrNull,
              reason: reason,
            );
          }
        }
      }
    }
  }

  void probeLinearityLimit(Limit limit) {
    final b = limit as BoundLimit;
    final n = b.number.valueOrNull!;
    for (final changed in _changes(b)) {
      final f = _withPart(
        file,
        parts.linearity.id,
        (body) => _body(body, limits: [changed]),
      );
      final m = changed.number.valueOrNull!;
      for (final at in {n, m}) {
        for (final v in [at - _eps(n), at, at + _eps(n)]) {
          final raised = linearityOf(f, airForHundred(f), v).warnings
              .where(
                (w) =>
                    w.limit.key == linearityKey &&
                    w.cause == WarningCause.computedLimit,
              )
              .toList();
          final reason = 'the linearity limit changed to $changed, $v';
          expect(
            raised,
            hasLength(_raises(v, changed) ? 1 : 0),
            reason: reason,
          );
          for (final w in raised) {
            expect(w.level, changed.level.valueOrNull, reason: reason);
            expect(w.limit.side, changed.side.valueOrNull, reason: reason);
            expect(
              w.limit.numberRaises,
              changed.numberRaises.valueOrNull,
              reason: reason,
            );
          }
        }
      }
    }
  }

  void probeUndecided(CellLevel level) {
    final question = (level.limit as UndecidedLimit).question;
    final type = level.cellType.valueOrNull ?? solid;
    final cell = RunCell(
      cellId: 1,
      position: 1,
      installationDate: _date(_start),
      manufacture: MonthDate(_start.year, _start.month, _start.day),
    );
    final judged = judgeCellAge(cell, type, file, _date(_start));
    expect(
      judged.notJudged.where((n) => n.what == level.id).map((n) => n.question),
      [question],
      reason: '${level.id} is not decided: nothing to move',
    );
  }

  group('each level of the shipped file', () {
    for (final level in file.levels) {
      test('${level.id} (${level.quantity.wire}): the judgement moves with '
          'its number', () {
        final limit = level.limit;
        switch ((level.quantity, limit)) {
          case (
            Quantity.millivoltsInAir || Quantity.millivoltsInOxygen,
            BoundLimit(),
          ):
            probeMillivolts(level);
          case (
            Quantity.ageFromInstallation || Quantity.ageFromManufacture,
            BoundLimit(),
          ):
            probeAge(level);
          case (Quantity.linearity, PartLimit(:final part)):
            final limits = [
              for (final p in parts.definition.parts)
                if (p.id == part) ...p.body.limits,
            ];
            expect(limits, hasLength(1));
            probeLinearityLimit(limits.single);
          case (_, UndecidedLimit()):
            probeUndecided(level);
          default:
            fail('no probe for ${level.id}: write one');
        }
      });
    }
  });

  // ------------------------------------------- the worksheet definition

  group('each limit and each number of the worksheet definition', () {
    test('every limit of a part is that of a linearity, probed above', () {
      for (final p in parts.definition.parts) {
        if (p.body.limits.isEmpty) continue;
        expect(p.id, parts.linearity.id, reason: 'no probe for ${p.id}');
        expect(
          file.levels.where((l) => l.limit == PartLimit(p.id)),
          hasLength(1),
        );
      }
    });

    test('the divisor of the theoretical value: the linearity, as shown, and '
        'its warning move with it', () {
      final formula = parts.theoretical.body.formula!.valueOrNull!;
      final d = formula.divisorNumber!;
      final limit = parts.linearity.body.limits.single as BoundLimit;
      final n = limit.number.valueOrNull!;
      final decimals =
          parts.linearity.body.shown!.valueOrNull!.decimals.valueOrNull!;
      // Readings whose linearity is half a unit on each side of the limit
      // with the divisor as shipped (fixture).
      final air = airForHundred(file);
      final half = ExactDecimal.parse('0.5');
      for (final changed in [d, d + _step(d), d - _step(d)]) {
        final f = _withPart(
          file,
          parts.theoretical.id,
          (body) => _body(
            body,
            formula: Known(
              Formula(
                dividend: formula.dividend,
                divisorNumber: changed,
                sources: formula.sources,
              ),
            ),
          ),
        );
        for (final oxygen in [n - half, n + half]) {
          final shown = (oxygen * changed * hundred).divideCut(air, decimals);
          final judged = linearityOf(f, air, oxygen);
          final raised = judged.warnings.any(
            (w) => w.limit.key == linearityKey,
          );
          expect(
            raised,
            _beyond(shown, limit.side.valueOrNull!, n),
            reason: 'divisor $changed, readings $air and $oxygen: $shown',
          );
          final computed = computePart(
            parts.linearity.id,
            {for (final p in f.definitions.single.parts) p.id: p.body},
            {
              parts.air.id: RunValue(
                valueId: 1,
                answerId: 1,
                stepKey: 'x',
                valueKey: 'x',
                number: air,
              ),
              parts.oxygen.id: RunValue(
                valueId: 2,
                answerId: 2,
                stepKey: 'y',
                valueKey: 'y',
                number: oxygen,
              ),
            },
          );
          final value = shownForLimits(
            computed as Computed,
            f.definitions.single.parts
                .singleWhere((p) => p.id == parts.linearity.id)
                .body,
          );
          expect((value as ShownNumber).value, shown);
        }
      }
    });

    test('the decimals of the linearity: the value shown moves with them, '
        'and a rounding other than cut is not judged', () {
      final shown = parts.linearity.body.shown!.valueOrNull!;
      final decimals = shown.decimals.valueOrNull!;
      final air = airForHundred(file);
      // A linearity with more decimals than any change shows (fixture).
      final oxygen = ExactDecimal.parse('87.123456789');
      String cutTo(int places) {
        final text = '$oxygen';
        final dot = text.indexOf('.');
        return places == 0
            ? text.substring(0, dot)
            : text.substring(0, dot + 1 + places);
      }

      for (final changed in [decimals, decimals + 1, decimals - 1]) {
        final f = _withPart(
          file,
          parts.linearity.id,
          (body) => _body(
            body,
            shown: Known(
              Shown(decimals: Known(changed), rounding: shown.rounding),
            ),
          ),
        );
        final c = computePart(
          parts.linearity.id,
          {for (final p in f.definitions.single.parts) p.id: p.body},
          {
            parts.air.id: RunValue(
              valueId: 1,
              answerId: 1,
              stepKey: 'x',
              valueKey: 'x',
              number: air,
            ),
            parts.oxygen.id: RunValue(
              valueId: 2,
              answerId: 2,
              stepKey: 'y',
              valueKey: 'y',
              number: oxygen,
            ),
          },
        );
        final value = shownForLimits(
          c as Computed,
          f.definitions.single.parts
              .singleWhere((p) => p.id == parts.linearity.id)
              .body,
        );
        expect('${(value as ShownNumber).value}', cutTo(changed));
      }
      final rounded = _withPart(
        file,
        parts.linearity.id,
        (body) => _body(
          body,
          shown: Known(
            Shown(
              decimals: shown.decimals,
              rounding: const Known(Rounding.rounded),
            ),
          ),
        ),
      );
      final judged = linearityOf(rounded, air, oxygen);
      expect(
        judged.notJudged.map((n) => (n.what, n.reason)),
        contains((linearityKey, NotJudgedReason.roundingNotDefined)),
      );
    });
  });

  // ----------------------------------------------------- the general rules

  /// A galvanic cell installed on [_start], judged with [f] on [d]: its
  /// warnings about the age from installation.
  List<JudgedWarning> installedAge(CellTypesFile f, DateTime d) => judgeCellAge(
    RunCell(
      cellId: 1,
      position: 1,
      installationDate: _date(_start),
      manufacture: MonthDate(_start.year, _start.month, _start.day),
    ),
    galvanic,
    f,
    _date(d),
  ).warnings;

  final installation = file.levels.singleWhere(
    (l) =>
        l.cellType == Known<String?>(galvanic) &&
        l.quantity == Quantity.ageFromInstallation,
  );
  final installationLimit = installation.limit as BoundLimit;
  final installedOn = _plus(
    _start,
    int.parse('${installationLimit.number.valueOrNull!}'),
    installationLimit.unit.valueOrNull!,
  );

  void probeNearingCount(GeneralRule rule) {
    final value = rule.value.valueOrNull! as NumberRuleValue;
    final count = int.parse('${value.number}');
    for (final changed in [count, count + 1, count - 1]) {
      final f = _copy(
        file,
        rules: [
          for (final g in file.generalRules)
            g.id == rule.id
                ? _withRule(
                    g,
                    value: Known(
                      NumberRuleValue(
                        ExactDecimal.fromInt(changed),
                        value.unit,
                      ),
                    ),
                  )
                : g,
        ],
      );
      final starts = _plus(installedOn, -changed, value.unit!);
      for (final at in {count, changed}) {
        final edge = _plus(installedOn, -at, value.unit!);
        for (final d in [edge.subtract(_day), edge.add(_day)]) {
          final nearing = installedAge(f, d).any(
            (w) =>
                w.cause == WarningCause.cellAgeNearing &&
                w.limit.key == installation.id,
          );
          expect(
            nearing,
            d.isAfter(starts) && d.isBefore(installedOn),
            reason: '${rule.id} at $changed, judged on $d',
          );
        }
      }
    }
  }

  /// A date inside the time before the installation limit, as shipped.
  DateTime insideNearing() {
    final value =
        file.generalRules
                .singleWhere((g) => g.id == 'cell-types.GR4')
                .value
                .valueOrNull!
            as NumberRuleValue;
    final count = int.parse('${value.number}');
    return _plus(installedOn, -count, value.unit!).add(_day);
  }

  void probeLevelRule(
    GeneralRule rule,
    List<JudgedWarning> Function(CellTypesFile) warnings,
    WarningCause cause,
  ) {
    final shipped = (rule.value.valueOrNull! as LevelRuleValue).level;
    for (final changed in [
      shipped,
      ...WarningLevel.values.where((l) => l != shipped),
    ]) {
      final f = _copy(
        file,
        rules: [
          for (final g in file.generalRules)
            g.id == rule.id
                ? _withRule(g, value: Known(LevelRuleValue(changed)))
                : g,
        ],
      );
      final found = warnings(f).where((w) => w.cause == cause).toList();
      expect(found, hasLength(1), reason: '${rule.id} at ${changed.wire}');
      expect(found.single.level, changed, reason: rule.id);
    }
  }

  void probeManufactureDay(GeneralRule rule) {
    final value = rule.value.valueOrNull! as NumberRuleValue;
    final day = int.parse('${value.number}');
    final level = file.levels.singleWhere(
      (l) =>
          l.cellType == Known<String?>(galvanic) &&
          l.quantity == Quantity.ageFromManufacture,
    );
    final b = level.limit as BoundLimit;
    final months = int.parse('${b.number.valueOrNull!}');
    // A cell manufactured in a month, with no day (fixture).
    final cell = RunCell(
      cellId: 1,
      position: 1,
      installationDate: _date(_start),
      manufacture: MonthDate(_start.year, _start.month),
    );
    DateTime limitFrom(int d) => _plus(
      DateTime.utc(_start.year, _start.month, d),
      months,
      b.unit.valueOrNull!,
    );
    for (final changed in [day, day + 1, day - 1]) {
      final f = _copy(
        file,
        rules: [
          for (final g in file.generalRules)
            g.id == rule.id
                ? _withRule(
                    g,
                    value: Known(
                      NumberRuleValue(ExactDecimal.fromInt(changed)),
                    ),
                  )
                : g,
        ],
      );
      for (final at in {day, changed}) {
        for (final d in [
          limitFrom(at).subtract(_day),
          limitFrom(at).add(_day),
        ]) {
          final raised = judgeCellAge(cell, galvanic, f, _date(d)).warnings.any(
            (w) => w.limit.key == level.id && w.cause == WarningCause.cellAge,
          );
          expect(
            raised,
            // One day of a change can fall on the new limit itself: the
            // edge of the level, as the file gives it, then decides.
            d.isAfter(limitFrom(changed)) ||
                (b.numberRaises.valueOrNull! &&
                    d.isAtSameMomentAs(limitFrom(changed))),
            reason: '${rule.id} at $changed, judged on $d',
          );
        }
      }
    }
  }

  void probeDefaultDuration(GeneralRule rule) {
    final value = rule.value.valueOrNull! as NumberRuleValue;
    final role = rule.defaultFor!;
    // A row of that role with the default duration, keep going asked for
    // (fixture): a maximum never offers it.
    final row = Trial.row(
      'R30',
      roles: [role],
      durations: [DefaultDuration(keepGoing: const Known(true))],
    );
    final n = value.number;
    // A time held [v] of the unit of the rule, in microseconds (fixture).
    final perUnit = ExactDecimal.fromInt(
      value.unit == FormatUnit.minutes
          ? Duration.microsecondsPerMinute
          : Duration.microsecondsPerSecond,
    );
    Duration heldOf(ExactDecimal v) =>
        Duration(microseconds: (v * perUnit).cut(0).unscaled.toInt());
    for (final changed in [n, n + _step(n), n - _step(n)]) {
      final f = _copy(
        file,
        rules: [
          for (final g in file.generalRules)
            g.id == rule.id
                ? _withRule(
                    g,
                    value: Known(NumberRuleValue(changed, value.unit)),
                  )
                : g,
        ],
      );
      final resolved = resolveDuration(row, role, f);
      expect(resolved, isA<ResolvedDuration>(), reason: rule.id);
      expect((resolved as ResolvedDuration).number, changed);
      expect(resolved.generalRule, rule.id);
      expect(resolved.unit.wire, value.unit!.wire);
      // A time held just on each side of the number as shipped and of the
      // number of the copy: the warning of a time not reached moves with
      // the number (review of the gate of M3, finding 3).
      for (final at in {n, changed}) {
        for (final v in [at - _eps(at), at + _eps(at)]) {
          final t = probeTrial(f)..extraRows = [row];
          final r = Run()
            ..typeOfCell = {1: galvanic, 2: solid}
            ..answer('R30', AnswerState.passed, held: heldOf(v));
          final stopped = judgeRun(inputWith(r, t, f)).warnings
              .where((w) => w.cause == WarningCause.timedTestStopped)
              .toList();
          expect(
            stopped.isNotEmpty,
            v < changed,
            reason: '${rule.id} at $changed, held $v ${value.unit!.wire}',
          );
        }
      }
    }
    final kind = rule.kind!.valueOrNull!;
    for (final changed in DurationKind.values) {
      final f = _copy(
        file,
        rules: [
          for (final g in file.generalRules)
            g.id == rule.id ? _withRule(g, kind: Known(changed)) : g,
        ],
      );
      final resolved = resolveDuration(row, role, f) as ResolvedDuration;
      expect(resolved.kind, changed, reason: '${rule.id} as shipped: $kind');
      expect(
        resolved.keepGoing,
        changed == DurationKind.maximum
            ? KeepGoing.notOffered
            : KeepGoing.offered,
      );
    }
  }

  /// The warnings of the invented run with the optional step R7 and the
  /// mandatory step R2 failed, judged with [f].
  List<JudgedWarning> failedSteps(CellTypesFile f, String row) {
    final t = probeTrial(f);
    final r = Run()
      ..typeOfCell = {1: galvanic, 2: solid}
      ..answer(row, AnswerState.failed);
    return judgeRun(inputWith(r, t, f)).warnings;
  }

  /// The warnings of the invented run whose row [row] was held [held],
  /// judged with [f]. The row R12 of the probe has no role and a duration
  /// of 13 s, a minimum (fixtures); R10 is the negative check of the
  /// invented list, with the default duration of the file.
  List<JudgedWarning> heldFor(CellTypesFile f, String row, Duration held) {
    final t = probeTrial(f)
      ..extraRows = [
        Trial.row(
          'R12',
          durations: [
            TimedDuration(
              number: Known(ExactDecimal.parse('13')),
              unit: const Known(DurationUnit.seconds),
              kind: const Known(DurationKind.minimum),
              keepGoing: const Known(true),
            ),
          ],
        ),
      ];
    final r = Run()
      ..typeOfCell = {1: galvanic, 2: solid}
      ..answer(row, AnswerState.passed, held: held);
    return judgeRun(inputWith(r, t, f)).warnings;
  }

  /// The delay of the offer to redo the positive check, one step of its
  /// last decimal place more and less: the offer moves with it. The run is
  /// INVENTED: one row of the positive check, changed last at an invented
  /// instant.
  void probeRedoOfferDelay(GeneralRule rule) {
    final value = rule.value.valueOrNull! as NumberRuleValue;
    final changedAt = DateTime.utc(2026, 2, 3, 4, 5, 6);
    const tick = Duration(microseconds: 1);
    Duration lengthOf(CellTypesFile f) =>
        (readRedoOfferDelay(f) as RuleUsable<RedoDelay>).value.length;
    bool offered(CellTypesFile f, Duration since) =>
        redoOfferAt(
          inProgress: true,
          lastChangedAt: changedAt,
          checks: [
            PositiveCheckRow(
              stepKey: 'trial.R11',
              delay: readRedoOfferDelay(f),
            ),
          ],
          now: changedAt.add(since),
        ) !=
        null;
    final shipped = lengthOf(file);
    expect(offered(file, shipped), isTrue);
    expect(offered(file, shipped - tick), isFalse);
    for (final number in [
      value.number + _step(value.number),
      value.number - _step(value.number),
    ]) {
      final f = _copy(
        file,
        rules: [
          for (final g in file.generalRules)
            g.id == rule.id
                ? _withRule(
                    g,
                    value: Known(NumberRuleValue(number, value.unit)),
                  )
                : g,
        ],
      );
      final changed = lengthOf(f);
      expect(changed, isNot(shipped), reason: '$number');
      expect(offered(f, changed), isTrue, reason: '$number');
      expect(offered(f, changed - tick), isFalse, reason: '$number');
      // At the old delay, the offer follows the new one.
      expect(offered(f, shipped), changed < shipped, reason: '$number');
    }
  }

  // The largest delay a diver may set for the offer to redo the positive
  // check (decision D117 (c): lib/rules/redo_offer.dart): the one reader
  // gives the number of the file, and follows it one step up and down.
  void probeLargestRedoHours(GeneralRule rule) {
    final value = rule.value.valueOrNull! as NumberRuleValue;
    int largestOf(CellTypesFile f) =>
        (readRedoOfferLargestHours(f) as RuleUsable<int>).value;
    final shipped = largestOf(file);
    expect(shipped, wholeNumber(value.number)!.toInt());
    for (final number in [
      value.number + _step(value.number),
      value.number - _step(value.number),
    ]) {
      final f = _copy(
        file,
        rules: [
          for (final g in file.generalRules)
            g.id == rule.id
                ? _withRule(
                    g,
                    value: Known(NumberRuleValue(number, value.unit)),
                  )
                : g,
        ],
      );
      final changed = largestOf(f);
      expect(changed, isNot(shipped), reason: '$number');
      expect(changed, wholeNumber(number)!.toInt(), reason: '$number');
    }
  }

  group('each general rule of the shipped file', () {
    for (final rule in file.generalRules) {
      test('${rule.id}: the judgement moves with it', () {
        if (_readByNoRule.containsKey(rule.id)) {
          // No function of lib/rules names it, and changing it changes
          // nothing that the rules give.
          for (final f in Directory('lib/rules').listSync()) {
            expect(
              (f as File).readAsStringSync(),
              isNot(contains("'${rule.id.split('.').last}'")),
            );
            expect(f.readAsStringSync(), isNot(contains(rule.id)));
          }
          final value = rule.value.valueOrNull! as NumberRuleValue;
          final f = _copy(
            file,
            rules: [
              for (final g in file.generalRules)
                g.id == rule.id
                    ? _withRule(
                        g,
                        value: Known(
                          NumberRuleValue(
                            value.number + _step(value.number),
                            value.unit,
                          ),
                        ),
                      )
                    : g,
            ],
          );
          expect(failedSteps(f, 'R7'), failedSteps(file, 'R7'));
          expect(
            installedAge(f, insideNearing()),
            installedAge(file, insideNearing()),
          );
          return;
        }
        if (rule.defaultFor != null) return probeDefaultDuration(rule);
        switch (rule.id) {
          case 'cell-types.GR3':
            // The delay of the offer to redo the positive check (wave 1,
            // task B, decision D86 (b): lib/rules/redo_offer.dart).
            probeRedoOfferDelay(rule);
          case 'cell-types.GR4':
            probeNearingCount(rule);
          case 'cell-types.GR5':
            probeLevelRule(
              rule,
              (f) => installedAge(f, insideNearing()),
              WarningCause.cellAgeNearing,
            );
          case 'cell-types.GR6':
            probeManufactureDay(rule);
          case 'cell-types.GR7':
            probeLevelRule(
              rule,
              (f) => judgeCellAge(
                RunCell(
                  cellId: 1,
                  position: 1,
                  installationDate: _date(_start),
                ),
                galvanic,
                f,
                _date(_start),
              ).warnings,
              WarningCause.cellManufactureDateMissing,
            );
          case 'cell-types.GR8':
            probeLevelRule(
              rule,
              (f) => failedSteps(f, 'R7'),
              WarningCause.failedStep,
            );
          case 'cell-types.GR9':
            probeLevelRule(
              rule,
              (f) => failedSteps(f, 'R2'),
              WarningCause.failedStep,
            );
          case 'cell-types.GR10':
            // A timed test that is neither check, stopped before its
            // duration.
            probeLevelRule(
              rule,
              (f) => heldFor(f, 'R12', const Duration(seconds: 12)),
              WarningCause.timedTestStopped,
            );
          case 'cell-types.GR11':
            // The negative check stopped one second after it started, far
            // below any duration a file gives it.
            probeLevelRule(
              rule,
              (f) => heldFor(f, 'R10', const Duration(seconds: 1)),
              WarningCause.timedTestStopped,
            );
          case 'cell-types.GR12':
            probeLevelRule(
              rule,
              (f) => judgeCellAge(
                RunCell(
                  cellId: 1,
                  position: 1,
                  manufacture: MonthDate(_start.year, _start.month),
                ),
                galvanic,
                f,
                _date(_start),
              ).warnings,
              WarningCause.cellInstallationDateMissing,
            );
          case 'cell-types.GR13':
            probeLevelRule(
              rule,
              (f) => reading(
                f,
                solid,
                Quantity.millivoltsInAir,
                ExactDecimal.zero,
              ),
              WarningCause.solidStateReadsZero,
            );
          case 'cell-types.GR14':
            probeLargestRedoHours(rule);
          default:
            fail(
              'no probe for ${rule.id}: write one, or say which '
              'milestone reads it in _readByNoRule',
            );
        }
      });
    }
  });
}
