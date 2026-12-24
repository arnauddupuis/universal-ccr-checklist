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

/// The encoder of the checklist file format: the inverse of the decoders.
///
/// For every file `x` the decoder accepts, decoding `encode…(x)` gives a
/// file equal to `x`. The encoder writes the canonical form: an optional key
/// whose value is empty or absent is left out, `perCell` is written only
/// when true, and two equal files are written as the same bytes: the
/// entries of a text in the order of [formatLanguages], the placeholders of
/// an application text sorted by name, every list in its own order (the
/// order of a list is part of the file).
///
/// Where a checklist comes from is not written: it is not part of a file.
///
/// Pure Dart: no Flutter import.
library;

import 'dart:convert';

import '../../core/numbers/exact_decimal.dart';
import 'format_model.dart';
import 'format_values.dart';

/// [json] as the text of a file, indented by two spaces, ending with a
/// line feed.
String formatJsonText(Map<String, Object?> json) =>
    '${const JsonEncoder.withIndent('  ').convert(json)}\n';

/// The JSON of a model file.
Map<String, Object?> encodeModelFile(ModelFile f) => {
  ..._head(f, FileKind.model),
  'model': _model(f.model),
  'sources': [for (final s in f.sources) _source(s)],
  'worksheets': [for (final w in f.worksheets) _worksheet(w)],
  'lists': [for (final l in f.lists) _list(l)],
};

/// The JSON of a cell types file.
Map<String, Object?> encodeCellTypesFile(CellTypesFile f) => {
  ..._head(f, FileKind.cellTypes),
  'version': f.version,
  'cellTypes': [
    for (final t in f.cellTypes)
      {
        'id': t.id,
        'name': _d(t.name, _text),
        'kind': _d(t.kind, _wire),
        ..._questions(t.questions),
      },
  ],
  'levels': [
    for (final l in f.levels)
      {
        'id': l.id,
        'cellType': _d<String?>(l.cellType, (v) => v ?? 'all'),
        'quantity': l.quantity.wire,
        'limit': _limit(l.limit),
        ..._questions(l.questions),
      },
  ],
  'worksheetDefinitions': [
    for (final d in f.definitions)
      {
        'id': d.id,
        'what': d.what,
        if (d.shows.isNotEmpty) 'shows': d.shows,
        'parts': [
          for (final p in d.parts)
            {'id': p.id, ..._body(p.body), ..._questions(p.questions)},
        ],
        ..._questions(d.questions),
      },
  ],
  'generalRules': [
    for (final r in f.generalRules)
      {
        'id': r.id,
        'what': r.what,
        'value': _d<RuleValue>(
          r.value,
          (v) => switch (v) {
            NumberRuleValue(:final number, :final unit) => {
              'number': canonicalDecimal(number),
              if (unit != null) 'unit': unit.wire,
            },
            LevelRuleValue(:final level) => {'level': level.wire},
          },
        ),
        if (r.kind != null) 'kind': _d(r.kind!, _wire),
        if (r.defaultFor != null) 'defaultFor': r.defaultFor!.wire,
        ..._sources(r.sources),
        ..._questions(r.questions),
      },
  ],
};

/// The JSON of an application texts file.
Map<String, Object?> encodeAppTextsFile(AppTextsFile f) => {
  ..._head(f, FileKind.appTexts),
  'version': f.version,
  'texts': [
    for (final t in f.texts)
      {
        'id': t.id,
        'text': _d(t.text, _text),
        if (t.placeholders.isNotEmpty)
          'placeholders': <String, Object?>{
            for (final name in t.placeholders.keys.toList()..sort())
              name: t.placeholders[name],
          },
        ..._questions(t.questions),
      },
  ],
};

Map<String, Object?> _head(FormatFile f, FileKind kind) => {
  'format': formatName,
  'formatVersion': formatVersion,
  'kind': kind.wire,
  'defaultLanguage': f.defaultLanguage,
  if (f.sheet != null)
    'sheet': {
      'file': f.sheet!.file,
      'state': f.sheet!.state.wire,
      if (f.sheet!.fingerprint != null) 'fingerprint': f.sheet!.fingerprint,
      if (f.sheet!.validatedOn != null) 'validatedOn': f.sheet!.validatedOn,
    },
};

Object? _d<T>(Decided<T> d, Object? Function(T) known) => switch (d) {
  Known(:final value) => known(value),
  Undecided(:final question) => {'undecided': question},
};

Object? _wire(WireEnum e) => e.wire;

Object? _text(LocalizedText t) => <String, Object?>{
  for (final language in formatLanguages)
    if (t[language] != null) language: t[language],
};

Map<String, Object?> _questions(List<String> questions) => {
  if (questions.isNotEmpty) 'questions': questions,
};

Object? _textOrNone(LocalizedText? t) => t == null ? null : _text(t);

