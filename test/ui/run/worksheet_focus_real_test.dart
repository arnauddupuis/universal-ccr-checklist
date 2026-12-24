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

// The list no longer moves when a field of the worksheet takes or loses the
// focus (decision D80 (a)), on the REAL shipped Sidewinder list
// (test/ui/run/real_sidewinder_reads.dart), with the real routes of the
// application, on a phone of 412 x 915 dp with a navigation bar of 48.
//
// What a device showed (docs/step-7/trip-release-package-4.md, "WHAT STILL
// LOOKS WRONG", 2; pictures 43, 46 and 47 of
// docs/step-7/trip-device-run/pictures-d16346a/): the info of cell 1 that
// its manufacture date is missing went away when the diver touched the
// field of cell 1 in the worksheet in air, and came back when he left it;
// the list under it moved each time (333 px at 200%). What is said about the
// CELL does not depend on the value being typed: it now stays. What is said
// about the VALUE still waits until the field loses the focus (rule R3.18 of
// docs/step-5/research/uiux.md: "A range check runs when the field loses
// focus or the keyboard's "done" key is pressed, not at each keystroke.").
//
// The units of the repository's fixture have no manufacture date
// (test/data/repositories/runs_repository_support.dart). TEST FIXTURES,
// INVENTED: the readings of real_sidewinder_reads.dart (its reading in
// oxygen "far below the others" of the third cell is the value that the
// rules judge here), and the reading typed below.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';

import '../../data/repositories/runs_repository_support.dart';
import '../../timers/support/timer_fixtures.dart' show quoteOf;
import '../run_closing/closing_fixtures.dart';
import 'real_sidewinder_reads.dart';

// CELL-25 and CELL-24, REQUIREMENTS.md line 135.
final cell25 = quoteOf(
  'L135: "When a cell has no manufacture date, the warning from the '
  'manufacture date cannot be shown: a warning tells the user that the cell '
  'is missing its manufacture date, and it stays as long as the date is '
  'empty."',
);

/// TEST FIXTURE: Arnaud's phone, 412 x 915 dp, with a navigation bar of 48.
const Size _phone = Size(412, 915);
const double _bar = 48;

/// TEST FIXTURE, INVENTED: a reading typed in the field, a number.
const String _typed = '10.35';

