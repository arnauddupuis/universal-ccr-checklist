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

// What the tests of the timer model share: the REAL generated files of
// assets/checklists/ (the Sidewinder model and the cell types), decoded as
// shipped; the quotes of REQUIREMENTS.md, checked word for word at their
// line; the numbers read out of a quoted sentence by a pattern that holds
// no digit; and a controlled clock.
//
// TEST FIXTURES, INVENTED: the instants of the clock, the rows built in
// this folder (their identifiers start with "invented."), their numbers and
// their questions. No shipped value is typed here: a duration is read from
// the generated files through the rules, or out of the quoted sentence.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

const _folder = 'assets/checklists';

/// The generated cell types file, decoded as shipped.
CellTypesFile shippedCellTypes() =>
    decodeCellTypesFileText(File('$_folder/cell-types.json').readAsStringSync())
        .file!;

/// The generated Sidewinder model file, decoded as shipped.
ModelFile shippedSidewinder() {
  final cellTypes = shippedCellTypes();
  final appTexts = decodeAppTextsFileText(
    File('$_folder/app-texts.json').readAsStringSync(),
  ).file!;
  final loaded = decodeModelFileText(
    File('$_folder/sidewinder.json').readAsStringSync(),
    origin: ChecklistOrigin.shipped,
    cellTypes: cellTypes,
    appTexts: appTexts,
  );
  final file = loaded.file;
  if (file == null) throw StateError('sidewinder.json: ${loaded.errors}');
  return file.file;
}

/// Every row of [list], headers first.
List<ChecklistRow> rowsOf(ChecklistList list) => [
  ...list.headers,
  for (final s in list.sections) ...s.rows,
];

/// The list of [model] that holds the row [rowId].
ChecklistList listHolding(ModelFile model, String rowId) =>
    model.lists.firstWhere((l) => rowsOf(l).any((r) => r.id == rowId));

/// The row [rowId] of [model].
ChecklistRow rowOf(ModelFile model, String rowId) =>
    rowsOf(listHolding(model, rowId)).singleWhere((r) => r.id == rowId);

final List<String> _requirements = File('REQUIREMENTS.md').readAsLinesSync();

/// Fails, with [why]. Used outside a test too (the quotes are read while
/// the tests are declared), where `expect` cannot run.
Never _fail(String why) => throw TestFailure(why);

/// The quote of [sentence], `L<n>: "<quote>"`, after checking that line n
/// of REQUIREMENTS.md holds it word for word.
String quoteOf(String sentence) {
  final m = RegExp(r'^L(\d+): "(.*)"$').firstMatch(sentence);
  if (m == null) _fail('not a quote of a line: $sentence');
  final line = int.parse(m.group(1)!);
  if (line < 1 || line > _requirements.length) _fail('no line $line');
  if (!_requirements[line - 1].contains(m.group(2)!)) {
    _fail('REQUIREMENTS.md line $line does not hold the quote: $sentence');
  }
  return m.group(2)!;
}

/// The duration that [pattern] reads out of the quote of [sentence]: its
/// first group is the number, its second the unit word ("seconds" or
/// "minutes"). The pattern holds no digit: the number is the sentence's.
Duration durationReadFrom(String sentence, String pattern) {
  if (pattern.replaceAll(r'\d', '').contains(RegExp('[0-9]'))) {
    _fail('a pattern holds no digit: the number comes from the sentence');
  }
  final m = RegExp(pattern).firstMatch(quoteOf(sentence));
  if (m == null) _fail('$pattern does not read $sentence');
  final n = int.parse(m.group(1)!);
  return switch (m.group(2)) {
    'seconds' => Duration(seconds: n),
    'minutes' => Duration(minutes: n),
    final other => _fail('unit word $other'),
  };
}

/// TEST FIXTURE, INVENTED: the instant a timer is started in the tests.
final DateTime t0 = DateTime.utc(2026, 12, 13, 9, 30, 15, 250);

/// TEST FIXTURE, INVENTED: one microsecond, the precision of a [Duration].
const Duration oneMicrosecond = Duration(microseconds: 1);

/// TEST FIXTURE, INVENTED: what the run stores and reads back of a start
/// instant: whole milliseconds since the epoch, read as UTC
/// (lib/data/db/drift_local_database.dart, saveStepTimer and the reading of
/// an answer).
DateTime storedInstant(DateTime instant) => DateTime.fromMillisecondsSinceEpoch(
  instant.toUtc().millisecondsSinceEpoch,
  isUtc: true,
);

/// TEST FIXTURE, INVENTED: what the run stores and reads back of a time
/// held: whole milliseconds.
Duration storedHeld(Duration held) =>
    Duration(milliseconds: held.inMilliseconds);

/// TEST FIXTURE, INVENTED: a step row with [roles] and [durations].
ChecklistRow inventedRow(
  String id, {
  List<Decided<StepRole>> roles = const [],
  List<StepDuration> durations = const [],
}) => ChecklistRow(
  id: 'invented.$id',
  kind: const Known(RowKind.step),
  text: const [],
  roles: roles,
  durations: durations,
);

/// TEST FIXTURE, INVENTED: a list of one section holding [rows].
ChecklistList inventedList(List<ChecklistRow> rows) => ChecklistList(
  id: 'invented.L1',
  title: Known(LocalizedText(const {'en': 'Invented'})),
  kind: const Known(ListKind.checklist),
  version: 1,
  madeFrom: const [],
  headers: const [],
  sections: [Section(id: 'invented.S1', title: const Known(null), rows: rows)],
);
