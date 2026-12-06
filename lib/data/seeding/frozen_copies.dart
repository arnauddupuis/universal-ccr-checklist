/// What a run freezes when it starts, beside the body of its definition,
/// and how a run is read back from its own row (docs/step-7/seeding.md,
/// "What a run freezes").
///
/// The plan, "Technical choices", Immutability: "each run stores ... a
/// frozen copy of the checklist and limits it was run with", because "A
/// later edit of a checklist or of a cell-type level must not change what a
/// past record shows." The body of a definition is a model file, which the
/// strict decoder reads only with the cell types file and the application
/// texts file it names: a run freezes both, so that its row alone decodes.
///
/// Pure Dart: no Flutter import.
library;

import '../db/local_database.dart' as db;
import '../format/cross_file_check.dart';
import '../format/format_encoder.dart';
import '../format/format_error.dart';
import '../format/format_model.dart';
import '../format/format_values.dart';
import '../format/model_decoder.dart';
import '../format/shared_decoders.dart';
import 'shipped_content.dart';

/// The frozen copies of the two shared files that a run takes when it
/// starts (`NewRun.cellTypesJson`, `NewRun.appTextsJson`).
class FrozenCopies {
  /// The two texts.
  const FrozenCopies({required this.cellTypesJson, required this.appTextsJson});

  /// The cell types file as it applies when the run starts: the shipped
  /// file, with each level that the user edited in place of the shipped
  /// one, marked as edited (its source is `user` alone).
  final String cellTypesJson;

  /// The application texts file, as shipped.
  final String appTextsJson;
}

/// The copies a run takes when it starts, from the shipped [content] and the
/// [stored] levels of the database: a level that the user edited, and that
/// the application still ships, is the user's. A level the user edited that
/// the application no longer ships is not in the file, as the shipped
/// levels are not.
FrozenCopies frozenCopiesOf(
  ShippedContent content,
  List<db.CellTypeLevel> stored,
) {
  final edits = {
    for (final level in stored)
      if (level.edited && !level.retired) level.levelKey: level.limit,
  };
  final shipped = content.cellTypes;
  final applied = CellTypesFile(
    defaultLanguage: shipped.defaultLanguage,
    sheet: shipped.sheet,
    version: shipped.version,
    cellTypes: shipped.cellTypes,
    levels: [
      for (final level in shipped.levels)
        switch (edits[level.id]) {
          null => level,
          final edit => CellLevel(
            id: level.id,
            cellType: level.cellType,
            quantity: level.quantity,
            limit: _editedLimit(edit),
            questions: level.questions,
          ),
        },
    ],
    definitions: shipped.definitions,
    generalRules: shipped.generalRules,
  );
  return FrozenCopies(
    cellTypesJson: formatJsonText(encodeCellTypesFile(applied)),
    appTextsJson: content.appTextsText,
  );
}

/// The limit of the file for a level that the user edited: its source is
/// the user, and only the user (docs/step-7/checklist-format.md: "`user`:
/// written or changed by the user").
Limit _editedLimit(db.LevelLimit edit) {
  const sources = [SourceRef(SourceKind.user)];
  return switch (edit) {
    db.BoundLevel() => BoundLimit(
      level: Known(_level(edit.level)),
      side: Known(switch (edit.side) {
        db.LimitSide.low => LimitSide.low,
        db.LimitSide.high => LimitSide.high,
      }),
      numberRaises: Known(edit.numberRaisesLevel),
      number: Known(edit.value),
      unit: Known(_unit(edit.unit)),
      sources: sources,
    ),
    db.ToleranceLevel() => ToleranceLimit(
      level: Known(_level(edit.level)),
      centre: Known(edit.centre),
      distance: Known(edit.distance),
      distanceRaises: Known(edit.distanceRaisesLevel),
      unit: Known(_unit(edit.unit)),
      sources: sources,
    ),
    // The database refuses an edit that is not a bound or a tolerance.
    db.PartLevel() || db.UndecidedLevel() => throw StateError(
      'an edited level is a bound or a tolerance',
    ),
  };
}

WarningLevel _level(db.WarningLevel level) => switch (level) {
  db.WarningLevel.info => WarningLevel.info,
  db.WarningLevel.warning => WarningLevel.warning,
  db.WarningLevel.critical => WarningLevel.critical,
};

FormatUnit _unit(String unit) => FormatUnit.values.firstWhere(
  (u) => u.wire == unit,
  orElse: () => throw StateError('a unit the file format does not know'),
);

/// A run read from its own row: its checklist, through the one entry point
/// of a model file, with the cell types file and the application texts file
/// it froze.
class FrozenRun {
  /// The three files and the list of the run.
  const FrozenRun({
    required this.model,
    required this.list,
    required this.cellTypes,
    required this.appTexts,
  });

  /// The model file of its checklist, as it started with it.
  final LoadedModelFile model;

  /// Its list in [model].
  final ChecklistList list;

  /// The cell types file it was judged with.
  final CellTypesFile cellTypes;

  /// The application texts file it showed.
  final AppTextsFile appTexts;
}

/// A run whose row cannot be read back: one of its frozen copies is refused
/// by the decoder, or its list is not in its copy.
final class FrozenRunException implements Exception {
  /// The run [runId], with the first errors of the decoder.
  FrozenRunException(this.runId, List<FormatError> errors)
    : errors = List.unmodifiable(errors.take(keptErrors));

  /// The run.
  final int runId;

  /// The first errors.
  final List<FormatError> errors;

  @override
  String toString() =>
      'FrozenRunException(run $runId: '
      '${errors.map((e) => '${e.path} ${e.id.name}').join('; ')})';
}

/// The run [run] read from its own row alone, whatever the database holds
/// today: throws a [FrozenRunException] when it cannot be read.
FrozenRun decodeFrozenRun(db.RunRow run) {
  final cellTypes = decodeCellTypesFileText(run.cellTypesJson);
  final appTexts = decodeAppTextsFileText(run.appTextsJson);
  if (cellTypes.file == null || appTexts.file == null) {
    throw FrozenRunException(run.id, [...cellTypes.errors, ...appTexts.errors]);
  }
  final references = checkCellTypesReferences(
    cellTypes.file!,
    appTexts: appTexts.file!,
  );
  if (references.isNotEmpty) throw FrozenRunException(run.id, references);
  final model = decodeModelFileText(
    run.definitionJson,
    origin: switch (run.definitionOrigin) {
      db.Origin.shipped => ChecklistOrigin.shipped,
      db.Origin.created => ChecklistOrigin.created,
      db.Origin.imported => ChecklistOrigin.imported,
    },
    cellTypes: cellTypes.file!,
    appTexts: appTexts.file!,
  );
  final loaded = model.file;
  if (loaded == null) throw FrozenRunException(run.id, model.errors);
  final list = loaded.file.lists
      .where((l) => l.id == run.definitionKey)
      .firstOrNull;
  if (list == null) throw FrozenRunException(run.id, const []);
  return FrozenRun(
    model: loaded,
    list: list,
    cellTypes: cellTypes.file!,
    appTexts: appTexts.file!,
  );
}
