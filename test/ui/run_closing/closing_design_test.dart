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

// The design of the closing screens that the review of task C held by no
// test (docs/step-7/reviews/m5/wave-3-review-c-design.md, "Should" 4; task
// K4 of the trip build, item 10): the critical line in the style of its
// level (D3), "Done" going to the unit (D20b), TX19 disabled while the
// abort runs (D15), the dialog of a running timer refusing a touch outside
// (D8), the space of two opposed actions above the big button (D12), the
// two closing lines large (D10). The not-judged box drawn neutral (D25) is
// in confirmation_test.dart ("what is not judged is never recorded"), the
// closing lines given back in place after a screen on top (D14) there too
// ("a screen put on top while the completion is written"). On the whole
// application with the fake runs repository and the INVENTED views of
// test/ui/run/run_fixtures.dart: nothing here is a value of a sheet.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/theme/field_sizes.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/complete_button.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/running_timers_dialog.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import 'closing_fixtures.dart';

/// The settings of the route on top.
RouteSettings _top(WidgetTester tester) {
  Route<dynamic>? top;
  tester.state<NavigatorState>(find.byType(Navigator).first).popUntil((r) {
    top = r;
    return true;
  });
  return top!.settings;
}

/// The button of the closing button [key].
ButtonStyleButton _button(WidgetTester tester, Key key) =>
    tester.widget<ButtonStyleButton>(
      find.descendant(
        of: find.byKey(key),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      ),
    );

void main() {
  testWidgets('D3: the line of a critical warning on the final confirmation '
      'is a box in the style of the level critical (its word, its icon and '
      'its colour), never neutral', (tester) async {
    await startOnRun(
      tester,
      fakeRunsWith(
        completableView(
          judged: {
            'fixture.R8': [warningAt(WarningLevel.critical)],
          },
        ),
      ),
    );
    await touchBigButton(tester);
    final line = find.byKey(const Key('closingCritical'));
    final box = tester.widget<NoticeBox>(line);
    expect(box.style, isNotNull);
    expect(box.style, levelStyle(tester.element(line), WarningLevel.critical));
  });

  testWidgets('D20b: "Done", after a completion, goes to the screen of the '
      'unit of the run', (tester) async {
    final view = completableView();
    await startOnRun(tester, fakeRunsWith(view));
    await touchBigButton(tester);
    await touch(tester, const Key('closingCompleteConfirm'));
    expect(find.byType(RunCompletedScreen), findsOneWidget);
    await touch(tester, const Key('closingDone'));
    expect(find.byType(UnitScreen), findsOneWidget);
    expect(_top(tester).arguments, UnitRoute(view.head.unitId));
  });

  testWidgets('D10: the two closing lines, TX5 and TX6, are drawn large: '
      'larger than the text of the screens', (tester) async {
    await startOnRun(tester, fakeRunsWith(completableView()));
    await touchBigButton(tester);
    await touch(tester, const Key('closingCompleteConfirm'));
    final body = Theme.of(tester.element(find.byType(RunCompletedScreen)))
        .textTheme
        .bodyLarge!
        .fontSize!;
    for (final key in const [
      Key('closingBubbleCheck'),
      Key('closingKnowYourPo2'),
    ]) {
      final size = tester.widget<Text>(find.byKey(key)).style!.fontSize!;
      expect(size, greaterThan(body), reason: '$key');
      // Its drawn height holds the larger text too.
      expect(tester.getSize(find.byKey(key)).height, greaterThan(body));
    }
  });

  testWidgets('D15: while the abort runs, "Back to the checklist" (TX19) is '
      'disabled, as TX18 is, and nothing is sent twice', (tester) async {
    final runs = fakeRunsWith(completableView());
    await startOnRun(tester, runs);
    await touchMenu(tester, const Key('closingMenuAbort'));
    runs.holdWrites = Completer<void>();
    await touch(tester, const Key('closingAbortConfirm'), settle: false);
    expect(find.byType(AbortDialog), findsOneWidget);
    expect(_button(tester, const Key('closingAbortBack')).onPressed, isNull);
    await tester.tap(
      find.byKey(const Key('closingAbortBack')),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(find.byType(AbortDialog), findsOneWidget);
    runs.holdWrites!.complete();
    runs.holdWrites = null;
    await tester.pumpAndSettle();
    expect(closings(runs), ['abort(41, null)']);
  });

  testWidgets('D8: a touch outside the dialog of a running timer chooses '
      'nothing and the dialog stays (rule R4.5)', (tester) async {
    await startClosing(tester, fakeRunsWith(completableView()));
    bool? chosen;
    unawaited(
      showRunningTimersDialog(
        homeOf(tester),
        steps: const ['Fixture step'],
      ).then((value) => chosen = value),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RunningTimersDialog), findsOneWidget);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.byType(RunningTimersDialog), findsOneWidget);
    expect(chosen, isNull);
  });

  testWidgets('D12: the big button of the run screen has the space of two '
      'opposed actions above it (rule R1.5)', (tester) async {
    await startOnRun(tester, fakeRunsWith(completableView()));
    final button = find.byKey(const Key('closingComplete'));
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    final spacing = Theme.of(tester.element(button))
        .extension<FieldSizes>()!
        .opposedActionSpacing;
    expect(spacing, greaterThanOrEqualTo(24));
    final whole = tester.getRect(find.byType(CompleteButton));
    expect(tester.getRect(button).top - whole.top, greaterThanOrEqualTo(24));
  });
}
