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

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../data/format/format_values.dart';
import '../../data/repositories/diver_settings_repository.dart';
import '../../data/settings/redo_offer_setting.dart';
import '../../data/settings/settings_repository.dart';
import '../../data/settings/shell_choices.dart';
import '../../data/settings/shell_settings.dart';
import '../../data/settings/timer_end_choice.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/app_navigation.dart';
import '../../navigation/routes/settings_routes.dart';
import '../../navigation/routes/units_routes.dart';
import '../../rules/general_rules.dart' show RuleUsable;
import '../../rules/redo_offer.dart'
    show RedoDelay, readRedoOfferDelay, readRedoOfferLargestHours;
import '../../startup/application_data.dart';
import '../../theme/field_sizes.dart';
import '../../theme/warning_level_colours.dart';
import '../common/cell_reminders.dart';
import '../common/decimal_mark.dart';
import '../common/localized_text.dart';
import '../common/notice_box.dart';
import '../common/reading_view_model.dart';
import '../common/refusal_texts.dart';
import '../common/reminder_permission_asks.dart';
import '../common/screen_bar.dart';
import '../common/timer_alerts.dart';
import '../common/translation_notice.dart';
import '../common/write_outcome.dart';
import '../run/redo_offer_box.dart' show RedoOfferBox;
import 'phone_settings_view_model.dart';
import 'settings_view_model.dart';

/// The settings with their view models, as the route builds them.
Widget settingsRoute() => MultiProvider(
  providers: [
    ChangeNotifierProvider<SettingsViewModel>(
      create: (context) {
        final model = SettingsViewModel(
          diver: context.read<DiverData>(),
          day: context.read<AppDay>(),
          log: context.read<AppLog>(),
        );
        unawaited(model.start());
        return model;
      },
    ),
    ChangeNotifierProvider<PhoneSettingsViewModel>(
      create: (context) {
        final model = PhoneSettingsViewModel(
          settings: context.read<SettingsRepository>(),
          // The alerts of the start-up follow the choice; the others (the
          // widget tests) are asked nothing.
          alerts: switch (context.read<TimerAlerts>()) {
            final TimerEndChoiceFollower alerts => alerts,
            _ => null,
          },
          defaultDelay: switch (context.read<ApplicationData>()) {
            final CellRulesData data => () => _defaultRedoDelay(data),
            _ => null,
          },
          largestHours: switch (context.read<ApplicationData>()) {
            final CellRulesData data => () => _largestRedoHours(data),
            _ => null,
          },
        );
        unawaited(model.load());
        return model;
      },
    ),
  ],
  child: const SettingsScreen(),
);

/// The delay of the general rule GR3 of the cell types file as it applies
/// now (the file the next run freezes), or null when it cannot be read: the
/// default of the offer to redo the positive check, named on the screen.
Future<RedoDelay?> _defaultRedoDelay(CellRulesData data) async {
  final file = await (await data.currentCellTypes()).asTheyApplyNow();
  return switch (readRedoOfferDelay(file)) {
    RuleUsable(:final value) => value,
    _ => null,
  };
}

/// The largest delay a diver may set for the offer to redo the positive
/// check, in whole hours: the general rule GR14 of the cell types file as it
/// applies now (the same file as [_defaultRedoDelay]), or null when it
/// cannot be read: then no numbered delay is offered.
Future<int?> _largestRedoHours(CellRulesData data) async {
  final file = await (await data.currentCellTypes()).asTheyApplyNow();
  return switch (readRedoOfferLargestHours(file)) {
    RuleUsable(:final value) => value,
    _ => null,
  };
}

