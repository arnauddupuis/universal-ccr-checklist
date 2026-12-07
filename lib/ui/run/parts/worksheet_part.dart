import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/runs_repository.dart';
import '../run_row_parts.dart';

/// The table of a worksheet at a row that fills some of its columns
/// (REQUIREMENTS.md, "Linearity worksheet"). Task P draws it; until then it
/// draws nothing, and no [RunRowParts] builds it.
///
/// What it is given: the row and its run ([part]) and the worksheet as it
/// stands ([sheet]): one line per position in the order of the dive
/// computer, each typed cell with its slot, each computed cell as the rules
/// computed and cut it. Only the columns [RunWorksheetColumn.filledHere]
/// take input, through [RunPartContext.numberField].
class WorksheetPart extends StatelessWidget {
  /// The table of [sheet], in the row of [part].
  const WorksheetPart({super.key, required this.part, required this.sheet});

  /// The row, its run, the saves and the number field.
  final RunPartContext part;

  /// The worksheet.
  final RunWorksheetView sheet;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
