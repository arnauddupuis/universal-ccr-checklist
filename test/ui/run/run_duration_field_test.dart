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

// The field of a value in hours and minutes on the run screen (decision
// D91; task F of wave 2): row R22 of the SHIPPED Sidewinder list, "Note
// surface interval before this dive: {V15}", whose value V15 is "hours and
// minutes, none, optional" (docs/content/sidewinder.md, R22; Arnaud's answer
// Q19: "a) duration in hours and minutes."; Q10: "Optional: R4, R5, R6,
// R16, R22, R23.").
//
// - On a REAL database seeded with the shipped files, the run started and
//   read by the real runs repository, the run screen opened by its route
//   (as test/ui/run/sub_steps_test.dart does): what is stored after each
//   keystroke, the read that comes between the two fields, the line "the
//   minutes go from 0 to 59", the completion, the clearing, the screen
//   opened again.
// - On the fake runs repository given the views that the REAL repository
//   gave for the shipped list (test/ui/run/real_sidewinder_reads.dart says
//   why): the saves of each keystroke, in order; the read between the two
//   fields; what a screen reader hears.
//
// The phone is Arnaud's, 412 x 915 dp (decision D86). TEST FIXTURES,
// INVENTED: the hours and minutes typed, the unit, its cells, the days and
// the moment of the clock.
import 'dart:async';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellKind;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show NewCell;
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_duration_field.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';

import '../../data/repositories/runs_repository_support.dart'
    show expectQuoted, shippedFiles;
import '../../startup/application_data_test.dart'
    show TemporaryDatabaseLocation;
import '../../startup/start_up_data_test.dart'
    show runScreenRead, settleOnData, startOnData, temporaryFolder;
import '../../support/fake_runs_repository.dart';
import 'real_sidewinder_reads.dart' show realViewsWithV15;
import 'run_fixtures.dart';
import 'sub_steps_test.dart' show phoneAt;

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The row and the value of the surface interval in the shipped file.
const String r22 = 'sidewinder.R22', v15 = 'sidewinder.V15';

/// CHK-07, REQUIREMENTS.md line 167.
const String chk07 =
    'every time a field is changed, we need to save the current state of '
    'the checklist.';

/// FIELD-01, REQUIREMENTS.md lines 74 and 78 ("Every field has: ...").
const String field01 = 'an **answer**, which has a type.';

/// The sheet of the Sidewinder list says that V15 is optional.
const String sheetV15 = '- Value V15: hours and minutes, none, optional';

/// TEST FIXTURE, INVENTED: the moment of the clock of the application.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// The field of the hours, and of the minutes.
final Finder hoursField = find.byKey(const Key('runDurationHours'));
final Finder minutesField = find.byKey(const Key('runDurationMinutes'));

/// The row R22 on the screen.
final Finder rowR22 = find.byWidgetPredicate(
  (w) => w is RunRow && w.row.key == r22,
);

/// The text field [field] as drawn.
TextField textField(WidgetTester tester, Finder field) =>
    tester.widget<TextField>(field);

/// Whether [field] has the focus.
bool focused(WidgetTester tester, Finder field) =>
    textField(tester, field).focusNode!.hasFocus;

/// What [field] shows.
String shown(WidgetTester tester, Finder field) =>
    textField(tester, field).controller!.text;

/// The run screen's list.
Finder get _list => find
    .descendant(
      of: find.byKey(const Key('runList')),
      matching: find.byType(Scrollable),
    )
    .first;

/// Brings the row R22 into view.
Future<void> seeR22(WidgetTester tester) async {
  await tester.scrollUntilVisible(minutesField, 200, scrollable: _list);
  await tester.ensureVisible(rowR22);
  await tester.pumpAndSettle();
}

/// Types the one key [key] at the end of the field that has the focus, as a
/// keyboard does (the formatters of the field apply to it).
Future<void> press(WidgetTester tester, String key) async {
  final editable = tester
      .widgetList<EditableText>(find.byType(EditableText))
      .singleWhere((e) => e.focusNode.hasFocus);
  tester.testTextInput.enterText('${editable.controller.text}$key');
  await tester.pump();
}