/// The settings (REQUIREMENTS.md, line 165: "Settings with the user's name,
/// its owned CCR units and default one (if only one unit is owned it is the
/// default one), the possibility to select dark/light/system mode, the units
/// (Metric / Imperial) and the language."), in the order of that sentence,
/// then the levels of the cell types and the reminders (decision D44 (q)),
/// then what the phone does at the end of a timer and the delay of the
/// offer to redo the positive check (decision D117 (b)), beside the row of
/// the notification settings of Android of the reminders, which stays; last,
/// the row that opens the About screen of the application (question U11).
///
/// Two stores, one screen (decision D40 (b)): the name, the units, the
/// default unit and Metric or Imperial are in the database
/// ([SettingsViewModel]); the theme and the language are the shell's
/// ([ShellSettings]), drawn at once and always usable, also while the
/// database is read or when it cannot be opened (decision D45 (b)). Every
/// change is saved at once (rule R3.24), with no dialog; the screen writes
/// nothing when it opens, and asks the phone for the permission of the
/// notifications only from a touch of the diver on its button (decision
/// D78 (c)).
class SettingsScreen extends StatelessWidget {
  /// Creates it.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<SettingsViewModel>();
    final state = model.state;
    final data = state is ScreenReady<SettingsData> ? state.data : null;
    return Scaffold(
      appBar: ScreenBar(
        title: texts.settingsTitle,
        titleKey: const Key('settingsTitle'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (data == null)
              _DiverDataState(state: state, onRetry: model.retry)
            else ...[
              _NameSection(
                model: model,
                name: data.settings.name,
                olderThanLastName: model.olderThanLastName(data),
              ),
              _UnitsSection(model: model, data: data),
            ],
            const _ThemeSection(),
            if (data != null)
              _MeasurementSection(
                model: model,
                chosen: data.settings.measurementSystem,
              ),
            const _LanguageSection(),
            const SizedBox(height: 16),
            // Each item of this list has a node of its own, with its index
            // in the list: the heading of the reminders under this row is
            // not read as a part of it (tested in settings_screen_test.dart).
            ListTile(
              key: const Key('openLevels'),
              title: Text(texts.settingsLevelsLink),
              trailing: const ExcludeSemantics(
                child: Icon(Icons.chevron_right),
              ),
              onTap: () => unawaited(SettingsRoutes.openLevels(context)),
            ),
            const _RemindersSection(),
            const _TimerEndSection(),
            const _RedoOfferSection(),
            // The last row: the About screen of the application, with its
            // copyright notice (Arnaud's answer to question U11).
            const SizedBox(height: 16),
            ListTile(
              key: const Key('openApplicationAbout'),
              title: Text(texts.settingsAboutLink),
              trailing: const ExcludeSemantics(
                child: Icon(Icons.chevron_right),
              ),
              onTap: () => unawaited(SettingsRoutes.openAbout(context)),
            ),
          ],
        ),
      ),
    );
  }
}

/// In place of the name, the units and Metric or Imperial while they are
/// read, or when they cannot be: the theme and the language stay usable.
class _DiverDataState extends StatelessWidget {
  const _DiverDataState({required this.state, required this.onRetry});

  final ScreenState<SettingsData> state;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return switch (state) {
      ScreenOpenFailed() => NoticeBox(
        key: const Key('settingsDataFailure'),
        text: texts.dataFailureText,
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      ),
      ScreenReadFailed() || ScreenGone() => NoticeBox(
        key: const Key('settingsReadFailed'),
        text: texts.settingsReadFailed,
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        action: TextButton(
          onPressed: () => unawaited(onRetry()),
          child: Text(texts.commonTryAgain),
        ),
      ),
      ScreenLoading() || ScreenReady() => Padding(
        key: const Key('settingsLoading'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(texts.settingsLoading)),
          ],
        ),
      ),
    };
  }
}

/// The sentence that says why the last write of a kind was not saved.
String? _outcomeText(AppLocalizations texts, WriteOutcome<void>? outcome) =>
    switch (outcome) {
      null || WriteDone() => null,
      WriteRefused(:final refusal) => refusalText(texts, refusal),
      WriteGone(:final kind) => goneText(texts, kind),
      WriteFailed() => texts.commonWriteFailed,
    };

