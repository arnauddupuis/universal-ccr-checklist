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

// The lists of a run, of its final confirmation and of a record end above
// the navigation bar of the system (decision D72 (d)): the application is
// drawn edge to edge on Android 16, and the look at the run screen on a
// device found the list of the run running under the navigation bar, the
// last 16 dp of the big button and a field brought into view by the focus
// under it, while the home screen and the screen of a unit stop above the
// bar (docs/step-7/trip-device-look-200-percent.md, "Other things that
// looked wrong"). The phone here has a bottom view padding of 48 logical
// pixels, the height of a navigation bar of three buttons (that device:
// "frame=[0,1164][570,1230]", 66 px at 1.375 px per logical pixel). On the
// fake runs repository with the INVENTED views of the tests (their keys and
// texts say "fixture").
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../history/history_fixtures.dart'
    show fixtureRecord, historyData, openRecord;
import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';

import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import 'closing_fixtures.dart';

/// TEST FIXTURE: the phone, 412x915 dp, with a navigation bar 48 dp tall.
const Size _phone = Size(412, 915);
const double _bar = 48;

void _phoneWithABar(WidgetTester tester) {
  tester.view.physicalSize = _phone;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(bottom: _bar);
  tester.view.viewPadding = const FakeViewPadding(bottom: _bar);
  addTearDown(tester.view.reset);
}

/// Scrolls the list [list] to its end.
Future<void> _toTheEnd(WidgetTester tester, Finder list) async {
  final scrollable = find
      .descendant(of: list, matching: find.byType(Scrollable))
      .first;
  for (var step = 0; step < 80; step++) {
    final position = tester.state<ScrollableState>(scrollable).position;
    if (position.pixels >= position.maxScrollExtent) return;
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
}

/// The list [list] ends above the bar, and so does its last element [last].
void _endsAboveTheBar(WidgetTester tester, Finder list, Finder last) {
  final above = _phone.height - _bar;
  expect(tester.getRect(list).bottom, lessThanOrEqualTo(above));
  final rect = tester.getRect(last);
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.bottom, lessThanOrEqualTo(above), reason: '$rect');
}

void main() {
  testWidgets('the list of a run ends above the navigation bar: the big '
      'button, its last element, is whole above it, and a field brought into '
      'view by the focus is above it', (tester) async {
    _phoneWithABar(tester);
    await startOnRun(tester, fakeRunsWith(completableView()));
    final list = find.byKey(const Key('runList'));
    await _toTheEnd(tester, list);
    _endsAboveTheBar(tester, list, find.byKey(const Key('closingComplete')));
    // The free notes, the last field of the list, brought into view by the
    // focus from the top of the list.
    await tester.drag(list, const Offset(0, 20000));
    await tester.pumpAndSettle();
    final notes = find.descendant(
      of: find.byKey(const Key('runList')),
      matching: find.byType(TextField),
    );
    await tester.showKeyboard(notes.last);
    await tester.pumpAndSettle();
    _endsAboveTheBar(tester, list, notes.last);
  });

  testWidgets('the list of the final confirmation ends above the navigation '
      'bar, its last element whole above it', (tester) async {
    _phoneWithABar(tester);
    await startOnRun(tester, fakeRunsWith(completableView()));
    await touchBigButton(tester);
    final list = find.byKey(const Key('closingList'));
    expect(list, findsOneWidget);
    await _toTheEnd(tester, list);
    final buttons = find.descendant(
      of: list,
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    _endsAboveTheBar(tester, list, buttons.last);
  });

  testWidgets('the list of a record ends above the navigation bar, its last '
      'element whole above it', (tester) async {
    _phoneWithABar(tester);
    final runs = FakeRunsRepository()
      ..records[fixtureRunId] = RecordOpened(fixtureRecord());
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: historyData(runs),
    );
    await openRecord(tester, fixtureRunId);
    final list = find.byKey(const Key('recordList'));
    await _toTheEnd(tester, list);
    _endsAboveTheBar(tester, list, find.byKey(const Key('recordNotes')));
  });
}
