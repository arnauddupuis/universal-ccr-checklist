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

// Where the reminder lists are placed on the screens that existed before
// them (task E of wave 2, decision D90): the screen after a completion of a
// list that no reminder list follows (the Sidewinder: no shipped list is a
// reminder list, reminder_list_screens_test.dart) is as it was; with a
// reminder list, it comes under the closing lines and above "Done"; on the
// screen of a unit, what a screen reader hears of the rows. On the INVENTED
// views of test/ui/run/run_fixtures.dart (the Sidewinder-shaped view of a
// completed run) and the INVENTED lists of reminder_list_views.dart.
import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_closing_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/reminder_list_entries.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/reminder_list_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';

import '../support/app_fixtures.dart';
import '../support/fake_runs_repository.dart';
import '../support/units_fixtures.dart';
import '../ui/run/run_fixtures.dart' show fixtureRunId, sidewinderShapedView;
import '../ui/screen_cases/screen_case.dart' show screenCaseNow;
import 'reminder_list_views.dart';

final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// INVENTED: the unit of the fake.
const int _unit = 7;

Future<void> _start(
  WidgetTester tester, {
  List<ReminderList> after = const [],
  List<ReminderList> ofUnit = const [],
}) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    clock: screenCaseNow,
    data: FixedApplicationData(
      catalogue: FixedCatalogue(
        fixtureUnitModels(),
        remindersOfUnit: {_unit: ofUnit},
        remindersAfter: {fixtureRunId: after},
      ),
      units: RecordingUnits()..units = {_unit: fixtureFullUnitDetail()},
      runs: FakeRunsRepository()
        ..runs[fixtureRunId] = RunOpened(
          sidewinderShapedView(state: RunState.completed),
        ),
    ),
  );
}

Future<void> _completed(WidgetTester tester) async {
  unawaited(
    RunClosingRoutes.showCompleted(
      Navigator.of(tester.element(find.byType(HomeScreen))),
      fixtureRunId,
    ),
  );
  await tester.pumpAndSettle();
}

/// The texts of the closing lines and what is under them, in order.
List<String> _texts(WidgetTester tester) => [
  for (final e
      in find
          .descendant(
            of: find.byType(ClosingLines),
            matching: find.byType(Text),
          )
          .evaluate())
    (e.widget as Text).data!,
];

void main() {
  // FIELD-52 (REQUIREMENTS.md, line 100: "It is shown after the checklist
  // is completed"): when NO reminder list follows the completed list.
  testWidgets('FIELD-52 When no reminder list follows the completed list '
      '(the Sidewinder), the screen after the completion is as it was: the '
      'two closing lines, then "Done", 48 apart as before, and the part of '
      'the reminder lists takes no room', (tester) async {
    await _start(tester);
    await _completed(tester);
    expect(_texts(tester), [
      en.closingBubbleCheck,
      en.closingKnowYourPo2,
      en.closingDone,
    ]);
    final part = find.byType(RemindersAfterCompletion);
    expect(part, findsOneWidget);
    expect(tester.getSize(part).height, 0);
    expect(
      tester.getTopLeft(find.byKey(const Key('closingDone'))).dy -
          tester.getBottomLeft(find.byKey(const Key('closingKnowYourPo2'))).dy,
      48,
    );
  });

  // FIELD-52 (REQUIREMENTS.md, line 100: "It is shown after the checklist
  // is completed").
  testWidgets('FIELD-52 With a reminder list after the completion: under the '
      'two closing lines and above "Done", its title as a heading, its rows '
      'as text, the timer; what a screen reader hears: the title as a '
      'heading, nothing to touch in the list', (tester) async {
    final semantics = tester.ensureSemantics();
    await _start(tester, after: [inventedReminderList()]);
    await _completed(tester);
    final texts = _texts(tester);
    expect(texts.sublist(0, 2), [en.closingBubbleCheck, en.closingKnowYourPo2]);
    expect(texts[2], 'Invented reminders after the checklist');
    expect(texts.last, en.closingDone);
    expect(texts, contains(en.reminderListTimerHeader));
    final title = tester
        .getSemantics(find.byKey(const Key('reminderListTitle')))
        .getSemanticsData();
    // ignore: deprecated_member_use
    expect(title.hasFlag(SemanticsFlag.isHeader), isTrue);
    expect(
      tester.getTopLeft(find.byKey(const Key('reminderListTitle'))).dy,
      greaterThan(
        tester.getBottomLeft(find.byKey(const Key('closingKnowYourPo2'))).dy,
      ),
    );
    semantics.dispose();
  });

  // FIELD-53 (REQUIREMENTS.md, line 100: "and it can be shown at any time
  // from the unit.").
  testWidgets('FIELD-53 What a screen reader hears of the rows on the screen '
      'of a unit: the heading, then one button per list named by its title '
      '(or "Title not decided yet"); a touch opens that list', (tester) async {
    final semantics = tester.ensureSemantics();
    await _start(
      tester,
      ofUnit: [inventedReminderList(), inventedReminderNotDecided()],
    );
    unawaited(
      AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), _unit),
    );
    await tester.pumpAndSettle();
    final section = find.byKey(const Key('unitReminderLists'));
    await scrollTo(tester, section);
    final header = tester
        .getSemantics(find.text(en.reminderListsHeader))
        .getSemanticsData();
    // ignore: deprecated_member_use
    expect(header.hasFlag(SemanticsFlag.isHeader), isTrue);
    for (final (definitionId, label) in [
      (inventedReminderDefinition, 'Invented reminders after the checklist'),
      (inventedReminderNotDecidedDefinition, en.homeTitleNotDecided),
    ]) {
      final row = find.byKey(ValueKey('openReminderList.$definitionId'));
      await scrollTo(tester, row);
      // The node of the button, which holds its text.
      final data = tester
          .getSemantics(find.descendant(of: row, matching: find.byType(Text)))
          .getSemanticsData();
      expect(data.label, label);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      // ignore: deprecated_member_use
      expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
    }
    final row = find.byKey(
      const ValueKey('openReminderList.$inventedReminderNotDecidedDefinition'),
    );
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byType(ReminderListScreen), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('reminderListTitle'))).data,
      en.homeTitleNotDecided,
    );
    expect(find.text(en.homeDraftNotice), findsNothing);
    semantics.dispose();
  });
}
