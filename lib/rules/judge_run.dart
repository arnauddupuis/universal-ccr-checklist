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

/// The function that judges a whole run (docs/step-7/rules.md, 2.3; decision
/// B of milestone M3): its warnings, each with the limit applied and where
/// it came from, and what could not be judged.
///
/// A pure function of its input: no database, no clock, no file. It throws
/// nothing for any content of the files.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'answer_rules.dart';
import 'cell_age.dart';
import 'computed.dart';
import 'durations.dart';
import 'events.dart';
import 'general_rules.dart';
import 'judgement.dart';
import 'limits.dart';
import 'run_input.dart';

/// The warnings of [input], and what could not be judged, in the order of
/// the checklist (rules.md, 2.3).
RunJudgement judgeRun(RunJudgementInput input) => _RunJudge(input).judge();

/// The cell quantity that a value or a part of [type] holds, if any.
Quantity? quantityOfValue(ValueType type) => switch (type) {
  ValueType.cellMillivoltsInAir => Quantity.millivoltsInAir,
  ValueType.cellMillivoltsInOxygen => Quantity.millivoltsInOxygen,
  _ => null,
};

/// The cell quantity that a part holding [type] judges, if any.
Quantity? quantityOfPart(PartType type) => switch (type) {
  PartType.cellMillivoltsInAir => Quantity.millivoltsInAir,
  PartType.cellMillivoltsInOxygen => Quantity.millivoltsInOxygen,
  _ => null,
};

/// The place of an entry in the output: the row, then what is about the
/// answer itself, then the values and columns of the row, then the cell by
/// position, then the cause (in the order of [WarningCause]; an entry about
/// a row comes after them).
final class _Order implements Comparable<_Order> {
  const _Order(this.row, this.slot, this.cell, this.cause, this.seq);

  final int row;
  final int? slot;
  final int? cell;
  final WarningCause? cause;
  final int seq;

  // The literals of this class are the results of a comparison (index
  // arithmetic, docs/step-7/rules.md, 2.7), not values of a sheet.
  static int _nullsFirst(int? a, int? b) {
    if (a == null) return b == null ? 0 : -1;
    if (b == null) return 1;
    return a.compareTo(b);
  }

  /// The order of [WarningCause], an entry about a row (no cause) after
  /// them: nulls last, by the order of the negated indexes taken nulls
  /// first.
  static int _causesThenRows(WarningCause? a, WarningCause? b) =>
      _nullsFirst(b == null ? null : -b.index, a == null ? null : -a.index);

  @override
  int compareTo(_Order o) {
    for (final c in [
      row.compareTo(o.row),
      _nullsFirst(slot, o.slot),
      _nullsFirst(cell, o.cell),
      _causesThenRows(cause, o.cause),
      seq.compareTo(o.seq),
    ]) {
      if (c != 0) return c;
    }
    return 0;
  }
}

final class _Placed<T> {
  const _Placed(this.item, this.order);

  final T item;
  final _Order order;
}

/// A typed value, or a computed one, with its limits.
typedef _Check = (String key, LimitCheck check);

final class _RunJudge {
  _RunJudge(this.input);

  final RunJudgementInput input;
  final List<_Placed<JudgedWarning>> _warnings = [];
  final List<_Placed<NotJudged>> _notJudged = [];
  int _seq = 0;

  /// The cause given to an order that only compares places.
  static const WarningCause _anyCause = WarningCause.valueLimit;

  late final List<ChecklistRow> _rows = [
    ...input.list.headers,
    for (final section in input.list.sections) ...section.rows,
  ];
  late final Map<String, int> _rowIndex = {
    for (final (i, row) in _rows.indexed) row.id: i,
  };
  late final Map<String, ChecklistRow> _rowById = {
    for (final row in _rows) row.id: row,
  };

  /// The slot of a value or of a column at its row: values first, then the
  /// columns of the row's fills, in order.
  late final Map<(String, String), int> _slots = {
    for (final row in _rows) ...{
      for (final (i, key) in [
        ...?row.values?.valueOrNull?.map((v) => v.id),
        for (final fill in row.fills) ...fill.columns,
      ].indexed)
        (row.id, key): i,
    },
  };

  late final Map<String, RunAnswer> _answers = {
    for (final answer in input.answers.reversed) answer.stepKey: answer,
  };

  /// The values reached by the walk, about a cell, by cell: the first one
  /// and the types they froze.
  final Map<int, RunValue> _firstValueOfCell = {};
  final Map<int, Set<String?>> _typesOfCell = {};

  RunJudgement judge() {
    for (final row in _rows) {
      if (_rowApplies(row, {}) == false) continue;
      _judgeRow(row);
    }
    for (final worksheet in input.model.worksheets) {
      _judgeWorksheet(worksheet);
    }
    _judgeCells();
    _warnings.sort((a, b) => a.order.compareTo(b.order));
    _notJudged.sort((a, b) => a.order.compareTo(b.order));
    return RunJudgement(
      warnings: [for (final w in _warnings) w.item],
      notJudged: [for (final n in _notJudged) n.item],
    );
  }

  // ------------------------------------------------------------- places

  int? _positionOf(ValueSubject subject) =>
      subject is AboutCell ? input.cells[subject.cellId]?.position : null;

