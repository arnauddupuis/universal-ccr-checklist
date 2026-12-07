import '../../startup/application_data.dart';

/// The one way the screens delete a unit or a cell (decision D45 (o)): the
/// deletion goes through here, never through `UnitsRepository.deleteUnit`
/// or `deleteCell` called by a screen.
///
/// Today the implementation calls the repository ([RepositoryDeletions]).
/// Wave 4 gives in its place an implementation that deletes THROUGH the
/// scheduler of the cell reminders, so that the reminders of what is
/// deleted are cancelled once the deletion is kept:
/// `scheduler.deleteUnit(unitId, () async => (await diver.units()).deleteUnit(unitId))`,
/// and the same with `deleteCell`. The screens do not change.
///
/// A call throws what the repository throws: `DiverRefusedException` (a
/// checklist in progress, recorded checklists, recorded values that point
/// to the cell), `DiverRowGoneException`, `ApplicationDataException`, or a
/// failure of the database. A screen calls it inside `runWrite`.
abstract interface class DiverDeletions {
  /// Deletes the unit [unitId] with its cells (`UnitsRepository.deleteUnit`).
  Future<void> deleteUnit(int unitId);

  /// Deletes the cell [cellId], entered by mistake
  /// (`UnitsRepository.deleteCell`).
  Future<void> deleteCell(int cellId);
}

/// The deletions of today: straight to the repository of the units of
/// [diver]. Nothing is cancelled: the scheduler of the cell reminders is
/// not wired yet (wave 4).
final class RepositoryDeletions implements DiverDeletions {
  /// The deletions of [diver].
  const RepositoryDeletions(this._diver);

  final DiverData _diver;

  @override
  Future<void> deleteUnit(int unitId) async =>
      (await _diver.units()).deleteUnit(unitId);

  @override
  Future<void> deleteCell(int cellId) async =>
      (await _diver.units()).deleteCell(cellId);
}
