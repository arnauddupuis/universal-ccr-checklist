import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/runs_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/warning_level_colours.dart';
import '../../common/decimal_mark.dart';
import '../../common/localized_text.dart';
import '../../common/notice_box.dart';
import '../run_row_parts.dart';
import 'linked_scrolls.dart';
import 'part_texts.dart';

/// The table of a worksheet at a row that fills some of its columns
/// (REQUIREMENTS.md, "Linearity worksheet": "The worksheet needs to be shown
/// at the relevant steps of the checklist: it cannot be filled in one go").
///
/// What it is given: the row and its run ([part]) and the worksheet as it
/// stands ([sheet]): one line per position in the order of the dive
/// computer, each typed cell with its slot, each computed cell as the rules
/// computed and cut it. Only the columns [RunWorksheetColumn.filledHere]
/// take input, through [RunPartContext.numberField].
///
/// What it draws, and nothing else:
/// - one line per position, in the order of the view (the order of the
///   dive computer), headed by the name of its cell, and the columns with
///   their labels and units from the view;
/// - a typed cell through the ONE number field of the application: with
///   input only when the row of this view fills its column
///   ([RunWorksheetTyped.atThisRow]) and the run takes input, read-only
///   otherwise; the field draws the stored value and every judgement of its
///   slot (decision D61 (f)): the warnings of the line are drawn where the
///   view places them;
/// - a computed cell as the view gives it: a [ShownNumber] as it is, with
///   the decimal mark of the phone's region and its unit; a
///   [ComputationMissing] as an EMPTY cell, never 0; a [ComputationNotDone]
///   as a dash, and ONE line under the table per column and question, or
///   per column, cell and reason;
/// - a position that does not hold exactly one cell, or whose cell takes no
///   value, as a neutral line, with no field;
/// - the application texts of the worksheet ([RunWorksheetView.shows]: TX10
///   and TX11 on the Sidewinder), from the run's frozen copy, under the
///   table, in the colours of an info (text TX10 of
///   docs/content/app-texts.md, "Shown": "a small line below the table, in
///   blue").
///
/// The first column stays in view when the table is wider than the screen
/// (rule R7.3 of docs/step-5/research/uiux.md): the other columns scroll
/// sideways together, and no text is shrunk.
class WorksheetPart extends StatefulWidget {
  /// The table of [sheet], in the row of [part].
  const WorksheetPart({super.key, required this.part, required this.sheet});

  /// The row, its run, the saves and the number field.
  final RunPartContext part;

  /// The worksheet.
  final RunWorksheetView sheet;

  /// The width of the column of the cells, at the default text size; it
  /// grows with the size of the text.
  static const double cellColumnWidth = 56;

  /// The width of a column of values, at the default text size; it grows
  /// with the size of the text.
  static const double valueColumnWidth = 72;

  @override
  State<WorksheetPart> createState() => _WorksheetPartState();
}

class _WorksheetPartState extends State<WorksheetPart> {
  final LinkedScrolls _scrolls = LinkedScrolls();

  @override
  void dispose() {
    _scrolls.dispose();
    super.dispose();
  }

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
          LayoutBuilder(builder: _table),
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

  /// The table: the header, then one line per position.
  Widget _table(BuildContext context, BoxConstraints constraints) {
    final scaler = MediaQuery.textScalerOf(context);
    final columns = _sheet.columns;
    var first = scaler.scale(WorksheetPart.cellColumnWidth);
    var other = scaler.scale(WorksheetPart.valueColumnWidth);
    final natural = first + other * columns.length;
    if (constraints.hasBoundedWidth && natural < constraints.maxWidth) {
      final grow = constraints.maxWidth / natural;
      first *= grow;
      other *= grow;
    }
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _line(
          key: const Key('worksheetHeader'),
          first: first,
          other: other,
          head: Text(
            texts.worksheetCellHeader,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          cells: [for (final c in columns) _heading(context, c)],
        ),
        for (final line in _sheet.lines)
          _line(
            key: Key('worksheetLine:${line.position.position}'),
            first: first,
            other: other,
            head: Text(
              texts.worksheetCellName(line.position.position),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            cells: [
              for (final (i, cell) in line.cells.indexed)
                if (i < columns.length)
                  _cell(context, line.position, columns[i], cell),
            ],
          ),
      ],
    );
  }

  /// One line: [head] stays in view, [cells] scroll sideways with the cells
  /// of every other line.
  Widget _line({
    required Key key,
    required double first,
    required double other,
    required Widget head,
    required List<Widget> cells,
  }) {
    final border = BorderSide(color: Theme.of(context).colorScheme.outline);
    // Each line, its head and each of its cells is a node of its own, read
    // in the order drawn: the cell first, then its columns (rule R7.4 of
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
            SizedBox(
              width: first,
              child: Semantics(
                container: true,
                child: Padding(padding: const EdgeInsets.all(4), child: head),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                controller: _scrolls.add(key),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final cell in cells)
                      Semantics(
                        container: true,
                        child: SizedBox(
                          width: other,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: cell,
                          ),
                        ),
                      ),
                  ],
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
    final label = _label(context, column);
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

  /// The label of [column], as the view gives it.
  String _label(BuildContext context, RunWorksheetColumn column) {
    final texts = AppLocalizations.of(context);
    return switch (column.label) {
      Known(value: final LocalizedText text) => inLanguage(
        context,
        text,
        _part.run.head.listLanguage,
      ),
      Known() => '',
      Undecided(:final question) => texts.worksheetTextNotDecided(question),
    };
  }

  /// One cell of the line of [position], in [column].
  Widget _cell(
    BuildContext context,
    RunPosition position,
    RunWorksheetColumn column,
    RunWorksheetCell cell,
  ) {
    final texts = AppLocalizations.of(context);
    final name = texts.worksheetCellName(position.position);
    final label = texts.worksheetFieldLabel(name, _label(context, column));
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
            textAlign: TextAlign.end,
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
        if (!_takesValues(position) ||
            (slot.target == null && !_part.readOnly)) {
          return said('', texts.worksheetNoField(label));
        }
        return _part.numberField(
          context,
          RunNumberFieldRequest(
            slot: slot,
            spec: column.spec,
            label: label,
            readOnly: _part.readOnly || !atThisRow,
          ),
        );
      case RunWorksheetComputed(:final computation):
        return switch (computation) {
          ShownNumber(:final value) => () {
            final shown = numberWithUnit(
              texts,
              value,
              column.spec.unit,
              phoneDecimalMark(context),
            );
            return said(
              shown,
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

  /// The lines under the table, in order: each position that takes no
  /// value, then each computation not done (ONE line per column and
  /// question; one per column, cell and reason).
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
    final questions = <(String, String)>{};
    for (final (i, column) in _sheet.columns.indexed) {
      final label = _label(context, column);
      for (final line in _sheet.lines) {
        if (i >= line.cells.length) continue;
        final cell = line.cells[i];
        if (cell case RunWorksheetComputed(
          computation: ComputationNotDone(:final why),
        )) {
          switch (why) {
            case WaitsFor(:final question):
              if (questions.add((column.columnId, question))) {
                lines.add(texts.worksheetColumnNotDecided(label, question));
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
