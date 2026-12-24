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

// The canonical form of a closed run and its hash (docs/step-7/database.md,
// "The hash of a closed run"), as a pure function.
//
// The plan, "Technical choices", Immutability: "each run stores a hash of
// its content and a frozen copy of the checklist and limits it was run
// with". The hash is what finds a record that changed after it was closed:
// a field that can change without changing the hash is a hole. These tests
// prove that the function is sensitive to every field, not that a record is
// immutable (that is test/data/immutability_test.dart, and the tests of the
// hash in the database, run_hash_storage_test.dart): they name no
// requirement.
//
// Every value here is an invented TEST FIXTURE: no limit, level, duration or
// text of a real rebreather.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/run_hash.dart';

/// An invented closed run: two answers, a value about a cell, a value about a
/// battery, a warning on an answer, a warning on a value with a bound and a
/// warning on that value with a tolerance.
HashedRun inventedRun({
  int unitId = 1,
  int definitionId = 2,
  String definitionKey = 'invented.L1',
  String status = 'completed',
  String? abortReason,
  String date = '2026-01-02',
  String? time = '03:04',
  String? diverName = 'Invented diver',
  String origin = 'app',
  String? notes = 'Invented notes',
  String? location = 'Invented place',
  String? buddy = 'Invented buddy',
  String definitionJson = '{"invented": "fixture"}',
  String cellTypesJson = '[]',
  String appTextsJson = '{"invented": "texts"}',
  int altered = 0,
  String definitionOrigin = 'shipped',
  int unitCellCount = 3,
  List<String> unitHardwareOptions = const ['invented-a', 'invented-b'],
  int startedAt = 1000,
  int lastChangedAt = 2000,
  List<HashedAnswer>? answers,
  List<HashedValue>? values,
  List<HashedWarning>? warnings,
}) => HashedRun(
  unitId: unitId,
  definitionId: definitionId,
  definitionKey: definitionKey,
  status: status,
  abortReason: abortReason,
  date: date,
  time: time,
  diverName: diverName,
  origin: origin,
  notes: notes,
  location: location,
  buddy: buddy,
  definitionJson: definitionJson,
  cellTypesJson: cellTypesJson,
  appTextsJson: appTextsJson,
  altered: altered,
  definitionOrigin: definitionOrigin,
  unitCellCount: unitCellCount,
  unitHardwareOptions: unitHardwareOptions,
  startedAt: startedAt,
  lastChangedAt: lastChangedAt,
  answers: answers ?? inventedAnswers(),
  values: values ?? inventedValues(),
  warnings: warnings ?? inventedWarnings(),
);

List<HashedAnswer> inventedAnswers() => const [
  HashedAnswer(
    id: 10,
    stepKey: 'invented.R1',
    state: 'passed',
    timerStartedAt: 1500,
    heldMs: 60000,
  ),
  HashedAnswer(
    id: 11,
    stepKey: 'invented.R2',
    state: 'failed',
    timerStartedAt: null,
    heldMs: null,
  ),
];

List<HashedValue> inventedValues() => const [
  HashedValue(
    id: 20,
    answerId: 10,
    valueKey: 'mv-air',
    cellId: 5,
    cellPosition: 1,
    cellTypeKey: 'invented-type',
    cellTechnology: 'galvanic',
    batteryName: null,
    numberUnscaled: 950,
    numberScale: 2,
    text: null,
  ),
  HashedValue(
    id: 21,
    answerId: 11,
    valueKey: 'voltage',
    cellId: null,
    cellPosition: null,
    cellTypeKey: null,
    cellTechnology: null,
    batteryName: 'invented battery',
    numberUnscaled: 34,
    numberScale: 1,
    text: 'invented text',
  ),
];

