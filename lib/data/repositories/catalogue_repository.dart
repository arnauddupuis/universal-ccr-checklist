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
import '../../rules/completion.dart' show rowApplies, rowsByIdOf, rowsOfList;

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

/// One row of a reminder list, as text (REQUIREMENTS.md, line 100: "A
/// reminder list is text only in the first version: it has no ticks and
/// nothing is recorded for it."). The format gives such a row no tick, no
/// value, no limit and no duration (docs/content/FORMAT.md, "A reminder list
/// is text only"): it carries none here either.
final class ReminderListRow extends FormatValue {
  /// The row [key]; the lists are copied.
  ReminderListRow({
    required this.key,
    required this.kind,
    required this.parentKey,
    required List<Decided<LocalizedText>> text,
    required List<Decided<LocalizedText>> shows,
    required this.number,
    required this.appliesNotDecided,
  }) : text = List.unmodifiable(text),
       shows = List.unmodifiable(shows);

  /// The identifier of the row in its file.
  final String key;

  /// A reminder, a note or a sub-step; undecided when its sheet leaves it
  /// open.
  final Decided<RowKind> kind;

  /// The row it is shown under, or null.
  final String? parentKey;

  /// Its text, one entry per printed cell, each as decided or not.
  final List<Decided<LocalizedText>> text;

  /// The application texts shown with it, in the order of the file.
  final List<Decided<LocalizedText>> shows;

  /// Its number among the rows of kind step and reminder of the list, from
  /// 1, every row counted, as the run screen numbers the rows of a list
  /// (`RunRowView.number`); null for another kind.
  final int? number;

  /// Whether the hardware that decides if it applies to the unit is not
  /// decided: it is shown, as the run screen shows such a row
  /// (`rowApplies`: "a row whose hardware is not decided is shown").
  final bool appliesNotDecided;

  @override
  List<Object?> get props => [
    key,
    kind,
    parentKey,
    text,
    shows,
    number,
    appliesNotDecided,
  ];
}

/// One section of a reminder list.
final class ReminderListSection extends FormatValue {
  /// The section [key]; the rows are copied.
  ReminderListSection({
    required this.key,
    required this.title,
    required List<ReminderListRow> rows,
  }) : rows = List.unmodifiable(rows);

  /// The identifier of the section in its file.
  final String key;

  /// Its title; a known null is a section with no title.
  final Decided<LocalizedText?> title;

  /// Its rows that apply to the unit, in the order of the file.
  final List<ReminderListRow> rows;

  @override
  List<Object?> get props => [key, title, rows];
}

/// One shipped reminder list of a model, as the screens show it to a unit:
/// its title, its sections and their rows that apply to the unit, in the
/// order of the file, and the lists it follows. Read from the stored
/// definition alone: nothing is written for it (REQUIREMENTS.md, line 100:
/// "nothing is recorded for it").
final class ReminderList extends FormatValue {
  /// The list [listKey] of the stored definition [definitionId]; the
  /// sections are copied.
  ReminderList({
    required this.definitionId,
    required this.listKey,
    required this.title,
    required this.defaultLanguage,
    required this.appTextsLanguage,
    required this.showsDraftNotice,
    required this.shownAfter,
    required List<ReminderListSection> sections,
  }) : sections = List.unmodifiable(sections);

  /// The stored definition.
  final int definitionId;

  /// The identifier of the list in its file.
  final String listKey;

  /// Its title, or undecided.
  final Decided<LocalizedText> title;

  /// The language that every text of its file holds.
  final String defaultLanguage;

  /// The language that every application text holds.
  final String appTextsLanguage;

  /// Whether its model carries the notice of a unit that Arnaud has not
  /// validated yet: the rule of [showsDraftNoticeOf], as on the home screen.
  final bool showsDraftNotice;

  /// The identifiers of the checklists it follows (REQUIREMENTS.md, line
  /// 100: "It is shown after the checklist is completed"), or undecided
  /// when its sheet leaves them open. A list whose lists are undecided is
  /// shown after none: no completion is said to be followed by it.
  final Decided<List<String>> shownAfter;

  /// Its sections, in the order of the file.
  final List<ReminderListSection> sections;

  @override
  List<Object?> get props => [
    definitionId,
    listKey,
    title,
    defaultLanguage,
    appTextsLanguage,
    showsDraftNotice,
    shownAfter,
    sections,
  ];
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

  /// The reminder lists of the model of the unit [unitId] (REQUIREMENTS.md,
  /// line 100: "it can be shown at any time from the unit"), in the order
  /// of the file, each with the rows that apply to the hardware of the
  /// unit; also for an archived unit. Empty when its model ships none, or
  /// is no longer shipped; null when no unit has that number. Only a list
  /// whose kind is known to be a reminder is one. Writes nothing. Throws a
  /// [CatalogueException] when a stored list cannot be read back.
  Future<List<ReminderList>?> reminderListsOfUnit(int unitId);

