// The boxes of a line of the worksheet (lib/ui/run/parts/worksheet_part.dart,
// `_judgements`): in which order they are drawn, and which wait while the
// field of the line has the focus (decisions D80 (a) and D83 (a) to (c)).
//
// - The boxes are drawn IN THE ORDER THE VIEW GIVES THEM: the order of the
//   slots of the line, and within a slot the order of its judgements, in a
//   run and in a record (decision D83 (a); the round K8 had drawn what is
//   said about the cell first).
// - While the field of a slot has the focus, a judgement of that slot that
//   is NOT about the cell waits until the focus leaves (rule R3.18 of
//   docs/step-5/research/uiux.md: "A range check runs when the field loses
//   focus or the keyboard's "done" key is pressed, not at each keystroke.");
//   what is said about the cell stays (decision D80 (a)). Nothing is moved.
//
// The worksheet W1 of the shipped Sidewinder list at its row R11 (the
// readings in air), built as the runs repository builds it
// (support/parts_fixtures.dart), then the slot of cell 1 in air given
// judgements BUILT BY HAND. TEST FIXTURES, INVENTED: the reading typed, the
// cells, and every judgement put on the slot (a warning of a value with the
// cause valueLimit and an INVENTED limit, the info of a missing manufacture
// date, a "not judged" for a cell type unknown): none of them comes from
// the rules here. The expectations are written out, never taken from
// `aboutTheCell`.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show WarningLevel;
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/common/write_outcome.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../../support/fake_runs_repository.dart';
import '../run_fixtures.dart' show fixtureWarning;
import 'support/parts_fixtures.dart';

// CELL-25, REQUIREMENTS.md line 135.
final cell25 = quoteOf(
  'L135: "When a cell has no manufacture date, the warning from the '
  'manufacture date cannot be shown: a warning tells the user that the cell '
  'is missing its manufacture date, and it stays as long as the date is '
  'empty."',
);

// LIN-10, REQUIREMENTS.md line 124.
final lin10 = quoteOf(
  'L124: "I wouldn\'t dive with a number below 75%: it is a critical '
  'warning."',
);

const _w1 = 'sidewinder.W1';
const _r11 = 'sidewinder.R11';
const _c1 = 'sidewinder.C1';

/// TEST FIXTURE, INVENTED: a reading in air of cell 1, so that its slot
/// holds a value.
final Map<int, Map<String, ExactDecimal?>> _readings = {
  1: {_c1: ExactDecimal.parse('10.5')},
};

/// TEST FIXTURE, INVENTED: a reading typed in the field.
const String _typed = '10.35';

/// TEST FIXTURE, INVENTED: a critical warning of the VALUE of the slot
/// (cause valueLimit), raised by an invented limit with no number.
final RunJudgementView _valueWarning = RunWarningAt(
  fixtureWarning(
    WarningLevel.critical,
    stepKey: _r11,
    cause: WarningCause.valueLimit,
  ),
);

/// TEST FIXTURE, INVENTED: the info about the CELL that its manufacture
/// date is missing, on the same slot.
final RunJudgementView _cellInfo = RunWarningAt(
  fixtureWarning(
    WarningLevel.info,
    stepKey: _r11,
    cause: WarningCause.cellManufactureDateMissing,
  ),
);

/// TEST FIXTURE, INVENTED: what could not be judged for a cell type that
/// the frozen file does not have, on the same slot.
final RunJudgementView _typeUnknown = RunNotJudged(
  NotJudged(
    place: const RunPlace(stepKey: _r11),
    what: null,
    why: const Because(NotJudgedReason.cellTypeUnknown),
  ),
);

/// [sheet] with the slot of [column] at [position] carrying [judgements]
/// in that order, everything else as it was.
RunWorksheetView _withJudgements(
  RunWorksheetView sheet,
  String column,
  int position,
  List<RunJudgementView> judgements,
) {
  final i = sheet.columns.indexWhere((c) => c.columnId == column);
  return RunWorksheetView(
    worksheetId: sheet.worksheetId,
    title: sheet.title,
    columns: sheet.columns,
    shows: sheet.shows,
    lines: [
      for (final line in sheet.lines)
        if (line.position.position != position)
          line
        else
          RunWorksheetLine(
            position: line.position,
            cells: [
              for (final (j, cell) in line.cells.indexed)
                if (j == i && cell is RunWorksheetTyped)
                  RunWorksheetTyped(
                    RunValueSlot(
                      position: cell.slot.position,
                      entry: cell.slot.entry,
                      target: cell.slot.target,
                      blocksCompletion: cell.slot.blocksCompletion,
                      judgements: judgements,
                    ),
                    atThisRow: cell.atThisRow,
                  )
                else
                  cell,
            ],
          ),
    ],
  );
}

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

