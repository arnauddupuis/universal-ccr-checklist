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

// A run that fills every number of a list of any decoded model file, for
// the tests of the whole function. TEST FIXTURES: the numbers and dates
// given by the tests are invented and never asserted as real values.

import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

/// A cell of the run: its type and dates.
typedef CellSpec = ({
  int position,
  String typeKey,
  CalendarDate? installed,
  MonthDate? manufacture,
});

/// Every row of [list], headers first.
List<ChecklistRow> rowsOf(ChecklistList list) => [
  ...list.headers,
  for (final s in list.sections) ...s.rows,
];

/// A run of [list] in which every number is typed: each value of a numeric
/// or undecided type, for each cell when it is about cells, and each column
/// that a row fills, for each cell. Every row with a tick is answered with
/// [state], and [held] when given. [numbers] gives the numbers in turn,
/// but for the keys of [fixed].
RunJudgementInput wholeRun({
  required ModelFile model,
  required ChecklistList list,
  required CellTypesFile cellTypes,
  required Map<int, CellSpec> cells,
  required CalendarDate date,
  required List<String> numbers,
  Map<String, String> fixed = const {},
  Set<String> options = const {},
  AnswerState state = AnswerState.failed,
  Duration? held,
}) {
  final answers = <RunAnswer>[];
  final values = <RunValue>[];
  var next = 0;
  ExactDecimal number() => ExactDecimal.parse(numbers[next++ % numbers.length]);
  for (final (i, row) in rowsOf(list).indexed) {
    final answerId = i + 1;
    answers.add(
      RunAnswer(
        answerId: answerId,
        stepKey: row.id,
        state: row.tick == null ? AnswerState.notAnswered : state,
        held: held,
      ),
    );
    void add(String key, ValueSubject subject, String? typeKey) => values.add(
      RunValue(
        valueId: values.length + 1,
        answerId: answerId,
        stepKey: row.id,
        valueKey: key,
        subject: subject,
        number: fixed.containsKey(key)
            ? ExactDecimal.parse(fixed[key]!)
            : number(),
        cellTypeKey: typeKey,
      ),
    );
    for (final value in row.values?.valueOrNull ?? const <RowValue>[]) {
      final type = value.type.valueOrNull;
      if (type != null && !type.isNumeric) continue;
      final aboutCells =
          value.perCell ||
          type == ValueType.cellMillivoltsInAir ||
          type == ValueType.cellMillivoltsInOxygen;
      if (aboutCells) {
        for (final MapEntry(:key, value: c) in cells.entries) {
          add(value.id, AboutCell(key), c.typeKey);
        }
      } else if (value.battery != null) {
        add(value.id, AboutBattery(value.battery!), null);
      } else {
        add(value.id, const AboutNothing(), null);
      }
    }
    for (final fill in row.fills) {
      for (final column in fill.columns) {
        for (final MapEntry(:key, value: c) in cells.entries) {
          add(column, AboutCell(key), c.typeKey);
        }
      }
    }
  }
  return RunJudgementInput(
    list: list,
    model: model,
    cellTypes: cellTypes,
    date: date,
    hardwareOptions: options,
    answers: answers,
    values: values,
    cells: {
      for (final MapEntry(:key, value: c) in cells.entries)
        key: RunCell(
          cellId: key,
          position: c.position,
          installationDate: c.installed,
          manufacture: c.manufacture,
        ),
    },
  );
}

/// The limit, rule or general rule that [key] names in the files, or null
/// when it names nothing (docs/step-7/rules.md, 2.4.3).
Object? resolveKey(String key, ModelFile model, CellTypesFile cellTypes) {
  for (final level in cellTypes.levels) {
    if (level.id == key) return level;
  }
  for (final rule in cellTypes.generalRules) {
    if (rule.id == key) return rule;
  }
  final m = RegExp(r'^(.+)#(\w+)\[(\d+)\]$').firstMatch(key);
  if (m == null) return null;
  final owner = m.group(1)!;
  final field = m.group(2)!;
  final i = int.parse(m.group(3)!);
  T? at<T>(List<T> list) => i < list.length ? list[i] : null;
  for (final list in model.lists) {
    for (final row in rowsOf(list)) {
      if (row.id == owner) {
        return switch (field) {
          'rules' => at(row.rules),
          'limitsWithoutValue' => at(row.limitsWithoutValue),
          _ => null,
        };
      }
      for (final value in row.values?.valueOrNull ?? const <RowValue>[]) {
        if (value.id == owner && field == 'limits') return at(value.limits);
      }
    }
  }
  for (final w in model.worksheets) {
    if (w.id == owner && field == 'rules') return at(w.rules);
    for (final c in w.columns) {
      // A column of a printed table has its limits in its own body; a
      // column with a part has limits of its own (decision D47).
      if (c.id == owner && field == 'limits') {
        return at(c.own?.limits ?? c.limits);
      }
    }
  }
  for (final d in cellTypes.definitions) {
    for (final p in d.parts) {
      if (p.id == owner && field == 'limits') return at(p.body.limits);
    }
  }
  return null;
}

/// Every question that an undecided marker of [value] names, deep.
Set<String> questionsIn(Object? value) {
  final out = <String>{};
  void walk(Object? v) {
    switch (v) {
      case Undecided(:final question):
        out.add(question);
      case UndecidedLimit(:final question):
        out.add(question);
      case UndecidedRule(:final question):
        out.add(question);
      case UndecidedDuration(:final question):
        out.add(question);
      case FormatValue(:final props):
        props.forEach(walk);
      case Iterable<Object?>():
        v.forEach(walk);
      case Map<Object?, Object?>():
        v.values.forEach(walk);
    }
  }

  walk(value);
  return out;
}

/// The first question of an undecided marker of [value], in the order of
/// its fields, deep; or null.
String? firstQuestionIn(Object? value) {
  switch (value) {
    case Undecided(:final question):
      return question;
    case UndecidedLimit(:final question):
      return question;
    case UndecidedRule(:final question):
      return question;
    case FormatValue(:final props):
      for (final p in props) {
        final q = firstQuestionIn(p);
        if (q != null) return q;
      }
    case Iterable<Object?>():
      for (final p in value) {
        final q = firstQuestionIn(p);
        if (q != null) return q;
      }
  }
  return null;
}