  _Order _orderOfValue(RunValue v, WarningCause cause) => _Order(
    _rowIndex[v.stepKey] ?? _rows.length,
    _slots[(v.stepKey, v.valueKey)],
    _positionOf(v.subject),
    cause,
    _seq++,
  );

  _Order _orderOfRow(ChecklistRow row) =>
      _Order(_rowIndex[row.id]!, null, null, null, _seq++);

  RunPlace _placeOfValue(RunValue v) => RunPlace(
    answerId: v.answerId,
    valueId: v.valueId,
    stepKey: v.stepKey,
    valueKey: v.valueKey,
    cellId: switch (v.subject) {
      AboutCell(:final cellId) => cellId,
      _ => null,
    },
    batteryName: switch (v.subject) {
      AboutBattery(:final name) => name,
      _ => null,
    },
  );

  RunPlace _placeOfRow(ChecklistRow row) =>
      RunPlace(answerId: _answers[row.id]?.answerId, stepKey: row.id);

  void _warn(JudgedWarning w, _Order order) => _warnings.add(_Placed(w, order));

  void _unjudged(NotJudged n, _Order order) =>
      _notJudged.add(_Placed(n, order));

  /// Records the warning of one thing judged by [checks] (the highest level
  /// raised, the first limit that raised it) and what is not judged.
  void _emit(
    List<_Check> checks,
    WarningCause cause,
    RunPlace place,
    _Order Function(WarningCause cause) order,
  ) {
    LimitRaised? best;
    for (final (_, check) in checks) {
      if (check is LimitRaised &&
          (best == null || check.level.index > best.level.index)) {
        best = check;
      }
    }
    if (best != null) {
      _warn(
        JudgedWarning(
          level: best.level,
          cause: cause,
          place: place,
          limit: best.spec,
        ),
        order(cause),
      );
    }
    // What is not judged: a limit whose answers differ, and the rest of a
    // limit recorded at the lowest level that every answer raises (whether
    // it is higher, decision D37 (c)).
    for (final (key, check) in checks) {
      final why = switch (check) {
        LimitUnjudged(:final why) => why,
        LimitRaised(:final mayBeHigher) => mayBeHigher,
        _ => null,
      };
      if (why != null) {
        _unjudged(
          NotJudged(
            place: place,
            what: key,
            why: why,
            wouldRaise: check is LimitRaised,
          ),
          order(cause),
        );
      }
    }
  }

  // -------------------------------------------------------------- rows

  /// Whether [row] applies to the unit: its hardware, or its parent's.
  bool? _rowApplies(ChecklistRow row, Set<String> seen) {
    final hardware = row.hardware;
    if (hardware != null) {
      return hardwareApplies(hardware, input.hardwareOptions);
    }
    final parent = _rowById[row.parent];
    if (parent == null || !seen.add(row.id)) return true;
    return _rowApplies(parent, seen);
  }

  void _judgeRow(ChecklistRow row) {
    final answer = _answers[row.id];
    if (answer != null) {
      final failed = judgeFailedStep(row, answer, input.cellTypes);
      for (final w in failed.warnings) {
        _warn(w, _orderOfRow(row));
      }
      for (final n in failed.notJudged) {
        _unjudged(n, _orderOfRow(row));
      }
      _judgeHeld(row, answer);
    }
    for (final (i, limit) in row.limitsWithoutValue.indexed) {
      _judgeLimitWithoutValue(row, i, limit);
    }
    final values = row.values?.valueOrNull ?? const <RowValue>[];
    for (final value in values) {
      if (hardwareApplies(value.hardware, input.hardwareOptions) == false) {
        continue;
      }
      for (final v in _valuesAt(row.id, value.id)) {
        _reach(v);
        _judgeTyped(
          v,
          limits: [
            for (final (i, limit) in value.limits.indexed)
              ('${value.id}#limits[$i]', limit),
          ],
          type: value.type,
          quantity: value.type.valueOrNull == null
              ? null
              : quantityOfValue(value.type.valueOrNull!),
          unit: value.unit,
        );
      }
    }
    for (final (i, rule) in row.rules.indexed) {
      _judgeRowRule(row, '${row.id}#rules[$i]', rule);
    }
  }

  /// The values of the run written at [stepKey] for [valueKey], by cell.
  List<RunValue> _valuesAt(String stepKey, String valueKey) {
    final found = [
      for (final v in input.values)
        if (v.stepKey == stepKey && v.valueKey == valueKey) v,
    ];
    found.sort(
      (a, b) =>
          _Order._nullsFirst(_positionOf(a.subject), _positionOf(b.subject)),
    );
    return found;
  }

  void _reach(RunValue v) {
    final subject = v.subject;
    if (subject is! AboutCell) return;
    final first = _firstValueOfCell[subject.cellId];
    if (first == null ||
        _orderOfValue(
          v,
          _anyCause,
        ).compareTo(_orderOfValue(first, _anyCause)).isNegative) {
      _firstValueOfCell[subject.cellId] = v;
    }
    (_typesOfCell[subject.cellId] ??= {}).add(v.cellTypeKey);
  }

