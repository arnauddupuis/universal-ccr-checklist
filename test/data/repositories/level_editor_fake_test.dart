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

// A test of a screen gives the screen a fake of the editor of the levels,
// built from level_editor.dart alone, as a screen imports it (decision D45
// (d)): the interface holds no layer, and every value it gives is
// constructible from what the file exports. This file imports nothing of
// lib/data/db: if one of those types stopped being exported, it would not
// compile.
//
// Every value here is an invented TEST FIXTURE: none is a level of a real
// cell.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';

/// A fake editor: the levels it is given, and the calls it receives.
class _FakeEditor implements LevelEditor {
  _FakeEditor(this.views);

  final List<EditableLevel> views;
  final List<String> calls = [];
  final StreamController<DataChange> signal = StreamController.broadcast();

  @override
  Future<List<EditableLevel>> levels() async => views;

  @override
  Future<EditableLevel> level(int levelId) async =>
      views.where((v) => v.stored.id == levelId).firstOrNull ??
      (throw DiverRowGoneException(DiverRowKind.level, levelId));

  @override
  Future<ShippedLevelRow?> shippedOf(int levelId) async =>
      (await level(levelId)).shipped;

  @override
  Future<List<PartLimitToday>?> partLimitsOf(int levelId) async =>
      switch ((await level(levelId)).shipped?.limit) {
        PartLevel() => [
          PartBoundDecided(
            BoundLevel(
              level: WarningLevel.critical,
              side: LimitSide.low,
              numberRaisesLevel: false,
              value: ExactDecimal.parse('41'),
              unit: 'invented-unit',
            ),
          ),
          const PartLimitNotDecided('invented.Q1'),
          const PartLimitNotABound(),
        ],
        _ => null,
      };

  @override
  Future<void> editNumber(int levelId, ExactDecimal number) async {
    if (!(await level(levelId)).editable) {
      throw const DiverRefusedException(DiverRefusal.levelNotDecided);
    }
    calls.add('edit $levelId $number');
    signal.add(DataChange({DataArea.levels}));
  }

  @override
  Future<void> backToShipped(int levelId) async {
    calls.add('back $levelId');
    signal.add(DataChange({DataArea.levels}));
  }

  @override
  Stream<DataChange> changes() => signal.stream;
}

void main() {
  test(
    'a screen test builds the editor of the levels as a fake, with values '
    'it constructs from level_editor.dart alone (decision D45 (d))',
    () async {
      BoundLevel bound(String value) => BoundLevel(
        level: WarningLevel.warning,
        side: LimitSide.high,
        numberRaisesLevel: true,
        value: ExactDecimal.parse(value),
        unit: 'invented-unit',
      );
      final edited = EditableLevel(
        stored: CellTypeLevel(
          id: 1,
          levelKey: 'invented.LV1',
          scope: LevelScope.type,
          cellTypeId: 1,
          quantity: 'invented-quantity',
          limit: bound('6.5'),
          edited: true,
        ),
        shipped: ShippedLevelRow(
          levelKey: 'invented.LV1',
          scope: LevelScope.type,
          cellTypeKey: 'invented.CT1',
          quantity: 'invented-quantity',
          limit: bound('7'),
        ),
        edit: LevelEdit.applies,
      );
      const part = EditableLevel(
        stored: CellTypeLevel(
          id: 2,
          levelKey: 'invented.LV2',
          scope: LevelScope.all,
          quantity: 'invented-quantity',
          limit: PartLevel('invented.WP1'),
        ),
        shipped: ShippedLevelRow(
          levelKey: 'invented.LV2',
          scope: LevelScope.all,
          cellTypeKey: null,
          quantity: 'invented-quantity',
          limit: PartLevel('invented.WP1'),
        ),
        edit: LevelEdit.notEdited,
      );
      const undecidedType = EditableLevel(
        stored: CellTypeLevel(
          id: 3,
          levelKey: 'invented.LV3',
          scope: LevelScope.undecided,
          quantity: 'invented-quantity',
          limit: UndecidedLevel(),
        ),
        shipped: ShippedLevelRow(
          levelKey: 'invented.LV3',
          scope: LevelScope.undecided,
          cellTypeKey: null,
          quantity: 'invented-quantity',
          limit: UndecidedLevel(),
        ),
        edit: LevelEdit.notEdited,
      );
      final LevelEditor editor = _FakeEditor([edited, part, undecidedType]);
      final fake = editor as _FakeEditor;
      final got = <DataChange>[];
      final subscription = editor.changes().listen(got.add);
      addTearDown(subscription.cancel);

      expect(await editor.levels(), [edited, part, undecidedType]);
      expect(edited.editable, isTrue);
      expect(edited.diversNumber, ExactDecimal.parse('6.5'));
      expect(part.editable, isFalse);
      expect(undecidedType.editable, isFalse);
      expect(await editor.partLimitsOf(2), hasLength(3));
      expect(await editor.partLimitsOf(1), isNull);
      await editor.editNumber(1, ExactDecimal.parse('8'));
      await expectLater(
        editor.editNumber(3, ExactDecimal.parse('8')),
        throwsA(const DiverRefusedException(DiverRefusal.levelNotDecided)),
      );
      await editor.backToShipped(1);
      await expectLater(
        editor.level(9),
        throwsA(const DiverRowGoneException(DiverRowKind.level, 9)),
      );
      expect((await editor.shippedOf(1))!.cellTypeKey, 'invented.CT1');
      await pumpEventQueue();
      expect(fake.calls, ['edit 1 8', 'back 1']);
      expect(got, hasLength(2));
      await fake.signal.close();
    },
  );

  test('the values of the editor compare by value', () {
    final bound = BoundLevel(
      level: WarningLevel.info,
      side: LimitSide.low,
      numberRaisesLevel: false,
      value: ExactDecimal.parse('1'),
      unit: 'invented-unit',
    );
    expect(PartBoundDecided(bound), PartBoundDecided(bound));
    expect(PartBoundDecided(bound).hashCode, PartBoundDecided(bound).hashCode);
    expect(PartBoundDecided(bound), isNot(const PartLimitNotABound()));
    expect(
      const PartLimitNotDecided('invented.Q1'),
      isNot(const PartLimitNotDecided('invented.Q2')),
    );
    expect(
      const PartLimitNotDecided('invented.Q1').hashCode,
      const PartLimitNotDecided('invented.Q1').hashCode,
    );
    expect(
      const PartLimitNotABound().hashCode,
      const PartLimitNotABound().hashCode,
    );
    for (final value in [
      PartBoundDecided(bound),
      const PartLimitNotDecided('invented.Q1'),
      const PartLimitNotABound(),
    ]) {
      expect(value.toString(), isNotEmpty);
    }
    const level = EditableLevel(
      stored: CellTypeLevel(
        id: 1,
        levelKey: 'invented.LV1',
        scope: LevelScope.all,
        quantity: 'invented-quantity',
        limit: UndecidedLevel(),
      ),
      shipped: null,
      edit: LevelEdit.setAside,
    );
    expect(level.editable, isFalse);
    expect(level.diversNumber, isNull);
    expect(level.hashCode, level.hashCode);
    expect(level.toString(), contains('invented.LV1'));
    expect(
      level,
      isNot(
        const EditableLevel(
          stored: CellTypeLevel(
            id: 1,
            levelKey: 'invented.LV1',
            scope: LevelScope.all,
            quantity: 'invented-quantity',
            limit: UndecidedLevel(),
          ),
          shipped: null,
          edit: LevelEdit.notEdited,
        ),
      ),
    );
  });
}