/// A refusal or a failure, in place, neutral (decision D44 (ad)).
Widget _outcomeBox(
  AppLocalizations texts,
  WriteOutcome<void>? outcome,
  Key key,
) {
  final text = _outcomeText(texts, outcome);
  return text == null
      ? const SizedBox.shrink()
      : NoticeBox(
          key: key,
          text: text,
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        );
}

/// The diver's name, saved at each change (decision D44 (q)).
class _NameSection extends StatefulWidget {
  const _NameSection({
    required this.model,
    required this.name,
    required this.olderThanLastName,
  });

  final SettingsViewModel model;

  /// The name as it is kept, or null for no name.
  final String? name;

  /// Whether [name] was read before the last name written was saved.
  final bool olderThanLastName;

  @override
  State<_NameSection> createState() => _NameSectionState();
}

class _NameSectionState extends State<_NameSection> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.name ?? '',
  );
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_follow);
  }

  @override
  void didUpdateWidget(_NameSection old) {
    super.didUpdateWidget(old);
    _follow();
  }

  /// The field shows the kept name again only when the diver is not typing,
  /// no save of the name is running, and the name shown was read after the
  /// last name written was saved: what the diver types is never replaced by
  /// a read older than its own save, not even for a moment (decision D56
  /// (j)); a name of spaces is shown empty once the field is left.
  void _follow() {
    if (_focus.hasFocus ||
        widget.model.isWriting(SettingsWrite.name) ||
        widget.olderThanLastName) {
      return;
    }
    final kept = widget.name ?? '';
    if (_controller.text != kept) {
      _controller.value = TextEditingValue(
        text: kept,
        selection: TextSelection.collapsed(offset: kept.length),
      );
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(text: texts.settingsNameHeader),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          // A node of its own, read after its heading: a field that gives
          // its node to the section would be read before the heading above
          // it (decision D56 (a)).
          child: Semantics(
            container: true,
            child: TextField(
              key: const Key('settingsName'),
              controller: _controller,
              focusNode: _focus,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: texts.settingsNameLabel,
                helperText: texts.settingsNameOptional,
                border: const OutlineInputBorder(),
              ),
              onChanged: (text) => unawaited(widget.model.setName(text)),
            ),
          ),
        ),
        _outcomeBox(
          texts,
          widget.model.outcomeOf(SettingsWrite.name),
          const Key('settingsNameMessage'),
        ),
      ],
    );
  }
}

/// The units of the diver, the row that opens the archived ones, and the
/// default one.
class _UnitsSection extends StatelessWidget {
  const _UnitsSection({required this.model, required this.data});

  final SettingsViewModel model;
  final SettingsData data;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final units = data.settings.choosableUnits;
    final defaultId = data.settings.defaultUnit?.id;
    final chosen = data.settings.chosenDefaultUnitId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(text: texts.settingsUnitsHeader),
        if (units.isEmpty) _Paragraph(text: texts.settingsNoUnit),
        for (final unit in units)
          _UnitRow(
            key: ValueKey('settingsUnit:${unit.id}'),
            unit: unit,
            isDefault: unit.id == defaultId,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: OutlinedButton(
            key: const Key('settingsAddUnit'),
            onPressed: () => unawaited(AppNavigation.openNewUnit(context)),
            child: Text(texts.settingsAddUnit),
          ),
        ),
        // One row opens the list of the archived units, with their number
        // (decision D44 (j)); none is listed here.
        if (data.archived.isNotEmpty)
          _OwnNode(
            child: ListTile(
              key: const Key('settingsArchivedUnits'),
              title: Text(texts.settingsArchivedUnits(data.archived.length)),
              trailing: const ExcludeSemantics(
                child: Icon(Icons.chevron_right),
              ),
              onTap: () => unawaited(UnitsRoutes.openArchivedUnits(context)),
            ),
          ),
        if (units.isNotEmpty)
          _Header(text: texts.settingsDefaultHeader, small: true),
        if (units.length == 1)
          _Paragraph(
            key: const Key('settingsDefaultOnly'),
            text: texts.settingsDefaultOnly(units.single.name),
          ),
        if (units.length > 1) ...[
          RadioGroup<int>(
            groupValue: defaultId,
            onChanged: (id) {
              if (id != null) unawaited(model.chooseDefaultUnit(id));
            },
            child: _Choices(
              label: texts.settingsDefaultHeader,
              child: Column(
                children: [
                  for (final unit in units)
                    RadioListTile<int>(
                      key: ValueKey('settingsDefault:${unit.id}'),
                      value: unit.id,
                      title: Text(unit.name),
                      subtitle: Text(_modelName(context, unit)),
                    ),
                ],
              ),
            ),
          ),
          if (chosen == null || !units.any((u) => u.id == chosen))
            _Paragraph(
              key: const Key('settingsDefaultNoneChosen'),
              text: texts.settingsDefaultNoneChosen,
              style: theme.textTheme.bodyMedium,
            ),
        ],
        _outcomeBox(
          texts,
          model.outcomeOf(SettingsWrite.defaultUnit),
          const Key('settingsDefaultMessage'),
        ),
      ],
    );
  }
}

