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

// The settings screen (lib/ui/settings) on the repositories held in memory
// (test/support): the diver's name, the units and the default one, the
// theme, Metric or Imperial and the language, as REQUIREMENTS.md, line 165,
// lists them; the line on translations under each language; what a choice
// that could not be kept says; and the theme and the language usable while
// the database is read or cannot be opened. That the database keeps what the
// screen writes is settings_on_data_test.dart. Every unit, name and number
// is a TEST FIXTURE.
import 'dart:async';
import 'dart:io' show File;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/rendering.dart'
    show DebugSemanticsDumpOrder, SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/repositories/diver_settings_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart'
    show CalendarDate;
import 'package:universal_ccr_checklist/data/settings/settings_store.dart'
    show SettingKey;
import 'package:universal_ccr_checklist/data/settings/shell_choices.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/startup/application_data.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/levels/levels_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';
import 'package:universal_ccr_checklist/ui/units/archived_units_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/home_fixtures.dart';

const _sentence =
    'REQUIREMENTS.md, line 165: "Settings with the user\'s name, its owned '
    'CCR units and default one (if only one unit is owned it is the default '
    'one), the possibility to select dark/light/system mode, the units '
    '(Metric / Imperial) and the language."';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the settings of [units], [chosen] as the default, the
/// first by the rule when none is chosen.
DiverSettingsView _view(
  List<UnitSummary> units, {
  int? chosen,
  String? name,
  MeasurementSystem? system,
}) => DiverSettingsView(
  name: name,
  measurementSystem: system,
  chosenDefaultUnitId: chosen,
  defaultUnit: units.isEmpty
      ? null
      : units.firstWhere((u) => u.id == chosen, orElse: () => units.first),
  choosableUnits: units,
);

/// TEST FIXTURE: two invented units.
List<UnitSummary> _two() => [
  fixtureUnit(id: 1, name: 'Fixture unit one'),
  fixtureUnit(
    id: 2,
    name: 'Fixture unit two',
    modelName: Known(LocalizedText({'en': 'Fixture other model'})),
  ),
];

FixedApplicationData _data(
  DiverSettingsView view, {
  List<UnitSummary>? archived,
}) {
  final data = FixedApplicationData(
    diverSettings: FakeDiverSettingsRepository(view: view),
  );
  data.units_.archived = archived ?? [];
  return data;
}

/// TEST FIXTURE: settings whose writes of the name wait for [holdWrites]
/// while it is set, as a slow save does.
class _SlowNameSettings extends FakeDiverSettingsRepository {
  _SlowNameSettings({super.view});

  Completer<void>? holdWrites;

  @override
  Future<void> setName(String? name) async {
    final hold = holdWrites;
    if (hold != null) await hold.future;
    return super.setName(name);
  }
}

