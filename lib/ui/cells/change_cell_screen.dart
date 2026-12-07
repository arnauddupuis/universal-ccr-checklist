import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../common/screen_bar.dart';

/// The change of the cell at a position of a unit: a stub, which the second
/// part of task I writes. The screen of a unit already opens it.
class ChangeCellScreen extends StatelessWidget {
  /// The change of the cell at [position] of the unit [unitId].
  const ChangeCellScreen({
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
      title: AppLocalizations.of(context).cellChange,
      titleKey: const Key('cellChangeTitle'),
    ),
    body: const SafeArea(child: SizedBox.expand()),
  );
}
