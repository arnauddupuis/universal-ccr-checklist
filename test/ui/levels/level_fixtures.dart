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

// Test fixtures for the editor of the levels (task H): INVENTED levels in
// every state that the editor gives, built with the types that the editor
// exports. No number, key or name here is a value of the domain: the keys
// say "fixture", and the numbers are chosen so that no shipped level has
// them. A test of a value that the application ships reads it from the
// shipped files instead (levels_shipped_test.dart).
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind;
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/level_editor.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CellTypeChoice;

import '../../support/app_fixtures.dart';

/// TEST FIXTURE: the key of an invented cell type with a name.
const String fixtureTypeA = 'fixture.CT-a';

/// TEST FIXTURE: the key of an invented cell type whose name is undecided.
const String fixtureTypeB = 'fixture.CT-b';

/// TEST FIXTURE: the name of [fixtureTypeA].
const String fixtureTypeAName = 'Fixture type with a name';

/// TEST FIXTURE: an invented number.
ExactDecimal fx(String text) => ExactDecimal.parse(text);

/// TEST FIXTURE: an invented bound.
BoundLevel fixtureBound(
  WarningLevel level,
  LimitSide side,
  String number,
  String unit, {
  bool raises = false,
}) => BoundLevel(
  level: level,
  side: side,
  numberRaisesLevel: raises,
  value: fx(number),
  unit: unit,
);

/// TEST FIXTURE: one invented level, [stored] as the database holds it and
/// [shipped] as the application ships it.
EditableLevel fixtureLevel({
  required int id,
  required String quantity,
  required LevelLimit shipped,
  LevelLimit? stored,
  LevelScope scope = LevelScope.type,
  String? typeKey = fixtureTypeA,
  int? storedTypeId = 1,
  LevelEdit edit = LevelEdit.notEdited,
}) => EditableLevel(
  stored: CellTypeLevel(
    id: id,
    levelKey: 'fixture.LV$id',
    scope: scope,
    cellTypeId: scope == LevelScope.type ? storedTypeId : null,
    quantity: quantity,
    limit: stored ?? shipped,
    edited: edit != LevelEdit.notEdited,
  ),
  shipped: ShippedLevelRow(
    levelKey: 'fixture.LV$id',
    scope: scope,
    cellTypeKey: scope == LevelScope.type ? typeKey : null,
    quantity: quantity,
    limit: shipped,
  ),
  edit: edit,
);

/// TEST FIXTURE: the two invented cell types that the units offer.
List<CellTypeChoice> fixtureCellTypes() => [
  CellTypeChoice(
    id: 1,
    typeKey: fixtureTypeA,
    name: Known(LocalizedText({'en': fixtureTypeAName})),
    kind: const Known(CellKind.galvanic),
  ),
  const CellTypeChoice(
    id: 2,
    typeKey: fixtureTypeB,
    name: Undecided('fixture.Q1'),
    kind: Known(CellKind.solidState),
  ),
];

/// TEST FIXTURE: the levels in every state, in the order of an invented
/// file: by cell type (A, then B), then every cell type, then a cell type
/// left undecided.
///
/// 1. A, age from installation, notEdited, editable (7 months).
/// 2. A, millivolts in air, the diver's 8.5 applies (shipped 8.25 mV).
/// 3. A, millivolts in oxygen, the diver's 31 set aside (shipped 33 mV).
/// 4. A, a tolerance (no shipped level is one): not editable.
/// 5. A by its shipped place, edited when it was a level of B: set aside.
/// 6. B, age from manufacture, undecided.
/// 7. B, age from installation, the diver's 4 years set aside; the sheet
///    now leaves it undecided.
/// 8. Every cell type, the limit of a part (the linearity).
/// 9. A cell type left undecided: a bound that cannot be changed.
List<EditableLevel> fixtureLevels() => [
  fixtureLevel(
    id: 1,
    quantity: 'ageFromInstallation',
    shipped: fixtureBound(
      WarningLevel.warning,
      LimitSide.high,
      '7',
      'months',
      raises: true,
    ),
  ),
  fixtureLevel(
    id: 2,
    quantity: 'millivoltsInAir',
    shipped: fixtureBound(WarningLevel.critical, LimitSide.low, '8.25', 'mV'),
    stored: fixtureBound(WarningLevel.critical, LimitSide.low, '8.5', 'mV'),
    edit: LevelEdit.applies,
  ),
  fixtureLevel(
    id: 3,
    quantity: 'millivoltsInOxygen',
    shipped: fixtureBound(WarningLevel.info, LimitSide.low, '33', 'mV'),
    stored: fixtureBound(WarningLevel.info, LimitSide.low, '31', 'mV'),
    edit: LevelEdit.setAside,
  ),
  fixtureLevel(
    id: 4,
    quantity: 'millivoltsInAir',
    shipped: ToleranceLevel(
      level: WarningLevel.warning,
      centre: fx('11'),
      distance: fx('1.5'),
      distanceRaisesLevel: false,
      unit: 'mV',
    ),
  ),
  fixtureLevel(
    id: 5,
    quantity: 'ageFromManufacture',
    shipped: fixtureBound(
      WarningLevel.info,
      LimitSide.high,
      '13',
      'months',
      raises: true,
    ),
    stored: fixtureBound(
      WarningLevel.info,
      LimitSide.high,
      '14',
      'months',
      raises: true,
    ),
    storedTypeId: 2,
    edit: LevelEdit.setAside,
  ),
  fixtureLevel(
    id: 6,
    quantity: 'ageFromManufacture',
    typeKey: fixtureTypeB,
    storedTypeId: 2,
    shipped: const UndecidedLevel(),
  ),
  fixtureLevel(
    id: 7,
    quantity: 'ageFromInstallation',
    typeKey: fixtureTypeB,
    storedTypeId: 2,
    shipped: const UndecidedLevel(),
    stored: fixtureBound(
      WarningLevel.warning,
      LimitSide.high,
      '4',
      'years',
      raises: true,
    ),
    edit: LevelEdit.setAside,
  ),
  fixtureLevel(
    id: 8,
    quantity: 'linearity',
    scope: LevelScope.all,
    typeKey: null,
    shipped: const PartLevel('fixture.WP1'),
  ),
  fixtureLevel(
    id: 9,
    quantity: 'millivoltsInAir',
    scope: LevelScope.undecided,
    typeKey: null,
    shipped: fixtureBound(WarningLevel.info, LimitSide.low, '9.75', 'mV'),
  ),
];

/// TEST FIXTURE: the limits of the part of level 8: one decided bound, one
/// left open.
List<PartLimitToday> fixturePartLimits() => [
  PartBoundDecided(
    fixtureBound(WarningLevel.critical, LimitSide.low, '61', '%'),
  ),
  const PartLimitNotDecided('fixture.Q9'),
];

/// TEST FIXTURE: an editor that gives [fixtureLevels], and units that offer
/// [fixtureCellTypes].
FixedApplicationData fixtureLevelsData() {
  final editor = FakeLevelEditor()
    ..all = fixtureLevels()
    ..partLimits = {8: fixturePartLimits()};
  final units = FakeUnitsRepository()..cellTypes = fixtureCellTypes();
  return FixedApplicationData(units: units, levelEditor: editor);
}
