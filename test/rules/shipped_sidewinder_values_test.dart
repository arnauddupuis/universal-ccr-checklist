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

// The REAL generated Sidewinder file of assets/checklists/, decoded as
// shipped, after Arnaud's answers of 2026-12-07 (Q41 to Q46, decision D57):
// the rows and values whose state changed in that round, held beside the
// line of the sheet that gives each, and what lib/rules does today with a
// required value on an optional step (decision D46 (a), written in
// docs/content/FORMAT.md, "Values": "A `required` value belongs to its
// step: it is asked when the step is marked as passed. On an optional step
// that is skipped or left unanswered, no value is asked"); and the weight
// V17 of R24, whose unit follows the Metric or Imperial setting since his
// yes to W9 (a) (2026-12-07, decision D46 (h)).
//
// The sheet is a DRAFT, not validated: these tests hold what it says
// today, not a validated fact. Every expected word is read from the sheet;
// the runs, their answers and the number stored are invented fixtures.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'support/shipped.dart';
import 'support/trial.dart';
import 'support/whole_run.dart';

const _folder = 'assets/checklists';
const _sheetPath = 'docs/content/sidewinder.md';

const pre03 =
    'L205: "The Sidewinder checklist gets a real field for the computer '
    'battery voltage (for statistics purposes). Ticking the box is mandatory '
    'and recording the measured voltage is optional."';
// Sentences of REQUIREMENTS.md that decide when a checklist can be
// completed: their requirements are proven by the completion (M7), not by
// the rules, so they are quoted here beside what the rules do, and not
// named.
const mandatoryValue =
    'L84: "If a field is marked mandatory, a value is needed to move '
    'forward: a checklist cannot be completed while a mandatory value is '
    'missing."';
const optionalStep =
    'L85: "a checklist can be completed with a step left unanswered if and '
    'only if that step is marked optional."';
// What the Metric or Imperial setting changes: the origin of the unit of
// the weight V17 on the sheet. Its requirement belongs to the settings
// (M4), proven on a screen, so it is quoted here and not named.
const weightBySetting =
    'L37: "the Imperial setting only changes depths to feet and weights to '
    'pounds (lb)."';

