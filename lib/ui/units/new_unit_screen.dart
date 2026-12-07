import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The creation of a unit: a stub, which task I writes.
class NewUnitScreen extends StatelessWidget {
  /// Creates it.
  const NewUnitScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        AppLocalizations.of(context).homeAddUnit,
        key: const Key('newUnitTitle'),
      ),
    ),
    body: const SafeArea(child: SizedBox.expand()),
  );
}
