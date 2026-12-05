import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The home screen. Empty in milestone M0: later milestones fill it (for
/// example the age warnings of the cells of milestone M4, which
/// REQUIREMENTS.md, "Utility", shows "on the home screen").
///
/// Built with `Scaffold` and `SafeArea` (rule R8.14 of
/// `docs/step-5/research/uiux.md`).
class HomeScreen extends StatelessWidget {
  /// Creates the home screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).applicationName)),
      body: const SafeArea(child: SizedBox.expand()),
    );
  }
}
