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

// The worksheet on a phone (lib/ui/run/parts/worksheet_part.dart; decision
// D72 (b)): on a screen of the width of Arnaud's phone (a Pixel 8a, about
// 412 dp wide) the worksheet drew its number field in a column 72 dp wide:
// the value typed was not visible in it, and the box of a warning or an
// info about a cell was drawn inside that column, one letter per line
// (docs/step-7/trip-device-look-200-percent.md; the picture
// docs/step-7/trip-device-run/worksheet-100-percent.png). It is now drawn
// CELL BY CELL where the table does not hold its columns with their content,
// and as a table only where it does.
//
// The worksheet W1 of the shipped Sidewinder list at its rows R11 and R42,
// built as the runs repository builds it (support/parts_fixtures.dart); the
// readings typed are INVENTED fixtures, and so are the cells. The number
// field is the run screen's own (RunNumberField), so that what is drawn in
// it is what the diver sees; its saves are a TEST FIXTURE that keeps
// nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../../support/fake_runs_repository.dart';
import '../../text_room.dart';
import 'support/parts_fixtures.dart';

// FIELD-19, REQUIREMENTS.md line 99.
final field19 = quoteOf(
  'L99: "for the millivolts of the O2 sensors, in air and in oxygen, a tick '
  'is not enough, the value must be written."',
);
// LIN-09, REQUIREMENTS.md line 123.
final lin09 = quoteOf(
  'L123: "The cells are entered in the order of the dive computer."',
);

const _w1 = 'sidewinder.W1';
const _r11 = 'sidewinder.R11';
const _r42 = 'sidewinder.R42';
const _c1 = 'sidewinder.C1';
const _c3 = 'sidewinder.C3';

/// TEST FIXTURE, INVENTED: readings in air and in oxygen of three cells;
/// the third cell is below what the rules judge critical.
final Map<int, Map<String, ExactDecimal?>> _readings = {
  1: {_c1: ExactDecimal.parse('10.5'), _c3: ExactDecimal.parse('46.1')},
  2: {_c1: ExactDecimal.parse('11.2'), _c3: ExactDecimal.parse('49.73')},
  3: {_c1: ExactDecimal.parse('12.1'), _c3: ExactDecimal.parse('30.4')},
};

/// TEST FIXTURE: the width of Arnaud's phone, in logical pixels
/// (docs/step-7/trip-device-look-200-percent.md: "414.5x894.5 logical" on
/// the device of the look; a Pixel 8a is about 412).
const Size _phone = Size(412, 915);

/// The run screen's number field, for [request], saving nowhere.
Widget _realField(BuildContext context, RunNumberFieldRequest request) =>
    RunNumberField(
      slot: request.slot,
      spec: request.spec,
      label: request.label,
      spokenName: request.label,
      readOnly: request.readOnly,
      bare: request.form == RunNumberFieldForm.bare,
      save: (_) async => const WriteDone(Saved()),
    );

