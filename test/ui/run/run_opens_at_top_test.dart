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

// A NEW run opens at its top (decision D73 (c)): a run in which nothing was
// answered or typed yet shows its header (the diver, the date and the time,
// the location...) in view, not its first step with the header out of view
// above it (docs/step-7/trip-device-pictures.md, "WHAT LOOKS WRONG", point
// 5; picture 18-run-top.png). Once a step is answered or a value typed, the
// rule of before holds: the row changed last, else the first step not
// answered (REQUIREMENTS.md, line 169: "it reopens where it was left").
//
// On the REAL shipped Sidewinder list, as the real runs repository gives it
// (a database file seeded from assets/checklists/), handed to the screen
// through the fake runs repository, with the real routes of the
// application, on a phone of 412 x 915 dp. TEST FIXTURES, INVENTED: the
// note typed, the last change of the views (the instant of the clock of the
// phone, given by changedAt of real_sidewinder_reads.dart), and what
// runs_repository_support.dart names as invented (the unit, its cells, the
// day).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../data/repositories/runs_repository_support.dart';
import '../run_closing/closing_fixtures.dart';
import 'real_sidewinder_reads.dart' show changedAt;

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// The new run, and the same run with its first step passed, as the real
/// repository reads them, each last changed at the instant of the clock of
/// the phone ([changedAt]): the screen is opened by the routes of the
/// application, which give it the clock of the phone, so no time has passed
/// since and no box of the offer to redo the positive check shows, whatever
/// the date of the machine (docs/step-7/reviews/m5/
/// wave-1b-correction-review-b.md, "Should be corrected" 3).
Future<(RunView, RunView, String, String)> _views(WidgetTester tester) async {
  final (fresh, answered, first, second) = (await tester.runAsync(() async {
    final fx = await RunsFixture.open();
    final id = await fx.start();
    final fresh = await fx.view(id);
    final steps = [
      for (final row in fresh.rows)
        if (row.step != null) row.key,
    ];
    final first = steps.first;
    expect(
      await fx.runs.saveStepState(id, first, AnswerState.passed),
      isA<Saved>(),
    );
    final answered = await fx.view(id);
    return (fresh, answered, first, steps[1]);
  }))!;
  return (
    changedAt(RunOpened(fresh), systemNow()),
    changedAt(RunOpened(answered), systemNow()),
    first,
    second,
  );
}

/// The box of the offer to redo the positive check.
final Finder _redoOffer = find.byKey(const Key('redoOffer'));

/// The first field of the list: the first field of the header.
final Finder _firstField = find
    .descendant(
      of: find.byKey(const Key('runList')),
      matching: find.byType(TextField),
    )
    .first;

/// The field of the free notes (the one multiline field of the list).
final Finder _notes = find.descendant(
  of: find.byKey(const Key('runList')),
  matching: find.byWidgetPredicate((w) => w is TextField && w.maxLines == null),
);

Rect _list(WidgetTester tester) =>
    tester.getRect(find.byKey(const Key('runList')));

double _offset(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const Key('runList')),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position
    .pixels;

void main() {
  testWidgets('decision D73 (c): a NEW run (nothing answered, nothing typed) '
      'opens at its very top: the first field of the header is on the '
      'screen', (tester) async {
    _phone(tester);
    final (fresh, _, _, _) = await _views(tester);
    expect(
      fresh.rows.every(
        (r) => r.step == null || r.step!.state == AnswerState.notAnswered,
      ),
      isTrue,
    );
    await startOnRun(tester, fakeRunsWith(fresh));
    expect(find.byType(RunScreen), findsOneWidget);
    expect(_redoOffer, findsNothing);
    expect(_offset(tester), 0);
    final field = tester.getRect(_firstField);
    expect(_list(tester).contains(field.topLeft), isTrue, reason: '$field');
    expect(_list(tester).contains(field.bottomRight), isTrue, reason: '$field');
  });

  testWidgets('CHK-27, REQUIREMENTS.md line 169: "it reopens where it was '
      'left": a run with ONE step answered and no row kept as changed '
      'opens, as before, at its first step not answered, the header out of '
      'view above it', (tester) async {
    _phone(tester);
    final (_, answered, first, second) = await _views(tester);
    expect(rowOf(answered, first).step!.state, AnswerState.passed);
    await startOnRun(tester, fakeRunsWith(answered));
    expect(_redoOffer, findsNothing);
    expect(_offset(tester), greaterThan(0));
    final list = _list(tester);
    expect(
      list.contains(tester.getCenter(find.byKey(ValueKey('runBox.$second')))),
      isTrue,
    );
    expect(tester.getRect(_firstField).bottom, lessThanOrEqualTo(list.top));
  });

  testWidgets('CHK-27, REQUIREMENTS.md line 169: "it reopens where it was '
      'left": a new run in which a value was typed and no step answered '
      'reopens at the row changed last (the free notes), not at its top', (
    tester,
  ) async {
    _phone(tester);
    final (fresh, _, _, _) = await _views(tester);
    await startOnRun(tester, fakeRunsWith(fresh));
    expect(_redoOffer, findsNothing);
    await tester.ensureVisible(_notes);
    await tester.pumpAndSettle();
    await tester.enterText(_notes, 'Invented note');
    await tester.pumpAndSettle();
    // Left, then opened again from the home screen.
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsNothing);
    await openTheRun(tester);
    expect(find.byType(RunScreen), findsOneWidget);
    expect(_redoOffer, findsNothing);
    final list = _list(tester);
    expect(list.contains(tester.getCenter(_notes)), isTrue);
    expect(tester.getRect(_firstField).bottom, lessThanOrEqualTo(list.top));
  });
}
