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

// The boxes of a line of the worksheet, THE MOST SERIOUS FIRST (decision
// D84, which replaces D83 (a)), on the REAL shipped Sidewinder list
// (test/ui/run/real_sidewinder_reads.dart and the runs repository of
// test/data/repositories/runs_repository_support.dart), with the real routes
// of the application, on a phone of 412 x 915 dp with a navigation bar of
// 48.
//
// What the round K9 showed (docs/step-7/reviews/m5/round-k9-report.md,
// "FIRST"): drawn in the order of the view, the line of a reading in oxygen
// put the blue info of a missing manufacture date ABOVE the critical
// warnings of the reading and of its linearity, because the view places the
// info on the slot of the reading in AIR (the first value about the cell),
// whose column comes first, and the critical warnings on the slot of the
// reading in OXYGEN. A diver must meet the most serious box first: the boxes
// of all the slots of a line are now drawn by level, the critical warnings
// first, then the warnings, the infos, and the neutral boxes; within a level
// in the order of the view. Which boxes wait while a field has the focus
// does not change (decision D80 (a)): the judgement of the value being
// typed waits until the focus leaves (rule R3.18 of
// docs/step-5/research/uiux.md: "A range check runs when the field loses
// focus or the keyboard's "done" key is pressed, not at each keystroke.").
//
// The units of the repository's fixture have no manufacture date
// (test/data/repositories/runs_repository_support.dart). TEST FIXTURES,
// INVENTED: the readings of real_sidewinder_reads.dart (state stoppedShort:
// 10.5 mV in air for each cell; 47.2, 47.2 and 21.3 mV in oxygen), the same
// readings again below for the record (an aborted run), the reading of
// 14 mV in air of cell 3 and the reading typed. The expected texts are
// written out from the English texts of the application, never taken from
// `aboutTheCell`.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show LimitSide, WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/rules/judgement.dart' show LimitForm;
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/run/run_texts.dart' show unitSymbol;

import '../../data/repositories/runs_repository_support.dart';
import '../../history/history_fixtures.dart' show historyData, openRecord;
import '../../support/app_fixtures.dart';
import '../../support/fake_runs_repository.dart';
import '../../timers/support/timer_fixtures.dart' show quoteOf;
import '../run_closing/closing_fixtures.dart';
import 'real_sidewinder_reads.dart';

// LIN-10, REQUIREMENTS.md line 124.
final lin10 = quoteOf(
  'L124: "I wouldn\'t dive with a number below 75%: it is a critical '
  'warning."',
);

// CELL-25 and CELL-26, REQUIREMENTS.md line 135.
final cell25 = quoteOf(
  'L135: "When a cell has no manufacture date, the warning from the '
  'manufacture date cannot be shown: a warning tells the user that the cell '
  'is missing its manufacture date, and it stays as long as the date is '
  'empty. It is an info (blue)."',
);

// FIELD-05, REQUIREMENTS.md line 89.
final field05 = quoteOf(
  'L89: "there are three levels, info (in blue for example), warning (in '
  'orange) and critical warning (in red)."',
);

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp, with a navigation bar of 48.
const Size _phone = Size(412, 915);
const double _bar = 48;

/// TEST FIXTURE, INVENTED: a reading in air (as real_sidewinder_reads.dart).
final ExactDecimal _air = ExactDecimal.parse('10.5');

/// TEST FIXTURE, INVENTED: a reading in oxygen close to the others (as
/// real_sidewinder_reads.dart).
final ExactDecimal _oxygen = ExactDecimal.parse('47.2');

/// TEST FIXTURE, INVENTED: a reading in oxygen far below the others (as
/// real_sidewinder_reads.dart).
final ExactDecimal _oxygenLow = ExactDecimal.parse('21.3');

/// TEST FIXTURE, INVENTED: a reading in air of cell 3 chosen above the
/// shipped limit of the column (docs/step-7/views/sidewinder.view.md,
/// line 44: "critical when above 13 mV"); the test checks that the view
/// judges it critical, it does not assume it.
final ExactDecimal _airHigh = ExactDecimal.parse('14');

