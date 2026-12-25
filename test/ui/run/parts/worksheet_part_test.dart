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

// The table of a worksheet (lib/ui/run/parts/worksheet_part.dart), drawn
// alone, at the two rows of the shipped Sidewinder list that fill worksheet
// W1: R11 (the millivolts in air, column C1, and C2) and R42 (the millivolts
// in oxygen, column C3, and C4). Each view is built as the runs repository
// builds it (test/ui/run/parts/support/parts_fixtures.dart): the table by
// the rules' own function (`worksheetTable`) on the shipped model and cell
// types, its judgement by `judgeRun`, the application texts TX10 and TX11
// from the shipped application texts file. Every number expected here is
// read from that view; the readings typed are INVENTED fixtures, and so are
// the cells. The Sidewinder sheet and the texts are DRAFTS, not validated.
//
// The number field is the run screen's (task S): here a fixture that keeps
// what the part asks of it (which slot, read-only or not, its label), so
// that the tests read what the part gives the one number field.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/numbers/decimal_formatter.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../../rules/support/shipped.dart' show ShippedParts;
import '../../../support/fake_runs_repository.dart';
import '../../../support/units_fixtures.dart' show readLabels;
import 'support/parts_fixtures.dart';

// LIN-06
final lin06 = quoteOf(
  'L120: "The worksheet needs to be shown at the relevant steps of the '
  'checklist: it cannot be filled in one go."',
);
// LIN-07
final lin07 = quoteOf(
  'L121: "The coefficient is shown as a percentage with 2 decimals (more is '
  'useless)."',
);
// LIN-24: the sentence of his "all yes" of 2026-12-25 to W29, from his
// answer F19 (docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md,
// W29), written at the end of line 121 by round A.
final lin24 = quoteOf(
  'L121: "The other values that the application computes, for example the '
  '"/ .21" column of the worksheet, are shown the same way: 2 decimals, '
  'cut."',
);
// LIN-08
final lin08 = quoteOf(
  'L122: "The application presents the result as the linearity of the cell '
  'up to 1.0 bar at the surface."',
);
// LIN-15
final lin15 = quoteOf(
  'L127: "A warning saying that the linearity worksheet assumes a correct '
  'calibration of the O2 sensors is enough."',
);
// LIN-09
final lin09 = quoteOf(
  'L123: "The cells are entered in the order of the dive computer."',
);
// The critical level of the linearity, quoted for the warning that the view
// places on the line (proven by the rules: test/worksheet/).
final linearityCritical = quoteOf(
  'L124: "I wouldn\'t dive with a number below 75%: it is a critical '
  'warning."',
);

// Not proven here (left out by this version, decision D61 (k)): what the
// line of a position with no cell says instead.
final cellsOnDemand = quoteOf(
  'L170: "If no cell is recorded for that date, the value is recorded and '
  'the cells are created on demand"',
);

const _w1 = 'sidewinder.W1';
const _r11 = 'sidewinder.R11';
const _r42 = 'sidewinder.R42';
const _c1 = 'sidewinder.C1';
const _c2 = 'sidewinder.C2';
const _c3 = 'sidewinder.C3';
const _c4 = 'sidewinder.C4';

/// TEST FIXTURE, INVENTED: readings in air and in oxygen of three cells;
/// the third cell is below what the rules judge critical.
final Map<int, Map<String, ExactDecimal?>> _readings = {
  1: {_c1: ExactDecimal.parse('10.5'), _c3: ExactDecimal.parse('46.1')},
  2: {_c1: ExactDecimal.parse('11.2'), _c3: ExactDecimal.parse('49.73')},
  3: {_c1: ExactDecimal.parse('12.1'), _c3: ExactDecimal.parse('30.4')},
};

