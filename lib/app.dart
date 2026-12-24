// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/dates/app_day.dart';
import 'core/log/app_log.dart';
import 'data/settings/settings_repository.dart';
import 'data/settings/settings_store.dart';
import 'data/settings/shell_settings.dart';
import 'l10n/app_localizations.dart';
import 'navigation/app_navigation.dart';
import 'navigation/run_openings.dart';
import 'startup/application_data.dart';
import 'theme/app_theme.dart';
import 'ui/common/cell_reminders.dart';
import 'ui/common/cell_reminders_runner.dart';
import 'ui/common/diver_deletions.dart';
import 'ui/common/reminder_permission_asks.dart';
import 'ui/common/timer_alerts.dart';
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
/// `MaterialApp` are, in this order:
///
/// - the [AppLog];
/// - the [SettingsRepository] over the [SettingsStore] given here, the
///   [ShellSettings] over it, and the [DisclaimerViewModel];
/// - the [ApplicationData] given here (what the application ships), and the
///   same data as [DiverData] (the units and the cells, the settings of the
///   diver, the editor of the levels): the screens reach the diver's data
///   through these repositories only, never through the layer (decisions
///   D43 (p) and (ag));
/// - the [AppDay], the day of today for every screen (decision D43 (k)),
///   on the [clock] given here or the clock of the phone;
/// - the [AppNavigator], whose key the navigator takes, for the code that
///   opens a screen without a `BuildContext` below the navigator (wave 4:
///   the touch on a notification);
/// - the [DiverDeletions], the one way the screens delete a unit or a cell
///   (decision D45 (o)): the [deletions] given here, which the start-up
///   always gives (they go through the scheduler of the cell reminders,
///   decisions D53 (d), D55 (c)); without them, as in the widget tests,
///   straight to the repository, built here and nowhere else (decisions
///   D53 (c), D59 (b)). This file imports nothing of `lib/reminders`;
/// - the [CellReminders], the reminders of the age of the cells as the
///   screens reach them (decision D55 (a)): the [reminders] given here,
///   which the start-up always gives; without them, as in the widget
///   tests, [NoCellReminders];
/// - the [ReminderPermissionAsks], what the diver said about that
///   permission during this run ("Not now", an ask that left it not
///   permitted), in memory only (decisions D62 (d), D78 (b));
/// - the [TimerAlerts], the alerts of the phone at the end of a timer, and
///   the [TimerAlertTouches], the touches on them (decision D62 (e)): the
///   [timerAlerts] and [timerAlertTouches] given here, which the start-up
///   always gives; without them, as in the widget tests, [NoTimerAlerts]
///   and [NoTimerAlertTouches];
/// - the [HomeViewModel], created at once, so that the data is opened while
///   the disclaimer is shown; the disclaimer never waits for it.
///
/// Screens read them with `context.read` or listen with `context.watch`,
/// and own no state. The view model of any other screen is created by the
/// route of that screen and disposed with it. No screen judges by itself
/// (decision D44 (g)): the repositories give the judgements.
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
/// disclaimer is accepted. Above the gate, the [CellRemindersRunner] runs
/// the passes of the reminders in the language shown, also before
/// "Accept": a reminder is not a screen (decision D59 (c)).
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
  ///
  /// [data] must also be the [DiverData] of the application: the
  /// `DatabaseApplicationData` of the start is, and so is every fixture of
  /// the tests.
  const UniversalCcrChecklistApp({
    super.key,
    required this.settings,
    required this.data,
    required this.log,
    this.locale,
    this.clock,
    this.settingsReadTimeLimit = defaultSettingsReadTimeLimit,
    this.deletions,
    this.reminders,
    this.timerAlerts,
    this.timerAlertTouches,
  }) : assert(data is DiverData, 'the data must also be the DiverData');

  /// Where the settings of the shell are kept.
  final SettingsStore settings;

  /// The data of the application: what it ships, and the diver's data.
  final ApplicationData data;

  /// The log of the application.
  final AppLog log;

  /// A language forced by a test, which wins over the language chosen in
  /// the settings; null to follow the settings. `lib/main.dart` never gives
  /// it (decision D43 (c)).
  final Locale? locale;

  /// The clock of the day of the screens ([AppDay]), or null for the clock
  /// of the phone. `lib/main.dart` never gives it; tests do.
  final DateTime Function()? clock;

  /// How long a read of the settings may take before it counts as failed.
  final Duration settingsReadTimeLimit;

  /// The deletions of the application, through the scheduler of the cell
  /// reminders: `startApplication` always gives them (decision D55 (c));
  /// null in the widget tests, which then delete straight through the
  /// repository (decision D59 (b)).
  final DiverDeletions? deletions;

  /// The reminders of the age of the cells: `startApplication` always gives
  /// them; null in the widget tests, which then get [NoCellReminders]
  /// (decision D59 (b)).
  final CellReminders? reminders;

  /// The alerts of the phone at the end of a timer: `startApplication`
  /// always gives them (over the one notifications of the process, decision
  /// D62 (e)); null in the widget tests, which then get [NoTimerAlerts].
  final TimerAlerts? timerAlerts;

  /// The touches on those alerts: `startApplication` always gives them (the
  /// same object as [timerAlerts]); null in the widget tests, which then get
  /// [NoTimerAlertTouches].
  final TimerAlertTouches? timerAlertTouches;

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
        Provider<DiverData>.value(value: data as DiverData),
        ChangeNotifierProvider<AppDay>(
          create: (_) => AppDay(now: clock ?? DateTime.now)..start(),
        ),
        Provider<AppNavigator>(create: (_) => AppNavigator()),
        Provider<DiverDeletions>(
          create: (context) =>
              deletions ?? RepositoryDeletions(context.read<DiverData>()),
        ),
        Provider<CellReminders>.value(
          value: reminders ?? const NoCellReminders(),
        ),
        ChangeNotifierProvider<ReminderPermissionAsks>(
          create: (_) => ReminderPermissionAsks(),
        ),
        Provider<TimerAlerts>(create: (_) => timerAlerts ?? NoTimerAlerts()),
        Provider<TimerAlertTouches>.value(
          value: timerAlertTouches ?? const NoTimerAlertTouches(),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          lazy: false,
          create: (context) {
            final model = HomeViewModel(
              diver: context.read<DiverData>(),
              data: data,
              day: context.read<AppDay>(),
              log: log,
            );
            unawaited(model.start());
            return model;
          },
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
          navigatorKey: context.read<AppNavigator>().key,
          onGenerateRoute: AppNavigation.onGenerateRoute,
          onUnknownRoute: AppNavigation.onUnknownRoute,
          onGenerateInitialRoutes: AppNavigation.onGenerateInitialRoutes,
          // The navigator is never null here: the routes are given above.
          builder: (context, navigator) => CellRemindersRunner(
            child: RunAlertTouchesRunner(
              child: DisclaimerGate(child: navigator!),
            ),
          ),
        ),
      ),
    );
  }
}
