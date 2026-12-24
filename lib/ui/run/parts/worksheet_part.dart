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

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../data/format/format_model.dart' show WarningLevel;
import '../../../data/repositories/runs_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/warning_level_colours.dart';
import '../../common/decimal_mark.dart';
import '../../common/localized_text.dart';
import '../../common/notice_box.dart';
import '../run_fields.dart' show RunJudgements;
import '../run_texts.dart' show unitText;
import '../run_row_parts.dart';
import 'part_texts.dart';

/// A worksheet at a row that fills some of its columns (REQUIREMENTS.md,
/// "Linearity worksheet": "The worksheet needs to be shown at the relevant
/// steps of the checklist: it cannot be filled in one go").
///
/// What it is given: the row and its run ([part]) and the worksheet as it
/// stands ([sheet]): one line per position in the order of the dive
/// computer, each typed cell with its slot, each computed cell as the rules
/// computed and cut it. Only the columns [RunWorksheetColumn.filledHere]
/// take input, through [RunPartContext.numberField].
///
/// What it draws, and nothing else:
/// - for each position, in the order of the view (the order of the dive
///   computer), the name of its cell and its columns, with their labels and
///   units from the view;
/// - a typed cell through the ONE number field of the application, in its
///   bare form (decision D72 (b)): with input only when the row of this view
///   fills its column ([RunWorksheetTyped.atThisRow]) and the run takes
///   input, read-only otherwise; the field is named by the heading of its
///   column, never by a label inside it;
/// - every judgement that the view places on the slot of a typed cell,
///   once per row, at the full width of the worksheet under the line of its
///   cell, the most serious first and, within a level, in the order the
///   view gives them (decision D84, which replaces D83 (a)); what is
///   said about the cell ([aboutTheCell]) drawn whether or not a field has
///   the focus (decision D80 (a)); what is said about the value of a field
///   that takes input, once it loses the focus, so that no warning shows
///   for a number half typed (rule R3.18 of docs/step-5/research/uiux.md,
///   as the field itself does);
/// - a computed cell as the view gives it: a [ShownNumber] as it is, with
///   the decimal mark of the phone's region and its unit; a
///   [ComputationMissing] as an EMPTY cell, never 0; a [ComputationNotDone]
///   as a dash, and ONE line under the worksheet per column that waits for
///   a question (it names no question: decision D73 (e)), or per column,
///   cell and reason;
/// - a position that does not hold exactly one cell, or whose cell takes no
///   value, as a neutral line, with no field;
/// - the application texts of the worksheet ([RunWorksheetView.shows]: TX10
///   and TX11 on the Sidewinder), from the run's frozen copy, under it, in
///   the colours of an info (text TX10 of docs/content/app-texts.md,
///   "Shown": "a small line below the table, in blue").
///
/// How it is laid out (decision D72 (b)): as a TABLE, its columns side by
/// side under their headings, only where the width holds every column with
/// its content ([tableWidth]); otherwise (a phone) CELL BY CELL: the name of
/// the cell, beside it the field that this row fills at the width left (or
/// under the name when that width is less than [fieldMinWidth]), its
/// heading above it, what it says under it; then each other column as a
/// line "heading: value"; then the boxes of the judgements.
class WorksheetPart extends StatefulWidget {
  /// The worksheet [sheet], in the row of [part].
  const WorksheetPart({super.key, required this.part, required this.sheet});

  /// The row, its run, the saves and the number field.
  final RunPartContext part;

  /// The worksheet.
  final RunWorksheetView sheet;

  /// The least width of a number field, at the normal text size; it grows
  /// with the size of the text. It holds a reading such as "10.35" (about
  /// three ems of Roboto), its unit beside it ("mV", about one and a half),
  /// and the paddings of the field (32 px), with room for a few more
  /// digits: eight ems of the text of the field (16 px). In a font with
  /// wider letters the field takes the width that [fieldWidth] measures.
  static const double fieldMinWidth = 128;