void main() {
  final cellTypes = shippedCellTypes();
  final appTexts = decodeAppTextsFileText(
    File('$_folder/app-texts.json').readAsStringSync(),
  ).file!;
  final text = File('$_folder/sidewinder.json').readAsStringSync();
  final sidewinder = decodeModelFileText(
    text,
    origin: ChecklistOrigin.shipped,
    cellTypes: cellTypes,
    appTexts: appTexts,
  ).file!.file;
  final model = sidewinder.model.id;
  final rows = {
    for (final l in sidewinder.lists)
      for (final r in rowsOf(l)) r.id: (l, r),
  };

  /// The words of a value line "- Value Vn: <type>, <unit>, <required or
  /// optional>" of the sheet (FORMAT.md, "Values").
  ({String type, String unit, String need}) valueWords(String line) {
    final m = RegExp(r'^- Value V\d+: (.+), (.+), (required|optional)$')
        .firstMatch(line);
    expect(m, isNotNull, reason: line);
    return (type: m![1]!, unit: m[2]!, need: m[3]!);
  }

  /// The tick that the line "- Step: <tick>" of the sheet gives.
  Tick tickOf(String line) {
    expect(line, startsWith('- Step: '));
    return Tick.values.singleWhere(
      (t) => t.wire == line.substring('- Step: '.length),
    );
  }

  /// One answer of [rowId] in [state], with the value [valueKey] stored
  /// when given, with [number] or empty (TEST FIXTURES).
  List<String> judged(
    String rowId,
    AnswerState state, {
    String? valueKey,
    ExactDecimal? number,
  }) {
    final (list, _) = rows[rowId]!;
    return summarise(
      judgeRun(
        RunJudgementInput(
          list: list,
          model: sidewinder,
          cellTypes: cellTypes,
          date: d('2024-06-15'),
          answers: [RunAnswer(answerId: 1, stepKey: rowId, state: state)],
          values: [
            if (valueKey != null)
              RunValue(
                valueId: 1,
                answerId: 1,
                stepKey: rowId,
                valueKey: valueKey,
                number: number,
              ),
          ],
        ),
      ),
    );
  }

  // R15 (V10, sidewinder.Q14 and Q10, answered) and R17 (V20, sidewinder.Q14
  // and Q43, answered on 2026-12-07).
  for (final (code, valueCode) in [('R15', 'V10'), ('R17', 'V20')]) {
    final rowId = '$model.$code';
    final valueId = '$model.$valueCode';

    test('On the real Sidewinder file (draft sheet, not validated), $code '
        'is an optional step whose value $valueCode is required, as its '
        'sheet lines "- Step: optional" and "- Value $valueCode: text, none, '
        'required" say: the file gives the tick and the value as the lines '
        'do', () {
      final stepLine = sheetLine(code, '- Step: ');
      expect(stepLine, '- Step: optional');
      final valueLine = sheetLine(code, '- Value $valueCode: ');
      expect(valueLine, '- Value $valueCode: text, none, required');
      final words = valueWords(valueLine);
      final (_, row) = rows[rowId]!;
      expect(row.tick, Known(tickOf(stepLine)));
      final value = row.values!.valueOrNull!.single;
      expect(value.id, valueId);
      expect(
        value.type,
        Known(ValueType.values.singleWhere((t) => t.wire == words.type)),
      );
      expect(value.unit, const Known<FormatUnit?>(null));
      expect(words.unit, 'none');
      expect(value.required, Known(words.need == 'required'));
      expect(value.limits, isEmpty);
    });

    for (final state in [AnswerState.notAnswered, AnswerState.skipped]) {
      test('Follows decision D46 (a): on the real Sidewinder file, the '
          'optional step $code ${state.name}, its required value $valueCode '
          'empty, is not refused and not judged for its empty field: '
          'judgeRun records nothing and leaves nothing not judged, with no '
          'value in the run and with the value stored empty', () {
        expectQuoted(mandatoryValue);
        expectQuoted(optionalStep);
        expect(tickOf(sheetLine(code, '- Step: ')), Tick.optional);
        expect(judged(rowId, state), isEmpty);
        expect(judged(rowId, state, valueKey: valueId), isEmpty);
      });
    }

    test('Present behaviour, the asking is not in lib/rules: on the real '
        'Sidewinder file, the optional step $code passed with its required '
        'value $valueCode empty records nothing and leaves nothing not '
        'judged. The rules read no "required"; asking for the value of a '
        'passed step before the completion is the run screen\'s, milestone '
        'M5 (decisions D46 (a) and D57 (c))', () {
      expectQuoted(mandatoryValue);
      expect(
        valueWords(sheetLine(code, '- Value $valueCode: ')).need,
        'required',
      );
      expect(judged(rowId, AnswerState.passed), isEmpty);
      expect(judged(rowId, AnswerState.passed, valueKey: valueId), isEmpty);
    });
  }

  test('On the real Sidewinder file (draft sheet, not validated), row R12 '
      'and its values V6 and V7 are in the line "- Removed:" of the sheet '
      '(sidewinder.Q42, answered on 2026-12-07; decision D57 (a)): the file '
      'has no row and no value with those identifiers, and no text names '
      'them', () {
    final removed = _sheet
        .singleWhere((l) => l.startsWith('- Removed: '))
        .substring('- Removed: '.length)
        .split(', ');
    expect(removed, containsAll(['R12', 'V6', 'V7']));
    final ids = {
      for (final l in sidewinder.lists)
        for (final r in rowsOf(l)) ...[
          r.id,
          for (final v in r.values?.valueOrNull ?? const <RowValue>[]) v.id,
        ],
    };
    for (final code in ['R12', 'V6', 'V7']) {
      expect(ids, isNot(contains('$model.$code')), reason: code);
      expect(text, isNot(contains('"$model.$code"')), reason: code);
      expect(text, isNot(contains('{$model.$code}')), reason: code);
      expect(_sheet, isNot(contains('#### $code')), reason: code);
    }
    // Not an empty comparison: the file has rows and values.
    expect(ids, contains('$model.R20'));
  });

  test('PRE-03 $pre03 On the real Sidewinder file (draft sheet, not '
      'validated), R20 keeps its tick, its voltage field and its limit after '
      'R12 was merged into it (decision D57 (a)): its sheet lines "- Step: '
      'mandatory", "- Value V14: battery B1, V, optional" and "- Limit V14: '
      'warning when at or below 1.25 V" are the tick, the value and the '
      'one limit of the file', () {
    expectQuoted(pre03);
    final stepLine = sheetLine('R20', '- Step: ');
    expect(stepLine, '- Step: mandatory');
    final valueLine = sheetLine('R20', '- Value V14: ');
    expect(valueLine, '- Value V14: battery B1, V, optional');
    expect(
      sheetLine('R20', '- Limit V14: '),
      '- Limit V14: warning when at or below 1.25 V',
    );
    final words = valueWords(valueLine);
    final (_, row) = rows['$model.R20']!;
    expect(row.tick, Known(tickOf(stepLine)));
    final value = row.values!.valueOrNull!.single;
    expect(value.id, '$model.V14');
    expect(value.type, const Known(ValueType.battery));
    expect(words.type, 'battery ${value.battery!.split('.').last}');
    expect(
      value.unit,
      Known<FormatUnit?>(
        FormatUnit.values.singleWhere((u) => u.wire == words.unit),
      ),
    );
    expect(value.required, Known(words.need == 'required'));
    // The limit itself, its level, side, edge and number, is held by the
    // test of the battery limit of shipped_files_run_test.dart; here, that
    // it is still there.
    expect(value.limits, hasLength(1));
    expect(value.limits.single, isA<BoundLimit>());
  });

  test('On the real Sidewinder file (draft sheet, not validated), the weight '
      'V17 of R24 is its sheet line "- Value V17: number, kg or lb, required" '
      '(sidewinder.Q9, answered; Arnaud\'s yes to W9 (a) on 2026-12-07, '
      'decision D46 (h)), whose unit by the setting the sheet takes from '
      '$weightBySetting: the file gives V17 no unit of its own and the weight '
      'of the Metric or Imperial setting, kg or lb as FORMAT.md writes it. '
      'Present behaviour of lib/rules: V17 has no limit, and nothing is '
      'judged on it: a number stored for it records nothing and leaves '
      'nothing not judged', () {
    expectQuoted(weightBySetting);
    final valueLine = sheetLine('R24', '- Value V17: ');
    expect(valueLine, '- Value V17: number, kg or lb, required');
    final words = valueWords(valueLine);
    // The sheet cites the sentence beside the value.
    expect(
      _block('R24'),
      contains('  - Origin: REQ "${_quoteOf(weightBySetting)}"'),
    );
    // FORMAT.md, "Values and their limits": the row of the table of the
    // units by the setting that has the word of the sheet, its Metric and
    // its Imperial unit; the Imperial one is the one the sentence names.
    final row = _format.singleWhere((l) => l.startsWith('| `${words.unit}` |'));
    final cells = row.split('|').map((c) => c.trim()).toList();
    expect(words.unit, '${cells[2]} or ${cells[3]}');
    expect(
      _quoteOf(weightBySetting),
      contains('weights to pounds (${cells[3]})'),
    );
    final (_, row24) = rows['$model.R24']!;
    final value = row24.values!.valueOrNull!.single;
    expect(value.id, '$model.V17');
    expect(
      value.type,
      Known(ValueType.values.singleWhere((t) => t.wire == words.type)),
    );
    expect(value.unit, const Known<FormatUnit?>(null));
    // The word the file carries for a weight (FORMAT.md: "the shipped file
    // carries the word `depth` or `weight` for it, never a unit").
    expect(value.unitBySetting, UnitBySetting.weight);
    expect(value.unitBySetting!.wire, 'weight');
    expect(value.required, Known(words.need == 'required'));
    expect(value.limits, isEmpty);
    expect(sheetLine('R24', '- Limit V17: '), '- Limit V17: none');
    // An invented number (TEST FIXTURE).
    expect(
      judged(
        '$model.R24',
        AnswerState.passed,
        valueKey: value.id,
        number: ExactDecimal.parse('7'),
      ),
      isEmpty,
    );
  });
}

