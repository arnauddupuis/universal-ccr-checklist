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

// The contracts of the seams of the runs (decision D63 (c), (e); the review
// of the seams, docs/step-7/reviews/m5/wave-1-review-z.md, "Must" M1 to M4
// and "Should, tonight") are written in the doc comments where the
// implementers of the runs repository, the run screen, the parts, the alerts,
// the closing and the history read them, without talking to each other. A
// contract that a comment no longer says is a contract that no one keeps:
// this test reads each sentence back from its file. The sentences that code
// can hold are held by code too (runs_repository_seams_test.dart: a computed
// cell is never an exact fraction, a timed view always carries a timer).
// No test here proves a requirement.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The doc comments of [path], joined into one text with single spaces.
String _docOf(String path) =>
    File(path)
        .readAsLinesSync()
        .map((l) => l.trim())
        .where((l) => l.startsWith('///'))
        .map((l) => l.substring(3).trim())
        .join(' ');

void main() {
  const repository = 'lib/data/repositories/runs_repository.dart';
  const view = 'lib/data/repositories/run_view.dart';
  const alerts = 'lib/ui/common/timer_alerts.dart';
  const model = 'lib/rules/timer_model.dart';
  const parts = 'lib/ui/run/run_row_parts.dart';

  final contracts = <(String, String, String)>[
    (
      'M1: a run the rules cannot judge reads as unreadable, never as a view '
          'without its judgement',
      repository,
      'When the rules cannot judge a run in progress (they throw on it), '
          '[run] gives [RunUnreadable], never a [RunOpened] whose view has no '
          'judgement',
    ),
    (
      'M1, on the view',
      view,
      'When the rules cannot judge a run in progress (they throw on it), the '
          'read of the run gives `RunUnreadable` (an abort is offered only '
          'for a run in progress), never a view without its judgement',
    ),
    (
      'M2: in a record, a value per cell is placed by what was stored with it',
      view,
      'In a record, a value per cell is placed by the cell and the position '
          'STORED WITH THE VALUE when it was written, never by the cells of '
          'the unit today',
    ),
    (
      'M3: in a record, the judgement of the age of a cell is only what was '
          'recorded',
      view,
      'In a record ([RunRecord]): ALWAYS null. A record shows as the '
          'judgement of the age only what was RECORDED at the closing',
    ),
    (
      'D68 (c): in a record, what the run stored and what is read today',
      view,
      'Every typed value and every recorded warning of a record is what the '
          'run stored. What the closing does not store is computed from the '
          'cells of the unit AS THEY ARE RECORDED TODAY, and is not part of '
          'the fingerprint: the installation date, the age and the dates of '
          'the limits of a cell at row R10 ([RunEntryCellAge]), and the name '
          'of a position that no value of the run is about.',
    ),
    (
      'M4: the second column of the worksheet, once its reading is typed',
      view,
      'once the reading it is computed from is typed, the repository gives '
          'the number as shown ([ShownNumber])',
    ),
    (
      'M4: a column of the worksheet whose display is not decided',
      view,
      'A column whose display a sheet has not decided gives a computation '
          'not done that waits for the question (`ComputationNotDone` with '
          '`WaitsFor`), drawn as a dash and ONE line under the table.',
    ),
    (
      'M4: the second column of the worksheet, while its reading is missing',
      view,
      'while that reading is missing, it gives a computation that waits for a '
          'reading ([ComputationMissing]), drawn as nothing, like every '
          'computed cell',
    ),
    (
      'the timer of a row is built once, by the repository',
      view,
      '**The timer is built ONCE**, by the runs repository: [timer] is what '
          '`rowTimerOf` (lib/rules/timer_model.dart) gives on the run\'s '
          'FROZEN row and FROZEN cell types. A screen or a part never derives '
          'a timer again',
    ),
    (
      'the timer of a row is built once, on the model',
      model,
      '**The timer of a row is built ONCE.** The runs repository calls '
          '[rowTimerOf] on the run\'s FROZEN row and FROZEN cell types',
    ),
    (
      'the slot of a timer alert is the number of its row',
      alerts,
      'Which timer: the NUMBER OF ITS ROW in the view of the run, '
          '`RunRowView.number`',
    ),
    (
      'a timed row with no number gets no alert (the alert)',
      alerts,
      '**A timed row whose number is null gets no alert:** the caller makes '
          'no [TimerAlert] for it',
    ),
    (
      'a timed row with no number gets no alert (the timed view)',
      view,
      'a timed row whose number is null gets no alert',
    ),
    (
      'an unreadable run offers an abort only while it is in progress',
      repository,
      '**An abort is offered only when [RunHead.state] of [head] is '
          '[RunState.inProgress]**',
    ),
    (
      'the keep-going holder: who creates it',
      parts,
      '**Who creates it:** the run screen (task S), ONE for the life of the '
          'screen of a run',
    ),
    (
      'the keep-going holder: who reads and writes it',
      parts,
      '**Who reads and writes it:** the timed step part (task P), with [of] '
          'and [choose], by the key of its step',
    ),
    (
      'the keep-going holder: who reads all of it',
      parts,
      '**Who reads all of it:** the join (task G), before a closing',
    ),
    (
      'the keep-going holder: how long it lives',
      parts,
      'A row that scrolls away and comes back keeps its choice; a screen left '
          'and found again starts with none',
    ),
    (
      'the keep-going holder: a new start resets the choice of its step',
      parts,
      '**A new start of a timer resets the choice of its step:**',
    ),
    (
      'a placeholder shows a value that may be of another row',
      view,
      '**A placeholder** `{<valueKey>}` shows the value of that key, which '
          'may belong to ANOTHER row',
    ),
    (
      'the steps a completion would skip',
      view,
      'The steps that a completion NOW would record as skipped',
    ),
  ];

  for (final (name, path, sentence) in contracts) {
    test('$name ($path)', () {
      expect(_docOf(path), contains(sentence));
    });
  }

  test('no file of the seam exports the timer model but run_view.dart: '
      'runs_repository.dart exports it only through run_view.dart and its '
      'hide list (review of the seams, fault R4)', () {
    final timerModel = RegExp(r"export\s+'[^']*timer_model\.dart'");
    expect(timerModel.allMatches(File(repository).readAsStringSync()), isEmpty);
    expect(timerModel.allMatches(File(view).readAsStringSync()), hasLength(1));
    // Every export of the repository names a file that is not the model.
    final exports = RegExp(
      r"^export\s+'([^']+)'",
      multiLine: true,
    ).allMatches(File(repository).readAsStringSync()).map((m) => m.group(1));
    expect(exports, isNotEmpty);
    for (final target in exports) {
      expect(target, isNot(contains('timer_model')), reason: target);
      expect(target, isNot(contains('rules/')), reason: target);
    }
  });

  test('an abort is offered for an unreadable run only while it is in '
      'progress: the doc of RunUnreadable says no other sentence about an '
      'abort (review of the seams, fault R5)', () {
    final lines = File(repository).readAsLinesSync();
    final at = lines.indexWhere(
      (l) => l.startsWith('final class RunUnreadable'),
    );
    expect(at, isNonNegative);
    var first = at;
    while (first > 0 && lines[first - 1].trim().startsWith('///')) {
      first--;
    }
    final doc = lines
        .sublist(first, at)
        .map((l) => l.trim().substring(3).trim())
        .join(' ');
    final aboutAbort = [
      for (final sentence in doc.split(RegExp(r'(?<=[.!?])\s+')))
        if (sentence.toLowerCase().contains('abort')) sentence,
    ];
    expect(aboutAbort, [
      '**An abort is offered only when [RunHead.state] of [head] is '
          '[RunState.inProgress]**, with the cancel and never a completion '
          '(decision D65 (b); a completion of it gives [CompletionNotJudged]); '
          'a closed run that reads as unreadable offers no control at all (an '
          'abort of it gives [RunAlreadyClosed]).',
    ]);
  });

  test('the view types export the timer model WITHOUT the functions that '
      'build or settle a timer from a row of the file: a screen cannot derive '
      'a timer ($view)', () {
    final directives = RegExp(
      r"export\s+'\.\./\.\./rules/timer_model\.dart'([^;]*);",
    ).allMatches(File(view).readAsStringSync()).toList();
    expect(directives, hasLength(1));
    final hidden = RegExp(r'^\s*hide\s+(.*)$', dotAll: true)
        .firstMatch(directives.single.group(1)!)
        ?.group(1)
        ?.split(',')
        .map((name) => name.trim())
        .toSet();
    expect(hidden, {'rowTimerOf', 'settleTimers', 'timersAtClosing'});
  });
}
