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

/// The hash of a completed or aborted run: SHA-256 of a canonical form of
/// everything the run holds and freezes (docs/step-7/database.md, "The hash
/// of a closed run").
///
/// The canonical form is defined by a written list of fields in a fixed
/// order ([runHashFieldsV1]), over the plain values of this file, never over
/// the columns of the schema as they stand: a later schema may rename a
/// column or rebuild a table, and its reader still fills these values, so
/// that every hash of version 1 can still be checked.
///
/// A hash is not a signature: it detects a migration or an import that
/// altered a record, not someone who rewrites the file and the hash.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// The version of the canonical form that [runContentHash] computes. It is
/// stored beside each hash. A new version is a new function beside this one;
/// version 1 is never changed, so that every stored hash can be checked.
const int currentRunHashForm = 1;

/// The text that opens the canonical form, so that its bytes are never
/// mistaken for those of another hash.
const String runHashFormName = 'universal-ccr-checklist closed run';

/// The fields of version 1 of the canonical form, in their order. The same
/// list, with the same names, is the table "Fields of version 1" of
/// docs/step-7/database.md; a test holds the two equal and changes each field
/// in turn.
const List<String> runHashFieldsV1 = [
  'run.unitId',
  'run.definitionId',
  'run.definitionKey',
  'run.status',
  'run.abortReason',
  'run.date',
  'run.time',
  'run.diverName',
  'run.origin',
  'run.notes',
  'run.location',
  'run.buddy',
  'run.definitionJson',
  'run.cellTypesJson',
  'run.appTextsJson',
  'run.altered',
  'run.definitionOrigin',
  'run.unitCellCount',
  'run.unitHardwareOptions',
  'run.startedAt',
  'run.lastChangedAt',
  'answer.stepKey',
  'answer.state',
  'answer.timerStartedAt',
  'answer.heldMs',
  'value.answer',
  'value.valueKey',
  'value.cellId',
  'value.cellPosition',
  'value.cellTypeKey',
  'value.cellTechnology',
  'value.batteryName',
  'value.numberUnscaled',
  'value.numberScale',
  'value.text',
  'warning.answer',
  'warning.value',
  'warning.level',
  'warning.cause',
  'warning.limitKey',
  'warning.limitSide',
  'warning.limitUnscaled',
  'warning.limitScale',
  'warning.limitUnit',
  'warning.limitNumberRaisesLevel',
  'warning.limitDistanceUnscaled',
  'warning.limitDistanceScale',
  'warning.limitDistanceRaisesLevel',
  'warning.limitSource',
  'warning.limitEditedByUser',
];

/// One answer of a run, as the canonical form reads it. [id] is only used to
/// find the answer that a value or a warning points to: it is not hashed.
@immutable
class HashedAnswer {
  /// Built by the reader of the database, or by a test.
  const HashedAnswer({
    required this.id,
    required this.stepKey,
    required this.state,
    required this.timerStartedAt,
    required this.heldMs,
  });

  /// Its identifier in the database (not hashed).
  final int id;

  /// The identifier of its step.
  final String stepKey;

  /// Its state, as stored.
  final String state;

  /// When its timer started, in milliseconds since 1970-01-01 UTC.
  final int? timerStartedAt;

  /// The time held, in milliseconds.
  final int? heldMs;
}

/// One value of a run, as the canonical form reads it. [id] and [answerId]
/// are only used to find what it and a warning point to: they are not hashed.
@immutable
class HashedValue {
  /// Built by the reader of the database, or by a test.
  const HashedValue({
    required this.id,
    required this.answerId,
    required this.valueKey,
    required this.cellId,
    required this.cellPosition,
    required this.cellTypeKey,
    required this.cellTechnology,
    required this.batteryName,
    required this.numberUnscaled,
    required this.numberScale,
    required this.text,
  });

  /// Its identifier in the database (not hashed).
  final int id;

  /// The identifier of its answer (not hashed: its step key is).
  final int answerId;

  /// The identifier of the value in its step.
  final String valueKey;

  /// The cell it is about, if any: the identity of the cell.
  final int? cellId;

  /// The position of that cell when the value was written.
  final int? cellPosition;

  /// The key of the type of that cell when the value was written.
  final String? cellTypeKey;

  /// The kind of that type when the value was written.
  final String? cellTechnology;

  /// The battery it is about, if any.
  final String? batteryName;

  /// Its number: the scaled integer...
  final int? numberUnscaled;

  /// ...and its scale.
  final int? numberScale;

  /// Its text.
  final String? text;
}

/// One recorded warning of a run, as the canonical form reads it.
@immutable
class HashedWarning {
  /// Built by the reader of the database, or by a test.
  const HashedWarning({
    required this.answerId,
    required this.answerValueId,
    required this.level,
    required this.cause,
    required this.limitKey,
    required this.limitSide,
    required this.limitUnscaled,
    required this.limitScale,
    required this.limitUnit,
    required this.limitNumberRaisesLevel,
    required this.limitDistanceUnscaled,
    required this.limitDistanceScale,
    required this.limitDistanceRaisesLevel,
    required this.limitSource,
    required this.limitEditedByUser,
  });

