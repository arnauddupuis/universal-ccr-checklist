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

/// The table of one worksheet of a run, as the screen shows it: one row
/// per cell position, and for each column what the diver typed or what the
/// application computed (milestone M6, work item W-E of
/// docs/step-7/reviews/m5/map-m6.md).
///
/// One implementation of the computation: every computed entry is the
/// value of `computePart` and, for a part that holds the linearity, of
/// `shownForLimits` (lib/rules/computed.dart), the two functions with which
/// `judgeRun` judges the worksheet. So the number the diver reads is the
/// number the 75 % limit judged: the exact fraction of the readings, cut
/// once at the decimals of the sheet, never rounded (REQUIREMENTS.md,
/// "Linearity worksheet": "That value is cut, not rounded").
///
/// The values it reads are those `judgeRun` reads, picked the same way:
/// the values of the run written at a row that applies and whose `fills`
/// names the column, the later row winning for one cell and one part
/// (docs/step-7/rules.md, R8, rule 1: paired by the cell they are about,
/// never by the order of typing). The rows of the table are the positions
/// of the unit, in their order (REQUIREMENTS.md: "The cells are entered in
/// the order of the dive computer."), each with the cell that the run
/// holds at that position.
///
/// It is pure: no database, no clock, no file, no screen. It writes no
/// number of a sheet: the divisor, the decimals, cut or rounded, the unit
/// all come from the frozen files of the run.
library;

import '../core/numbers/exact_decimal.dart';
import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'computed.dart';
import 'judgement.dart';
import 'limits.dart';
import 'run_input.dart';

/// What one column shows for one cell.
sealed class WorksheetEntry extends FormatValue {
  const WorksheetEntry();
}

/// Nothing to show: an input is missing, or the diver has not typed a
/// number yet. Never shown as zero.
final class EntryEmpty extends WorksheetEntry {
  /// Empty.
  const EntryEmpty();

  @override
  List<Object?> get props => const [];
}

/// A number typed by the diver: [value], whose number is never null.
final class EntryTyped extends WorksheetEntry {
  /// The value [value] of the run.
  EntryTyped(this.value) {
    if (value.number == null) {
      throw ArgumentError('a typed entry holds a number');
    }
  }

  /// The value of the run, with its number.
  final RunValue value;

  /// The number as the diver typed it.
  ExactDecimal get number => value.number!;

  @override
  List<Object?> get props => [value];
}

/// A number computed by the application, as it is shown: [shown], at the
/// decimals of the sheet, cut; [computed] is the exact fraction it was cut
/// from, with the values of the run it was computed from
/// (`Computed.inputs`, where `judgeRun` places the warnings of the value).
final class EntryComputed extends WorksheetEntry {
  /// A computed number.
  const EntryComputed(this.shown, this.computed);

  /// The value as shown.
  final ExactDecimal shown;

  /// The exact value it was cut from.
  final Computed computed;

  @override
  List<Object?> get props => [shown, computed];
}

/// Nothing is shown, [why]: the computation cannot be done (a reading of
/// zero in air: `zeroDivisor`), or the sheet has not decided how the value
/// is shown or what the column holds (the question). The screen says so;
/// it never shows a number in its place.
final class EntryNotShown extends WorksheetEntry {
  /// Not shown.
  const EntryNotShown(this.why);

  /// The question it waits for, or the reason.
  final Why why;

  @override
  List<Object?> get props => [why];
}

/// A text that the form prints already filled: [content].
final class EntryPrinted extends WorksheetEntry {
  /// Printed.
  const EntryPrinted(this.content);

  /// The text; null when the sheet gives none.
  final Decided<LocalizedText>? content;

  @override
  List<Object?> get props => [content];
}

/// A column of the table.
final class WorksheetTableColumn extends FormatValue {
  /// The column [column] of the worksheet.
  WorksheetTableColumn({
    required this.column,
    required this.bodyId,
    required this.body,
    required this.notDone,
    required List<String> filledAt,
  }) : filledAt = List.unmodifiable(filledAt);

  /// The column of the frozen model file: its identifier, label and limits.
  final WorksheetColumn column;