/// What the box of the info of the cell says, written out.
String get _infoText =>
    en.warningLine(en.warningLevelInfo, en.cellManufactureDateMissing);

/// Whether [text] is the box of a critical warning.
bool _isCritical(String text) =>
    text.startsWith('${en.warningLevelCritical}: ');

void main() {
  final shipped = Shipped.read();

  Future<void> show(
    WidgetTester tester,
    RunWorksheetView sheet, {
    bool readOnly = false,
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final view = shipped.runView([
      shipped.rowView(_r11, worksheets: [sheet]),
    ]);
    await tester.pumpWidget(
      inApp(
        SingleChildScrollView(
          child: WorksheetPart(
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
        ),
      ),
    );
    await tester.pump();
  }

  /// The texts of the boxes of the line of cell 1, from the top down.
  List<String> boxes(WidgetTester tester) {
    final found = find.descendant(
      of: find.byKey(const Key('worksheetLine:1')),
      matching: find.byType(NoticeBox),
    );
    final drawn = [
      for (final e in found.evaluate())
        (
          (e.widget as NoticeBox).text,
          tester.getTopLeft(find.byWidget(e.widget)).dy,
        ),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final (text, _) in drawn) text];
  }

  Finder field() => find.descendant(
    of: find.byKey(const Key('worksheetLine:1')),
    matching: find.byType(TextField),
  );

  RunWorksheetView sheetWith(List<RunJudgementView> judgements) =>
      _withJudgements(
        shipped.sheetView(_r11, _w1, readings: _readings),
        _c1,
        1,
        judgements,
      );

  testWidgets('decision D83 (c): a warning of the VALUE on the slot of the '
      'field of cell 1 in air waits while the field has the focus, also '
      'after a text is typed; when the focus leaves it is drawn ABOVE the '
      'info about the cell that the view put after it on the same slot '
      '(CELL-25, "$cell25"), which never went', (tester) async {
    await show(tester, sheetWith([_valueWarning, _cellInfo]));
    expect(field(), findsOneWidget);
    // No focus: both, the warning of the value first.
    final before = boxes(tester);
    expect(before, hasLength(2));
    expect(_isCritical(before[0]), isTrue, reason: before[0]);
    expect(before[1], _infoText);

    await tester.tap(field());
    await tester.pump();
    expect(boxes(tester), [_infoText], reason: 'the value waits');

    await tester.enterText(field(), _typed);
    await tester.pump();
    expect(boxes(tester), [_infoText], reason: 'still waiting, typed');

    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(boxes(tester), before, reason: 'shown again, above the info');
    expect(tester.takeException(), isNull);
  });

  testWidgets('decision D83 (a): the boxes are drawn in the order the view '
      'gives them, in a run and in a record: an info about the cell that the '
      'view puts first stays first', (tester) async {
    await show(tester, sheetWith([_cellInfo, _valueWarning]));
    final drawn = boxes(tester);
    expect(drawn, hasLength(2));
    expect(drawn[0], _infoText);
    expect(_isCritical(drawn[1]), isTrue, reason: drawn[1]);
  });

  for (final readOnly in const [false, true]) {
    final where = readOnly ? 'in a record' : 'in a run';
    testWidgets('decision D83 (a), $where: LIN-10, "$lin10": the critical '
        'warning of the value, put first on the slot by the view, is drawn '
        'above the info about the cell (CELL-25, "$cell25")', (tester) async {
      await show(
        tester,
        sheetWith([_valueWarning, _cellInfo]),
        readOnly: readOnly,
      );
      final drawn = boxes(tester);
      expect(drawn, hasLength(2));
      expect(_isCritical(drawn[0]), isTrue, reason: drawn[0]);
      expect(drawn[1], _infoText);
    });
  }

  testWidgets('decision D83 (b): what cannot be judged for a cell type '
      'unknown, on the slot of the field, waits while the field has the '
      'focus, like a judgement of the value', (tester) async {
    await show(tester, sheetWith([_typeUnknown, _cellInfo]));
    final before = boxes(tester);
    expect(before, hasLength(2));
    expect(before[1], _infoText);
    await tester.tap(field());
    await tester.pump();
    expect(boxes(tester), [_infoText]);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(boxes(tester), before);
  });
}
