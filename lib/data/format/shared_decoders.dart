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

/// The strict decoders of the cell types file and of the application texts
/// file. Both are only ever shipped with the application: a shipped level
/// is never read from a file the user imports (plan, "Data model").
///
/// Pure Dart: no Flutter import.
library;

import 'format_error.dart';
import 'format_model.dart';
import 'format_parts.dart';
import 'format_reader.dart';
import 'format_values.dart';

FormatReader _reader(String fileId) => FormatReader(
  fileId: fileId,
  isDraft: false,
  requireSources: true,
  keepSources: true,
  defaultLanguage: 'en',
);

FormatResult<T> _result<T>(FormatReader r, T? file) =>
    r.errors.isNotEmpty || file == null
    ? FormatResult.refused(List.unmodifiable(r.errors))
    : FormatResult.accepted(file);

/// Decodes the JSON [text] of a cell types file.
FormatResult<CellTypesFile> decodeCellTypesFileText(
  String text, {
  int? maxLength,
}) {
  final errors = <FormatError>[];
  final json = parseFormatText(text, errors, maxLength: maxLength);
  if (errors.isNotEmpty) return FormatResult.refused(errors);
  return decodeCellTypesFile(json);
}

/// Decodes a cell types file already parsed from JSON.
FormatResult<CellTypesFile> decodeCellTypesFile(Object? json) {
  final r = _reader(cellTypesFileId);
  return _result(r, _CellTypesReader(r).read(json));
}

/// Decodes the JSON [text] of an application texts file.
FormatResult<AppTextsFile> decodeAppTextsFileText(
  String text, {
  int? maxLength,
}) {
  final errors = <FormatError>[];
  final json = parseFormatText(text, errors, maxLength: maxLength);
  if (errors.isNotEmpty) return FormatResult.refused(errors);
  return decodeAppTextsFile(json);
}

/// Decodes an application texts file already parsed from JSON.
FormatResult<AppTextsFile> decodeAppTextsFile(Object? json) {
  final r = _reader(appTextsFileId);
  final o = readHead(r, json, FileKind.appTexts, 'appTextsFile', const {
    'format',
    'formatVersion',
    'kind',
    'defaultLanguage',
    'version',
    'texts',
  });
  if (o == null) return _result<AppTextsFile>(r, null);
  final sheet = readSheet(r, o, required: true);
  r.isDraft = sheet?.state == SheetState.draft;
  final version = r.whole(o['version'], o.at('version'), minimum: 1);
  final texts = r.list(o['texts'], o.at('texts'), (v, p) => _appText(r, v, p));
  if (version == null || texts == null) return _result<AppTextsFile>(r, null);
  return _result(
    r,
    AppTextsFile(
      defaultLanguage: r.defaultLanguage,
      sheet: sheet,
      version: version.$1,
      texts: texts,
    ),
  );
}

final RegExp _placeholderName = RegExp(r'^[a-z][a-z0-9_]*$');
final RegExp _braces = RegExp(r'\{([^{}]*)\}');