void _phoneWithABar(WidgetTester tester, double scale) {
  tester.view.physicalSize = _phone;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(bottom: _bar);
  tester.view.viewPadding = const FakeViewPadding(bottom: _bar);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The worksheet drawn at the row [rowKey].
Finder _sheetAt(String rowKey) => find.byWidgetPredicate(
  (w) => w is WorksheetPart && w.part.row.key == rowKey,
);

/// [matching] in the block of the cell at [p] of the worksheet at [rowKey].
Finder _inLine(String rowKey, int p, Finder matching) => find.descendant(
  of: find.descendant(
    of: _sheetAt(rowKey),
    matching: find.byKey(Key('worksheetLine:$p')),
  ),
  matching: matching,
);

/// The box that says [text] in the block of the cell at [p] at [rowKey].
Finder _box(String rowKey, int p, String text) => _inLine(
  rowKey,
  p,
  find.byWidgetPredicate((w) => w is NoticeBox && w.text.contains(text)),
);

/// Where the blocks of the cells at [rowKey] are on the screen, and the
/// top of each box of the first block: what must not move.
List<double> _layout(WidgetTester tester, String rowKey, int cells) => [
  for (var p = 1; p <= cells; p++)
    tester
        .getTopLeft(
          find.descendant(
            of: _sheetAt(rowKey),
            matching: find.byKey(Key('worksheetLine:$p')),
          ),
        )
        .dy,
];

/// Whether a text field holds the focus.
bool _aFieldHasTheFocus() {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused != null &&
      focused.findAncestorWidgetOfExactType<EditableText>() != null;
}

void main() {
  /// Opens the run of [state] and brings the block of the cell at [p] of
  /// the worksheet at [rowKey] into view.
  Future<RunView> open(
    WidgetTester tester,
    RealRunState state,
    String rowKey,
    int p, {
    double scale = 1,
  }) async {
    _phoneWithABar(tester, scale);
    final reads = await realSidewinderReads(tester);
    final view = changedAt(reads[state]!, systemNow());
    await startOnRun(tester, fakeRunsWith(view));
    expect(find.byKey(const Key('redoOffer')), findsNothing);
    final line = find.descendant(
      of: _sheetAt(rowKey),
      matching: find.byKey(Key('worksheetLine:$p')),
    );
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
    // The whole block of the cell, with its boxes, in view.
    await tester.ensureVisible(line);
    await tester.pumpAndSettle();
    return view;
  }

  for (final scale in const [1.0, 2.0]) {
    final at = 'text at ${(scale * 100).round()}%';
    testWidgets('decision D80 (a), $at: CELL-25, "$cell25": the field of '
        'cell 1 in the worksheet in air takes the focus, a reading is typed, '
        'and it loses the focus: the info of cell 1 stays, once, at its '
        'place, and nothing under it moves', (tester) async {
      final view = await open(
        tester,
        RealRunState.running,
        r11,
        1,
        scale: scale,
      );
      // The view says it about the cell, on the slot of this very field.
      final slot = typedSlot(sheetOf(view, r11, w1), c1, 1);
      expect(
        slot.judgements
            .where(aboutTheCell)
            .map((j) => (j as RunWarningAt).warning.cause),
        [WarningCause.cellManufactureDateMissing],
      );
      final info = _box(r11, 1, en.cellManufactureDateMissing);
      expect(info, findsOneWidget);
      final cells = view.rows
          .singleWhere((r) => r.key == r11)
          .worksheets
          .single
          .lines
          .length;
      final before = _layout(tester, r11, cells);
      final infoBefore = tester.getRect(info);
      final field = _inLine(r11, 1, find.byType(TextField));
      expect(field, findsOneWidget);

      await tester.tap(field);
      await tester.pump();
      expect(_aFieldHasTheFocus(), isTrue);
      expect(info, findsOneWidget, reason: 'the info of the cell stays');
      expect(tester.getRect(info), infoBefore);
      expect(_layout(tester, r11, cells), before);
      await tester.pumpAndSettle();
      expect(tester.getRect(info), infoBefore);
      expect(_layout(tester, r11, cells), before);

      await tester.enterText(field, _typed);
      await tester.pump();
      expect(info, findsOneWidget);
      expect(_layout(tester, r11, cells), before);

      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(_aFieldHasTheFocus(), isFalse);
      expect(info, findsOneWidget);
      expect(tester.getRect(info), infoBefore);
      expect(_layout(tester, r11, cells), before);
      expect(tester.takeException(), isNull);
    });

    testWidgets('decisions D80 (a) and D84, $at: rule R3.18, what is said '
        'about the VALUE of a field still waits while it has the focus: the '
        'reading in oxygen of cell 3, judged by the rules, shows its warnings '
        'only once the focus leaves, ABOVE the info of the cell, which stays '
        'drawn and comes back to its place', (tester) async {
      final view = await open(
        tester,
        RealRunState.stoppedShort,
        r42,
        3,
        scale: scale,
      );
      final sheet = sheetOf(view, r42, w1);
      final onValue = [
        for (final j in typedSlot(sheet, c3, 3).judgements)
          if (!aboutTheCell(j)) j,
      ];
      expect(onValue, isNotEmpty, reason: 'the reading is judged');
      final boxes = _inLine(r42, 3, find.byType(NoticeBox));
      final all = boxes.evaluate().length;
      expect(all, greaterThan(onValue.length));
      final info = _box(r42, 3, en.cellManufactureDateMissing);
      expect(info, findsOneWidget);
      final infoBefore = tester.getRect(info);
      // What is said about the values is drawn above the info of the cell:
      // the boxes are drawn the most serious first (decision D84), although
      // the view places the info on the slot of the reading in air, whose
      // column comes before the column in oxygen.
      var firstTop = infoBefore.top;
      for (final box in boxes.evaluate()) {
        final rect = tester.getRect(find.byWidget(box.widget));
        if (rect.top < firstTop) firstTop = rect.top;
        if ((box.widget as NoticeBox).text.contains(
          en.cellManufactureDateMissing,
        )) {
          continue;
        }
        expect(rect.bottom, lessThanOrEqualTo(infoBefore.top));
      }
      final field = _inLine(r42, 3, find.byType(TextField));
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(_aFieldHasTheFocus(), isTrue);
      expect(boxes, findsNWidgets(all - onValue.length));
      expect(info, findsOneWidget);
      // The warnings of the value wait: the info is the first box.
      expect(tester.getRect(info).top, firstTop);

      // A reading typed: still nothing said about it while the focus stays.
      await tester.enterText(field, _typed);
      await tester.pump();
      expect(boxes, findsNWidgets(all - onValue.length));

      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(boxes, findsNWidgets(all));
      expect(tester.getRect(info), infoBefore);
      expect(tester.takeException(), isNull);
    });
  }

  test('decisions D80 (a) and D83 (b): which judgements are about the cell; '
      'a cell type unknown waits like a value', () {
    JudgedWarning warning(WarningCause cause) =>
        fixtureWarning(WarningLevel.info, cause: cause);
    const cellCauses = {
      WarningCause.cellAge,
      WarningCause.cellAgeNearing,
      WarningCause.cellInstallationDateMissing,
      WarningCause.cellManufactureDateMissing,
    };
    for (final cause in WarningCause.values) {
      expect(
        aboutTheCell(RunWarningAt(warning(cause))),
        cellCauses.contains(cause),
        reason: '$cause',
      );
      expect(
        aboutTheCell(
          RunWarningAtLeast(
            warning(cause),
            mayBeHigher: const [WaitsFor('fixture.Q')],
          ),
        ),
        cellCauses.contains(cause),
        reason: 'at least, $cause',
      );
    }
    // Decision D83 (b): NotJudgedReason.cellTypeUnknown is no longer about
    // the cell: the rules also give it on the slot of a value, where it can
    // depend on the number typed (lib/rules/judge_run.dart, `_levelChecks`).
    const cellReasons = {
      NotJudgedReason.cellNotInInput,
      NotJudgedReason.cellTypesDiffer,
      NotJudgedReason.manufactureDateNotADate,
    };
    for (final reason in NotJudgedReason.values) {
      expect(
        aboutTheCell(
          RunNotJudged(
            NotJudged(
              place: const RunPlace(),
              what: null,
              why: Because(reason),
            ),
          ),
        ),
        cellReasons.contains(reason),
        reason: '$reason',
      );
    }
    expect(
      aboutTheCell(
        const RunNotJudged(
          NotJudged(place: RunPlace(), what: null, why: WaitsFor('fixture.Q')),
        ),
      ),
      isFalse,
    );
  });
}
