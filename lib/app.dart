import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';

/// The name of the application (REQUIREMENTS.md, "Name").
const String applicationName = 'Universal CCR Checklist';

/// The delegates of the application: its own texts, then those of material_ui.
///
/// Built by hand on purpose. In Flutter 3.50 the list that gen-l10n generates
/// (`AppLocalizations.localizationsDelegates`) holds the deprecated delegates
/// of flutter_localizations, and every language other than English fails at
/// run time with material_ui (docs/step-5/research/build-test.md, section 2.1).
const List<LocalizationsDelegate<dynamic>> applicationLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

/// Root of the application. Milestone M0 replaces this empty shell.
class UniversalCcrChecklistApp extends StatelessWidget {
  /// Creates the application, in [locale] if given, else in the language of
  /// the device; a language the application does not have falls back to
  /// English.
  const UniversalCcrChecklistApp({super.key, this.locale});

  /// The language chosen by the user, or null to follow the device.
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) =>
          AppLocalizations.of(context).applicationName,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: applicationLocalizationsDelegates,
      home: const _Shell(),
    );
  }
}

/// The empty home screen of the shell.
class _Shell extends StatelessWidget {
  const _Shell();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).applicationName)),
    );
  }
}
