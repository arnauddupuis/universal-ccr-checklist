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

import 'dart:convert';

import '../db/local_database.dart' as db;
import '../format/cross_file_check.dart';
import '../format/format_encoder.dart';
import '../format/format_error.dart';
import '../format/format_model.dart';
import '../format/format_values.dart';
import '../format/json_duplicate_keys.dart';
import '../format/model_decoder.dart';
import '../format/shared_decoders.dart';
import 'seeding.dart' show levelLimitOf;
import 'shipped_content.dart';

/// The frozen copies of the two shared files that a run takes when it
/// starts (`NewRun.cellTypesJson`, `NewRun.appTextsJson`).
class FrozenCopies {
  /// The two texts.
  const FrozenCopies({required this.cellTypesJson, required this.appTextsJson});

  /// The cell types file as it applies when the run starts: the shipped
  /// file, with each level that the user edited in place of the shipped
  /// one while the edit is valid for it, marked as edited (its source is
  /// `user` alone).
  final String cellTypesJson;

  /// The application texts file, as shipped.
  final String appTextsJson;
}

/// The frozen copies that [frozenCopiesOf] built do not decode, or could
/// not be written in the checklist file format: a run must not start with
/// them, since it could never be read from its own row.
final class FrozenCopiesException implements Exception {
  /// The copies were refused with their first [errors].
  FrozenCopiesException(List<FormatError> errors)
    : errors = List.unmodifiable(errors.take(keptErrors)),
      notWritten = null;

  /// The copies could not be written in the checklist file format: the
  /// encoder refused what [frozenCopiesOf] gave it, for [notWritten].
  FrozenCopiesException.notWritten(String this.notWritten) : errors = const [];

  /// The first errors of the decoder.
  final List<FormatError> errors;

  /// Why the encoder refused the copies, or null when they were written and
  /// the decoder refused them ([errors]).
  final String? notWritten;

  @override
  String toString() =>
      'FrozenCopiesException('
      '${notWritten ?? errors.map((e) => '${e.path} ${e.id.name}').join('; ')})';
}

/// The levels of the shipped cell types file as they apply now, in its
/// order: each shipped level, or, when the user edited it and the edit is
/// valid for the level as shipped ([editApplies]), the user's limit marked
/// as edited (its source is `user` alone). [stored] are the levels of the
/// database; a retired one is no longer shipped and applies to nothing.
/// [cellTypes] are the cell types of the database, by which the cell type
/// of a stored level is named as the file names it.
///
/// This is the one place that says which edit applies: [frozenCopiesOf]
/// freezes these levels in a run, and a screen that shows the levels as they
/// judge a new run reads them here (docs/step-7/seeding.md, "Which read
/// judges a value").
List<CellLevel> appliedLevels(
  ShippedContent content,
  List<db.CellTypeLevel> stored,
  List<db.CellTypeRow> cellTypes,
) {
  final typeKeys = {for (final t in cellTypes) t.id: t.typeKey};
  final edits = {
    for (final level in stored)
      if (level.edited && !level.retired) level.levelKey: level,
  };
  return [
    for (final level in content.cellTypes.levels)
      switch (edits[level.id]) {
        final edit? when editApplies(level, edit, typeKeys) => CellLevel(
          id: level.id,
          cellType: level.cellType,
          quantity: level.quantity,
          limit: _editedLimit(edit.limit),
          questions: level.questions,
        ),
        _ => level,
      },
  ];
}

/// Whether the user's [edit] of a level is valid for [shipped], the level as
/// the installed application ships it now, and so applies. The edit is kept
/// in its row whatever the file says ("The user's edits of levels are kept,
/// as edits"), at the place it was made for: what it applies to, its cell
/// type and its quantity, which the seeding leaves as they were when the
/// user edited it (review of the correction round of part b, database B2).
///
/// It applies only while that place is the place of the shipped level (the
/// same scope, the same cell type, named through [typeKeys], the cell types
/// of the database by identifier, and the same quantity) and a decided one
/// (never where the sheet leaves the cell type of the level open: decision
/// D45 (h)), and while the
/// shipped level is decided, a bound or a tolerance, with the warning level,
/// the side, the edge and the unit of the edit, which are those that the
/// shipped level had when the diver edited its number (`editLevel` refuses
/// any other: decision D40 (i)); only the numbers may differ (decision D41
/// (d)). Otherwise the edit is set aside: the shipped level applies and is
/// what a run freezes, and the edit stays in its row, never applied while
/// the sheet differs. A sheet that later ships the level again as it was
/// when the diver edited it makes the edit apply again, as one that ships a
/// moved level again at the place of the edit does: the edit was made for
/// exactly that level.
bool editApplies(
  CellLevel shipped,
  db.CellTypeLevel edit,
  Map<int, String> typeKeys,
) {
  final samePlace =
      edit.quantity == shipped.quantity.wire &&
      switch (shipped.cellType) {
        Known(value: null) => edit.scope == db.LevelScope.all,
        Known(:final value) =>
          edit.scope == db.LevelScope.type &&
              typeKeys[edit.cellTypeId] == value,
        // A level whose cell type the sheet left open is not edited, and an
        // edit made there before (when the layer took it) no longer applies:
        // the place of a level is part of what the sheet decides (decision
        // D45 (h), D44 (l)).
        Undecided() => false,
      };
  final unit = switch (edit.limit) {
    db.BoundLevel(:final unit) || db.ToleranceLevel(:final unit) => unit,
    db.PartLevel() || db.UndecidedLevel() => null,
  };
  if (!samePlace || unit == null) return false;
  // An undecided shipped level, or the limit of a part, is never the same
  // but the numbers: the edit does not apply there.
  if (!db.sameButTheNumbers(levelLimitOf(shipped.limit), edit.limit)) {
    return false;
  }
  return shipped.quantity.units.any((u) => u.wire == unit);
}

