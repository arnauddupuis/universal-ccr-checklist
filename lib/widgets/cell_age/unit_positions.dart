import 'package:material_ui/material_ui.dart';

import '../../data/format/format_values.dart';
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/common/localized_text.dart';
import 'cell_age_warnings.dart';

/// The cells of a unit by position, judged on the day asked, as the home
/// screen shows them under each unit and the screen of a unit shows them
/// (decision D44 (x)): for each position in order, a neutral line when no
/// cell is entered at it (decision D44 (f)); for each cell that has
/// something to show, the line of its position and its type, then its
/// warnings ([CellAgeWarnings], [CellAgeMode.home]: no level left open by a
/// draft sheet). A cell with nothing to show draws nothing, not even its
/// line.
///
/// For a screen reader, [lines] gives what it reads, in the order it is
/// drawn: each position, then the warnings of ITS cell, each starting with
/// the word of its level (rules R3.20, R3.21 of
/// docs/step-5/research/uiux.md; decision D51 (f)), built from the same
/// texts as the lines drawn. The card of a unit on the home screen, one
/// target, gives them as its one label. Drawn on its own (the screen of a
/// unit), each line and each box is a node of its own, in the same order.
///
/// The screen of a unit (task I) gives the positions of
/// `UnitDetail.today`: `UnitPositions(positions: detail.today.positions)`.
class UnitPositions extends StatelessWidget {
  /// The cells of [positions], as `UnitToday.positions` gives them.
  const UnitPositions({super.key, required this.positions});

  /// Each position of the unit, in order.
  final List<PositionToday> positions;

  /// What a screen reader reads of [positions], in the order they are
  /// drawn: the line of each position with no cell, the line of each cell
  /// that has something to show followed by the text of each of its boxes.
  static List<String> lines(
    BuildContext context,
    List<PositionToday> positions,
  ) {
    final texts = AppLocalizations.of(context);
    return [
      for (final position in positions)
        for (final part in _parts(context, texts, position))
          ...switch (part) {
            _Line(:final text) => [text],
            _Warnings(:final warnings) => warnings.lines(texts),
          },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final position in positions)
          for (final part in _parts(context, texts, position))
            switch (part) {
              _Line(:final key, :final text, :final cell) => Padding(
                key: key,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  text,
                  style: cell
                      ? theme.textTheme.titleSmall
                      : theme.textTheme.bodyLarge,
                ),
              ),
              _Warnings(:final warnings) => warnings,
            },
      ],
    );
  }

  /// What [position] shows, in order.
  static List<_Part> _parts(
    BuildContext context,
    AppLocalizations texts,
    PositionToday position,
  ) {
    if (position.cells.isEmpty) {
      return [
        _Line(
          ValueKey('notEntered:${position.position}'),
          texts.homeCellNotEntered(position.position),
          cell: false,
        ),
      ];
    }
    return [
      for (final cell in position.cells)
        if (CellAgeWarnings.showsAnything(cell.age, CellAgeMode.home)) ...[
          _Line(
            ValueKey('cell:${cell.cell.id}'),
            texts.homeCellLine(
              position.position,
              _typeName(context, texts, cell.cell),
            ),
            cell: true,
          ),
          _Warnings(
            CellAgeWarnings(
              age: cell.age,
              dates: cell.dates,
              mode: CellAgeMode.home,
              kind: cell.cell.kind,
            ),
          ),
        ],
    ];
  }

  static String _typeName(
    BuildContext context,
    AppLocalizations texts,
    CellView cell,
  ) => switch (cell.typeName) {
    null => texts.homeCellTypeNotShipped,
    Known(:final value) => inLanguage(context, value, null),
    Undecided() => texts.homeNameNotDecided,
  };
}

/// One part of what a position shows.
sealed class _Part {
  const _Part();
}

/// A line: of a position with no cell, or of a cell.
final class _Line extends _Part {
  const _Line(this.key, this.text, {required this.cell});

  final Key key;
  final String text;
  final bool cell;
}

/// The warnings of a cell.
final class _Warnings extends _Part {
  const _Warnings(this.warnings);

  final CellAgeWarnings warnings;
}
