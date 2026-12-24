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

/// The seeding of the shipped content: what each key of the shipped files
/// becomes in the database (docs/step-7/seeding.md, "Each key of each file").
///
/// The seeding copies values; it holds none (gate 2 of the plan): every
/// number, level and text it writes comes from a shipped file.
///
/// Pure Dart: no Flutter import.
library;

import '../db/local_database.dart' as db;
import '../format/format_model.dart' as format;
import '../format/format_values.dart';
import 'shipped_content.dart';

/// The rows of [content], as `LocalDatabase.writeShippedContent` writes them.
db.ShippedContentRows shippedRowsOf(ShippedContent content) {
  final models = <db.ShippedModelRow>[];
  final definitions = <db.ShippedDefinitionRow>[];
  for (final shipped in content.models) {
    final file = shipped.loaded.file;
    final model = file.model;
    models.add(
      db.ShippedModelRow(
        modelKey: model.id,
        name: _inDefaultLanguage(model.name, file.defaultLanguage),
        cellCounts: {...?model.cellsAllowed.valueOrNull},
        hardwareOptions: {for (final o in model.options) o.id},
      ),
    );
    for (final list in file.lists) {
      definitions.add(
        db.ShippedDefinitionRow(
          modelKey: model.id,
          definitionKey: list.id,
          version: '${list.version}',
          kind: switch (list.kind.valueOrNull) {
            format.ListKind.checklist => db.DefinitionKind.checklist,
            format.ListKind.reminder => db.DefinitionKind.reminder,
            null => null,
          },
          bodyJson: shipped.text,
        ),
      );
    }
  }
  final cellTypes = content.cellTypes;
  return db.ShippedContentRows(
    models: models,
    definitions: definitions,
    cellTypes: [
      for (final t in cellTypes.cellTypes)
        db.ShippedCellTypeRow(
          typeKey: t.id,
          technology: switch (t.kind.valueOrNull) {
            format.CellKind.galvanic => db.CellTechnology.galvanic,
            format.CellKind.solidState => db.CellTechnology.solidState,
            null => null,
          },
        ),
    ],
    levels: [
      for (final l in cellTypes.levels)
        db.ShippedLevelRow(
          levelKey: l.id,
          scope: switch (l.cellType) {
            Known(value: null) => db.LevelScope.all,
            Known() => db.LevelScope.type,
            Undecided() => db.LevelScope.undecided,
          },
          cellTypeKey: l.cellType.valueOrNull,
          quantity: l.quantity.wire,
          limit: levelLimitOf(l.limit),
        ),
    ],
  );
}

/// The text of [text] in [language], or null when it is undecided.
String? _inDefaultLanguage(Decided<LocalizedText> text, String language) =>
    text.valueOrNull?.entries[language];

/// The limit of a level of the cell types file as the database stores it. A
/// bound or a tolerance of which any part is undecided is undecided as a
/// whole: no number of it is stored.
db.LevelLimit levelLimitOf(format.Limit limit) {
  switch (limit) {
    case format.BoundLimit(
      level: Known(value: final level),
      side: Known(value: final side),
      numberRaises: Known(value: final raises),
      number: Known(value: final number),
      unit: Known(value: final unit),
    ):
      return db.BoundLevel(
        level: _level(level),
        side: switch (side) {
          format.LimitSide.low => db.LimitSide.low,
          format.LimitSide.high => db.LimitSide.high,
        },
        numberRaisesLevel: raises,
        value: number,
        unit: unit.wire,
      );
    case format.ToleranceLimit(
      level: Known(value: final level),
      centre: Known(value: final centre),
      distance: Known(value: final distance),
      distanceRaises: Known(value: final raises),
      unit: Known(value: final unit),
    ):
      return db.ToleranceLevel(
        level: _level(level),
        centre: centre,
        distance: distance,
        distanceRaisesLevel: raises,
        unit: unit.wire,
      );
    case format.PartLimit(:final part):
      return db.PartLevel(part);
    case format.BoundLimit() ||
        format.ToleranceLimit() ||
        format.UndecidedLimit() ||
        format.NoLimit():
      // A level of the cell types file is a bound, a tolerance, the limit of
      // a part or undecided (the decoder refuses a level without limit); a
      // bound or a tolerance that is not decided in every part is undecided.
      return const db.UndecidedLevel();
  }
}

db.WarningLevel _level(format.WarningLevel level) => switch (level) {
  format.WarningLevel.info => db.WarningLevel.info,
  format.WarningLevel.warning => db.WarningLevel.warning,
  format.WarningLevel.critical => db.WarningLevel.critical,
};

/// Writes [content] over what [database] holds of shipped content, in one
/// transaction (`LocalDatabase.writeShippedContent`).
Future<db.ShippedWriteReport> seedShippedContent(
  db.LocalDatabase database,
  ShippedContent content,
) => database.writeShippedContent(shippedRowsOf(content));
