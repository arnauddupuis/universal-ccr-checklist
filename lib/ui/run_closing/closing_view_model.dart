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
import '../common/reading_view_model.dart';
import '../run/run_write_queue.dart' show RunsSource;

/// The view model of a closing screen of ONE run (the final confirmation,
/// the screen after a completion): it reads the run through the runs
/// repository at the start, again on each change of the runs, of the
/// fields of a run, of the settings and of the cells (the same changes as
/// the run screen: `RunsRepository.changes`), and again on a new day. A run
/// cancelled meanwhile, or never there, is gone: the screen says so and
/// reads it no more, also when a new run later takes its number (decision
/// D48 (d)).
class ClosingRunViewModel extends RowReadingViewModel<RunRead> {
  /// The run [runId], read through [runs].
  ClosingRunViewModel({
    required this.runs,
    required this.runId,
    required super.day,
    required super.log,
  });

  /// The runs repository.
  final RunsSource runs;

  /// The run.
  final int runId;

  @override
  String get readFailure => 'A checklist could not be read for its closing';

  @override
  Future<Stream<DataChange>> changes() async => (await runs()).changes();

  @override
  bool concerns(DataChange change) => change.areas.any(
    const {
      DataArea.runs,
      DataArea.runContent,
      DataArea.settings,
      DataArea.cells,
    }.contains,
  );

  @override
  Future<RunRead> read(CalendarDate today) async => (await runs()).run(runId);

  @override
  bool isGone(RunRead data) => data is RunGone;
}
