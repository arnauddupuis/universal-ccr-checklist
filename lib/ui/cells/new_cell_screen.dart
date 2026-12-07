import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../common/screen_bar.dart';

/// The form of a new cell: a stub, which the second part of task I writes.
/// The screen of a unit already opens it.
class NewCellScreen extends StatelessWidget {
  /// A new cell at [position] of the unit [unitId].
  const NewCellScreen({
    super.key,
    required this.unitId,
    required this.position,
  });

  /// The unit.
  final int unitId;

  /// The position, from 1.
  final int position;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ScreenBar(
      title: AppLocalizations.of(context).cellNewTitle,
      titleKey: const Key('cellNewTitle'),
    ),
    body: const SafeArea(child: SizedBox.expand()),
  );
}