/// The name of the model of [unit], in the language of the application.
String _modelName(BuildContext context, UnitSummary unit) {
  final texts = AppLocalizations.of(context);
  return switch (unit.modelName) {
    null => texts.homeModelNotReadable,
    Known(:final value) => inLanguage(context, value, null),
    Undecided() => texts.homeNameNotDecided,
  };
}

/// One unit: its name, its model, and the word "Default unit" on the default
/// one (a word, never a colour alone: rule R2.4). It opens the unit.
class _UnitRow extends StatelessWidget {
  const _UnitRow({super.key, required this.unit, required this.isDefault});

  final UnitSummary unit;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return _OwnNode(
      child: ListTile(
        title: Text(unit.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_modelName(context, unit)),
            if (isDefault)
              Text(
                texts.homeDefaultUnit,
                key: const Key('settingsDefaultMarker'),
                style: Theme.of(context).textTheme.labelLarge,
              ),
          ],
        ),
        trailing: const ExcludeSemantics(child: Icon(Icons.chevron_right)),
        onTap: () => unawaited(AppNavigation.openUnit(context, unit.id)),
      ),
    );
  }
}

/// A row that opens a screen, as a node of its own: alone in its section, a
/// `ListTile` would give its button to the node of the section, and the
/// heading and the lines of that section would be read after it, as its
/// children (decision D56 (a)).
class _OwnNode extends StatelessWidget {
  const _OwnNode({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Semantics(container: true, child: child);
}

/// The theme: the phone, light or dark (decision D40 (m)), drawn from the
/// shell's settings, never from the end of a call (decision D45 (b)).
class _ThemeSection extends StatefulWidget {
  const _ThemeSection();

  @override
  State<_ThemeSection> createState() => _ThemeSectionState();
}

class _ThemeSectionState extends State<_ThemeSection> {
  bool _notKept = false;

  Future<void> _choose(ThemeChoice choice) async {
    final kept = await context.read<ShellSettings>().chooseTheme(choice);
    if (mounted) setState(() => _notKept = !kept);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = context.select<ShellSettings, ThemeChoice>((s) => s.theme);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(text: texts.settingsThemeHeader),
        RadioGroup<ThemeChoice>(
          groupValue: theme,
          onChanged: (choice) {
            if (choice != null) unawaited(_choose(choice));
          },
          child: _Choices(
            label: texts.settingsThemeHeader,
            child: Column(
              children: [
                for (final choice in ThemeChoice.values)
                  RadioListTile<ThemeChoice>(
                    key: ValueKey('theme:${choice.name}'),
                    value: choice,
                    title: Text(switch (choice) {
                      ThemeChoice.phone => texts.settingsThemePhone,
                      ThemeChoice.light => texts.settingsThemeLight,
                      ThemeChoice.dark => texts.settingsThemeDark,
                    }),
                  ),
              ],
            ),
          ),
        ),
        if (_notKept)
          NoticeBox(
            key: const Key('themeNotKept'),
            text: texts.settingsNotKept,
          ),
      ],
    );
  }
}

