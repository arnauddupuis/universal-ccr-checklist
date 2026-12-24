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

// A touch on what stops the completion leads to ITS step (decision D73 (b)),
// on the REAL shipped Sidewinder list (a list as long as the real one:
// test/ui/run/real_sidewinder_reads.dart), with the real routes of the
// application (RunRoutes.openRun brings the screen of the run back from
// under the final confirmation), on a phone of 412 x 915 dp with a
// navigation bar of 48.
//
// What a device showed (docs/step-7/trip-device-pictures.md, "WHAT LOOKS
// WRONG", point 3; picture 73-closing-goto-step9.png): the diver had typed
// the free notes at the end of the list, touched the big button, then the
// card of step 9 on the final confirmation: the run came back at step 34,
// at the end of the list. THE CAUSE, as this test proved it on the code
// before the correction: with no field focused, the row asked came into
// view (the case "nothing focused" below passed); with the free notes
// focused, the row asked was 14 865 px above the screen. The field that
// had the focus when the confirmation was pushed takes it back when the run
// screen is on top again, and a text field that takes the focus brings
// itself into view after the frame, over the row asked. Not the place
// where the run was left: it is applied once, when the screen opens.
//
// TEST FIXTURES, INVENTED: the note typed, and what real_sidewinder_reads.dart
// names as invented. No value of a sheet is typed here: the steps are those
// the view gives as stopping the completion.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';

import '../run_closing/closing_fixtures.dart';
import 'real_sidewinder_reads.dart';

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp, with a navigation bar of 48.
const Size _phone = Size(412, 915);
const double _bar = 48;

void _phoneWithABar(WidgetTester tester) {
  tester.view.physicalSize = _phone;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(bottom: _bar);
  tester.view.viewPadding = const FakeViewPadding(bottom: _bar);
  addTearDown(tester.view.reset);
}

/// TEST FIXTURE, INVENTED: what the diver typed in the free notes.
const String _note = 'Invented note: typed before the big button';

/// The field of the free notes (the one multiline field of the list).
final Finder _notes = find.descendant(
  of: find.byKey(const Key('runList')),
  matching: find.byWidgetPredicate((w) => w is TextField && w.maxLines == null),
);

/// The first field of the list: the first field of the header.
final Finder _firstField = find
    .descendant(
      of: find.byKey(const Key('runList')),
      matching: find.byType(TextField),
    )
    .first;

/// Focuses [field] and types [text] in it, as the diver would.
Future<void> _typeIn(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

/// The box of the step [key] is whole on the screen, inside the list and
/// above the navigation bar.
void _whollyInView(WidgetTester tester, String key) {
  final box = tester.getRect(find.byKey(ValueKey('runBox.$key')));
  final list = tester.getRect(find.byKey(const Key('runList')));
  expect(box.top, greaterThanOrEqualTo(list.top), reason: '$key: $box');
  expect(box.bottom, lessThanOrEqualTo(list.bottom), reason: '$key: $box');
  expect(
    box.bottom,
    lessThanOrEqualTo(_phone.height - _bar),
    reason: '$key: $box',
  );
}

/// The steps that stop the completion of the run [view], in their order.
List<String> _blocked(RunView view) => [
  for (final b in view.blockers) b.stepKey,
];

/// From the final confirmation, touches the card of the step [stepKey].
Future<void> _touchCardOf(
  WidgetTester tester,
  RunView view,
  String stepKey,
) async {
  final index = view.blockers.indexWhere((b) => b.stepKey == stepKey);
  expect(index, isNonNegative, reason: stepKey);
  await touch(tester, ValueKey('closingBlocker.$index'));
  expect(find.byType(RunConfirmationScreen), findsNothing);
  expect(find.byType(RunScreen), findsOneWidget);
}

void main() {
  late RunView view;

  Future<void> start(WidgetTester tester) async {
    _phoneWithABar(tester);
    final reads = await realSidewinderReads(tester);
    view = changedAt(reads[RealRunState.ready]!, systemNow());
    await startOnRun(tester, fakeRunsWith(view));
  }

  /// The step of the list that the case names, among those that stop the
  /// completion: the first, the first after the first worksheet, the last.
  String early() => _blocked(view).first;
  String middle() {
    final rows = [for (final row in view.rows) row.key];
    final firstSheet = view.rows.toList().indexWhere(
      (r) => r.worksheets.isNotEmpty,
    );
    expect(firstSheet, isNonNegative);
    // Some steps after the first worksheet, so that the worksheet lies
    // between the step and either end of the list.
    return _blocked(view)
        .firstWhere((key) => rows.indexOf(key) > firstSheet + 8);
  }

  String last() => _blocked(view).last;

  testWidgets('decision D73 (b), the case of the device: the free notes typed '
      'at the end of the list, then the card of the FIRST step that stops '
      'the completion: that step is in view, the notes field no longer has '
      'the focus', (tester) async {
    await start(tester);
    await _typeIn(tester, _notes, _note);
    await touchBigButton(tester);
    await _touchCardOf(tester, view, early());
    _whollyInView(tester, early());
    final focused = FocusManager.instance.primaryFocus?.context;
    expect(
      focused == null ||
          focused.findAncestorWidgetOfExactType<EditableText>() == null,
      isTrue,
      reason: 'no text field holds the focus',
    );
  });

  testWidgets('decision D73 (b): the free notes typed, then the card of a '
      'step in the MIDDLE, after the first worksheet: that step is in view', (
    tester,
  ) async {
    await start(tester);
    // The middle step is far from the end: more than a screen.
    final key = middle();
    expect(
      view.rows.toList().indexWhere((r) => r.key == key),
      lessThan(view.rows.length - 10),
    );
    await _typeIn(tester, _notes, _note);
    await touchBigButton(tester);
    await _touchCardOf(tester, view, key);
    _whollyInView(tester, key);
  });

  testWidgets('decision D73 (b): the first field of the header typed, at the '
      'top of the list, then the card of the LAST step that stops the '
      'completion: that step is in view', (tester) async {
    await start(tester);
    await _typeIn(tester, _firstField, 'Invented Diver');
    // The big button is touched with the focus still in the header field.
    await touchBigButton(tester);
    await _touchCardOf(tester, view, last());
    _whollyInView(tester, last());
  });

  testWidgets('decision D73 (b): the row asked wins over the place where '
      'the run was left also when no screen of the run is shown: the run '
      'left at its free notes, its screen closed, then opened with the '
      'first step that stops the completion asked: that step is in view', (
    tester,
  ) async {
    await start(tester);
    await _typeIn(tester, _notes, _note);
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    // The screen of the run is left: the place where it was left is kept.
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsNothing);
    unawaited(
      RunRoutes.openRun(homeOf(tester), fixtureRunId, focusStepKey: early()),
    );
    await tester.pumpAndSettle();
    _whollyInView(tester, early());
    // Without a row asked, it reopens where it was left.
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    await openTheRun(tester);
    final list = tester.getRect(find.byKey(const Key('runList')));
    expect(list.contains(tester.getCenter(_notes)), isTrue);
  });

  testWidgets('with nothing focused, the card of the first step brings it '
      'into view too (it did before the correction)', (tester) async {
    await start(tester);
    await touchBigButton(tester);
    await _touchCardOf(tester, view, early());
    _whollyInView(tester, early());
  });
}