  void _judgeLimitWithoutValue(ChecklistRow row, int i, Limit limit) {
    if (hardwareApplies(limit.hardware, input.hardwareOptions) == false) return;
    final question = switch (limit) {
      UndecidedLimit(:final question) => question,
      BoundLimit() => firstQuestion([
        limit.level,
        limit.side,
        limit.numberRaises,
        limit.number,
        limit.unit,
        limit.hardware,
      ]),
      ToleranceLimit() => firstQuestion([
        limit.level,
        limit.centre,
        limit.distance,
        limit.distanceRaises,
        limit.unit,
        limit.hardware,
      ]),
      NoLimit() || PartLimit() => hardwareQuestion(limit.hardware),
    };
    if (question == null) return;
    _unjudged(
      NotJudged(
        place: _placeOfRow(row),
        what: '${row.id}#limitsWithoutValue[$i]',
        why: WaitsFor(question),
      ),
      _orderOfRow(row),
    );
  }

  /// A timed test stopped before its duration (decision D39 (1) and (2);
  /// rules.md, R11, rule 6): a time held recorded for the row, below the
  /// duration that the checklist gives one of its roles (a minimum or a
  /// maximum, whatever its kind, the default of a general rule included).
  /// One warning for the row: the highest level among its short roles,
  /// [stoppedCheckLevelRule] for the positive or the negative check and
  /// [stoppedTestLevelRule] otherwise, the check's at equal levels. No time
  /// held: nothing. A role that the sheet left open takes every role of the
  /// format that the row does not already have, never one role twice
  /// (decision D37). A duration left open beside a short role is a question
  /// of "is it higher?" when its role would raise a higher level.
  void _judgeHeld(ChecklistRow row, RunAnswer answer) {
    final held = answer.held;
    if (held == null) return;
    final known = [
      for (final r in row.roles)
        if (r is Known<StepRole>) r.value,
    ];
    // The roles that an open role may still be; a row that already has
    // every role (a file that repeats one) keeps them all, so that a part
    // never has no answer.
    final left = [
      for (final role in _openRoleAnswers)
        if (!known.contains(role)) role,
    ];
    final open = [
      for (final r in row.roles)
        if (r is Undecided<StepRole>)
          OpenPart(r.question, left.isEmpty ? _openRoleAnswers : left),
    ];
    final judged = judgeEvent(
      place: _placeOfRow(row),
      cause: WarningCause.timedTestStopped,
      cellTypes: input.cellTypes,
      rules: const [stoppedTestLevelRule, stoppedCheckLevelRule],
      parts: open,
      // Two open roles never name the same role ("none twice").
      allowed: (answer) => answer.toSet().length == answer.length,
      ruleOf: (answer) {
        final roles = <StepRole?>[...known, ...answer.cast<StepRole>()];
        final short = <String>{};
        final notDecided = <EventOpen>[];
        // Those of [notDecided] that some answer may leave short: an open
        // unit whose number the time held reaches in every unit cannot
        // (review of the gate of M3, finding 2).
        final mayBeShort = <EventOpen>[];
        for (final role in roles.isEmpty ? const <StepRole?>[null] : roles) {
          final rule = _checks.contains(role)
              ? stoppedCheckLevelRule
              : stoppedTestLevelRule;
          switch (timeToReachAs(row, role, input.cellTypes)) {
            case ReachDuration d when !d.reachedBy(held):
              short.add(rule);
            case final ReachNotDecided open:
              notDecided.add((rule: rule, why: open.why));
              if (open.mayBeShort(held)) {
                mayBeShort.add((rule: rule, why: open.why));
              }
            default:
              break;
          }
        }
        if (short.isNotEmpty) {
          return EventAnswer.highest(
            [
              // The level of a check comes first at equal levels.
              if (short.contains(stoppedCheckLevelRule)) stoppedCheckLevelRule,
              if (short.contains(stoppedTestLevelRule)) stoppedTestLevelRule,
            ],
            // A duration not decided may be short too (decision D37 (c)):
            // its question, or why it cannot be read.
            open: mayBeShort,
          );
        }
        final first = notDecided.firstOrNull;
        return first == null
            ? const EventAnswer.nothing()
            : EventAnswer.cannotTell(first.rule, first.why);
      },
    );
    for (final w in judged.warnings) {
      _warn(w, _orderOfRow(row));
    }
    for (final n in judged.notJudged) {
      _unjudged(n, _orderOfRow(row));
    }
  }

  /// The roles of the positive and the negative check, whose time not
  /// reached takes the level of [stoppedCheckLevelRule].
  static const Set<StepRole?> _checks = {
    StepRole.negativeCheck,
    StepRole.positiveCheck,
  };

  /// The answers of a role left open, in this order: at equal levels the
  /// first is recorded, the pre-breathe being the test of the lower claim.
  static const List<StepRole> _openRoleAnswers = [
    StepRole.preBreathe,
    StepRole.negativeCheck,
    StepRole.positiveCheck,
  ];

  // --------------------------------------------------- typed numbers