/// Metric or Imperial, with the sentence of REQUIREMENTS.md, line 37, under
/// it (decision D44 (ae)). Neither is selected while the diver has not
/// chosen: REQUIREMENTS.md gives no default.
class _MeasurementSection extends StatelessWidget {
  const _MeasurementSection({required this.model, required this.chosen});

  final SettingsViewModel model;
  final MeasurementSystem? chosen;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(text: texts.settingsMeasurementHeader),
        RadioGroup<MeasurementSystem>(
          groupValue: chosen,
          onChanged: (system) {
            if (system != null) unawaited(model.setMeasurementSystem(system));
          },
          child: _Choices(
            label: texts.settingsMeasurementHeader,
            child: Column(
              children: [
                for (final system in MeasurementSystem.values)
                  RadioListTile<MeasurementSystem>(
                    key: ValueKey('measurement:${system.name}'),
                    value: system,
                    title: Text(switch (system) {
                      MeasurementSystem.metric => texts.settingsMetric,
                      MeasurementSystem.imperial => texts.settingsImperial,
                    }),
                  ),
              ],
            ),
          ),
        ),
        if (chosen == null)
          _Paragraph(
            key: const Key('measurementNotChosen'),
            text: texts.settingsMeasurementNotChosen,
          ),
        _Paragraph(
          key: const Key('measurementNote'),
          text: texts.settingsMeasurementNote,
        ),
        _outcomeBox(
          texts,
          model.outcomeOf(SettingsWrite.measurement),
          const Key('measurementMessage'),
        ),
      ],
    );
  }
}

/// The language: the phone's, the default, and the five (decision D40 (m)).
/// Under Spanish, German and Polish, always, the line on translations in the
/// language of its option, and under the phone's when the phone is in one
/// of them (decision D44 (p)): in the colours and the icon of an info, with
/// no word of a level.
class _LanguageSection extends StatefulWidget {
  const _LanguageSection();

  @override
  State<_LanguageSection> createState() => _LanguageSectionState();
}

class _LanguageSectionState extends State<_LanguageSection>
    with WidgetsBindingObserver {
  bool _notKept = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The phone changed its language: the name of the phone's language and
  /// its line follow, also while the application shows another language.
  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  Future<void> _choose(LanguageChoice choice) async {
    final kept = await context.read<ShellSettings>().chooseLanguage(choice);
    if (mounted) setState(() => _notKept = !kept);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final language = context.select<ShellSettings, LanguageChoice>(
      (s) => s.language,
    );
    // The language that the application takes from the phone, as
    // `MaterialApp` resolves it when it follows the phone.
    final phone = basicLocaleListResolution(
      View.of(context).platformDispatcher.locales,
      AppLocalizations.supportedLocales,
    ).languageCode;
    String nameOf(String code) => switch (code) {
      'fr' => texts.settingsLanguageFrench,
      'es' => texts.settingsLanguageSpanish,
      'de' => texts.settingsLanguageGerman,
      'pl' => texts.settingsLanguagePolish,
      _ => texts.settingsLanguageEnglish,
    };
    final info = Theme.of(context).extension<WarningLevelColours>()!.info;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(text: texts.settingsLanguageHeader),
        RadioGroup<LanguageChoice>(
          groupValue: language,
          onChanged: (choice) {
            if (choice != null) unawaited(_choose(choice));
          },
          child: _Choices(
            label: texts.settingsLanguageHeader,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final choice in LanguageChoice.values) ...[
                  RadioListTile<LanguageChoice>(
                    key: ValueKey('language:${choice.name}'),
                    value: choice,
                    title: Text(
                      choice == LanguageChoice.phone
                          ? texts.settingsLanguagePhone(nameOf(phone))
                          : nameOf(choice.storageName!),
                    ),
                  ),
                  if (saysTranslationNotChecked(choice.storageName ?? phone))
                    NoticeBox(
                      key: ValueKey('translationLine:${choice.name}'),
                      // In the language of the option, which the diver reads
                      // before choosing it.
                      text: lookupAppLocalizations(
                        Locale(choice.storageName ?? phone),
                      ).translationNotice,
                      style: info,
                    ),
                ],
              ],
            ),
          ),
        ),
        if (_notKept)
          NoticeBox(
            key: const Key('languageNotKept'),
            text: texts.settingsNotKept,
          ),
      ],
    );
  }
}

