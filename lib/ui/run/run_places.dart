/// Where a checklist was left: the row the diver changed last, so that the
/// screen of the run reopens there (REQUIREMENTS.md, "When a checklist is
/// reopened after a long pause, [...] it reopens where it was left"; rule
/// R3.8 of docs/step-5/research/uiux.md). A place of the screen, not a
/// value of the checklist: it is never kept in the data of the run (map of
/// M5, C.2, item 9).
abstract interface class RunPlaces {
  /// The key of the row of the run [runId] that the diver changed last, or
  /// null when none is known. Never throws.
  Future<String?> lastChanged(int runId);

  /// Keeps [rowKey] as the row of the run [runId] changed last. Never
  /// throws: a place that cannot be kept only makes the screen open at the
  /// first step not answered.
  Future<void> keep(int runId, String rowKey);
}

/// [RunPlaces] in the memory of the process: the place is found again when
/// the diver leaves the screen and comes back, not after the application
/// was stopped (the screen then opens at the first step not answered).
///
/// The settings store of the application has no key for it yet (its keys
/// are an enum of lib/data/settings, a file of the main session): the key
/// that keeps it across a stop is asked of the main session, and replaces
/// this class where the route builds the screen.
final class MemoryRunPlaces implements RunPlaces {
  /// No place kept.
  MemoryRunPlaces();

  /// The one store of the process, for the route of the run screen.
  static final MemoryRunPlaces ofProcess = MemoryRunPlaces();

  final Map<int, String> _rows = {};

  @override
  Future<String?> lastChanged(int runId) async => _rows[runId];

  @override
  Future<void> keep(int runId, String rowKey) async => _rows[runId] = rowKey;
}
