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

// A word after an abort and after a cancel (decision D76 (d)): on a device,
// after an abort the screen of the unit appeared, and after a cancel the
// home screen, with nothing that said what had just happened
// (docs/step-7/trip-device-pictures.md, point 11). The screen that follows
// now shows ONE short line, in the neutral style, that goes away by itself:
//
// - after an abort, on the screen of the unit, that the checklist is aborted
//   and kept in the past checklists (REQUIREMENTS.md, line 173: "An aborted
//   checklist is kept in the history and is immutable like a completed
//   one.");
// - after a cancel, on the home screen, that the checklist is cancelled and
//   not recorded (REQUIREMENTS.md, line 168: "a cancelled checklist is not
//   recorded");
// - nothing after a completion (it has its own screen).
//
// On the whole application with the fake runs repository and the INVENTED
// views of test/ui/run/run_fixtures.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/closing_texts.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import 'closing_fixtures.dart';

const Key _notice = Key('closingNotice');

/// The notice, on the screen [screen].
Finder _on(Type screen, String text) =>
    find.descendant(of: find.byType(screen), matching: find.text(text));

/// The notice is heard once, by a screen reader: one node of the semantics
/// tree with its text.
void _heardOnce(String text) =>
    expect(find.bySemanticsLabel(text), findsOneWidget, reason: text);

/// A widget test with the semantics tree built, as a screen reader reads it.
void _withSemantics(
  String description,
  Future<void> Function(WidgetTester tester) body,
) => testWidgets(description, (tester) async {
  final semantics = tester.ensureSemantics();
  await body(tester);
  semantics.dispose();
});