/// The reminders of the age of the cells (decisions D44 (r), D59 (f),
/// D78 (c)), each line a node of its own, read after the heading (decision
/// D58 (a)), in this order:
///
/// 1. the paragraph;
/// 2. one line of state: the notifications are allowed, or are not allowed
///    (in words, never by a colour alone); nothing while not known;
/// 3. while they are not allowed, the button "Allow notifications"
///    ([ReminderPermissionAsks.ask]: once, disabled while it runs),
///    whatever the diver answered to the notice of a unit: the diver came
///    to ask;
/// 4. once the application asked during this run and they are still not
///    allowed ([ReminderPermissionAsks.askedNotPermitted], the flag that
///    also hides the notice of a unit: a refusal, Android that showed
///    nothing, or a request that failed, which cannot be told apart), the
///    line that says that they are still not allowed and that they are
///    turned on in the notification settings of Android (decisions D62 (d),
///    D81); it stays while a new ask runs, so that the section does not
///    jump, and goes when the status says "permitted";
/// 5. always, the row that opens the notification settings of Android
///    ([CellReminders.openSystemSettings]; uiux R6.14), and under it, when
///    the phone could not be asked, the line that says so and where they are
///    found by hand (decision D78 (d)).
class _RemindersSection extends StatefulWidget {
  const _RemindersSection();

  @override
  State<_RemindersSection> createState() => _RemindersSectionState();
}

class _RemindersSectionState extends State<_RemindersSection> {
  /// Whether the last touch on the row of the settings of Android opened
  /// nothing.
  bool _settingsFailed = false;

