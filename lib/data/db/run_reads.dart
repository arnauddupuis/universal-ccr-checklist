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

/// The value types of the reads of a run and of its completion, beside the
/// interface of the database (local_database.dart), which imports them and
/// does not export them: a caller imports both files.
///
/// Kept apart from local_database.dart so that its list of public names,
/// which a test of the wall of the screens pins
/// (test/data/repositories/screens_reach_the_repositories_fixtures.dart),
/// does not change for them. Like every value type of the database, each is
/// immutable, its collections included, and has value equality.
library;

import 'package:flutter/foundation.dart';

import '../../core/dates/calendar_date.dart';
import '../../core/dates/clock_time.dart';
import 'local_database.dart';

/// The steps to record as skipped when a run is completed, given what it
/// holds as the transaction that completes it reads it, before anything of
/// the completion is written: the keys of the steps left unanswered that
/// REQUIREMENTS.md records as skipped ("An optional step left unanswered
/// when the checklist is completed is recorded as skipped.").
/// Synchronous: it runs inside that transaction. What it throws refuses the
/// completion, and nothing of it is kept: the application refuses there a
/// run that cannot be completed (`RunCloser`, with the completion rules of
/// lib/rules/completion.dart).
typedef ClosingSkips = List<String> Function(RunAtClosing run);

/// A value with no number and no text, about the cell `cellId`, for the
/// value `valueKey` of the step `stepKey`, that the abort of a run stores
/// before it judges the run (`emptyValues` of the method of [LocalDatabase]
/// that aborts a run): the value that a warning about the age of that cell
/// points to, when no value of the run is about a cell
/// (docs/step-7/rules.md, 2.8; question R16 of
/// docs/step-7/questions-for-arnaud.md). It is stored as every value about a
/// cell is, with the position and the type of its cell copied, and enters
/// the hash of the run as any value does: no column, no schema version and
/// no version of the canonical form is added for it.
///
/// A record, with the value equality of records: a caller outside
/// lib/data/db writes the same record type and never imports this file
/// (test/data/immutability_test.dart).
typedef EmptyCellValue = ({String stepKey, String valueKey, int cellId});

/// The empty values to store when a run is aborted, given what it holds as
/// the transaction that aborts it reads it, before anything of the abort is
/// written: the run ([RunAtClosing]), the cells of its unit installed at the
/// date of the run as [LocalDatabase.cellsInstalledAt] gives them, and the
/// cell types of the database. Synchronous: it runs inside that transaction.
/// What it throws stops the abort, and nothing of it is kept: the
/// application gives a function that throws nothing (`RunCloser`: an abort
/// is never stopped by the rules).
typedef ClosingEmptyValues = List<EmptyCellValue> Function(
  RunAtClosing run,
  List<CellRow> cellsAtRunDate,
  List<CellTypeRow> cellTypes,
);

/// What a run holds now, read in one read transaction
/// ([LocalDatabase.runSnapshot]): what the closing reads ([atClosing]: the
/// run with its frozen copies, its answers, its values with the cells they
/// are about, the cells of its unit, removed ones included), and the cells
/// of its unit installed at the date of the run ([cellsAtRunDate]), so that
/// the screen of a run judges it, and says what is missing, on one state of
/// the file, with the same input as the closing.
@immutable
class RunSnapshot {
  /// Built by the database layer; the list is copied.
  RunSnapshot({required this.atClosing, required List<CellRow> cellsAtRunDate})
    : cellsAtRunDate = List.unmodifiable(cellsAtRunDate);

  /// The run as the closing reads it: give it to `judgementInputOf` and
  /// `completionInputOf` (lib/data/repositories/run_closer.dart).
  final RunAtClosing atClosing;

  /// The cells of the unit installed at the date of the run, as
  /// [LocalDatabase.cellsInstalledAt] gives them: by position, then oldest
  /// first, several at one position when the file holds them (present
  /// behaviour, not decided: questions R2 and R8 of
  /// docs/step-7/questions-for-arnaud.md).
  final List<CellRow> cellsAtRunDate;

  /// The run.
  RunRow get run => atClosing.run;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunSnapshot &&
          other.atClosing == atClosing &&
          listEquals(other.cellsAtRunDate, cellsAtRunDate);

  @override
  int get hashCode => Object.hash(atClosing, Object.hashAll(cellsAtRunDate));
}

/// One run as a list of the runs shows it, read without its frozen copies
/// ([LocalDatabase.runSummariesOf]): its date, its list, its outcome, and
/// how many warnings it has recorded at each level.
@immutable
class RunSummary {
  /// Built by the database layer.
  const RunSummary({
    required this.id,
    required this.unitId,
    required this.definitionId,
    required this.definitionKey,
    required this.status,
    required this.date,
    required this.time,
    required this.origin,
    required this.infoCount,
    required this.warningCount,
    required this.criticalCount,
  });

  /// The run.
  final int id;

  /// Its unit.
  final int unitId;

  /// Its definition (the title of its list is in the definition, or in the
  /// frozen copy of the run, which this summary does not read).
  final int definitionId;

  /// The key of its list, copied when it started.
  final String definitionKey;

  /// In progress, completed or aborted.
  final RunStatus status;

  /// Its date.
  final CalendarDate date;

  /// Its time of day, if known.
  final ClockTime? time;

  /// How it was entered.
  final RunOrigin origin;

  /// The recorded warnings of the level info.
  final int infoCount;

  /// The recorded warnings of the level warning.
  final int warningCount;

  /// The recorded warnings of the level critical.
  final int criticalCount;

  /// The recorded warnings of [level].
  int countOf(WarningLevel level) => switch (level) {
    WarningLevel.info => infoCount,
    WarningLevel.warning => warningCount,
    WarningLevel.critical => criticalCount,
  };

  List<Object?> get _fields => [
    id,
    unitId,
    definitionId,
    definitionKey,
    status,
    date,
    time,
    origin,
    infoCount,
    warningCount,
    criticalCount,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RunSummary && listEquals(other._fields, _fields);

  @override
  int get hashCode => Object.hashAll(_fields);

  @override
  String toString() =>
      'RunSummary($id, ${status.storageName}, ${date.format()}, '
      '$definitionKey, $infoCount/$warningCount/$criticalCount)';
}
