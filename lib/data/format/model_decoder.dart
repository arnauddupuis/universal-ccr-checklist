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

/// The strict decoder of a model file.
///
/// It reads the file in two passes: the first reads every object, its keys,
/// types, words, decimals and identifiers; the second, run only when the
/// first found nothing, checks what ties the objects together (references,
/// placeholders, units, ticks of sub-steps). [decodeModelFile] then checks
/// what the file names in the cell types file and in the application texts
/// file. It returns the file, or every error found, each with its path.
///
/// Where a checklist comes from is never read from the file: the caller
/// gives it (plan, "Data model": "A checklist read from an imported file is
/// always marked "imported", whatever the file says").
///
/// Pure Dart: no Flutter import.
library;

import 'cross_file_check.dart';
import 'format_error.dart';
import 'format_model.dart';
import 'format_parts.dart';
import 'format_reader.dart';
import 'format_values.dart';

/// Decodes the JSON [text] of a model file of [origin], and checks what it
/// names in [cellTypes] and [appTexts], the files the application holds. A
/// text longer than [maxLength] characters is refused before it is parsed.
FormatResult<LoadedModelFile> decodeModelFileText(
  String text, {
  required ChecklistOrigin origin,
  required CellTypesFile cellTypes,
  required AppTextsFile appTexts,
  int? maxLength,
}) {
  final errors = <FormatError>[];
  final json = parseFormatText(text, errors, maxLength: maxLength);
  if (errors.isNotEmpty) return FormatResult.refused(errors);
  return decodeModelFile(
    json,
    origin: origin,
    cellTypes: cellTypes,
    appTexts: appTexts,
  );
}

/// Decodes a model file already parsed from JSON, of [origin], and checks
/// what it names in [cellTypes] and [appTexts], the files the application
/// holds. This is the one entry point of a model file.
///
/// For a file that is not [ChecklistOrigin.shipped], the key `sheet` is
/// checked and not kept: such a file is never a draft or a validated sheet,
/// and a notice says so. A shipped file must name its sheet.
FormatResult<LoadedModelFile> decodeModelFile(
  Object? json, {
  required ChecklistOrigin origin,
  required CellTypesFile cellTypes,
  required AppTextsFile appTexts,
}) {
  final result = decodeModelFileAlone(json, origin: origin);
  final loaded = result.file;
  if (loaded == null) return result;
  final errors = checkModelReferences(
    loaded.file,
    cellTypes: cellTypes,
    appTexts: appTexts,
  );
  if (errors.isNotEmpty) return FormatResult.refused(List.unmodifiable(errors));
  return result;
}

/// Decodes a model file WITHOUT checking what it names in the cell types
/// and application texts files: use [decodeModelFile], unless those checks
/// run after it, as in a tool that has no such files yet.
FormatResult<LoadedModelFile> decodeModelFileAlone(
  Object? json, {
  required ChecklistOrigin origin,
}) {
  final r = FormatReader(
    fileId: '',
    isDraft: false,
    requireSources: origin == ChecklistOrigin.shipped,
    keepSources: origin != ChecklistOrigin.imported,
    defaultLanguage: 'en',
  );
  final read = _ModelReader(r, origin).read(json);
  if (r.errors.isNotEmpty || read == null) {
    return FormatResult.refused(List.unmodifiable(r.errors));
  }
  final (file, notices, dropped) = read;
  return FormatResult.accepted(
    LoadedModelFile(file, origin, droppedSheet: dropped),
    notices: List.unmodifiable(notices),
  );
}

final class _ModelReader {
  _ModelReader(this.r, this.origin);

  final FormatReader r;
  final ChecklistOrigin origin;

  /// The source keys given, with the path where each was given.
  final Map<String, String> sourceKeys = {};

  (ModelFile, List<FormatError>, SheetState?)? read(Object? json) {
    final o = readHead(r, json, FileKind.model, 'modelFile', const {
      'format',
      'formatVersion',
      'kind',
      'defaultLanguage',
      'model',
      'sources',
      'worksheets',
      'lists',
    });
    if (o == null) return null;
    final notices = <FormatError>[];
    var sheet = readSheet(r, o, required: origin == ChecklistOrigin.shipped);
    SheetState? dropped;
    if (sheet != null && origin != ChecklistOrigin.shipped) {
      dropped = sheet.state;
      notices.add(
        FormatError(
          o.at('sheet'),
          FormatMessage.ignoredSheet,
          'A file that is not shipped with the application is never a '
          'content sheet: its key "sheet", which says "${dropped.wire}", was '
          'not kept.',
        ),
      );
      sheet = null;
    }
    r.isDraft = sheet?.state == SheetState.draft;
    final model = _model(o['model'], o.at('model'));
    if (model == null) return null;
    final sources = r.list(o['sources'], o.at('sources'), _source);
    final worksheets = r.list(o['worksheets'], o.at('worksheets'), _worksheet);
    final lists = r.list(o['lists'], o.at('lists'), _list, minimum: 1);
    if (r.errors.isNotEmpty ||
        sources == null ||
        worksheets == null ||
        lists == null) {
      return null;
    }
    final file = ModelFile(
      defaultLanguage: r.defaultLanguage,
      sheet: sheet,
      model: model,
      sources: sources,
      worksheets: worksheets,
      lists: lists,
    );
    _ModelChecks(r, file).run();
    if (r.droppedSources) {
      notices.add(
        const FormatError(
          r'$',
          FormatMessage.ignoredSources,
          'A file imported by the user does not say where its limits come '
              'from: the "sources" of its limits, rules, durations and '
              'formulas were not kept.',
        ),
      );
    }
    return (file, notices, dropped);
  }

  String? _define(Object? value, String path, List<String> codes) =>
      r.id(value, path, codes, define: true)?.$1;

  /// The open questions named on [o]: a draft only.
  List<String>? _questions(FormatObject o) => readQuestions(r, o);

