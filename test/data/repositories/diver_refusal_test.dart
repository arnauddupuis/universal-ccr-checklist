// The refusals of the repositories of the diver's data: one typed value for
// each refusal of the layer that a write of theirs can meet, and none for
// the others (decision D43 (m)).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_refusal.dart';

void main() {
  test('every refusal of the layer is placed: the eight that the writes of '
      'units, cells and settings meet, each to its own value, and the three '
      'that belong to the editor of the levels and to the scheduler to '
      'none', () {
    const expected = {
      Refusal.runInProgress: DiverRefusal.runInProgress,
      Refusal.valuesPointToCell: DiverRefusal.valuesPointToCell,
      Refusal.recordedRuns: DiverRefusal.recordedRuns,
      Refusal.archivedUnit: DiverRefusal.archivedUnit,
      Refusal.secondInstalledCell: DiverRefusal.secondInstalledCell,
      Refusal.cellBeyondCount: DiverRefusal.cellBeyondCount,
      Refusal.removalBeforeInstallation: DiverRefusal.removalBeforeInstallation,
      Refusal.cellsOverlap: DiverRefusal.cellsOverlap,
      Refusal.notShipped: null,
      Refusal.shownAlready: null,
      Refusal.levelNotDecided: null,
    };
    expect(expected.keys.toSet(), Refusal.values.toSet());
    for (final refusal in Refusal.values) {
      expect(diverRefusalOf(refusal), expected[refusal], reason: refusal.name);
    }
    final placed = [for (final r in Refusal.values) ?diverRefusalOf(r)];
    expect(placed.toSet(), hasLength(placed.length));
  });

  test('a refusal of the layer reaches the screen typed; one that is not '
      'placed, and any other error, pass as they are', () async {
    for (final refusal in Refusal.values) {
      final placed = diverRefusalOf(refusal);
      final thrown = withDiverRefusals<void>(
        () async => throw RefusalException(refusal, 'fixture'),
      );
      await expectLater(
        thrown,
        placed == null
            ? throwsA(
                isA<RefusalException>().having(
                  (e) => e.refusal,
                  'refusal',
                  refusal,
                ),
              )
            : throwsA(DiverRefusedException(placed)),
        reason: refusal.name,
      );
    }
    await expectLater(
      withDiverRefusals<void>(() async => throw StateError('fixture')),
      throwsStateError,
    );
    expect(await withDiverRefusals(() async => 7), 7);
    const refused = DiverRefusedException(DiverRefusal.emptyName);
    expect(refused.toString(), 'DiverRefusedException(emptyName)');
    expect(refused.hashCode, DiverRefusal.emptyName.hashCode);
    expect(
      refused,
      isNot(const DiverRefusedException(DiverRefusal.cellsOverlap)),
    );
  });
}