  /// A number typed by the diver: the limits of the checklist, and the
  /// levels of the cell type that apply to its cell.
  void _judgeTyped(
    RunValue v, {
    required List<(String, Limit)> limits,
    required Decided<Object?> type,
    required Quantity? quantity,
    required Decided<FormatUnit?> unit,
  }) {
    final number = v.number;
    if (number == null) return;
    final place = _placeOfValue(v);
    final checks = <_Check>[
      for (final (key, limit) in limits)
        (
          key,
          judgeLimit(
            limit,
            number,
            key: key,
            valueUnit: unit,
            options: input.hardwareOptions,
          ),
        ),
    ];
    if (type is Undecided<Object?>) {
      _unjudged(
        NotJudged(place: place, what: null, why: WaitsFor(type.question)),
        _orderOfValue(v, WarningCause.valueLimit),
      );
    }
    // A reading of zero in air may be that of a solid state sensor
    // (decision D39 (3)): its cell type must then be known.
    final zeroInAir = quantity == Quantity.millivoltsInAir && number.isZero;
    if (quantity != null) {
      checks.addAll(
        _levelChecks(v, quantity, number, unit, place, zeroInAir: zeroInAir),
      );
    }
    _emit(
      checks,
      WarningCause.valueLimit,
      place,
      (cause) => _orderOfValue(v, cause),
    );
    if (zeroInAir) _judgeZeroInAir(v, place);
  }

  /// A solid state sensor that reads zero in air (decision D39 (3);
  /// rules.md, R4, rule 7): only a cell whose type is of the kind solid state, only
  /// the reading in air, only a value that is zero. Its own thing judged, as
  /// a failed step and its values are two (decision D39 (5)): the limits and
  /// levels of the value judge it beside. A kind that the sheet left open is
  /// judged under both kinds (decision D37); a type that the file does not
  /// have was said by [_levelChecks].
  void _judgeZeroInAir(RunValue v, RunPlace place) {
    if (v.subject is! AboutCell) return;
    final type = input.cellTypes.cellTypes
        .where((t) => t.id == v.cellTypeKey)
        .firstOrNull;
    if (type == null) return;
    final judged = judgeEvent(
      place: place,
      cause: WarningCause.solidStateReadsZero,
      cellTypes: input.cellTypes,
      rules: const [solidStateZeroLevelRule],
      parts: [OpenPart.of(type.kind, CellKind.values)],
      ruleOf: (answer) {
        final [kind as CellKind] = answer;
        return kind == CellKind.solidState
            ? EventAnswer.raises(solidStateZeroLevelRule)
            : const EventAnswer.nothing();
      },
    );
    for (final w in judged.warnings) {
      _warn(w, _orderOfValue(v, w.cause));
    }
    for (final n in judged.notJudged) {
      _unjudged(n, _orderOfValue(v, WarningCause.solidStateReadsZero));
    }
  }

  /// Whether the frozen file has the cell type [typeKey].
  bool _typeKnown(String? typeKey) =>
      typeKey != null && input.cellTypes.cellTypes.any((t) => t.id == typeKey);

  /// The cells for which an entry `cellTypeUnknown` was given: said once
  /// for a value, and not again for the age of its cell.
  final Set<int> _unknownTypeSaid = {};

  /// The checks of the levels of [quantity] for [v]; when no level can
  /// choose them, or when a reading of zero in air needs the type of its
  /// cell ([zeroInAir]), says once why: no cell, or a type that the file
  /// does not have.
  List<_Check> _levelChecks(
    RunValue v,
    Quantity quantity,
    ExactDecimal number,
    Decided<FormatUnit?> unit,
    RunPlace place, {
    required bool zeroInAir,
  }) {
    final levels = [
      for (final level in input.cellTypes.levels)
        if (level.quantity == quantity) level,
    ];
    if (levels.isEmpty && !zeroInAir) return const [];
    final subject = v.subject;
    final typeKey = v.cellTypeKey;
    final reason = subject is! AboutCell
        ? NotJudgedReason.noCell
        : (_typeKnown(typeKey) ? null : NotJudgedReason.cellTypeUnknown);
    if (reason != null) {
      if (subject is AboutCell) _unknownTypeSaid.add(subject.cellId);
      _unjudged(
        NotJudged(place: place, what: null, why: Because(reason)),
        _orderOfValue(v, WarningCause.valueLimit),
      );
      return const [];
    }
    return [
      for (final level in levels)
        ...?_levelCheck(level, typeKey!, number, unit),
    ];
  }

  /// The check of one level for a cell of type [typeKey], or null when the
  /// level names another type. A level whose cell type is open is judged
  /// under every answer of it (decision D37; rules.md, R4 and R5).
  List<_Check>? _levelCheck(
    CellLevel level,
    String typeKey,
    ExactDecimal number,
    Decided<FormatUnit?> unit,
  ) {
    final type = levelTypePart(level, typeKey, input.cellTypes);
    if (!type.answers.contains(true)) return null;
    return [
      (
        level.id,
        judgeLimit(
          level.limit,
          number,
          key: level.id,
          valueUnit: unit,
          options: input.hardwareOptions,
          cellType: type,
        ),
      ),
    ];
  }

  // -------------------------------------------------------- worksheets

  /// The unit of what [body] holds: none when it holds nothing, the
  /// question when the sheet has not decided what it holds.
  static Decided<FormatUnit?> _unitOf(PartBody body) => switch (body.holds) {
    null => const Known(null),
    Undecided<Holds>(:final question) => Undecided(question),
    final Decided<Holds> holds => holds.valueOrNull!.unit,
  };

