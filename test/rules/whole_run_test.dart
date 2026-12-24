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

// judgeRun on a whole run of the invented files of the format tests
// (test/data/format/fixtures.dart): a checklist with limits of every form,
// worksheets, rules, hardware, undecided parts, and cells of two types and
// of several ages. Every number and date is an invented fixture.

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/judge_run.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import '../data/format/fixtures.dart' as format;
import 'support/trial.dart';
import 'support/whole_run.dart';

void main() {
  final loaded = format.decodeWithFiles(format.fullModelJson()).file!;
  final model = loaded.file;
  final cellTypes = format.cellTypesFile();
  final list = model.lists.first;

  RunJudgementInput run({
    Set<String> options = const {},
    AnswerState state = AnswerState.failed,
    String date = '2024-06-15',
  }) => wholeRun(
    model: model,
    list: list,
    cellTypes: cellTypes,
    date: d(date),
    numbers: const ['1.2', '7.4', '0', '12.5', '3.33', '-2'],
    fixed: const {'trial.V2': '1.2'},
    options: options,
    state: state,
    held: const Duration(seconds: 3),
    cells: {
      1: (
        position: 1,
        typeKey: 'cell-types.CT1',
        installed: d('2020-01-15'),
        manufacture: const MonthDate(2019, 6),
      ),
      2: (
        position: 2,
        typeKey: 'cell-types.CT2',
        installed: d('2024-05-01'),
        manufacture: null,
      ),
      3: (
        position: 3,
        typeKey: 'cell-types.CT1',
        installed: null,
        manufacture: const MonthDate(2023, 2, 28),
      ),
      4: (
        position: 4,
        typeKey: 'cell-types.CT2',
        installed: d('2016-02-29'),
        manufacture: const MonthDate(2016, 1, 31),
      ),
    },
  );

  final inputs = [
    run(),
    run(options: {'trial.O1', 'trial.O2'}),
    run(state: AnswerState.passed, date: '2031-12-31'),
    run(date: '2000-01-01'),
  ];

  test('judges every run without throwing, the same way twice', () {
    for (final input in inputs) {
      final first = judgeRun(input);
      expect(judgeRun(input), first);
      expect(first.warnings, isNotEmpty);
      expect(first.notJudged, isNotEmpty);
    }
  });

  test('every warning names a limit of the files and a value or an answer '
      'of the run', () {
    for (final input in inputs) {
      final judged = judgeRun(input);
      final answers = {for (final a in input.answers) a.answerId};
      final values = {for (final v in input.values) v.valueId: v};
      for (final w in judged.warnings) {
        expect(
          resolveKey(w.limit.key, model, cellTypes),
          isNotNull,
          reason: w.limit.key,
        );
        expect(answers, contains(w.place.answerId), reason: summary(w));
        final valueId = w.place.valueId;
        if (valueId != null) {
          expect(values[valueId]!.answerId, w.place.answerId);
        }
        switch (w.limit.form) {
          case LimitForm.bound || LimitForm.comparison:
            expect(w.limit.side, isNotNull);
            expect(w.limit.number, isNotNull);
            expect(w.limit.numberRaises, isNotNull);
            expect(w.limit.distance, isNull);
          case LimitForm.tolerance || LimitForm.answerTolerance:
            expect(w.limit.side, isNull);
            expect(w.limit.number, isNotNull);
            expect(w.limit.distance, isNotNull);
          case LimitForm.none:
            expect(w.limit.number, isNull);
            // A failed step and a time held are about an answer; every
            // other warning of this form is about a value.
            expect(
              w.place.valueId == null,
              {
                WarningCause.failedStep,
                WarningCause.timedTestStopped,
              }.contains(w.cause),
            );
        }
      }
    }
  });

  const namedRules = {
    failedOptionalLevelRule,
    failedMandatoryLevelRule,
    missingManufactureLevelRule,
    stoppedTestLevelRule,
    stoppedCheckLevelRule,
    missingInstallationLevelRule,
    solidStateZeroLevelRule,
  };

  test('everything not judged waits for a question of the files, or says '
      'why', () {
    final asked = {...questionsIn(model), ...questionsIn(cellTypes)};
    for (final input in inputs) {
      for (final n in judgeRun(input).notJudged) {
        expect((n.question == null) != (n.reason == null), isTrue);
        if (n.question != null) {
          expect(asked, contains(n.question), reason: summaryNotJudged(n));
        }
        final what = n.what;
        // A general rule that the code names may be absent from the file:
        // the entry then names it all the same.
        if (what != null && !namedRules.contains(what)) {
          expect(
            resolveKey(what, model, cellTypes),
            isNotNull,
            reason: summaryNotJudged(n),
          );
        }
      }
    }
  });

  test('some entries of the invented run, as the rules give them', () {
    final none = summarise(judgeRun(inputs[0]));
    // V2 = 1.2 V: below the invented 1.5 V (a warning); the critical limit
    // needs the option O1, absent; the third limit is undecided (Q4).
    expect(none, contains('warning/valueLimit/trial.V2#limits[0] @R6.V2 B1'));
    expect(none, contains('nj trial.V2#limits[2]/trial.Q4 @R6.V2 B1'));
    final withO1 = summarise(judgeRun(inputs[1]));
    expect(
      withO1,
      contains('critical/valueLimit/trial.V2#limits[1] @R6.V2 B1'),
    );
    // The invented file has no general rule for a failed mandatory step.
    expect(none, contains('nj cell-types.GR9/generalRuleMissing @R6'));
    // Cell 2 has no manufacture date and the invented file has no rule for
    // the level of that warning.
    expect(
      none.where((s) => s.startsWith('nj cell-types.GR7/generalRuleMissing')),
      isNotEmpty,
    );
    // A run dated before every installation judges no age.
    final early = judgeRun(inputs[3]);
    expect(
      early.warnings.where((w) => w.cause == WarningCause.cellAge),
      isEmpty,
    );
  });
}
