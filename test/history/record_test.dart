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

// The record of a past checklist (lib/ui/history/record_screen.dart; task H
// of the trip build; map of M7, W7, W8 and E.7), over the fake runs
// repository: each state of the screen; the head (the outcome, TX7 for an
// aborted run, the reason as typed, the date and the time, the unit, the
// diver, the location, the buddy), the notice of a draft (TX8), the check
// of the fingerprint; every row of the view in order, drawn read-only; the
// judgements EXACTLY as the view carries them, at their level, "at least"
// never as a decided level, "not judged" in a neutral box, the warning that
// the checklist could not be judged at its abort at the top; the parts with
// a new holder of the "keep going" choices each. The record is a TEST
// FIXTURE, INVENTED (test/history/history_fixtures.dart); the durations of
// its two timed steps are the shipped timers of rows R35 and R37, never
// typed here.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show HeaderField, Tick, WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/common/draft_notice.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/history/record_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/parts/part_texts.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart' show stateText;
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_texts.dart';
import 'package:universal_ccr_checklist/widgets/cell_age/cell_age_warnings.dart';

import '../data/repositories/runs_repository_support.dart' show expectQuoted;
import '../support/app_fixtures.dart';
import '../support/fake_runs_repository.dart';
import '../support/units_fixtures.dart' show readLabels;
import 'history_fixtures.dart';

// CHK-16, REQUIREMENTS.md line 178.
const chk16 =
    'List past checklists: each element of the list is clickable and shows a '
    'read-only representation of the checklist.';
// CHK-36, REQUIREMENTS.md line 173.
const chk36 = 'An aborted checklist is kept in the history';
// REQUIREMENTS.md line 173: the reason of an abort.
const reason = 'a reason can be given (optional)';
// REQUIREMENTS.md line 32: the notice of a unit not validated.
const draft =
    'On a unit that I have not validated yet, the application shows a '
    'visible notice';
// REQUIREMENTS.md line 92: the time held.
const held = 'The time a test was really held is recorded.';
// REQUIREMENTS.md line 89.
const levels =
    'there are three levels, info (in blue for example), warning (in orange) '
    'and critical warning (in red).';

final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

Finder rowOf(String key) => find.byKey(ValueKey('recordRow.$key'));

Finder inRow(String key, Finder matching) =>
    find.descendant(of: rowOf(key), matching: matching);

Future<FakeRunsRepository> showRecord(
  WidgetTester tester,
  RecordRead read, {
  Locale? locale,
}) async {
  final runs = FakeRunsRepository()..records[fixtureRunId] = read;
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: historyData(runs),
    locale: locale,
  );
  await openRecord(tester, fixtureRunId);
  return runs;
}

/// The text of the judgement box of [judgement] as the screen words it.
String boxText(WidgetTester tester, RunJudgementView judgement) =>
    judgementBox(tester.element(find.byType(RecordScreen)), judgement).$1;