AppText? _appText(FormatReader r, Object? value, String path) => r.clean(() {
  final o = r.object(value, path, 'appText', required: {'id', 'text'});
  if (o == null) return null;
  final id = r.id(o['id'], o.at('id'), const ['TX'], define: true);
  final text = r.decided(o['text'], o.at('text'), r.text);
  final placeholders = <String, String>{};
  if (o.has('placeholders')) {
    final map = o['placeholders'];
    if (map is! Map<String, Object?>) {
      r.fail(
        o.at('placeholders'),
        FormatMessage.placeholdersNotObject,
        'Must be an object: each placeholder name with what the application '
        'puts there.',
      );
    } else {
      for (final MapEntry(:key, value: meaning) in map.entries) {
        final p = '${o.at('placeholders')}.${showKey(key)}';
        if (!_placeholderName.hasMatch(key)) {
          r.fail(
            p,
            FormatMessage.placeholderNameForm,
            '${showValue(key)} is not a placeholder name: small letters, '
            'digits and _, starting with a letter.',
          );
          continue;
        }
        final m = r.string(meaning, p);
        if (m != null) placeholders[key] = m.$1;
      }
    }
  }
  final t = text?.valueOrNull;
  if (t != null) {
    final declared = placeholders.keys.toSet();
    for (final MapEntry(:key, :value) in t.entries.entries) {
      final used = _braces.allMatches(value).map((m) => m.group(1)!).toSet();
      if (used.length != declared.length || !used.containsAll(declared)) {
        if (declared.isEmpty) {
          r.fail(
            '${o.at('text')}.$key',
            FormatMessage.appTextPlaceholdersNone,
            'The text declares no placeholder, so it holds none: write '
                '"placeholders" for each one it holds.',
          );
        } else {
          r.fail(
            '${o.at('text')}.$key',
            FormatMessage.appTextPlaceholders,
            'The placeholders of the text must be those of "placeholders": '
                '${(declared.toList()..sort()).map((n) => '{${cutText(n)}}').join(', ')}.',
          );
        }
      }
    }
  }
  final questions = readQuestions(r, o);
  if (id == null || text == null || questions == null) return null;
  return AppText(
    id: id.$1,
    text: text,
    placeholders: placeholders,
    questions: questions,
  );
});

final class _CellTypesReader {
  _CellTypesReader(this.r);

  final FormatReader r;

  CellTypesFile? read(Object? json) {
    final o = readHead(r, json, FileKind.cellTypes, 'cellTypesFile', const {
      'format',
      'formatVersion',
      'kind',
      'defaultLanguage',
      'version',
      'cellTypes',
      'levels',
      'worksheetDefinitions',
      'generalRules',
    });
    if (o == null) return null;
    final sheet = readSheet(r, o, required: true);
    r.isDraft = sheet?.state == SheetState.draft;
    final version = r.whole(o['version'], o.at('version'), minimum: 1);
    final types = r.list(o['cellTypes'], o.at('cellTypes'), _cellType);
    final definitions = r.list(
      o['worksheetDefinitions'],
      o.at('worksheetDefinitions'),
      _definition,
    );
    final levels = r.list(o['levels'], o.at('levels'), _level);
    final rules = r.list(o['generalRules'], o.at('generalRules'), _rule);
    if (version == null ||
        types == null ||
        definitions == null ||
        levels == null ||
        rules == null ||
        r.errors.isNotEmpty) {
      return null;
    }
    _check(types, levels, definitions, rules);
    return CellTypesFile(
      defaultLanguage: r.defaultLanguage,
      sheet: sheet,
      version: version.$1,
      cellTypes: types,
      levels: levels,
      definitions: definitions,
      generalRules: rules,
    );
  }

  CellType? _cellType(Object? value, String path) => r.clean(() {
    final o = r.object(
      value,
      path,
      'cellType',
      required: {'id', 'name', 'kind'},
    );
    if (o == null) return null;
    final id = r.id(o['id'], o.at('id'), const ['CT'], define: true);
    final name = r.decided(o['name'], o.at('name'), r.text);
    final kind = r.decided(
      o['kind'],
      o.at('kind'),
      (v, p) => r.word(v, p, CellKind.values),
    );
    final questions = readQuestions(r, o);
    if (id == null || name == null || kind == null || questions == null) {
      return null;
    }
    return CellType(id: id.$1, name: name, kind: kind, questions: questions);
  });