  void _judgeWorksheet(Worksheet worksheet) {
    final columnIds = {for (final c in worksheet.columns) c.id};
    final filledAt = <String, List<String>>{};
    for (final row in _rows) {
      if (_rowApplies(row, {}) == false) continue;
      for (final fill in row.fills) {
        if (fill.worksheet != worksheet.id) continue;
        for (final column in fill.columns) {
          if (columnIds.contains(column)) {
            (filledAt[column] ??= []).add(row.id);
          }
        }
      }
    }
    if (filledAt.isEmpty) return;
    final values = [
      for (final column in worksheet.columns)
        for (final step in filledAt[column.id] ?? const <String>[])
          ..._valuesAt(step, column.id),
    ];
    values.forEach(_reach);

    /// Each value with a number, not judged [why].
    void everyNumber(Why why) {
      for (final v in values) {
        if (v.number == null) continue;
        _unjudged(
          NotJudged(place: _placeOfValue(v), what: null, why: why),
          _orderOfValue(v, WarningCause.valueLimit),
        );
      }
    }

    final definition = worksheet.definition;
    if (definition is Undecided<String?>) {
      everyNumber(WaitsFor(definition.question));
      return;
    }
    final defId = definition.valueOrNull;
    final bodies = <String, PartBody>{};
    final bodyOfColumn = <String, String>{};
    final undecidedColumns = <String, String>{};
    if (defId == null) {
      for (final column in worksheet.columns) {
        final own = column.own;
        if (own == null) continue;
        bodies[column.id] = own;
        bodyOfColumn[column.id] = column.id;
      }
    } else {
      final def = input.cellTypes.definitions
          .where((d) => d.id == defId)
          .firstOrNull;
      if (def == null) {
        everyNumber(const Because(NotJudgedReason.notInDefinition));
        return;
      }
      for (final part in def.parts) {
        bodies[part.id] = part.body;
      }
      for (final column in worksheet.columns) {
        final part = column.part;
        if (part is Undecided<String>) {
          undecidedColumns[column.id] = part.question;
        } else if (part?.valueOrNull != null) {
          bodyOfColumn[column.id] = part!.valueOrNull!;
        }
      }
    }

    // The limits of each column of its own, on the part it shows (decision
    // D47; rules.md, R14).
    final columnLimits = {
      for (final column in worksheet.columns)
        if (column.limits.isNotEmpty) column.id: column.limits,
    };
    // The same limits by the part each column shows, for a part that the
    // application fills: they are never judged (rules.md, R14, rule 5).
    final columnLimitsOfBody = <String, List<(String, Limit)>>{};
    for (final MapEntry(key: columnId, value: limits) in columnLimits.entries) {
      final bodyId = bodyOfColumn[columnId];
      if (bodyId == null) continue;
      (columnLimitsOfBody[bodyId] ??= []).addAll([
        for (final (i, limit) in limits.indexed)
          ('$columnId#limits[$i]', limit),
      ]);
    }

    // The values typed for each cell, by body.
    final typed = <int, Map<String, RunValue>>{};
    for (final v in values) {
      final question = undecidedColumns[v.valueKey];
      if (question != null) {
        if (v.number != null) {
          _unjudged(
            NotJudged(
              place: _placeOfValue(v),
              what: null,
              why: WaitsFor(question),
            ),
            _orderOfValue(v, WarningCause.valueLimit),
          );
        }
        continue;
      }
      final bodyId = bodyOfColumn[v.valueKey];
      if (bodyId == null) continue;
      final body = bodies[bodyId];
      if (body == null) {
        // A column that names a part its definition does not have.
        if (v.number != null) {
          _unjudged(
            NotJudged(
              place: _placeOfValue(v),
              what: null,
              why: const Because(NotJudgedReason.notInDefinition),
            ),
            _orderOfValue(v, WarningCause.valueLimit),
          );
        }
        continue;
      }
      final subject = v.subject;
      if (subject is AboutCell) {
        (typed[subject.cellId] ??= {})[bodyId] = v;
      }
      final filled = body.filled;
      if (filled.valueOrNull == FilledBy.diver) {
        _judgeTypedColumn(v, bodyId, body, columnLimits[v.valueKey]);
      } else if (filled is Undecided<FilledBy> && v.number != null) {
        _unjudged(
          NotJudged(
            place: _placeOfValue(v),
            what: null,
            why: WaitsFor(filled.question),
          ),
          _orderOfValue(v, WarningCause.valueLimit),
        );
      }
    }

    final cells = typed.keys.toList()
      ..sort(
        (a, b) => _Order._nullsFirst(
          input.cells[a]?.position,
          input.cells[b]?.position,
        ),
      );
    // Every part that the application computes is judged, also one that no
    // column of this worksheet shows: its limits are on the part. A part
    // whose `filled` is undecided is judged as one the application may
    // compute: its limits are then not judged, with its question.
    for (final MapEntry(key: bodyId, value: body) in bodies.entries) {
      final filled = body.filled;
      if (filled is Known<FilledBy> && filled.value != FilledBy.application) {
        continue;
      }
      for (final cell in cells) {
        _judgeComputed(
          bodyId,
          body,
          bodies,
          typed[cell]!,
          columnLimits: filled is Known<FilledBy>
              ? columnLimitsOfBody[bodyId] ?? const []
              : const [],
        );
      }
    }
    for (final (i, rule) in worksheet.rules.indexed) {
      for (final cell in cells) {
        _judgeColumnRule(
          '${worksheet.id}#rules[$i]',
          rule,
          bodyOfColumn,
          bodies,
          typed[cell]!,
        );
      }
    }
  }

