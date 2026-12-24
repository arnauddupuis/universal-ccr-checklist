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

// A menu that closes no longer moves the list (decision D76 (a)), on the
// REAL shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart), with
// the real routes of the application, on a phone of 412 x 915 dp with a
// navigation bar of 48.
//
// What a device showed (docs/step-7/trip-release-package-2.md, "WHAT STILL
// LOOKS WRONG", 1): when the sheet of the other answers of a row, or the
// menu of the bar, opened and closed while a field of the run screen still
// had the focus, the list scrolled back to that field, 400 px or more away.
// The cause, found in the round K5 (docs/step-7/reviews/m5/
// round-k5-part-2-report.md, (b)): a route put above the screen gives the
// focus back to that field when it is taken off, and a text field that
// takes the focus brings itself into view. So the field lets the focus go
// BEFORE the screen opens a sheet, a menu or a dialog; what it holds is
// already saved (the last case below holds it).
//
// TEST FIXTURES, INVENTED: the name typed, and what real_sidewinder_reads.dart
// names as invented.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';

import '../../support/fake_runs_repository.dart';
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

/// TEST FIXTURE, INVENTED: what the diver typed in the first field.
const String _typed = 'Invented Diver Typed';

/// The first text field of the list, in the header, far up.
final Finder _firstField = find
    .descendant(
      of: find.byType(RunTextField).first,
      matching: find.byType(TextField),
    )
    .first;