  /// The answer it points to, if any (hashed as the step key of it).
  final int? answerId;

  /// The value it points to, if any (hashed as the subject of it).
  final int? answerValueId;

  /// Its level, as stored.
  final String level;

  /// Its cause.
  final String cause;

  /// The identifier of the limit applied.
  final String? limitKey;

  /// Its side, as stored.
  final String? limitSide;

  /// Its number: the scaled integer...
  final int? limitUnscaled;

  /// ...and its scale.
  final int? limitScale;

  /// Its unit.
  final String? limitUnit;

  /// Whether the number itself raises the level: 0 or 1, as stored.
  final int? limitNumberRaisesLevel;

  /// The distance of a tolerance from its centre: the scaled integer...
  final int? limitDistanceUnscaled;

  /// ...and its scale.
  final int? limitDistanceScale;

  /// Whether a value exactly that far raises the level: 0 or 1, as stored.
  final int? limitDistanceRaisesLevel;

  /// The kind of its source.
  final String? limitSource;

  /// Whether the user had edited it: 0 or 1, as stored.
  final int limitEditedByUser;
}

/// Everything a run holds and freezes, as the canonical form reads it: the
/// words, numbers and texts as they are stored, not parsed, so that a value
/// the code would read otherwise is still hashed as it is.
@immutable
class HashedRun {
  /// Built by the reader of the database, or by a test.
  const HashedRun({
    required this.unitId,
    required this.definitionId,
    required this.definitionKey,
    required this.status,
    required this.abortReason,
    required this.date,
    required this.time,
    required this.diverName,
    required this.origin,
    required this.notes,
    required this.location,
    required this.buddy,
    required this.definitionJson,
    required this.cellTypesJson,
    required this.appTextsJson,
    required this.altered,
    required this.definitionOrigin,
    required this.unitCellCount,
    required this.unitHardwareOptions,
    required this.startedAt,
    required this.lastChangedAt,
    required this.answers,
    required this.values,
    required this.warnings,
  });

  /// Its unit.
  final int unitId;

  /// Its definition.
  final int definitionId;

  /// The key of its list in its frozen copy, as stored.
  final String definitionKey;

  /// Its status, as stored.
  final String status;

  /// The reason of an abort.
  final String? abortReason;

  /// Its date, `YYYY-MM-DD`.
  final String date;

  /// Its time, `HH:MM`.
  final String? time;

  /// The diver's name.
  final String? diverName;

  /// How it was entered, as stored.
  final String origin;

  /// The free notes.
  final String? notes;

  /// The dive location.
  final String? location;

  /// The dive buddy.
  final String? buddy;

  /// The frozen copy of its definition, the exact text stored.
  final String definitionJson;

  /// The frozen copy of the cell types file, the exact text stored.
  final String cellTypesJson;

  /// The frozen copy of the application texts file, the exact text stored.
  final String appTextsJson;

  /// The altered mark of its definition: 0 or 1, as stored.
  final int altered;

  /// The origin of its definition, as stored.
  final String definitionOrigin;

  /// The number of cells of its unit when it started.
  final int unitCellCount;

  /// The hardware options of its unit when it started (hashed sorted).
  final List<String> unitHardwareOptions;

  /// When it started, in milliseconds since 1970-01-01 UTC.
  final int startedAt;

  /// When it was last changed (for a closed run: when it was closed).
  final int lastChangedAt;

  /// Its answers.
  final List<HashedAnswer> answers;

  /// Its values.
  final List<HashedValue> values;

  /// Its recorded warnings.
  final List<HashedWarning> warnings;
}

/// The SHA-256 of [canonicalRunFormV1] of [run], as 64 lowercase
/// hexadecimal digits.
String runContentHash(HashedRun run) =>
    sha256.convert(canonicalRunFormV1(run)).toString();