  ModelHead? _model(Object? value, String path) {
    final o = r.object(
      value,
      path,
      'model',
      required: {'id', 'name', 'cellsAllowed', 'cellsByDefault'},
    );
    if (o == null) return null;
    final id = r.formed(
      o['id'],
      o.at('id'),
      modelIdPattern,
      'the identifier of a model: small ASCII letters, digits and hyphens, '
      'starting with a letter',
      FormatMessage.modelIdForm,
    );
    if (id == null) return null;
    if (id.$1 == cellTypesFileId || id.$1 == appTextsFileId) {
      r.fail(
        o.at('id'),
        FormatMessage.modelIdReserved,
        '"${id.$1}" is the identifier of another file of the format: give '
        'the model another identifier.',
      );
      return null;
    }
    r.fileId = id.$1;
    return r.clean(() {
      final name = r.decided(o['name'], o.at('name'), r.text);
      final allowed = r.decided(o['cellsAllowed'], o.at('cellsAllowed'), (
        v,
        p,
      ) {
        final counts = r.list(v, p, (e, q) => r.whole(e, q, minimum: 1)?.$1);
        if (counts == null) return null;
        if (counts.isEmpty) {
          r.fail(
            p,
            FormatMessage.cellsAllowedEmpty,
            'Give at least one number.',
          );
          return null;
        }
        if (counts.toSet().length != counts.length) {
          r.fail(
            p,
            FormatMessage.cellsAllowedTwice,
            'A number of cells is given twice.',
          );
          return null;
        }
        return (counts,);
      });
      final byDefault = r.decided(
        o['cellsByDefault'],
        o.at('cellsByDefault'),
        (v, p) => r.whole(v, p, minimum: 1),
      );
      final options = r.listAt(o, 'options', (v, p) => _named(v, p, 'O'));
      final batteries = r.listAt(o, 'batteries', (v, p) => _named(v, p, 'B'));
      final questions = _questions(o);
      if (name == null ||
          allowed == null ||
          byDefault == null ||
          options == null ||
          batteries == null ||
          questions == null) {
        return null;
      }
      final counts = allowed.valueOrNull;
      final count = byDefault.valueOrNull;
      if (counts != null && count != null && !counts.contains(count)) {
        r.fail(
          o.at('cellsByDefault'),
          FormatMessage.cellsByDefaultNotAllowed,
          '$count is not one of the numbers of "cellsAllowed".',
        );
        return null;
      }
      return ModelHead(
        id: id.$1,
        name: name,
        cellsAllowed: allowed,
        cellsByDefault: byDefault,
        options: options,
        batteries: batteries,
        questions: questions,
      );
    });
  }

  NamedThing? _named(Object? value, String path, String code) => r.clean(() {
    final o = r.object(value, path, 'namedThing', required: {'id', 'name'});
    if (o == null) return null;
    final id = _define(o['id'], o.at('id'), [code]);
    final name = r.decided(o['name'], o.at('name'), r.text);
    if (id == null || name == null) return null;
    return NamedThing(id: id, name: name);
  });

  SourceDocument? _source(Object? value, String path) => r.clean(() {
    final o = r.object(
      value,
      path,
      'source',
      required: {'key', 'document', 'revision'},
    );
    if (o == null) return null;
    final key = o['key'];
    if (key is! String || !RegExp(r'^[A-Z]{3,}$').hasMatch(key)) {
      r.fail(
        o.at('key'),
        FormatMessage.sourceKeyForm,
        'The key of a source is three capital letters or more, letters '
        'only, such as "PROTEC".',
      );
      return null;
    }
    if (key == 'GENERAL') {
      r.fail(
        o.at('key'),
        FormatMessage.sourceKeyReserved,
        '"GENERAL" is reserved by the content sheets: choose another key.',
      );
      return null;
    }
    final earlier = sourceKeys[key];
    if (earlier != null) {
      r.fail(
        o.at('key'),
        FormatMessage.sourceKeyTwice,
        'The source key ${showValue(key)} is already given at $earlier.',
      );
      return null;
    }
    sourceKeys[key] = o.at('key');
    final document = r.decided(o['document'], o.at('document'), r.text);
    final revision = r.decided<LocalizedText?>(
      o['revision'],
      o.at('revision'),
      (v, p) => v == 'nonePrinted' ? (null,) : r.text(v, p),
    );
    if (document == null || revision == null) return null;
    return SourceDocument(key: key, document: document, revision: revision);
  });

  List<String>? _shows(FormatObject o) => r.listAt(
    o,
    'shows',
    (v, p) => r.crossId(v, p, appTextsFileId, const ['TX'])?.$1,
  );

  Worksheet? _worksheet(Object? value, String path) => r.clean(() {
    final o = r.object(
      value,
      path,
      'worksheet',
      required: {'id', 'title', 'definition', 'columns'},
    );
    if (o == null) return null;
    final id = _define(o['id'], o.at('id'), const ['W']);
    final title = r.decided(o['title'], o.at('title'), r.textOrNone);
    final definition = r.decided<String?>(
      o['definition'],
      o.at('definition'),
      (v, p) => v == 'printedTable'
          ? (null,)
          : r.crossId(v, p, cellTypesFileId, const ['WD']),
    );
    final shows = _shows(o);
    if (definition == null) return null;
    final printed = definition.isKnown && definition.valueOrNull == null;
    final columns = r.list(
      o['columns'],
      o.at('columns'),
      (v, p) => _column(v, p, printed),
      minimum: 1,
    );
    if (!printed) {
      r.forbid(
        o,
        const ['rules'],
        'unless the worksheet is a printed table',
        FormatMessage.rulesNotPrintedTable,
      );
    }
    final rules = r.listAt(
      o,
      'rules',
      (v, p) => readRule(r, v, p, const ['C']),
    );
    if (id == null ||
        title == null ||
        shows == null ||
        columns == null ||
        rules == null) {
      return null;
    }
    return Worksheet(
      id: id,
      title: title,
      definition: definition,
      shows: shows,
      columns: columns,
      rules: rules,
    );
  });

  WorksheetColumn? _column(Object? value, String path, bool printed) =>
      r.clean(() {
        final o = r.object(value, path, 'column', required: {'id', 'label'});
        if (o == null) return null;
        final id = _define(o['id'], o.at('id'), const ['C']);
        final label = r.decided(o['label'], o.at('label'), r.textOrNone);
        if (!printed) {
          // A column of a worksheet with a definition may carry limits of
          // its own on the part it shows (decision D47); which
          // part may have them, and their unit, are checked against the
          // cell types file (checkModelReferences).
          const own = ['filled', 'content', 'holds', 'formula', 'shown'];
          r.forbid(
            o,
            own,
            'on a column of a worksheet that has a definition',
            FormatMessage.ownKeysWithDefinition,
          );
          if (!r.need(
            o,
            const ['part'],
            'with a worksheet definition',
            FormatMessage.columnWithoutPart,
          )) {
            return null;
          }
          final part = r.decided(
            o['part'],
            o.at('part'),
            (v, p) => r.crossId(v, p, cellTypesFileId, const ['WP']),
          );
          final limits = r.listAt(
            o,
            'limits',
            (v, p) =>
                readLimit(r, v, p, const LimitPlace(none: true, printed: true)),
          );
          if (id == null || label == null || part == null || limits == null) {
            return null;
          }
          return WorksheetColumn(
            id: id,
            label: label,
            part: part,
            limits: limits,
          );
        }
        r.forbid(
          o,
          const ['part'],
          'on a column of a printed table',
          FormatMessage.partOnPrintedTable,
        );
        final body = readPartBody(r, o, r.fileId, const [
          'C',
        ], const LimitPlace(none: true, printed: true));
        if (id == null || label == null || body == null) return null;
        return WorksheetColumn(id: id, label: label, own: body);
      });