/// The scroll position of the list of the run.
ScrollPosition _list(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .descendant(
            of: find.byKey(const Key('runList')),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position;

/// Whether a text field holds the focus.
bool _aFieldHasTheFocus() {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused != null &&
      focused.findAncestorWidgetOfExactType<EditableText>() != null;
}

void main() {
  late RunView view;
  late FakeRunsRepository runs;

  /// A step far down the list, with the control of its other answers.
  String farStep() => view.rows
      .lastWhere((r) => r.step != null && r.key != view.rows.last.key)
      .key;

  /// The run opened, the first field of the header typed and still focused,
  /// then the list scrolled (by drags, as a diver does) until a step far
  /// below ([farStep]) is in view; returns that step.
  Future<String> start(WidgetTester tester) async {
    _phoneWithABar(tester);
    final reads = await realSidewinderReads(tester);
    view = changedAt(reads[RealRunState.ready]!, systemNow());
    runs = fakeRunsWith(view);
    await startOnRun(tester, runs);
    await tester.ensureVisible(_firstField);
    await tester.pumpAndSettle();
    await tester.tap(_firstField);
    await tester.pumpAndSettle();
    await tester.enterText(_firstField, _typed);
    await tester.pumpAndSettle();
    expect(_aFieldHasTheFocus(), isTrue);
    // ignore: avoid_print
    final stepKey = farStep();
    final more = find.byKey(ValueKey('runMore.$stepKey'));
    await tester.scrollUntilVisible(
      more,
      500,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('runList')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    // Far from the field: more than two screens of the list.
    expect(_list(tester).pixels, greaterThan(2 * _phone.height));
    return stepKey;
  }

  testWidgets('decision D76 (a): a field far up has the focus, the sheet of '
      'the other answers of a step far below is opened and closed: the list '
      'has not moved, and no field has the focus', (tester) async {
    final step = await start(tester);
    final before = _list(tester).pixels;
    await tester.tap(find.byKey(ValueKey('runMore.$step')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    // Closed with no answer: a touch above the sheet.
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(_list(tester).pixels, before);
    expect(_aFieldHasTheFocus(), isFalse);
  });

  testWidgets('decision D76 (a): the same sheet, closed by an answer: the '
      'list has not moved', (tester) async {
    final step = await start(tester);
    final before = _list(tester).pixels;
    await tester.tap(find.byKey(ValueKey('runMore.$step')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.runAnswerFailed));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(_list(tester).pixels, before);
  });

  testWidgets('decision D76 (a): a field far up has the focus, the menu of '
      'the bar is opened and closed: the list has not moved', (tester) async {
    await start(tester);
    final before = _list(tester).pixels;
    await tester.tap(find.byKey(const Key('closingMenu')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('closingMenuAbort')), findsOneWidget);
    // Closed with no choice: a touch outside the menu.
    await tester.tapAt(const Offset(40, 600));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('closingMenuAbort')), findsNothing);
    expect(_list(tester).pixels, before);
    expect(_aFieldHasTheFocus(), isFalse);
  });

  testWidgets('decision D76 (a): the dialog of the cancel, opened from the '
      'menu of the bar and left by "Back to the checklist": the list has not '
      'moved', (tester) async {
    await start(tester);
    final before = _list(tester).pixels;
    await touchMenu(tester, const Key('closingMenuCancel'));
    await tester.tap(find.byKey(const Key('closingCancelBack')));
    await tester.pumpAndSettle();
    expect(_list(tester).pixels, before);
  });

  testWidgets('decision D76 (a): what the field held when it let the focus '
      'go is saved, and still shown', (tester) async {
    await start(tester);
    await tester.tap(find.byKey(const Key('closingMenu')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(40, 600));
    await tester.pumpAndSettle();
    expect(
      runs.calls.where((c) => c.contains(_typed)),
      isNotEmpty,
      reason: '${runs.calls}',
    );
    expect(find.text(_typed, skipOffstage: false), findsOneWidget);
  });

  testWidgets('decision D76 (a): the free notes, at the end of the list, '
      'have the focus; the list is scrolled to its top and the date picker '
      'is opened from the button of the calendar, then cancelled: the list '
      'has not moved', (tester) async {
    _phoneWithABar(tester);
    final reads = await realSidewinderReads(tester);
    view = changedAt(reads[RealRunState.ready]!, systemNow());
    await startOnRun(tester, fakeRunsWith(view));
    final notes = find.descendant(
      of: find.byKey(const Key('runList')),
      matching: find.byWidgetPredicate(
        (w) => w is TextField && w.maxLines == null,
      ),
    );
    await tester.ensureVisible(notes);
    await tester.pumpAndSettle();
    await tester.tap(notes);
    await tester.pumpAndSettle();
    await tester.enterText(notes, _typed);
    await tester.pumpAndSettle();
    expect(_aFieldHasTheFocus(), isTrue);
    _list(tester).jumpTo(0);
    await tester.pumpAndSettle();
    final calendar = find.byTooltip(en.runDateCalendar);
    expect(calendar, findsOneWidget);
    await tester.tap(calendar);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextButton),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(_list(tester).pixels, 0);
    expect(_aFieldHasTheFocus(), isFalse);
  });

  testWidgets('decision D80 (c): the free notes have the focus, the list is '
      'scrolled to its top, and a drag that starts on the date field scrolls '
      'the list: the notes keep the focus (their keyboard stays); only the '
      'button of the calendar releases it', (tester) async {
    _phoneWithABar(tester);
    final reads = await realSidewinderReads(tester);
    view = changedAt(reads[RealRunState.ready]!, systemNow());
    await startOnRun(tester, fakeRunsWith(view));
    final notes = find.descendant(
      of: find.byKey(const Key('runList')),
      matching: find.byWidgetPredicate(
        (w) => w is TextField && w.maxLines == null,
      ),
    );
    await tester.ensureVisible(notes);
    await tester.pumpAndSettle();
    await tester.tap(notes);
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus;
    expect(_aFieldHasTheFocus(), isTrue);
    _list(tester).jumpTo(0);
    await tester.pumpAndSettle();
    // The text of the date field, beside the button of its calendar.
    final date = find
        .ancestor(
          of: find.byTooltip(en.runDateCalendar),
          matching: find.byType(Row),
        )
        .first;
    final dateText = find.descendant(
      of: date,
      matching: find.byType(TextField),
    );
    expect(dateText, findsOneWidget);
    await tester.drag(dateText, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(_list(tester).pixels, greaterThan(0), reason: 'the list scrolled');
    expect(FocusManager.instance.primaryFocus, same(focused));
    expect(_aFieldHasTheFocus(), isTrue);
    // A drag that starts on the button of the calendar: the same.
    _list(tester).jumpTo(0);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byTooltip(en.runDateCalendar),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(FocusManager.instance.primaryFocus, same(focused));
    // The touch of the button: the calendar opens, the focus is released.
    _list(tester).jumpTo(0);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(en.runDateCalendar));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(_aFieldHasTheFocus(), isFalse);
  });

  testWidgets('decision D76 (a): a field far up has the focus, the big button '
      'opens the final confirmation, which is left by back: the list has not '
      'moved', (tester) async {
    await start(tester);
    final big = find.byKey(const Key('closingComplete'));
    await tester.ensureVisible(big);
    await tester.pumpAndSettle();
    final before = _list(tester).pixels;
    await tester.tap(big);
    await tester.pumpAndSettle();
    expect(find.byType(RunConfirmationScreen), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RunConfirmationScreen), findsNothing);
    // The big button, at the end of the list, is still whole on the screen,
    // and the list did not go back to the field, two screens or more above.
    // (That the end of the list does not move at all is the test of
    // decision D80 (h), below.)
    final list = tester.getRect(find.byKey(const Key('runList')));
    final button = tester.getRect(big);
    expect(button.top, greaterThanOrEqualTo(list.top));
    expect(button.bottom, lessThanOrEqualTo(list.bottom));
    expect((_list(tester).pixels - before).abs(), lessThan(_phone.height));
    expect(_aFieldHasTheFocus(), isFalse);
  });

  for (final scale in const [1.0, 2.0]) {
    testWidgets('decision D80 (h), text at ${(scale * 100).round()}%: back '
        'from the final confirmation, the end of the list has not moved at '
        'all (it moved by 24 px: the big button showed "Working…", shorter '
        'than its question, while the confirmation was on top)', (
      tester,
    ) async {
      _phoneWithABar(tester);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final reads = await realSidewinderReads(tester);
      view = changedAt(reads[RealRunState.ready]!, systemNow());
      await startOnRun(tester, fakeRunsWith(view));
      expect(find.byKey(const Key('redoOffer')), findsNothing);
      final big = find.byKey(const Key('closingComplete'));
      await tester.ensureVisible(big);
      await tester.pumpAndSettle();
      // At the very end of the list.
      _list(tester).jumpTo(_list(tester).maxScrollExtent);
      await tester.pumpAndSettle();
      final before = _list(tester).pixels;
      final button = tester.getRect(big);
      await tester.tap(big);
      await tester.pumpAndSettle();
      expect(find.byType(RunConfirmationScreen), findsOneWidget);
      // While the confirmation is on top, the button keeps its height.
      expect(
        tester
            .getRect(
              find.byKey(const Key('closingComplete'), skipOffstage: false),
            )
            .height,
        button.height,
      );
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.byType(RunConfirmationScreen), findsNothing);
      expect(_list(tester).pixels, before);
      expect(tester.getRect(big), button);
    });
  }
}
