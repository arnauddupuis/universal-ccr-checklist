import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/log/app_log.dart';
import 'data/settings/settings_repository.dart';
import 'data/settings/settings_store.dart';
import 'data/settings/shell_settings.dart';
import 'l10n/app_localizations.dart';
import 'navigation/app_navigation.dart';
import 'startup/application_data.dart';
import 'theme/app_theme.dart';
import 'ui/disclaimer/disclaimer_gate.dart';
import 'ui/disclaimer/disclaimer_view_model.dart';
import 'ui/home/home_view_model.dart';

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

/// Root of the application: the wiring of its dependencies, its themes, its
/// languages and its navigation.
///
/// Dependencies are wired with provider, as the plan says ("Technical
/// choices", row "Architecture": views, view models, repositories). Above
/// `MaterialApp` are the [AppLog], the [SettingsRepository] over the
/// [SettingsStore] given here, the [ShellSettings] over it, the
/// [DisclaimerViewModel], the
/// [ApplicationData] given here, the [CellRulesData] when it gives one, and
/// the [HomeViewModel] over it; screens
/// read them with `context.read` or listen with `context.watch`, and own no
/// state. The [HomeViewModel] is created at once, so that the data is opened
/// while the disclaimer is shown; the disclaimer never waits for it.
/// To add a repository or a view model shared by several screens, add a
/// provider to the list in [build].
///
/// The themes are the four of `lib/theme`. The theme and the language are
/// those of the [ShellSettings]: the phone's by default, or the ones the
/// diver chose (decision D40 (m)); a change applies at once. In every
/// choice the high contrast versions follow the phone. The first frame
/// shows nothing of the application until they are read: the cover of the
/// [DisclaimerGate] waits for them, within the same time limit as the
/// disclaimer (decision D43 (b)). Nothing is written at start.
///
/// The [DisclaimerGate] is the `builder` of `MaterialApp`, above the
/// navigator, so that nothing the navigator shows can be seen before the
/// disclaimer is accepted.
class UniversalCcrChecklistApp extends StatelessWidget {
  /// Creates the application on [settings], logging to [log], in [locale]
  /// if given, else in the language the diver chose in the settings, else
  /// in the language of the device; a language the
  /// application does not have falls back to English. REQUIREMENTS.md,
  /// "Languages": "English by default"; "The application follows the
  /// language of the phone." The fall back to English is Arnaud's answer to
  /// question U12 of `docs/step-7/questions-for-arnaud.md`: "Yes, English is
  /// the default."
  ///
  /// A read of [settings] at start that takes longer than
  /// [settingsReadTimeLimit] counts as failed (see `SettingsRepository`).
  ///
  /// Building it again on the same [settings] is a new start of the
  /// application, as far as the settings go; a test does so by pumping
  /// another widget first, or by giving a new [key].
  const UniversalCcrChecklistApp({
    super.key,
    required this.settings,
    required this.data,
    required this.log,
    this.locale,
    this.settingsReadTimeLimit = defaultSettingsReadTimeLimit,
  });

  /// Where the settings of the shell are kept.
  final SettingsStore settings;

  /// The data of the application: the database and what it ships.
  final ApplicationData data;

  /// The log of the application.
  final AppLog log;

  /// A language forced by a test, which wins over the language chosen in
  /// the settings; null to follow the settings. `lib/main.dart` never gives
  /// it (decision D43 (c)).
  final Locale? locale;

  /// How long a read of the settings may take before it counts as failed.
  final Duration settingsReadTimeLimit;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppLog>.value(value: log),
        Provider<SettingsRepository>(
          create: (_) => SettingsRepository(
            store: settings,
            log: log,
            readTimeLimit: settingsReadTimeLimit,
          ),
        ),
        ChangeNotifierProvider<ShellSettings>(
          create: (context) =>
              ShellSettings(settings: context.read<SettingsRepository>())
                ..load(),
        ),
        ChangeNotifierProvider<DisclaimerViewModel>(
          create: (context) =>
              DisclaimerViewModel(settings: context.read<SettingsRepository>())
                ..load(),
        ),
        Provider<ApplicationData>.value(value: data),
        // What the rules read outside a run (the cell types file as it
        // judges now: docs/step-7/rules.md, 2.9), when the data gives it:
        // the data of the application does; a fake of a test may not.
        if (data case final CellRulesData rules)
          Provider<CellRulesData>.value(value: rules),
        ChangeNotifierProvider<HomeViewModel>(
          lazy: false,
          create: (_) => HomeViewModel(data: data, log: log)..load(),
        ),
      ],
      // Built again when the theme or the language changes, and only then.
      child: Builder(
        builder: (context) => MaterialApp(
          onGenerateTitle: (context) =>
              AppLocalizations.of(context).applicationName,
          theme: AppThemes.light,
          darkTheme: AppThemes.dark,
          highContrastTheme: AppThemes.lightHighContrast,
          highContrastDarkTheme: AppThemes.darkHighContrast,
          themeMode: context.select<ShellSettings, ThemeMode>(
            (shell) => shell.themeMode,
          ),
          // Null follows the phone: MaterialApp then follows a change of the
          // phone's language while the application runs.
          locale:
              locale ??
              context.select<ShellSettings, Locale?>((shell) => shell.locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: applicationLocalizationsDelegates,
          onGenerateRoute: AppNavigation.onGenerateRoute,
          onGenerateInitialRoutes: AppNavigation.onGenerateInitialRoutes,
          // The navigator is never null here: the routes are given above.
          builder: (context, navigator) => DisclaimerGate(child: navigator!),
        ),
      ),
    );
  }
}
