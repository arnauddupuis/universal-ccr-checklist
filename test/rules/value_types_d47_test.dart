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

// The two types of value of decision D47 in the rules: a duration in hours
// and minutes, and the age of each cell from its installation that the
// application shows. Neither is a number judged by limits, and the age is
// not judged a second time: the age levels of the cell types judge the age
// of each cell (rules.md, R7; checklist-format.md, "Values"). Every number
// is an invented fixture (support/trial.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';

import 'support/trial.dart';

void main() {
  test('neither type has a quantity of a cell', () {
    expect(quantityOfValue(ValueType.cellAgeFromInstallation), isNull);
    expect(quantityOfValue(ValueType.hoursAndMinutes), isNull);
  });

  test('a number stored for the age of a cell is not judged by the age '
      'levels of its cell type', () {
    final t = Trial()
      ..extraRows = [
        Trial.row(
          'R12',
          values: [
            Trial.value(
              'V12',
              ValueType.cellAgeFromInstallation,
              const Known(FormatUnit.months),
              required: false,
              perCell: true,
            ),
          ],
        ),
      ];
    // 30 months is past the invented LV21 (critical at or above 7 months)
    // of cell 1: a rule that judged this value as an age would raise it.
    final r = Run()..value('R12', 'V12', '30', cell: 1);
    expect(summarise(judgeRun(r.input(t))), isEmpty);
  });

  test('a number stored for a duration in hours and minutes raises '
      'nothing', () {
    final t = Trial()
      ..extraRows = [
        Trial.row(
          'R12',
          values: [
            Trial.value(
              'V12',
              ValueType.hoursAndMinutes,
              const Known(null),
              required: false,
            ),
          ],
        ),
      ];
    final r = Run()..value('R12', 'V12', '0');
    expect(summarise(judgeRun(r.input(t))), isEmpty);
  });
}
