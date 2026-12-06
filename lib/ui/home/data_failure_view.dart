import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Stands in place of the home screen when the data of the application
/// could not be opened, upgraded or seeded. The database file was left as it
/// was: nothing was deleted, renamed or created again
/// (docs/step-7/seeding.md, "When the data cannot be opened"). Its texts are
/// drafts.
class DataFailureView extends StatelessWidget {
  /// Creates it.
  const DataFailureView({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                texts.dataFailureTitle,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              texts.dataFailureText,
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