  ChecklistList? _list(Object? value, String path) => r.clean(() {
    final o = r.object(
      value,
      path,
      'list',
      required: {'id', 'title', 'kind', 'version', 'madeFrom', 'sections'},
    );
    if (o == null) return null;
    final id = _define(o['id'], o.at('id'), const ['L']);
    final title = r.decided(o['title'], o.at('title'), r.text);
    final kind = r.decided(
      o['kind'],
      o.at('kind'),
      (v, p) => r.word(v, p, ListKind.values),
    );
    final version = r.whole(o['version'], o.at('version'), minimum: 1);
    final madeFrom = r.list(
      o['madeFrom'],
      o.at('madeFrom'),
      (v, p) => r.string(v, p)?.$1,
    );
    if (kind == null) return null;
    final reminder = kind.valueOrNull == ListKind.reminder;
    if (kind.valueOrNull == ListKind.checklist) {
      r.forbid(
        o,
        const ['shownAfter'],
        'on a checklist: only on a reminder',
        FormatMessage.shownAfterOnChecklist,
      );
    }
    if (reminder) {
      r.need(
        o,
        const ['shownAfter'],
        'on a reminder list',
        FormatMessage.reminderWithoutShownAfter,
      );
    }
    final shownAfter = r.decidedAt(
      o,
      'shownAfter',
      (v, p) => r
          .list(v, p, (e, q) => r.id(e, q, const ['L'])?.$1, minimum: 1)
          .let((l) => l == null ? null : (l,)),
    );
    final headers = r.listAt(
      o,
      'headers',
      (v, p) => _row(v, p, header: true, reminder: reminder),
    );
    final sections = r.list(
      o['sections'],
      o.at('sections'),
      (v, p) => _section(v, p, reminder),
      minimum: 1,
    );
    final questions = _questions(o);
    if (id == null ||
        title == null ||
        version == null ||
        madeFrom == null ||
        headers == null ||
        sections == null ||
        questions == null) {
      return null;
    }
    return ChecklistList(
      id: id,
      title: title,
      kind: kind,
      version: version.$1,
      madeFrom: madeFrom,
      shownAfter: shownAfter,
      headers: headers,
      sections: sections,
      questions: questions,
    );
  });

  Section? _section(Object? value, String path, bool reminder) => r.clean(() {
    final o = r.object(
      value,
      path,
      'section',
      required: {'id', 'title', 'rows'},
    );
    if (o == null) return null;
    final id = _define(o['id'], o.at('id'), const ['S']);
    final title = r.decided(o['title'], o.at('title'), r.textOrNone);
    final rows = r.list(
      o['rows'],
      o.at('rows'),
      (v, p) => _row(v, p, header: false, reminder: reminder),
      minimum: 1,
    );
    final questions = _questions(o);
    if (id == null || title == null || rows == null || questions == null) {
      return null;
    }
    return Section(id: id, title: title, rows: rows, questions: questions);
  });

  static const _tickKeys = [
    'tick',
    'roles',
    'values',
    'limitsWithoutValue',
    'rules',
    'durations',
    'printedDurations',
  ];

  ChecklistRow? _row(
    Object? value,
    String path, {
    required bool header,
    required bool reminder,
  }) => r.clean(() {
    final o = r.object(value, path, 'row', required: {'id', 'kind'});
    if (o == null) return null;
    final id = _define(o['id'], o.at('id'), const ['R']);
    final kind = r.decided(
      o['kind'],
      o.at('kind'),
      (v, p) => r.word(v, p, RowKind.values),
    );
    if (kind == null) return null;
    final k = kind.valueOrNull;
    if (header && k != RowKind.header) {
      r.fail(
        o.at('kind'),
        FormatMessage.notHeaderInHeaders,
        'Only rows of kind "header" stand in "headers".',
      );
      return null;
    }
    if (!header && k == RowKind.header) {
      r.fail(
        o.at('kind'),
        FormatMessage.headerInSection,
        'A row of kind "header" stands in the "headers" of its list.',
      );
      return null;
    }
    if (reminder &&
        (k == RowKind.step || k == RowKind.worksheet || k == RowKind.header)) {
      r.fail(
        o.at('kind'),
        FormatMessage.kindInReminderList,
        'A reminder list is text only: its rows are reminders, notes or '
        'sub-steps.',
      );
      return null;
    }
    _forbidForKind(o, k, reminder);
    final parent = o.has('parent')
        ? r.id(o['parent'], o.at('parent'), const ['R'])?.$1
        : null;
    final text = _text(o);
    final field = o.has('field')
        ? r.word(o['field'], o.at('field'), HeaderField.values)?.$1
        : null;
    final tick = r.decidedAt(o, 'tick', (v, p) => r.word(v, p, Tick.values));
    if (k == RowKind.step && tick?.valueOrNull == Tick.none) {
      r.fail(
        o.at('tick'),
        FormatMessage.stepTickNone,
        'A step always has a tick: "none" is only for a sub-step.',
      );
    }
    final hasTick =
        k == RowKind.step ||
        (k == RowKind.subStep &&
            (tick?.valueOrNull == Tick.mandatory ||
                tick?.valueOrNull == Tick.optional));
    if (k == RowKind.subStep && !hasTick) {
      r.forbid(
        o,
        _tickKeys.skip(1),
        'on a sub-step without a tick of its own: write it on the row that '
        'holds the tick',
        FormatMessage.tickKeyOnSubStepWithoutTick,
      );
    }
    if (hasTick) {
      r.need(
        o,
        const ['values', 'hardware'],
        'on a row with a tick',
        FormatMessage.tickRowWithoutValuesOrHardware,
      );
    }
    final roles = r.listAt(
      o,
      'roles',
      (v, p) => r.decided(v, p, (e, q) => r.word(e, q, StepRole.values)),
    );
    if (roles != null && roles.toSet().length != roles.length) {
      r.fail(
        o.at('roles'),
        FormatMessage.roleTwice,
        'A role is written twice.',
      );
    }
    final known = <StepRole?>{
      for (final role in roles ?? const <Decided<StepRole>>[]) role.valueOrNull,
    };
    if (known.contains(StepRole.preBreathe) &&
        tick?.valueOrNull == Tick.mandatory) {
      r.fail(
        o.at('tick'),
        FormatMessage.mandatoryPreBreathe,
        'A pre-breathe may stay unticked (REQUIREMENTS.md: "The step can '
        'stay unticked when the checklist is completed"): its tick is '
        '"optional".',
      );
    }
    final values = r.decidedAt(
      o,
      'values',
      (v, p) => r
          .list(v, p, (e, q) => _value(e, q, header: header))
          .let((l) => l == null ? null : (l,)),
    );
    if (header) _headerValues(o, field, values);
    final hasValues = values?.valueOrNull?.isNotEmpty ?? false;
    final without = r.listAt(o, 'limitsWithoutValue', (v, p) {
      final limit = readLimit(
        r,
        v,
        p,
        const LimitPlace(none: true, printed: true, numbers: false),
      );
      if (limit != null && hasValues && limit.printed == null) {
        r.fail(
          p,
          FormatMessage.limitWithoutValueNeedsPrinted,
          'On a row that has values, a limit without a value decides a '
          'printed limit: the key "printed" is missing.',
        );
        return null;
      }
      return limit;
    });
    final rules = r.listAt(
      o,
      'rules',
      (v, p) => readRule(r, v, p, const ['V']),
    );
    final durations = r.listAt(o, 'durations', (v, p) {
      final d = readDuration(r, v, p);
      return d == null ? null : _checkDuration(d, p, known);
    });
    if (durations != null) _checkDurations(o, durations);
    final printedDurations = r.listAt(
      o,
      'printedDurations',
      (v, p) => r.string(v, p)?.$1,
    );
    final hardware = o.has('hardware')
        ? readHardware(r, o['hardware'], o.at('hardware'))
        : null;
    final fills = r.listAt(o, 'fills', _fill);
    final worksheet = o.has('worksheet')
        ? r.id(o['worksheet'], o.at('worksheet'), const ['W'])?.$1
        : null;
    final shows = _shows(o);
    final questions = _questions(o);
    if (id == null ||
        text == null ||
        roles == null ||
        without == null ||
        rules == null ||
        durations == null ||
        printedDurations == null ||
        fills == null ||
        shows == null ||
        questions == null) {
      return null;
    }
    return ChecklistRow(
      id: id,
      kind: kind,
      parent: parent,
      text: text,
      field: field,
      tick: tick,
      roles: roles,
      values: values,
      limitsWithoutValue: without,
      rules: rules,
      durations: durations,
      printedDurations: printedDurations,
      hardware: hardware,
      fills: fills,
      worksheet: worksheet,
      shows: shows,
      questions: questions,
    );
  });