  /// The identifier of what it shows: the part of the definition, or the
  /// column itself for a printed table; null when it cannot be known.
  final String? bodyId;

  /// What it shows; null when it cannot be known ([notDone] says why).
  final PartBody? body;

  /// Why nothing of this column can be shown: its part, or the definition
  /// of the worksheet, is undecided (the question) or is not in the frozen
  /// cell types file (`notInDefinition`). Null otherwise.
  final Why? notDone;

  /// The rows of the list that fill this column, in the order of the list:
  /// those that apply to the unit and whose `fills` name it.
  final List<String> filledAt;

  /// The identifier of the column.
  String get id => column.id;

  /// Who fills it; null when it cannot be known.
  Decided<FilledBy>? get filled => body?.filled;

  /// The unit of what it holds: a known null for none, the question when
  /// the sheet has not decided it; null when it cannot be known.
  Decided<FormatUnit?>? get unit => switch (body?.holds) {
    null => null,
    Undecided<Holds>(:final question) => Undecided(question),
    final Decided<Holds> holds => holds.valueOrNull!.unit,
  };

  /// Whether it shows the linearity.
  bool get showsLinearity {
    final b = body;
    return b != null && holdsLinearity(b);
  }

  @override
  List<Object?> get props => [column, bodyId, body, notDone, filledAt];
}

/// A row of the table: one position of the unit.
final class WorksheetTableRow extends FormatValue {
  /// The row of [position], with the cells the run holds there.
  WorksheetTableRow({
    required this.position,
    required List<int> cellIds,
    required Map<String, WorksheetEntry> entries,
  }) : cellIds = List.unmodifiable(cellIds),
       entries = Map.unmodifiable(entries);

  /// The position in the unit.
  final int position;

  /// The cells at that position at the date of the run: exactly one, or,
  /// when the run is not as decision D61 (a) wants it, none or several.
  final List<int> cellIds;

  /// What each column shows for the cell, by column identifier: one entry
  /// per column when the position holds exactly one cell, none otherwise
  /// (no value is shown for a position whose cell is not known).
  final Map<String, WorksheetEntry> entries;

  /// The one cell at that position, or null.
  int? get cellId => cellIds.singleOrNull;

  @override
  List<Object?> get props => [position, cellIds, entries];
}

/// The table of a worksheet of a run.
final class WorksheetTable extends FormatValue {
  /// The table of [worksheet].
  WorksheetTable({
    required this.worksheet,
    required this.notDone,
    required List<String> shows,
    required List<WorksheetTableColumn> columns,
    required List<WorksheetTableRow> rows,
    required List<int> unplacedCells,
  }) : shows = List.unmodifiable(shows),
       columns = List.unmodifiable(columns),
       rows = List.unmodifiable(rows),
       unplacedCells = List.unmodifiable(unplacedCells);

  /// The worksheet of the frozen model file.
  final Worksheet worksheet;

  /// Why nothing of the worksheet can be shown: its definition is
  /// undecided, or not in the frozen cell types file. Null otherwise.
  final Why? notDone;

  /// The application texts shown with the worksheet: those of the
  /// worksheet, then those of its definition, each once.
  final List<String> shows;

  /// The columns, in the order of the worksheet.
  final List<WorksheetTableColumn> columns;

  /// The rows, one per position, in the order of the positions.
  final List<WorksheetTableRow> rows;

  /// The cells that have a value in this worksheet and are at no position
  /// of the table, in increasing order: their values are not shown, and
  /// the screen must say so.
  final List<int> unplacedCells;

  @override
  List<Object?> get props => [
    worksheet,
    notDone,
    shows,
    columns,
    rows,
    unplacedCells,
  ];
}