List<HashedWarning> inventedWarnings() => const [
  HashedWarning(
    answerId: 10,
    answerValueId: null,
    level: 'info',
    cause: 'invented-cause',
    limitKey: null,
    limitSide: null,
    limitUnscaled: null,
    limitScale: null,
    limitUnit: null,
    limitNumberRaisesLevel: null,
    limitDistanceUnscaled: null,
    limitDistanceScale: null,
    limitDistanceRaisesLevel: null,
    limitSource: null,
    limitEditedByUser: 0,
  ),
  HashedWarning(
    answerId: null,
    answerValueId: 20,
    level: 'critical',
    cause: 'invented-other-cause',
    limitKey: 'invented-limit',
    limitSide: 'low',
    limitUnscaled: 725,
    limitScale: 2,
    limitUnit: 'mV',
    limitNumberRaisesLevel: 1,
    limitDistanceUnscaled: null,
    limitDistanceScale: null,
    limitDistanceRaisesLevel: null,
    limitSource: 'printed',
    limitEditedByUser: 0,
  ),
  HashedWarning(
    answerId: null,
    answerValueId: 20,
    level: 'warning',
    cause: 'invented-tolerance-cause',
    limitKey: 'invented-tolerance',
    limitSide: null,
    limitUnscaled: 1000,
    limitScale: 2,
    limitUnit: 'mV',
    limitNumberRaisesLevel: null,
    limitDistanceUnscaled: 5,
    limitDistanceScale: 1,
    limitDistanceRaisesLevel: 0,
    limitSource: 'printed',
    limitEditedByUser: 0,
  ),
];

/// [a] with the fields given replaced.
HashedAnswer answerWith(
  HashedAnswer a, {
  String? stepKey,
  String? state,
  int? timerStartedAt,
  int? heldMs,
}) => HashedAnswer(
  id: a.id,
  stepKey: stepKey ?? a.stepKey,
  state: state ?? a.state,
  timerStartedAt: timerStartedAt ?? a.timerStartedAt,
  heldMs: heldMs ?? a.heldMs,
);

/// [v] with the fields given replaced; [clear] names the fields set to null.
HashedValue valueWith(
  HashedValue v, {
  int? id,
  int? answerId,
  String? valueKey,
  int? cellId,
  int? cellPosition,
  String? cellTypeKey,
  String? cellTechnology,
  String? batteryName,
  int? numberUnscaled,
  int? numberScale,
  String? text,
  Set<String> clear = const {},
}) => HashedValue(
  id: id ?? v.id,
  answerId: answerId ?? v.answerId,
  valueKey: valueKey ?? v.valueKey,
  cellId: clear.contains('cellId') ? null : cellId ?? v.cellId,
  cellPosition: cellPosition ?? v.cellPosition,
  cellTypeKey: cellTypeKey ?? v.cellTypeKey,
  cellTechnology: cellTechnology ?? v.cellTechnology,
  batteryName: batteryName ?? v.batteryName,
  numberUnscaled: numberUnscaled ?? v.numberUnscaled,
  numberScale: numberScale ?? v.numberScale,
  text: clear.contains('text') ? null : text ?? v.text,
);

/// [w] with the fields given replaced.
HashedWarning warningWith(
  HashedWarning w, {
  int? answerId,
  int? answerValueId,
  String? level,
  String? cause,
  String? limitKey,
  String? limitSide,
  int? limitUnscaled,
  int? limitScale,
  String? limitUnit,
  int? limitNumberRaisesLevel,
  int? limitDistanceUnscaled,
  int? limitDistanceScale,
  int? limitDistanceRaisesLevel,
  String? limitSource,
  int? limitEditedByUser,
}) => HashedWarning(
  answerId: answerId ?? w.answerId,
  answerValueId: answerValueId ?? w.answerValueId,
  level: level ?? w.level,
  cause: cause ?? w.cause,
  limitKey: limitKey ?? w.limitKey,
  limitSide: limitSide ?? w.limitSide,
  limitUnscaled: limitUnscaled ?? w.limitUnscaled,
  limitScale: limitScale ?? w.limitScale,
  limitUnit: limitUnit ?? w.limitUnit,
  limitNumberRaisesLevel: limitNumberRaisesLevel ?? w.limitNumberRaisesLevel,
  limitDistanceUnscaled: limitDistanceUnscaled ?? w.limitDistanceUnscaled,
  limitDistanceScale: limitDistanceScale ?? w.limitDistanceScale,
  limitDistanceRaisesLevel:
      limitDistanceRaisesLevel ?? w.limitDistanceRaisesLevel,
  limitSource: limitSource ?? w.limitSource,
  limitEditedByUser: limitEditedByUser ?? w.limitEditedByUser,
);