  /// Refuses the keys that the kind [k] of a row does not allow.
  void _forbidForKind(FormatObject o, RowKind? k, bool reminder) {
    final what = k == null ? 'an undecided kind' : 'kind "${k.wire}"';
    final allowed = switch (k) {
      RowKind.step => {..._tickKeys, 'text', 'hardware', 'fills', 'shows'},
      RowKind.subStep => {
        'parent',
        ..._tickKeys,
        'text',
        'hardware',
        'fills',
        'shows',
      },
      RowKind.note => {'parent', 'text', 'hardware', 'shows'},
      RowKind.reminder => {'text', 'hardware', 'shows'},
      RowKind.header => {'text', 'field', 'values'},
      RowKind.worksheet => {'worksheet', 'hardware', 'shows'},
      null => {'parent', 'text', 'hardware', 'shows'},
    };
    final present = o.map.keys.where(
      (key) =>
          key != 'id' &&
          key != 'kind' &&
          key != 'questions' &&
          formatObjectKeys['row']!.contains(key) &&
          !allowed.contains(key),
    );
    r.forbid(o, present, 'on a row of $what', FormatMessage.keyNotForKind);
    if (reminder) {
      r.forbid(
        o,
        const [..._tickKeys, 'fills'],
        'in a reminder list, which is text only',
        FormatMessage.tickKeyInReminderList,
      );
    }
    if (k == RowKind.step) {
      r.need(o, const ['tick'], 'on a step', FormatMessage.stepWithoutTick);
    }
    if (k == RowKind.subStep) {
      r.need(
        o,
        const ['parent'],
        'on a sub-step',
        FormatMessage.subStepWithoutParent,
      );
    }
    if (k == RowKind.header) {
      r.need(
        o,
        const ['field'],
        'on a header row',
        FormatMessage.headerWithoutField,
      );
    }
    if (k == RowKind.worksheet) {
      r.need(
        o,
        const ['worksheet'],
        'on a worksheet row',
        FormatMessage.worksheetRowWithoutWorksheet,
      );
    } else {
      r.need(o, const ['text'], 'on a row', FormatMessage.rowWithoutText);
    }
  }

  List<Decided<LocalizedText>>? _text(FormatObject o) {
    if (!o.has('text')) return const [];
    final value = o['text'];
    if (value is List<Object?>) {
      return r.list(
        value,
        o.at('text'),
        (v, p) => r.decided(v, p, r.text),
        minimum: 2,
      );
    }
    final one = r.decided(value, o.at('text'), r.text);
    return one == null ? null : [one];
  }

  void _headerValues(
    FormatObject o,
    HeaderField? field,
    Decided<List<RowValue>>? values,
  ) {
    if (field != HeaderField.other) {
      r.forbid(
        o,
        const ['values'],
        'on a header row unless "field" is other',
        FormatMessage.headerValueNotOther,
      );
      return;
    }
    if (!o.has('values')) {
      r.fail(
        o.path,
        FormatMessage.headerOtherWithoutValue,
        'A header row of field "other" has exactly one value: the key '
        '"values" is missing.',
      );
      return;
    }
    final count = values?.valueOrNull?.length;
    if (count != null && count != 1) {
      r.fail(
        o.at('values'),
        FormatMessage.headerOtherOneValue,
        'A header row of field "other" has exactly one value; this one has '
        '$count.',
      );
    }
  }

  /// The checks of one duration [d], at [path], of a row with [roles].
  StepDuration? _checkDuration(
    StepDuration d,
    String path,
    Set<StepRole?> roles,
  ) {
    var ok = true;
    if (d.forRole != null && !roles.contains(d.forRole)) {
      r.fail(
        '$path.for',
        FormatMessage.durationForUnknownRole,
        'The row has no role "${d.forRole!.wire}".',
      );
      ok = false;
    }
    if (d is DefaultDuration) {
      final role = d.forRole;
      final known = role != null
          ? role != StepRole.preBreathe
          : roles.contains(StepRole.negativeCheck) ||
                roles.contains(StepRole.positiveCheck);
      if (!known) {
        r.fail(
          path,
          FormatMessage.defaultWithoutRole,
          'The default duration exists only for a negative or a positive '
          'check: give the row that role, or write the duration.',
        );
        ok = false;
      }
    }
    return ok ? d : null;
  }