/// Starts the application on [data] and [store] and opens the settings.
Future<void> _open(
  WidgetTester tester,
  ApplicationData data, {
  InMemorySettingsStore? store,
  Locale? locale,
  bool settle = true,
}) async {
  // A view tall enough for every section: the list builds what it shows.
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await startApp(
    tester,
    store ?? storeWithDisclaimerSkipped(),
    data: data,
    locale: locale,
    settle: settle,
  );
  await tester.tap(find.byKey(const Key('openSettings')));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
  expect(find.byType(SettingsScreen), findsOneWidget);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

T? _group<T>(WidgetTester tester) =>
    tester.widget<RadioGroup<T>>(find.byType(RadioGroup<T>)).groupValue;

String _field(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(const Key('settingsName')))
    .controller!
    .text;

Future<void> _leaveField(WidgetTester tester) async {
  tester
      .widget<TextField>(find.byKey(const Key('settingsName')))
      .focusNode!
      .unfocus();
  await tester.pumpAndSettle();
}

/// What a screen reader reads on the settings, node by node, in
/// its order; a heading starts with "# ", a group of choices with "group: ".
/// A node read as a child of a button starts with "(in a button) ": a
/// screen reader reads it after the button, as a part of it.
List<String> _readingOrder(WidgetTester tester) {
  final read = <String>[];
  void visit(SemanticsNode node, {required bool inButton}) {
    final data = node.getSemanticsData();
    final label = node.label;
    final within = inButton ? '(in a button) ' : '';
    if (data.role == SemanticsRole.radioGroup) {
      read.add('${within}group: $label');
    } else if (label.isNotEmpty) {
      read.add('$within${data.flagsCollection.isHeader ? '# $label' : label}');
    }
    for (final child in node.debugListChildrenInOrder(
      DebugSemanticsDumpOrder.traversalOrder,
    )) {
      visit(child, inButton: inButton || data.flagsCollection.isButton);
    }
  }

  visit(tester.getSemantics(find.byType(SettingsScreen)), inButton: false);
  return read;
}

/// What a screen reader reads on the settings from the theme to the end,
/// the same with any unit, in English, the phone in English, nothing
/// chosen.
List<String> _readFromTheTheme() {
  String translation(String code) =>
      lookupAppLocalizations(Locale(code)).translationNotice;
  return [
    '# ${_en.settingsThemeHeader}',
    'group: ${_en.settingsThemeHeader}',
    _en.settingsThemePhone,
    _en.settingsThemeLight,
    _en.settingsThemeDark,
    '# ${_en.settingsMeasurementHeader}',
    'group: ${_en.settingsMeasurementHeader}',
    _en.settingsMetric,
    _en.settingsImperial,
    _en.settingsMeasurementNotChosen,
    _en.settingsMeasurementNote,
    '# ${_en.settingsLanguageHeader}',
    'group: ${_en.settingsLanguageHeader}',
    _en.settingsLanguagePhone(_en.settingsLanguageEnglish),
    _en.settingsLanguageEnglish,
    _en.settingsLanguageFrench,
    _en.settingsLanguageSpanish,
    translation('es'),
    _en.settingsLanguageGerman,
    translation('de'),
    _en.settingsLanguagePolish,
    translation('pl'),
    _en.settingsLevelsLink,
    '# ${_en.settingsRemindersHeader}',
    _en.settingsRemindersText,
    // The status of the reminders is not known (NoCellReminders): no line
    // of state and no button; the row of the settings of Android is always
    // there (decision D78 (c)).
    _en.settingsRemindersOpenSettings,
    // The end of a timer and the offer to redo the positive check (decision
    // D117 (b)): nothing chosen, the channel not read (NoTimerAlerts), the
    // default delay not known (the fixture data has no cell types).
    '# ${_en.settingsTimerEndHeader}',
    _en.settingsTimerEndText,
    'group: ${_en.settingsTimerEndHeader}',
    _en.settingsTimerEndBoth,
    _en.settingsTimerEndSoundOnly,
    _en.settingsTimerEndVibrationOnly,
    '# ${_en.settingsRedoHeader}',
    _en.settingsRedoText,
    '${_en.settingsRedoLabel}\n${_en.settingsRedoDefaultNotKnown}',
    // The last row: the About screen of the application (question U11).
    _en.settingsAboutLink,
  ];
}

/// What a screen reader reads on the settings up to the units.
List<String> _readUpToTheUnits() => [
  const DefaultMaterialLocalizations().backButtonTooltip,
  '# ${_en.settingsTitle}',
  '# ${_en.settingsNameHeader}',
  _en.settingsNameLabel,
  _en.settingsNameOptional,
  '# ${_en.settingsUnitsHeader}',
];

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(SettingsScreen))).brightness;

/// What the Metric or Imperial setting changes, which the note under the
/// setting shows (its requirement is proven by the units shown, not by the
/// note: quoted here and not named).
const _line37 =
    'L37: "the Imperial setting only changes depths to feet and weights to '
    'pounds (lb)."';