  /// The shape of a reading that a number field shows whole, used for its
  /// width only (decision D72 (b): "a value such as 10.35 with its unit").
  static const String widthSample = '10.35';

  /// What a number field draws around its text (lib/ui/run/run_fields.dart,
  /// `runFieldDecoration`): the padding before the text and after it (12
  /// each), the borders, the cursor, and a margin.
  static const double fieldPaddings = 40;

  /// The least width that a unit beside the text of a field takes: the
  /// least width of an icon of a field (48).
  static const double fieldUnitMinWidth = 48;

  /// The padding around the unit of a field (8 before it, 12 after it).
  static const double fieldUnitPaddings = 20;

  /// The width of the number field of a column of [unit] at the text size
  /// of [context]: the widest of [fieldMinWidth] grown with the text, and
  /// what [widthSample] needs with its unit and the paddings of the field,
  /// measured in the font of the field.
  static double fieldWidth(BuildContext context, RunUnit unit) {
    final texts = AppLocalizations.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = Theme.of(context).textTheme.bodyLarge;
    final direction = Directionality.of(context);
    double width(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final out = painter.width;
      painter.dispose();
      return out;
    }

    final shown = unitText(texts, unit);
    final unitWidth = shown == null
        ? 0.0
        : math.max(fieldUnitMinWidth, width(shown) + fieldUnitPaddings);
    return math.max(
      scaler.scale(fieldMinWidth),
      width(widthSample) + unitWidth + fieldPaddings,
    );
  }

  /// The space between the cells of the table, and between the name of a
  /// cell and its field.
  static const double gap = 8;

  /// The width that the table of [sheet] needs to hold every column with its
  /// content, in the row of [part], at the text size of [context]: the
  /// widest of the name of each cell; for each column, the widest of its
  /// heading, its unit and its values (a number with its unit, the dash),
  /// and the [fieldWidth] of a column of typed readings; and the [gap]s.
  /// Narrower than that, the worksheet is drawn cell by cell.
  static double tableWidth(
    BuildContext context,
    RunPartContext part,
    RunWorksheetView sheet,
  ) => columnWidths(context, part, sheet).fold(0.0, (a, b) => a + b);

  /// The width that each column of the table of [sheet] needs, the column
  /// of the cells first, each with its [gap] ([tableWidth] says what).
  static List<double> columnWidths(
    BuildContext context,
    RunPartContext part,
    RunWorksheetView sheet,
  ) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final heading = theme.textTheme.labelLarge;
    final body = theme.textTheme.bodyLarge;
    final mark = phoneDecimalMark(context);
    double width(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
      )..layout();
      final out = painter.width;
      painter.dispose();
      return out;
    }

    var first = width(texts.worksheetCellHeader, heading);
    for (final line in sheet.lines) {
      first = math.max(
        first,
        width(texts.worksheetCellName(line.position.position), body),
      );
    }
    return [
      first + gap,
      for (final (i, column) in sheet.columns.indexed)
        gap +
            [
              width(columnLabel(context, part, column), heading),
              width(unitSymbol(texts, column.spec.unit) ?? '', heading),
              for (final line in sheet.lines)
                if (i < line.cells.length)
                  switch (line.cells[i]) {
                    RunWorksheetTyped() => fieldWidth(
                      context,
                      column.spec.unit,
                    ),
                    RunWorksheetComputed(
                      computation: ShownNumber(:final value),
                    ) =>
                      width(
                        numberWithUnit(texts, value, column.spec.unit, mark),
                        body,
                      ),
                    RunWorksheetComputed(computation: ComputationNotDone()) =>
                      width(texts.worksheetDash, body),
                    RunWorksheetComputed() => 0.0,
                    RunWorksheetPrinted(:final text) =>
                      text == null
                          ? 0.0
                          : width(
                              decidedText(
                                context,
                                text,
                                part.run.head.listLanguage,
                              ),
                              body,
                            ),
                  },
            ].fold(0.0, math.max),
    ];
  }

  /// The label of [column], as the view gives it.
  static String columnLabel(
    BuildContext context,
    RunPartContext part,
    RunWorksheetColumn column,
  ) {
    final texts = AppLocalizations.of(context);
    return switch (column.label) {
      Known(value: final LocalizedText text) => inLanguage(
        context,
        text,
        part.run.head.listLanguage,
      ),
      Known() => '',
      Undecided(:final question) => texts.worksheetTextNotDecided(question),
    };
  }

  @override
  State<WorksheetPart> createState() => _WorksheetPartState();
}