  CellLevel? _level(Object? value, String path) => r.clean(() {
    final o = r.object(
      value,
      path,
      'level',
      required: {'id', 'cellType', 'quantity', 'limit'},
    );
    if (o == null) return null;
    final id = r.id(o['id'], o.at('id'), const ['LV'], define: true);
    final cellType = r.decided<String?>(
      o['cellType'],
      o.at('cellType'),
      (v, p) => v == 'all' ? (null,) : r.id(v, p, const ['CT']),
    );
    final quantity = r.word(o['quantity'], o.at('quantity'), Quantity.values);
    if (quantity == null) return null;
    final linearity = quantity.$1 == Quantity.linearity;
    final limitValue = o['limit'];
    if (linearity &&
        !FormatReader.isMarker(limitValue) &&
        !(limitValue is Map && limitValue.containsKey('part'))) {
      r.fail(
        o.at('limit'),
        FormatMessage.linearityOwnLimit,
        'The limit of the linearity is written once, in its part of the '
        'worksheet definition: write {"part": …}.',
      );
      return null;
    }
    final limit = readLimit(
      r,
      limitValue,
      o.at('limit'),
      LimitPlace(part: linearity),
    );
    final questions = readQuestions(r, o);
    if (id == null || cellType == null || limit == null || questions == null) {
      return null;
    }
    final unit = limitUnit(limit);
    if (unit != null && !quantity.$1.units.contains(unit)) {
      r.fail(
        '${o.at('limit')}.unit',
        FormatMessage.levelUnit,
        'A limit of "${quantity.$1.wire}" is in '
            '${quantity.$1.units.map((u) => u.wire).join(' or ')}.',
      );
      return null;
    }
    return CellLevel(
      id: id.$1,
      cellType: cellType,
      quantity: quantity.$1,
      limit: limit,
      questions: questions,
    );
  });

  WorksheetDefinition? _definition(Object? value, String path) => r.clean(() {
    final o = r.object(
      value,
      path,
      'worksheetDefinition',
      required: {'id', 'what', 'parts'},
    );
    if (o == null) return null;
    final id = r.id(o['id'], o.at('id'), const ['WD'], define: true);
    final what = r.string(o['what'], o.at('what'));
    final shows = r.listAt(
      o,
      'shows',
      (v, p) => r.crossId(v, p, appTextsFileId, const ['TX'])?.$1,
    );
    final parts = r.list(o['parts'], o.at('parts'), _part, minimum: 1);
    final questions = readQuestions(r, o);
    if (id == null ||
        what == null ||
        shows == null ||
        parts == null ||
        questions == null) {
      return null;
    }
    final ids = {for (final p in parts) p.id};
    for (var i = 0; i < parts.length; i++) {
      final f = parts[i].body.formula?.valueOrNull;
      if (f == null) continue;
      final fp = '${o.at('parts')}[$i].formula';
      for (final (key, ref) in [
        ('dividend', f.dividend),
        ('divisor', f.divisorPart),
      ]) {
        if (ref != null && !ids.contains(ref)) {
          r.fail(
            '$fp.$key',
            FormatMessage.formulaPartMissing,
            '${showValue(ref)} is not a part of ${cutText(id.$1)}.',
          );
        }
      }
    }
    return WorksheetDefinition(
      id: id.$1,
      what: what.$1,
      shows: shows,
      parts: parts,
      questions: questions,
    );
  });

  WorksheetPart? _part(Object? value, String path) => r.clean(() {
    final o = r.object(value, path, 'part', required: {'id', 'filled'});
    if (o == null) return null;
    final id = r.id(o['id'], o.at('id'), const ['WP'], define: true);
    final body = readPartBody(r, o, cellTypesFileId, const [
      'WP',
    ], const LimitPlace());
    final questions = readQuestions(r, o);
    if (id == null || body == null || questions == null) return null;
    return WorksheetPart(id: id.$1, body: body, questions: questions);
  });