/// Empties the field that has the focus.
Future<void> empty(WidgetTester tester) async {
  tester.testTextInput.enterText('');
  await tester.pump();
}

/// Lets go of the field that has the focus: neither field has it.
Future<void> leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
}

/// The texts drawn under the row R22.
Iterable<String> textsOfR22(WidgetTester tester) => tester
    .widgetList<RichText>(
      find.descendant(of: rowR22, matching: find.byType(RichText)),
    )
    .map((t) => t.text.toPlainText());

/// The sentence of the row R22 as drawn: the text that holds its words.
String sentenceOfR22(WidgetTester tester) => textsOfR22(tester)
    .singleWhere((t) => t.contains('Note surface interval before this dive'));

/// The screen of a run of the shipped Sidewinder list on a real database.
class SidewinderOnScreen {
  SidewinderOnScreen(this.runs, this.runId);

  final RunsRepository runs;
  final int runId;

  /// The view of the run as the real repository reads it, once the writes
  /// that the screen started have ended (as in sub_steps_test.dart).
  Future<RunView> view(WidgetTester tester) async {
    for (var i = 0; i < 100; i++) {
      final read = await tester.runAsync(
        () => runs
            .run(runId)
            .then<RunRead?>((read) => read)
            .timeout(const Duration(milliseconds: 200), onTimeout: () => null),
      );
      if (read != null) {
        expect(read, isA<RunOpened>(), reason: '$read');
        return (read as RunOpened).view;
      }
      await tester.pump();
    }
    fail('the run was not read');
  }

  /// What the run holds for V15.
  Future<RunEntry> stored(WidgetTester tester) async =>
      (await view(tester)).valueOf(v15)!.slots.single.entry;
}

/// Starts the application on a new database seeded with the shipped files,
/// enters a Sidewinder unit with a galvanic cell of the shipped cell types
/// at each position, starts its list through the real runs repository, and
/// opens the run screen by its route.
Future<SidewinderOnScreen> openSidewinder(WidgetTester tester) async {
  final data = await startOnData(
    tester,
    TemporaryDatabaseLocation(temporaryFolder()),
    shippedFiles(),
    clock: _now,
  );
  addTearDown(() async {
    // The screens go first, so that no read runs on a closed database.
    await tester.pumpWidget(const SizedBox.shrink());
    await settleOnData(tester);
    await tester.runAsync(data.close);
  });
  final (runs, runId) = (await tester.runAsync(() async {
    final model = (await (await data.catalogue()).shippedModels()).singleWhere(
      (m) => m.modelKey == 'sidewinder',
    );
    final count = model.cellsAllowed.toSet().single;
    final units = await data.units();
    final unit = await units.addUnit(
      modelId: model.modelId!,
      name: 'Invented unit',
      cellCount: count,
    );
    final galvanic = (await units.cellTypesOffered()).firstWhere(
      (t) => t.kind.valueOrNull == CellKind.galvanic,
    );
    for (var p = 1; p <= count; p++) {
      await units.addCell(
        NewCell(
          unitId: unit,
          cellTypeId: galvanic.id,
          position: p,
          installationDate: CalendarDate(2026, 11, 2),
        ),
      );
    }
    final runs = await data.runs();
    final started = await runs.start(
      unitId: unit,
      definitionId: (await runs.startableLists(unit)).single.definitionId,
      date: CalendarDate(2026, 12, 7),
      time: ClockTime(8, 0),
    );
    return (runs, (started as RunStarted).runId);
  }))!;
  await _openScreen(tester, runId);
  return SidewinderOnScreen(runs, runId);
}

Future<void> _openScreen(WidgetTester tester, int runId) async {
  unawaited(
    RunRoutes.openRun(
      tester.element(find.byType(HomeScreen, skipOffstage: false)),
      runId,
    ),
  );
  await settleOnData(tester, until: runScreenRead);
}