/// The table of the worksheet [worksheetId] of the run [input], for the
/// unit positions [positions] (shown in increasing order, each once) and
/// the cells the run holds at its date, [cells] (each with its position).
///
/// Throws an [ArgumentError] when the frozen model file has no worksheet
/// [worksheetId] (the decoder refuses a fill that names one it does not
/// have).
WorksheetTable worksheetTable(
  RunJudgementInput input,
  String worksheetId, {
  required Iterable<int> positions,
  required Iterable<RunCell> cells,
}) {
  final worksheet = input.model.worksheets
      .where((w) => w.id == worksheetId)
      .firstOrNull;
  if (worksheet == null) {
    throw ArgumentError.value(worksheetId, 'worksheetId', 'no such worksheet');
  }

  // The rows of the list, and those whose fills name each column.
  final rows = [
    ...input.list.headers,
    for (final section in input.list.sections) ...section.rows,
  ];
  final rowById = {for (final row in rows) row.id: row};
  bool? applies(ChecklistRow row, Set<String> seen) {
    final hardware = row.hardware;
    if (hardware != null) {
      return hardwareApplies(hardware, input.hardwareOptions);
    }
    final parent = rowById[row.parent];
    if (parent == null || !seen.add(row.id)) return true;
    return applies(parent, seen);
  }

  final columnIds = {for (final c in worksheet.columns) c.id};
  final filledAt = <String, List<String>>{};
  for (final row in rows) {
    if (applies(row, {}) == false) continue;
    for (final fill in row.fills) {
      if (fill.worksheet != worksheet.id) continue;
      for (final column in fill.columns) {
        if (columnIds.contains(column)) (filledAt[column] ??= []).add(row.id);
      }
    }
  }

  // What each column shows.
  final definition = worksheet.definition;
  Why? notDone;
  final bodies = <String, PartBody>{};
  final bodyOfColumn = <String, String>{};
  final columnNotDone = <String, Why>{};
  WorksheetDefinition? def;
  if (definition is Undecided<String?>) {
    notDone = WaitsFor(definition.question);
  } else if (definition.valueOrNull == null) {
    for (final column in worksheet.columns) {
      final own = column.own;
      if (own == null) continue;
      bodies[column.id] = own;
      bodyOfColumn[column.id] = column.id;
    }
  } else {
    def = input.cellTypes.definitions
        .where((d) => d.id == definition.valueOrNull)
        .firstOrNull;
    if (def == null) {
      notDone = const Because(NotJudgedReason.notInDefinition);
    } else {
      for (final part in def.parts) {
        bodies[part.id] = part.body;
      }
      for (final column in worksheet.columns) {
        final part = column.part;
        if (part is Undecided<String>) {
          columnNotDone[column.id] = WaitsFor(part.question);
        } else if (part?.valueOrNull != null) {
          if (bodies.containsKey(part!.valueOrNull)) {
            bodyOfColumn[column.id] = part.valueOrNull!;
          } else {
            columnNotDone[column.id] = const Because(
              NotJudgedReason.notInDefinition,
            );
          }
        }
      }
    }
  }
  final columns = [
    for (final column in worksheet.columns)
      WorksheetTableColumn(
        column: column,
        bodyId: notDone == null ? bodyOfColumn[column.id] : null,
        body: notDone == null ? bodies[bodyOfColumn[column.id]] : null,
        notDone:
            notDone ??
            columnNotDone[column.id] ??
            (bodyOfColumn[column.id] == null
                ? const Because(NotJudgedReason.notInDefinition)
                : null),
        filledAt: filledAt[column.id] ?? const [],
      ),
  ];

  // The values typed for each cell, by part: as judgeRun reads them, the
  // columns in their order, the rows of each in the order of the list, the
  // later value winning.
  final typed = <int, Map<String, RunValue>>{};
  final valued = <int>{};
  for (final column in worksheet.columns) {
    for (final step in filledAt[column.id] ?? const <String>[]) {
      for (final v in input.values) {
        if (v.stepKey != step || v.valueKey != column.id) continue;
        final subject = v.subject;
        if (subject is! AboutCell) continue;
        valued.add(subject.cellId);
        final bodyId = bodyOfColumn[column.id];
        if (notDone != null || bodyId == null) continue;
        (typed[subject.cellId] ??= {})[bodyId] = v;
      }
    }
  }

  final cellsAt = <int, List<int>>{};
  for (final cell in cells) {
    final ids = cellsAt[cell.position] ??= [];
    if (!ids.contains(cell.cellId)) ids.add(cell.cellId);
  }
  final shownPositions = positions.toSet().toList()..sort();
  final tableRows = <WorksheetTableRow>[];
  final placed = <int>{};
  for (final position in shownPositions) {
    final ids = [...?cellsAt[position]]..sort();
    placed.addAll(ids);
    final cellId = ids.singleOrNull;
    tableRows.add(
      WorksheetTableRow(
        position: position,
        cellIds: ids,
        entries: cellId == null
            ? const {}
            : {
                for (final column in columns)
                  column.id: _entry(column, bodies, typed[cellId] ?? const {}),
              },
      ),
    );
  }

  return WorksheetTable(
    worksheet: worksheet,
    notDone: notDone,
    shows: {...worksheet.shows, ...?def?.shows}.toList(),
    columns: columns,
    rows: tableRows,
    unplacedCells: (valued.difference(placed).toList()..sort()),
  );
}

