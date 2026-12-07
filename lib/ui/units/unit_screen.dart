import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../common/screen_bar.dart';

/// The screen of a unit: a stub, which task I writes.
class UnitScreen extends StatelessWidget {
  /// The screen of the unit [unitId].
  const UnitScreen({super.key, required this.unitId});

  /// The unit.
  final int unitId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ScreenBar(
      title: AppLocalizations.of(context).unitTitle,
      titleKey: const Key('unitTitle'),
    ),
    body: const SafeArea(child: SizedBox.expand()),
  );
}