/// The call the fake records for a save of V15, as it writes it.
String saveCall(int? minutes, String? typed) =>
    'saveHoursAndMinutes($fixtureRunId, $r22, $v15, ${const AboutNothing()}, '
    '$minutes, $typed)';

/// The labels and tooltips of every node of the screen, in the order a
/// screen reader goes through them (as in run_semantics_test.dart).
List<String> readingOrder(WidgetTester tester) {
  final out = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    final said = [
      if (data.label.isNotEmpty) data.label,
      if (data.tooltip.isNotEmpty) data.tooltip,
    ].join(' ');
    if (said.isNotEmpty) out.add(said);
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      visit(child);
    }
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return out;
}

void main() {
  group('decision D91 (a) to (c): what the two fields give', () {
    test('a duration: "2" and nothing is 120, nothing and "45" is 45, "0" '
        'and "0" is 0 (a value), "01" and "05" is 65, "1" and "30" is 90; '
        'not a duration yet: "1" and "75" is the text "1:75", nothing and '
        '"75" is ":75"; nothing: both empty', () {
      expect(durationOfFields('2', ''), (120, null));
      expect(durationOfFields('', '45'), (45, null));
      expect(durationOfFields('0', '0'), (0, null));
      expect(durationOfFields('01', '05'), (65, null));
      expect(durationOfFields('1', '30'), (90, null));
      expect(durationOfFields('1', '59'), (119, null));
      expect(durationOfFields('1', '60'), (null, '1:60'));
      expect(durationOfFields('1', '75'), (null, '1:75'));
      expect(durationOfFields('', '75'), (null, ':75'));
      expect(durationOfFields('', ''), (null, null));
    });

    test('decision D91 (d): what the two fields show of what is read: 90 '
        'minutes is "1" and "30"; "1:75" is as typed; anything else cannot '
        'be read and is never a duration', () {
      expect(durationFieldsOf(const RunEntryHoursAndMinutes(90)), ('1', '30'));
      expect(durationFieldsOf(const RunEntryHoursAndMinutes(45)), ('0', '45'));
      expect(durationFieldsOf(const RunEntryTyping('1:75')), ('1', '75'));
      expect(durationFieldsOf(const RunEntryTyping(':75')), ('', '75'));
      expect(durationFieldsOf(const RunEntryEmpty()), ('', ''));
      expect(durationFieldsOf(const RunEntryUnreadable()), isNull);
      expect(durationFieldsOf(const RunEntryTyping('soon')), isNull);
      expect(durationFieldsOf(RunEntryNumber(ExactDecimal.parse('90'))), null);
      expect(
        durationShown(_en, const RunEntryHoursAndMinutes(90)),
        _en.runDurationShown('1', '30'),
      );
      expect(
        durationShown(_en, const RunEntryHoursAndMinutes(45)),
        _en.runDurationShown('0', '45'),
      );
      expect(
        durationShown(_en, RunEntryNumber(ExactDecimal.parse('90'))),
        null,
      );
    });

    test('decision D93 (1), D91 (d) read strictly: a text of the form '
        '"<digits>:<digits>" is the two fields as typed ONLY when its minutes '
        'are 60 or more, the only such text the field writes ("1:60", "1:75", '
        '":75", "000:99"); with minutes of 59 or less, or none ("1:30", '
        '"000:5", "1:", ":", "1:059"), it cannot be read', () {
      for (final (text, fields) in [
        ('1:60', ('1', '60')),
        ('1:75', ('1', '75')),
        (':75', ('', '75')),
        ('000:99', ('000', '99')),
      ]) {
        expect(notADurationYetOf(text), fields, reason: text);
        expect(durationFieldsOf(RunEntryTyping(text)), fields, reason: text);
      }
      for (final text in [
        '1:30',
        '000:5',
        '1:59',
        '1:00',
        '1:',
        ':',
        '1:059',
      ]) {
        expect(notADurationYetOf(text), isNull, reason: text);
        expect(durationFieldsOf(RunEntryTyping(text)), isNull, reason: text);
      }
      // What the field writes is always read back as it was typed.
      for (final (hours, minutes) in [('1', '60'), ('', '75'), ('12', '99')]) {
        final (_, typed) = durationOfFields(hours, minutes);
        expect(notADurationYetOf(typed!), (hours, minutes));
      }
    });
  });

  group('decision D91 (d) and D93 (1): what cannot be read, on the screen '
      '(docs/step-7/reviews/m5/wave-2-review-f.md, "Should" 1 and 3)', () {
    final unreadable = <String, RunEntry>{
      'a text whose minutes are 59 or less ("1:30")': const RunEntryTyping(
        '1:30',
      ),
      'a text with no minutes ("1:")': const RunEntryTyping('1:'),
      'anything else the repository cannot read': const RunEntryUnreadable(),
    };
    for (final MapEntry(key: what, value: entry) in unreadable.entries) {
      testWidgets('in a run in progress, $what: the two fields EMPTY, the '
          'line that says it cannot be read ONCE, and never the line of the '
          'minutes; typed again, the line goes', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(412, 30000);
        addTearDown(tester.view.reset);
        await pumpRunScreen(
          tester,
          fakeRunsWith(sidewinderShapedView(entries: {'fixture.V15': entry})),
        );
        expect(shown(tester, hoursField), '');
        expect(shown(tester, minutesField), '');
        expect(find.text(_en.runDurationNotReadable), findsOneWidget);
        expect(find.text(_en.runDurationMinutesRange), findsNothing);
        // Typed again, the line goes: the fields are the value.
        await tester.showKeyboard(hoursField);
        await press(tester, '2');
        await leave(tester);
        await tester.pumpAndSettle();
        expect(find.text(_en.runDurationNotReadable), findsNothing);
      });

      testWidgets('in a closed run (a record), $what: the line that says it '
          'cannot be read, ONCE, in place of the value; no field', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(412, 30000);
        addTearDown(tester.view.reset);
        await pumpRunScreen(
          tester,
          fakeRunsWith(
            sidewinderShapedView(
              state: RunState.completed,
              entries: {'fixture.V15': entry},
            ),
          ),
        );
        expect(hoursField, findsNothing);
        expect(
          tester.widget<Text>(find.byKey(const Key('runDurationValue'))).data,
          _en.runLabelledValue(_en.runValueLabel, _en.runDurationNotReadable),
        );
        expect(find.textContaining(_en.runDurationNotReadable), findsOneWidget);
        expect(find.text(_en.runDurationMinutesRange), findsNothing);
      });
    }

    testWidgets('a closed run holding "1:75" (not a duration yet when it was '
        'closed): the text as typed, and the line of the minutes', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(412, 30000);
      addTearDown(tester.view.reset);
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            state: RunState.completed,
            entries: {'fixture.V15': const RunEntryTyping('1:75')},
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('runDurationValue'))).data,
        _en.runLabelledValue(_en.runValueLabel, '1:75'),
      );
      expect(find.text(_en.runDurationMinutesRange), findsOneWidget);
      expect(find.textContaining(_en.runDurationNotReadable), findsNothing);
    });
  });

  group('on a real database, the shipped Sidewinder list, 412 x 915', () {
    testWidgets('sheet R22, Q19 a; FIELD-01 "$field01"; CHK-07 "$chk07": '
        'the row R22 shows two fields, hours then minutes, and no longer the '
        'note "cannot be entered"; "1", the read that follows its save, the '
        'action key to the minutes, then "3" and "0": the run holds 90 '
        'minutes, and the sentence of the row says "1 h 30 min"', (
      tester,
    ) async {
      expectQuoted(chk07);
      expectQuoted(field01);
      phoneAt(tester, 1);
      final run = await openSidewinder(tester);
      await seeR22(tester);
      expect(hoursField, findsOneWidget);
      expect(minutesField, findsOneWidget);
      expect(
        find.descendant(of: rowR22, matching: find.text(_en.runCannotBeTyped)),
        findsNothing,
      );
      expect(sentenceOfR22(tester), contains(placeholderBlank));
      await tester.showKeyboard(hoursField);
      await press(tester, '1');
      // The save of "1" ends, and the screen reads the run again: the
      // repository's view now holds 60 minutes.
      await settleOnData(tester);
      expect(await run.stored(tester), const RunEntryHoursAndMinutes(60));
      expect(focused(tester, hoursField), isTrue);
      expect(shown(tester, minutesField), '', reason: 'no read written in it');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      expect(focused(tester, minutesField), isTrue);
      await press(tester, '3');
      await settleOnData(tester);
      await press(tester, '0');
      await settleOnData(tester);
      expect(shown(tester, hoursField), '1');
      expect(shown(tester, minutesField), '30');
      expect(await run.stored(tester), const RunEntryHoursAndMinutes(90));
      await leave(tester);
      await settleOnData(tester);
      expect(shown(tester, minutesField), '30');
      expect(
        sentenceOfR22(tester),
        contains(
          'Note surface interval before this dive: '
          '${_en.runDurationShown('1', '30')}',
        ),
      );
      expect(sentenceOfR22(tester), isNot(contains(placeholderBlank)));
      // A duration is the value: the requirement is no longer said
      // (decision D76 (b)).
      expect(textsOfR22(tester), isNot(contains(_en.runOptional)));
    });

    testWidgets('decision D91 (b): "1" and "75" is saved as the text "1:75" '
        'with no number; the line "the minutes go from 0 to 59" shows only '
        'once neither field has the focus; the completion is not stopped by '
        'it, V15 being optional ("$sheetV15"); emptied, the value is cleared, '
        'the blank and "Optional" come back', (tester) async {
      phoneAt(tester, 1);
      final run = await openSidewinder(tester);
      await seeR22(tester);
      await tester.showKeyboard(hoursField);
      await press(tester, '1');
      await settleOnData(tester);
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      await press(tester, '7');
      await settleOnData(tester);
      await press(tester, '5');
      await settleOnData(tester);
      expect(await run.stored(tester), const RunEntryTyping('1:75'));
      expect(focused(tester, minutesField), isTrue);
      expect(textsOfR22(tester), isNot(contains(_en.runDurationMinutesRange)));
      await tester.showKeyboard(hoursField);
      await tester.pump();
      expect(textsOfR22(tester), isNot(contains(_en.runDurationMinutesRange)));
      await leave(tester);
      await settleOnData(tester);
      expect(
        textsOfR22(tester).where((t) => t == _en.runDurationMinutesRange),
        hasLength(1),
      );
      expect(sentenceOfR22(tester), contains(placeholderBlank));
      expect(sentenceOfR22(tester), isNot(contains('1:75')));
      expect(textsOfR22(tester), contains(_en.runOptional));
      final view = await run.view(tester);
      expect(
        view.blockers.where((b) => b.valueKey == v15),
        isEmpty,
        reason: 'V15 is optional',
      );
      expect(
        File('docs/content/sidewinder.md').readAsStringSync(),
        contains(sheetV15),
      );
      // Emptied: both fields.
      await tester.showKeyboard(minutesField);
      await empty(tester);
      await settleOnData(tester);
      await tester.showKeyboard(hoursField);
      await empty(tester);
      await settleOnData(tester);
      await leave(tester);
      await settleOnData(tester);
      expect(await run.stored(tester), const RunEntryEmpty());
      expect(sentenceOfR22(tester), contains(placeholderBlank));
      expect(textsOfR22(tester), contains(_en.runOptional));
      expect(textsOfR22(tester), isNot(contains(_en.runDurationMinutesRange)));
    });

    testWidgets('killed and opened again (a new screen on the same data): '
        'the two fields as they were left, for a duration and for a duration '
        'not complete yet', (tester) async {
      phoneAt(tester, 1);
      final run = await openSidewinder(tester);
      for (final (minutes, entry) in [
        ('30', const RunEntryHoursAndMinutes(90)),
        ('75', const RunEntryTyping('1:75')),
      ]) {
        await seeR22(tester);
        await tester.showKeyboard(hoursField);
        await empty(tester);
        await press(tester, '1');
        await settleOnData(tester);
        await tester.showKeyboard(minutesField);
        await empty(tester);
        for (final key in minutes.split('')) {
          await press(tester, key);
          await settleOnData(tester);
        }
        expect(await run.stored(tester), entry);
        // The screen is taken off, then a new one is opened on the run.
        Navigator.of(tester.element(hoursField)).pop();
        await settleOnData(tester);
        expect(hoursField, findsNothing);
        await _openScreen(tester, run.runId);
        await seeR22(tester);
        expect(shown(tester, hoursField), '1', reason: minutes);
        expect(shown(tester, minutesField), minutes, reason: minutes);
        expect(
          textsOfR22(tester).contains(_en.runDurationMinutesRange),
          minutes == '75',
        );
      }
    });
  });

  group('on the views of the real repository, 412 x 915', () {
    testWidgets('CHK-07 "$chk07": each keystroke saves what the two fields '
        'hold, in order: "1" saves 60, then, after the action key, "3" saves '
        '63 and "0" saves 90; a read with 60 minutes that arrives between the '
        'two fields writes nothing in them (a "0" written in the minutes '
        'would have made "30" into "03")', (tester) async {
      expectQuoted(chk07);
      phoneAt(tester, 1);
      final reads = await realViewsWithV15(tester);
      final runs = FakeRunsRepository()..runs[fixtureRunId] = reads[null]!;
      await pumpRunScreen(tester, runs);
      await seeR22(tester);
      await tester.showKeyboard(hoursField);
      await press(tester, '1');
      await tester.pumpAndSettle();
      expect(runs.calls, [saveCall(60, null)]);
      // The read that follows that save: the repository's view with 60.
      await showRead(tester, runs, (reads[60]! as RunOpened).view);
      expect(shown(tester, minutesField), '');
      expect(shown(tester, hoursField), '1');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(focused(tester, minutesField), isTrue);
      await press(tester, '3');
      await tester.pumpAndSettle();
      await showRead(tester, runs, (reads[63]! as RunOpened).view);
      await press(tester, '0');
      await tester.pumpAndSettle();
      expect(runs.calls, [
        saveCall(60, null),
        saveCall(63, null),
        saveCall(90, null),
      ]);
      expect(shown(tester, minutesField), '30');
      // "7" then "5" in the minutes after "1": the text, then emptied.
      await empty(tester);
      await tester.pumpAndSettle();
      await press(tester, '7');
      await press(tester, '5');
      await tester.pumpAndSettle();
      await tester.showKeyboard(hoursField);
      await empty(tester);
      await tester.pumpAndSettle();
      await tester.showKeyboard(minutesField);
      await empty(tester);
      await tester.pumpAndSettle();
      expect(runs.calls.sublist(3), [
        saveCall(60, null),
        saveCall(67, null),
        saveCall(null, '1:75'),
        saveCall(null, ':75'),
        saveCall(null, null),
      ]);
    });

    testWidgets('a read never writes into either field while either has the '
        'focus; once neither has it, a read that brings something else is '
        'shown', (tester) async {
      phoneAt(tester, 1);
      final reads = await realViewsWithV15(tester);
      final runs = FakeRunsRepository()..runs[fixtureRunId] = reads[null]!;
      await pumpRunScreen(tester, runs);
      await seeR22(tester);
      await tester.showKeyboard(minutesField);
      await showRead(tester, runs, (reads[90]! as RunOpened).view);
      expect(shown(tester, hoursField), '');
      expect(shown(tester, minutesField), '');
      await leave(tester);
      await tester.pumpAndSettle();
      expect(shown(tester, hoursField), '1');
      expect(shown(tester, minutesField), '30');
      await showRead(tester, runs, (reads['1:75']! as RunOpened).view);
      expect(shown(tester, minutesField), '75');
      expect(
        textsOfR22(tester).where((t) => t == _en.runDurationMinutesRange),
        hasLength(1),
      );
    });

    testWidgets('what a screen reader hears: each field by the step, the '
        'value, "hours" or "minutes" in words, and "Optional"; the duration '
        'of a closed run in words', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(412, 30000);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      final reads = await realViewsWithV15(tester);
      final view = (reads[null]! as RunOpened).view;
      final number = view.rows.singleWhere((r) => r.key == r22).number!;
      await pumpRunScreen(
        tester,
        FakeRunsRepository()..runs[fixtureRunId] = reads[null]!,
      );
      final name = _en.runStepValueSpoken('$number', _en.runValueLabel);
      final order = readingOrder(tester);
      final hours = order.indexWhere(
        (s) => s.contains(
          '$name, ${_en.runDurationHoursWord}, ${_en.runOptional}',
        ),
      );
      final minutes = order.indexWhere(
        (s) => s.contains(
          '$name, ${_en.runDurationMinutesWord}, ${_en.runOptional}',
        ),
      );
      expect(hours, isNonNegative, reason: '$order');
      expect(minutes, greaterThan(hours), reason: '$order');
      semantics.dispose();
    });

    testWidgets('what a screen reader hears of a closed run: the value and '
        'its duration in words, with the plural forms', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(412, 30000);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      // A closed run: the duration in words, with its plural forms.
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            state: RunState.completed,
            entries: {'fixture.V15': const RunEntryHoursAndMinutes(61)},
          ),
        ),
      );
      final order = readingOrder(tester);
      expect(
        order,
        contains(
          _en.runLabelledValue(_en.runValueLabel, _en.runDurationSpoken(1, 1)),
        ),
      );
      expect(_en.runDurationSpoken(1, 1), '1 hour 1 minute');
      expect(_en.runDurationSpoken(0, 45), '0 hours 45 minutes');
      semantics.dispose();
    });

    testWidgets('what a screen reader hears of a closed run holding 125 '
        'minutes: the hours THEN the minutes, "2 hours 5 minutes", never the '
        'two swapped (docs/step-7/reviews/m5/wave-2-review-f.md, "Should" 4)', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(412, 30000);
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await pumpRunScreen(
        tester,
        fakeRunsWith(
          sidewinderShapedView(
            state: RunState.completed,
            entries: {'fixture.V15': const RunEntryHoursAndMinutes(125)},
          ),
        ),
      );
      expect(_en.runDurationSpoken(2, 5), '2 hours 5 minutes');
      expect(
        durationSpoken(_en, const RunEntryHoursAndMinutes(125)),
        '2 hours 5 minutes',
      );
      expect(
        readingOrder(tester),
        contains(_en.runLabelledValue(_en.runValueLabel, '2 hours 5 minutes')),
      );
      semantics.dispose();
    });

    testWidgets('a STALE read is never shown: "1", then "3" and "0" in the '
        'minutes, the field left before any read came; the read made after '
        'the save of "1" (60 minutes) then arrives: the fields keep "1" and '
        '"30", the duration the diver typed (docs/step-7/reviews/m5/'
        'wave-2-review-f.md, "Should" 5)', (tester) async {
      phoneAt(tester, 1);
      final reads = await realViewsWithV15(tester);
      final runs = FakeRunsRepository()..runs[fixtureRunId] = reads[null]!;
      await pumpRunScreen(tester, runs);
      await seeR22(tester);
      await tester.showKeyboard(hoursField);
      await press(tester, '1');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      await press(tester, '3');
      await press(tester, '0');
      await leave(tester);
      await tester.pumpAndSettle();
      expect(runs.calls.last, saveCall(90, null));
      await showRead(tester, runs, (reads[60]! as RunOpened).view);
      expect(shown(tester, hoursField), '1');
      expect(shown(tester, minutesField), '30');
      // The read of what was typed last, then a later change made
      // elsewhere (a new read with 63): shown, the fields follow it.
      await showRead(tester, runs, (reads[90]! as RunOpened).view);
      expect(shown(tester, minutesField), '30');
      await showRead(tester, runs, (reads[63]! as RunOpened).view);
      expect(shown(tester, hoursField), '1');
      expect(shown(tester, minutesField), '3');
    });
  });
}