  GeneralRule? _rule(Object? value, String path) => r.clean(() {
    final o = r.object(
      value,
      path,
      'generalRule',
      required: {'id', 'what', 'value'},
    );
    if (o == null) return null;
    final id = r.id(o['id'], o.at('id'), const ['GR'], define: true);
    final what = r.string(o['what'], o.at('what'));
    final ruleValue = r.decided<RuleValue>(o['value'], o.at('value'), (v, p) {
      if (v is Map<String, Object?> && v.containsKey('level')) {
        final l = r.object(v, p, 'levelRuleValue', required: {'level'});
        final level = l == null
            ? null
            : r.word(l['level'], l.at('level'), WarningLevel.values);
        return level == null ? null : (LevelRuleValue(level.$1),);
      }
      final n = r.object(v, p, 'numberRuleValue', required: {'number'});
      if (n == null) return null;
      final number = r.decimal(n['number'], n.at('number'));
      final unit = n.has('unit')
          ? r.word(n['unit'], n.at('unit'), FormatUnit.values)
          : (null,);
      if (number == null || unit == null) return null;
      return (NumberRuleValue(number.$1, unit.$1),);
    });
    final defaultFor = o.has('defaultFor')
        ? r.word(o['defaultFor'], o.at('defaultFor'), const [
            StepRole.negativeCheck,
            StepRole.positiveCheck,
          ])
        : (null,);
    if (defaultFor?.$1 != null) {
      r.need(
        o,
        const ['kind'],
        'on a default duration',
        FormatMessage.defaultRuleWithoutKind,
      );
    } else {
      r.forbid(
        o,
        const ['kind'],
        'unless the rule is a default duration',
        FormatMessage.kindNotDefaultRule,
      );
    }
    final kind = r.decidedAt(
      o,
      'kind',
      (v, p) => r.word(v, p, DurationKind.values),
    );
    // An undecided value has no origin (check 17, origin-on-qm, of the
    // sheets), so no source is required then; the origins of a decided kind
    // are still read.
    final sources = ruleValue is Undecided && !o.has('sources')
        ? const <SourceRef>[]
        : r.sources(o);
    final questions = readQuestions(r, o);
    if (id == null ||
        what == null ||
        ruleValue == null ||
        defaultFor == null ||
        questions == null) {
      return null;
    }
    final role = defaultFor.$1;
    final number = ruleValue.valueOrNull;
    if (role != null && number != null) {
      final durationUnit =
          number is NumberRuleValue &&
          (number.unit == FormatUnit.seconds ||
              number.unit == FormatUnit.minutes);
      if (!durationUnit) {
        r.fail(
          o.at('value'),
          FormatMessage.defaultRuleUnit,
          'A default duration is a number in s or min.',
        );
      } else if (number.number.isZero) {
        r.fail(
          '${o.at('value')}.number',
          FormatMessage.zeroDuration,
          'A duration must be longer than zero.',
        );
      }
    }
    return GeneralRule(
      id: id.$1,
      what: what.$1,
      value: ruleValue,
      kind: kind,
      defaultFor: role,
      sources: sources,
      questions: questions,
    );
  });

  void _check(
    List<CellType> types,
    List<CellLevel> levels,
    List<WorksheetDefinition> definitions,
    List<GeneralRule> rules,
  ) {
    final typeIds = {for (final t in types) t.id};
    final parts = {
      for (final d in definitions)
        for (final p in d.parts) p.id: p,
    };
    for (var i = 0; i < levels.length; i++) {
      final level = levels[i];
      final path = '\$.levels[$i]';
      final type = level.cellType.valueOrNull;
      if (type != null && !typeIds.contains(type)) {
        r.fail(
          '$path.cellType',
          FormatMessage.levelCellTypeMissing,
          '${showValue(type)} names no cell type of this file.',
        );
      }
      final limit = level.limit;
      if (limit is PartLimit) {
        final part = parts[limit.part];
        if (part == null || part.body.limits.isEmpty) {
          r.fail(
            '$path.limit.part',
            FormatMessage.levelPartMissing,
            '${showValue(limit.part)} names no part of a worksheet '
                'definition that has a limit.',
          );
        }
      }
    }
    final roles = <StepRole>{};
    for (var i = 0; i < rules.length; i++) {
      final role = rules[i].defaultFor;
      if (role != null && !roles.add(role)) {
        r.fail(
          '\$.generalRules[$i].defaultFor',
          FormatMessage.defaultRuleTwice,
          'Another general rule is already the default of "${role.wire}".',
        );
      }
    }
  }
}
