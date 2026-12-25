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

// FIELD-60: the sentence of his "all yes" of 2026-12-25 to W19, from his
// answer F6 (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md,
// W19: "the label is internal (for us to idenitfy the field)"), written at
// the end of line 76 of REQUIREMENTS.md by round A.
//
// The label of line 76 is the internal name of a field: in the checklist
// file, the permanent identifier of a row, of a value, of a worksheet and of
// its columns (docs/content/FORMAT.md, "Identifiers": "In the shipped file,
// the identifier of a step or of a value is the identifier of the model, a
// point, and the R or V: sidewinder.R12, sidewinder.V4"). It is NOT the
// `Label` key of a sheet, which is "the text the diver reads beside the
// field" (FORMAT.md; docs/step-7/reviews/answers-2026-12-23/
// map-sheets-and-requirements-sentences.md, F6). So this test asks that no
// identifier of the view is drawn, nor said to a screen reader.
//
// On the REAL shipped Sidewinder list as the real runs repository gives it
// (test/ui/run/real_sidewinder_reads.dart), in each of its states, with the
// real routes and the parts of M6, on a phone of 412 x 915 dp, in the five
// languages; and on the final confirmation of the run in which nothing is
// typed, which names every step and every value that stops the completion.
// The record of a closed run: test/history/history_real_test.dart. TEST
// FIXTURES, INVENTED: what real_sidewinder_reads.dart names as invented.
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';

import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show Tick;

import '../../data/repositories/runs_repository_support.dart'
    show RunsFixture, expectQuoted;
import '../../support/app_fixtures.dart';
import '../run_closing/closing_fixtures.dart';
import 'real_sidewinder_reads.dart';

// FIELD-60
const field60 =
    'The label is internal, for us to identify the field: the diver never '
    'sees it.';

/// The internal names of the fields of [view]: the identifiers of its
/// sections, rows, values, options, worksheets and columns.
Set<String> identifiersOf(RunView view) => {
  for (final s in view.sections) s.id,
  for (final r in view.rows) ...[
    r.key,
    for (final v in r.values) ...[v.valueKey, for (final o in v.options) o.id],
    for (final w in r.worksheets) ...[
      w.worksheetId,
      for (final c in w.columns) c.columnId,
    ],
  ],
};

/// The form of an identifier of a shipped file, a question aside (a
/// question is not the name of a field): the key of a model or of a sheet,
/// a point, capital letters and a number (FORMAT.md, "Identifiers").
final RegExp identifierForm = RegExp(
  r'(?<![A-Za-z0-9])[a-z][a-z0-9-]*\.(?!Q[0-9])[A-Z]+[0-9]+',
);

/// Every text drawn under [of], also out of view.
List<String> drawnTexts(Finder of) => [
  for (final element
      in find
          .descendant(
            of: of,
            matching: find.byType(RichText, skipOffstage: false),
            skipOffstage: false,
          )
          .evaluate())
    (element.widget as RichText).text.toPlainText(),
];

/// Everything a screen reader is given: the label, value, hint and tooltip
/// of every node of the semantics of the views.
List<String> spokenTexts(WidgetTester tester) {
  final out = <String>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    out.addAll([data.label, data.value, data.hint, data.tooltip]);
    node.visitChildren(visit);
    return true;
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return out.where((t) => t.isNotEmpty).toList();
}

/// Fails if one of [texts] holds one of [identifiers] or a text of the form
/// of an identifier.
void expectNoIdentifier(List<String> texts, Set<String> identifiers) {
  expect(texts, isNotEmpty);
  expect(identifiers, isNotEmpty);
  for (final text in texts) {
    for (final id in identifiers) {
      expect(text, isNot(contains(id)), reason: 'the internal name $id');
    }
    expect(identifierForm.hasMatch(text), isFalse, reason: text);
  }
}

/// The run of the real repository with every mandatory step ticked and
/// nothing typed: each value that the completion asks for stops it.
Future<RunRead> _allTicked() async {
  final fx = await RunsFixture.open();
  final id = await fx.start();
  for (final row in (await fx.view(id)).rows) {
    if (row.step?.tick == const Known(Tick.mandatory)) {
      expect(
        await fx.runs.saveStepState(id, row.key, AnswerState.passed),
        const Saved(),
      );
    }
  }
  final view = await fx.view(id);
  expect(await fx.runs.cancel(id), const RunCancelled());
  return RunOpened(view);
}

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  test('the identifiers of the shipped Sidewinder list have the form that '
      'the test looks for', () {
    for (final id in ['sidewinder.R12', 'sidewinder.V4', 'cell-types.WP24']) {
      expect(identifierForm.hasMatch('Text $id text'), isTrue, reason: id);
    }
    expect(identifierForm.hasMatch('sidewinder.Q18'), isFalse);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final state in RealRunState.values) {
      testWidgets('FIELD-60, REQUIREMENTS.md line 76: "$field60": '
          '${locale.languageCode}, ${state.name}: no internal name of a '
          'field of the shipped Sidewinder list is drawn on the run screen, '
          'nor given to a screen reader', (tester) async {
        expectQuoted(field60);
        phone(tester);
        final semantics = tester.ensureSemantics();
        final reads = await realSidewinderReads(tester);
        final view = changedAt(reads[state]!, systemNow());
        final ids = identifiersOf(view);
        for (final id in ids) {
          expect(identifierForm.hasMatch(id), isTrue, reason: id);
        }
        await startApp(
          tester,
          storeWithDisclaimerSkipped(),
          data: FixedApplicationData(runs: fakeRunsWith(view)),
          clock: closingNow,
          locale: locale,
        );
        await openTheRun(tester);
        expect(find.byType(RunScreen), findsOneWidget);
        expectNoIdentifier(drawnTexts(find.byKey(const Key('runList'))), ids);
        expectNoIdentifier(spokenTexts(tester), ids);
        semantics.dispose();
      });
    }
  }

  for (final ticked in [false, true]) {
    final what = ticked
        ? 'every mandatory step ticked and nothing typed: each value missing'
        : 'nothing ticked nor typed: each step not answered';
    testWidgets('FIELD-60, REQUIREMENTS.md line 76: "$field60": the final '
        'confirmation of a run of the shipped Sidewinder list, $what, names '
        'what stops the completion with no internal name, drawn or given to '
        'a screen reader', (tester) async {
      expectQuoted(field60);
      phone(tester);
      final semantics = tester.ensureSemantics();
      final read = ticked
          ? (await tester.runAsync(_allTicked))!
          : (await realSidewinderReads(tester))[RealRunState.ready]!;
      final view = changedAt(read, systemNow());
      expect(
        view.blockers.map((b) => b.kind).toSet(),
        ticked
            ? contains(RunBlockerKind.valueMissing)
            : contains(RunBlockerKind.stepNotAnswered),
      );
      final runs = fakeRunsWith(view);
      await startOnRun(tester, runs);
      await touchBigButton(tester);
      expect(find.byType(RunConfirmationScreen), findsOneWidget);
      final ids = identifiersOf(view);
      expectNoIdentifier(drawnTexts(find.byType(RunConfirmationScreen)), ids);
      expectNoIdentifier(spokenTexts(tester), ids);
      semantics.dispose();
    });
  }
}
