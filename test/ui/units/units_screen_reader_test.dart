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

// What a screen reader reads on the screens of the units (decision D56 (a)
// and (g); the review wave-3-review-hi-a11y.md, I3, "Labels with their
// context", "Errors tied to their field" and its faults FI1, FI3, FI9,
// FI10, FI13): the head of the screen of a unit in the order drawn, each
// line a node of its own; the buttons repeated at each position with their
// position; each group of choices with its heading; "Fitted" and "Not
// fitted" with the name of their option; a message of what is missing read
// with its field, as a live region; the headings, the outcome of a write,
// the icon of a message and the gap of the question before a deletion.
// INVENTED units and models held in memory (test/support/units_fixtures.dart).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/units_parts.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// A tall view, so that the whole screen is built and read.
void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 6000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Opens the screen of the unit [unitId] of [units].
Future<void> _openUnit(
  WidgetTester tester,
  RecordingUnits units,
  int unitId,
) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    clock: _now,
  );
  unawaited(
    AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
  );
  await tester.pumpAndSettle();
  expect(find.byType(UnitScreen), findsOneWidget);
}

/// Opens the creation of a unit on the invented models.
Future<void> _openNew(WidgetTester tester) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(),
    clock: _now,
  );
  unawaited(AppNavigation.openNewUnit(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
  expect(find.byType(NewUnitScreen), findsOneWidget);
}

RecordingUnits _with(List<UnitDetail> details) =>
    RecordingUnits()..units = {for (final d in details) d.today.unit.id: d};

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

final Finder _screen = find.byType(Scaffold).last;

void main() {
  testWidgets('the head of the screen of a unit is read name first, then '
      'its model, its number of cells and its options, each line a node of '
      'its own, in the order drawn (I3)', (tester) async {
    final semantics = tester.ensureSemantics();
    _tall(tester);
    await _openUnit(tester, _with([fixtureFullUnitDetail()]), 7);
    final lines = [
      _text(tester, 'unitName'),
      _text(tester, 'unitModel'),
      _en.unitCellCount(4),
      _text(tester, 'unitOptions'),
    ];
    expect(_text(tester, 'unitCellCount'), lines[2]);
    // Drawn in this order, top to bottom.
    final tops = [
      for (final key in [
        'unitName',
        'unitModel',
        'unitCellCount',
        'unitOptions',
      ])
        tester.getTopLeft(find.byKey(Key(key))).dy,
    ];
    expect([...tops]..sort(), tops);
    final read = readLabels(tester, _screen);
    for (final line in lines) {
      // A node whose label is the line alone: never merged with another.
      expect(read.where((l) => l == line), hasLength(1), reason: line);
    }
    expect([
      for (final line in lines) read.indexOf(line),
    ], [for (final line in lines) read.indexOf(line)]..sort());
    expect(
      nodeLabelled(tester, _screen, lines.first),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('"Enter the cell" and "Change the cell" are read with their '
      'position (decision D56 (g))', (tester) async {
    final semantics = tester.ensureSemantics();
    _tall(tester);
    await _openUnit(tester, _with([fixtureFullUnitDetail()]), 7);
    // The unit 7 has no cell at position 3, and cells at 1, 2, 4 and 5.
    Finder button(String key) => find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(
      tester.getSemantics(button('enterCell:3')),
      isSemantics(label: _en.unitEnterCellAt(3), isButton: true),
    );
    for (final p in [1, 2, 4, 5]) {
      expect(
        tester.getSemantics(button('changeCell:$p')),
        isSemantics(label: _en.cellChangeAt(p), isButton: true),
        reason: '$p',
      );
    }
    final read = readLabels(tester, _screen);
    expect(read, isNot(contains(_en.cellChange)));
    expect(read, isNot(contains(_en.unitEnterCell)));
    // What is drawn stays the short label.
    expect(find.text(_en.cellChange), findsNWidgets(4));
    semantics.dispose();
  });

  testWidgets('FI9: a heading of the screen of a unit is a heading for the '
      'screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    _tall(tester);
    await _openUnit(tester, _with([fixtureFullUnitDetail()]), 7);
    for (final heading in [_en.unitCellsHeader, _en.unitRemovedHeader]) {
      expect(
        nodeLabelled(tester, _screen, heading),
        isSemantics(isHeader: true),
        reason: heading,
      );
    }
    semantics.dispose();
  });

  testWidgets('FI13: the outcome of a write said under its button is '
      'announced as it appears', (tester) async {
    final semantics = tester.ensureSemantics();
    _tall(tester);
    final units = _with([
      fixtureUnitDetail(fixtureUnitWith(id: 3), checklistInProgress: true),
    ])..writeFailure = const DiverRefusedException(DiverRefusal.runInProgress);
    await _openUnit(tester, units, 3);
    await tapScrolled(tester, find.byKey(const Key('archiveUnit')));
    expect(
      tester.getSemantics(find.text(_en.refusalRunInProgress)),
      isSemantics(label: _en.refusalRunInProgress, isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('FI3: the question before deleting a unit keeps its two '
      'answers 24 dp apart, on two rows (rule R1.5 of '
      'docs/step-5/research/uiux.md)', (tester) async {
    await _openUnit(tester, _with([fixtureArchivedUnitDetail()]), 8);
    await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
    final keep = tester.getRect(find.byKey(const Key('keepUnit')));
    final delete = tester.getRect(find.byKey(const Key('confirmDeleteUnit')));
    expect(delete.top - keep.bottom, greaterThanOrEqualTo(24));
  });

  group('the creation of a unit', () {
    testWidgets('each group of choices is read with its heading, and what '
        'is missing in it with the group; the name field is read with what '
        'is missing in it, announced as it appears (FI10); a message has '
        'its neutral icon (FI1)', (tester) async {
      final semantics = tester.ensureSemantics();
      _tall(tester);
      await _openNew(tester);
      await tapScrolled(tester, find.byKey(const Key('createUnit')));
      // No model chosen: said with the group of the models.
      final models = tester.getSemantics(find.byType(RadioGroup<String>));
      expect(models.label, '${_en.unitModelLabel}\n${_en.unitChooseModel}');
      expect(models, isSemantics(isLiveRegion: true));
      // The name, said missing with its field.
      final name = tester.getSemantics(find.byKey(const Key('unitName')));
      expect(name, isSemantics(isTextField: true, isLiveRegion: true));
      expect(name.label, contains(_en.unitNameLabel));
      expect(name.label, contains(_en.refusalEmptyName));
      // FI1: each message has the neutral icon, in the colour of the text.
      for (final message in tester.widgetList<FieldMessage>(
        find.byType(FieldMessage),
      )) {
        final icon = find.descendant(
          of: find.byWidget(message),
          matching: find.byIcon(neutralIcon),
        );
        expect(icon, findsOneWidget, reason: message.text);
        final colour = tester.widget<Icon>(icon).color;
        expect(
          colour,
          Theme.of(tester.element(icon)).colorScheme.onSurface,
          reason: message.text,
        );
      }
      semantics.dispose();
    });

    testWidgets('"Fitted" and "Not fitted" are read with the name of their '
        'option, each option is a group read with that name, and the number '
        'of cells is a group read with its heading', (tester) async {
      final semantics = tester.ensureSemantics();
      _tall(tester);
      await _openNew(tester);
      await tapScrolled(
        tester,
        find.byKey(const ValueKey('newUnitModel:fixture-three-or-four')),
      );
      await tapScrolled(tester, find.byKey(const Key('createUnit')));
      expect(
        tester.getSemantics(find.byType(RadioGroup<int>)).label,
        _en.unitCellCountLabel,
      );
      final options = find.byType(OptionChoice);
      expect(options, findsNWidgets(2));
      for (final option in tester.widgetList<OptionChoice>(options)) {
        // The name drawn above the answers.
        final name = option.name;
        expect(
          find.descendant(of: find.byWidget(option), matching: find.text(name)),
          findsOneWidget,
        );
        expect(
          tester
              .getSemantics(
                find.descendant(
                  of: find.byWidget(option),
                  matching: find.byType(RadioGroup<bool>),
                ),
              )
              .label,
          '$name\n${_en.unitChooseOption}',
        );
        expect(
          tester.getSemantics(
            find.byKey(ValueKey('option:${option.optionKey}:fitted')),
          ),
          isSemantics(label: _en.unitOptionFittedOf(name)),
        );
        expect(
          tester.getSemantics(
            find.byKey(ValueKey('option:${option.optionKey}:notFitted')),
          ),
          isSemantics(label: _en.unitOptionNotFittedOf(name)),
        );
      }
      final read = readLabels(tester, _screen);
      expect(read, isNot(contains(_en.unitOptionFitted)));
      expect(read, isNot(contains(_en.unitOptionNotFitted)));
      // The name of an option is read once, as the label of its group: the
      // name drawn above the answers is not read a second time (fault N14).
      for (final option in tester.widgetList<OptionChoice>(options)) {
        expect(
          [
            for (final label in read)
              ...label.split('\n').where((l) => l == option.name),
          ],
          hasLength(1),
          reason: option.name,
        );
      }
      semantics.dispose();
    });
  });

  testWidgets('a refusal box says nothing by a colour alone: neutral, with '
      'its icon', (tester) async {
    final units = _with([
      fixtureUnitDetail(fixtureUnitWith(id: 3), checklistInProgress: true),
    ])..writeFailure = const DiverRefusedException(DiverRefusal.runInProgress);
    await _openUnit(tester, units, 3);
    await tapScrolled(tester, find.byKey(const Key('archiveUnit')));
    final box = find.descendant(
      of: find.byKey(const Key('archiveOutcome')),
      matching: find.byType(NoticeBox),
    );
    expect(tester.widget<NoticeBox>(box).style, isNull);
    expect(
      find.descendant(of: box, matching: find.byIcon(neutralIcon)),
      findsOneWidget,
    );
  });
}