void main() {
  group('CHK-01a, "the user\'s name". $_sentence', () {
    testWidgets('the kept name is shown; a name typed is saved at each '
        'change, and the read that the save brings never replaces what the '
        'diver types', (tester) async {
      final data = _data(_view(_two(), name: 'Fixture kept name'));
      await _open(tester, data);
      expect(_field(tester), 'Fixture kept name');
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('settingsName')))
            .decoration!
            .helperText,
        _en.settingsNameOptional,
      );

      await tester.enterText(
        find.byKey(const Key('settingsName')),
        'Fixture diver',
      );
      await tester.pumpAndSettle();
      expect(data.diverSettings_.calls, ['setName(Fixture diver)']);
      // A read arrives while the diver types: an older name.
      data.diverSettings_.emit(DataChange({DataArea.settings}));
      await tester.pumpAndSettle();
      expect(_field(tester), 'Fixture diver');

      data.diverSettings_.view = _view(_two(), name: 'Fixture diver');
      data.diverSettings_.emit(DataChange({DataArea.settings}));
      await tester.pumpAndSettle();
      await _leaveField(tester);
      expect(_field(tester), 'Fixture diver');
    });

    testWidgets('a name of spaces is no name: once the field is left, it '
        'shows what is kept, nothing (decision D43 (q))', (tester) async {
      final data = _data(_view(_two(), name: 'Fixture kept name'));
      await _open(tester, data);
      await tester.enterText(find.byKey(const Key('settingsName')), '   ');
      await tester.pumpAndSettle();
      expect(data.diverSettings_.calls, ['setName(   )']);
      data.diverSettings_.view = _view(_two());
      data.diverSettings_.emit(DataChange({DataArea.settings}));
      await tester.pumpAndSettle();
      expect(_field(tester), '   ');
      await _leaveField(tester);
      expect(_field(tester), '');
    });

    testWidgets('a name that cannot be stored is said in place, neutral; the '
        'next name saved clears it', (tester) async {
      final data = _data(_view(_two()));
      await _open(tester, data);
      data.diverSettings_.writeFailure = const DiverRefusedException(
        DiverRefusal.textNotStorable,
      );
      await tester.enterText(find.byKey(const Key('settingsName')), 'Fixture');
      await tester.pumpAndSettle();
      final box = tester.widget<NoticeBox>(
        find.byKey(const Key('settingsNameMessage')),
      );
      expect(box.text, _en.refusalTextNotStorable);
      expect(box.style, isNull);
      data.diverSettings_.writeFailure = null;
      await tester.enterText(find.byKey(const Key('settingsName')), 'Fixtur');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settingsNameMessage')), findsNothing);
    });
  });

  testWidgets('after a slow save, the field of the name never shows an older '
      'name, not even for a moment: not before the read that follows the '
      'save has come back (decision D56 (j))', (tester) async {
    const kept = 'Fixture kept name';
    const typed = 'Fixture new name';
    final settings = _SlowNameSettings(view: _view(_two(), name: kept));
    final data = FixedApplicationData(diverSettings: settings);
    await _open(tester, data);
    settings.holdWrites = Completer<void>();
    await tester.enterText(find.byKey(const Key('settingsName')), typed);
    await tester.pump();
    // The diver leaves the field while the save runs.
    await _leaveField(tester);
    expect(_field(tester), typed);
    // The save is kept: the change signal brings a read, which is slow.
    settings.view = _view(_two(), name: typed);
    settings.holdReads = Completer<void>();
    settings.emit(DataChange({DataArea.settings}));
    await tester.pump();
    // The save ends while the read runs: the name shown is still the one
    // read before the save.
    settings.holdWrites!.complete();
    settings.holdWrites = null;
    await tester.pump();
    expect(settings.calls, ['setName($typed)']);
    expect(_field(tester), typed);
    await tester.pump(const Duration(milliseconds: 100));
    expect(_field(tester), typed);
    // The read comes back.
    settings.holdReads!.complete();
    settings.holdReads = null;
    await tester.pumpAndSettle();
    expect(_field(tester), typed);
    expect(find.byKey(const Key('settingsNameMessage')), findsNothing);
  });

  testWidgets('a name of spaces saved slowly is shown empty once the read that '
      'follows the save has come back (decision D43 (q))', (tester) async {
    final settings = _SlowNameSettings(
      view: _view(_two(), name: 'Fixture kept name'),
    );
    await _open(tester, FixedApplicationData(diverSettings: settings));
    settings.holdWrites = Completer<void>();
    await tester.enterText(find.byKey(const Key('settingsName')), '   ');
    await tester.pump();
    await _leaveField(tester);
    // No change signal comes: the read that the end of the save asks
    // brings what is kept.
    settings.view = _view(_two());
    settings.holdWrites!.complete();
    settings.holdWrites = null;
    await tester.pumpAndSettle();
    expect(_field(tester), '');
  });

  group('CHK-01b, "its owned CCR units". $_sentence', () {
    testWidgets('the units that are not archived, by name and model, the '
        'default one said by a word; each opens its screen; "Add a unit" '
        'opens the creation', (tester) async {
      await _open(tester, _data(_view(_two(), chosen: 2)));
      for (final (id, name, model) in [
        (1, 'Fixture unit one', 'Fixture model'),
        (2, 'Fixture unit two', 'Fixture other model'),
      ]) {
        final row = find.byKey(ValueKey('settingsUnit:$id'));
        expect(
          find.descendant(of: row, matching: find.text(name)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row, matching: find.text(model)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.byKey(const Key('settingsDefaultMarker')),
          ),
          id == 2 ? findsOneWidget : findsNothing,
        );
      }
      await _tap(tester, find.byKey(const ValueKey('settingsUnit:2')));
      expect(tester.widget<UnitScreen>(find.byType(UnitScreen)).unitId, 2);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await _tap(tester, find.byKey(const Key('settingsAddUnit')));
      expect(find.byType(NewUnitScreen), findsOneWidget);
    });

    testWidgets('the archived units are reached by one row that gives their '
        'number and opens their list (decisions D44 (j), D56 (f)); the '
        'settings list none of them, and none is offered as the default one', (
      tester,
    ) async {
      final archived = [
        for (final id in [3, 4])
          fixtureUnit(
            id: id,
            name: 'Fixture archived unit $id',
            archivedOn: CalendarDate(2026, 1, 2),
          ),
      ];
      final data = _data(_view(_two()), archived: archived);
      await _open(tester, data);
      final row = find.byKey(const Key('settingsArchivedUnits'));
      expect(
        find.descendant(
          of: row,
          matching: find.text(_en.settingsArchivedUnits(2)),
        ),
        findsOneWidget,
      );
      for (final unit in archived) {
        expect(find.text(unit.name), findsNothing);
        expect(
          find.byKey(ValueKey('settingsDefault:${unit.id}')),
          findsNothing,
        );
      }
      await _tap(tester, row);
      expect(find.byType(ArchivedUnitsScreen), findsOneWidget);
      // The list of task I shows them.
      for (final unit in archived) {
        expect(
          find.descendant(
            of: find.byType(ArchivedUnitsScreen),
            matching: find.text(unit.name),
          ),
          findsOneWidget,
        );
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('exactly one unit archived: the row is shown, with its '
        'number, and opens the list (decision D44 (j))', (tester) async {
      final archived = [
        fixtureUnit(
          id: 3,
          name: 'Fixture archived unit',
          archivedOn: CalendarDate(2026, 1, 2),
        ),
      ];
      await _open(tester, _data(_view(_two()), archived: archived));
      final row = find.byKey(const Key('settingsArchivedUnits'));
      expect(
        find.descendant(
          of: row,
          matching: find.text(_en.settingsArchivedUnits(1)),
        ),
        findsOneWidget,
      );
      expect(find.text('Fixture archived unit'), findsNothing);
      await _tap(tester, row);
      expect(find.byType(ArchivedUnitsScreen), findsOneWidget);
    });

    testWidgets('no unit archived: no row of the archived units', (
      tester,
    ) async {
      await _open(tester, _data(_view(_two())));
      expect(find.byKey(const Key('settingsArchivedUnits')), findsNothing);
    });

    testWidgets('no unit: it says so, and no row of the archived units', (
      tester,
    ) async {
      await _open(tester, _data(_view(const [])));
      expect(find.text(_en.settingsNoUnit), findsOneWidget);
      expect(find.byKey(const Key('settingsArchivedUnits')), findsNothing);
      expect(find.text(_en.settingsDefaultHeader), findsNothing);
    });
  });

  group('CHK-01c, "default one (if only one unit is owned it is the default '
      'one)". $_sentence', () {
    testWidgets('one unit: it is the default one, said in a sentence, with no '
        'choice', (tester) async {
      final one = [fixtureUnit(id: 1, name: 'Fixture unit one')];
      await _open(tester, _data(_view(one)));
      expect(
        find.text(_en.settingsDefaultOnly('Fixture unit one')),
        findsOneWidget,
      );
      expect(find.byType(RadioGroup<int>), findsNothing);
    });

    testWidgets('two units, none chosen: the unit that the rule gives is '
        'selected, with the line that says none is chosen (decision D40 (c)); '
        'choosing the other one records it', (tester) async {
      final data = _data(_view(_two()));
      await _open(tester, data);
      expect(_group<int>(tester), 1);
      expect(
        find.byKey(const Key('settingsDefaultNoneChosen')),
        findsOneWidget,
      );
      await _tap(tester, find.byKey(const ValueKey('settingsDefault:2')));
      expect(data.diverSettings_.calls, ['chooseDefaultUnit(2)']);

      data.diverSettings_.view = _view(_two(), chosen: 2);
      data.diverSettings_.emit(DataChange({DataArea.settings}));
      await tester.pumpAndSettle();
      expect(_group<int>(tester), 2);
      expect(find.byKey(const Key('settingsDefaultNoneChosen')), findsNothing);
    });

    testWidgets('a unit archived or deleted meanwhile is said in place', (
      tester,
    ) async {
      final data = _data(_view(_two()));
      await _open(tester, data);
      for (final (failure, said) in <(Object, String)>[
        (
          const DiverRefusedException(DiverRefusal.archivedUnit),
          _en.refusalArchivedUnit,
        ),
        (const DiverRowGoneException(DiverRowKind.unit, 2), _en.commonGoneUnit),
        (StateError('fixture'), _en.commonWriteFailed),
      ]) {
        data.diverSettings_.writeFailure = failure;
        await _tap(tester, find.byKey(const ValueKey('settingsDefault:2')));
        expect(
          tester
              .widget<NoticeBox>(
                find.byKey(const Key('settingsDefaultMessage')),
              )
              .text,
          said,
        );
      }
    });
  });

  group('CHK-01d, "the possibility to select dark/light/system mode". '
      '$_sentence', () {
    for (final phone in Brightness.values) {
      testWidgets('with the phone in ${phone.name}: the phone, light and '
          'dark each apply at once, and are kept after a new start', (
        tester,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = phone;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final store = storeWithDisclaimerSkipped();
        await _open(tester, _data(_view(_two())), store: store);
        expect(_group<ThemeChoice>(tester), ThemeChoice.phone);
        expect(_brightness(tester), phone);
        for (final (choice, expected) in [
          (ThemeChoice.dark, Brightness.dark),
          (ThemeChoice.light, Brightness.light),
          (ThemeChoice.phone, phone),
          (ThemeChoice.dark, Brightness.dark),
        ]) {
          await _tap(tester, find.byKey(ValueKey('theme:${choice.name}')));
          expect(_group<ThemeChoice>(tester), choice);
          expect(_brightness(tester), expected, reason: choice.name);
        }
        await _open(tester, _data(_view(_two())), store: store);
        expect(_group<ThemeChoice>(tester), ThemeChoice.dark);
        expect(_brightness(tester), Brightness.dark);
      });
    }

    testWidgets('a choice that could not be kept stays applied and says so '
        '(decision D43 (i)); a choice kept clears the line', (tester) async {
      final store = storeWithDisclaimerSkipped();
      await _open(tester, _data(_view(_two())), store: store);
      store.failing = true;
      await _tap(tester, find.byKey(const ValueKey('theme:dark')));
      expect(_brightness(tester), Brightness.dark);
      expect(
        tester.widget<NoticeBox>(find.byKey(const Key('themeNotKept'))).text,
        _en.settingsNotKept,
      );
      store.failing = false;
      await _tap(tester, find.byKey(const ValueKey('theme:light')));
      expect(find.byKey(const Key('themeNotKept')), findsNothing);
    });
  });

  group('CHK-01e and PLAT-11, "the units (Metric / Imperial)". $_sentence '
      'PLAT-11: REQUIREMENTS.md, line 37: "Units: a setting, Metric or '
      'Imperial."', () {
    testWidgets('not chosen: neither is selected, and it says so; Metric, '
        'Imperial and Metric again are each recorded and shown', (
      tester,
    ) async {
      final data = _data(_view(_two()));
      await _open(tester, data);
      expect(_group<MeasurementSystem>(tester), isNull);
      expect(find.byKey(const Key('measurementNotChosen')), findsOneWidget);
      for (final system in [
        MeasurementSystem.metric,
        MeasurementSystem.imperial,
        MeasurementSystem.metric,
      ]) {
        await _tap(tester, find.byKey(ValueKey('measurement:${system.name}')));
        expect(
          data.diverSettings_.calls.last,
          'setMeasurementSystem(${system.name})',
        );
        data.diverSettings_.view = _view(_two(), system: system);
        data.diverSettings_.emit(DataChange({DataArea.settings}));
        await tester.pumpAndSettle();
        expect(_group<MeasurementSystem>(tester), system);
        expect(find.byKey(const Key('measurementNotChosen')), findsNothing);
      }
    });
  });

  testWidgets('under Metric or Imperial, always, the sentences of '
      'REQUIREMENTS.md, line 37, on the pressures and on what the Imperial '
      'setting changes (decision D44 (ae)): $_line37 The English note holds '
      'that sentence word for word, and each of the five languages names the '
      'pounds by their symbol', (tester) async {
    final quote = RegExp(r'^L37: "(.*)"$').firstMatch(_line37)![1]!;
    expect(
      File('REQUIREMENTS.md').readAsLinesSync()[36],
      contains(quote),
      reason: 'REQUIREMENTS.md line 37 does not hold the quote',
    );
    expect(_en.settingsMeasurementNote, contains(quote));
    // The symbol between the brackets of the sentence.
    final symbol = RegExp(r'\((\w+)\)\.$').firstMatch(quote)![1]!;
    for (final language in AppLocalizations.supportedLocales) {
      expect(
        lookupAppLocalizations(language).settingsMeasurementNote,
        contains('($symbol)'),
        reason: '$language',
      );
    }
    for (final system in [null, MeasurementSystem.imperial]) {
      await _open(tester, _data(_view(_two(), system: system)));
      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: find.byKey(const Key('measurementNote')),
                matching: find.byType(Text),
              ),
            )
            .data,
        _en.settingsMeasurementNote,
      );
    }
  });

  group('CHK-01f, "and the language". $_sentence', () {
    testWidgets('a language chosen applies at once, with no restart, and is '
        'kept after a new start', (tester) async {
      final store = storeWithDisclaimerSkipped();
      await _open(tester, _data(_view(_two())), store: store);
      await _tap(tester, find.byKey(const ValueKey('language:french')));
      final fr = lookupAppLocalizations(const Locale('fr'));
      expect(find.text(fr.settingsTitle), findsOneWidget);
      expect(store.values[SettingKey.language], 'fr');
      await _open(tester, _data(_view(_two())), store: store);
      expect(find.text(fr.settingsTitle), findsOneWidget);
      expect(_group<LanguageChoice>(tester), LanguageChoice.french);
    });

    testWidgets('"the language of the phone" names it, and follows the phone '
        'when it changes while the application runs', (tester) async {
      tester.platformDispatcher.localesTestValue = [const Locale('de')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await _open(tester, _data(_view(_two())));
      final de = lookupAppLocalizations(const Locale('de'));
      expect(_group<LanguageChoice>(tester), LanguageChoice.phone);
      expect(
        find.text(de.settingsLanguagePhone(de.settingsLanguageGerman)),
        findsOneWidget,
      );
      tester.platformDispatcher.localesTestValue = [const Locale('fr')];
      await tester.pumpAndSettle();
      final fr = lookupAppLocalizations(const Locale('fr'));
      expect(find.text(fr.settingsTitle), findsOneWidget);
      expect(
        find.text(fr.settingsLanguagePhone(fr.settingsLanguageFrench)),
        findsOneWidget,
      );
    });

    testWidgets('a language chosen apart from the phone\'s: the phone\'s '
        'name still follows the phone', (tester) async {
      tester.platformDispatcher.localesTestValue = [const Locale('pl')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await _open(tester, _data(_view(_two())));
      await _tap(tester, find.byKey(const ValueKey('language:english')));
      expect(
        find.text(_en.settingsLanguagePhone(_en.settingsLanguagePolish)),
        findsOneWidget,
      );
      tester.platformDispatcher.localesTestValue = [const Locale('es')];
      await tester.pumpAndSettle();
      expect(
        find.text(_en.settingsLanguagePhone(_en.settingsLanguageSpanish)),
        findsOneWidget,
      );
    });

    testWidgets('a language that could not be kept stays applied and says '
        'so (decision D43 (i))', (tester) async {
      final store = storeWithDisclaimerSkipped();
      await _open(tester, _data(_view(_two())), store: store);
      store.failing = true;
      await _tap(tester, find.byKey(const ValueKey('language:german')));
      final de = lookupAppLocalizations(const Locale('de'));
      expect(find.text(de.settingsTitle), findsOneWidget);
      expect(
        tester.widget<NoticeBox>(find.byKey(const Key('languageNotKept'))).text,
        de.settingsNotKept,
      );
    });
  });

  group('the line on translations (text TX9; decision D44 (p))', () {
    testWidgets('under Spanish, German and Polish, always, each in the '
        'language of its option, in the colours of an info; never under '
        'English or French', (tester) async {
      await _open(tester, _data(_view(_two())));
      final info = Theme.of(tester.element(find.byType(SettingsScreen)))
          .extension<WarningLevelColours>()!
          .info;
      final lines = {
        for (final choice in LanguageChoice.values)
          if (find
              .byKey(ValueKey('translationLine:${choice.name}'))
              .evaluate()
              .isNotEmpty)
            choice: tester.widget<NoticeBox>(
              find.byKey(ValueKey('translationLine:${choice.name}')),
            ),
      };
      expect(lines.keys.toSet(), {
        LanguageChoice.spanish,
        LanguageChoice.german,
        LanguageChoice.polish,
      });
      for (final MapEntry(key: choice, value: box) in lines.entries) {
        expect(
          box.text,
          lookupAppLocalizations(Locale(choice.storageName!)).translationNotice,
        );
        expect(box.style, info);
      }
    });

    for (final (phone, shown) in [('es', true), ('fr', false)]) {
      testWidgets('the phone in $phone: the line is ${shown ? '' : 'not '}'
          'under "the language of the phone"', (tester) async {
        tester.platformDispatcher.localesTestValue = [Locale(phone)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await _open(tester, _data(_view(_two())));
        final line = find.byKey(const ValueKey('translationLine:phone'));
        expect(line, shown ? findsOneWidget : findsNothing);
        if (shown) {
          expect(
            tester.widget<NoticeBox>(line).text,
            lookupAppLocalizations(Locale(phone)).translationNotice,
          );
        }
      });
    }
  });

  group('the theme and the language never wait for the database (decision '
      'D45 (b))', () {
    testWidgets('while the settings are read: the spinner in place, and the '
        'theme applies', (tester) async {
      final data = _data(_view(_two()));
      data.diverSettings_.holdReads = Completer<void>();
      await _open(tester, data, settle: false);
      expect(find.byKey(const Key('settingsLoading')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('theme:dark')));
      // The theme changes with an animation of material_ui.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_brightness(tester), Brightness.dark);
      data.diverSettings_.holdReads!.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settingsLoading')), findsNothing);
      expect(find.byKey(const Key('settingsName')), findsOneWidget);
    });

    testWidgets('data that cannot be opened: the failure in place of the '
        'diver\'s settings, and the theme and the language still work', (
      tester,
    ) async {
      final data = FixedApplicationData(
        failure: const ApplicationDataException(DataStage.database, 'fixture'),
      );
      await _open(tester, data);
      expect(
        tester
            .widget<NoticeBox>(find.byKey(const Key('settingsDataFailure')))
            .text,
        _en.dataFailureText,
      );
      expect(find.byKey(const Key('settingsName')), findsNothing);
      expect(find.byType(RadioGroup<MeasurementSystem>), findsNothing);
      await _tap(tester, find.byKey(const ValueKey('theme:dark')));
      expect(_brightness(tester), Brightness.dark);
      await _tap(tester, find.byKey(const ValueKey('language:polish')));
      expect(
        find.text(lookupAppLocalizations(const Locale('pl')).settingsTitle),
        findsOneWidget,
      );
    });

    testWidgets('a read that failed says so and "Try again" reads again', (
      tester,
    ) async {
      final data = _data(_view(_two()));
      data.diverSettings_.readFailure = StateError('fixture');
      await _open(tester, data);
      expect(find.text(_en.settingsReadFailed), findsOneWidget);
      data.diverSettings_.readFailure = null;
      await _tap(tester, find.text(_en.commonTryAgain));
      expect(find.byKey(const Key('settingsName')), findsOneWidget);
    });
  });

  testWidgets('a screen reader reads the settings in the order they are '
      'drawn: each heading before its field, a sentence after the choices it '
      'speaks of (decision D56 (a)); each group of choices is read with its '
      'heading as its label (decision D56 (g))', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, _data(_view(_two())));
    expect(_readingOrder(tester), [
      ..._readUpToTheUnits(),
      'Fixture unit one\nFixture model\n${_en.homeDefaultUnit}',
      'Fixture unit two\nFixture other model',
      _en.settingsAddUnit,
      '# ${_en.settingsDefaultHeader}',
      'group: ${_en.settingsDefaultHeader}',
      'Fixture unit one\nFixture model',
      'Fixture unit two\nFixture other model',
      _en.settingsDefaultNoneChosen,
      ..._readFromTheTheme(),
    ]);
    semantics.dispose();
  });

  testWidgets('a screen reader reads the settings in the order they are '
      'drawn with ONE unit and none archived, the most common state: the row '
      'of the unit is a node of its own, read after the heading "Your '
      'units", and no heading or sentence is read as a part of a row '
      '(decision D56 (a); accessibility review of the correction, Must 1)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final one = [fixtureUnit(id: 1, name: 'Fixture unit one')];
    await _open(tester, _data(_view(one)));
    expect(_readingOrder(tester), [
      ..._readUpToTheUnits(),
      'Fixture unit one\nFixture model\n${_en.homeDefaultUnit}',
      _en.settingsAddUnit,
      '# ${_en.settingsDefaultHeader}',
      _en.settingsDefaultOnly('Fixture unit one'),
      ..._readFromTheTheme(),
    ]);
    semantics.dispose();
  });

  testWidgets('a screen reader reads the settings in the order they are '
      'drawn with no unit and none archived (decision D56 (a))', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, _data(_view(const [])));
    expect(_readingOrder(tester), [
      ..._readUpToTheUnits(),
      _en.settingsNoUnit,
      _en.settingsAddUnit,
      ..._readFromTheTheme(),
    ]);
    semantics.dispose();
  });

  testWidgets('a screen reader reads the settings in the order they are '
      'drawn with no unit and one archived: the row of the archived units is '
      'a node of its own (decision D56 (a))', (tester) async {
    final semantics = tester.ensureSemantics();
    final archived = [
      fixtureUnit(
        id: 3,
        name: 'Fixture archived unit',
        archivedOn: CalendarDate(2026, 1, 2),
      ),
    ];
    await _open(tester, _data(_view(const []), archived: archived));
    expect(_readingOrder(tester), [
      ..._readUpToTheUnits(),
      _en.settingsNoUnit,
      _en.settingsAddUnit,
      _en.settingsArchivedUnits(1),
      ..._readFromTheTheme(),
    ]);
    semantics.dispose();
  });

  testWidgets('the levels of the cell types open from the settings, and '
      'back comes back; the reminders say one sentence (decision D44 (r))', (
    tester,
  ) async {
    await _open(tester, _data(_view(_two())));
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const Key('remindersText')),
              matching: find.byType(Text),
            ),
          )
          .data,
      _en.settingsRemindersText,
    );
    await _tap(tester, find.byKey(const Key('openLevels')));
    expect(find.byType(LevelsScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