/// The Sidewinder content sheet: a DRAFT, not validated by Arnaud.
final List<String> _sheet = File(_sheetPath).readAsLinesSync();

/// The one line of the block of row [code] of the Sidewinder sheet that
/// starts with [start]: the block runs from its title "#### [code]" to the
/// next title. Fails unless there is exactly one.
String sheetLine(String code, String start) {
  final at = _sheet.indexOf('#### $code');
  expect(at, isNonNegative, reason: '$_sheetPath has no block "#### $code"');
  final block = _sheet
      .skip(at + 1)
      .takeWhile((l) => !l.startsWith('#'))
      .where((l) => l.startsWith(start))
      .toList();
  expect(block, hasLength(1), reason: '$_sheetPath, "$code": "$start"');
  return block.single;
}

/// The words between the quotes of [sentence], written `L<n>: "<quote>"`.
String _quoteOf(String sentence) =>
    RegExp(r'^L\d+: "(.*)"$').firstMatch(sentence)![1]!;

/// docs/content/FORMAT.md.
final List<String> _format = File('docs/content/FORMAT.md').readAsLinesSync();

/// The lines of the block of row [code] of the Sidewinder sheet, from its
/// title "#### [code]" to the next title.
List<String> _block(String code) {
  final at = _sheet.indexOf('#### $code');
  expect(at, isNonNegative, reason: '$_sheetPath has no block "#### $code"');
  return _sheet.skip(at + 1).takeWhile((l) => !l.startsWith('#')).toList();
}