  /// The checks of the whole list of durations, run only when every
  /// duration was read.
  void _checkDurations(FormatObject o, List<StepDuration> durations) {
    if (durations.length == 1 && durations.single.forRole != null) {
      r.fail(
        '${o.at('durations')}[0].for',
        FormatMessage.oneDurationWithFor,
        'A row with one duration does not say which role it is for.',
      );
    }
    if (durations.length > 1) {
      final fors = durations.map((d) => d.forRole).toList();
      if (fors.contains(null) || fors.toSet().length != fors.length) {
        r.fail(
          o.at('durations'),
          FormatMessage.severalDurationsFor,
          'A row with several durations gives each one a different "for": '
          'the role it is for.',
        );
      }
    }
  }

  Fill? _fill(Object? value, String path) => r.clean(() {
    final o = r.object(value, path, 'fill', required: {'worksheet', 'columns'});
    if (o == null) return null;
    final worksheet = r.id(o['worksheet'], o.at('worksheet'), const ['W']);
    final columns = r.list(
      o['columns'],
      o.at('columns'),
      (v, p) => r.id(v, p, const ['C'])?.$1,
      minimum: 1,
    );
    if (worksheet == null || columns == null) return null;
    return Fill(worksheet: worksheet.$1, columns: columns);
  });

  RowValue? _value(
    Object? value,
    String path, {
    required bool header,
  }) => r.clean(() {
    final o = r.object(
      value,
      path,
      'value',
      required: {'id', 'type', 'unit', 'required'},
    );
    if (o == null) return null;
    final id = _define(o['id'], o.at('id'), const ['V']);
    final type = r.decided(
      o['type'],
      o.at('type'),
      (v, p) => r.word(v, p, ValueType.values),
    );
    final unit = r.decided<FormatUnit?>(
      o['unit'],
      o.at('unit'),
      (v, p) => v == null ? (null,) : r.word(v, p, FormatUnit.values),
    );
    final unitBySetting = o.has('unitBySetting')
        ? r.word(
            o['unitBySetting'],
            o.at('unitBySetting'),
            UnitBySetting.values,
          )
        : (null,);
    final required = r.decided(o['required'], o.at('required'), r.boolean);
    final perCell = o.has('perCell')
        ? r.boolean(o['perCell'], o.at('perCell'))?.$1
        : false;
    if (type == null ||
        unit == null ||
        perCell == null ||
        unitBySetting == null) {
      return null;
    }
    final t = type.valueOrNull;
    if (t == ValueType.battery) {
      r.need(
        o,
        const ['battery'],
        'on a value of type "battery"',
        FormatMessage.batteryValueWithoutBattery,
      );
    } else if (t != null) {
      r.forbid(
        o,
        const ['battery'],
        'unless the type is "battery"',
        FormatMessage.batteryOnOtherType,
      );
    }
    final battery = o.has('battery')
        ? r.id(o['battery'], o.at('battery'), const ['B'])?.$1
        : null;
    _checkTypeUnit(o, t, unit);
    if (t != null) _checkPerCell(o, t, perCell);
    if (unitBySetting.$1 != null) _checkUnitBySetting(o, type, unit);
    if (t == ValueType.cellAgeFromInstallation &&
        required != null &&
        required != const Known(false)) {
      r.fail(
        o.at('required'),
        FormatMessage.computedValueRequired,
        'The application fills a value of type "${t!.wire}" and the diver '
        'never types it: write "required": false.',
      );
    }
    if (header) {
      r.forbid(
        o,
        const ['label'],
        'on a header row, whose text is it',
        FormatMessage.labelOnHeaderValue,
      );
      // FORMAT.md, check 29 (`header`): "A `header` row never has a
      // `Limit`, `Rule` or `Duration` line" (tools/content/sheet.py,
      // check_29).
      r.forbid(
        o,
        const ['limits'],
        'on the value of a header row, which never has a limit '
        '(FORMAT.md, check 29)',
        FormatMessage.limitsOnHeaderValue,
      );
    } else {
      r.need(o, const ['label'], 'on a value', FormatMessage.valueWithoutLabel);
    }
    final label = r.decidedAt(o, 'label', r.textOrNone);
    if (t != ValueType.choice && t != null) {
      r.forbid(
        o,
        const ['options'],
        'unless the type is "choice"',
        FormatMessage.optionsNotChoice,
      );
    }
    final options = r.listAt(o, 'options', (v, p) => _option(v, p, id ?? ''));
    if (t == ValueType.choice && options != null && options.length < 2) {
      r.fail(
        o.path,
        FormatMessage.choiceFewOptions,
        'A choice has two options or more.',
      );
    }
    if (t != null && !t.isNumeric) {
      r.forbid(
        o,
        const ['maxDecimals'],
        'unless the value is a number',
        FormatMessage.maxDecimalsNotNumber,
      );
    }
    final max = o.has('maxDecimals')
        ? r.whole(o['maxDecimals'], o.at('maxDecimals'))
        : (null,);
    final hardware = o.has('hardware')
        ? readHardware(r, o['hardware'], o.at('hardware'))
        : null;
    final limits = r.listAt(o, 'limits', (v, p) {
      final limit = readLimit(
        r,
        v,
        p,
        LimitPlace(
          none: true,
          printed: true,
          hardware: true,
          numbers: t == null || t.isNumeric,
        ),
      );
      final lu = limit == null ? null : limitUnit(limit);
      if (lu != null && unit.isKnown && lu != unit.valueOrNull) {
        final u = unit.valueOrNull;
        r.fail(
          '$p.unit',
          u == null ? FormatMessage.limitUnitNone : FormatMessage.limitUnit,
          u == null
              ? 'The limit is in ${lu.wire}, but the value has no unit: a '
                    'limit judges a number in the unit of its value.'
              : 'The limit is in ${lu.wire}, but the value is in '
                    '${u.wire}: write the limit in the unit of its value.',
        );
        return null;
      }
      return limit;
    });
    if (id == null ||
        required == null ||
        max == null ||
        options == null ||
        limits == null ||
        (unitBySetting.$1 != null && unit != const Known<FormatUnit?>(null))) {
      return null;
    }
    return RowValue(
      id: id,
      type: type,
      battery: battery,
      unit: unit,
      unitBySetting: unitBySetting.$1,
      required: required,
      perCell: perCell,
      label: label,
      options: options,
      maxDecimals: max.$1,
      hardware: hardware,
      limits: limits,
    );
  });

