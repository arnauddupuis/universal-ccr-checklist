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
    for (final (key, check) in checks) {
      if (check is LimitUnjudged) {
        _unjudged(
          NotJudged(
            place: place,
            what: key,
            why: check.why,
            wouldRaise: check.wouldRaise,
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

  void _judgeHeld(ChecklistRow row, RunAnswer answer) {
    final held = answer.held;
    if (held == null) return;
    final roles = [
      for (final r in row.roles)
        if (r is Known<StepRole>) r.value,
    ];
    final resolved = [
      for (final role in roles.isEmpty ? <StepRole?>[null] : roles)
        resolveDuration(row, role, input.cellTypes),
    ];
    for (final d in resolved) {
      if (d is! ResolvedDuration || d.kind != DurationKind.minimum) continue;
      final minimum = d.asDuration;
      if (minimum != null && held < minimum) {
        _unjudged(
          NotJudged(
            place: _placeOfRow(row),
            what: row.id,
            why: const Because(NotJudgedReason.heldBelowMinimum),
          ),
          _orderOfRow(row),
        );
        return;
      }
    }
  }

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
    if (quantity != null) {
      checks.addAll(_levelChecks(v, quantity, number, unit, place));
    }
    _emit(
      checks,
      WarningCause.valueLimit,
      place,
      (cause) => _orderOfValue(v, cause),
    );
  }

  /// Whether the frozen file has the cell type [typeKey].
  bool _typeKnown(String? typeKey) =>
      typeKey != null && input.cellTypes.cellTypes.any((t) => t.id == typeKey);

  /// The cells for which an entry `cellTypeUnknown` was given: said once
  /// for a value, and not again for the age of its cell.
  final Set<int> _unknownTypeSaid = {};

  List<_Check> _levelChecks(
    RunValue v,
    Quantity quantity,
    ExactDecimal number,
    Decided<FormatUnit?> unit,
    RunPlace place,
  ) {
    final levels = [
      for (final level in input.cellTypes.levels)
        if (level.quantity == quantity) level,
    ];
    if (levels.isEmpty) return const [];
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
  /// level names another type.
  List<_Check>? _levelCheck(
    CellLevel level,
    String typeKey,
    ExactDecimal number,
    Decided<FormatUnit?> unit,
  ) {
    final applies = levelApplies(level, typeKey);
    if (applies == false) return null;
    final check = judgeLimit(
      level.limit,
      number,
      key: level.id,
      valueUnit: unit,
      options: input.hardwareOptions,
    );
    if (applies == true) return [(level.id, check)];
    // The cell type of the level is undecided: judged where every answer
    // gives the same result (decision D36 (1); rules.md, R4 and R5). A
    // level not raised gives nothing whatever type it names.
    // A level raised is not judged: a recorded warning holds no undecided
    // part but the edge of its limit.
    if (check is LimitNotRaised || check is LimitNotApplicable) return null;
    final everyAnswerApplies = input.cellTypes.cellTypes.every(
      (t) => t.id == typeKey,
    );
    return [
      (
        level.id,
        LimitUnjudged(
          WaitsFor((level.cellType as Undecided<String?>).question),
          wouldRaise:
              everyAnswerApplies &&
              (check is LimitRaised ||
                  (check is LimitUnjudged && check.wouldRaise)),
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
        _judgeTypedColumn(v, bodyId, body);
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
        _judgeComputed(bodyId, body, bodies, typed[cell]!);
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

  void _judgeTypedColumn(RunValue v, String bodyId, PartBody body) {
    final holds = body.holds;
    final partType = holds?.valueOrNull?.type;
    _judgeTyped(
      v,
      limits: [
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
  List<(String, Limit, String? undecidedType)> _computedLimits(
    String bodyId,
    PartBody body,
    Map<String, PartBody> bodies,
    String? typeKey,
  ) {
    final out = <(String, Limit, String?)>[
      for (final (i, limit) in body.limits.indexed)
        ('$bodyId#limits[$i]', limit, null),
    ];
    if (!_mayHoldLinearity(body) || !_typeKnown(typeKey)) return out;
    for (final level in input.cellTypes.levels) {
      if (level.quantity != Quantity.linearity) continue;
      final applies = levelApplies(level, typeKey!);
      if (applies == false) continue;
      final undecided = applies == null
          ? (level.cellType as Undecided<String?>).question
          : null;
      final limit = level.limit;
      if (limit is PartLimit) {
        // A level that names this part brings nothing more: the part's own
        // limits judge every cell (open point O8), whatever type the level
        // names.
        if (limit.part == bodyId) continue;
        for (final (i, l) in (bodies[limit.part]?.limits ?? const []).indexed) {
          out.add(('${limit.part}#limits[$i]', l, undecided));
        }
      } else {
        out.add((level.id, limit, undecided));
      }
    }
    return out;
  }

  void _judgeComputed(
    String bodyId,
    PartBody body,
    Map<String, PartBody> bodies,
    Map<String, RunValue> typed,
  ) {
    final attached = _attachmentOf(bodyId, bodies, typed);
    if (attached == null) return;
    final limits = _computedLimits(bodyId, body, bodies, attached.cellTypeKey)
        .where(
          (l) => hardwareApplies(l.$2.hardware, input.hardwareOptions) != false,
        )
        .toList();
    if (limits.isEmpty) return;
    final computation = computePart(bodyId, bodies, typed);
    final place = _placeOfValue(attached);
    _Order order(WarningCause cause) => _orderOfValue(attached, cause);
    if (computation is ComputationMissing) return;
    final shown = computation is Computed
        ? shownForLimits(computation, body)
        : computation;
    final checks = <_Check>[];
    for (final (key, limit, undecidedType) in limits) {
      if (shown is ComputationNotDone) {
        checks.add((key, LimitUnjudged(shown.why)));
        continue;
      }
      final value = (shown as ShownNumber).value;
      final check = judgeLimit(
        limit,
        value,
        key: key,
        valueUnit: _unitOf(body),
        options: input.hardwareOptions,
      );
      // A level whose cell type is undecided: nothing when it is not
      // raised, whatever type it names; otherwise its question.
      final judged =
          undecidedType == null ||
              check is LimitNotRaised ||
              check is LimitNotApplicable
          ? check
          : LimitUnjudged(WaitsFor(undecidedType));
      checks.add((key, judged));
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
      final types = _typesOfCell[cellId] ?? const <String?>{};
      final frozen = types.toList();
      if (frozen.any((type) => type != frozen.first)) {
        unjudged(NotJudgedReason.cellTypesDiffer);
        continue;
      }
      final typeKey = types.firstOrNull;
      if (!_typeKnown(typeKey)) {
        // Said once per cell: not again when a value of it said it.
        if (_unknownTypeSaid.add(cellId)) {
          unjudged(NotJudgedReason.cellTypeUnknown);
        }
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