/// Whether [judgement] is said about the CELL of a value, and not about the
/// value being typed (decision D80 (a)): its cause is the cell, so it is
/// the same whatever the number typed. The rules place what they say about
/// the age and the dates of a cell on the first value stored about that
/// cell (lib/rules/judge_run.dart, `_judgeCells`; RunValueSlot.judgements:
/// "the cell-age warnings that the rules place on the first value about a
/// cell included").
///
/// About the cell:
/// - a warning (at its level or at least its level) whose cause is the age
///   of the cell, the time before an age limit, or a missing installation
///   or manufacture date ([WarningCause.cellAge],
///   [WarningCause.cellAgeNearing],
///   [WarningCause.cellInstallationDateMissing],
///   [WarningCause.cellManufactureDateMissing]);
/// - what could not be judged for a reason that only a cell gives: a cell
///   that the input does not hold, two cell types frozen for one cell, a
///   manufacture date that is not a date of the calendar
///   ([NotJudgedReason.cellNotInInput], [NotJudgedReason.cellTypesDiffer],
///   [NotJudgedReason.manufactureDateNotADate]).
///
/// Everything else waits with the value: a warning of a limit, a level, a
/// rule, a step or a timer, and what could not be judged for a question of
/// a sheet or for any other reason. Some of those may come from the age of
/// a cell too (a level of an age left open by its sheet, a unit that
/// differs: lib/rules/cell_age.dart), but the view does not tell them from
/// those of a limit of the value, so they keep waiting, as before. So does
/// a cell type that the frozen file does not have
/// ([NotJudgedReason.cellTypeUnknown], decision D83 (b)): the rules give it
/// about the cell, but also on the slot of a value, where it can depend on
/// the number typed (a zero in air when no level exists for that quantity:
/// lib/rules/judge_run.dart, `_levelChecks`), and the view does not tell
/// the two apart.
bool aboutTheCell(RunJudgementView judgement) => switch (judgement) {
  RunWarningAt(:final warning) ||
  RunWarningAtLeast(:final warning) => _causeIsTheCell(warning.cause),
  RunNotJudged(:final entry) => switch (entry.why) {
    WaitsFor() => false,
    Because(:final reason) => _reasonIsTheCell(reason),
  },
};

bool _causeIsTheCell(WarningCause cause) => switch (cause) {
  WarningCause.cellAge ||
  WarningCause.cellAgeNearing ||
  WarningCause.cellInstallationDateMissing ||
  WarningCause.cellManufactureDateMissing => true,
  WarningCause.valueLimit ||
  WarningCause.computedLimit ||
  WarningCause.answersRule ||
  WarningCause.failedStep ||
  WarningCause.timedTestStopped ||
  WarningCause.solidStateReadsZero ||
  WarningCause.notJudgedAtClosing => false,
};

bool _reasonIsTheCell(NotJudgedReason reason) => switch (reason) {
  NotJudgedReason.cellNotInInput ||
  NotJudgedReason.cellTypesDiffer ||
  NotJudgedReason.manufactureDateNotADate => true,
  NotJudgedReason.cellTypeUnknown ||
  NotJudgedReason.noCell ||
  NotJudgedReason.notWholeCalendarCount ||
  NotJudgedReason.ageNotABound ||
  NotJudgedReason.zeroDivisor ||
  NotJudgedReason.roundingNotDefined ||
  NotJudgedReason.computedJudgementNotDecided ||
  NotJudgedReason.unitsDiffer ||
  NotJudgedReason.partNotFilledByDiver ||
  NotJudgedReason.notInDefinition ||
  NotJudgedReason.secondNotInRun ||
  NotJudgedReason.cellsDoNotPair ||
  NotJudgedReason.generalRuleMissing ||
  NotJudgedReason.generalRuleForm => false,
};