void main() {
  _withSemantics('decision D76 (d), after an abort from the menu of the bar: '
      'the screen of the unit shows one line, that the checklist is aborted '
      'and kept in the past checklists; never the line of a cancel; heard '
      'once; gone by itself', (tester) async {
    final runs = fakeRunsWith(completableView());
    await startOnRun(tester, runs);
    await touchMenu(tester, const Key('closingMenuAbort'));
    await touch(tester, const Key('closingAbortConfirm'));
    expect(closings(runs), ['abort(41, null)']);
    expect(find.byType(UnitScreen), findsOneWidget);
    expect(find.byKey(_notice), findsOneWidget);
    expect(_on(UnitScreen, en.closingAbortedNotice), findsOneWidget);
    expect(find.text(en.closingCancelledNotice), findsNothing);
    _heardOnce(en.closingAbortedNotice);
    // The two closing lines are not shown after an abort (REQUIREMENTS.md,
    // line 173: "The two lines above are not shown after an abort.").
    expect(find.text(en.closingBubbleCheck), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.byKey(_notice), findsNothing);
    expect(find.byType(UnitScreen), findsOneWidget);
  });

  _withSemantics('decision D76 (d), an abort whose reason could not be kept, '
      'said in the dialog, then the way to the unit: the screen of the unit '
      'shows the same line', (tester) async {
    final runs = fakeRunsWith(completableView())
      ..abortOutcome = const RunAborted(reasonKept: false);
    await startOnRun(tester, runs);
    await touchMenu(tester, const Key('closingMenuAbort'));
    await tester.enterText(
      find.byKey(const Key('closingAbortReason')),
      'Invented reason',
    );
    await touch(tester, const Key('closingAbortConfirm'));
    expect(find.byKey(_notice), findsNothing, reason: 'the dialog says it');
    await touch(tester, const Key('closingAbortGoOn'));
    expect(_on(UnitScreen, en.closingAbortedNotice), findsOneWidget);
    _heardOnce(en.closingAbortedNotice);
  });

  _withSemantics('decision D76 (d), after a cancel from the menu of the bar: '
      'the home screen shows one line, that the checklist is cancelled and '
      'not recorded; never the line of an abort; heard once; gone by itself', (
    tester,
  ) async {
    final runs = fakeRunsWith(completableView());
    await startOnRun(tester, runs);
    await touchMenu(tester, const Key('closingMenuCancel'));
    await touch(tester, const Key('closingCancelConfirm'));
    expect(closings(runs), ['cancel(41)']);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(_notice), findsOneWidget);
    expect(_on(HomeScreen, en.closingCancelledNotice), findsOneWidget);
    expect(find.text(en.closingAbortedNotice), findsNothing);
    _heardOnce(en.closingCancelledNotice);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.byKey(_notice), findsNothing);
  });

  _withSemantics('decision D76 (d): a run already gone when it is cancelled '
      'was not cancelled by this dialog: the home screen says nothing', (
    tester,
  ) async {
    final runs = fakeRunsWith(completableView())
      ..cancelOutcome = const RunGone();
    await startOnRun(tester, runs);
    await touchMenu(tester, const Key('closingMenuCancel'));
    await touch(tester, const Key('closingCancelConfirm'));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byKey(_notice), findsNothing);
  });

  for (final (String name, AbortOutcome outcome) in [
    ('already completed', const RunAlreadyClosed(RunState.completed)),
    ('already aborted', const RunAlreadyClosed(RunState.aborted)),
    ('gone', const RunGone()),
  ]) {
    _withSemantics('decision D80 (g), round-k6-review.md "Should" 1: a run '
        '$name meanwhile was not aborted by this dialog: after "go on" the '
        'screen that follows says nothing', (tester) async {
      final runs = fakeRunsWith(completableView())..abortOutcome = outcome;
      await startOnRun(tester, runs);
      await touchMenu(tester, const Key('closingMenuAbort'));
      await touch(tester, const Key('closingAbortConfirm'));
      expect(find.byKey(_notice), findsNothing, reason: 'the dialog says it');
      await touch(tester, const Key('closingAbortGoOn'));
      expect(
        find.byType(outcome is RunGone ? HomeScreen : UnitScreen),
        findsOneWidget,
      );
      expect(find.byKey(_notice), findsNothing);
      expect(find.text(en.closingAbortedNotice), findsNothing);
    });
  }

  for (final (name, menu, confirm, screen, text) in [
    (
      'an abort',
      const Key('closingMenuAbort'),
      const Key('closingAbortConfirm'),
      UnitScreen,
      en.closingAbortedNotice,
    ),
    (
      'a cancel',
      const Key('closingMenuCancel'),
      const Key('closingCancelConfirm'),
      HomeScreen,
      en.closingCancelledNotice,
    ),
  ]) {
    _withSemantics('decision D80 (b), after $name, on a phone of 412 x 915 '
        'with a navigation bar of 48: the line floats above the bar with a '
        'margin, at the width of the content, is heard once, and a touch on '
        'it sends it away', (tester) async {
      // TEST FIXTURE: Arnaud's phone, 412 x 915 dp, a navigation bar of 48.
      const phone = Size(412, 915);
      const bar = 48.0;
      tester.view.physicalSize = phone;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(bottom: bar);
      tester.view.viewPadding = const FakeViewPadding(bottom: bar);
      addTearDown(tester.view.reset);
      final runs = fakeRunsWith(completableView());
      await startOnRun(tester, runs);
      await touchMenu(tester, menu);
      await touch(tester, confirm);
      expect(find.byType(screen), findsOneWidget);
      final notice = find.byKey(_notice);
      expect(notice, findsOneWidget);
      expect(
        tester.widget<SnackBar>(notice).behavior,
        SnackBarBehavior.floating,
      );
      // The drawn line: the Material of the SnackBar.
      final drawn = tester.getRect(
        find.descendant(of: notice, matching: find.byType(Material)).first,
      );
      expect(drawn.left, closingNoticeMargin.left);
      expect(drawn.right, phone.width - closingNoticeMargin.right);
      expect(
        drawn.bottom,
        lessThanOrEqualTo(phone.height - bar - closingNoticeMargin.bottom),
      );
      _heardOnce(text);
      // A touch near the edge of the line, not only on its words.
      await tester.tapAt(drawn.topLeft + const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(notice, findsNothing);
      expect(find.byType(screen), findsOneWidget);
    });
  }

  _withSemantics('decision D76 (d): after a completion, no line: the screen of '
      'the two closing lines says it', (tester) async {
    final runs = fakeRunsWith(completableView());
    await startOnRun(tester, runs);
    await touchBigButton(tester);
    await touch(tester, const Key('closingCompleteConfirm'));
    expect(closings(runs), ['complete(41)']);
    expect(find.byType(RunCompletedScreen), findsOneWidget);
    expect(find.byKey(_notice), findsNothing);
    expect(find.text(en.closingAbortedNotice), findsNothing);
    expect(find.text(en.closingCancelledNotice), findsNothing);
  });
}
