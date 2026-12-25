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

// FIELD-61 on the run screen: the sentence of his "all yes" of 2026-12-25 to
// W20, from his answer R6 (docs/step-7/reviews/answers-2026-12-23/
// proposed-sentences.md, W20), written at the end of line 84 of
// REQUIREMENTS.md by round A. The real runs repository keeps those ticks,
// refuses the completion until the millivolts in air are filled, and
// completes once they are (test/data/repositories/
// r6_millivolts_in_air_later_test.dart); this test shows that the SCREEN
// lets the diver tick them: no box of a step after the millivolts in air is
// held back while they are empty.
//
// On the REAL shipped Sidewinder list as the real runs repository gives it,
// in two states: nothing typed nor ticked (test/ui/run/
// real_sidewinder_reads.dart, its state "ready"), and R11 ticked with its
// millivolts in air empty, which then stop the completion (read here from a
// run of the real repository on a database file, as
// real_sidewinder_reads.dart reads its states); with the real routes, on a
// phone of 412 x 915 dp. The millivolts in air are the column C1 of the
// worksheet W1 that row R11 fills ("Fills: W1 C1, C2",
// docs/content/sidewinder.md). It claims nothing for any other value, nor
// for any other unit (docs/step-7/reviews/answers-2026-12-23/
// check-of-the-readings.md, on R6: "The question [...] is about the
// Sidewinder millivolts in air only"). No domain value is typed: which steps
// are mandatory comes from the shipped file. TEST FIXTURES, INVENTED: what
// real_sidewinder_reads.dart and runs_repository_support.dart name as
// invented.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show Tick;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../data/repositories/runs_repository_support.dart'
    show RunsFixture, c1, expectQuoted, r11, rowOf, w1;
import '../run_closing/closing_fixtures.dart';
import 'real_sidewinder_reads.dart';

// FIELD-61
const field61 =
    'On the Sidewinder, while the millivolts in air are empty, the diver can '
    'tick the steps after them and fill the millivolts later.';

/// The run of the real repository with R11 ticked and nothing typed.
Future<RunRead> _r11Ticked() async {
  final fx = await RunsFixture.open();
  final id = await fx.start();
  expect(
    await fx.runs.saveStepState(id, r11, AnswerState.passed),
    const Saved(),
  );
  final view = await fx.view(id);
  expect(await fx.runs.cancel(id), const RunCancelled());
  return RunOpened(view);
}

void main() {
  for (final ticked in [false, true]) {
    final state = ticked
        ? 'R11 ticked, its millivolts in air missing'
        : 'nothing ticked';
    testWidgets('FIELD-61, REQUIREMENTS.md line 84: "$field61": on the run '
        'screen of the real Sidewinder list, $state, the millivolts in air '
        '(C1 at R11) empty: a touch on the box of each step after R11 that '
        'takes a tick (mandatory and optional) sends its tick to the '
        'repository', (tester) async {
      expectQuoted(field61);
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final read = ticked
          ? (await tester.runAsync(_r11Ticked))!
          : (await realSidewinderReads(tester))[RealRunState.ready]!;
      final view = changedAt(read, systemNow());

      // The millivolts in air are empty, at every position; with R11
      // ticked, each of them stops the completion.
      final sheet = rowOf(
        view,
        r11,
      ).worksheets.singleWhere((s) => s.worksheetId == w1);
      final column = sheet.columns.indexWhere((c) => c.columnId == c1);
      expect(column, isNonNegative);
      expect(sheet.lines, isNotEmpty);
      for (final line in sheet.lines) {
        final cell = line.cells[column] as RunWorksheetTyped;
        expect(cell.slot.entry, const RunEntryEmpty());
        expect(cell.slot.blocksCompletion, ticked);
      }
      expect(
        view.blockers.where(
          (b) =>
              b.kind == RunBlockerKind.valueMissing &&
              b.stepKey == r11 &&
              b.valueKey == c1,
        ),
        hasLength(ticked ? sheet.lines.length : 0),
      );

      // Every step after R11 that takes a tick, mandatory AND optional, in
      // the order of the list: the sentence says "the steps after them"
      // (review 1 of round H, Must 2). A sub-step without a tick of its
      // own (Tick.none) has no box and is never ticked.
      final keys = [for (final r in view.rows) r.key];
      final after = [
        for (final r in view.rows.skip(keys.indexOf(r11) + 1))
          if (r.step?.tick == const Known(Tick.mandatory) ||
              r.step?.tick == const Known(Tick.optional))
            r.key,
      ];
      expect(after, isNotEmpty);
      // The shipped list has optional steps after R11: they are ticked too.
      expect([
        for (final key in after)
          if (rowOf(view, key).step!.tick == const Known(Tick.optional)) key,
      ], isNotEmpty);

      final runs = fakeRunsWith(view);
      await startOnRun(tester, runs);
      expect(find.byType(RunScreen), findsOneWidget);
      for (final key in after) {
        runs.calls.clear();
        await touch(tester, ValueKey('runBox.$key'));
        expect(runs.calls.where((c) => c.startsWith('saveStepState(')), [
          'saveStepState($fixtureRunId, $key, passed)',
        ], reason: key);
      }
    });
  }
}