List<T> replacedAt<T>(List<T> list, int index, T Function(T) change) => [
  for (var i = 0; i < list.length; i++) i == index ? change(list[i]) : list[i],
];

HashedRun withAnswer(int i, HashedAnswer Function(HashedAnswer) change) =>
    inventedRun(answers: replacedAt(inventedAnswers(), i, change));

HashedRun withValue(int i, HashedValue Function(HashedValue) change) =>
    inventedRun(values: replacedAt(inventedValues(), i, change));

HashedRun withWarning(int i, HashedWarning Function(HashedWarning) change) =>
    inventedRun(warnings: replacedAt(inventedWarnings(), i, change));

/// For each field of the canonical form, the invented run with that field,
/// and that field only, changed.
final Map<String, HashedRun Function()> changeOfEachField = {
  'run.unitId': () => inventedRun(unitId: 9),
  'run.definitionId': () => inventedRun(definitionId: 9),
  'run.definitionKey': () => inventedRun(definitionKey: 'invented.L2'),
  'run.status': () => inventedRun(status: 'aborted'),
  'run.abortReason': () => inventedRun(abortReason: 'Invented reason'),
  'run.date': () => inventedRun(date: '2026-01-03'),
  'run.time': () => inventedRun(time: '03:05'),
  'run.diverName': () => inventedRun(diverName: 'Another diver'),
  'run.origin': () => inventedRun(origin: 'typed'),
  'run.notes': () => inventedRun(notes: 'Other notes'),
  'run.location': () => inventedRun(location: 'Other place'),
  'run.buddy': () => inventedRun(buddy: 'Other buddy'),
  'run.definitionJson': () =>
      inventedRun(definitionJson: '{"invented": "other"}'),
  'run.cellTypesJson': () => inventedRun(cellTypesJson: '[{}]'),
  'run.appTextsJson': () =>
      inventedRun(appTextsJson: '{"invented": "other texts"}'),
  'run.altered': () => inventedRun(altered: 1),
  'run.definitionOrigin': () => inventedRun(definitionOrigin: 'imported'),
  'run.unitCellCount': () => inventedRun(unitCellCount: 4),
  'run.unitHardwareOptions': () =>
      inventedRun(unitHardwareOptions: const ['invented-a']),
  'run.startedAt': () => inventedRun(startedAt: 1001),
  'run.lastChangedAt': () => inventedRun(lastChangedAt: 2001),
  'answer.stepKey': () =>
      withAnswer(1, (a) => answerWith(a, stepKey: 'invented.R3')),
  'answer.state': () => withAnswer(0, (a) => answerWith(a, state: 'skipped')),
  'answer.timerStartedAt': () =>
      withAnswer(0, (a) => answerWith(a, timerStartedAt: 1501)),
  'answer.heldMs': () => withAnswer(0, (a) => answerWith(a, heldMs: 59999)),
  'value.answer': () => withValue(1, (v) => valueWith(v, answerId: 10)),
  'value.valueKey': () => withValue(0, (v) => valueWith(v, valueKey: 'mv-o2')),
  'value.cellId': () => withValue(0, (v) => valueWith(v, cellId: 6)),
  'value.cellPosition': () =>
      withValue(0, (v) => valueWith(v, cellPosition: 2)),
  'value.cellTypeKey': () =>
      withValue(0, (v) => valueWith(v, cellTypeKey: 'invented-other-type')),
  'value.cellTechnology': () =>
      withValue(0, (v) => valueWith(v, cellTechnology: 'solidState')),
  'value.batteryName': () =>
      withValue(1, (v) => valueWith(v, batteryName: 'other battery')),
  'value.numberUnscaled': () =>
      withValue(0, (v) => valueWith(v, numberUnscaled: 951)),
  // 9.50 written 9.5: the same number, another scale.
  'value.numberScale': () =>
      withValue(0, (v) => valueWith(v, numberUnscaled: 95, numberScale: 1)),
  'value.text': () => withValue(1, (v) => valueWith(v, text: 'other text')),
  'warning.answer': () => withWarning(0, (w) => warningWith(w, answerId: 11)),
  'warning.value': () =>
      withWarning(1, (w) => warningWith(w, answerValueId: 21)),
  'warning.level': () =>
      withWarning(0, (w) => warningWith(w, level: 'warning')),
  'warning.cause': () => withWarning(0, (w) => warningWith(w, cause: 'other')),
  'warning.limitKey': () =>
      withWarning(1, (w) => warningWith(w, limitKey: 'invented-other-limit')),
  'warning.limitSide': () =>
      withWarning(1, (w) => warningWith(w, limitSide: 'high')),
  'warning.limitUnscaled': () =>
      withWarning(1, (w) => warningWith(w, limitUnscaled: 726)),
  'warning.limitScale': () =>
      withWarning(1, (w) => warningWith(w, limitScale: 3)),
  'warning.limitUnit': () =>
      withWarning(1, (w) => warningWith(w, limitUnit: 'V')),
  'warning.limitNumberRaisesLevel': () =>
      withWarning(1, (w) => warningWith(w, limitNumberRaisesLevel: 0)),
  'warning.limitDistanceUnscaled': () =>
      withWarning(2, (w) => warningWith(w, limitDistanceUnscaled: 6)),
  // 0.5 written 0.50: the same distance, another scale.
  'warning.limitDistanceScale': () => withWarning(
    2,
    (w) => warningWith(w, limitDistanceUnscaled: 50, limitDistanceScale: 2),
  ),
  'warning.limitDistanceRaisesLevel': () =>
      withWarning(2, (w) => warningWith(w, limitDistanceRaisesLevel: 1)),
  'warning.limitSource': () =>
      withWarning(1, (w) => warningWith(w, limitSource: 'user')),
  'warning.limitEditedByUser': () =>
      withWarning(1, (w) => warningWith(w, limitEditedByUser: 1)),
};

