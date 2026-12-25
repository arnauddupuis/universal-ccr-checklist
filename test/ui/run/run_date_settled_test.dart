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

// The date of a run on its screen: which change of the date makes the run
// "a past checklist typed by hand" (the review of round B of his answers of
// 2026-12-25, M1). REQUIREMENTS.md, line 172: "They are not shown when a
// scanned sheet or a past checklist typed by hand is validated: it is a past
// sheet." Follow-up FU8 of docs/step-7/questions-for-arnaud.md (line 83):
// "a) as soon as you change its date to an earlier day"; his words, line
// 85: "a".
//
// The date field reports every valid date its text passes through while
// the diver types (lib/widgets/date_field/date_field.dart, `onChanged`):
// each is saved (decision D34), and none decides. Only the date the diver
// settles on (a date picked in the calendar, the text of the date left) is
// sent with the date the run had when the change began ("settled from"),
// and only when it is an earlier day: a later day or the same day cannot
// change the origin (RunOrigin.afterDateChange).
//
// On the fake runs repository with the INVENTED view of run_fixtures.dart:
// the run is dated 2026-12-06 at 08:15, the phone's day is 2026-12-07;
// every date typed here is an INVENTED TEST FIXTURE. The fake keeps its
// view as it is after a save, so a path back to the date of that view is
// tried on the real repository (test/completion/outcomes_test.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// CHK-47, REQUIREMENTS.md line 172.
const String _chk47 =
    'They are not shown when a scanned sheet or a past checklist typed by '
    'hand is validated: it is a past sheet.';

Finder get _date => find.widgetWithText(TextField, 'Fixture date:').first;

Finder get _time => find.widgetWithText(TextField, _en.runTimeLabel);

/// Types [texts] one after the other in the date of the run, as the diver
/// would on the way to the last one.
Future<void> _type(WidgetTester tester, List<String> texts) async {
  for (final text in texts) {
    await tester.enterText(_date, text);
    await tester.pumpAndSettle();
  }
}

/// Leaves the date for the time, typing nothing there.
Future<void> _leave(WidgetTester tester) async {
  await tester.showKeyboard(_time);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('CHK-47, line 172: "$_chk47" A date typed on the way to a '
      'LATER day passes through an earlier one (2026-12-01 on the way to '
      '2026-12-07): each is saved, and once the field is left nothing is '
      'settled, the later day changes no origin', (tester) async {
    final runs = fakeRunsWith(sidewinderShapedView());
    await pumpRunScreen(tester, runs);
    await _type(tester, ['2026-12-01', '2026-12-07']);
    await _leave(tester);
    expect(runs.calls, [
      'saveDateTime(41, 2026-12-01, 08:15)',
      'saveDateTime(41, 2026-12-07, 08:15)',
    ]);
  });

  testWidgets('CHK-47, his "a" to FU8: a date typed on an earlier day is '
      'settled once the field is left, from the date the run had when the '
      'typing began; the next change is compared with the date then held, '
      'so a later day settles nothing', (tester) async {
    final runs = fakeRunsWith(sidewinderShapedView());
    await pumpRunScreen(tester, runs);
    await _type(tester, ['2026-12-11', '2026-12-01']);
    await _leave(tester);
    expect(runs.calls, [
      // 2026-12-11 is after the phone's day: refused by the field, not
      // saved.
      'saveDateTime(41, 2026-12-01, 08:15)',
      'saveDateTime(41, 2026-12-01, 08:15, settled from 2026-12-06)',
    ]);
    runs.calls.clear();
    await _type(tester, ['2026-12-03']);
    await _leave(tester);
    expect(runs.calls, ['saveDateTime(41, 2026-12-03, 08:15)']);
  });

  testWidgets('CHK-47: a date typed on an earlier day while the screen goes '
      '(the field never left) is settled as the screen goes', (tester) async {
    final runs = fakeRunsWith(sidewinderShapedView());
    await pumpRunScreen(tester, runs);
    await _type(tester, ['2026-12-02']);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(runs.calls, [
      'saveDateTime(41, 2026-12-02, 08:15)',
      'saveDateTime(41, 2026-12-02, 08:15, settled from 2026-12-06)',
    ]);
  });

  testWidgets('CHK-47, his "a" to FU8: a date picked in the calendar is '
      'settled at once, in one write, from the date the run had', (
    tester,
  ) async {
    final runs = fakeRunsWith(sidewinderShapedView());
    await pumpRunScreen(tester, runs);
    await tester.tap(find.byTooltip(_en.runDateCalendar));
    await tester.pumpAndSettle();
    final dialog = find.byType(Dialog);
    final strings = MaterialLocalizations.of(tester.element(dialog));
    await tester.tap(find.descendant(of: dialog, matching: find.text('3')));
    await tester.pump();
    await tester.tap(find.text(strings.okButtonLabel));
    await tester.pumpAndSettle();
    expect(runs.calls, [
      'saveDateTime(41, 2026-12-03, 08:15, settled from 2026-12-06)',
    ]);
  });
}
