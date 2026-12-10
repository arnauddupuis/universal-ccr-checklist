/// What the application ships, as the home screen lists it: each model, and
/// under it its lists (docs/step-7/seeding.md, "What the home screen
/// reads").
///
/// Pure Dart: no Flutter import.
library;

import '../db/local_database.dart';
import '../format/format_model.dart';
import '../format/format_values.dart';
import '../format/model_decoder.dart';

/// One shipped list, as the home screen shows it.
class CatalogueList {
  /// The list [listKey] of the stored definition [definitionId].
  const CatalogueList({
    required this.definitionId,
    required this.listKey,
    required this.title,
    required this.kind,
  });

  /// The stored definition.
  final int definitionId;

  /// The identifier of the list in its file.
  final String listKey;

  /// Its title, or undecided.
  final Decided<LocalizedText> title;

  /// Checklist or reminder, or undecided.
  final Decided<ListKind> kind;
}

/// One shipped model, with its lists in the order of its file (default P22
/// of the plan: "The lists of a unit are shown in the order of their source
/// documents").
class CatalogueModel {
  /// The model [modelKey]; the lists are copied. [modelId], [cellsAllowed],
  /// [cellsByDefault] and [hardwareOptions] are what the screen that
  /// creates a unit needs (milestone M4).
  CatalogueModel({
    required this.modelKey,
    required this.name,
    required this.defaultLanguage,
    required this.sheet,
    required this.showsDraftNotice,
    required List<CatalogueList> lists,
    this.modelId,
    List<int> cellsAllowed = const [],
    this.cellsByDefault,
    List<NamedThing> hardwareOptions = const [],
  }) : lists = List.unmodifiable(lists),
       cellsAllowed = List.unmodifiable(cellsAllowed),
       hardwareOptions = List.unmodifiable(hardwareOptions);

  /// The identifier of the model in its file.
  final String modelKey;

  /// The stored model: the model of a new unit (`NewUnit.modelId`); null
  /// only where a test builds a model without a database.
  final int? modelId;

  /// The numbers of cells a unit of this model may have, in the order of its
  /// file; empty when its sheet leaves them undecided, and then no unit of
  /// it can be created (docs/step-7/seeding.md, "Each key of each file").
  final List<int> cellsAllowed;

  /// The number of cells of a new unit, or null when its sheet leaves it
  /// undecided.
  final int? cellsByDefault;

  /// The hardware options a unit of this model has or has not, each with
  /// its identifier (`NewUnit.hardwareOptions`) and its name, in the order
  /// of its file.
  final List<NamedThing> hardwareOptions;

  /// Its name, or undecided.
  final Decided<LocalizedText> name;

  /// The language that every text of its file holds; a file holds only the
  /// translations that may be shown (docs/step-7/checklist-format.md, "Texts
  /// and languages").
  final String defaultLanguage;

  /// The state of the sheet behind its file: only [SheetStatus.sealed] is
  /// validated by Arnaud.
  final SheetStatus sheet;

  /// Whether the model carries the notice of a unit that Arnaud has not
  /// validated yet (REQUIREMENTS.md, "Platform and distribution": "On a unit
  /// that I have not validated yet, the application shows a visible
  /// notice"): unless its model file, the cell types file and the
  /// application texts file are all sealed. Its checklists show levels of
  /// the second and texts of the third, so a sealed model over a draft
  /// cell types or texts file is not validated either.
  final bool showsDraftNotice;

  /// Its lists, in the order of its file.
  final List<CatalogueList> lists;
}

/// What the "About" tab of one shipped list names (REQUIREMENTS.md, line
/// 223: "Versions are our own for every checklist: we do not use the
/// manufacturer's versioning. The version is only shown in an "About" or
/// "Info" tab of the checklist. That tab also names the manufacturer's
/// document and revision the checklist was made from."). Only the screen of
/// that tab reads it (`lib/ui/about/`): the home screen reads
/// [CatalogueRepository.shippedModels], which carries no version.
class ListAbout {
  /// The tab of the list [listKey] of the stored definition [definitionId];
  /// [sources] is copied.
  ListAbout({
    required this.definitionId,
    required this.listKey,
    required this.title,
    required this.kind,
    required this.defaultLanguage,
    required this.showsDraftNotice,
    required this.version,
    required List<SourceDocument> sources,
  }) : sources = List.unmodifiable(sources);

  /// The stored definition.
  final int definitionId;

  /// The identifier of the list in its file.
  final String listKey;

  /// Its title, or undecided.
  final Decided<LocalizedText> title;

  /// Checklist or reminder, or undecided.
  final Decided<ListKind> kind;

  /// The language that every text of its file holds.
  final String defaultLanguage;

  /// Whether its model carries the notice of a unit that Arnaud has not
  /// validated yet: the rule of [showsDraftNoticeOf], as on the home screen.
  final bool showsDraftNotice;

  /// Our own version of the list (the key `version` of the list in its
  /// file: "our own version, an integer of 1 or more",
  /// docs/step-7/checklist-format.md, "lists[]"). The format has no
  /// undecided version.
  final int version;

  /// The documents the list was made from, in the order of its `madeFrom`,
  /// each with its name and its revision as the file gives them: a known
  /// null revision is a document that prints none (`"nonePrinted"`); an
  /// undecided name or revision is left open by its sheet. Empty for a list
  /// that names none.
  final List<SourceDocument> sources;
}