/// The fields of the table "Fields of version 1" of database.md, in order.
List<String> fieldsOfTheDocument() {
  final text = File('docs/step-7/database.md').readAsStringSync();
  final start = text.indexOf('Fields of version 1:');
  expect(start, isNot(-1), reason: 'the table of database.md');
  final end = text.indexOf('\n\n', text.indexOf('| Field |', start));
  return [
    for (final line in text.substring(start, end).split('\n'))
      if (RegExp(r'^\| `[^`]+` \|').hasMatch(line))
        RegExp(r'`([^`]+)`').firstMatch(line)![1]!,
  ];
}

void main() {
  test('the fields of the canonical form are those of database.md, in the '
      'same order, and each has its change in this test', () {
    expect(fieldsOfTheDocument(), runHashFieldsV1);
    expect(changeOfEachField.keys.toList(), runHashFieldsV1);
  });

  test('a change of any field of the canonical form changes the hash', () {
    final base = runContentHash(inventedRun());
    expect(base, matches(RegExp(r'^[0-9a-f]{64}$')));
    final seen = {base};
    for (final MapEntry(key: field, value: changed)
        in changeOfEachField.entries) {
      final hash = runContentHash(changed());
      expect(hash, isNot(base), reason: field);
      seen.add(hash);
    }
    expect(seen, hasLength(changeOfEachField.length + 1));
  });

  test('null and an empty text differ, and so do a value about a cell and a '
      'value about nothing', () {
    final base = runContentHash(inventedRun());
    expect(runContentHash(inventedRun(notes: '')), isNot(base));
    expect(runContentHash(inventedRun(notes: null)), isNot(base));
    expect(
      runContentHash(inventedRun(notes: '')),
      isNot(runContentHash(inventedRun(notes: null))),
    );
    expect(
      runContentHash(withValue(1, (v) => valueWith(v, clear: {'text'}))),
      isNot(runContentHash(withValue(1, (v) => valueWith(v, text: '')))),
    );
    expect(
      runContentHash(withValue(0, (v) => valueWith(v, clear: {'cellId'}))),
      isNot(base),
    );
  });

  test('the hash depends on the content only: not on the identifiers of the '
      'rows, nor on their order, nor on the order of the hardware '
      'options', () {
    final base = runContentHash(inventedRun());
    // Every row numbered again, the pointers with them.
    final renumbered = inventedRun(
      answers: [
        for (final a in inventedAnswers())
          HashedAnswer(
            id: a.id + 100,
            stepKey: a.stepKey,
            state: a.state,
            timerStartedAt: a.timerStartedAt,
            heldMs: a.heldMs,
          ),
      ],
      values: [
        for (final v in inventedValues())
          valueWith(v, id: v.id + 100, answerId: v.answerId + 100),
      ],
      warnings: [
        for (final w in inventedWarnings())
          HashedWarning(
            answerId: w.answerId == null ? null : w.answerId! + 100,
            answerValueId: w.answerValueId == null
                ? null
                : w.answerValueId! + 100,
            level: w.level,
            cause: w.cause,
            limitKey: w.limitKey,
            limitSide: w.limitSide,
            limitUnscaled: w.limitUnscaled,
            limitScale: w.limitScale,
            limitUnit: w.limitUnit,
            limitNumberRaisesLevel: w.limitNumberRaisesLevel,
            limitDistanceUnscaled: w.limitDistanceUnscaled,
            limitDistanceScale: w.limitDistanceScale,
            limitDistanceRaisesLevel: w.limitDistanceRaisesLevel,
            limitSource: w.limitSource,
            limitEditedByUser: w.limitEditedByUser,
          ),
      ],
    );
    expect(runContentHash(renumbered), base);
    final reversed = inventedRun(
      answers: inventedAnswers().reversed.toList(),
      values: inventedValues().reversed.toList(),
      warnings: inventedWarnings().reversed.toList(),
      unitHardwareOptions: const ['invented-b', 'invented-a'],
    );
    expect(runContentHash(reversed), base);
  });

  test('a pointer to a row that is not in the run is written [], which no '
      'key can be and no run closed by the layer has', () {
    final base = runContentHash(inventedRun());
    final lostAnswer = withValue(0, (v) => valueWith(v, answerId: 99));
    final lostOfWarning = withWarning(0, (w) => warningWith(w, answerId: 99));
    final lostValue = withWarning(1, (w) => warningWith(w, answerValueId: 99));
    // An empty list as an item of a list, not inside a text.
    final emptyList = RegExp(r'[\[,]\[\][,\]]');
    for (final run in [lostAnswer, lostOfWarning, lostValue]) {
      expect(runContentHash(run), isNot(base));
      expect(utf8.decode(canonicalRunFormV1(run)), contains(emptyList));
    }
    expect(
      utf8.decode(canonicalRunFormV1(inventedRun())),
      isNot(contains(emptyList)),
    );
    // A pointer that finds nothing never hashes as one to a step whose key
    // is a text that looks like a marker.
    for (final key in ['unresolved', '[]', '']) {
      final named = inventedRun(
        answers: replacedAt(
          inventedAnswers(),
          0,
          (a) => answerWith(a, stepKey: key),
        ),
      );
      final namedLost = inventedRun(
        answers: replacedAt(
          inventedAnswers(),
          0,
          (a) => answerWith(a, stepKey: key),
        ),
        values: replacedAt(
          inventedValues(),
          0,
          (v) => valueWith(v, answerId: 99),
        ),
      );
      expect(runContentHash(namedLost), isNot(runContentHash(named)));
      final warningLost = inventedRun(
        answers: replacedAt(
          inventedAnswers(),
          0,
          (a) => answerWith(a, stepKey: key),
        ),
        warnings: replacedAt(
          inventedWarnings(),
          0,
          (w) => warningWith(w, answerId: 99),
        ),
      );
      expect(runContentHash(warningLost), isNot(runContentHash(named)));
    }
  });

  test('version 1 of the canonical form never changes: the bytes and the '
      'hash of the invented run are pinned', () {
    // If this test fails, version 1 was changed: every stored hash of it
    // could no longer be checked. Write a version 2 beside it instead.
    expect(
      utf8.decode(canonicalRunFormV1(inventedRun())),
      '["universal-ccr-checklist closed run",1,'
      '[1,2,"invented.L1","completed",null,"2026-01-02","03:04",'
      '"Invented diver","app",'
      '"Invented notes","Invented place","Invented buddy",'
      r'"{\"invented\": \"fixture\"}","[]",'
      r'"{\"invented\": \"texts\"}",0,"shipped",3,'
      '["invented-a","invented-b"],1000,2000],'
      '[["invented.R1","passed",1500,60000],'
      '["invented.R2","failed",null,null]],'
      '[["invented.R1","mv-air",5,1,"invented-type","galvanic",null,950,2,'
      'null],'
      '["invented.R2","voltage",null,null,null,null,"invented battery",34,1,'
      '"invented text"]],'
      '[[["invented.R1"],null,"info","invented-cause",null,null,null,null,'
      'null,null,null,null,null,null,0],'
      '[null,["invented.R1","mv-air",5,null],"critical",'
      '"invented-other-cause","invented-limit","low",725,2,"mV",1,null,null,'
      'null,"printed",0],'
      '[null,["invented.R1","mv-air",5,null],"warning",'
      '"invented-tolerance-cause","invented-tolerance",null,1000,2,"mV",null,'
      '5,1,0,"printed",0]]]',
    );
    // The SHA-256 of the text above, computed outside this code base, by
    // Python's hashlib on 2026-12-06, when version 1, in the last change
    // before it was closed, took the distance of a tolerance as the limit
    // applied of a warning (review of part b of the second wave, database,
    // S5). Before that, the same day: the key of the list and the copy of the
    // application texts file (docs/step-7/seeding.md, "What a run freezes").
    expect(
      runContentHash(inventedRun()),
      'e61d01dfb02fd607350b58ab61195369b5ece734d87bad179e0419602fe4f914',
    );
  });

  test('the canonical JSON text: no space, its own escapes, and nothing but '
      'null, integers, texts and lists', () {
    expect(canonicalJson(null), 'null');
    expect(canonicalJson(-12), '-12');
    expect(canonicalJson(<Object?>[]), '[]');
    expect(canonicalJson([1, 'a', null]), '[1,"a",null]');
    expect(canonicalJson('"\\'), r'"\"\\"');
    expect(canonicalJson('\u0000\n\u001f '), r'"\u0000\u000a\u001f "');
    expect(canonicalJson('é€'), '"é€"');
    // A pair of surrogates is one character, kept; a lone one is escaped.
    expect(canonicalJson('\u{1F600}'), '"\u{1F600}"');
    expect(canonicalJson('a\uD800b'), r'"a\ud800b"');
    expect(canonicalJson('a\uDC00'), r'"a\udc00"');
    expect(canonicalJson('\uD800'), r'"\ud800"');
    for (final other in [true, 1.5, <String, int>{}]) {
      expect(() => canonicalJson(other), throwsArgumentError);
    }
    // Two texts that UTF-8 would make equal stay apart.
    expect(
      runContentHash(inventedRun(notes: '\uD800')),
      isNot(runContentHash(inventedRun(notes: '�'))),
    );
  });

  test('bytes are compared one by one, then by length', () {
    expect(compareBytes([1, 2], [1, 3]), lessThan(0));
    expect(compareBytes([1, 2], [1, 2]), 0);
    expect(compareBytes([1, 2, 0], [1, 2]), greaterThan(0));
    expect(compareBytes([200], [1, 2]), greaterThan(0));
  });
}