/// What [column] shows for a cell whose typed values, by part, are
/// [typed].
WorksheetEntry _entry(
  WorksheetTableColumn column,
  Map<String, PartBody> bodies,
  Map<String, RunValue> typed,
) {
  final notDone = column.notDone;
  if (notDone != null) return EntryNotShown(notDone);
  final bodyId = column.bodyId!;
  final body = column.body!;
  final filled = body.filled;
  if (filled is Undecided<FilledBy>) {
    return EntryNotShown(WaitsFor(filled.question));
  }
  switch (filled.valueOrNull!) {
    case FilledBy.printed:
      return EntryPrinted(body.content);
    case FilledBy.diver:
      final value = typed[bodyId];
      return value == null || value.number == null
          ? const EntryEmpty()
          : EntryTyped(value);
    case FilledBy.application:
      final computation = computePart(bodyId, bodies, typed);
      return switch (computation) {
        ComputationMissing() => const EntryEmpty(),
        ComputationNotDone(:final why) => EntryNotShown(why),
        Computed() => _shown(computation, body),
        // computePart never gives a value as shown.
        ShownNumber() => const EntryEmpty(),
      };
  }
}

/// The value [computed] of [body] as it is shown.
///
/// The linearity is shown as the rule judges it: `shownForLimits`. Any
/// other computed value is shown at the decimals of its sheet, cut (the
/// theoretical value: 2 decimals, cut, Arnaud's answer F19 on the cell types
/// sheet); a sheet that has not decided how it is shown gives its question
/// (decision D61 (i)), and a value rounded, whose rounding mode no file
/// defines, is not shown (docs/step-7/rules.md, R8, rule 5).
WorksheetEntry _shown(Computed computed, PartBody body) {
  final holds = holdsQuestion(body);
  if (holds != null) return EntryNotShown(WaitsFor(holds));
  if (holdsLinearity(body)) {
    return switch (shownForLimits(computed, body)) {
      ShownNumber(:final value) => EntryComputed(value, computed),
      ComputationNotDone(:final why) => EntryNotShown(why),
      // shownForLimits gives a value as shown or why none.
      Computed() || ComputationMissing() => const EntryNotShown(
        Because(NotJudgedReason.roundingNotDefined),
      ),
    };
  }
  final shown = body.shown;
  if (shown is Undecided<Shown>) return EntryNotShown(WaitsFor(shown.question));
  final s = shown?.valueOrNull;
  if (s == null) {
    return const EntryNotShown(Because(NotJudgedReason.roundingNotDefined));
  }
  final decimals = s.decimals;
  if (decimals is Undecided<int>) {
    return EntryNotShown(WaitsFor(decimals.question));
  }
  final rounding = s.rounding;
  if (rounding is Undecided<Rounding>) {
    return EntryNotShown(WaitsFor(rounding.question));
  }
  final places = decimals.valueOrNull!;
  if (rounding.valueOrNull != Rounding.cut || places.isNegative) {
    return const EntryNotShown(Because(NotJudgedReason.roundingNotDefined));
  }
  return EntryComputed(
    computed.numerator.divideCut(computed.denominator, places),
    computed,
  );
}