/// The copies a run takes when it starts, from the shipped [content], the
/// [stored] levels and the [cellTypes] of the database ([appliedLevels]). A
/// level the user edited that the application no longer ships is not in
/// the file, as the shipped levels are not.
///
/// What it builds is decoded here, as `decodeFrozenRun` will decode it: the
/// cell types file, the application texts file, and what one names in the
/// other. Throws a [FrozenCopiesException], and nothing else, when they
/// cannot be written in the checklist file format
/// ([FrozenCopiesException.notWritten]: an edited number that the format
/// cannot write, which `editLevel` refuses before it is stored) or do not
/// decode: a run must never start with copies that cannot be read back.
FrozenCopies frozenCopiesOf(
  ShippedContent content,
  List<db.CellTypeLevel> stored,
  List<db.CellTypeRow> cellTypes,
) {
  final shipped = content.cellTypes;
  final FrozenCopies copies;
  try {
    final applied = CellTypesFile(
      defaultLanguage: shipped.defaultLanguage,
      sheet: shipped.sheet,
      version: shipped.version,
      cellTypes: shipped.cellTypes,
      levels: appliedLevels(content, stored, cellTypes),
      definitions: shipped.definitions,
      generalRules: shipped.generalRules,
    );
    copies = FrozenCopies(
      cellTypesJson: formatJsonText(encodeCellTypesFile(applied)),
      appTextsJson: content.appTextsText,
    );
  } on Error catch (e) {
    // The model classes and the encoder throw an error for what the format
    // cannot write; its value is left out, as a typed number may be in it.
    throw FrozenCopiesException.notWritten(
      e is ArgumentError ? '${e.name}: ${e.message}' : '${e.runtimeType}',
    );
  }
  final cellTypesFile = decodeCellTypesFileText(copies.cellTypesJson);
  final appTexts = decodeAppTextsFileText(copies.appTextsJson);
  if (cellTypesFile.file == null || appTexts.file == null) {
    throw FrozenCopiesException([...cellTypesFile.errors, ...appTexts.errors]);
  }
  final references = checkCellTypesReferences(
    cellTypesFile.file!,
    appTexts: appTexts.file!,
  );
  if (references.isNotEmpty) throw FrozenCopiesException(references);
  return copies;
}

/// The limit of the file for a level that the user edited: its source is
/// the user, and only the user (docs/step-7/checklist-format.md: "`user`:
/// written or changed by the user"). Only a bound or a tolerance is edited
/// ([editApplies]).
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

/// Why a run cannot be read back from its own row.
enum FrozenRunProblem {
  /// The reader of its format version refused one of its frozen copies.
  refused,

  /// Its list is not in the frozen copy of its checklist.
  listMissing,

  /// One of its frozen copies is written in a version of the checklist file
  /// format that this application has no reader for.
  unknownFormatVersion,
}

/// A run whose row cannot be read back: one of its frozen copies is refused
/// by the decoder, or written in a version of the format that this
/// application cannot read, or its list is not in its copy.
final class FrozenRunException implements Exception {
  /// The run [runId], refused for [problem], with the first errors of the
  /// decoder.
  FrozenRunException(
    this.runId,
    List<FormatError> errors, {
    this.problem = FrozenRunProblem.refused,
  }) : errors = List.unmodifiable(errors.take(keptErrors));

  /// The run.
  final int runId;

  /// Why it cannot be read.
  final FrozenRunProblem problem;

  /// The first errors.
  final List<FormatError> errors;

  @override
  String toString() =>
      'FrozenRunException(run $runId, ${problem.name}: '
      '${errors.map((e) => '${e.path} ${e.id.name}').join('; ')})';
}

/// The version of the checklist file format that [text] says it is written
/// in, or null when it does not say it in a way that can be read (the
/// reader of version 1 then says what is wrong). A text nested deeper than
/// the format allows is not parsed.
int? _formatVersionOf(String text) {
  if (nestsDeeperThan(text, maxFormatDepth)) return null;
  try {
    final json = jsonDecode(text);
    if (json is Map<String, Object?>) {
      final version = json['formatVersion'];
      if (version is int) return version;
    }
  } on FormatException {
    return null;
  }
  return null;
}

/// The run [run] read from its own row alone, whatever the database holds
/// today: throws a [FrozenRunException] when it cannot be read.
///
/// Within version 1 of the checklist file format the decoder may come to
/// accept more, never less; anything else is format version 2, and the
/// reader of version 1 is kept (decision D31). So a run is decoded by the
/// reader of the version written in its own copies: today there is one,
/// that of version 1 ([formatVersion]); a copy of any other version is a
/// [FrozenRunProblem.unknownFormatVersion].
FrozenRun decodeFrozenRun(db.RunRow run) {
  final versions = {
    for (final text in [
      run.definitionJson,
      run.cellTypesJson,
      run.appTextsJson,
    ])
      ?_formatVersionOf(text),
  };
  for (final version in versions) {
    switch (version) {
      case formatVersion:
        continue;
      default:
        throw FrozenRunException(
          run.id,
          const [],
          problem: FrozenRunProblem.unknownFormatVersion,
        );
    }
  }
  return _decodeFrozenRunV1(run);
}

/// The reader of version 1 of the format, for [decodeFrozenRun].
FrozenRun _decodeFrozenRunV1(db.RunRow run) {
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
  if (list == null) {
    throw FrozenRunException(
      run.id,
      const [],
      problem: FrozenRunProblem.listMissing,
    );
  }
  return FrozenRun(
    model: loaded,
    list: list,
    cellTypes: cellTypes.file!,
    appTexts: appTexts.file!,
  );
}
