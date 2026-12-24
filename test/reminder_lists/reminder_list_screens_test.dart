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

// The screens of the reminder lists (task E of wave 2, decision D90) on a
// REAL database in a temporary folder, seeded through the real seeding from
// the INVENTED files of reminder_lists_fixtures.dart (TEST FIXTURES: no
// shipped list is a reminder list), with the real catalogue and the real
// runs repository: the rows of the screen of a unit, the screen of a
// reminder list, the lists shown after a completion; and the SHIPPED
// Sidewinder, which has no reminder list, whose screens stay as they were.
import 'dart:async';
import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' as raw;
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/history_routes.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_closing_routes.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/ui/history/record_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/free_timer.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/reminder_list_content.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/reminder_list_entries.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/reminder_list_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../data/seeding/support.dart' show dumpOf, mutate, txt;
import '../startup/application_data_test.dart' show TemporaryDatabaseLocation;
import '../startup/start_up_data_test.dart'
    show settleOnData, startOnData, temporaryFolder;
import 'reminder_lists_catalogue_test.dart'
    show field21, field51, field52, field53;
import 'free_timer_test.dart' show field54;
import '../support/units_fixtures.dart' show scrollTo;
import 'reminder_lists_fixtures.dart';

final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the moment the clock gives, invented.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// The application started on a new database seeded from [files], and the
/// database file.
class _OnData {
  _OnData(this.data, this.location, this.rem);
  final DatabaseApplicationData data;
  final TemporaryDatabaseLocation location;

  /// The INVENTED model and its lists, when the files hold it.
  final ReminderData? rem;

  /// Every row of the file, as text.
  String dump() {
    final file = raw.sqlite3.open(location.file.path);
    try {
      return dumpOf(file);
    } finally {
      file.close();
    }
  }
}

Future<_OnData> _start(WidgetTester tester, {List<ShippedFile>? files}) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final location = TemporaryDatabaseLocation(temporaryFolder());
  final data = await startOnData(
    tester,
    location,
    files ?? reminderFiles(),
    clock: _now,
  );
  addTearDown(() async {
    // The screens go first, so that no read runs on a closed database.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(data.close);
  });
  final rem = files == null
      ? await tester.runAsync(() async => ReminderData.of(await data.open()))
      : null;
  return _OnData(data, location, rem);
}

/// Runs [work] on the database, in the real zone.
Future<T> _on<T>(WidgetTester tester, Future<T> Function() work) async =>
    (await tester.runAsync(work)) as T;

/// No spinner turns: no screen waits for the database.
bool _noSpinner() => find.byType(CircularProgressIndicator).evaluate().isEmpty;

/// Opens the screen of the unit [unitId] and lets it read, its reminder
/// lists included.
Future<void> _openUnit(WidgetTester tester, int unitId) async {
  unawaited(
    AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
  );
  await settleOnData(
    tester,
    until: () =>
        find.byType(UnitScreen).evaluate().isNotEmpty &&
        find.byKey(const Key('pastChecklists')).evaluate().isNotEmpty &&
        _noSpinner(),
  );
  // The rows of the reminder lists are read on their own.
  await settleOnData(tester);
}

/// The texts drawn under [of], in the order of the tree.
List<String> _texts(WidgetTester tester, Finder of) => [
  for (final e
      in find.descendant(of: of, matching: find.byType(Text)).evaluate())
    (e.widget as Text).data ?? (e.widget as Text).textSpan!.toPlainText(),
];

/// The key of the row of the unit that opens the list [definitionId].
Key _rowOf(int definitionId) => ValueKey('openReminderList.$definitionId');

/// Touches the row that opens [definitionId] and lets the list read.
Future<void> _openList(WidgetTester tester, int definitionId) async {
  final row = find.byKey(_rowOf(definitionId));
  await scrollTo(tester, row);
  await tester.ensureVisible(row);
  await tester.pumpAndSettle();
  await tester.tap(row);
  await settleOnData(
    tester,
    until: () =>
        find.byType(ReminderListScreen).evaluate().isNotEmpty && _noSpinner(),
  );
}

