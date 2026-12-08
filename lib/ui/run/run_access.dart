import '../../data/repositories/runs_repository.dart';
import '../../startup/application_data.dart';

/// How the run screen reaches the runs repository: a function that gives
/// it once the data of the application is open, and throws an
/// `ApplicationDataException` when it cannot be opened (as
/// `DiverData.units()` does).
typedef RunsSource = Future<RunsRepository> Function();

/// The data of the application that gives the runs repository.
///
/// The runs repository of task R reaches the screens through
/// `DiverData.runs()`, which task R adds in the same wave as this screen;
/// until the two meet (wave 3, task G), the screen asks the data for this
/// interface, which the data of the tests implements. Task G replaces
/// [runsSourceOf] by `data.runs` and deletes this interface.
abstract interface class RunsData {
  /// The runs repository, once the data is open.
  Future<RunsRepository> runs();
}

/// The runs repository of [data]: its own when it gives one; otherwise a
/// source that fails, so that the screen says that the checklist could not
/// be read, never shows an empty one.
RunsSource runsSourceOf(DiverData data) => switch (data) {
  final RunsData runs => runs.runs,
  _ => () async => throw const RunsNotReachable(),
};

/// The data of the application gives no runs repository yet (see
/// [RunsData]).
final class RunsNotReachable implements Exception {
  /// Not reachable.
  const RunsNotReachable();

  @override
  String toString() => 'RunsNotReachable';
}
