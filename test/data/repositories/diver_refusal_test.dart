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

// The refusals of the repositories of the diver's data: one typed value for
// each refusal of the layer that a write of theirs can meet, and none for
// the others (decision D43 (m)).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_refusal.dart';

void main() {
  test('every refusal of the layer is placed: the eight that the writes of '
      'units, cells and settings meet and the two of the editor of the '
      'levels (decision D45 (e)), each to its own value, and the one that '
      'belongs to the scheduler to none', () {
    const expected = {
      Refusal.runInProgress: DiverRefusal.runInProgress,
      Refusal.valuesPointToCell: DiverRefusal.valuesPointToCell,
      Refusal.recordedRuns: DiverRefusal.recordedRuns,
      Refusal.archivedUnit: DiverRefusal.archivedUnit,
      Refusal.secondInstalledCell: DiverRefusal.secondInstalledCell,
      Refusal.cellBeyondCount: DiverRefusal.cellBeyondCount,
      Refusal.removalBeforeInstallation: DiverRefusal.removalBeforeInstallation,
      Refusal.cellsOverlap: DiverRefusal.cellsOverlap,
      Refusal.notShipped: DiverRefusal.levelNotShipped,
      Refusal.shownAlready: null,
      Refusal.levelNotDecided: DiverRefusal.levelNotDecided,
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

  test('a row that is gone reaches the screen as a typed exception, which '
      'is not an Error and says which kind of row (decision D45 (f)): what '
      'the layer throws for a row that is not there, once the row is read '
      'as gone; every other error, and those two while the row is there, '
      'pass as they are', () async {
    Future<bool> gone() async => false;
    Future<bool> there() async => true;
    const foreignKey = ConstraintViolationException(
      ConstraintKind.foreignKey,
      'fixture',
    );
    const unitGone = DiverRowGoneException(DiverRowKind.unit, 7);
    for (final thrown in <Object>[StateError('fixture'), foreignKey]) {
      await expectLater(
        withRowOf<void>(DiverRowKind.unit, 7, gone, () async => throw thrown),
        throwsA(unitGone),
        reason: '$thrown',
      );
      await expectLater(
        withRowOf<void>(DiverRowKind.unit, 7, there, () async => throw thrown),
        throwsA(same(thrown)),
        reason: '$thrown',
      );
    }
    for (final thrown in <Object>[
      const ConstraintViolationException(ConstraintKind.check, 'fixture'),
      const DiverRefusedException(DiverRefusal.runInProgress),
      ArgumentError('fixture'),
    ]) {
      await expectLater(
        withRowOf<void>(DiverRowKind.cell, 7, gone, () async => throw thrown),
        throwsA(same(thrown)),
        reason: '$thrown',
      );
    }
    expect(await withRowOf(DiverRowKind.cell, 7, gone, () async => 3), 3);
    expect(unitGone, isA<Exception>());
    expect(unitGone, isNot(isA<Error>()));
    expect(unitGone.toString(), 'DiverRowGoneException(unit 7)');
    expect(unitGone, const DiverRowGoneException(DiverRowKind.unit, 7));
    expect(unitGone, isNot(const DiverRowGoneException(DiverRowKind.cell, 7)));
    expect(unitGone, isNot(const DiverRowGoneException(DiverRowKind.unit, 8)));
    expect(
      unitGone.hashCode,
      const DiverRowGoneException(DiverRowKind.unit, 7).hashCode,
    );
  });
}
