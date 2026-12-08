import '../../data/repositories/runs_repository.dart';

/// How the run screen reaches the runs repository: a function that gives
/// it once the data of the application is open, and throws an
/// `ApplicationDataException` when it cannot be opened. The route gives
/// `DiverData.runs` (lib/startup/application_data.dart); a test gives its
/// own.
typedef RunsSource = Future<RunsRepository> Function();