void main() {
  testWidgets('CHK-16 "$chk16" (the record): every row of the view, in its '
      'order, numbered as on the run, each step with its state in words and '
      'its icon, read-only', (tester) async {
    expectQuoted(chk16);
    final record = fixtureRecord();
    await showRecord(tester, RecordOpened(record));
    final rows = record.view.rows.toList();
    var top = double.negativeInfinity;
    for (final row in rows) {
      final found = rowOf(row.key);
      await tester.ensureVisible(found);
      await tester.pumpAndSettle();
      expect(found, findsOneWidget, reason: row.key);
      final y =
          tester.getTopLeft(found).dy
          // ensureVisible scrolled: add the offset of the list.
          +
          tester
              .state<ScrollableState>(
                find
                    .descendant(
                      of: find.byKey(const Key('recordList')),
                      matching: find.byType(Scrollable),
                    )
                    .first,
              )
              .position
              .pixels;
      expect(y, greaterThan(top), reason: '${row.key} after the one before');
      top = y;
      final step = row.step;
      if (step == null) continue;
      final words = stateText(en, step.state);
      expect(
        inRow(
          row.key,
          find.text(
            step.tick == const Known(Tick.optional)
                ? en.runStepStateOptional(words)
                : words,
          ),
        ),
        findsOneWidget,
        reason: row.key,
      );
      expect(
        inRow(
          row.key,
          find.byIcon(switch (step.state) {
            AnswerState.passed => Icons.check_box,
            AnswerState.failed => Icons.cancel,
            AnswerState.skipped => Icons.remove_circle_outline,
            AnswerState.notAnswered => Icons.check_box_outline_blank,
          }),
        ),
        findsWidgets,
        reason: row.key,
      );
      final number = row.number;
      if (number != null) {
        expect(
          inRow(row.key, find.textContaining('$number. ')),
          findsWidgets,
          reason: row.key,
        );
      }
    }
  });

  testWidgets('the head of a completed record: its outcome, then, of the '
      'date and the time, the unit, the diver, the location and the buddy, '
      'each line that no header row of the record shows; a screen reader '
      'reads it in that order, one line each', (tester) async {
    final semantics = tester.ensureSemantics();
    final record = fixtureRecord();
    await showRecord(tester, RecordOpened(record));
    final view = record.view;
    final head = view.head;
    final inRows = {
      for (final header in view.headers)
        if (header.field case final HeaderField field) field,
    };
    final labels = readLabels(tester, find.byType(RecordHead));
    expect(labels, [
      en.historyOutcomeCompleted,
      if (!inRows.contains(HeaderField.date))
        en.runLabelledValue(
          en.historyDateLabel,
          en.runDateAndTime(head.date.format(), head.time!.format()),
        ),
      en.runLabelledValue(en.historyUnitLabel, head.unitName),
      if (!inRows.contains(HeaderField.diver))
        en.runLabelledValue(en.historyDiverLabel, view.diverName!),
      if (!inRows.contains(HeaderField.location))
        en.runLabelledValue(en.historyLocationLabel, en.runNoValue),
      if (!inRows.contains(HeaderField.buddy))
        en.runLabelledValue(en.historyBuddyLabel, en.runNoValue),
    ]);
    expect(find.byKey(const Key('recordAbortReason')), findsNothing);
    semantics.dispose();
  });

  testWidgets('a readable record shows the diver, the date, the location and '
      'the buddy once, in its header rows, never again in its head; a record '
      'that cannot be read, whose rows are not drawn, shows the date and the '
      'time in its head (review of task H, "Should" 4)', (tester) async {
    final record = fixtureRecord();
    final view = record.view;
    final head = view.head;
    final keyOf = {
      for (final header in view.headers)
        if (header.field case final HeaderField field) field: header.key,
    };
    // The INVENTED view has a header row of each of the four.
    expect(
      keyOf.keys,
      containsAll([
        HeaderField.diver,
        HeaderField.date,
        HeaderField.location,
        HeaderField.buddy,
      ]),
    );
    await showRecord(tester, RecordOpened(record));
    for (final key in keyOf.values) {
      expect(
        find.byKey(ValueKey('recordRow.$key'), skipOffstage: false),
        findsOneWidget,
        reason: key,
      );
    }
    for (final key in [
      'recordDate',
      'recordDiver',
      'recordLocation',
      'recordBuddy',
    ]) {
      expect(find.byKey(Key(key), skipOffstage: false), findsNothing);
    }
    // The diver's name and the date, each drawn once on the whole record.
    expect(
      find.textContaining(view.diverName!, skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.textContaining(head.date.format(), skipOffstage: false),
      findsOneWidget,
    );
    await showRecord(
      tester,
      RecordUnreadable(head, recorded: const [], hash: RunHashCheck.matches),
    );
    expect(
      find.descendant(
        of: find.byType(RecordHead),
        matching: find.text(
          en.runLabelledValue(
            en.historyDateLabel,
            en.runDateAndTime(head.date.format(), head.time!.format()),
          ),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('CHK-36 "$chk36": the record of an aborted run says its outcome '
      'by text TX7 (Q22 (a)), and the reason "$reason" as the diver typed '
      'it; with no reason, that none was given', (tester) async {
    expectQuoted(chk36);
    expectQuoted(reason);
    await showRecord(
      tester,
      RecordOpened(
        fixtureRecord(state: RunState.aborted, abortReason: fixtureAbortReason),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(RecordHead),
        matching: find.text(en.historyOutcomeAborted),
      ),
      findsOneWidget,
    );
    expect(
      find.text(en.historyAbortReason(fixtureAbortReason)),
      findsOneWidget,
    );
    await showRecord(
      tester,
      RecordOpened(fixtureRecord(state: RunState.aborted)),
    );
    expect(find.text(en.historyOutcomeAborted), findsOneWidget);
    expect(find.text(en.historyNoAbortReason), findsOneWidget);
  });

  testWidgets('"$draft": the notice of a draft (TX8) when the frozen copies '
      'of the record are drafts (Q22 (b)), and only then', (tester) async {
    expectQuoted(draft);
    await showRecord(tester, RecordOpened(fixtureRecord()));
    expect(find.byType(DraftNotice), findsOneWidget);
    await showRecord(
      tester,
      RecordOpened(fixtureRecord(showsDraftNotice: false)),
    );
    expect(find.byType(DraftNotice), findsNothing);
  });

  testWidgets('the fingerprint: a record that does not match it says so in '
      'the colours of a warning, and the rest is still shown; one that '
      'cannot be checked says so in a neutral line, never as matching; one '
      'that matches says nothing', (tester) async {
    final record = fixtureRecord(hash: RunHashCheck.differs);
    await showRecord(tester, RecordOpened(record));
    final differs = find.byKey(const Key('recordHashDiffers'));
    expect(differs, findsOneWidget);
    expect(
      find.descendant(of: differs, matching: find.text(en.historyHashDiffers)),
      findsOneWidget,
    );
    expect(
      tester.widget<NoticeBox>(differs).style,
      levelStyle(tester.element(differs), WarningLevel.warning),
    );
    expect(find.byKey(const Key('recordHashNotChecked')), findsNothing);
    for (final row in record.view.rows) {
      expect(rowOf(row.key), findsOneWidget, reason: 'still shown');
    }

    await showRecord(
      tester,
      RecordOpened(fixtureRecord(hash: RunHashCheck.cannotBeChecked)),
    );
    final notChecked = find.byKey(const Key('recordHashNotChecked'));
    expect(notChecked, findsOneWidget);
    expect(
      find.descendant(
        of: notChecked,
        matching: find.text(en.historyHashNotChecked),
      ),
      findsOneWidget,
    );
    expect(tester.widget<NoticeBox>(notChecked).style, isNull);
    expect(find.byKey(const Key('recordHashDiffers')), findsNothing);

    await showRecord(tester, RecordOpened(fixtureRecord()));
    expect(find.byKey(const Key('recordHashDiffers')), findsNothing);
    expect(find.byKey(const Key('recordHashNotChecked')), findsNothing);
  });

  testWidgets('"$levels" The judgements EXACTLY as the record carries them: '
      'a decided level by its word, its icon and its colour; "at least" its '
      'level, never as the decided level (D37); "not judged" in a neutral '
      'box; a failed step whose closing recorded nothing shows nothing '
      '(nothing is judged again)', (tester) async {
    expectQuoted(levels);
    final record = fixtureRecord(
      states: const {
        'fixture.R8': AnswerState.failed,
        'fixture.R13': AnswerState.failed,
      },
    );
    await showRecord(tester, RecordOpened(record));
    final judged = fixtureRecordJudged();
    for (final judgement in judged['fixture.R8']!) {
      final text = boxText(tester, judgement);
      final box = find.ancestor(
        of: inRow('fixture.R8', find.text(text)),
        matching: find.byType(NoticeBox),
      );
      expect(box, findsOneWidget, reason: text);
      final style = tester.widget<NoticeBox>(box).style;
      switch (judgement) {
        case RunWarningAt(:final warning):
          expect(text, startsWith(levelWord(en, warning.level)));
          expect(style, levelStyle(tester.element(box), warning.level));
          expect(
            find.descendant(of: box, matching: find.byIcon(style!.icon)),
            findsOneWidget,
          );
        case RunNotJudged():
          expect(style, isNull);
        case RunWarningAtLeast():
          fail('none on R8');
      }
    }
    final atLeast = judged['fixture.V14']!.single as RunWarningAtLeast;
    final atLeastText = boxText(tester, atLeast);
    expect(
      atLeastText,
      en.runWarningAtLeast(
        levelWord(en, atLeast.warning.level),
        'fixture.Q17',
        warningSentence(
          tester.element(find.byType(RecordScreen)),
          atLeast.warning,
        ),
      ),
    );
    expect(inRow('fixture.R20', find.text(atLeastText)), findsOneWidget);
    // Never the line of the decided level.
    expect(
      find.text(boxText(tester, RunWarningAt(atLeast.warning))),
      findsNothing,
    );
    // A step failed whose closing recorded nothing: nothing under it.
    expect(inRow('fixture.R13', find.byType(NoticeBox)), findsNothing);
    expect(find.text(en.runWarningFailedStep), findsNothing);
  });

  testWidgets('the warning that the checklist could not be judged when it '
      'was aborted (notJudgedAtClosing, recorded at an abort only) is at the '
      'top, at the level it was recorded with, never dropped', (tester) async {
    final record = fixtureRecord(state: RunState.aborted);
    await showRecord(tester, RecordOpened(record));
    final warning = fixtureNotJudgedAtClosing();
    final text = en.warningLine(
      levelWord(en, warning.level),
      en.historyNotJudgedAtAbort,
    );
    final box = find.ancestor(
      of: find.text(text),
      matching: find.byType(NoticeBox),
    );
    expect(box, findsOneWidget);
    expect(
      tester.widget<NoticeBox>(box).style,
      levelStyle(tester.element(box), warning.level),
    );
    expect(
      tester.getTopLeft(box).dy,
      lessThan(tester.getTopLeft(rowOf(record.view.headers.first.key)).dy),
    );
  });

  testWidgets('each value with its unit and the decimal mark of the phone\'s '
      'region as the view gives it; each typed reading of the worksheet at '
      'its cell, drawn from its entry with no target', (tester) async {
    final record = fixtureRecord();
    await showRecord(tester, RecordOpened(record));
    expect(inRow('fixture.R20', find.textContaining('3.9 V')), findsOneWidget);
    for (final (row, column) in [
      ('fixture.R11', 'fixture.C1'),
      ('fixture.R42', 'fixture.C3'),
    ]) {
      for (var p = 1; p <= 3; p++) {
        final entry = fixtureRecordEntries()['$column.$p']! as RunEntryNumber;
        final label = column == 'fixture.C1'
            ? 'Fixture typed one'
            : 'Fixture typed two';
        final value = en.runNumberWithUnit(entry.number.toString(), 'mV');
        final heard = en.runLabelledValue(
          en.worksheetFieldLabel(en.worksheetCellName(p), label),
          value,
        );
        // At its cell, at the row that fills its column (the INVENTED
        // view of the run screen carries the readings of a half at its own
        // row only; the test on the real repository reads both rows).
        expect(
          find.descendant(
            of: inRow(row, find.byKey(ValueKey('worksheetLine:$p'))),
            // The value drawn alone at its cell, heard with its cell and its
            // column (decision D72 (b)).
            matching: find.byWidgetPredicate(
              (w) => w is Text && w.data == value && w.semanticsLabel == heard,
            ),
          ),
          findsOneWidget,
          reason: '$row $column $p',
        );
      }
    }
    // The phone in a French region: the decimal mark of its region.
    tester.platformDispatcher.localesTestValue = [const Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await showRecord(tester, RecordOpened(record));
    expect(inRow('fixture.R20', find.textContaining('3,9')), findsOneWidget);
  });

  testWidgets('the age of a cell with no fresh judgement: its age and its '
      'installation date only, at the position stored with it', (tester) async {
    final record = fixtureRecord();
    await showRecord(tester, RecordOpened(record));
    expect(find.byType(CellAgeWarnings), findsNothing);
    final ages = record.view.rows
        .singleWhere((r) => r.key == 'fixture.R10')
        .values
        .single
        .slots;
    expect(
      ages[1].position,
      const RunCellAtPosition(2, cellId: fixtureStoredCellId),
    );
    for (final slot in ages) {
      final entry = slot.entry as RunEntryCellAge;
      expect(entry.judged, isNull);
      expect(
        inRow(
          'fixture.R10',
          find.text(
            en.runCellAge(
              '${slot.position!.position}',
              en.ageMonths(entry.age!.count.toInt()),
              entry.installationDate!.format(),
            ),
          ),
        ),
        findsOneWidget,
      );
    }
    expect(find.text(en.cellInstallationDateMissing), findsNothing);
  });

  testWidgets('"$held" A timed step shows its duration and the time held as '
      'recorded; a timer that never ran says so, never a time of 0', (
    tester,
  ) async {
    expectQuoted(held);
    await showRecord(tester, RecordOpened(fixtureRecord()));
    final r37 = shippedTimer('sidewinder.R37') as TimedRow;
    final duration = durationWords(
      en,
      r37.duration.number,
      r37.duration.unit,
      '.',
    );
    expect(
      inRow(
        'fixture.R37',
        find.text(en.timerHeldOf(clockText(fixtureHeld), duration)),
      ),
      findsOneWidget,
    );
    expect(inRow('fixture.R35', find.text(en.timerNotRun)), findsOneWidget);
    expect(
      inRow('fixture.R35', find.textContaining('0:00')),
      findsNothing,
      reason: 'never a time held of 0 for a timer that never ran',
    );
  });

  testWidgets('the parts of a record get readOnly true and a NEW holder of '
      'the "keep going" choices each, never one shared (decision D64 (c))', (
    tester,
  ) async {
    final runs = FakeRunsRepository()
      ..records[fixtureRunId] = RecordOpened(fixtureRecord());
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: historyData(runs),
    );
    final parts = RecordingParts();
    final navigator = Navigator.of(tester.element(find.byType(HomeScreen)));
    for (var i = 0; i < 2; i++) {
      unawaited(
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => RecordScreen(runId: fixtureRunId, parts: parts),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }
    expect(parts.contexts, isNotEmpty);
    expect(parts.contexts.every((c) => c.readOnly), isTrue);
    final holders = {
      for (final c in parts.contexts) identityHashCode(c.keepGoing),
    };
    expect(holders, hasLength(parts.contexts.length));
  });

  testWidgets('the free notes as typed', (tester) async {
    final record = fixtureRecord();
    await showRecord(tester, RecordOpened(record));
    expect(
      find.text(en.runLabelledValue(en.runNotesLabel, record.view.notes!)),
      findsOneWidget,
    );
  });

  testWidgets('a record that cannot be fully read: its head, one sentence '
      'that it cannot be fully read, the check of its fingerprint, and the '
      'warnings recorded as stored, in their order, with their levels', (
    tester,
  ) async {
    final recorded = [
      RunWarningAt(fixtureNotJudgedAtClosing()),
      RunWarningAt(fixtureWarning(WarningLevel.critical)),
      RunWarningAt(fixtureWarning(WarningLevel.info)),
    ];
    final head = closedHead(
      fixtureHead(),
      RunState.aborted,
      abortReason: fixtureAbortReason,
    );
    await showRecord(
      tester,
      RecordUnreadable(head, recorded: recorded, hash: RunHashCheck.differs),
    );
    expect(find.text(en.historyOutcomeAborted), findsOneWidget);
    expect(
      find.text(en.historyAbortReason(fixtureAbortReason)),
      findsOneWidget,
    );
    expect(find.text(en.historyRecordUnreadable), findsOneWidget);
    expect(find.byKey(const Key('recordHashDiffers')), findsOneWidget);
    final texts = [
      en.warningLine(
        levelWord(en, WarningLevel.warning),
        en.historyNotJudgedAtAbort,
      ),
      boxText(tester, recorded[1]),
      boxText(tester, recorded[2]),
    ];
    final tops = [for (final t in texts) tester.getTopLeft(find.text(t)).dy];
    expect(tops, [...tops]..sort());
    for (final (i, j) in recorded.indexed) {
      final box = find.ancestor(
        of: find.text(texts[i]),
        matching: find.byType(NoticeBox),
      );
      expect(
        tester.widget<NoticeBox>(box).style,
        levelStyle(tester.element(box), j.warning.level),
      );
    }
  });

  // The review of the texts wave, domain:outcome, item 6: the sentence left
  // out the unit and the reason of an abort, which the screen shows. What
  // the head of a record that cannot be read shows, in order, is what the
  // sentence names; the check of the fingerprint is shown only when it does
  // not match or cannot be checked.
  for (final state in [RunState.aborted, RunState.completed]) {
    testWidgets('a record that cannot be fully read ($state): its head shows '
        'what historyRecordUnreadable names, and the check of the '
        'fingerprint only when it does not match', (tester) async {
      final semantics = tester.ensureSemantics();
      final head = closedHead(
        fixtureHead(),
        state,
        abortReason: state == RunState.aborted ? fixtureAbortReason : null,
      );
      await showRecord(
        tester,
        RecordUnreadable(head, recorded: const [], hash: RunHashCheck.matches),
      );
      expect(find.text(en.historyRecordUnreadable), findsOneWidget);
      expect(readLabels(tester, find.byType(RecordHead)), [
        if (state == RunState.aborted) ...[
          en.historyOutcomeAborted,
          en.historyAbortReason(fixtureAbortReason),
        ] else
          en.historyOutcomeCompleted,
        en.runLabelledValue(
          en.historyDateLabel,
          en.runDateAndTime(head.date.format(), head.time!.format()),
        ),
        en.runLabelledValue(en.historyUnitLabel, head.unitName),
      ]);
      for (final key in ['recordHashDiffers', 'recordHashNotChecked']) {
        expect(find.byKey(Key(key)), findsNothing, reason: key);
      }
      semantics.dispose();
    });
  }

  testWidgets('loading, then a read that fails with "Try again", which reads '
      'again', (tester) async {
    final runs = FakeRunsRepository()
      ..records[fixtureRunId] = RecordOpened(fixtureRecord());
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: historyData(runs),
    );
    // Held only once the application has started: the home screen reads the
    // runs too (the run in progress), and would wait with the record.
    runs.holdReads = Completer<void>();
    await openRecord(tester, fixtureRunId, settle: false);
    expect(find.text(en.historyRecordLoading), findsOneWidget);
    runs
      ..readFailure = StateError('fixture: a read that fails')
      ..holdReads!.complete()
      ..holdReads = null;
    await tester.pumpAndSettle();
    expect(find.text(en.historyRecordReadFailed), findsOneWidget);
    runs.readFailure = null;
    await tester.tap(find.text(en.commonTryAgain));
    await tester.pumpAndSettle();
    expect(find.byType(RecordHead), findsOneWidget);
  });

  testWidgets('a run gone says so', (tester) async {
    await showRecord(tester, const RunGone());
    expect(find.text(en.historyRecordGone), findsOneWidget);
    expect(find.byType(RecordHead), findsNothing);
  });

  testWidgets('a run still in progress has no record: its screen is opened, '
      'once; back on the record, a sentence and a button to open it again', (
    tester,
  ) async {
    final runs = FakeRunsRepository()
      ..records[fixtureRunId] = RecordInProgress(fixtureHead())
      ..runs[fixtureRunId] = RunOpened(sidewinderShapedView());
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: historyData(runs),
    );
    await openRecord(tester, fixtureRunId);
    expect(find.byType(RunScreen), findsOneWidget);
    expect(
      tester.widget<RunScreen>(find.byType(RunScreen)).runId,
      fixtureRunId,
    );
    Navigator.of(tester.element(find.byType(RunScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsNothing);
    expect(find.text(en.historyRecordInProgress), findsOneWidget);
    runs.emit(DataChange(const {DataArea.runs}));
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsNothing, reason: 'opened once');
    await tester.tap(find.byKey(const Key('recordOpenRun')));
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsOneWidget);
  });

  testWidgets('a screen put on top (a touch on a notification, decision D62 '
      '(e)) leaves the record as it was under it', (tester) async {
    await showRecord(tester, RecordOpened(fixtureRecord()));
    final before = tester.state(find.byType(RecordScreen));
    final navigator = Navigator.of(tester.element(find.byType(RecordScreen)));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(RecordScreen)), same(before));
    expect(find.byType(RecordHead), findsOneWidget);
  });
}
