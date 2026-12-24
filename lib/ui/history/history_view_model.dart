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

import '../../core/log/app_log.dart';
import '../../data/repositories/runs_repository.dart';
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';

/// What the list of the past checklists of a unit shows: its runs as the
/// runs repository gives them, newest first, and whether the unit is one
/// that Arnaud has not validated yet.
final class HistoryList {
  /// The [entries] of a unit, with the draft notice when
  /// [showsDraftNotice].
  HistoryList({
    required List<RunHistoryEntry> entries,
    required this.showsDraftNotice,
  }) : entries = List.unmodifiable(entries);

  /// The runs of the unit, in the order of the repository (newest first:
  /// `RunsRepository.summaries`), the one in progress among them; the
  /// screen keeps that order.
  final List<RunHistoryEntry> entries;

  /// Whether the screen shows the notice of a unit that Arnaud has not
  /// validated yet (text TX8; his answer to Q7 (d): "the past checklists of
  /// that unit, in the list and when one is opened"), as the screen of the
  /// unit says it (`UnitSummary.showsDraftNotice`).
  final bool showsDraftNotice;
}

/// The view model of the list of the past checklists of ONE unit
/// ([HistoryScreen]): it reads `RunsRepository.summaries` and the draft
/// notice of the unit, again on each change of the runs (a run started,
/// completed, aborted or cancelled, or its date changed), never on a field
/// saved in a run in progress (`DataArea.runContent`: a list of runs does
/// not listen to it, `RunsRepository.changes`), and again on a new day. A
/// null from the repository is the unit gone: the base then reads nothing
/// more (decisions D48 (d), D53 (h)).
///
/// It writes nothing.
class HistoryViewModel extends RowReadingViewModel<HistoryList?> {
  /// The list of the unit [unitId] of [diver].
  HistoryViewModel({
    required this.diver,
    required this.unitId,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The unit.
  final int unitId;

  @override
  String get readFailure => 'The past checklists of a unit could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.runs()).changes();

  @override
  bool concerns(DataChange change) => change.areas.contains(DataArea.runs);

  @override
  Future<HistoryList?> read(CalendarDate today) async {
    final entries = await (await diver.runs()).summaries(unitId);
    if (entries == null) return null;
    return HistoryList(
      entries: entries,
      showsDraftNotice: await _showsDraftNotice(today),
    );
  }

  /// Whether the unit shows the notice of a draft. A unit that the units
  /// repository no longer reads, or cannot read, while the runs repository
  /// lists its runs, keeps the notice: a draft is never hidden for want of
  /// a read, and the list of the runs that could be read is still drawn
  /// (the review of task H, "Should" 5).
  Future<bool> _showsDraftNotice(CalendarDate today) async {
    try {
      final unit = await (await diver.units()).unit(unitId, today);
      return unit?.today.unit.showsDraftNotice ?? true;
    } on Object catch (error, stackTrace) {
      log.log(
        LogLevel.warning,
        'The unit of a list of past checklists could not be read',
        error: error,
        stackTrace: stackTrace,
      );
      return true;
    }
  }

  @override
  bool isGone(HistoryList? data) => data == null;
}