  /// The reminder list of the stored definition [definitionId], as
  /// [reminderListsOfUnit] gives it to the unit [unitId]; null when the
  /// unit is gone, or when that definition is not a reminder list of its
  /// model shipped now. Writes nothing.
  Future<ReminderList?> reminderListOfUnit(int definitionId, int unitId);

  /// The reminder lists shown after the completion of the run [runId]
  /// (REQUIREMENTS.md, line 100: "It is shown after the checklist is
  /// completed"): those of the model of its list whose [ReminderList.
  /// shownAfter] is decided and names the list of the run, each with the
  /// rows that apply to the hardware the run froze. Empty for a run that is
  /// not completed (in progress, aborted, gone: never after an abort or a
  /// cancel). Writes nothing.
  Future<List<ReminderList>> remindersAfterCompletion(int runId);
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

  @override
  Future<List<ReminderList>?> reminderListsOfUnit(int unitId) async {
    final unit = await _database.unit(unitId);
    if (unit == null) return null;
    return _remindersOf(unit.modelId, unit.hardwareOptions);
  }

  @override
  Future<ReminderList?> reminderListOfUnit(int definitionId, int unitId) async {
    final lists = await reminderListsOfUnit(unitId);
    return lists?.where((l) => l.definitionId == definitionId).firstOrNull;
  }

  @override
  Future<List<ReminderList>> remindersAfterCompletion(int runId) async {
    final run = await _database.run(runId);
    if (run == null || run.status != RunStatus.completed) return const [];
    final definition = await _database.definition(run.definitionId);
    if (definition == null) return const [];
    return [
      for (final list in await _remindersOf(
        definition.modelId,
        run.unitHardwareOptions,
      ))
        if (list.shownAfter case Known(:final value)
            when value.contains(run.definitionKey))
          list,
    ];
  }

  /// The shipped reminder lists of the model [modelId] that are not
  /// retired, in the order of the file, with the rows that apply to
  /// [hardwareOptions].
  Future<List<ReminderList>> _remindersOf(
    int modelId,
    Set<String> hardwareOptions,
  ) async {
    final model = await _database.model(modelId);
    if (model == null || model.origin != Origin.shipped || model.retired) {
      return const [];
    }
    final found = <(int, ReminderList)>[];
    for (final d in await _database.definitionsOf(modelId)) {
      if (d.origin != Origin.shipped ||
          d.retired ||
          d.kind != DefinitionKind.reminder) {
        continue;
      }
      final file = _decode(d) ?? (throw CatalogueException(d.id));
      final index = file.lists.indexWhere((l) => l.id == d.definitionKey);
      if (index < 0) throw CatalogueException(d.id);
      final list = file.lists[index];
      if (list.kind != const Known(ListKind.reminder)) continue;
      found.add((index, _reminderList(d.id, file, list, hardwareOptions)));
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, list) in found) list];
  }

  ReminderList _reminderList(
    int definitionId,
    ModelFile file,
    ChecklistList list,
    Set<String> hardwareOptions,
  ) {
    final byId = rowsByIdOf(list);
    // Numbered as the run screen numbers the rows of a list: every row of
    // kind step or reminder counted, from 1.
    final numbers = <String, int>{};
    for (final r in rowsOfList(list)) {
      final kind = r.kind.valueOrNull;
      if (kind == RowKind.step || kind == RowKind.reminder) {
        numbers[r.id] = numbers.length + 1;
      }
    }
    Decided<LocalizedText> appText(String id) =>
        (appTexts.texts.where((t) => t.id == id).firstOrNull ??
                (throw CatalogueException(definitionId)))
            .text;
    return ReminderList(
      definitionId: definitionId,
      listKey: list.id,
      title: list.title,
      defaultLanguage: file.defaultLanguage,
      appTextsLanguage: appTexts.defaultLanguage,
      showsDraftNotice: showsDraftNoticeOf(file, cellTypes, appTexts),
      // The decoder requires it on a reminder list.
      shownAfter: list.shownAfter ?? (throw CatalogueException(definitionId)),
      sections: [
        for (final section in list.sections)
          ReminderListSection(
            key: section.id,
            title: section.title,
            rows: [
              // A row that does not apply to the unit is not shown, as on the
              // run screen (`rowApplies`).
              for (final r in section.rows)
                if (rowApplies(r, byId, hardwareOptions) != false)
                  ReminderListRow(
                    key: r.id,
                    kind: r.kind,
                    parentKey: r.parent,
                    text: r.text,
                    shows: [for (final id in r.shows) appText(id)],
                    number: numbers[r.id],
                    appliesNotDecided:
                        rowApplies(r, byId, hardwareOptions) == null,
                  ),
            ],
          ),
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
