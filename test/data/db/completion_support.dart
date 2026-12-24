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

/// Helpers of the tests that complete a run through `RunCloser`, which
/// refuses a run that the completion rules refuse (task L of the trip
/// build). Every number and text written here is a TEST FIXTURE, invented:
/// no limit, level, duration or text of a real rebreather.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/db/run_reads.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/run_closer.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/rules/completion.dart';

/// An invented text, typed where a value of text or date is asked.
const inventedText = 'Invented text';

/// Invented numbers inside every limit of the invented files "trial" and
/// "F" (test/rules/support/trial.dart), as they are unless a test changes
/// them, for the values and columns of the list `trial.L1` that
/// [answerWhatCompletionAsks] types: nothing is added to what the run
/// records (checked by the tests that use them).
const trialNumbersInsideTheLimits = {
  'trial.V1': '45',
  'trial.V2': '60',
  'trial.V4': '8.15',
  'trial.V5': '9',
  'trial.V6': '9',
  'trial.C1': '45',
  'trial.C3': '121.63',
  'trial.C5': '10',
  'trial.C6': '10',
};

/// The completion check of the run [runId] as the file holds it now, with
/// the snapshot it was made on.
Future<(CompletionCheck, RunSnapshot)> completionOf(
  LocalDatabase db,
  int runId,
) async {
  final snapshot = (await db.runSnapshot(runId))!;
  final frozen = decodeFrozenRun(snapshot.run);
  return (
    checkCompletion(completionInputOf(snapshot.atClosing, frozen)),
    snapshot,
  );
}

/// Answers on the run [runId], in progress, what the completion rules ask
/// before it can be completed, and nothing else: each mandatory step left
/// unanswered is marked passed; then each required value or column that is
/// missing is written, about the cell installed at its position at the date
/// of the run. [numberOf] gives the invented number typed for a value or a
/// column (its step, its key, its position); a value of text or of date gets
/// [inventedText], a choice its first option. Fails the test when the rules
/// ask something else (a question of the sheet, a file that cannot be read).
Future<void> answerWhatCompletionAsks(
  LocalDatabase db,
  int runId, {
  required String Function(String stepKey, String valueKey, int? position)
  numberOf,
}) async {
  for (var round = 0; round < 3; round++) {
    final (check, snapshot) = await completionOf(db, runId);
    if (check.canComplete) return;
    final frozen = decodeFrozenRun(snapshot.run);
    final values = {
      for (final row in rowsOfList(frozen.list))
        for (final v in row.values?.valueOrNull ?? const <RowValue>[]) v.id: v,
    };
    for (final b in check.blockers) {
      switch (b.kind) {
        case CompletionBlockerKind.mandatoryStepUnanswered:
          await db.saveStepState(runId, b.stepKey, StepState.passed);
        case CompletionBlockerKind.requiredValueMissing:
          final position = b.position;
          final ValueSubject subject;
          if (position == null) {
            subject = const NoSubject();
          } else {
            final cells = [
              for (final c in snapshot.cellsAtRunDate)
                if (c.position == position) c,
            ];
            expect(cells, hasLength(1), reason: 'position $position');
            subject = CellSubject(cells.single.id);
          }
          final value = values[b.valueKey];
          final (number, text) = switch (value?.type) {
            Known<ValueType>(value: ValueType.text || ValueType.date) => (
              null,
              inventedText,
            ),
            Known<ValueType>(value: ValueType.choice) => (
              null,
              value!.options.first.id,
            ),
            _ => (
              ExactDecimal.parse(numberOf(b.stepKey, b.valueKey!, position)),
              null,
            ),
          };
          await db.saveValue(
            runId,
            b.stepKey,
            b.valueKey!,
            subject: subject,
            number: number,
            text: text,
          );
        default:
          fail('the completion asks what this helper cannot answer: $b');
      }
    }
  }
  final (check, _) = await completionOf(db, runId);
  expect(check.blockers, isEmpty);
}
