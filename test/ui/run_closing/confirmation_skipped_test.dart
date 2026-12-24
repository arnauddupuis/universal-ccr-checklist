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

// The skipped steps of the final confirmation while something stops the
// completion (decision D73 (f)): the view gives the optional steps that a
// completion would record as skipped only when nothing stops it
// (RunView.skippedAtCompletion is empty while there are blockers), and a
// device showed "None." under the skipped steps with optional steps left
// unanswered (docs/step-7/trip-device-pictures.md, "WHAT LOOKS WRONG",
// point 8; pictures 72-closing-final-3.png, 121-200-final-critical.png).
// While something stops the completion, the section lists the steps the
// diver marked as skipped and says that the optional steps left unanswered
// will be listed once nothing stops the completion; with nothing that stops
// it, it is as before.
//
// On the whole application with the fake runs repository and the INVENTED
// views of test/ui/run/run_fixtures.dart (their keys and texts say
// "fixture").
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';

import 'closing_fixtures.dart';

/// FIELD-36, the sentence that the section is about.
const String _line86 =
    'FIELD-36, REQUIREMENTS.md line 86: "An optional step left unanswered '
    'when the checklist is completed is recorded as skipped."';

/// TEST FIXTURE: one thing that stops the completion.
const List<RunBlocker> _blocker = [
  RunBlocker(kind: RunBlockerKind.stepNotAnswered, stepKey: 'fixture.R8'),
];

/// The optional steps of the INVENTED view.
List<String> _optional() => [
  for (final row in sidewinderShapedView().rows)
    if (row.step?.tick == const Known(Tick.optional)) row.key,
];

Future<void> _confirm(WidgetTester tester, RunView view) async {
  await startOnRun(tester, fakeRunsWith(view));
  await touchBigButton(tester);
  expect(find.byType(RunConfirmationScreen), findsOneWidget);
}

double _top(WidgetTester tester, Finder f) => tester.getTopLeft(f).dy;

/// The lines drawn between the heading of the skipped steps and the line
/// that says that a completed checklist can no longer be changed.
List<String> _skippedSection(WidgetTester tester) {
  final from = _top(tester, find.text(en.closingSkippedHeading));
  final to = _top(tester, find.text(en.closingNoChangeAfter));
  final lines = <(double, String)>[];
  for (final element in find.byType(Text).evaluate()) {
    final text = (element.widget as Text).data;
    if (text == null) continue;
    final y = tester.getTopLeft(find.byWidget(element.widget)).dy;
    if (y > from && y < to) lines.add((y, text));
  }
  lines.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final (_, text) in lines) text];
}

void main() {
  testWidgets('$_line86: while something stops the completion and no step '
      'is marked skipped, the section says that the optional steps left '
      'unanswered will be listed once nothing stops the completion; never '
      '"None.", never the sentence of the completion', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    addTearDown(tester.view.reset);
    final view = withBlockers(completableView(), _blocker);
    expect(view.skippedAtCompletion, isEmpty);
    expect(_optional(), isNotEmpty);
    await _confirm(tester, view);
    final section = _skippedSection(tester);
    expect(section, [en.closingSkippedOnceUnblocked]);
    expect(find.text(en.closingSkippedNote), findsNothing);
  });

  testWidgets('$_line86: while something stops the completion, a step the '
      'diver marked as skipped is listed, with the same line; the optional '
      'steps left unanswered are not', (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    addTearDown(tester.view.reset);
    final marked = _optional().first;
    final view = withBlockers(
      completableView(states: {marked: AnswerState.skipped}),
      _blocker,
    );
    await _confirm(tester, view);
    expect(
      find.byKey(const Key('closingSkippedOnceUnblocked')),
      findsOneWidget,
    );
    expect(find.byKey(ValueKey('closingSkipped.$marked')), findsOneWidget);
    for (final other in _optional().skip(1)) {
      expect(find.byKey(ValueKey('closingSkipped.$other')), findsNothing);
    }
    final section = _skippedSection(tester);
    expect(section.first, en.closingSkippedOnceUnblocked);
    expect(section, hasLength(2));
    expect(section, isNot(contains(en.closingNone)));
    expect(find.text(en.closingSkippedNote), findsNothing);
  });

  testWidgets('$_line86: with nothing that stops the completion, as before: '
      'the sentence of the completion, then the optional steps left '
      'unanswered and the steps marked skipped, as the view lists them', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    addTearDown(tester.view.reset);
    final marked = _optional().first;
    final view = completableView(states: {marked: AnswerState.skipped});
    expect(view.blockers, isEmpty);
    expect(view.skippedAtCompletion, isNotEmpty);
    await _confirm(tester, view);
    final section = _skippedSection(tester);
    expect(section.first, en.closingSkippedNote);
    expect(find.byKey(ValueKey('closingSkipped.$marked')), findsOneWidget);
    for (final key in view.skippedAtCompletion) {
      expect(find.byKey(ValueKey('closingSkipped.$key')), findsOneWidget);
    }
    expect(find.byKey(const Key('closingSkippedOnceUnblocked')), findsNothing);
  });

  testWidgets('with nothing that stops the completion and nothing to skip: '
      '"None." under the sentence of the completion, as before', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    addTearDown(tester.view.reset);
    final view = completableView(
      states: {for (final key in _optional()) key: AnswerState.passed},
    );
    expect(view.skippedAtCompletion, isEmpty);
    await _confirm(tester, view);
    expect(_skippedSection(tester), [en.closingSkippedNote, en.closingNone]);
    expect(find.byKey(const Key('closingSkippedOnceUnblocked')), findsNothing);
  });
}