  Future<void> _openSettings(CellReminders reminders) async {
    final opened = await reminders.openSystemSettings();
    if (mounted) setState(() => _settingsFailed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final reminders = context.read<CellReminders>();
    final asks = context.watch<ReminderPermissionAsks>();
    return ValueListenableBuilder<ReminderStatus>(
      valueListenable: reminders.status,
      builder: (context, status, _) {
        final permission = status.permission;
        final notAllowed = permission == ReminderPermission.notPermitted;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(text: texts.settingsRemindersHeader),
            _Paragraph(
              key: const Key('remindersText'),
              text: texts.settingsRemindersText,
            ),
            if (permission != ReminderPermission.unknown)
              _Paragraph(
                key: const Key('remindersState'),
                text: notAllowed
                    ? texts.settingsRemindersNotAllowed
                    : texts.settingsRemindersAllowed,
              ),
            if (notAllowed)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: _OwnNode(
                  child: OutlinedButton(
                    key: const Key('remindersAllow'),
                    // The whole width, at least the height of a touch
                    // target, and its outline grows with its text, as the
                    // buttons of the other screens (WideButton of
                    // lib/ui/units/units_parts.dart): at 200% its text
                    // filled the height of the outline (decision D80 (f)).
                    style: ButtonStyle(
                      minimumSize: WidgetStatePropertyAll(
                        Size(
                          double.infinity,
                          Theme.of(context)
                              .extension<FieldSizes>()!
                              .minimumTouchTarget,
                        ),
                      ),
                    ),
                    onPressed: asks.asking
                        ? null
                        : () => unawaited(asks.ask(reminders)),
                    child: Text(
                      asks.asking
                          ? texts.settingsRemindersAsking
                          : texts.settingsRemindersAllow,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            // After any ask that left them not allowed, also while Android's
            // dialog is up: the line that was shown stays, and the section
            // does not jump (decisions D80 (e), D81).
            if (notAllowed && asks.askedNotPermitted)
              _Paragraph(
                key: const Key('remindersRefused'),
                text: texts.settingsRemindersRefused,
              ),
            _OwnNode(
              child: ListTile(
                key: const Key('remindersOpenSettings'),
                title: Text(texts.settingsRemindersOpenSettings),
                trailing: const ExcludeSemantics(
                  child: Icon(Icons.open_in_new),
                ),
                onTap: () => unawaited(_openSettings(reminders)),
              ),
            ),
            if (_settingsFailed)
              NoticeBox(
                key: const Key('remindersSettingsFailed'),
                text: texts.settingsRemindersSettingsFailed,
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              ),
          ],
        );
      },
    );
  }
}

/// What the phone does at the end of a timer (decision D117 (b);
/// REQUIREMENTS.md, line 92: "End of a timer: the application shows it,
/// vibrates and plays a sound. In the settings the diver can turn off
/// either the sound or the vibration; both cannot be off at the same time
/// (both can be on)."; Arnaud's answer to R17: "either the sound or the vibrations,
/// both cannot be OFF at the same time"): the heading, the paragraph, ONE
/// choice among three (there is no fourth: both off cannot be chosen), and,
/// when the application reads that the settings of Android silenced a part
/// of what the choice in force asks for, gave a sound to the vibration only
/// or lowered the importance of its channel, the line that says each (round
/// K19). Nothing
/// is said when that cannot be read, and the screen never says that an
/// alert will sound or vibrate. No switch for what the screen shows at the
/// end of a timer: he named none. What Android silenced is read again each
/// time the application comes back to the front (the diver may come back
/// from the settings of Android).
class _TimerEndSection extends StatefulWidget {
  const _TimerEndSection();

  @override
  State<_TimerEndSection> createState() => _TimerEndSectionState();
}

class _TimerEndSectionState extends State<_TimerEndSection> {
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () =>
        unawaited(context.read<PhoneSettingsViewModel>().readSilence()),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle; // listens from now on
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<PhoneSettingsViewModel>();
    final silence = model.silence;
    // One sentence for each state that is true, in the one grey line, one
    // under the other (round K19): the sound or the vibration turned off
    // (one sentence when both are), a sound given to the vibration only,
    // the importance lowered.
    final lines = [
      if (silence != null) ...[
        if (silence.soundOff && silence.vibrationOff)
          texts.settingsTimerEndSilencedBoth
        else if (silence.soundOff)
          texts.settingsTimerEndSilencedSound
        else if (silence.vibrationOff)
          texts.settingsTimerEndSilencedVibration,
        if (silence.soundGiven) texts.settingsTimerEndSoundGiven,
        if (silence.importanceLowered) texts.settingsTimerEndImportanceLowered,
      ],
    ];
    final silenced = lines.isEmpty ? null : lines.join('\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(text: texts.settingsTimerEndHeader),
        _Paragraph(
          key: const Key('timerEndText'),
          text: texts.settingsTimerEndText,
        ),
        RadioGroup<TimerEndChoice>(
          // None shown as chosen while the one choice that applies to every
          // alert is not known (round K20; the review of round K19, S4); the
          // box below then still says what Android silenced of the channel
          // of every new alert, the sound and the vibration (round K21).
          groupValue: model.timerEndNotKnown ? null : model.timerEnd,
          onChanged: (choice) {
            if (choice != null) unawaited(model.chooseTimerEnd(choice));
          },
          child: _Choices(
            label: texts.settingsTimerEndHeader,
            child: Column(
              children: [
                for (final choice in TimerEndChoice.values)
                  RadioListTile<TimerEndChoice>(
                    key: ValueKey('timerEnd:${choice.name}'),
                    value: choice,
                    title: Text(switch (choice) {
                      TimerEndChoice.soundAndVibration =>
                        texts.settingsTimerEndBoth,
                      TimerEndChoice.soundOnly =>
                        texts.settingsTimerEndSoundOnly,
                      TimerEndChoice.vibrationOnly =>
                        texts.settingsTimerEndVibrationOnly,
                    }),
                  ),
              ],
            ),
          ),
        ),
        if (silenced != null)
          NoticeBox(
            key: const Key('timerEndSilenced'),
            text: silenced,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          ),
        if (model.timerEndNotKept)
          NoticeBox(
            key: const Key('timerEndNotKept'),
            text: texts.settingsNotKept,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          ),
      ],
    );
  }
}

