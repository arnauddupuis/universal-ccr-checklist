// The fakes of test/support behave as the repositories do where a screen
// can tell (decision D51 (h); review of the frame of task G, S3 and R5):
// the editor of the levels says that a level is gone with the typed
// exception, its change signal gives the changes of the levels only, and a
// read of the units is not counted among the writes. Engineering of the
// tests; no requirement of REQUIREMENTS.md is proven here. Every value is a
// TEST FIXTURE.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';

import 'fake_repositories.dart';

void main() {
  test('a level that is not there is a DiverRowGoneException of a level, as '
      'the editor of the levels throws it', () async {
    await expectLater(
      FakeLevelEditor().level(99),
      throwsA(const DiverRowGoneException(DiverRowKind.level, 99)),
    );
  });

  test('the change signal of the editor of the levels gives the changes of '
      'the levels only', () async {
    final editor = FakeLevelEditor();
    final seen = <DataChange>[];
    final subscription = editor.changes().listen(seen.add);
    editor.emit(DataChange({DataArea.units}));
    editor.emit(DataChange({DataArea.cells, DataArea.levels}));
    editor.emit(DataChange({DataArea.settings}));
    await pumpEventQueue();
    expect(seen.map((c) => c.areas), [
      {DataArea.cells, DataArea.levels},
    ]);
    await subscription.cancel();
  });

  test('the count of the recorded checklists before a date is a read: it is '
      'not among the writes, and it fails as a read does', () async {
    final units = FakeUnitsRepository()..recordedBefore = 2;
    expect(
      await units.recordedChecklistsBefore(1, CalendarDate(2026, 1, 1)),
      2,
    );
    expect(units.calls, isEmpty);
    expect(units.reads, 1);
    units.writeFailure = StateError('fixture');
    expect(
      await units.recordedChecklistsBefore(1, CalendarDate(2026, 1, 1)),
      2,
    );
    units.readFailure = StateError('fixture');
    await expectLater(
      units.recordedChecklistsBefore(1, CalendarDate(2026, 1, 1)),
      throwsStateError,
    );
  });
}
