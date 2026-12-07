import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../common/screen_bar.dart';

/// The settings screen: a stub, which task H writes (the settings of the
/// diver and of the shell, the editor of the levels).
class SettingsScreen extends StatelessWidget {
  /// Creates it.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: ScreenBar(
      title: AppLocalizations.of(context).settingsTitle,
      titleKey: const Key('settingsTitle'),
    ),
    body: const SafeArea(child: SizedBox.expand()),
  );
}