/// The delay of the offer to redo the positive check (decision D117 (b);
/// REQUIREMENTS.md, line 169; Arnaud's answer to R18: "a) Yes (up to 24h).
/// b) Yes (it's his/her responsibility)"): the heading, the paragraph, and
/// one list: the default (the delay of the general rule GR3 as it applies
/// now, named with its number when it can be read), each whole hour from
/// `redoOfferSmallestHours` to the largest delay, the general rule GR14 of
/// the cell types file as it applies now (the smallest delay and the whole
/// hours are a choice of the main session; the largest is on the sheet,
/// from his answer; when GR14 cannot be read no whole hour is listed), and
/// off. A run in progress uses the setting as it is when it is opened
/// again.
class _RedoOfferSection extends StatelessWidget {
  const _RedoOfferSection();

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<PhoneSettingsViewModel>();
    final byDefault = model.defaultDelay;
    final mark = phoneDecimalMark(context);
    String label(RedoOfferSetting setting) => switch (setting) {
      RedoOfferNotSet() =>
        byDefault == null
            ? texts.settingsRedoDefaultNotKnown
            : texts.settingsRedoDefault(
                RedoOfferBox.delayWords(texts, byDefault, mark),
              ),
      RedoOfferAfterHours(:final hours) => texts.redoHours('$hours'),
      RedoOfferOff() => texts.settingsRedoOff,
    };
    final settings = <RedoOfferSetting>[
      const RedoOfferNotSet(),
      ...model.redoOfferHours,
      const RedoOfferOff(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(text: texts.settingsRedoHeader),
        _Paragraph(
          key: const Key('redoSettingText'),
          text: texts.settingsRedoText,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Semantics(
            container: true,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: texts.settingsRedoLabel,
                border: const OutlineInputBorder(),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<RedoOfferSetting>(
                  key: const Key('redoSetting'),
                  isExpanded: true,
                  // Each entry as high as its words: at the largest text
                  // size a fixed height would cut them.
                  itemHeight: null,
                  value: model.redoOffer,
                  items: [
                    for (final setting in settings)
                      DropdownMenuItem<RedoOfferSetting>(
                        key: ValueKey('redoSetting:${setting.storageWord}'),
                        value: setting,
                        child: Text(label(setting)),
                      ),
                  ],
                  onChanged: (setting) {
                    if (setting != null) {
                      unawaited(model.chooseRedoOffer(setting));
                    }
                  },
                ),
              ),
            ),
          ),
        ),
        if (model.redoOfferNotKept)
          NoticeBox(
            key: const Key('redoSettingNotKept'),
            text: texts.settingsRedoNotKept,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          ),
      ],
    );
  }
}

/// A group of choices, read with its heading as the label of the group
/// (decision D56 (g)): the label goes to the node of the `RadioGroup` above
/// it.
class _Choices extends StatelessWidget {
  const _Choices({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(label: label, child: child);
}

/// A heading of the settings.
class _Header extends StatelessWidget {
  const _Header({required this.text, this.small = false});

  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Semantics(
        // A node of its own: a heading never takes the lines under it.
        container: true,
        header: true,
        child: Text(
          text,
          style: small ? textTheme.titleMedium : textTheme.titleLarge,
        ),
      ),
    );
  }
}

/// A paragraph of the settings: a node of its own, so that a screen reader
/// reads it where it is drawn, after the heading and the choices above it
/// (decision D56 (a)); a text with no node of its own would give its words
/// to the node of its section, read before the section's heading.
class _Paragraph extends StatelessWidget {
  const _Paragraph({super.key, required this.text, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Semantics(
      container: true,
      child: Text(text, style: style ?? Theme.of(context).textTheme.bodyLarge),
    ),
  );
}