/// What a screen reader could act on under [of], or reads as a box or a
/// field, the way back excepted.
List<String> _spokenControls(WidgetTester tester, Finder of, {int? except}) {
  final out = <String>[];
  void visit(SemanticsNode node) {
    if (node.id == except) return;
    final data = node.getSemanticsData();
    for (final action in [
      SemanticsAction.tap,
      SemanticsAction.longPress,
      SemanticsAction.setText,
    ]) {
      if (data.hasAction(action)) out.add('${node.label}: $action');
    }
    // ignore: deprecated_member_use
    if (data.hasFlag(SemanticsFlag.hasCheckedState)) {
      out.add('${node.label}: a tick box');
    }
    // ignore: deprecated_member_use
    if (data.hasFlag(SemanticsFlag.isTextField)) {
      out.add('${node.label}: a field');
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.getSemantics(of));
  return out;
}

/// What a touch could change under [of]: a box, a field, a button, a touch
/// target.
List<String> _controls(WidgetTester tester, Finder of) => [
  for (final e
      in find
          .descendant(
            of: of,
            matching: find.byWidgetPredicate(
              (w) =>
                  w is Checkbox ||
                  w is Switch ||
                  w is EditableText ||
                  w is ButtonStyleButton ||
                  w is IconButton ||
                  w is InkWell ||
                  (w is GestureDetector && w.onTap != null),
            ),
          )
          .evaluate())
    e.widget.runtimeType.toString(),
];

void main() {
  // FIELD-53, FIELD-51 (REQUIREMENTS.md, line 100: the sentence quoted in the name).
  testWidgets('$field53 $field51 On the screen of a unit whose model has '
      'reminder lists: under its checklists, one row per reminder list, by '
      'its title, in the order of the file; each row opens ITS list, shown '
      'as text with no tick, no field and no button on a row, every row in '
      'the order of the file, a sub-row set in under its row, the draft '
      'notice, and nothing folded', (tester) async {
    final on = await _start(tester);
    final rem = on.rem!;
    final unit = await _on(tester, rem.addUnit);
    await _openUnit(tester, unit);

    final lists = {
      remAfter: await _on(tester, () => rem.definitionOf(remAfter)),
      remFollowsNothing: await _on(
        tester,
        () => rem.definitionOf(remFollowsNothing),
      ),
      remAfterSecond: await _on(tester, () => rem.definitionOf(remAfterSecond)),
    };
    final section = find.byKey(const Key('unitReminderLists'));
    expect(section, findsOneWidget);
    expect(_texts(tester, section), [
      en.reminderListsHeader,
      'Invented reminders after',
      'Invented reminders that follow nothing decided',
      'Invented reminders after the second checklist',
    ]);
    // Under its checklists: below "Past checklists", above the cells.
    expect(
      tester.getTopLeft(section).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.byKey(const Key('pastChecklists'))).dy,
      ),
    );
    // No list of kind checklist among them, no reminder among the starts.
    expect(
      find.descendant(
        of: find.byKey(const Key('unitStarts')),
        matching: find.textContaining('Invented reminders'),
      ),
      findsNothing,
    );

    final titles = {
      remAfter: 'Invented reminders after',
      remFollowsNothing: 'Invented reminders that follow nothing decided',
      remAfterSecond: 'Invented reminders after the second checklist',
    };
    for (final MapEntry(key: listKey, value: definitionId) in lists.entries) {
      await _openList(tester, definitionId);
      expect(
        tester.widget<Text>(find.byKey(const Key('reminderListTitle'))).data,
        titles[listKey],
        reason: listKey,
      );
      expect(find.byKey(ValueKey('reminderList.$listKey')), findsOneWidget);
      if (listKey == remFollowsNothing) {
        // Its one section has a title that is not decided (rem.Q4): said
        // so, never dropped (review of wave 2, task E, "Should" 3).
        expect(
          tester
              .widget<Text>(
                find.byKey(const ValueKey('reminderListSection.rem.S4')),
              )
              .data,
          en.reminderListSectionNotDecided,
        );
      }
      await tester.pageBack();
      await settleOnData(tester, until: _noSpinner);
    }

    await _openList(tester, lists[remAfter]!);
    final content = find.byType(ReminderListContent);
    // Every row as text, in the order of the file; the unit has not the
    // option: its reminder is not shown, the one "without" it is.
    expect(_texts(tester, content), [
      'Invented reminders after',
      en.homeDraftNotice,
      'Invented first section',
      '1. Invented first reminder',
      'Invented line under the first reminder',
      'Invented note',
      'Invented notice.',
      '3. Invented reminder without the option',
      '4. Invented reminder whose hardware is open',
      en.reminderListAppliesNotDecided,
      '5. ${en.reminderListTextNotDecided}',
    ]);
    // The sub-row is set in under its row.
    expect(
      tester.getTopLeft(find.text('Invented line under the first reminder')).dx,
      greaterThan(
        tester.getTopLeft(find.text('1. Invented first reminder')).dx,
      ),
    );
    // Nothing on a row takes a touch.
    expect(_controls(tester, content), isEmpty);
    // Nothing folded: the whole content is laid out at once, every row
    // drawn with its height.
    for (final text in _texts(tester, content)) {
      expect(tester.getSize(find.text(text).first).height, greaterThan(0));
    }
  });

  // FIELD-51 (REQUIREMENTS.md, line 100: the sentence quoted in the name).
  testWidgets('$field51 What a screen reader hears of a reminder list: its '
      'title as a heading, then each row once, in order; nothing to act on '
      'but the way back and the timer, no tick box, no field', (tester) async {
    final semantics = tester.ensureSemantics();
    final on = await _start(tester);
    final rem = on.rem!;
    final unit = await _on(tester, rem.addUnit);
    await _openUnit(tester, unit);
    await _openList(
      tester,
      await _on(tester, () => rem.definitionOf(remAfter)),
    );
    final title = tester.getSemantics(
      find.byKey(const Key('reminderListTitle')),
    );
    // ignore: deprecated_member_use
    expect(title.getSemanticsData().hasFlag(SemanticsFlag.isHeader), isTrue);
    // The way back excepted: the button "Start" of the timer only.
    expect(
      _spokenControls(
        tester,
        find.byType(ReminderListScreen),
        except: tester.getSemantics(find.byType(BackButton)).id,
      ),
      ['${en.reminderListTimerStart}: ${SemanticsAction.tap}'],
    );
    for (final line in [
      '1. Invented first reminder',
      'Invented line under the first reminder',
      'Invented note',
    ]) {
      final node = tester.getSemantics(find.text(line));
      expect(node.label, line);
    }
    semantics.dispose();
  });

  // FIELD-51 (REQUIREMENTS.md, line 100: the sentence quoted in the name).
  testWidgets('$field51 The rows of a reminder list in the language of the '
      'phone: its French texts, and the English of a row with no French', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = [const Locale('fr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final on = await _start(tester);
    final rem = on.rem!;
    final unit = await _on(tester, rem.addUnit);
    await _openUnit(tester, unit);
    expect(find.text('Rappels inventés après'), findsOneWidget);
    await _openList(
      tester,
      await _on(tester, () => rem.definitionOf(remAfter)),
    );
    final fr = lookupAppLocalizations(const Locale('fr'));
    final texts = _texts(tester, find.byType(ReminderListContent));
    expect(texts.take(5), [
      'Rappels inventés après',
      fr.homeDraftNotice,
      'Première section inventée',
      fr.reminderListNumbered('1', 'Premier rappel inventé'),
      'Invented line under the first reminder',
    ]);
  });

  // FIELD-53 (REQUIREMENTS.md, line 100: the sentence quoted in the name).
  testWidgets('$field53 At any time: on an ARCHIVED unit, and while a '
      'checklist is in progress on the unit; opening a reminder list and '
      'leaving it writes nothing (the database file holds the same rows)', (
    tester,
  ) async {
    final on = await _start(tester);
    final rem = on.rem!;
    final running = await _on(tester, rem.addUnit);
    await _on(tester, () => rem.start(running, remChecklist));
    final archived = await _on(
      tester,
      () => rem.addUnit(name: 'Invented archived unit'),
    );
    await _on(tester, () => rem.store.archiveUnit(archived, remRunDay));
    final definitionId = await _on(tester, () => rem.definitionOf(remAfter));
    for (final unit in [running, archived]) {
      final before = await _on(tester, () async => on.dump());
      await _openUnit(tester, unit);
      await scrollTo(tester, find.byKey(_rowOf(definitionId)));
      expect(find.byKey(_rowOf(definitionId)), findsOneWidget);
      await _openList(tester, definitionId);
      expect(find.text('1. Invented first reminder'), findsOneWidget);
      await tester.pageBack();
      await settleOnData(tester, until: _noSpinner);
      await tester.pageBack();
      await settleOnData(tester, until: _noSpinner);
      expect(await _on(tester, () async => on.dump()), before, reason: '$unit');
    }
  });

  // FIELD-54 (REQUIREMENTS.md, line 100: the sentence quoted in the name).
  testWidgets('$field54 The timer of the reminder screen writes nothing: '
      'started, stopped and reset, the database file holds the same rows and '
      'no change is announced', (tester) async {
    final on = await _start(tester);
    final rem = on.rem!;
    final unit = await _on(tester, rem.addUnit);
    await _openUnit(tester, unit);
    await _openList(
      tester,
      await _on(tester, () => rem.definitionOf(remAfter)),
    );
    final before = await _on(tester, () async => on.dump());
    final changes = <db.DataChange>[];
    final subscription = rem.store.changes().listen(changes.add);
    addTearDown(subscription.cancel);
    for (final key in const [
      Key('freeTimerStart'),
      Key('freeTimerStop'),
      Key('freeTimerReset'),
    ]) {
      await tester.ensureVisible(find.byKey(key));
      await tester.pump();
      await tester.tap(find.byKey(key));
      await settleOnData(tester, until: () => true);
    }
    expect(find.byKey(const Key('freeTimerStart')), findsOneWidget);
    expect(changes, isEmpty);
    expect(await _on(tester, () async => on.dump()), before);
  });

  // FIELD-52 (REQUIREMENTS.md, line 100: the sentence quoted in the name).
  testWidgets('$field52 After the completion of a checklist, on the screen '
      'that follows it: under the closing lines, the reminder list that '
      'follows the completed list, SHOWN IN PLACE (its title as a heading, '
      'its rows as text, nothing to touch), then one timer, then "Done"; the '
      'lists that follow another list or nothing decided are not shown', (
    tester,
  ) async {
    final on = await _start(tester);
    final rem = on.rem!;
    final unit = await _on(tester, rem.addUnit);
    final runId = await _on(
      tester,
      () => rem.complete(unit, remChecklist, 'rem.R1'),
    );
    unawaited(
      RunClosingRoutes.showCompleted(
        Navigator.of(tester.element(find.byType(HomeScreen))),
        runId,
      ),
    );
    await settleOnData(
      tester,
      until: () => find
          .byKey(const ValueKey('reminderList.$remAfter'))
          .evaluate()
          .isNotEmpty,
    );
    final screen = find.byType(RunCompletedScreen);
    final texts = _texts(tester, screen);
    final po2 = texts.indexOf(en.closingKnowYourPo2);
    final title = texts.indexOf('Invented reminders after');
    final done = texts.indexOf(en.closingDone);
    expect(po2, greaterThan(texts.indexOf(en.closingBubbleCheck)));
    expect(title, greaterThan(po2));
    expect(texts.indexOf('1. Invented first reminder'), greaterThan(title));
    expect(texts.indexOf(en.reminderListTimerHeader), greaterThan(title));
    expect(done, greaterThan(texts.indexOf(en.reminderListTimerHeader)));
    expect(find.byType(FreeTimer), findsOneWidget);
    expect(
      texts,
      isNot(contains('Invented reminders that follow nothing decided')),
    );
    expect(
      texts,
      isNot(contains('Invented reminders after the second checklist')),
    );
    expect(find.byType(ReminderListContent), findsOneWidget);
    expect(_controls(tester, find.byType(ReminderListContent)), isEmpty);

    // Decision D93, G2 (3) (review of wave 2, task E, "Should" 6): the
    // title of the first list does not read as a third closing line: a
    // line between them, and more room than the 16 dp of a heading.
    final line = tester.getRect(
      find.descendant(
        of: find.byKey(const Key('remindersAfterCompletionDivider')),
        matching: find.byType(Divider),
      ),
    );
    final lastClosing = tester.getRect(find.text(en.closingKnowYourPo2));
    final firstTitle = tester.getRect(find.text('Invented reminders after'));
    expect(line.top, greaterThan(lastClosing.bottom));
    expect(firstTitle.top, greaterThan(line.bottom));
    expect(find.byType(Divider), findsOneWidget);
    expect(firstTitle.top - lastClosing.bottom, greaterThanOrEqualTo(48));
  });

  // FIELD-52, FIELD-51 (REQUIREMENTS.md, line 100: the sentences quoted in
  // the name). Review of task G2, S5; decision D95 (d).
  testWidgets('$field52 $field51 A run completed under an OLDER version of '
      'a reminder list: the screen after its completion shows the CURRENT '
      'version of the list (nothing is recorded for a reminder list, so the '
      'run keeps no copy of it)', (tester) async {
    final on = await _start(tester);
    final rem = on.rem!;
    final unit = await _on(tester, rem.addUnit);
    final runId = await _on(
      tester,
      () => rem.complete(unit, remChecklist, 'rem.R1'),
    );
    // INVENTED: the second version of the list, with a new title, seeded
    // through the real seeding after the completion.
    await _on(
      tester,
      () => rem.reseed({
        'rem.json': mutate(
          mutate(reminderModelJson(), r'$.lists[1].version', 2),
          r'$.lists[1].title',
          txt('Invented reminders after, second version'),
        ),
      }),
    );
    unawaited(
      RunClosingRoutes.showCompleted(
        Navigator.of(tester.element(find.byType(HomeScreen))),
        runId,
      ),
    );
    await settleOnData(
      tester,
      until: () => find
          .byKey(const ValueKey('reminderList.$remAfter'))
          .evaluate()
          .isNotEmpty,
    );
    final texts = _texts(tester, find.byType(RunCompletedScreen));
    expect(texts, contains('Invented reminders after, second version'));
    expect(texts, isNot(contains('Invented reminders after')));
    expect(find.byType(ReminderListContent), findsOneWidget);
  });

  // FIELD-52 (REQUIREMENTS.md, line 100: the sentence quoted in the name).
  testWidgets('$field52 Nothing after an abort: the screen after a '
      'completion asked for an aborted run shows no reminder list; and the '
      'record of a past checklist shows none either (nothing of a reminder '
      'list is recorded)', (tester) async {
    final on = await _start(tester);
    final rem = on.rem!;
    final unit = await _on(tester, rem.addUnit);
    final aborted = await _on(tester, () => rem.start(unit, remChecklist));
    await _on(tester, () => rem.runs.abort(aborted));
    unawaited(
      RunClosingRoutes.showCompleted(
        Navigator.of(tester.element(find.byType(HomeScreen))),
        aborted,
      ),
    );
    await settleOnData(
      tester,
      until: () => find.text(en.closingNotCompleted).evaluate().isNotEmpty,
    );
    await settleOnData(tester);
    expect(find.text(en.closingNotCompleted), findsOneWidget);
    expect(find.byType(RemindersAfterCompletion), findsNothing);
    expect(find.byType(ReminderListContent), findsNothing);
    expect(
      find.byKey(const Key('remindersAfterCompletionDivider')),
      findsNothing,
    );

    final completed = await _on(
      tester,
      () => rem.complete(unit, remChecklist, 'rem.R1'),
    );
    for (final runId in [completed, aborted]) {
      unawaited(
        HistoryRoutes.openRecord(
          tester.element(find.byType(RunCompletedScreen)),
          runId,
        ),
      );
      await settleOnData(
        tester,
        until: () =>
            find.byType(RecordScreen).evaluate().isNotEmpty && _noSpinner(),
      );
      expect(find.byType(ReminderListContent), findsNothing);
      expect(find.byType(FreeTimer), findsNothing);
      expect(find.textContaining('Invented reminders'), findsNothing);
      await tester.pageBack();
      await settleOnData(tester, until: _noSpinner);
    }
  });

  // FIELD-21, FIELD-53 (REQUIREMENTS.md, line 100: the sentence quoted in the name).
  testWidgets('$field21 $field53 The SHIPPED Sidewinder has no reminder list: '
      'the screen of a Sidewinder unit is unchanged (no heading, no row, the '
      'part of the reminder lists takes no room: the cells come right after '
      '"Past checklists"), and the catalogue gives it none', (tester) async {
    final files = [
      for (final f in Directory('assets/checklists').listSync())
        if (f is File && f.path.endsWith('.json'))
          ShippedFile(f.uri.pathSegments.last, f.readAsBytesSync()),
    ];
    expect(files, isNotEmpty, reason: 'tools/check.sh generates them');
    final on = await _start(tester, files: files);
    final opened = await _on(tester, on.data.open);
    final store = opened.database;
    final model = (await _on(
      tester,
      store.models,
    )).singleWhere((m) => m.modelKey == 'sidewinder');
    // The number of cells of the shipped model, read from it.
    final unit = await _on(
      tester,
      () => store.addUnit(
        db.NewUnit(
          modelId: model.id,
          name: 'Invented Sidewinder unit',
          cellCount: model.cellCounts.first,
        ),
      ),
    );
    expect(
      await _on(tester, () => opened.catalogue.reminderListsOfUnit(unit)),
      isEmpty,
    );
    // No shipped list is of kind reminder.
    for (final d in await _on(tester, () => store.definitionsOf(model.id))) {
      expect(d.kind, isNot(db.DefinitionKind.reminder));
    }
    await _openUnit(tester, unit);
    expect(find.byKey(const Key('unitReminderLists')), findsNothing);
    expect(find.text(en.reminderListsHeader), findsNothing);
    final part = find.byType(UnitReminderLists);
    expect(part, findsOneWidget);
    expect((tester.renderObject(part) as RenderBox).size.height, 0);
    final screen = find.byType(UnitScreen);
    final texts = _texts(tester, screen);
    final past = texts.indexOf(en.runStartPastChecklists);
    expect(past, isNonNegative);
    expect(texts[past + 1], en.unitCellsHeader);
  });
}
