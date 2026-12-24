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

// Where the three notes of the shipped Sidewinder list that are shown with a
// step start (decision D87 (d): task A of wave 1 moved them; "the place of
// the three child notes of the Sidewinder ... is held by no test";
// docs/step-7/reviews/m5/wave-1b-review-a.md, "Should" 5): each note is set
// in one level from the TEXT of its step, not under the box of its step
// (lib/ui/run/run_rows.dart, RunRow: "A row with no box under another row
// ... starts where the text of a row with a box of its level starts").
//
// The notes and their steps, from docs/content/sidewinder.md: R50 ("Parent:
// R11"), R36 ("Parent: R35"), R51 ("Parent: R42"). On the run screen of the
// REAL shipped list as the real runs repository gives it
// (real_sidewinder_reads.dart), on Arnaud's phone 412 dp wide (decision
// D86), at 100% and 200% text; the screen is made tall so that every row is
// built at once. TEST FIXTURES, INVENTED: what real_sidewinder_reads.dart
// names as invented.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';

import '../../support/fake_runs_repository.dart';
import '../screen_cases/screen_case.dart' show screenCaseNow;
import 'real_sidewinder_reads.dart';
import 'run_fixtures.dart';

/// The notes of the shipped list shown with a step, and their step.
const List<(String, String)> _notes = [
  ('sidewinder.R50', 'sidewinder.R11'),
  ('sidewinder.R36', 'sidewinder.R35'),
  ('sidewinder.R51', 'sidewinder.R42'),
];

Finder _row(String key) =>
    find.byWidgetPredicate((w) => w is RunRow && w.row.key == key);

void main() {
  test('the sheet gives each of the three notes its step', () {
    final sheet = File('docs/content/sidewinder.md').readAsStringSync();
    for (final (note, step) in _notes) {
      final id = note.substring('sidewinder.'.length);
      final parent = step.substring('sidewinder.'.length);
      expect(
        sheet,
        contains('#### $id\n- Kind: note\n- Parent: $parent\n'),
        reason: note,
      );
    }
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('decision D87 (d), text at ${(scale * 100).round()}%: each '
        'note shown with a step (R50 under R11, R36 under R35, R51 under '
        'R42) starts one level in from the TEXT of its step, not under its '
        'box, and the step itself does not move', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(412, 40000);
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final reads = await realSidewinderReads(tester);
      final view = changedAt(reads[RealRunState.ready]!, screenCaseNow());
      await pumpRunScreen(
        tester,
        FakeRunsRepository()..runs[fixtureRunId] = RunOpened(view),
      );
      final firstStep = view.rows.firstWhere((r) => r.number != null).key;
      final boxColumn = tester
          .getTopLeft(find.byKey(ValueKey('runBox.$firstStep')))
          .dx;
      for (final (note, step) in _notes) {
        final parent = view.rows.singleWhere((r) => r.key == step);
        expect(
          view.rows.singleWhere((r) => r.key == note).parentKey,
          step,
          reason: note,
        );
        expect(_row(note), findsOneWidget, reason: note);
        // The step: its box at the column of every step, its numbered text.
        expect(
          tester.getTopLeft(find.byKey(ValueKey('runBox.$step'))).dx,
          boxColumn,
          reason: step,
        );
        final stepText = find.descendant(
          of: _row(step),
          matching: find.byWidgetPredicate(
            (w) => w is Text && (w.data ?? '').startsWith('${parent.number}. '),
          ),
        );
        expect(stepText, findsOneWidget, reason: step);
        final noteText = find
            .descendant(of: _row(note), matching: find.byType(Text))
            .first;
        expect(
          tester.getTopLeft(noteText).dx,
          tester.getTopLeft(stepText).dx + runNestingIndent,
          reason: '$note under $step',
        );
      }
    });
  }
}