/// The bytes of version 1 of the canonical form of [run]: the UTF-8 of the
/// JSON text of
///
/// `[name, 1, [run fields], [answers], [values], [warnings]]`
///
/// with the fields of [runHashFieldsV1] in their order, written with no
/// space by [canonicalJson]. Each list of answers, values and warnings is
/// sorted by the UTF-8 bytes of the JSON text of its entries, so that it
/// depends on the content only, never on the identifiers of the rows. A
/// value or a warning points to an answer by its step key, and a warning to
/// a value by its step key, value key, cell and battery (the unique subject
/// of a value); a pointer that finds no row is the empty list `[]`, which no
/// key can be (a key is a text, a pointer that finds its row a text or a list
/// that is not empty), and which no run closed by the layer holds.
Uint8List canonicalRunFormV1(HashedRun run) {
  final answerSteps = {for (final a in run.answers) a.id: a.stepKey};
  final valuesById = {for (final v in run.values) v.id: v};
  const unresolved = <Object?>[];
  Object answerOf(int id) => answerSteps[id] ?? unresolved;

  final answers = [
    for (final a in run.answers)
      [a.stepKey, a.state, a.timerStartedAt, a.heldMs],
  ];
  final values = [
    for (final v in run.values)
      [
        answerOf(v.answerId),
        v.valueKey,
        v.cellId,
        v.cellPosition,
        v.cellTypeKey,
        v.cellTechnology,
        v.batteryName,
        v.numberUnscaled,
        v.numberScale,
        v.text,
      ],
  ];
  final warnings = [
    for (final w in run.warnings)
      [
        if (w.answerId == null)
          null
        else
          switch (answerSteps[w.answerId]) {
            null => unresolved,
            final step => [step],
          },
        if (w.answerValueId == null)
          null
        else
          switch (valuesById[w.answerValueId]) {
            null => unresolved,
            final v => [
              answerOf(v.answerId),
              v.valueKey,
              v.cellId,
              v.batteryName,
            ],
          },
        w.level,
        w.cause,
        w.limitKey,
        w.limitSide,
        w.limitUnscaled,
        w.limitScale,
        w.limitUnit,
        w.limitNumberRaisesLevel,
        w.limitDistanceUnscaled,
        w.limitDistanceScale,
        w.limitDistanceRaisesLevel,
        w.limitSource,
        w.limitEditedByUser,
      ],
  ];
  final form = [
    runHashFormName,
    1,
    [
      run.unitId,
      run.definitionId,
      run.definitionKey,
      run.status,
      run.abortReason,
      run.date,
      run.time,
      run.diverName,
      run.origin,
      run.notes,
      run.location,
      run.buddy,
      run.definitionJson,
      run.cellTypesJson,
      run.appTextsJson,
      run.altered,
      run.definitionOrigin,
      run.unitCellCount,
      _sortedTexts(run.unitHardwareOptions),
      run.startedAt,
      run.lastChangedAt,
    ],
    _sortedEntries(answers),
    _sortedEntries(values),
    _sortedEntries(warnings),
  ];
  return utf8.encode(canonicalJson(form));
}

/// [texts] sorted by their UTF-8 bytes.
List<String> _sortedTexts(List<String> texts) {
  final keyed = [for (final t in texts) (utf8.encode(t), t)]
    ..sort((a, b) => compareBytes(a.$1, b.$1));
  return [for (final (_, t) in keyed) t];
}

/// [entries] sorted by the UTF-8 bytes of their [canonicalJson].
List<Object?> _sortedEntries(List<List<Object?>> entries) {
  final keyed = [for (final e in entries) (utf8.encode(canonicalJson(e)), e)]
    ..sort((a, b) => compareBytes(a.$1, b.$1));
  return [for (final (_, e) in keyed) e];
}

/// Compares two byte strings: the first byte that differs, else the shorter
/// first.
int compareBytes(List<int> a, List<int> b) {
  final n = a.length < b.length ? a.length : b.length;
  for (var i = 0; i < n; i++) {
    if (a[i] != b[i]) return a[i] - b[i];
  }
  return a.length - b.length;
}

/// The canonical JSON text of [value], defined here and not by a library so
/// that it never changes: `null`; an integer in decimal, with a leading `-`
/// when negative; a text between `"` where `"` is `\"`,
/// `\` is `\\`, each code unit below U+0020 and each lone surrogate is
/// `\u` and four lowercase hexadecimal digits, and every other character is
/// itself; a list as `[`, its items separated by `,`, `]`. No space anywhere.
/// Any other value is an [ArgumentError].
String canonicalJson(Object? value) {
  final out = StringBuffer();
  void write(Object? v) {
    switch (v) {
      case null:
        out.write('null');
      case final int n:
        out.write(n.toString());
      case final String s:
        _writeText(out, s);
      case final List<Object?> list:
        out.write('[');
        for (var i = 0; i < list.length; i++) {
          if (i > 0) out.write(',');
          write(list[i]);
        }
        out.write(']');
      default:
        throw ArgumentError.value(v, 'value', 'not in the canonical form');
    }
  }

  write(value);
  return out.toString();
}

void _writeText(StringBuffer out, String s) {
  out.write('"');
  for (var i = 0; i < s.length; i++) {
    final unit = s.codeUnitAt(i);
    final isHigh = unit >= 0xD800 && unit <= 0xDBFF;
    final isLow = unit >= 0xDC00 && unit <= 0xDFFF;
    final nextIsLow =
        i + 1 < s.length &&
        s.codeUnitAt(i + 1) >= 0xDC00 &&
        s.codeUnitAt(i + 1) <= 0xDFFF;
    if (unit == 0x22) {
      out.write(r'\"');
    } else if (unit == 0x5C) {
      out.write(r'\\');
    } else if (unit < 0x20 || isLow || (isHigh && !nextIsLow)) {
      out.write(r'\u');
      out.write(unit.toRadixString(16).padLeft(4, '0'));
    } else if (isHigh) {
      out.writeCharCode(unit);
      out.writeCharCode(s.codeUnitAt(i + 1));
      i++;
    } else {
      out.writeCharCode(unit);
    }
  }
  out.write('"');
}
