import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../common/screen_bar.dart';

/// The creation of a unit: a stub, which task I writes.
class NewUnitScreen extends StatelessWidget {
  /// Creates it.
  const NewUnitScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ScreenBar(
      title: AppLocalizations.of(context).homeAddUnit,
      titleKey: const Key('newUnitTitle'),
    ),
    body: const SafeArea(child: SizedBox.expand()),
  );
}