void main() {
  final shipped = Shipped.read();
  final cells = shipped.cellCount;

  late FixtureNumberField field;

  Future<void> show(
    WidgetTester tester,
    String rowId,
    RunWorksheetView sheet, {
    bool readOnly = false,
    Locale locale = const Locale('en'),
  }) async {
    field = FixtureNumberField();
    final view = shipped.runView([
      shipped.rowView(rowId, worksheets: [sheet]),
    ]);
    await tester.pumpWidget(
      inApp(
        WorksheetPart(
          part: RunPartContext(
            run: view,
            row: view.rows.single,
            writes: RepositoryWrites(FakeRunsRepository()),
            numberField: field.build,
            readOnly: readOnly,
            keepGoing: RunKeepGoing(),
          ),
          sheet: sheet,
        ),
        locale: locale,
      ),
    );
    await tester.pump();
  }

  String appText(String id) =>
      switch (shipped.appTexts.texts.singleWhere((t) => t.id == id).text) {
        Known(:final value) => value.entries[shipped.appTexts.defaultLanguage]!,
        Undecided() => fail('$id is not decided in the shipped file'),
      };

  String shownOf(
    RunWorksheetView sheet,
    int position,
    String column,
    String mark,
  ) {
    final i = sheet.columns.indexWhere((c) => c.columnId == column);
    final cell = sheet.lines[position - 1].cells[i] as RunWorksheetComputed;
    final value = (cell.computation as ShownNumber).value;
    return formatDecimal(
      value,
      decimalMark: mark,
      decimals: value.scale,
      display: DecimalDisplay.exact,
    );
  }

  test('the shipped list fills W1 at R11 (C1, C2) and at R42 (C3, C4)', () {
    final at11 = shipped.sheetView(_r11, _w1);
    final at42 = shipped.sheetView(_r42, _w1);
    expect(
      [
        for (final c in at11.columns)
          if (c.filledHere) c.columnId,
      ],
      [_c1, _c2],
    );
    expect(
      [
        for (final c in at42.columns)
          if (c.filledHere) c.columnId,
      ],
      [_c3, _c4],
    );
  });

  testWidgets('LIN-06, "$lin06": at R11 only the millivolts in air take '
      'input, saved at R11 for the cell of the line; the millivolts in '
      'oxygen are shown read-only', (tester) async {
    await show(tester, _r11, shipped.sheetView(_r11, _w1));
    for (var p = 1; p <= cells; p++) {
      final air = field.lastFor(_c1, p);
      expect(air.readOnly, isFalse);
      expect(
        air.slot.target,
        RunValueTarget(
          stepKey: _r11,
          valueKey: _c1,
          subject: AboutCell(fixtureCellId(p)),
        ),
      );
      expect(air.label, en.worksheetFieldLabel(en.worksheetCellName(p), 'MV'));
      final oxygen = field.lastFor(_c3, p);
      expect(oxygen.readOnly, isTrue);
      expect(oxygen.slot.target!.stepKey, _r42);
    }
  });

  testWidgets('LIN-06, "$lin06": at R42 only the millivolts in oxygen take '
      'input, saved at R42; the readings in air typed at R11 are shown, '
      'read-only', (tester) async {
    final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
    await show(tester, _r42, sheet);
    for (var p = 1; p <= cells; p++) {
      final oxygen = field.lastFor(_c3, p);
      expect(oxygen.readOnly, isFalse);
      expect(oxygen.slot.target!.stepKey, _r42);
      final air = field.lastFor(_c1, p);
      expect(air.readOnly, isTrue);
      expect(air.slot.entry, RunEntryNumber(_readings[p]![_c1]!));
    }
  });

  testWidgets('a record or a closed run: nothing takes input', (tester) async {
    await show(
      tester,
      _r42,
      shipped.sheetView(_r42, _w1, readings: _readings),
      readOnly: true,
    );
    expect(field.requests, isNotEmpty);
    expect(field.requests.every((r) => r.readOnly), isTrue);
  });

  testWidgets('LIN-09, "$lin09": one line per position, in the order of the '
      'view, each headed by its cell; a screen reader reads the header, then '
      'each line with its cell first', (tester) async {
    final semantics = tester.ensureSemantics();
    final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
    await show(tester, _r42, sheet);
    final order = readLabels(tester, find.byType(WorksheetPart));
    var last = order.indexOf(en.worksheetCellHeader);
    expect(last, greaterThanOrEqualTo(0), reason: '$order');
    for (var p = 1; p <= cells; p++) {
      final name = en.worksheetCellName(p);
      final shown = shownOf(sheet, p, _c4, '.');
      final linearity = en.worksheetValueLabel(
        en.worksheetFieldLabel(name, '%'),
        en.worksheetValuePercent(shown),
      );
      final at = [order.indexOf(name), order.indexOf(linearity)];
      expect(at, everyElement(greaterThan(last)), reason: '$p $order');
      expect(at.first, lessThan(at.last), reason: '$order');
      last = at.last;
    }
    semantics.dispose();
  });

  group('the computed cells: ', () {
    testWidgets('LIN-07, "$lin07": the linearity as the view gives it, cut '
        'at 2 decimals, with its percent sign and the decimal mark of the '
        "phone's region", (tester) async {
      // The table, in both regions: since answer F19 the column "/ .21"
      // shows its values, and in French the table no longer fits the
      // default window of a test, so it would be drawn cell by cell, where
      // a value under the heading "%" is drawn without its unit (decision
      // D76 (c)). TEST FIXTURE: a window wide enough for the table.
      tester.view.physicalSize = const Size(1200, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
      for (final (phone, mark) in [
        (const Locale('en', 'US'), '.'),
        (const Locale('fr', 'FR'), ','),
      ]) {
        tester.platformDispatcher.localesTestValue = [phone];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await show(tester, _r42, sheet, locale: phone);
        final texts = lookupAppLocalizations(phone);
        for (var p = 1; p <= cells; p++) {
          final i = sheet.columns.indexWhere((c) => c.columnId == _c4);
          final value =
              ((sheet.lines[p - 1].cells[i] as RunWorksheetComputed).computation
                      as ShownNumber)
                  .value;
          expect(value.scale, 2, reason: lin07);
          final shown = shownOf(sheet, p, _c4, mark);
          expect(shown.split(mark).last, hasLength(2));
          expect(
            find.text(texts.worksheetValuePercent(shown)),
            findsOneWidget,
            reason: '$phone $p',
          );
        }
      }
    });

    testWidgets('a reading missing: the linearity of its line is EMPTY, never '
        '0 and not drawn as a 0; a reading half typed counts as missing', (
      tester,
    ) async {
      final sheet = shipped.sheetView(
        _r42,
        _w1,
        readings: {
          1: {_c1: ExactDecimal.parse('10.5')},
          // TEST FIXTURE: a reading in air half typed, with no number.
          2: {_c1: null, _c3: ExactDecimal.parse('49.73')},
        },
      );
      await show(tester, _r42, sheet);
      for (var p = 1; p <= cells; p++) {
        expect(
          find.byKey(Key('worksheetEmpty:$p:$_c4')),
          findsOneWidget,
          reason: '$p',
        );
        // Nothing is drawn in it: no text at all.
        expect(
          find.descendant(
            of: find.byKey(Key('worksheetEmpty:$p:$_c4')),
            matching: find.byType(Text),
          ),
          findsNothing,
        );
        expect(
          tester.widget(find.byKey(Key('worksheetEmpty:$p:$_c4'))),
          isNot(isA<Text>()),
        );
      }
      expect(find.text('0'), findsNothing);
      expect(find.textContaining(en.worksheetValuePercent('0')), findsNothing);
      // The second column of a line with no number in air is empty too.
      expect(find.byKey(Key('worksheetEmpty:2:$_c2')), findsOneWidget);
      expect(field.lastFor(_c1, 2).slot.entry, isA<RunEntryTyping>());
    });

    // How the second column is shown: Arnaud's answer F19 of
    // docs/step-7/questions-for-arnaud.md (line 372), "same => 2 decimals
    // cut", to "The linearity is shown with 2 decimals, cut. With how many
    // decimals, cut or rounded, are the other values that the application
    // computes shown, for example the "/ .21" column of the worksheet?" (line
    // 370). It ends the dash and the line of decision D61 (i).
    testWidgets('LIN-24, "$lin24": the second column, shown as the '
        'linearity is (answer F19: "same => 2 decimals cut"): its value once '
        'its reading is typed, 2 decimals, cut and not rounded, with its '
        'unit; empty before; no dash and no line under the table', (
      tester,
    ) async {
      final none = shipped.sheetView(_r11, _w1);
      await show(tester, _r11, none);
      expect(find.text(en.worksheetDash), findsNothing);
      for (var p = 1; p <= cells; p++) {
        expect(find.byKey(Key('worksheetEmpty:$p:$_c2')), findsOneWidget);
      }
      // Only the two texts of the worksheet: no line on the second column.
      expect(find.byType(NoticeBox), findsNWidgets(2));

      final sheet = shipped.sheetView(_r11, _w1, readings: _readings);
      await show(tester, _r11, sheet);
      final divisor = ShippedParts(shipped.cellTypes)
          .theoretical
          .body
          .formula!
          .valueOrNull!
          .divisorNumber!;
      // The 2 of his words "2 decimals cut".
      const f19Decimals = 2;
      // The same number in the sentence of LIN-24.
      expect(
        int.parse(RegExp(r'(\d+) decimals, cut').firstMatch(lin24)!.group(1)!),
        f19Decimals,
      );
      final step = ExactDecimal.fromScaledInt(1, f19Decimals);
      final i = sheet.columns.indexWhere((c) => c.columnId == _c2);
      var roundingWouldDiffer = false;
      for (var p = 1; p <= cells; p++) {
        final value =
            ((sheet.lines[p - 1].cells[i] as RunWorksheetComputed).computation
                    as ShownNumber)
                .value;
        final air = _readings[p]![_c1]!;
        expect(value.scale, f19Decimals, reason: '$p');
        // Cut: the value shown is not above the exact value (the reading in
        // air divided by the divisor of the shipped file), and less than one
        // step of the last decimal below it.
        expect(value * divisor <= air, isTrue, reason: '$p');
        expect(air < (value + step) * divisor, isTrue, reason: '$p');
        // A rounding would give one step more where the exact value is at
        // least half a step above the value shown.
        if ((value + value + step) * divisor <= air + air) {
          roundingWouldDiffer = true;
        }
        expect(
          tester.widget<Text>(find.byKey(Key('worksheetShown:$p:$_c2'))).data,
          en.worksheetValueMillivolts(shownOf(sheet, p, _c2, '.')),
          reason: '$p',
        );
      }
      expect(
        roundingWouldDiffer,
        isTrue,
        reason: 'the fixtures hold a reading that tells a cut from a rounding',
      );
      expect(find.text(en.worksheetColumnNotDecided('/ .21')), findsNothing);
      expect(find.text(en.worksheetDash), findsNothing);
    });

    testWidgets('a reading in air of 0: the linearity of its line cannot be '
        'computed; a dash, and the line that says why', (tester) async {
      final sheet = shipped.sheetView(
        _r42,
        _w1,
        readings: {
          1: {_c1: ExactDecimal.parse('0'), _c3: ExactDecimal.parse('46.1')},
        },
      );
      await show(tester, _r42, sheet);
      expect(find.byKey(Key('worksheetDash:1:$_c4')), findsOneWidget);
      expect(
        find.text(en.worksheetZeroDivisor('%', en.worksheetCellName(1))),
        findsOneWidget,
      );
    });

    testWidgets('the warning of a line, as the view places it: the critical '
        'linearity on the reading in oxygen of its cell, given to the number '
        'field that draws it ("$linearityCritical")', (tester) async {
      final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
      await show(tester, _r42, sheet);
      final critical = [
        for (var p = 1; p <= cells; p++)
          if (field
              .lastFor(_c3, p)
              .slot
              .judgements
              .any(
                (j) =>
                    j is RunWarningAt &&
                    j.warning.cause == WarningCause.computedLimit &&
                    j.warning.level == WarningLevel.critical,
              ))
            p,
      ];
      expect(critical, [3]);
      final i = sheet.columns.indexWhere((c) => c.columnId == _c3);
      expect(
        field.lastFor(_c3, 3).slot,
        (sheet.lines[2].cells[i] as RunWorksheetTyped).slot,
      );
    });
  });

  group('the texts of the worksheet: ', () {
    for (final rowId in [_r11, _r42]) {
      testWidgets('$rowId: LIN-15, "$lin15", and LIN-08, "$lin08": TX10 and '
          'TX11, read from the frozen copy of the run, under the table, in '
          'the colours of an info', (tester) async {
        final sheet = shipped.sheetView(rowId, _w1, readings: _readings);
        await show(tester, rowId, sheet);
        for (final id in ['app-texts.TX10', 'app-texts.TX11']) {
          final box = tester.widget<NoticeBox>(
            find.byKey(Key('worksheetShows:$id')),
          );
          expect(box.text, appText(id), reason: id);
          expect(box.style, isNotNull);
          expect(
            tester.getTopLeft(find.byKey(Key('worksheetShows:$id'))).dy,
            greaterThan(
              tester.getBottomLeft(find.byKey(Key('worksheetLine:$cells'))).dy -
                  1,
            ),
          );
        }
      });
    }
  });

  testWidgets('a position with no cell: a neutral line and no field', (
    tester,
  ) async {
    final sheet = shipped.sheetView(_r11, _w1, noCellAt: {2});
    await show(tester, _r11, sheet);
    final line = en.worksheetNoCell(en.worksheetCellName(2));
    expect(
      tester.widget<NoticeBox>(find.widgetWithText(NoticeBox, line)).style,
      isNull,
    );
    expect(
      field.requests.where((r) => r.slot.position?.position == 2),
      isEmpty,
    );
    expect(
      field.requests.where((r) => r.slot.position?.position == 1),
      isNotEmpty,
    );
  });

  test('the line of a position with no cell says that THIS VERSION cannot '
      'record a value there, in the five languages, never that nothing can '
      'be entered: REQUIREMENTS.md "$cellsOnDemand", which this version '
      'leaves out (decisions D61 (k), D65 (n); task K3, item 11)', () {
    // TEST FIXTURE: the name of a cell.
    const name = 'INVENTED';
    expect(en.worksheetNoCell(name), contains('this version cannot record'));
    expect(en.worksheetNoCell(name), isNot(contains('nothing can be entered')));
    final english = en.worksheetNoCell(name);
    for (final locale in AppLocalizations.supportedLocales) {
      final texts = lookupAppLocalizations(locale);
      expect(texts.worksheetNoCell(name), startsWith(name), reason: '$locale');
      if (locale.languageCode != 'en') {
        expect(texts.worksheetNoCell(name), isNot(english), reason: '$locale');
      }
    }
  });

  testWidgets('a position with two cells: the line under the table that '
      'says so, neutral, and no field on that line (fault B7 of '
      'docs/step-7/reviews/m5/wave-2-review-p.md)', (tester) async {
    final built = shipped.sheetView(_r11, _w1);
    // TEST FIXTURE, INVENTED: a second cell at position 2.
    final two = RunCellsAtPosition(
      2,
      cellIds: [fixtureCellId(2), fixtureCellId(2) + 100],
    );
    final sheet = RunWorksheetView(
      worksheetId: built.worksheetId,
      title: built.title,
      columns: built.columns,
      lines: [
        for (final line in built.lines)
          line.position.position == 2
              ? RunWorksheetLine(position: two, cells: line.cells)
              : line,
      ],
      shows: built.shows,
    );
    await show(tester, _r11, sheet);
    final line = en.worksheetCellsAtPosition(en.worksheetCellName(2));
    expect(find.widgetWithText(NoticeBox, line), findsOneWidget);
    expect(
      tester.widget<NoticeBox>(find.widgetWithText(NoticeBox, line)).style,
      isNull,
    );
    expect(
      field.requests.where((r) => r.slot.position?.position == 2),
      isEmpty,
    );
    expect(
      field.requests.where((r) => r.slot.position?.position == 1),
      isNotEmpty,
    );
  });

  testWidgets('the title of the worksheet, as the view gives it, above the '
      'table (fault B9 of docs/step-7/reviews/m5/wave-2-review-p.md)', (
    tester,
  ) async {
    final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
    await show(tester, _r42, sheet);
    final title = switch (sheet.title) {
      Known(value: final LocalizedText text) =>
        text.entries[shipped.model.defaultLanguage]!,
      _ => fail('the shipped title of W1 is not decided'),
    };
    expect(
      tester.widget<Text>(find.byKey(const Key('worksheetTitle'))).data,
      title,
    );
    expect(
      tester.getBottomLeft(find.byKey(const Key('worksheetTitle'))).dy,
      lessThanOrEqualTo(
        tester.getTopLeft(find.byKey(const Key('worksheetHeader'))).dy,
      ),
    );
  });

  testWidgets('each heading of the table stands over the values of its own '
      'column: the label of a column is above the cell of that column on '
      'every line, never above another (fault B4 of docs/step-7/reviews/m5/'
      'wave-2-review-p.md)', (tester) async {
    final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
    await show(tester, _r42, sheet);
    String labelOf(RunWorksheetColumn column) => switch (column.label) {
      Known(value: final LocalizedText text) =>
        text.entries[shipped.model.defaultLanguage]!,
      _ => fail('the shipped label of ${column.columnId} is not decided'),
    };
    // The cell of [column] on the line of [position], as the part draws it.
    Finder cellOf(RunWorksheetColumn column, int position) {
      final input = column.filledHere ? 'input' : 'readOnly';
      for (final key in [
        'field:${column.columnId}:$position:$input',
        'worksheetShown:$position:${column.columnId}',
        'worksheetDash:$position:${column.columnId}',
        'worksheetEmpty:$position:${column.columnId}',
      ]) {
        final found = find.byKey(Key(key));
        if (found.evaluate().isNotEmpty) return found;
      }
      return fail('no cell of ${column.columnId} at $position');
    }

    final header = find.byKey(const Key('worksheetHeader'));
    for (var p = 1; p <= cells; p++) {
      for (final column in sheet.columns) {
        final label = find.descendant(
          of: header,
          matching: find.text(labelOf(column)),
        );
        expect(label, findsOneWidget, reason: column.columnId);
        final heading = tester.getRect(label);
        final cell = tester.getRect(cellOf(column, p));
        // The heading lies across the width of the cell under it.
        expect(
          heading.left >= cell.left - 1 && heading.right <= cell.right + 1,
          isTrue,
          reason: '${column.columnId} on line $p: heading $heading, cell $cell',
        );
      }
    }
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('${locale.languageCode}: at 200% on a small phone the '
        'worksheet is drawn cell by cell (decision D72 (b): it no longer '
        'scrolls sideways), each cell under its name, and nothing '
        'overflows', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
      await show(tester, _r42, sheet, locale: locale);
      expect(tester.takeException(), isNull);
      final texts = lookupAppLocalizations(locale);
      expect(find.byKey(const Key('worksheetCells')), findsOneWidget);
      expect(find.byKey(const Key('worksheetTable')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(WorksheetPart),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
      );
      for (var p = 1; p <= cells; p++) {
        expect(
          find.descendant(
            of: find.byKey(Key('worksheetLine:$p')),
            matching: find.text(texts.worksheetCellName(p)),
          ),
          findsOneWidget,
        );
      }
    });
  }
}
