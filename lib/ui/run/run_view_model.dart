import '../../data/repositories/runs_repository.dart';
import '../common/reading_view_model.dart';
import 'run_access.dart';

/// The view model of the screen of ONE run: it reads the run through the
/// runs repository at the start, again on each change of the run, of the
/// fields of a run or of the settings (the Metric or Imperial setting
/// changes how a depth reads: `RunsRepository.changes`), and again on a
/// new day. A run cancelled meanwhile, or never there, is gone: the screen
/// says so and reads it no more, also when a new run later takes its
/// number (decision D48 (d)).
class RunViewModel extends RowReadingViewModel<RunRead> {
  /// The run [runId], read through [runs].
  RunViewModel({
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
  String get readFailure => 'A checklist could not be read';

  @override
  Future<Stream<DataChange>> changes() async => (await runs()).changes();

  @override
  bool concerns(DataChange change) => change.areas.any(
    const {DataArea.runs, DataArea.runContent, DataArea.settings}.contains,
  );

  @override
  Future<RunRead> read(CalendarDate today) async => (await runs()).run(runId);

  @override
  bool isGone(RunRead data) => data is RunGone;
}