/// TEST FIXTURE, INVENTED: a reading typed in the field, a number.
const String _typed = '20.4';

void _phoneWithABar(WidgetTester tester) {
  tester.view.physicalSize = _phone;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(bottom: _bar);
  tester.view.viewPadding = const FakeViewPadding(bottom: _bar);
  addTearDown(tester.view.reset);
}

/// The block of the cell at [p] of the worksheet at [rowKey].
Finder _line(String rowKey, int p) => find.descendant(
  of: find.byKey(ValueKey('worksheet:$rowKey:$w1'), skipOffstage: false),
  matching: find.byKey(Key('worksheetLine:$p'), skipOffstage: false),
  skipOffstage: false,
);

/// The texts of the boxes of the block of the cell at [p] at [rowKey],
/// from the top down.
List<String> _boxes(WidgetTester tester, String rowKey, int p) {
  final found = find.descendant(
    of: _line(rowKey, p),
    matching: find.byType(NoticeBox, skipOffstage: false),
    skipOffstage: false,
  );
  final drawn = [
    for (final e in found.evaluate())
      (
        (e.widget as NoticeBox).text,
        tester.getTopLeft(find.byWidget(e.widget, skipOffstage: false)).dy,
      ),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (text, _) in drawn) text];
}

/// What the box of the info of the cell says, written out.
String get _infoText =>
    en.warningLine(en.warningLevelInfo, en.cellManufactureDateMissing);

/// Whether [text] is the box of a critical warning.
bool _isCritical(String text) =>
    text.startsWith('${en.warningLevelCritical}: ');

/// The levels of the judgements on [slot], in the order of the view; null
/// for a neutral one.
List<(WarningLevel?, WarningCause?)> _onSlot(RunValueSlot slot) => [
  for (final j in slot.judgements)
    switch (j) {
      RunWarningAt(:final warning) ||
      RunWarningAtLeast(:final warning) => (warning.level, warning.cause),
      RunNotJudged() => (null, null),
    },
];