  void _checkTypeUnit(FormatObject o, ValueType? t, Decided<FormatUnit?> unit) {
    if (t == null || !unit.isKnown) return;
    final u = unit.valueOrNull;
    final ok = switch (t) {
      ValueType.number => true,
      ValueType.choice || ValueType.text || ValueType.date => u == null,
      ValueType.cellMillivoltsInAir ||
      ValueType.cellMillivoltsInOxygen => u == FormatUnit.millivolts,
      ValueType.battery => u == FormatUnit.volts || u == FormatUnit.percent,
      ValueType.hoursAndMinutes => u == null,
      ValueType.cellAgeFromInstallation =>
        u == FormatUnit.months || u == FormatUnit.years,
    };
    if (!ok) {
      r.fail(
        o.at('unit'),
        FormatMessage.typeUnit,
        'A value of type "${t.wire}" cannot be in '
        '${u == null ? 'no unit' : u.wire}.',
      );
    }
  }

  void _checkPerCell(FormatObject o, ValueType t, bool perCell) {
    final must =
        t == ValueType.cellMillivoltsInAir ||
        t == ValueType.cellMillivoltsInOxygen;
    final never =
        t == ValueType.choice ||
        t == ValueType.text ||
        t == ValueType.battery ||
        t == ValueType.hoursAndMinutes;
    if (must && !perCell) {
      r.fail(
        o.at('perCell'),
        FormatMessage.millivoltsNotPerCell,
        'The millivolts of the cells are always one value per cell: write '
        '"perCell": true.',
      );
    }
    if (t == ValueType.cellAgeFromInstallation && !perCell) {
      r.fail(
        o.at('perCell'),
        FormatMessage.cellAgeNotPerCell,
        'The age of the cells is always one value per cell: write '
        '"perCell": true.',
      );
    }
    if (never && perCell) {
      r.fail(
        o.at('perCell'),
        FormatMessage.neverPerCell,
        'A value of type "${t.wire}" is never one value per cell.',
      );
    }
  }

  /// A unit that follows the Metric or Imperial setting is on a typed
  /// number only, in place of a unit of its own (decision D47).
  void _checkUnitBySetting(
    FormatObject o,
    Decided<ValueType> type,
    Decided<FormatUnit?> unit,
  ) {
    if (type != const Known(ValueType.number)) {
      r.fail(
        o.at('unitBySetting'),
        FormatMessage.unitBySettingNotNumber,
        'A unit that follows the Metric or Imperial setting is on a value '
        'of type "number" only.',
      );
    }
    if (unit != const Known<FormatUnit?>(null)) {
      r.fail(
        o.at('unitBySetting'),
        FormatMessage.unitBySettingWithUnit,
        'A value whose unit follows the Metric or Imperial setting has no '
        'unit of its own: write "unit": null.',
      );
    }
  }

  ChoiceOption? _option(Object? value, String path, String valueId) =>
      r.clean(() {
        final o = r.object(value, path, 'option', required: {'id', 'text'});
        if (o == null) return null;
        final id = o['id'];
        if (id is! String ||
            !RegExp(r'^\.[a-z]$').hasMatch(
              id.startsWith(valueId) ? id.substring(valueId.length) : '',
            )) {
          r.fail(
            o.at('id'),
            FormatMessage.optionIdForm,
            'The identifier of an option is the identifier of its value, a '
            'point and a small letter, such as "${cutText(valueId)}.a".',
          );
          return null;
        }
        r.defineId(id, o.at('id'));
        final text = r.decided(o['text'], o.at('text'), r.text);
        return text == null ? null : ChoiceOption(id: id, text: text);
      });
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

/// The second pass: what ties the objects of a model file together.
final class _ModelChecks {
  _ModelChecks(this.r, this.file);

  final FormatReader r;
  final ModelFile file;

  final Map<String, ChecklistRow> rows = {};
  final Map<String, RowValue> values = {};

  /// The values of the header rows of the list of each row, by row.
  final Map<String, List<RowValue>> headerValuesOfRow = {};
  final Map<String, Worksheet> worksheets = {};
  final Map<String, String> rowPaths = {};

  void run() {
    for (final w in file.worksheets) {
      worksheets[w.id] = w;
    }
    for (var i = 0; i < file.lists.length; i++) {
      final list = file.lists[i];
      final listPath = '\$.lists[$i]';
      final headerValues = [
        for (final h in list.headers) ...?h.values?.valueOrNull,
      ];
      for (var k = 0; k < list.headers.length; k++) {
        _index(list.headers[k], '$listPath.headers[$k]');
        headerValuesOfRow[list.headers[k].id] = headerValues;
      }
      for (var j = 0; j < list.sections.length; j++) {
        final rows = list.sections[j].rows;
        for (var k = 0; k < rows.length; k++) {
          _index(rows[k], '$listPath.sections[$j].rows[$k]');
          headerValuesOfRow[rows[k].id] = headerValues;
        }
      }
    }
    _lists();
    _worksheets();
    for (final row in rows.values) {
      _row(row, rowPaths[row.id]!);
    }
    _filled();
  }

  void _index(ChecklistRow row, String path) {
    rows[row.id] = row;
    rowPaths[row.id] = path;
    for (final v in row.values?.valueOrNull ?? const <RowValue>[]) {
      values[v.id] = v;
    }
  }

  void _missing(String path, FormatMessage id, String what, String name) =>
      r.fail(path, id, '${showValue(name)} names no $what of this file.');

  void _lists() {
    final sources = {for (final s in file.sources) s.key};
    final lists = {for (final l in file.lists) l.id: l};
    for (var i = 0; i < file.lists.length; i++) {
      final list = file.lists[i];
      final path = '\$.lists[$i]';
      for (var j = 0; j < list.madeFrom.length; j++) {
        if (!sources.contains(list.madeFrom[j])) {
          _missing(
            '$path.madeFrom[$j]',
            FormatMessage.madeFromMissing,
            'source',
            list.madeFrom[j],
          );
        }
      }
      final after = list.shownAfter?.valueOrNull ?? const <String>[];
      for (var j = 0; j < after.length; j++) {
        final target = lists[after[j]];
        if (target == null) {
          _missing(
            '$path.shownAfter[$j]',
            FormatMessage.shownAfterMissing,
            'list',
            after[j],
          );
        } else if (target.kind.valueOrNull == ListKind.reminder) {
          r.fail(
            '$path.shownAfter[$j]',
            FormatMessage.shownAfterReminder,
            '${showValue(after[j])} is a reminder: a reminder is shown after '
                'a checklist.',
          );
        }
      }
      for (var j = 0; j < list.sections.length; j++) {
        final seen = <String>{};
        for (final row in list.sections[j].rows) {
          final parent = row.parent;
          if (parent != null && !seen.contains(parent)) {
            r.fail(
              '${rowPaths[row.id]}.parent',
              FormatMessage.parentNotBefore,
              '${showValue(parent)} is not a row before this one in its '
                  'section.',
            );
          }
          seen.add(row.id);
        }
      }
    }
  }