Map<String, Object?> _sources(List<SourceRef> sources) => {
  if (sources.isNotEmpty)
    'sources': [
      for (final s in sources)
        {
          'kind': s.kind.wire,
          if (s.reference != null) 'reference': s.reference,
        },
    ],
};

Map<String, Object?> _model(ModelHead m) => {
  'id': m.id,
  'name': _d(m.name, _text),
  'cellsAllowed': _d<List<int>>(m.cellsAllowed, (v) => List<int>.of(v)),
  'cellsByDefault': _d<int>(m.cellsByDefault, (v) => v),
  if (m.options.isNotEmpty) 'options': [for (final o in m.options) _named(o)],
  if (m.batteries.isNotEmpty)
    'batteries': [for (final b in m.batteries) _named(b)],
  ..._questions(m.questions),
};

Map<String, Object?> _named(NamedThing n) => {
  'id': n.id,
  'name': _d(n.name, _text),
};

Map<String, Object?> _source(SourceDocument s) => {
  'key': s.key,
  'document': _d(s.document, _text),
  'revision': _d<LocalizedText?>(
    s.revision,
    (v) => v == null ? 'nonePrinted' : _text(v),
  ),
};

Map<String, Object?> _worksheet(Worksheet w) => {
  'id': w.id,
  'title': _d(w.title, _textOrNone),
  'definition': _d<String?>(w.definition, (v) => v ?? 'printedTable'),
  if (w.shows.isNotEmpty) 'shows': w.shows,
  'columns': [
    for (final c in w.columns)
      {
        'id': c.id,
        'label': _d(c.label, _textOrNone),
        if (c.part != null) 'part': _d<String>(c.part!, (v) => v),
        if (c.limits.isNotEmpty)
          'limits': [for (final l in c.limits) _limit(l)],
        if (c.own != null) ..._body(c.own!),
      },
  ],
  if (w.rules.isNotEmpty) 'rules': [for (final r in w.rules) _rule(r)],
};

Map<String, Object?> _body(PartBody b) => {
  'filled': _d(b.filled, _wire),
  if (b.content != null) 'content': _d(b.content!, _text),
  if (b.holds != null)
    'holds': _d<Holds>(
      b.holds!,
      (h) => {
        'type': _d(h.type, _wire),
        'unit': _d<FormatUnit?>(h.unit, (u) => u?.wire),
        if (h.required != null) 'required': _d<bool>(h.required!, (v) => v),
        if (h.maxDecimals != null) 'maxDecimals': h.maxDecimals,
      },
    ),
  if (b.formula != null)
    'formula': _d<Formula>(
      b.formula!,
      (f) => {
        'dividend': f.dividend,
        // A Formula has exactly one divisor: its constructor says so.
        'divisor':
            f.divisorPart ?? {'number': canonicalDecimal(f.divisorNumber!)},
        ..._sources(f.sources),
      },
    ),
  if (b.shown != null)
    'shown': _d<Shown>(
      b.shown!,
      (s) => {
        'decimals': _d<int>(s.decimals, (v) => v),
        'rounding': _d(s.rounding, _wire),
      },
    ),
  if (b.limits.isNotEmpty) 'limits': [for (final l in b.limits) _limit(l)],
};

Object? _decimal(Decided<ExactDecimal> d) =>
    _d<ExactDecimal>(d, canonicalDecimal);

Object? _bool(Decided<bool> d) => _d<bool>(d, (v) => v);

Object? _hardware(Decided<Hardware> d) => _d<Hardware>(
  d,
  (h) => switch (h) {
    AlwaysHardware() => 'always',
    OptionHardware(:final option, present: true) => {'option': option},
    OptionHardware(:final option, present: false) => {'notOption': option},
  },
);

Map<String, Object?> _limit(Limit l) {
  final common = {
    if (l.printed != null) 'printed': l.printed,
    if (l.hardware != null) 'hardware': _hardware(l.hardware!),
  };
  return switch (l) {
    BoundLimit() => {
      'level': _d(l.level, _wire),
      'side': _d(l.side, _wire),
      'numberRaises': _bool(l.numberRaises),
      'number': _decimal(l.number),
      'unit': _d(l.unit, _wire),
      ...common,
      ..._sources(l.sources),
    },
    ToleranceLimit() => {
      'level': _d(l.level, _wire),
      'centre': _decimal(l.centre),
      'distance': _decimal(l.distance),
      'distanceRaises': _bool(l.distanceRaises),
      'unit': _d(l.unit, _wire),
      ...common,
      ..._sources(l.sources),
    },
    NoLimit() => {'none': true, ...common, ..._sources(l.sources)},
    UndecidedLimit(:final question) => {'undecided': question, ...common},
    PartLimit(:final part) => {'part': part},
  };
}