class _WorksheetPartState extends State<WorksheetPart> {
  /// The fields that take input and have the focus, by position and
  /// column: what their slot says about the value waits until the focus
  /// leaves; what it says about the cell does not ([aboutTheCell]).
  final Set<String> _focused = {};

  RunWorksheetView get _sheet => widget.sheet;
  RunPartContext get _part => widget.part;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fallback = _part.run.head.listLanguage;
    final title = switch (_sheet.title) {
      Known(value: final LocalizedText text) => inLanguage(
        context,
        text,
        fallback,
      ),
      Known() => null,
      Undecided(:final question) => texts.worksheetTextNotDecided(question),
    };
    final lines = _linesUnder(texts);
    final info = theme.extension<WarningLevelColours>()!.info;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                title,
                key: const Key('worksheetTitle'),
                style: theme.textTheme.titleMedium,
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) =>
                !constraints.hasBoundedWidth ||
                    WorksheetPart.tableWidth(context, _part, _sheet) <=
                        constraints.maxWidth
                ? _table(context, constraints)
                : _cells(context, constraints),
          ),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: NoticeBox(text: line, margin: EdgeInsets.zero),
            ),
          for (final shown in _sheet.shows)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: NoticeBox(
                key: Key('worksheetShows:${shown.id}'),
                text: decidedText(
                  context,
                  shown.text,
                  _part.run.appTextsLanguage,
                ),
                style: info,
                margin: EdgeInsets.zero,
              ),
            ),
        ],
      ),
    );
  }

  /// The table: the header, then one line per position, each with the
  /// judgements of its cell under it; every column holds its content
  /// ([WorksheetPart.tableWidth]), and takes a share of the width left.
  Widget _table(BuildContext context, BoxConstraints constraints) {
    final columns = _sheet.columns;
    final texts = AppLocalizations.of(context);
    // Each column's share: what its content needs, grown alike.
    final widths = WorksheetPart.columnWidths(context, _part, _sheet);
    final natural = widths.fold(0.0, (a, b) => a + b);
    final grow = constraints.hasBoundedWidth && natural > 0
        ? constraints.maxWidth / natural
        : 1.0;
    return Column(
      key: const Key('worksheetTable'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _tableLine(
          key: const Key('worksheetHeader'),
          widths: [for (final w in widths) (w * grow).floorToDouble()],
          cells: [
            Text(
              texts.worksheetCellHeader,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            for (final c in columns) _heading(context, c),
          ],
        ),
        for (final line in _sheet.lines)
          KeyedSubtree(
            key: ValueKey('worksheetPosition:${line.position.position}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _tableLine(
                  key: Key('worksheetLine:${line.position.position}'),
                  widths: [for (final w in widths) (w * grow).floorToDouble()],
                  cells: [
                    Text(
                      texts.worksheetCellName(line.position.position),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    for (final (i, cell) in line.cells.indexed)
                      if (i < columns.length)
                        _tableCell(context, line.position, columns[i], cell),
                  ],
                ),
                _judgements(line),
              ],
            ),
          ),
      ],
    );
  }

  /// One line of the table: its [cells], each [widths] wide.
  Widget _tableLine({
    required Key key,
    required List<double> widths,
    required List<Widget> cells,
  }) {
    final border = BorderSide(color: Theme.of(context).colorScheme.outline);
    // Each line and each of its cells is a node of its own, read in the
    // order drawn: the cell first, then its columns (rule R7.4 of
    // docs/step-5/research/uiux.md).
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        key: key,
        decoration: BoxDecoration(border: Border(bottom: border)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, cell) in cells.indexed)
              Semantics(
                container: true,
                child: SizedBox(
                  width: i < widths.length ? widths[i] : 0,
                  child: Padding(
                    // A whole gap above and under each cell: no text
                    // touches the rule between two lines.
                    padding: const EdgeInsets.symmetric(
                      horizontal: WorksheetPart.gap / 2,
                      vertical: WorksheetPart.gap,
                    ),
                    child: cell,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// The heading of [column]: its label, then its unit when the label is not
  /// the unit itself.
  Widget _heading(BuildContext context, RunWorksheetColumn column) {
    final texts = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.labelLarge;
    final label = WorksheetPart.columnLabel(context, _part, column);
    final unit = unitSymbol(texts, column.spec.unit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, textAlign: TextAlign.end, style: style),
        if (unit != null && unit != label)
          Text(unit, textAlign: TextAlign.end, style: style),
      ],
    );
  }

  /// The worksheet cell by cell: for each position, a block of its own.
  Widget _cells(BuildContext context, BoxConstraints constraints) {
    final border = BorderSide(color: Theme.of(context).colorScheme.outline);
    return Column(
      key: const Key('worksheetCells'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in _sheet.lines)
          KeyedSubtree(
            key: ValueKey('worksheetPosition:${line.position.position}'),
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              child: DecoratedBox(
                key: Key('worksheetLine:${line.position.position}'),
                decoration: BoxDecoration(border: Border(bottom: border)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: WorksheetPart.gap,
                  ),
                  child: _cellBlock(context, line, constraints.maxWidth),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The block of one position on a phone: the name of its cell; beside it
  /// (or under it, when the width left is less than the
  /// [WorksheetPart.fieldWidth] of one of them) the fields that this row
  /// fills, each
  /// under the heading of its column; then each other column as a line
  /// "heading: value"; then the judgements of its cell.
  Widget _cellBlock(BuildContext context, RunWorksheetLine line, double width) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final position = line.position;
    final columns = _sheet.columns;
    final nameText = texts.worksheetCellName(position.position);
    final nameStyle = theme.textTheme.titleMedium?.copyWith(
      color: theme.colorScheme.onSurface,
    );
    final name = Semantics(
      container: true,
      child: Text(nameText, style: nameStyle),
    );
    final fields = <Widget>[];
    final others = <Widget>[];
    var fieldWidth = 0.0;
    for (final (i, cell) in line.cells.indexed) {
      if (i >= columns.length) continue;
      final column = columns[i];
      if (_takesInputHere(position, cell)) {
        fields.add(_inputField(context, position, column, cell));
        fieldWidth = math.max(
          fieldWidth,
          WorksheetPart.fieldWidth(context, column.spec.unit),
        );
      } else {
        others.add(
          _columnLine(
            context,
            column,
            _tableCell(
              context,
              position,
              column,
              cell,
              alignEnd: false,
              inLine: true,
            ),
          ),
        );
      }
    }
    final painter = TextPainter(
      text: TextSpan(text: nameText, style: nameStyle),
      textDirection: Directionality.of(context),
      textScaler: scaler,
    )..layout();
    final nameWidth = painter.width;
    painter.dispose();
    final besideName = width - nameWidth - WorksheetPart.gap * 2 >= fieldWidth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (fields.isEmpty)
          name
        else if (besideName)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              name,
              const SizedBox(width: WorksheetPart.gap * 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: fields,
                ),
              ),
            ],
          )
        else ...[
          name,
          ...fields,
        ],
        ...others,
        _judgements(line),
      ],
    );
  }

  /// Whether [cell] of [position] is a field that this row fills, with
  /// input: a reading of this row, in a run that takes input, at a position
  /// that holds one cell that takes values, with a place to save it.
  bool _takesInputHere(RunPosition position, RunWorksheetCell cell) =>
      switch (cell) {
        RunWorksheetTyped(:final slot, :final atThisRow) =>
          atThisRow &&
              !_part.readOnly &&
              _takesValues(position) &&
              slot.target != null,
        _ => false,
      };

  /// The field of [cell] that this row fills, under the heading of its
  /// column, which names it; the focus of the field is followed, so that
  /// what its slot says about the value waits until it leaves.
  Widget _inputField(
    BuildContext context,
    RunPosition position,
    RunWorksheetColumn column,
    RunWorksheetCell cell,
  ) {
    final theme = Theme.of(context);
    final place = '${position.position}:${column.columnId}';
    return Padding(
      padding: const EdgeInsets.only(bottom: WorksheetPart.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The heading names the field on the screen; a screen reader
          // hears the name of the field itself (the step, the cell and the
          // column).
          ExcludeSemantics(
            child: Text(
              WorksheetPart.columnLabel(context, _part, column),
              key: Key('worksheetFieldHeading:$place'),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: WorksheetPart.gap / 2),
          _tableCell(context, position, column, cell),
        ],
      ),
    );
  }

  /// A column of a cell as a line: its heading, then its value beside it.
  ///
  /// The line is ONE node for a screen reader (decision D76 (g)): what the
  /// value says (the cell, the column, and the value or that nothing is
  /// entered yet) is heard once. Its heading is not read: the value names
  /// the column. Merged, the node of an empty value, which has no height,
  /// is kept (a node with no size of its own is dropped from the semantics
  /// tree unless it is merged into its parent).
  Widget _columnLine(
    BuildContext context,
    RunWorksheetColumn column,
    Widget value,
  ) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: WorksheetPart.gap / 2),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: constraints.maxWidth / 2),
                child: ExcludeSemantics(
                  child: Text(
                    AppLocalizations.of(context).worksheetColumnHeading(
                      WorksheetPart.columnLabel(context, _part, column),
                    ),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: WorksheetPart.gap),
              Expanded(child: value),
            ],
          ),
        ),
      ),
    );
  }

  /// The judgements that the view places on the slots of the typed cells
  /// of [line], at the full width, THE MOST SERIOUS FIRST (decision D84,
  /// which replaces D83 (a)): the boxes of ALL the slots of the line are
  /// drawn by level, the critical warnings first, then the warnings, then
  /// the infos, then the neutral boxes (what is not judged, what waits for
  /// something); a warning "at least" its level counts at that level. The
  /// order of the levels is the order of [WarningLevel] (docs/step-7/
  /// rules.md: "the order of the levels is the order of `WarningLevel`
  /// (`index`), never a number", and "The lowest is the first in the order
  /// of the levels"): its LAST value is the most serious
  /// (lib/data/format/format_model.dart: info, warning, critical).
  /// Within a level the boxes keep the order the view gives them: the slots
  /// in the order of the columns, then the judgements of a slot in their
  /// order. So in the line of a reading in oxygen the critical warnings of
  /// the reading and of its linearity (slot of the oxygen column) are drawn
  /// above the info of a missing manufacture date (slot of the air column):
  /// REQUIREMENTS.md, "I wouldn't dive with a number below 75%: it is a
  /// critical warning."; a diver meets the most serious box first. The same
  /// in a run and in a record.
  ///
  /// WHICH boxes are drawn follows the focus: what is said about the value
  /// of a field that takes input waits until that field loses the focus, so
  /// that no warning shows for a number half typed (rule R3.18 of
  /// docs/step-5/research/uiux.md: "A range check runs when the field loses
  /// focus or the keyboard's "done" key is pressed, not at each
  /// keystroke."); what is said about the cell ([aboutTheCell]) does not
  /// depend on the value being typed and is drawn whether or not the field
  /// has the focus (decision D80 (a); on a device the info of a missing
  /// manufacture date went and came back at each touch, and the list moved
  /// by 333 px at 200%: docs/step-7/trip-release-package-4.md, "WHAT STILL
  /// LOOKS WRONG", 2). When the focus leaves a field whose value raises a
  /// critical warning, that warning appears at the top of the boxes of the
  /// line and what is under it moves down (decision D84: wanted).
  Widget _judgements(RunWorksheetLine line) {
    final inViewOrder = <RunJudgementView>[];
    for (final (i, typed) in line.cells.indexed) {
      if (i >= _sheet.columns.length) continue;
      if (typed case RunWorksheetTyped(:final slot)) {
        if (!_drawsField(line.position, slot)) continue;
        final place = '${line.position.position}:${_sheet.columns[i].columnId}';
        final waits =
            _takesInputHere(line.position, typed) && _focused.contains(place);
        for (final judgement in slot.judgements) {
          if (!waits || aboutTheCell(judgement)) inViewOrder.add(judgement);
        }
      }
    }
    // By level, the most serious first: one pass per level over the order
    // of the view, so the order within a level is the view's (stable).
    final shown = <RunJudgementView>[
      for (final level in WarningLevel.values.reversed)
        for (final judgement in inViewOrder)
          if (_levelOf(judgement) == level) judgement,
      for (final judgement in inViewOrder)
        if (_levelOf(judgement) == null) judgement,
    ];
    return RunJudgements(judgements: shown);
  }

  /// The level at which [judgement] is drawn: a warning at its level, a
  /// warning "at least" its level at that level, and null for a neutral box
  /// (not judged, or waiting for a question).
  static WarningLevel? _levelOf(RunJudgementView judgement) =>
      switch (judgement) {
        RunWarningAt(:final warning) => warning.level,
        RunWarningAtLeast(:final warning) => warning.level,
        RunNotJudged() => null,
      };

  /// Whether the slot [slot] at [position] is drawn through the number
  /// field: a position that holds one cell that takes values, and a slot
  /// with a place to save it, or a part that only shows what is stored (a
  /// closed run, a record: decision D65 (h)).
  bool _drawsField(RunPosition position, RunValueSlot slot) =>
      _takesValues(position) && (slot.target != null || _part.readOnly);

  /// Whether the heading of [column], trimmed, is exactly the symbol of the
  /// unit of its values (the column "%" of the Sidewinder): a line
  /// "heading: value" then draws its value without that symbol, "%: 95.55"
  /// and not "%: 95.55%" (decision D76 (c)).
  bool _headingIsUnit(BuildContext context, RunWorksheetColumn column) {
    final unit = unitSymbol(AppLocalizations.of(context), column.spec.unit);
    return unit != null &&
        WorksheetPart.columnLabel(context, _part, column).trim() == unit;
  }

  /// One cell of the line of [position], in [column]; [inLine] when it is
  /// drawn in a line "heading: value" of the worksheet drawn cell by cell.
  Widget _tableCell(
    BuildContext context,
    RunPosition position,
    RunWorksheetColumn column,
    RunWorksheetCell cell, {
    bool alignEnd = true,
    bool inLine = false,
  }) {
    final texts = AppLocalizations.of(context);
    final name = texts.worksheetCellName(position.position);
    final label = texts.worksheetFieldLabel(
      name,
      WorksheetPart.columnLabel(context, _part, column),
    );
    final style = Theme.of(context).textTheme.bodyLarge;
    // An empty cell draws no text at all (nothing that could read as a 0),
    // and says to a screen reader that it is empty.
    Widget said(String text, String semantics, {Key? key}) => text.isEmpty
        ? Semantics(
            key: key,
            label: semantics,
            child: const SizedBox(width: double.infinity),
          )
        : Text(
            text,
            key: key,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: style,
            semanticsLabel: semantics,
          );
    switch (cell) {
      case RunWorksheetTyped(:final slot, :final atThisRow):
        // A read-only part (a closed run, a record) draws what is stored at
        // a position that holds one cell, with or without a target: a
        // record has none, and its typed readings are shown (decision D65
        // (h)). A run that takes input draws no field where nothing can be
        // saved.
        if (!_drawsField(position, slot)) {
          return said('', texts.worksheetNoField(label));
        }
        final input = !(_part.readOnly || !atThisRow);
        final field = _part.numberField(
          context,
          RunNumberFieldRequest(
            slot: slot,
            spec: column.spec,
            label: label,
            readOnly: !input,
            form: RunNumberFieldForm.bare,
          ),
        );
        if (!input) return field;
        final place = '${position.position}:${column.columnId}';
        return Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (focused) => setState(() {
            if (focused) {
              _focused.add(place);
            } else {
              _focused.remove(place);
            }
          }),
          child: field,
        );
      case RunWorksheetComputed(:final computation):
        return switch (computation) {
          ShownNumber(:final value) => () {
            final mark = phoneDecimalMark(context);
            final shown = numberWithUnit(texts, value, column.spec.unit, mark);
            // In a line whose heading is the symbol of the unit, the value
            // is drawn without it; a screen reader hears it with its unit,
            // once (decision D76 (c)).
            final drawn = inLine && _headingIsUnit(context, column)
                ? partNumber(value, mark)
                : shown;
            return said(
              drawn,
              texts.worksheetValueLabel(label, shown),
              key: Key(
                'worksheetShown:${position.position}:${column.columnId}',
              ),
            );
          }(),
          ComputationNotDone() => said(
            texts.worksheetDash,
            texts.worksheetNotShownLabel(label),
            key: Key('worksheetDash:${position.position}:${column.columnId}'),
          ),
          // A computation that waits for a reading: nothing, never 0 (and a
          // view never gives an exact fraction: RunWorksheetComputed refuses
          // it).
          _ => said(
            '',
            texts.worksheetEmptyLabel(label),
            key: Key('worksheetEmpty:${position.position}:${column.columnId}'),
          ),
        };
      case RunWorksheetPrinted(:final text):
        final printed = text == null
            ? ''
            : decidedText(context, text, _part.run.head.listLanguage);
        return said(printed, texts.worksheetValueLabel(label, printed));
    }
  }

  /// Whether a value can be entered at [position]: exactly one cell, which
  /// takes values.
  static bool _takesValues(RunPosition position) => switch (position) {
    RunCellAtPosition(:final takesNoValue) => takesNoValue == null,
    RunNoCellAtPosition() || RunCellsAtPosition() => false,
  };

  /// The lines under the worksheet, in order: each position that takes no
  /// value, then each computation not done (ONE line per column that waits
  /// for a question; one per column, cell and reason).
  List<String> _linesUnder(AppLocalizations texts) {
    final lines = <String>[];
    for (final line in _sheet.lines) {
      final name = texts.worksheetCellName(line.position.position);
      switch (line.position) {
        case RunNoCellAtPosition():
          lines.add(texts.worksheetNoCell(name));
        case RunCellsAtPosition():
          lines.add(texts.worksheetCellsAtPosition(name));
        case RunCellAtPosition(takesNoValue: WaitsFor(:final question)):
          lines.add(texts.worksheetCellNotDecided(name, question));
        case RunCellAtPosition(takesNoValue: Because()):
          lines.add(texts.worksheetCellTakesNoValue(name));
        case RunCellAtPosition():
          break;
      }
    }
    // ONE line per column that waits for a question: the line names no
    // question (decision D73 (e)).
    final notShown = <String>{};
    for (final (i, column) in _sheet.columns.indexed) {
      final label = WorksheetPart.columnLabel(context, _part, column);
      for (final line in _sheet.lines) {
        if (i >= line.cells.length) continue;
        final cell = line.cells[i];
        if (cell case RunWorksheetComputed(
          computation: ComputationNotDone(:final why),
        )) {
          switch (why) {
            case WaitsFor():
              if (notShown.add(column.columnId)) {
                lines.add(texts.worksheetColumnNotDecided(label));
              }
            case Because(reason: NotJudgedReason.zeroDivisor):
              lines.add(
                texts.worksheetZeroDivisor(
                  label,
                  texts.worksheetCellName(line.position.position),
                ),
              );
            case Because():
              lines.add(
                texts.worksheetNotComputed(
                  label,
                  texts.worksheetCellName(line.position.position),
                ),
              );
          }
        }
      }
    }
    return lines;
  }
}