  void _worksheets() {
    for (var i = 0; i < file.worksheets.length; i++) {
      final w = file.worksheets[i];
      final path = '\$.worksheets[$i]';
      final columns = {for (final c in w.columns) c.id: c};
      for (var j = 0; j < w.columns.length; j++) {
        final formula = w.columns[j].own?.formula?.valueOrNull;
        if (formula == null) continue;
        final fp = '$path.columns[$j].formula';
        if (!columns.containsKey(formula.dividend)) {
          _missing(
            '$fp.dividend',
            FormatMessage.formulaColumnMissing,
            'column of ${cutText(w.id)}',
            formula.dividend,
          );
        }
        final divisor = formula.divisorPart;
        if (divisor != null && !columns.containsKey(divisor)) {
          _missing(
            '$fp.divisor',
            FormatMessage.formulaColumnMissing,
            'column of ${cutText(w.id)}',
            divisor,
          );
        }
      }
      for (var j = 0; j < w.rules.length; j++) {
        _worksheetRule(w, columns, w.rules[j], '$path.rules[$j]');
      }
    }
  }

  /// The checks of a rule between two columns of the printed table [w]:
  /// both identifiers are columns of it, as FORMAT.md, check 30
  /// (`columns`), asks, and nothing more. The units of the columns and of a
  /// tolerance, a column compared with itself and a printed column are not
  /// checked by the sheets, so they are accepted (docs/step-7/
  /// checklist-format.md, "Accepted today, to decide").
  void _worksheetRule(
    Worksheet w,
    Map<String, WorksheetColumn> columns,
    AnswerRule rule,
    String path,
  ) {
    for (final (key, id) in _ruleIds(rule)) {
      if (!columns.containsKey(id)) {
        _missing(
          '$path.$key',
          FormatMessage.ruleColumnMissing,
          'column of ${cutText(w.id)}',
          id,
        );
      }
    }
  }

  /// The decided identifiers a rule names, with their keys.
  static List<(String, String)> _ruleIds(AnswerRule rule) => switch (rule) {
    CompareRule(:final first, :final second) ||
    ToleranceRule(:final first, :final second) => [
      if (first.valueOrNull case final id?) ('first', id),
      if (second.valueOrNull case final id?) ('second', id),
    ],
    UndecidedRule() => const [],
  };

  /// The two identifiers of a rule, each null when it is undecided.
  static (String?, String?) _pair(AnswerRule rule) => switch (rule) {
    CompareRule(:final first, :final second) ||
    ToleranceRule(
      :final first,
      :final second,
    ) => (first.valueOrNull, second.valueOrNull),
    UndecidedRule() => (null, null),
  };

  /// The row and its ancestors through `parent`, for a sub-step; the row
  /// alone otherwise.
  List<ChecklistRow> _family(ChecklistRow row) {
    final out = [row];
    if (row.kind.valueOrNull != RowKind.subStep) return out;
    var parent = row.parent;
    while (parent != null && out.length <= rows.length) {
      final p = rows[parent];
      if (p == null) break;
      out.add(p);
      parent = p.parent;
    }
    return out;
  }

  ChecklistRow _top(ChecklistRow row) {
    var current = row;
    var steps = 0;
    while (current.parent != null && steps++ <= rows.length) {
      final p = rows[current.parent];
      if (p == null) break;
      current = p;
    }
    return current;
  }

  void _row(ChecklistRow row, String path) {
    final options = {for (final o in file.model.options) o.id};
    final batteries = {for (final b in file.model.batteries) b.id};
    void hardware(Decided<Hardware>? h, String p) {
      final hw = h?.valueOrNull;
      if (hw is OptionHardware && !options.contains(hw.option)) {
        _missing(
          '$p.${hw.present ? 'option' : 'notOption'}',
          FormatMessage.hardwareOptionMissing,
          'hardware option',
          hw.option,
        );
      }
    }

    hardware(row.hardware, '$path.hardware');
    if (row.kind.valueOrNull == RowKind.subStep) {
      final top = _top(row).kind;
      if (top.valueOrNull == RowKind.step && row.tick == null) {
        r.fail(
          path,
          FormatMessage.subStepTickMissing,
          'The key "tick" is missing: a sub-step under a step says whether '
          'it has its own tick ("none" when it has not).',
        );
      }
      if (top.isKnown && top.valueOrNull != RowKind.step && row.tick != null) {
        r.fail(
          '$path.tick',
          FormatMessage.tickNotUnderStep,
          'Only a sub-step under a step has a tick.',
        );
      }
    }
    final list = row.values?.valueOrNull ?? const <RowValue>[];
    for (var i = 0; i < list.length; i++) {
      final v = list[i];
      final vp = '$path.values[$i]';
      hardware(v.hardware, '$vp.hardware');
      if (v.battery != null && !batteries.contains(v.battery)) {
        _missing(
          '$vp.battery',
          FormatMessage.batteryMissing,
          'battery',
          v.battery!,
        );
      }
      for (var j = 0; j < v.limits.length; j++) {
        hardware(v.limits[j].hardware, '$vp.limits[$j].hardware');
      }
    }
    for (var i = 0; i < row.rules.length; i++) {
      _rowRule(row, row.rules[i], '$path.rules[$i]');
    }
    final seen = <String>{};
    for (var i = 0; i < row.fills.length; i++) {
      final fill = row.fills[i];
      final fp = '$path.fills[$i]';
      if (!seen.add(fill.worksheet)) {
        r.fail(
          '$fp.worksheet',
          FormatMessage.fillsTwice,
          'The row names the worksheet ${showValue(fill.worksheet)} in two '
              'fills: write its columns in one.',
        );
      }
      final w = worksheets[fill.worksheet];
      if (w == null) {
        _missing(
          '$fp.worksheet',
          FormatMessage.fillWorksheetMissing,
          'worksheet',
          fill.worksheet,
        );
        continue;
      }
      final columns = {for (final c in w.columns) c.id};
      for (var j = 0; j < fill.columns.length; j++) {
        if (!columns.contains(fill.columns[j])) {
          _missing(
            '$fp.columns[$j]',
            FormatMessage.fillColumnMissing,
            'column of ${cutText(w.id)}',
            fill.columns[j],
          );
        }
      }
    }
    final ws = row.worksheet;
    if (ws != null && !worksheets.containsKey(ws)) {
      _missing(
        '$path.worksheet',
        FormatMessage.worksheetRowMissing,
        'worksheet',
        ws,
      );
    }
    _placeholders(row, path);
  }