void main() {
  final shipped = Shipped.read();
  final cells = shipped.cellCount;

  Future<void> show(
    WidgetTester tester,
    String rowId,
    RunWorksheetView sheet, {
    Size size = _phone,
    double scale = 1,
    bool readOnly = false,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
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
            numberField: _realField,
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

  Finder inLine(int p, Finder matching) => find.descendant(
    of: find.byKey(Key('worksheetLine:$p')),
    matching: matching,
  );

  for (final scale in const [1.0, 2.0]) {
    for (final locale in AppLocalizations.supportedLocales) {
      final at = '${locale.languageCode}, text at ${(scale * 100).round()}%';
      testWidgets('$at, on a phone 412 dp wide: the worksheet at R42 is drawn '
          'cell by cell, never as a table of narrow columns; nothing '
          'overflows, no text is cut in pieces of words, and every field has '
          'room for a value with its unit', (tester) async {
        final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
        await show(tester, _r42, sheet, scale: scale, locale: locale);
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('worksheetCells')), findsOneWidget);
        expect(find.byKey(const Key('worksheetTable')), findsNothing);
        expect(find.byKey(const Key('worksheetHeader')), findsNothing);
        // Nothing scrolls sideways: no scrollable but the text of a field.
        expect(
          find
              .descendant(
                of: find.byType(WorksheetPart),
                matching: find.byType(Scrollable),
              )
              .evaluate()
              .where(
                (e) => e.findAncestorWidgetOfExactType<EditableText>() == null,
              ),
          isEmpty,
        );
        expectTextsHaveRoom(tester, where: at);
        expectFieldsHaveRoom(tester, where: at);
      });

      testWidgets('$at: FIELD-19, "$field19": the field that R11 fills is at '
          'least ${WorksheetPart.fieldMinWidth} px wide at the normal text '
          'size (and as much more as the text grows), has NO label inside '
          'it, is named by the heading of its column above it, and shows the '
          'value typed', (tester) async {
        final sheet = shipped.sheetView(_r11, _w1);
        await show(tester, _r11, sheet, scale: scale, locale: locale);
        final texts = lookupAppLocalizations(locale);
        final fields = find.descendant(
          of: find.byType(WorksheetPart),
          matching: find.byType(TextField),
        );
        expect(fields, findsNWidgets(cells));
        for (var p = 1; p <= cells; p++) {
          final field = inLine(p, find.byType(TextField));
          expect(field, findsOneWidget, reason: '$p');
          final decoration = tester.widget<TextField>(field).decoration!;
          expect(decoration.label, isNull, reason: 'a label inside, $p');
          expect(decoration.labelText, isNull, reason: 'a label inside, $p');
          expect(decoration.hintText, isNull, reason: 'a hint inside, $p');
          expect(
            tester.getSize(field).width,
            greaterThanOrEqualTo(WorksheetPart.fieldMinWidth * scale - 0.5),
            reason: 'cell $p',
          );
          final heading = find.byKey(Key('worksheetFieldHeading:$p:$_c1'));
          expect(heading, findsOneWidget, reason: '$p');
          expect(
            tester.getBottomLeft(heading).dy,
            lessThanOrEqualTo(tester.getTopLeft(field).dy),
          );
          // The name of the cell is drawn before its field.
          final name = inLine(p, find.text(texts.worksheetCellName(p)));
          expect(name, findsOneWidget);
          expect(
            tester.getTopLeft(name).dy,
            lessThanOrEqualTo(tester.getTopLeft(heading).dy),
          );
        }
        // TEST FIXTURE, INVENTED: a reading in air.
        const typed = '10.35';
        final first = inLine(1, find.byType(TextField));
        await tester.enterText(first, typed);
        await tester.pump();
        expect(tester.widget<TextField>(first).controller!.text, typed);
        expect(tester.takeException(), isNull);
        expectFieldsHaveRoom(tester, where: at);
      });
    }
  }

  testWidgets('LIN-09, "$lin09": on a phone, one block per position in the '
      'order of the view, its name first, then its columns', (tester) async {
    final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
    await show(tester, _r42, sheet);
    var last = double.negativeInfinity;
    for (var p = 1; p <= cells; p++) {
      final top = tester.getTopLeft(find.byKey(Key('worksheetLine:$p'))).dy;
      expect(top, greaterThan(last), reason: '$p');
      last = top;
    }
  });

  testWidgets('on a phone, each other column of a cell is a line "heading: '
      'value": a reading typed at another row as its value with its unit, a '
      'computed cell as the view gives it, and NOTHING for an empty one, '
      'never "nothing entered"', (tester) async {
    // At R11 with no reading: the readings in oxygen (typed at R42) and the
    // computed columns are all empty.
    final sheet = shipped.sheetView(_r11, _w1);
    await show(tester, _r11, sheet);
    final worksheet = find.byType(WorksheetPart);
    expect(
      find.descendant(
        of: worksheet,
        matching: find.textContaining(en.runNoValue),
      ),
      findsNothing,
    );
    for (final column in sheet.columns.where((c) => !c.filledHere)) {
      final label = WorksheetPart.columnLabel(
        tester.element(worksheet),
        RunPartContext(
          run: shipped.runView([shipped.rowView(_r11)]),
          row: shipped.rowView(_r11),
          writes: RepositoryWrites(FakeRunsRepository()),
          numberField: _realField,
          readOnly: false,
          keepGoing: RunKeepGoing(),
        ),
        column,
      );
      for (var p = 1; p <= cells; p++) {
        expect(
          inLine(p, find.text(en.worksheetColumnHeading(label))),
          findsOneWidget,
          reason: '${column.columnId} at $p',
        );
      }
    }
    // The reading in oxygen of a cell, typed at R42, with no entry yet: an
    // empty value, heard as empty.
    final empty = find.descendant(
      of: find.byKey(const Key('worksheetLine:1')),
      matching: find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.key == const Key('runNumberFieldEmpty') &&
            (w.properties.label ?? '').endsWith(en.runNoValue),
      ),
    );
    expect(empty, findsWidgets);

    // At R42 with readings: the reading in air of each cell, typed at R11,
    // drawn as its value with its unit.
    final at42 = shipped.sheetView(_r42, _w1, readings: _readings);
    await show(tester, _r42, at42);
    for (var p = 1; p <= cells; p++) {
      expect(
        inLine(
          p,
          find.text(en.runNumberWithUnit('${_readings[p]![_c1]}', 'mV')),
        ),
        findsOneWidget,
        reason: '$p',
      );
    }
  });

  testWidgets('on a phone, the boxes of the judgements of a cell are drawn '
      'at the full width of the worksheet under the line of the cell, once; '
      'the box of the field that the row fills waits until it loses the '
      'focus', (tester) async {
    final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
    await show(tester, _r42, sheet);
    final i = sheet.columns.indexWhere((c) => c.columnId == _c3);
    final partRect = tester.getRect(find.byType(WorksheetPart));
    for (var p = 1; p <= cells; p++) {
      final slot = (sheet.lines[p - 1].cells[i] as RunWorksheetTyped).slot;
      final air =
          (sheet.lines[p - 1].cells[sheet.columns.indexWhere(
                    (c) => c.columnId == _c1,
                  )]
                  as RunWorksheetTyped)
              .slot;
      final expected = slot.judgements.length + air.judgements.length;
      final boxes = inLine(p, find.byType(NoticeBox));
      expect(boxes, findsNWidgets(expected), reason: 'cell $p');
      for (final box in boxes.evaluate()) {
        final rect = tester.getRect(find.byWidget(box.widget));
        // The width of the worksheet, less its padding of 8 on each side.
        expect(rect.width, closeTo(partRect.width - 16, 0.5), reason: '$p');
      }
    }
    // The third cell is judged critical on its reading in oxygen.
    final third = (sheet.lines[2].cells[i] as RunWorksheetTyped).slot;
    expect(third.judgements, isNotEmpty);
    final boxes = inLine(3, find.byType(NoticeBox)).evaluate().length;
    await tester.ensureVisible(inLine(3, find.byType(TextField)));
    await tester.pumpAndSettle();
    await tester.tap(inLine(3, find.byType(TextField)));
    await tester.pump();
    expect(
      inLine(3, find.byType(NoticeBox)),
      findsNWidgets(boxes - third.judgements.length),
    );
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(inLine(3, find.byType(NoticeBox)), findsNWidgets(boxes));
  });

  testWidgets('a record (read only) on a phone: every typed reading is a '
      'value at its cell, with no field', (tester) async {
    final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
    await show(tester, _r42, sheet, readOnly: true);
    expect(find.byKey(const Key('worksheetCells')), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    for (var p = 1; p <= cells; p++) {
      for (final column in [_c1, _c3]) {
        expect(
          inLine(
            p,
            find.text(en.runNumberWithUnit('${_readings[p]![column]}', 'mV')),
          ),
          findsOneWidget,
          reason: '$column at $p',
        );
      }
    }
    expectTextsHaveRoom(tester);
  });

  for (final readOnly in [false, true]) {
    testWidgets('the table is used exactly where it holds every column with '
        'its content (read only: $readOnly): at the width it needs, a table; '
        'one pixel less, cell by cell', (tester) async {
      final sheet = shipped.sheetView(_r42, _w1, readings: _readings);
      await show(tester, _r42, sheet, readOnly: readOnly);
      final context = tester.element(find.byType(WorksheetPart));
      final part = tester.widget<WorksheetPart>(find.byType(WorksheetPart));
      final needed = WorksheetPart.tableWidth(context, part.part, sheet);
      // The list has no padding; the worksheet keeps 8 on each side.
      await show(
        tester,
        _r42,
        sheet,
        size: Size(needed + 16, _phone.height),
        readOnly: readOnly,
      );
      expect(find.byKey(const Key('worksheetTable')), findsOneWidget);
      expect(find.byKey(const Key('worksheetCells')), findsNothing);
      expect(tester.takeException(), isNull);
      expectFieldsHaveRoom(tester);
      await show(
        tester,
        _r42,
        sheet,
        size: Size(needed + 16 - 1, _phone.height),
        readOnly: readOnly,
      );
      expect(find.byKey(const Key('worksheetTable')), findsNothing);
      expect(find.byKey(const Key('worksheetCells')), findsOneWidget);
      expect(tester.takeException(), isNull);
      // A phone 412 dp wide is narrower than the table at R42.
      expect(needed + 16, greaterThan(_phone.width));
    });
  }
}
