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

// The list of the past checklists of a unit (lib/ui/history/history_screen.dart;
// task H of the trip build; map of M7, W6 and E.6), over the fake runs
// repository: each state of the screen, the order of the repository kept,
// each run a row with its date and time, its title, its outcome in words and
// what its closing recorded, the run in progress opening the RUN, a closed
// run opening its RECORD, the notice of a draft, the reads, the order of what
// a screen reader reads. The runs, their titles, days and counts are TEST
// FIXTURES, INVENTED (test/history/history_fixtures.dart).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/common/draft_notice.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/history/history_screen.dart';
import 'package:universal_ccr_checklist/ui/history/record_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../data/repositories/runs_repository_support.dart'
    show expectQuoted, shippedFiles;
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
// REQUIREMENTS.md line 89, the levels; the list shows a level only when it
// is critical (map of M7, O7).
const levels =
    'there are three levels, info (in blue for example), warning (in orange) '
    'and critical warning (in red).';
// REQUIREMENTS.md line 39.
const dates = 'Dates:** YYYY-MM-DD.';

final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// The rows of the list, in the order drawn, by the number of their run.
List<int> rowsDrawn(WidgetTester tester) => [
  for (final element in find.byType(HistoryRow).evaluate())
    (element.widget as HistoryRow).entry.head.runId,
];

Finder rowOf(int runId) => find.byKey(ValueKey('historyRow.$runId'));

Future<FakeRunsRepository> start(
  WidgetTester tester, {
  List<RunHistoryEntry>? entries,
  bool draft = true,
}) async {
  final runs = FakeRunsRepository()
    ..summariesOf[fixtureUnitId] = entries ?? fixtureEntries();
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: historyData(runs, draft: draft),
  );
  await openHistory(tester);
  return runs;
}