  /// A reading of a column whose part the diver fills: judged by the
  /// limits of its part, by the levels of the cell type of its cell, and by
  /// [columnLimits], the limits of the column itself, each keyed by its own
  /// place (`<column>#limits[i]`, a key of the model file, never of the
  /// cell types file); one warning, at the highest level raised, the
  /// column's first at equal levels, as the checklist's limits of a value
  /// come before the levels (rules.md, R14).
  void _judgeTypedColumn(
    RunValue v,
    String bodyId,
    PartBody body,
    List<Limit>? columnLimits,
  ) {
    final holds = body.holds;
    final partType = holds?.valueOrNull?.type;
    _judgeTyped(
      v,
      limits: [
        for (final (i, limit) in (columnLimits ?? const <Limit>[]).indexed)
          ('${v.valueKey}#limits[$i]', limit),
        for (final (i, limit) in body.limits.indexed)
          ('$bodyId#limits[$i]', limit),
      ],
      type: holds is Undecided<Holds> ? holds : (partType ?? const Known(null)),
      quantity: partType?.valueOrNull == null
          ? null
          : quantityOfPart(partType!.valueOrNull!),
      unit: _unitOf(body),
    );
  }

  /// The diver's inputs of the formula of [bodyId], the dividend's first.
  List<String> _inputsOf(
    String bodyId,
    Map<String, PartBody> bodies,
    Set<String> seen,
  ) {
    final body = bodies[bodyId];
    if (body == null || !seen.add(bodyId)) return const [];
    if (body.filled.valueOrNull == FilledBy.diver) return [bodyId];
    final f = body.formula?.valueOrNull;
    if (f == null) return const [];
    return [
      ..._inputsOf(f.dividend, bodies, seen),
      if (f.divisorPart != null) ..._inputsOf(f.divisorPart!, bodies, seen),
    ];
  }

  /// The value a computed result is attached to: among the diver's inputs,
  /// the one whose row comes last; at equal rows, the dividend's.
  RunValue? _attachment(List<RunValue> inputs) {
    RunValue? chosen;
    for (final v in inputs) {
      final row = _rowIndex[v.stepKey] ?? _rows.length;
      if (chosen == null || row > (_rowIndex[chosen.stepKey] ?? _rows.length)) {
        chosen = v;
      }
    }
    return chosen;
  }

  /// The value a computed result is attached to (as [_attachment]); when
  /// the inputs of its formula cannot be known (its formula or its `filled`
  /// is undecided), the cell's typed reading of the worksheet whose row
  /// comes last.
  RunValue? _attachmentOf(
    String bodyId,
    Map<String, PartBody> bodies,
    Map<String, RunValue> typed,
  ) {
    final inputs = [
      for (final id in _inputsOf(bodyId, bodies, {}))
        if (typed[id] != null) typed[id]!,
    ];
    final body = bodies[bodyId]!;
    final known =
        body.filled is Known<FilledBy> && body.formula is! Undecided<Formula>;
    return _attachment(
      known
          ? inputs
          : [
              for (final v in typed.values)
                if (v.number != null) v,
            ],
    );
  }

  /// Whether the linearity levels may judge [body]: it holds the
  /// linearity, or the sheet has not decided what it holds.
  static bool _mayHoldLinearity(PartBody body) =>
      holdsLinearity(body) || holdsQuestion(body) != null;

  /// The limits of a computed body for a cell of [typeKey]: its own, and
  /// those of every linearity level that applies.
  List<(String, Limit, OpenPart? type)> _computedLimits(
    String bodyId,
    PartBody body,
    Map<String, PartBody> bodies,
    String? typeKey,
  ) {
    final out = <(String, Limit, OpenPart?)>[
      for (final (i, limit) in body.limits.indexed)
        ('$bodyId#limits[$i]', limit, null),
    ];
    if (!_mayHoldLinearity(body) || !_typeKnown(typeKey)) return out;
    for (final level in input.cellTypes.levels) {
      if (level.quantity != Quantity.linearity) continue;
      final type = levelTypePart(level, typeKey!, input.cellTypes);
      if (!type.answers.contains(true)) continue;
      final limit = level.limit;
      if (limit is PartLimit) {
        // A level that names this part brings nothing more: the part's own
        // limits judge every cell (open point O8), whatever type the level
        // names.
        if (limit.part == bodyId) continue;
        for (final (i, l) in (bodies[limit.part]?.limits ?? const []).indexed) {
          out.add(('${limit.part}#limits[$i]', l, type));
        }
      } else {
        out.add((level.id, limit, type));
      }
    }
    return out;
  }

