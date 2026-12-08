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
          'read of the run gives `RunUnreadable` (only an abort is offered), '
          'never a view without its judgement',
    ),
    (
      'M2: in a record, a value per cell is placed by what was stored with it',
      view,
      'In a record, a value per cell is placed by the cell and the position '
          'STORED WITH THE VALUE when it was written, never by the cells of '
          'the unit today',
    ),
    (
      'M3: in a record, the age of a cell shows only what was recorded',
      view,
      'In a record ([RunRecord]): ALWAYS null. A record shows only what was '
          'RECORDED at the closing',
    ),
    (
      'M4: the computed cells of a worksheet, and the second column',
      view,
      'The SECOND column of the linearity worksheet, whose display the cell '
          'types sheet has not decided (question Q3), is always this case: '
          '`ComputationNotDone` with `WaitsFor` the question Q3, drawn as a '
          'dash per cell and one line that its display is not decided '
          '(decision D61 (i))',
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
}