/// The block of the cell at [p] of the worksheet at [rowKey] of the run
/// screen, brought into view.
Future<void> _inView(WidgetTester tester, String rowKey, int p) async {
  final line = _line(rowKey, p);
  await tester.scrollUntilVisible(
    line,
    300,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('runList')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(line);
  await tester.pumpAndSettle();
}

/// The readings of the state stoppedShort typed in a new run of [fx].
Future<int> _stoppedShortReadings(
  RunsFixture fx, {
  bool airHigh = false,
}) async {
  final id = await fx.start();
  final view = await fx.view(id);
  Future<void> type(String rowKey, String column, int p, ExactDecimal n) async {
    final sheet = sheetOf(view, rowKey, w1);
    final spec = sheet.columns.singleWhere((c) => c.columnId == column).spec;
    expect(
      await fx.runs.saveNumber(
        id,
        typedSlot(sheet, column, p).target!,
        number: n,
        typedText: null,
        typedIn: spec.unit,
      ),
      const Saved(),
    );
  }

  final last = fx.cells.length;
  for (var p = 1; p <= last; p++) {
    await type(r11, c1, p, airHigh && p == last ? _airHigh : _air);
    if (!airHigh) {
      await type(r42, c3, p, p == last ? _oxygenLow : _oxygen);
    }
  }
  return id;
}

void main() {
  /// The oxygen line of cell 3 at R42, as the view gives it: the info on
  /// the slot in AIR, the two critical warnings on the slot in OXYGEN. What
  /// the sort has to correct, checked so that the test proves it.
  void expectInfoFirstInTheView(RunView view) {
    final sheet = sheetOf(view, r42, w1);
    final c1Index = sheet.columns.indexWhere((c) => c.columnId == c1);
    final c3Index = sheet.columns.indexWhere((c) => c.columnId == c3);
    expect(c1Index, lessThan(c3Index), reason: 'air comes first in the line');
    expect(_onSlot(typedSlot(sheet, c1, 3)), [
      (WarningLevel.info, WarningCause.cellManufactureDateMissing),
    ]);
    final onOxygen = _onSlot(typedSlot(sheet, c3, 3));
    expect(onOxygen, hasLength(2));
    for (final (level, _) in onOxygen) {
      expect(level, WarningLevel.critical);
    }
  }

  testWidgets('decision D84, in a run with the focus elsewhere: LIN-10, '
      '"$lin10": in the line of cell 3 in oxygen at R42, the two critical '
      'warnings (slot of the reading in oxygen) are drawn ABOVE the info of '
      'the cell (slot of the reading in air), CELL-25, "$cell25"; FIELD-05, '
      '"$field05"', (tester) async {
    _phoneWithABar(tester);
    final reads = await realSidewinderReads(tester);
    final view = changedAt(reads[RealRunState.stoppedShort]!, systemNow());
    expectInfoFirstInTheView(view);
    await startOnRun(tester, fakeRunsWith(view));
    await _inView(tester, r42, 3);
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>(),
      isNull,
    );
    final drawn = _boxes(tester, r42, 3);
    expect(drawn, hasLength(3), reason: '$drawn');
    expect(_isCritical(drawn[0]), isTrue, reason: drawn[0]);
    expect(_isCritical(drawn[1]), isTrue, reason: drawn[1]);
    expect(drawn[0], isNot(drawn[1]));
    expect(drawn[2], _infoText);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decision D84, the WHOLE texts in their order: in the line of '
      'cell 3 in oxygen at R42, the two critical boxes are drawn in the '
      'order of the view within their level, each with its whole text (the '
      'level word, the side, the number and the unit of the limit that '
      'raised it, from the view), then the info (LIN-10, "$lin10"; '
      'docs/step-7/reviews/m5/round-k9-review.md, "Should" 1 and 3)', (
    tester,
  ) async {
    _phoneWithABar(tester);
    final reads = await realSidewinderReads(tester);
    final view = changedAt(reads[RealRunState.stoppedShort]!, systemNow());
    final onOxygen = typedSlot(sheetOf(view, r42, w1), c3, 3).judgements;
    // Each critical box written out from the limit the view gives it: a
    // lower bound that its number does not raise, with its number and unit.
    final expected = [
      for (final j in onOxygen)
        switch (j) {
          RunWarningAt(:final warning) => () {
            final limit = warning.limit;
            expect(warning.level, WarningLevel.critical);
            expect(limit.form, LimitForm.bound, reason: limit.key);
            expect(limit.side, LimitSide.low, reason: limit.key);
            expect(limit.numberRaises, isFalse, reason: limit.key);
            final number = limit.number!.toString();
            final shown = limit.unit == null
                ? number
                : en.runNumberWithUnit(number, unitSymbol(en, limit.unit!));
            return en.warningLine(
              en.warningLevelCritical,
              en.runWarningBelow(shown),
            );
          }(),
          _ => fail('$j is not a warning of the view'),
        },
    ];
    expect(expected, hasLength(2));
    expect(expected[0], isNot(expected[1]));
    await startOnRun(tester, fakeRunsWith(view));
    await _inView(tester, r42, 3);
    expect(_boxes(tester, r42, 3), [...expected, _infoText]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decisions D84 and D80 (a): with the focus in the field of '
      'cell 3 in oxygen at R42, only the info of the cell is drawn, also '
      'after a reading is typed (rule R3.18); when the focus leaves, the '
      'two critical warnings appear ABOVE it (LIN-10, "$lin10")', (
    tester,
  ) async {
    _phoneWithABar(tester);
    final reads = await realSidewinderReads(tester);
    final view = changedAt(reads[RealRunState.stoppedShort]!, systemNow());
    await startOnRun(tester, fakeRunsWith(view));
    await _inView(tester, r42, 3);
    final before = _boxes(tester, r42, 3);
    final field = find.descendant(
      of: _line(r42, 3),
      matching: find.byType(TextField),
    );
    expect(field, findsOneWidget);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(_boxes(tester, r42, 3), [_infoText]);
    await tester.enterText(field, _typed);
    await tester.pump();
    expect(_boxes(tester, r42, 3), [_infoText]);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    final after = _boxes(tester, r42, 3);
    expect(after, before);
    expect(after, hasLength(3));
    expect(_isCritical(after[0]), isTrue, reason: after[0]);
    expect(_isCritical(after[1]), isTrue, reason: after[1]);
    expect(after[2], _infoText);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decision D84, in a record: LIN-10, "$lin10": the record of '
      'an aborted run with the same INVENTED readings draws, in the line of '
      'cell 3 in oxygen at R42, the two critical warnings ABOVE the info of '
      'the cell (CELL-25, "$cell25")', (tester) async {
    _phoneWithABar(tester);
    final record = (await tester.runAsync(() async {
      final fx = await RunsFixture.open();
      final id = await _stoppedShortReadings(fx);
      expect(await fx.runs.abort(id), isA<RunAborted>());
      return (id, await fx.runs.record(id));
    }))!;
    final read = record.$2;
    expect(read, isA<RecordOpened>(), reason: '$read');
    expectInfoFirstInTheView((read as RecordOpened).record.view);
    final runs = FakeRunsRepository()..records[record.$1] = read;
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: historyData(runs),
    );
    await openRecord(tester, record.$1);
    expect(find.byKey(const Key('recordList')), findsOneWidget);
    final drawn = _boxes(tester, r42, 3);
    expect(drawn, hasLength(3), reason: '$drawn');
    expect(_isCritical(drawn[0]), isTrue, reason: drawn[0]);
    expect(_isCritical(drawn[1]), isTrue, reason: drawn[1]);
    expect(drawn[0], isNot(drawn[1]));
    expect(drawn[2], _infoText);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decision D84: in the line of cell 3 in air at R11, whose '
      'INVENTED reading the view judges critical, the critical box is drawn '
      'ABOVE the info of the cell (CELL-25, "$cell25"; FIELD-05, '
      '"$field05")', (tester) async {
    _phoneWithABar(tester);
    final view = (await tester.runAsync(() async {
      final fx = await RunsFixture.open();
      final id = await _stoppedShortReadings(fx, airHigh: true);
      return fx.view(id);
    }))!;
    final onAir = _onSlot(typedSlot(sheetOf(view, r11, w1), c1, 3));
    expect(onAir, contains((WarningLevel.critical, WarningCause.valueLimit)));
    expect(
      onAir,
      contains((WarningLevel.info, WarningCause.cellManufactureDateMissing)),
    );
    await startOnRun(tester, fakeRunsWith(view));
    await _inView(tester, r11, 3);
    final drawn = _boxes(tester, r11, 3);
    expect(drawn, hasLength(2), reason: '$drawn');
    expect(_isCritical(drawn[0]), isTrue, reason: drawn[0]);
    expect(drawn[1], _infoText);
    expect(tester.takeException(), isNull);
  });

  testWidgets('decision D80 (a): the focus in the field of ONE cell leaves '
      'the value warnings of the OTHER cells drawn: at R11, with the critical '
      'warning of the INVENTED reading of cell 3 in air, the focus in the '
      'field of cell 1 then of cell 2 leaves the boxes of cell 3 as they '
      'were (docs/step-7/reviews/m5/round-k9-review.md, "Should" 2)', (
    tester,
  ) async {
    _phoneWithABar(tester);
    final view = (await tester.runAsync(() async {
      final fx = await RunsFixture.open();
      final id = await _stoppedShortReadings(fx, airHigh: true);
      return fx.view(id);
    }))!;
    final fresh = changedAt(RunOpened(view), systemNow());
    await startOnRun(tester, fakeRunsWith(fresh));
    await _inView(tester, r11, 3);
    final before = _boxes(tester, r11, 3);
    expect(before, hasLength(2), reason: '$before');
    expect(_isCritical(before[0]), isTrue, reason: before[0]);
    for (final p in [1, 2]) {
      final field = find.descendant(
        of: _line(r11, p),
        matching: find.byType(TextField),
      );
      expect(field, findsOneWidget, reason: 'cell $p');
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<EditableText>(),
        isNotNull,
      );
      expect(_boxes(tester, r11, 3), before, reason: 'focus in cell $p');
    }
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(_boxes(tester, r11, 3), before);
    expect(tester.takeException(), isNull);
  });
}
