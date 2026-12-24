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

import 'package:material_ui/material_ui.dart';

import '../../data/format/format_values.dart';
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/common/localized_text.dart';
import 'cell_age_warnings.dart';
import 'unit_cell_notices.dart';

/// The cells of a unit by position, judged on the day asked, as the home
/// screen shows them under each unit and the screen of a unit shows them
/// (decision D44 (x)): for each position in order, a neutral line when no
/// cell is entered at it (decision D44 (f)); for each cell that has
/// something to show, the line of its position and its type, then its
/// warnings ([CellAgeWarnings], [CellAgeMode.home]: no level left open by a
/// draft sheet), then the warning of a solid state sensor on a model that
/// does not officially support them ([SolidStateWarning]; Arnaud's answer
/// R9). A cell with nothing to show draws nothing, not even its line.
///
/// Given all the positions of a unit that is not archived ([wholeUnit]),
/// with NONE of its cells entered, it draws ONE critical warning
/// ([CellsNotEnteredWarning]; Arnaud's answer R10) in place of the neutral
/// lines of its positions. A unit with SOME of its positions entered keeps
/// the neutral line of each empty one: its level is follow-up FU3, and
/// nothing changes for it in this round (decision D117 (b), T2).
///
/// For a screen reader, [lines] gives what it reads, in the order it is
/// drawn: each position, then the warnings of ITS cell, each starting with
/// the word of its level (rules R3.20, R3.21 of
/// docs/step-5/research/uiux.md; decision D51 (f)), built from the same
/// texts as the lines drawn. The card of a unit on the home screen, one
/// target, gives them as its one label. Drawn on its own (the screen of a
/// unit), each line and each box is a node of its own, in the same order.
///
/// The screen of a unit draws one position at a time
/// (`UnitPositions(positions: [position], unit: unit, wholeUnit: false)`)
/// and its own warning of a unit with none of its cells entered.
class UnitPositions extends StatelessWidget {
  /// The cells of [positions] of [unit], as `UnitToday.positions` gives
  /// them; [wholeUnit] when they are every position of the unit.
  const UnitPositions({
    super.key,
    required this.positions,
    required this.unit,
    this.wholeUnit = true,
  });

  /// Each position of the unit, in order.
  final List<PositionToday> positions;

  /// The unit: its model says whether a solid state sensor warns, and an
  /// archived unit gets no warning of its cells not entered.
  final UnitSummary unit;

  /// Whether [positions] are every position of [unit]: only then is a unit
  /// with none of its cells entered told.
  final bool wholeUnit;

  /// What a screen reader reads of [positions] of [unit], in the order they
  /// are drawn: the line of each position with no cell (or the one warning
  /// of a unit with none of its cells entered), the line of each cell that
  /// has something to show followed by the text of each of its boxes.
  static List<String> lines(
    BuildContext context,
    List<PositionToday> positions,
    UnitSummary unit, {
    bool wholeUnit = true,
  }) {
    final texts = AppLocalizations.of(context);
    return [
      for (final part in _all(context, texts, positions, unit, wholeUnit))
        ...switch (part) {
          _Line(:final text) => [text],
          _Warnings(:final warnings) => warnings.lines(texts),
          _SolidState() => [solidStateWarningText(texts)],
          _NoneEntered() => [cellsNotEnteredText(texts)],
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
        for (final part in _all(context, texts, positions, unit, wholeUnit))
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
            _SolidState(:final key) => SolidStateWarning(key: key),
            _NoneEntered() => const CellsNotEnteredWarning(
              key: Key('cellsNotEntered'),
            ),
          },
      ],
    );
  }

  /// Whether the warning of a unit with none of its cells entered stands in
  /// place of the lines of [positions] of [unit]: every position given, a
  /// unit that is not archived (no cell is entered on an archived unit,
  /// decision D44 (w)), and no cell entered at any.
  static bool showsNoneEntered(
    List<PositionToday> positions,
    UnitSummary unit, {
    bool wholeUnit = true,
  }) => wholeUnit && !unit.archived && noCellEntered(positions);

  /// What [positions] show, in order.
  static List<_Part> _all(
    BuildContext context,
    AppLocalizations texts,
    List<PositionToday> positions,
    UnitSummary unit,
    bool wholeUnit,
  ) => showsNoneEntered(positions, unit, wholeUnit: wholeUnit)
      ? const [_NoneEntered()]
      : [
          for (final position in positions)
            ..._parts(context, texts, position, unit),
        ];

  /// What [position] shows, in order.
  static List<_Part> _parts(
    BuildContext context,
    AppLocalizations texts,
    PositionToday position,
    UnitSummary unit,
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
        if (_showsAnything(cell, unit)) ...[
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
          if (solidStateSensorWarns(cell.cell.kind, unit))
            _SolidState(ValueKey('solidState:${cell.cell.id}')),
        ],
    ];
  }

  static bool _showsAnything(CellToday cell, UnitSummary unit) =>
      CellAgeWarnings.showsAnything(cell.age, CellAgeMode.home) ||
      solidStateSensorWarns(cell.cell.kind, unit);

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

/// The warnings of the age of a cell.
final class _Warnings extends _Part {
  const _Warnings(this.warnings);

  final CellAgeWarnings warnings;
}

/// The warning of a solid state sensor on a model that does not officially
/// support them.
final class _SolidState extends _Part {
  const _SolidState(this.key);

  final Key key;
}

/// The one warning of a unit with none of its cells entered.
final class _NoneEntered extends _Part {
  const _NoneEntered();
}