  void _rowRule(ChecklistRow row, AnswerRule rule, String path) {
    final own = {
      for (final v in row.values?.valueOrNull ?? const <RowValue>[]) v.id,
    };
    final (first, second) = _pair(rule);
    if (first == null || second == null) {
      // An undecided identifier: the other one is still checked.
      final known = first ?? second;
      if (known != null && !values.containsKey(known)) {
        _missing(
          '$path.${first == null ? 'second' : 'first'}',
          FormatMessage.ruleValueMissing,
          'value',
          known,
        );
      }
      return;
    }
    if (!own.contains(first)) {
      r.fail(
        '$path.first',
        FormatMessage.ruleFirstNotOnRow,
        '${showValue(first)} is not a value of this row: a rule is written '
            'on the row of the value it names first.',
      );
      return;
    }
    if (!values.containsKey(second)) {
      _missing('$path.second', FormatMessage.ruleValueMissing, 'value', second);
    }
    // The units of the two values and of a tolerance are not checked by
    // the sheets (FORMAT.md, check 30, asks only `values` and `first-row`),
    // so they are accepted: docs/step-7/checklist-format.md, "Accepted
    // today, to decide".
  }

  static final RegExp _braces = RegExp(r'\{([^{}]*)\}');

  void _placeholders(ChecklistRow row, String path) {
    final family = _family(row);
    // A placeholder names a value of the row, of a row above it through
    // `parent` for a sub-step, or of a header row of the same list
    // (decision D47: one value shared by a header field
    // and a step).
    final valuesHere = <String, RowValue>{
      for (final v in headerValuesOfRow[row.id] ?? const <RowValue>[]) v.id: v,
      for (final x in family)
        for (final v in x.values?.valueOrNull ?? const <RowValue>[]) v.id: v,
    };
    final columns = <String>{
      for (final x in family)
        for (final f in x.fills) ...f.columns,
    };
    final cells = file.model.cellsAllowed.valueOrNull;
    final maxCells = cells == null || cells.isEmpty
        ? null
        : cells.reduce((a, b) => a > b ? a : b);
    final grammar = RegExp(
      '^${RegExp.escape(file.model.id)}\\.(V|C)([1-9][0-9]*)'
      r'(?:\.([1-9][0-9]*))?$',
    );
    final m = cutText(file.model.id);
    for (var i = 0; i < row.text.length; i++) {
      final text = row.text[i].valueOrNull;
      if (text == null) continue;
      final tp = row.text.length == 1 ? '$path.text' : '$path.text[$i]';
      final dp = '$tp.${file.defaultLanguage}';
      List<String> names(String s) =>
          _braces.allMatches(s).map((m) => m.group(1)!).toList()..sort();
      final reference = names(text[file.defaultLanguage]!);
      for (final MapEntry(:key, :value) in text.entries.entries) {
        if (deepEquals(names(value), reference)) continue;
        if (reference.isEmpty) {
          r.fail(
            '$tp.$key',
            FormatMessage.placeholdersDifferNone,
            'The text in "${file.defaultLanguage}" has no placeholder; the '
                'text in "$key" may have none either.',
          );
        } else {
          r.fail(
            '$tp.$key',
            FormatMessage.placeholdersDiffer,
            'The placeholders of this language are not those of '
                '"${file.defaultLanguage}": '
                '${reference.map((n) => '{${cutText(n)}}').join(', ')}.',
          );
        }
      }
      for (final name in reference.toSet()) {
        final shown = '{${cutText(name)}}';
        final match = grammar.firstMatch(name);
        if (match == null) {
          r.fail(
            dp,
            FormatMessage.placeholderForm,
            '$shown is not a placeholder of a value or a column of this '
            'file, such as {$m.V1} or {$m.V2.1}.',
          );
          continue;
        }
        final id = '${file.model.id}.${match.group(1)}${match.group(2)}';
        final cell = match.group(3) == null ? null : int.tryParse(match[3]!);
        if (maxCells != null &&
            match.group(3) != null &&
            (cell == null || cell > maxCells)) {
          r.fail(
            dp,
            FormatMessage.placeholderCellBeyond,
            '$shown names a cell past the cells of this model: a unit of '
            'this model has at most $maxCells.',
          );
        }
        if (match.group(1) == 'C') {
          if (!columns.contains(id)) {
            r.fail(
              dp,
              FormatMessage.placeholderColumnNotFilled,
              '$shown names a column that this row does not fill.',
            );
          }
          continue;
        }
        final v = valuesHere[id];
        if (v == null) {
          r.fail(
            dp,
            row.kind.valueOrNull == RowKind.subStep
                ? FormatMessage.placeholderNoValueAbove
                : FormatMessage.placeholderNoValue,
            row.kind.valueOrNull == RowKind.subStep
                ? '$shown names no value of this row, of the rows above '
                      'it or of a header of its list.'
                : '$shown names no value of this row or of a header of its '
                      'list.',
          );
        } else if (v.perCell && match.group(3) == null) {
          r.fail(
            dp,
            FormatMessage.placeholderWithoutCell,
            '$shown is one value per cell; write {${cutText(id)}.1} for the '
            'first cell.',
          );
        } else if (!v.perCell && match.group(3) != null) {
          r.fail(
            dp,
            FormatMessage.placeholderCellOfOneValue,
            '$shown names a cell of a value that is not one value per cell; '
            'write {${cutText(id)}}.',
          );
        }
      }
    }
  }

  void _filled() {
    final filled = <String>{
      for (final row in rows.values)
        for (final f in row.fills) ...f.columns,
    };
    for (var i = 0; i < file.worksheets.length; i++) {
      final w = file.worksheets[i];
      for (var j = 0; j < w.columns.length; j++) {
        final c = w.columns[j];
        final printed = c.own?.filled.valueOrNull == FilledBy.printed;
        if (!printed && !filled.contains(c.id)) {
          r.fail(
            '\$.worksheets[$i].columns[$j]',
            FormatMessage.columnNotFilled,
            'No row fills the column ${showValue(c.id)}: add it to the '
                '"fills" of the row where it is filled.',
          );
        }
      }
    }
  }
}