void main() {
  testWidgets('CHK-16 "$chk16" (the list): every run of the unit is a row, '
      'in the order the repository gives (newest first), the run in progress '
      'among them', (tester) async {
    expectQuoted(chk16);
    await start(tester);
    expect(find.text(en.historyTitle), findsOneWidget);
    expect(rowsDrawn(tester), [for (final e in fixtureEntries()) e.head.runId]);
    // The rows are drawn top to bottom in that order.
    final tops = [
      for (final e in fixtureEntries())
        tester.getTopLeft(rowOf(e.head.runId)).dy,
    ];
    expect(tops, [...tops]..sort());
  });

  testWidgets('each row: its date YYYY-MM-DD ("$dates") and its time, the '
      'title of its list, its outcome in words', (tester) async {
    expectQuoted(dates);
    await start(tester);
    for (final e in fixtureEntries()) {
      final head = e.head;
      final row = rowOf(head.runId);
      final date = head.time == null
          ? head.date.format()
          : en.runDateAndTime(head.date.format(), head.time!.format());
      expect(
        find.descendant(of: row, matching: find.text(date)),
        findsOneWidget,
        reason: '${head.runId}',
      );
      expect(
        find.descendant(
          of: row,
          matching: find.text(
            (head.listTitle! as Known<LocalizedText>).value.entries['en']!,
          ),
        ),
        findsOneWidget,
      );
      final outcome = switch (head.state) {
        RunState.completed => en.historyOutcomeCompleted,
        RunState.aborted => en.historyOutcomeAborted,
        RunState.inProgress => en.historyOutcomeInProgress,
      };
      expect(
        find.descendant(of: row, matching: find.text(outcome)),
        findsOneWidget,
        reason: '${head.runId}',
      );
    }
    // The dates are written as the requirement says: four digits, two, two.
    expect(
      find.textContaining(RegExp(r'^\d{4}-\d{2}-\d{2}')),
      findsNWidgets(fixtureEntries().length),
    );
  });

  testWidgets('CHK-36 "$chk36": an aborted run is a row of the list, its '
      'outcome said by text TX7, "Aborted / Do not dive" (Q6 (b))', (
    tester,
  ) async {
    expectQuoted(chk36);
    await start(tester);
    final aborted = fixtureEntries().singleWhere(
      (e) => e.head.state == RunState.aborted,
    );
    expect(
      find.descendant(
        of: rowOf(aborted.head.runId),
        matching: find.text(en.historyOutcomeAborted),
      ),
      findsOneWidget,
    );
    expect(find.text(en.historyOutcomeAborted), findsOneWidget);
  });

  testWidgets('what was recorded, "$levels": the critical level by its word, '
      'its icon and its colour ONLY when a critical warning is recorded; '
      'otherwise the number of warnings recorded, with no level; nothing for '
      'the run in progress, which recorded nothing', (tester) async {
    expectQuoted(levels);
    await start(tester);
    final entries = fixtureEntries();
    final critical = entries.singleWhere(
      (e) => e.recordedWarnings.containsKey(WarningLevel.critical),
    );
    final belowCritical = entries.singleWhere(
      (e) =>
          e.recordedWarnings.isNotEmpty &&
          !e.recordedWarnings.containsKey(WarningLevel.critical),
    );
    final clean = entries.singleWhere(
      (e) => e.recordedWarnings.isEmpty && e.head.state != RunState.inProgress,
    );
    final running = entries.singleWhere(
      (e) => e.head.state == RunState.inProgress,
    );

    // The critical row: one box in the colours and with the icon of the
    // critical level, its word first.
    final box = find.descendant(
      of: rowOf(critical.head.runId),
      matching: find.byType(NoticeBox),
    );
    expect(box, findsOneWidget);
    final style = tester.widget<NoticeBox>(box).style!;
    final context = tester.element(box);
    expect(style, levelStyle(context, WarningLevel.critical));
    expect(
      find.descendant(of: box, matching: find.byIcon(style.icon)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: box,
        matching: find.text(
          en.historyCriticalRecorded(en.warningLevelCritical),
        ),
      ),
      findsOneWidget,
    );

    // Below critical: the count, of every level, and no level.
    final count = belowCritical.recordedWarnings.values.fold(
      0,
      (a, b) => a + b,
    );
    final row = rowOf(belowCritical.head.runId);
    expect(
      find.descendant(
        of: row,
        matching: find.text(en.historyWarningsRecorded(count)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.byType(NoticeBox)),
      findsNothing,
    );
    for (final word in [
      en.warningLevelInfo,
      en.warningLevelWarning,
      en.warningLevelCritical,
    ]) {
      expect(
        find.descendant(of: row, matching: find.textContaining(word)),
        findsNothing,
        reason: 'no level below critical on the list: $word',
      );
    }
    expect(
      find.descendant(
        of: rowOf(clean.head.runId),
        matching: find.text(en.historyWarningsRecorded(0)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: rowOf(running.head.runId),
        matching: find.textContaining(RegExp('warning|Warning')),
      ),
      findsNothing,
    );
  });

  testWidgets('a touch on the run in progress opens the RUN, never a record', (
    tester,
  ) async {
    final runs = await start(tester);
    final running = fixtureEntries().singleWhere(
      (e) => e.head.state == RunState.inProgress,
    );
    runs.runs[running.head.runId] = RunOpened(sidewinderShapedView());
    await tester.tap(rowOf(running.head.runId));
    await tester.pumpAndSettle();
    expect(find.byType(RunScreen), findsOneWidget);
    expect(find.byType(RecordScreen), findsNothing);
    expect(
      tester.widget<RunScreen>(find.byType(RunScreen)).runId,
      running.head.runId,
    );
  });

  testWidgets('CHK-16 "$chk16" (the list): a touch on a closed run, completed '
      'or aborted, opens its record', (tester) async {
    expectQuoted(chk16);
    final runs = await start(tester);
    for (final e in fixtureEntries()) {
      if (e.head.state == RunState.inProgress) continue;
      runs.records[e.head.runId] = RecordOpened(
        fixtureRecord(state: e.head.state),
      );
      await tester.tap(rowOf(e.head.runId));
      await tester.pumpAndSettle();
      expect(find.byType(RecordScreen), findsOneWidget);
      expect(
        tester.widget<RecordScreen>(find.byType(RecordScreen)).runId,
        e.head.runId,
      );
      expect(find.byType(RunScreen), findsNothing);
      Navigator.of(tester.element(find.byType(RecordScreen))).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('every row is one target as wide as the screen, of at least '
      'the targets of the run screen', (tester) async {
    await start(tester);
    final screen = tester.getSize(find.byType(HistoryScreen));
    for (final e in fixtureEntries()) {
      final size = tester.getSize(rowOf(e.head.runId));
      expect(size.width, screen.width);
      expect(size.height, greaterThanOrEqualTo(64));
    }
  });

  testWidgets('the notice of a draft (TX8) at the top of the list of a unit '
      'that Arnaud has not validated (his answer to Q7 (d)), and not on a '
      'unit that he has', (tester) async {
    await start(tester);
    expect(find.byType(DraftNotice), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(DraftNotice)).dy,
      lessThan(tester.getTopLeft(rowOf(fixtureEntries().first.head.runId)).dy),
    );
    await start(tester, draft: false);
    expect(find.byType(DraftNotice), findsNothing);
    expect(find.byType(HistoryRow), findsNWidgets(fixtureEntries().length));
  });

  for (final (name, unreadable)
      in <(String, void Function(FakeUnitsRepository))>[
        // The review of task H, "Should" 3 (fault M16): the unit no longer read.
        ('no longer read', (units) => units.units.remove(fixtureUnitId)),
        // The review of task H, "Should" 5: the units repository fails.
        (
          'that the units repository fails to read',
          (units) => units.readFailure = StateError('INVENTED failure'),
        ),
      ]) {
    testWidgets('a unit $name while its runs are read: the list is drawn, '
        'and the notice of a draft (TX8) is kept: a draft is never hidden '
        'for want of a read', (tester) async {
      final runs = FakeRunsRepository()
        ..summariesOf[fixtureUnitId] = fixtureEntries();
      final data = historyData(runs, draft: false);
      final log = RecordingLog();
      await startApp(
        tester,
        storeWithDisclaimerSkipped(),
        data: data,
        log: log,
      );
      unreadable(data.units_);
      await openHistory(tester);
      expect(find.text(en.historyReadFailed), findsNothing);
      expect(find.byType(HistoryRow), findsNWidgets(fixtureEntries().length));
      expect(find.byType(DraftNotice), findsOneWidget);
    });
  }

  testWidgets('an empty list says so in one sentence', (tester) async {
    await start(tester, entries: const []);
    expect(find.text(en.historyEmpty), findsOneWidget);
    expect(find.byType(HistoryRow), findsNothing);
  });

  testWidgets('the unit gone says so', (tester) async {
    final runs = FakeRunsRepository();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: historyData(runs),
    );
    await openHistory(tester);
    expect(find.text(en.historyUnitGone), findsOneWidget);
    expect(find.byType(HistoryRow), findsNothing);
  });

  testWidgets('loading, then a read that fails says so with "Try again", '
      'which reads again', (tester) async {
    final runs = FakeRunsRepository()
      ..summariesOf[fixtureUnitId] = fixtureEntries();
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: historyData(runs),
    );
    // Held only once the application has started: the home screen reads the
    // runs too (the run in progress), and would wait with the history.
    runs.holdReads = Completer<void>();
    await openHistory(tester, settle: false);
    expect(find.text(en.historyLoading), findsOneWidget);
    runs
      ..readFailure = StateError('fixture: a read that fails')
      ..holdReads!.complete()
      ..holdReads = null;
    await tester.pumpAndSettle();
    expect(find.text(en.historyReadFailed), findsOneWidget);
    expect(find.text(en.commonTryAgain), findsOneWidget);
    runs.readFailure = null;
    await tester.tap(find.text(en.commonTryAgain));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryRow), findsNWidgets(fixtureEntries().length));
  });

  testWidgets('it reads again when a run is started, closed or cancelled '
      '(DataArea.runs), never for a field saved in a run in progress '
      '(DataArea.runContent)', (tester) async {
    final runs = await start(tester);
    final reads = runs.reads;
    runs.emit(DataChange(const {DataArea.runContent}));
    await tester.pumpAndSettle();
    expect(runs.reads, reads, reason: 'a keystroke wakes no list');
    runs.summariesOf[fixtureUnitId] = fixtureEntries().skip(1).toList();
    runs.emit(DataChange(const {DataArea.runs}));
    await tester.pumpAndSettle();
    expect(runs.reads, greaterThan(reads));
    expect(rowsDrawn(tester), [
      for (final e in fixtureEntries().skip(1)) e.head.runId,
    ]);
  });

  testWidgets('a screen reader reads a row as ONE node, in the order drawn: '
      'the date and the time, the title, the outcome, what was recorded', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await start(tester);
    final e = fixtureEntries()[2];
    final head = e.head;
    final labels = readLabels(tester, rowOf(head.runId));
    expect(labels, hasLength(1));
    final expected = [
      en.runDateAndTime(head.date.format(), head.time!.format()),
      (head.listTitle! as Known<LocalizedText>).value.entries['en']!,
      en.historyOutcomeAborted,
      en.historyWarningsRecorded(
        e.recordedWarnings.values.fold(0, (a, b) => a + b),
      ),
    ];
    var at = 0;
    for (final part in expected) {
      final i = labels.single.indexOf(part, at);
      expect(
        i,
        greaterThanOrEqualTo(at),
        reason: '"$part" in ${labels.single}',
      );
      at = i + part.length;
    }
    expect(
      tester.getSemantics(rowOf(head.runId)),
      isSemantics(isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  test('the English of TX7 is the text TX7 of the shipped application texts '
      'file, word for word (TX7, Shown: "shown on an aborted checklist in the '
      'list of past checklists (Q6); also when one aborted checklist is '
      'opened (Q22)")', () {
    final shipped = decodeShippedFiles(shippedFiles()).appTexts;
    final tx7 = shipped.texts.singleWhere((t) => t.id == 'app-texts.TX7');
    final english = tx7.text.valueOrNull!.entries['en'];
    final arb = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(arb['historyOutcomeAborted'], english);
    expect(en.historyOutcomeAborted, english);
  });

  testWidgets('a screen put on top (a touch on a notification, decision D62 '
      '(e)) leaves the list as it was under it', (tester) async {
    await start(tester);
    final before = tester.state(find.byType(HistoryScreen));
    final navigator = Navigator.of(tester.element(find.byType(HistoryScreen)));
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(builder: (_) => const SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(tester.state(find.byType(HistoryScreen)), same(before));
    expect(rowsDrawn(tester), [for (final e in fixtureEntries()) e.head.runId]);
  });

  testWidgets('a run whose own copy of its list cannot be read is a row all '
      'the same, said so in place of its title, never another title', (
    tester,
  ) async {
    final head = fixtureEntries().last.head;
    await start(
      tester,
      entries: [
        RunHistoryEntry(
          head: RunHead(
            runId: head.runId,
            unitId: head.unitId,
            unitName: head.unitName,
            state: RunState.completed,
            date: head.date,
            time: null,
            listTitle: null,
            listLanguage: null,
            lastChangedAt: head.lastChangedAt,
          ),
        ),
      ],
    );
    expect(
      find.descendant(
        of: rowOf(head.runId),
        matching: find.text(en.historyListUnreadable),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: rowOf(head.runId),
        matching: find.text(head.date.format()),
      ),
      findsOneWidget,
    );
  });
}
