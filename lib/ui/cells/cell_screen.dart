import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../common/screen_bar.dart';

/// The screen of a cell: a stub, which the second part of task I writes.
/// The screen of a unit already opens it.
class CellScreen extends StatelessWidget {
  /// The screen of the cell [cellId].
  const CellScreen({super.key, required this.cellId});

  /// The cell.
  final int cellId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ScreenBar(
      title: AppLocalizations.of(context).cellTitle,
      titleKey: const Key('cellTitle'),
    ),
    body: const SafeArea(child: SizedBox.expand()),
  );
}