/// A shipped list that the database holds cannot be read back.
final class CatalogueException implements Exception {
  /// The stored definition [definitionId] could not be read.
  const CatalogueException(this.definitionId);

  /// The stored definition.
  final int definitionId;

  @override
  String toString() => 'CatalogueException(definition $definitionId)';
}

/// The models and lists that the installed application ships.
abstract interface class CatalogueRepository {
  /// Every model the installed application ships, by the identifier of its
  /// model, with its lists. Throws a [CatalogueException] when a stored list
  /// cannot be read back.
  Future<List<CatalogueModel>> shippedModels();

  /// What the "About" tab of the list of the stored definition
  /// [definitionId] names ([ListAbout]); null when no shipped list that is
  /// not retired has that number (the home screen lists only those). Throws
  /// a [CatalogueException] when the list cannot be read back.
  Future<ListAbout?> about(int definitionId);
}

/// The [CatalogueRepository] of the database: the shipped models and lists
/// that are not retired, each body read through the one entry point of a
/// model file with the shipped [cellTypes] and [appTexts].
class DatabaseCatalogueRepository implements CatalogueRepository {
  /// The catalogue of [database].
  DatabaseCatalogueRepository({
    required this._database,
    required this.cellTypes,
    required this.appTexts,
  });

  /// Where the rows are read.
  final LocalDatabase _database;

  /// The shipped cell types file.
  final CellTypesFile cellTypes;

  /// The shipped application texts file.
  final AppTextsFile appTexts;

  @override
  Future<List<CatalogueModel>> shippedModels() async {
    final models = [
      for (final m in await _database.models())
        if (m.origin == Origin.shipped && !m.retired) m,
    ]..sort((a, b) => a.modelKey.compareTo(b.modelKey));
    final result = <CatalogueModel>[];
    final decoded = <String, ModelFile>{};
    for (final model in models) {
      final definitions = [
        for (final d in await _database.definitionsOf(model.id))
          if (d.origin == Origin.shipped && !d.retired) d,
      ];
      ModelFile? file;
      final lists = <(int, CatalogueList)>[];
      for (final d in definitions) {
        final body = decoded[d.bodyJson] ??=
            _decode(d) ?? (throw CatalogueException(d.id));
        file ??= body;
        final index = body.lists.indexWhere((l) => l.id == d.definitionKey);
        if (index < 0) throw CatalogueException(d.id);
        final list = body.lists[index];
        lists.add((
          index,
          CatalogueList(
            definitionId: d.id,
            listKey: list.id,
            title: list.title,
            kind: list.kind,
          ),
        ));
      }
      if (file == null) continue;
      lists.sort((a, b) => a.$1.compareTo(b.$1));
      result.add(
        CatalogueModel(
          modelId: model.id,
          modelKey: model.modelKey,
          cellsAllowed: file.model.cellsAllowed.valueOrNull ?? const [],
          cellsByDefault: file.model.cellsByDefault.valueOrNull,
          hardwareOptions: file.model.options,
          name: file.model.name,
          defaultLanguage: file.defaultLanguage,
          sheet: file.sheetStatus,
          showsDraftNotice: showsDraftNoticeOf(file, cellTypes, appTexts),
          lists: [for (final (_, l) in lists) l],
        ),
      );
    }
    return result;
  }

  @override
  Future<ListAbout?> about(int definitionId) async {
    final d = await _database.definition(definitionId);
    if (d == null || d.origin != Origin.shipped || d.retired) return null;
    final model = await _database.model(d.modelId);
    if (model == null || model.origin != Origin.shipped || model.retired) {
      return null;
    }
    final file = _decode(d) ?? (throw CatalogueException(d.id));
    final list =
        file.lists.where((l) => l.id == d.definitionKey).firstOrNull ??
        (throw CatalogueException(d.id));
    final byKey = {for (final s in file.sources) s.key: s};
    return ListAbout(
      definitionId: d.id,
      listKey: list.id,
      title: list.title,
      kind: list.kind,
      defaultLanguage: file.defaultLanguage,
      showsDraftNotice: showsDraftNoticeOf(file, cellTypes, appTexts),
      version: list.version,
      // The decoder refuses a key of madeFrom that names no source
      // (madeFromMissing); one missing here is a body that cannot be read.
      sources: [
        for (final key in list.madeFrom)
          byKey[key] ?? (throw CatalogueException(d.id)),
      ],
    );
  }

  ModelFile? _decode(DefinitionRow d) => decodeModelFileText(
    d.bodyJson,
    origin: ChecklistOrigin.shipped,
    cellTypes: cellTypes,
    appTexts: appTexts,
  ).file?.file;
}

/// Whether a unit of the model [model] carries the notice of a unit that
/// Arnaud has not validated yet (REQUIREMENTS.md, "Platform and
/// distribution": "On a unit that I have not validated yet, the application
/// shows a visible notice"): unless [model], the cell types file
/// [cellTypes] and the application texts file [appTexts] are all sealed.
/// Only [SheetStatus.sealed] counts as validated by Arnaud (decisions D24
/// and D32): a sealed model over a draft cell types or texts file is not
/// validated either. The one rule, for the catalogue and for the units.
bool showsDraftNoticeOf(
  ModelFile model,
  CellTypesFile cellTypes,
  AppTextsFile appTexts,
) => ![
  model.sheetStatus,
  cellTypes.sheetStatus,
  appTexts.sheetStatus,
].every((status) => status == SheetStatus.sealed);
