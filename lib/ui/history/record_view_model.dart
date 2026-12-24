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

import '../../data/repositories/runs_repository.dart';
import '../../startup/application_data.dart';
import '../common/reading_view_model.dart';

/// The view model of the record of ONE past run ([RecordScreen]): it reads
/// `RunsRepository.record`, again on each change of the runs (a record never
/// changes, but a run still in progress when the screen opened may be
/// closed meanwhile), and again on a new day. [RunGone] is the run gone:
/// the base then reads nothing more (decision D48 (d): the number of a
/// cancelled run is given again to the next run, which must never be shown
/// in its place).
///
/// It writes nothing: a record is immutable (REQUIREMENTS.md, "Checklists":
/// "Once a checklist is marked completed it is immutable"; "An aborted
/// checklist is kept in the history and is immutable like a completed
/// one").
class RecordViewModel extends RowReadingViewModel<RecordRead> {
  /// The record of the run [runId] of [diver].
  RecordViewModel({
    required this.diver,
    required this.runId,
    required super.day,
    required super.log,
  });

  /// The diver's data.
  final DiverData diver;

  /// The run.
  final int runId;

  @override
  String get readFailure => 'The record of a checklist could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await diver.runs()).changes();

  @override
  bool concerns(DataChange change) => change.areas.contains(DataArea.runs);

  @override
  Future<RecordRead> read(CalendarDate today) async =>
      (await diver.runs()).record(runId);

  @override
  bool isGone(RecordRead data) => data is RunGone;
}