Map<String, Object?> _rule(AnswerRule r) {
  final printed = {if (r.printed != null) 'printed': r.printed};
  return switch (r) {
    CompareRule() => {
      'level': _d(r.level, _wire),
      'first': _d<String>(r.first, (v) => v),
      'side': _d(r.side, _wire),
      'equalRaises': _bool(r.equalRaises),
      'second': _d<String>(r.second, (v) => v),
      ...printed,
      ..._sources(r.sources),
    },
    ToleranceRule() => {
      'level': _d(r.level, _wire),
      'first': _d<String>(r.first, (v) => v),
      'second': _d<String>(r.second, (v) => v),
      'distance': _decimal(r.distance),
      'distanceRaises': _bool(r.distanceRaises),
      'unit': _d(r.unit, _wire),
      ...printed,
      ..._sources(r.sources),
    },
    UndecidedRule(:final question) => {'undecided': question, ...printed},
  };
}

Map<String, Object?> _duration(StepDuration d) {
  final role = {if (d.forRole != null) 'for': d.forRole!.wire};
  return switch (d) {
    TimedDuration() => {
      'number': _decimal(d.number),
      'unit': _d(d.unit, _wire),
      'kind': _d(d.kind, _wire),
      'keepGoing': _bool(d.keepGoing),
      ...role,
      ..._sources(d.sources),
    },
    DefaultDuration() => {
      'default': true,
      'keepGoing': _bool(d.keepGoing),
      ...role,
      ..._sources(d.sources),
    },
    UndecidedDuration(:final question) => {'undecided': question, ...role},
  };
}

Map<String, Object?> _list(ChecklistList l) => {
  'id': l.id,
  'title': _d(l.title, _text),
  'kind': _d(l.kind, _wire),
  'version': l.version,
  'madeFrom': l.madeFrom,
  if (l.shownAfter != null)
    'shownAfter': _d<List<String>>(l.shownAfter!, (v) => List<String>.of(v)),
  if (l.headers.isNotEmpty) 'headers': [for (final r in l.headers) _row(r)],
  'sections': [
    for (final s in l.sections)
      {
        'id': s.id,
        'title': _d(s.title, _textOrNone),
        'rows': [for (final r in s.rows) _row(r)],
        ..._questions(s.questions),
      },
  ],
  ..._questions(l.questions),
};

Map<String, Object?> _row(ChecklistRow r) => {
  'id': r.id,
  'kind': _d(r.kind, _wire),
  if (r.parent != null) 'parent': r.parent,
  if (r.text.length == 1) 'text': _d(r.text.single, _text),
  if (r.text.length > 1) 'text': [for (final t in r.text) _d(t, _text)],
  if (r.field != null) 'field': r.field!.wire,
  if (r.tick != null) 'tick': _d(r.tick!, _wire),
  if (r.roles.isNotEmpty) 'roles': [for (final x in r.roles) _d(x, _wire)],
  if (r.values != null)
    'values': _d<List<RowValue>>(
      r.values!,
      (v) => [for (final x in v) _value(x)],
    ),
  if (r.limitsWithoutValue.isNotEmpty)
    'limitsWithoutValue': [for (final l in r.limitsWithoutValue) _limit(l)],
  if (r.rules.isNotEmpty) 'rules': [for (final x in r.rules) _rule(x)],
  if (r.durations.isNotEmpty)
    'durations': [for (final x in r.durations) _duration(x)],
  if (r.printedDurations.isNotEmpty) 'printedDurations': r.printedDurations,
  if (r.hardware != null) 'hardware': _hardware(r.hardware!),
  if (r.fills.isNotEmpty)
    'fills': [
      for (final f in r.fills) {'worksheet': f.worksheet, 'columns': f.columns},
    ],
  if (r.worksheet != null) 'worksheet': r.worksheet,
  if (r.shows.isNotEmpty) 'shows': r.shows,
  ..._questions(r.questions),
};

Map<String, Object?> _value(RowValue v) => {
  'id': v.id,
  'type': _d(v.type, _wire),
  if (v.battery != null) 'battery': v.battery,
  'unit': _d<FormatUnit?>(v.unit, (u) => u?.wire),
  if (v.unitBySetting != null) 'unitBySetting': v.unitBySetting!.wire,
  'required': _bool(v.required),
  if (v.perCell) 'perCell': true,
  if (v.label != null) 'label': _d(v.label!, _textOrNone),
  if (v.options.isNotEmpty)
    'options': [
      for (final o in v.options) {'id': o.id, 'text': _d(o.text, _text)},
    ],
  if (v.maxDecimals != null) 'maxDecimals': v.maxDecimals,
  if (v.hardware != null) 'hardware': _hardware(v.hardware!),
  if (v.limits.isNotEmpty) 'limits': [for (final l in v.limits) _limit(l)],
};