  /// The limits of the part [bodyId] that the application computes, for one
  /// cell. [columnLimits]: the limits of the columns that show this part,
  /// keyed by their place; a column limits a part only where the diver
  /// fills it (decision D47 (8); the decoder refuses the file,
  /// `columnLimitNotDiverAcross`), so each is "not judged", never dropped
  /// in silence (decision D50 (c); rules.md, R14, rule 5).
  void _judgeComputed(
    String bodyId,
    PartBody body,
    Map<String, PartBody> bodies,
    Map<String, RunValue> typed, {
    List<(String, Limit)> columnLimits = const [],
  }) {
    final attached = _attachmentOf(bodyId, bodies, typed);
    if (attached == null) return;
    final limits = _computedLimits(bodyId, body, bodies, attached.cellTypeKey)
        .where(
          (l) => hardwareApplies(l.$2.hardware, input.hardwareOptions) != false,
        )
        .toList();
    if (limits.isEmpty && columnLimits.isEmpty) return;
    final computation = computePart(bodyId, bodies, typed);
    final place = _placeOfValue(attached);
    _Order order(WarningCause cause) => _orderOfValue(attached, cause);
    if (computation is ComputationMissing) return;
    final shown = computation is Computed
        ? shownForLimits(computation, body)
        : computation;
    final checks = <_Check>[
      for (final (key, _) in columnLimits)
        (
          key,
          const LimitUnjudged(Because(NotJudgedReason.partNotFilledByDiver)),
        ),
    ];
    for (final (key, limit, type) in limits) {
      if (shown is ComputationNotDone) {
        checks.add((key, LimitUnjudged(shown.why)));
        continue;
      }
      final value = (shown as ShownNumber).value;
      checks.add((
        key,
        judgeLimit(
          limit,
          value,
          key: key,
          valueUnit: _unitOf(body),
          options: input.hardwareOptions,
          cellType: type,
        ),
      ));
    }
    _emit(checks, WarningCause.computedLimit, place, order);
  }

  /// The number of a column for one cell, as a rule compares it; or why it
  /// has none (null: missing).
  (ExactDecimal?, Why?, RunValue?) _columnNumber(
    String bodyId,
    Map<String, PartBody> bodies,
    Map<String, RunValue> typed,
  ) {
    final body = bodies[bodyId]!;
    if (body.filled.valueOrNull == FilledBy.diver) {
      final v = typed[bodyId];
      return (v?.number, null, v);
    }
    final computation = computePart(bodyId, bodies, typed);
    final attached = _attachmentOf(bodyId, bodies, typed);
    if (computation is ComputationMissing) return (null, null, attached);
    final shown = computation is Computed
        ? shownForLimits(computation, body)
        : computation;
    if (shown is ShownNumber) return (shown.value, null, attached);
    return (null, (shown as ComputationNotDone).why, attached);
  }

  void _judgeColumnRule(
    String key,
    AnswerRule rule,
    Map<String, String> bodyOfColumn,
    Map<String, PartBody> bodies,
    Map<String, RunValue> typed,
  ) {
    final (firstColumn, secondColumn) = switch (rule) {
      CompareRule(:final first, :final second) ||
      ToleranceRule(
        :final first,
        :final second,
      ) => (first.valueOrNull, second.valueOrNull),
      UndecidedRule() => (null, null),
    };
    final firstBody = bodyOfColumn[firstColumn];
    final secondBody = bodyOfColumn[secondColumn];
    // Said once, at the first value of the cell that has a number.
    final v = typed.values.where((v) => v.number != null).firstOrNull;
    if (firstBody == null || secondBody == null) {
      // An undecided rule or column.
      final question = switch (rule) {
        UndecidedRule(:final question) => question,
        CompareRule(:final first, :final second) ||
        ToleranceRule(
          :final first,
          :final second,
        ) => firstQuestion([first, second]),
      };
      if (question == null || v == null) return;
      _unjudged(
        NotJudged(place: _placeOfValue(v), what: key, why: WaitsFor(question)),
        _orderOfValue(v, WarningCause.answersRule),
      );
      return;
    }
    if (!bodies.containsKey(firstBody) || !bodies.containsKey(secondBody)) {
      // A column that names a part its definition does not have.
      if (v == null) return;
      _unjudged(
        NotJudged(
          place: _placeOfValue(v),
          what: key,
          why: const Because(NotJudgedReason.notInDefinition),
        ),
        _orderOfValue(v, WarningCause.answersRule),
      );
      return;
    }
    final (first, firstWhy, firstValue) = _columnNumber(
      firstBody,
      bodies,
      typed,
    );
    final (second, secondWhy, _) = _columnNumber(secondBody, bodies, typed);
    if (firstValue == null) return;
    final place = _placeOfValue(firstValue);
    _Order order(WarningCause cause) => _orderOfValue(firstValue, cause);
    final why = firstWhy ?? secondWhy;
    if (why != null && (first != null || firstWhy != null)) {
      _unjudged(
        NotJudged(place: place, what: key, why: why),
        order(WarningCause.answersRule),
      );
      return;
    }
    if (first == null || second == null) return;
    final check = judgeAnswerRule(
      rule,
      key: key,
      first: first,
      second: second,
      firstUnit: _unitOf(bodies[firstBody]!),
      secondUnit: _unitOf(bodies[secondBody]!),
    );
    _emit([(key, check)], WarningCause.answersRule, place, order);
  }

  // --------------------------------------------------- rules of a row

  /// The row and the value [valueId] of this list, or null.
  (ChecklistRow, RowValue)? _valueOfList(String valueId) {
    for (final row in _rows) {
      for (final value in row.values?.valueOrNull ?? const <RowValue>[]) {
        if (value.id == valueId) return (row, value);
      }
    }
    return null;
  }

  /// Whether two values of a row measure different things although their
  /// units are equal (decision D50 (b); rules.md, R9, rule 4): they do not
  /// follow the same unit of the Metric or Imperial setting (a depth and a
  /// weight, or one by the setting and the other not), or one of them is a
  /// duration in hours and minutes or the age of a cell, which no number of
  /// another value measures.
  bool _measuresDiffer(RowValue a, RowValue b) =>
      a.unitBySetting != b.unitBySetting ||
      _notComparedType(a.type) ||
      _notComparedType(b.type);

