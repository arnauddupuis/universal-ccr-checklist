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

/// The one way the application starts a run (docs/step-7/seeding.md, "What
/// a run freezes").
///
/// Pure Dart: no Flutter import.
library;

import '../../core/dates/calendar_date.dart';
import '../../core/dates/clock_time.dart';
import '../db/local_database.dart';
import '../seeding/frozen_copies.dart';
import '../seeding/shipped_content.dart';

/// Starts a run of a list on a unit, with its frozen copies, so that it can
/// always be read from its own row (decision D30: "A closed run is readable
/// from its own row").
///
/// It builds the copies of the cell types file as it applies now and of the
/// application texts file from the shipped [content] and the levels and the
/// cell types of [database] (`frozenCopiesOf`, which decodes what it built),
/// starts the run, and reads the row back in the transaction that starts
/// it: when the row does not decode through the one entry point
/// (`decodeFrozenRun`), nothing of the run is kept. No other code of the application calls
/// `LocalDatabase.startRun` (a test reads the sources).
class RunStarter {
  /// Starts the runs of [database], with the shipped [content] of this
  /// start of the application.
  RunStarter({required this._database, required this._content});

  /// Where the run is written.
  final LocalDatabase _database;

  /// The shipped files, read and decoded at this start.
  final ShippedContent _content;

  /// Starts a run of the list [definitionId] on the unit [unitId], and
  /// returns its identifier. [startedAt], when given, is written as the
  /// moment the run was started (`NewRun.startedAt`): the instant [date]
  /// and [time] were taken from; otherwise the clock of the layer.
  ///
  /// Throws what `LocalDatabase.startRun` throws (among them a
  /// [ConstraintViolationException] of [ConstraintKind.retired] for a list
  /// that the installed application no longer ships); a
  /// [FrozenCopiesException] when the copies do not decode, and a
  /// [FrozenRunException] when the row of the run does not: in both cases
  /// nothing is written.
  Future<int> start({
    required int unitId,
    required int definitionId,
    required CalendarDate date,
    required RunOrigin origin,
    ClockTime? time,
    String? diverName,
    DateTime? startedAt,
  }) async {
    final copies = frozenCopiesOf(
      _content,
      await _database.currentLevels(),
      await _database.cellTypes(),
    );
    return _database.startRun(
      NewRun(
        unitId: unitId,
        definitionId: definitionId,
        date: date,
        time: time,
        origin: origin,
        diverName: diverName,
        startedAt: startedAt,
        cellTypesJson: copies.cellTypesJson,
        appTextsJson: copies.appTextsJson,
      ),
      check: decodeFrozenRun,
    );
  }
}
