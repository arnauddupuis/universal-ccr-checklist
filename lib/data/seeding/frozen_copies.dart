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
/// judges a value"). An edit that [editApplies] lets through but that puts
/// the levels of its reading out of order ([editsOutOfOrder]) does not
/// apply either: the shipped level does.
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
  final outOfOrder = editsOutOfOrder(content, stored, cellTypes);
  return [
    for (final level in content.cellTypes.levels)
      switch (edits[level.id]) {
        final edit?
            when editApplies(level, edit, typeKeys) &&
                !outOfOrder.contains(level.id) =>
          CellLevel(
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

/// The levels of the shipped cell types file whose edit [editApplies] lets
/// through, but that do NOT apply: with them, the levels of one reading
/// would be strictly out of order. Arnaud's answer R11 (b),
/// docs/step-7/questions-for-arnaud.md, line 334, "b) no he may not", to the
/// question of line 332: "May a diver set the levels of one reading out of
/// order, for example a warning below 8 mV while the critical level is below
/// 9 mV?" (decision D117 (b), T2). Such an edit is kept, set aside, never
/// applied, as decision D41 (d) sets aside an edit that no longer matches
/// the sheet: the shipped level applies and is what a run freezes
/// ([appliedLevels]), and the editor says so.
///
/// [stored] are the levels of the database, [cellTypes] its cell types.
/// [editing], when given, is an edit that the diver makes now: the level of
/// the key [editing].$1 with the bound [editing].$2, which has the fields of
/// the shipped level and stands at its shipped place (the layer moves an
/// edit there: `editLevel`). It stands in place of what [stored] holds for
/// that level. The editor refuses an edit whose level this returns
/// (`DiverRefusal.levelsOutOfOrder`).
///
/// "The levels of one reading" are the decided bounds of one place of the
/// file (one cell type, or every cell type) and one quantity; two of them
/// are compared only when they have the same side and the same unit
/// ([_outOfOrder] says which order each side asks). Two levels with the SAME
/// number are never out of order here: whether they may be is asked of
/// Arnaud (follow-up FU4 (3) of questions-for-arnaud.md).
///
/// When levels of one reading are out of order, every edit among them is set
/// aside, and the reading is judged again with the shipped numbers of those
/// levels, until no edit is out of order. Shipped numbers that are out of
/// order with each other set aside no shipped level: the sheet decides them.
Set<String> editsOutOfOrder(
  ShippedContent content,
  List<db.CellTypeLevel> stored,
  List<db.CellTypeRow> cellTypes, {
  (String, db.BoundLevel)? editing,
}) {
  final typeKeys = {for (final t in cellTypes) t.id: t.typeKey};
  final shippedLevels = {for (final l in content.cellTypes.levels) l.id: l};
  final edits = <String, db.BoundLevel>{
    for (final level in stored)
      if (level.edited && !level.retired)
        if ((shippedLevels[level.levelKey], level.limit)
            case (final shipped?, final db.BoundLevel bound)
            when editApplies(shipped, level, typeKeys))
          level.levelKey: bound,
    if (editing case (final key, final bound)) key: bound,
  };
  // Each decided bound of the file, by its reading: its place and its
  // quantity, as the file names them. A level whose cell type the sheet
  // leaves open is in no reading: it is not edited (decision D45 (h)).
  final readings = <(String?, String), List<(String, db.BoundLevel)>>{};
  for (final level in content.cellTypes.levels) {
    if (level.cellType case Known(:final value)) {
      if (levelLimitOf(level.limit) case final db.BoundLevel shipped) {
        readings.putIfAbsent((value, level.quantity.wire), () => []).add((
          level.id,
          shipped,
        ));
      }
    }
  }
  final applying = {...edits.keys};
  db.BoundLevel boundOf(String key, db.BoundLevel shipped) =>
      applying.contains(key) ? edits[key]! : shipped;
  while (true) {
    final out = <String>{};
    for (final levels in readings.values) {
      for (var i = 0; i < levels.length; i++) {
        for (var j = i + 1; j < levels.length; j++) {
          final (a, shippedA) = levels[i];
          final (b, shippedB) = levels[j];
          if (_outOfOrder(boundOf(a, shippedA), boundOf(b, shippedB))) {
            out.addAll([a, b].where(applying.contains));
          }
        }
      }
    }
    if (out.isEmpty) break;
    applying.removeAll(out);
  }
  return edits.keys.toSet().difference(applying);
}

/// The rank of a warning level, from the lowest: REQUIREMENTS.md, line 89,
/// "there are three levels, info (in blue for example), warning (in orange)
/// and critical warning (in red)".
int _rank(db.WarningLevel level) => switch (level) {
  db.WarningLevel.info => 0,
  db.WarningLevel.warning => 1,
  db.WarningLevel.critical => 2,
};

/// Whether the two bounds [a] and [b] of one reading are STRICTLY out of
/// order. Only two bounds of the same side, of the same unit and of two
/// different warning levels are compared:
///
/// - the side low, "below" (docs/content/cell-types.md: the millivolts in
///   air of LV3 to LV5, "info when below 10 mV", "warning when below 9.5
///   mV", "critical when below 9 mV"; the millivolts in oxygen of LV6): a
///   value that falls meets the higher level last, so the higher level must
///   not stand at a HIGHER number than the lower one. The example of the
///   question, "a warning below 8 mV while the critical level is below 9
///   mV", is out of order;
/// - the side high, "at or above" (the ages of LV1, LV2 and LV7, "warning
///   when at or above 12 months"): a value that grows meets the higher level
///   last, so the higher level must not stand at a LOWER number than the
///   lower one.
///
/// Equal numbers are not out of order (follow-up FU4 (3)). The percentage of
/// the linearity is the limit of a part (WP4, "critical when below 75 %"),
/// which no level holds as a bound and the editor does not edit: it is in no
/// reading here.
bool _outOfOrder(db.BoundLevel a, db.BoundLevel b) {
  if (a.side != b.side || a.unit != b.unit) return false;
  final rankA = _rank(a.level);
  final rankB = _rank(b.level);
  if (rankA == rankB) return false;
  final (higher, lower) = rankA > rankB ? (a, b) : (b, a);
  final compared = higher.value.compareTo(lower.value);
  return switch (higher.side) {
    db.LimitSide.low => compared > 0,
    db.LimitSide.high => compared < 0,
  };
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