  bool _notComparedType(Decided<ValueType> type) => switch (type.valueOrNull) {
    ValueType.hoursAndMinutes || ValueType.cellAgeFromInstallation => true,
    _ => false,
  };

  /// Whether [value] of [row] applies to the unit: a value or a row whose
  /// hardware excludes the unit is not judged, nor any rule that uses it.
  bool _valueApplies(ChecklistRow row, RowValue value) =>
      _rowApplies(row, {}) != false &&
      hardwareApplies(value.hardware, input.hardwareOptions) != false;

  void _judgeRowRule(ChecklistRow row, String key, AnswerRule rule) {
    final (firstId, secondId) = switch (rule) {
      CompareRule(:final first, :final second) ||
      ToleranceRule(:final first, :final second) => (first, second),
      UndecidedRule(:final question) => (
        Undecided<String>(question),
        Undecided<String>(question),
      ),
    };
    final firstFound = firstId.valueOrNull == null
        ? null
        : _valueOfList(firstId.valueOrNull!);
    if (firstFound == null) {
      final question = firstQuestion([firstId]);
      final any = [
        for (final v in input.values)
          if (v.stepKey == row.id && v.number != null) v,
      ];
      if (question != null && any.isNotEmpty) {
        _unjudged(
          NotJudged(
            place: _placeOfRow(row),
            what: key,
            why: WaitsFor(question),
          ),
          _orderOfRow(row),
        );
      }
      return;
    }
    final (firstRow, firstValue) = firstFound;
    if (!_valueApplies(firstRow, firstValue)) return;
    final firsts = [
      for (final v in _valuesAt(firstRow.id, firstValue.id))
        if (v.number != null) v,
    ];
    final secondFound = secondId.valueOrNull == null
        ? null
        : _valueOfList(secondId.valueOrNull!);
    for (final v in firsts) {
      final place = _placeOfValue(v);
      _Order order(WarningCause cause) => _orderOfValue(v, cause);
      void unjudged(Why why) => _unjudged(
        NotJudged(place: place, what: key, why: why),
        order(WarningCause.answersRule),
      );
      if (secondId is Undecided<String>) {
        unjudged(WaitsFor(secondId.question));
        continue;
      }
      if (secondFound == null) {
        unjudged(const Because(NotJudgedReason.secondNotInRun));
        continue;
      }
      final (secondRow, secondValue) = secondFound;
      if (!_valueApplies(secondRow, secondValue)) continue;
      if (firstValue.perCell != secondValue.perCell) {
        unjudged(const Because(NotJudgedReason.cellsDoNotPair));
        continue;
      }
      final second = _valuesAt(secondRow.id, secondValue.id)
          .where((s) => !firstValue.perCell || s.subject == v.subject)
          .firstOrNull
          ?.number;
      if (second == null) continue;
      final check = judgeAnswerRule(
        rule,
        key: key,
        first: v.number!,
        second: second,
        firstUnit: firstValue.unit,
        secondUnit: secondValue.unit,
        measuresDiffer: _measuresDiffer(firstValue, secondValue),
      );
      _emit([(key, check)], WarningCause.answersRule, place, order);
    }
  }

  // ------------------------------------------------------------- cells

  void _judgeCells() {
    for (final MapEntry(key: cellId, value: first)
        in _firstValueOfCell.entries) {
      final place = _placeOfValue(first);
      void unjudged(NotJudgedReason reason) => _unjudged(
        NotJudged(place: place, what: null, why: Because(reason)),
        _orderOfValue(first, WarningCause.cellAge),
      );
      final cell = input.cells[cellId];
      if (cell == null) {
        unjudged(NotJudgedReason.cellNotInInput);
        continue;
      }

      /// The warnings of a missing date, from the dates of the cell alone,
      /// whatever its type (decision D39 (4); rules.md, R7, rules 6 and 7).
      void missingDates() {
        final dates = judgeMissingDates(cell, input.cellTypes);
        for (final w in dates.warnings) {
          _warn(w.at(place), _orderOfValue(first, w.cause));
        }
        for (final n in dates.notJudged) {
          _unjudged(n.at(place), _orderOfValue(first, WarningCause.cellAge));
        }
      }

      final types = _typesOfCell[cellId] ?? const <String?>{};
      final frozen = types.toList();
      if (frozen.any((type) => type != frozen.first)) {
        unjudged(NotJudgedReason.cellTypesDiffer);
        missingDates();
        continue;
      }
      final typeKey = types.firstOrNull;
      if (!_typeKnown(typeKey)) {
        // Said once per cell: not again when a value of it said it.
        if (_unknownTypeSaid.add(cellId)) {
          unjudged(NotJudgedReason.cellTypeUnknown);
        }
        missingDates();
        continue;
      }
      final ages = judgeCellAge(
        cell,
        typeKey!,
        input.cellTypes,
        input.date,
        hardwareOptions: input.hardwareOptions,
      );
      for (final w in ages.warnings) {
        _warn(w.at(place), _orderOfValue(first, w.cause));
      }
      for (final n in ages.notJudged) {
        _unjudged(n.at(place), _orderOfValue(first, WarningCause.cellAge));
      }
    }
  }
}
