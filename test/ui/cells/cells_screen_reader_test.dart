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

// The date fields and the heads of the screens of the cells as a screen
// reader reads them, and how a refused date is said (decision D56 (a), (b),
// (c) and (g); the reviews wave-3-review-hi-a11y.md, I1, I3, "The red of
// the date errors", FI12, and wave-3-review-i-cells.md, S2): a date field is
// read by its name and its form, never by its form alone, and its calendar
// button names it; the head of the screen of a cell is read in the order
// drawn; the error under a date field is neutral, with an icon, readable in
// the four themes, and says which part of the date is wrong, also for a
// manufacture date. INVENTED units, cells and cell types held in memory
// (test/support/units_fixtures.dart); every date is a TEST FIXTURE.
import 'dart:async';

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/units_routes.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/units_parts.dart';
import 'package:universal_ccr_checklist/widgets/date_field/date_field.dart';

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

/// Opens [open] on [units] from the home screen.
Future<void> _open(
  WidgetTester tester,
  RecordingUnits units,
  Future<void> Function(BuildContext context) open,
) async {
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    clock: _now,
  );
  unawaited(open(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
}

/// The text field inside the field [key].
Finder _input(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

/// The node that a screen reader reads for the date field [key].
SemanticsNode _fieldNode(WidgetTester tester, String key) =>
    tester.getSemantics(_input(key));

/// The new cell at position 3 of the unit 7.
Future<RecordingUnits> _openNewCell(WidgetTester tester) async {
  final units = fixtureCellUnits(units: [fixtureFullUnitDetail()]);
  await _open(tester, units, (c) => UnitsRoutes.openNewCell(c, 7, 3));
  return units;
}

/// Types [text] in the field [key] and leaves it, so that its error shows.
Future<void> _typeAndLeave(WidgetTester tester, String key, String text) async {
  await typeScrolled(tester, _input(key), text);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

void main() {
  group('a date field is read by its name and its form (I1)', () {
    testWidgets('on the form of a new cell: the manufacture date and the '
        'installation date, each with a calendar button that names it', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _tall(tester);
      await _openNewCell(tester);
      for (final (key, heading, form) in [
        ('cellMade', _en.cellManufactureLabel, _en.cellManufactureHint),
        ('cellInstalled', _en.cellInstallationLabel, _en.cellDateHint),
      ]) {
        final node = _fieldNode(tester, key);
        expect(
          node,
          isSemantics(
            label: _en.cellDateFieldSpoken(heading, form),
            isTextField: true,
          ),
          reason: key,
        );
        // Never by its form alone, nor as "Date".
        expect(node.label, isNot(form));
        expect(node.label, isNot(_en.cellDateFieldLabel));
        final calendar = find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byTooltip(_en.cellDateCalendar(heading)),
        );
        expect(calendar, findsOneWidget, reason: key);
      }
      // The heading and the form drawn above are not read a second time.
      final read = readLabels(tester, find.byType(Scaffold).last);
      expect(read, isNot(contains(_en.cellInstallationLabel)));
      expect(read, isNot(contains(_en.cellManufactureLabel)));
      expect(read, isNot(contains(_en.cellDateHint)));
      semantics.dispose();
    });

    testWidgets('with a refused date, the field keeps its name and reads its '
        'error with it', (tester) async {
      final semantics = tester.ensureSemantics();
      _tall(tester);
      await _openNewCell(tester);
      await _typeAndLeave(tester, 'cellInstalled', '2026-13-01');
      final node = _fieldNode(tester, 'cellInstalled');
      // Its name first, then its error, in its node (decision D58 (c)).
      expect(
        node.label,
        '${_en.cellDateFieldSpoken(_en.cellInstallationLabel, _en.cellDateHint)}'
        '\n${_en.cellDateErrorMonth}',
      );
      semantics.dispose();
    });

    testWidgets('on the change of a cell: the date of the change and the '
        'manufacture date of the new cell', (tester) async {
      final semantics = tester.ensureSemantics();
      _tall(tester);
      await _open(
        tester,
        fixtureCellUnits(units: [fixtureFullUnitDetail()]),
        (c) => UnitsRoutes.openChangeCell(c, 7, 1),
      );
      for (final (key, heading, form) in [
        ('changeDate', _en.cellChangeDateLabel, _en.cellDateHint),
        ('changeMade', _en.cellNewManufactureLabel, _en.cellManufactureHint),
      ]) {
        expect(
          _fieldNode(tester, key).label,
          _en.cellDateFieldSpoken(heading, form),
          reason: key,
        );
        expect(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byTooltip(_en.cellDateCalendar(heading)),
          ),
          findsOneWidget,
          reason: key,
        );
      }
      semantics.dispose();
    });

    testWidgets('on the removal of a cell: the removal date', (tester) async {
      final semantics = tester.ensureSemantics();
      _tall(tester);
      await _open(
        tester,
        fixtureCellUnits(cells: [fixtureFullCellDetail()]),
        (c) => UnitsRoutes.openRemoveCell(c, 71),
      );
      expect(
        _fieldNode(tester, 'removalDate').label,
        _en.cellDateFieldSpoken(_en.cellRemovalLabel, _en.cellDateHint),
      );
      expect(
        find.byTooltip(_en.cellDateCalendar(_en.cellRemovalLabel)),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });

  testWidgets('the head of the screen of a cell is read the cell first, '
      'then the kind of its type and its unit, each line a node of its '
      'own, in the order drawn (I3)', (tester) async {
    final semantics = tester.ensureSemantics();
    _tall(tester);
    await _open(
      tester,
      fixtureCellUnits(cells: [fixtureFullCellDetail()]),
      (c) => UnitsRoutes.openCell(c, 71),
    );
    final keys = ['cellName', 'cellKind', 'cellUnit'];
    for (final key in keys) {
      expect(find.byKey(Key(key)), findsOneWidget, reason: key);
    }
    final lines = [
      for (final key in keys) tester.widget<Text>(find.byKey(Key(key))).data!,
    ];
    final tops = [
      for (final key in keys) tester.getTopLeft(find.byKey(Key(key))).dy,
    ];
    expect([...tops]..sort(), tops);
    final read = readLabels(tester, find.byType(Scaffold).last);
    for (final line in lines) {
      expect(read.where((l) => l == line), hasLength(1), reason: line);
    }
    final order = [for (final line in lines) read.indexOf(line)];
    expect([...order]..sort(), order);
    expect(
      tester.getSemantics(find.byKey(const Key('cellName'))),
      isSemantics(label: lines.first, isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('the days of the age limits are read after their heading, '
      'each limit a node of its own, its lines in the order drawn; every '
      'date and level drawn is read once, none missing (decision D58 (a))', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    _tall(tester);
    // Several limits, the first one edited by the diver (TEST FIXTURE).
    await _open(
      tester,
      fixtureCellUnits(cells: [fixtureFullCellDetail()]),
      (c) => UnitsRoutes.openCell(c, 71),
    );
    final area = find.byKey(const Key('cellAgeLimits'));
    final limits = find.descendant(
      of: area,
      matching: find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('ageLimit:'),
      ),
    );
    expect(limits.evaluate().length, greaterThan(1));
    // What is drawn, limit by limit, in the order drawn.
    final drawn = [
      for (final limit in limits.evaluate())
        [
          for (final t in tester.widgetList<Text>(
            find.descendant(
              of: find.byWidget(limit.widget),
              matching: find.byType(Text),
            ),
          ))
            t.data!,
        ],
    ];
    expect(
      drawn.first.first,
      _en.cellDatesFromInstallationEdited,
      reason: 'the mark of an edited limit is drawn',
    );
    final tops = [
      for (final limit in limits.evaluate())
        tester.getTopLeft(find.byWidget(limit.widget)).dy,
    ];
    expect([...tops]..sort(), tops);
    final read = readLabels(tester, find.byType(Scaffold).last);
    final heading = read.indexOf(_en.cellDatesHeader);
    expect(heading, isNot(-1));
    // Right after the heading, one node per limit, its lines in order.
    expect(read.sublist(heading + 1, heading + 1 + drawn.length), [
      for (final lines in drawn) lines.join('\n'),
    ]);
    // Every line that gives a date is read exactly as often as it is drawn.
    final day = RegExp(r'\d{4}-\d{2}-\d{2}');
    final readLines = [for (final label in read) ...label.split('\n')];
    for (final line in {
      for (final lines in drawn) ...lines.where(day.hasMatch),
    }) {
      expect(
        readLines.where((l) => l == line).length,
        drawn.expand((lines) => lines).where((l) => l == line).length,
        reason: line,
      );
    }
    semantics.dispose();
  });

  testWidgets('the error under a date field is read once, in the node of '
      'its field after its name, announced as it appears (a live region), '
      'as the messages of the forms are; the drawn error is not a node of '
      'its own (decision D58 (c); faults N11, N12)', (tester) async {
    final semantics = tester.ensureSemantics();
    _tall(tester);
    await _openNewCell(tester);
    for (final (key, typed, heading, form, message) in [
      (
        'cellMade',
        '2026-1',
        _en.cellManufactureLabel,
        _en.cellManufactureHint,
        _en.cellManufactureErrorShape,
      ),
      (
        'cellInstalled',
        '2026-04-31',
        _en.cellInstallationLabel,
        _en.cellDateHint,
        _en.cellDateErrorDay,
      ),
    ]) {
      final spoken = _en.cellDateFieldSpoken(heading, form);
      expect(_fieldNode(tester, key).label, spoken, reason: key);
      expect(
        _fieldNode(tester, key),
        isNot(isSemantics(isLiveRegion: true)),
        reason: key,
      );
      await _typeAndLeave(tester, key, typed);
      final node = _fieldNode(tester, key);
      expect(node.label, '$spoken\n$message', reason: key);
      expect(node, isSemantics(isLiveRegion: true), reason: key);
      final read = readLabels(tester, find.byType(Scaffold).last);
      expect(
        [
          for (final label in read)
            ...label.split('\n').where((l) => l == message),
        ],
        hasLength(1),
        reason: key,
      );
    }
    semantics.dispose();
  });

  testWidgets('the error under a date field has the look of the message of '
      'a form: the same text style, the same icon size, the same space '
      'from its icon, and it starts at the left edge of its field as that '
      'message does (decision D58 (c))', (tester) async {
    _tall(tester);
    await _openNewCell(tester);
    await tapScrolled(tester, find.byKey(const Key('saveCell')));
    await _typeAndLeave(tester, 'cellInstalled', '2026-04-31');
    final form = find.byType(FieldMessage);
    final date = find.descendant(
      of: find.byKey(const Key('cellInstalled')),
      matching: find.byType(DateFieldMessage),
    );
    expect(form, findsOneWidget);
    expect(date, findsOneWidget);
    Text text(Finder of) => tester.widget<Text>(
      find.descendant(of: of, matching: find.byType(Text)),
    );
    Finder icon(Finder of) =>
        find.descendant(of: of, matching: find.byIcon(neutralIcon));
    expect(text(date).style, text(form).style);
    expect(tester.getSize(icon(date)), tester.getSize(icon(form)));
    double gap(Finder of) =>
        tester
            .getTopLeft(find.descendant(of: of, matching: find.byType(Text)))
            .dx -
        tester.getTopRight(icon(of)).dx;
    expect(gap(date), gap(form));
    expect(
      tester.getTopLeft(icon(date)).dx,
      tester.getTopLeft(_input('cellInstalled')).dx,
    );
    expect(
      tester.getTopLeft(icon(form)).dx,
      tester.getTopLeft(_input('cellInstalled')).dx,
    );
  });

  testWidgets('the group of the cell types is read with its heading and '
      'with what is missing in it; a manufacture date after the '
      'installation date is said with the manufacture field', (tester) async {
    final semantics = tester.ensureSemantics();
    _tall(tester);
    await _openNewCell(tester);
    await typeScrolled(tester, _input('cellMade'), '2026-09');
    await typeScrolled(tester, _input('cellInstalled'), '2026-08-01');
    await tapScrolled(tester, find.byKey(const Key('saveCell')));
    expect(
      tester.getSemantics(find.byType(RadioGroup<int>)),
      isSemantics(
        label: '${_en.cellTypeLabel}\n${_en.cellChooseType}',
        isLiveRegion: true,
      ),
    );
    final made = _fieldNode(tester, 'cellMade');
    expect(made.label, contains(_en.cellManufactureAfterInstallation));
    expect(
      made.label,
      startsWith(
        _en.cellDateFieldSpoken(
          _en.cellManufactureLabel,
          _en.cellManufactureHint,
        ),
      ),
    );
    expect(made, isSemantics(isLiveRegion: true));
    semantics.dispose();
  });

  testWidgets('FI12: a question before a cell is deleted keeps its two '
      'answers 24 dp apart, on two rows (rule R1.5 of '
      'docs/step-5/research/uiux.md)', (tester) async {
    await _open(
      tester,
      fixtureCellUnits(cells: [fixtureRemovedCellDetail()]),
      (c) => UnitsRoutes.openCell(c, 77),
    );
    for (final (button, keep, confirm) in [
      ('deleteCell', 'keepCell', 'confirmDeleteCell'),
      ('putBackCell', 'keepRemoved', 'confirmPutBack'),
    ]) {
      await tapScrolled(tester, find.byKey(Key(button)));
      final kept = tester.getRect(find.byKey(Key(keep)));
      final confirmed = tester.getRect(find.byKey(Key(confirm)));
      expect(confirmed.top - kept.bottom, greaterThanOrEqualTo(24));
      await tester.tap(find.byKey(Key(keep)));
      await tester.pumpAndSettle();
    }
  });

  group('the error under a date field (decision D44 (ad))', () {
    for (final (name, brightness, highContrast, theme) in [
      ('light', Brightness.light, false, AppThemes.light),
      ('dark', Brightness.dark, false, AppThemes.dark),
      (
        'light, high contrast',
        Brightness.light,
        true,
        AppThemes.lightHighContrast,
      ),
      (
        'dark, high contrast',
        Brightness.dark,
        true,
        AppThemes.darkHighContrast,
      ),
    ]) {
      testWidgets('in the $name theme: neutral, with its icon, never in the '
          'red of the critical level, and readable, in both kinds of date '
          'field', (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(highContrast: highContrast);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        final semantics = tester.ensureSemantics();
        _tall(tester);
        await _openNewCell(tester);
        await _typeAndLeave(tester, 'cellMade', '2026-1');
        await _typeAndLeave(tester, 'cellInstalled', '2026-13-01');
        final scheme = Theme.of(tester.element(find.byType(Scaffold).last))
            .colorScheme;
        expect(scheme, theme.colorScheme);
        for (final (key, message) in [
          ('cellMade', _en.cellManufactureErrorShape),
          ('cellInstalled', _en.cellDateErrorMonth),
        ]) {
          final shown = find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(DateFieldMessage),
          );
          expect(shown, findsOneWidget, reason: key);
          expect(tester.widget<DateFieldMessage>(shown).text, message);
          final text = tester.widget<Text>(
            find.descendant(of: shown, matching: find.text(message)),
          );
          expect(text.style?.color, scheme.onSurface, reason: key);
          expect(text.style?.color, isNot(scheme.error), reason: key);
          final icon = find.descendant(
            of: shown,
            matching: find.byIcon(neutralIcon),
          );
          expect(icon, findsOneWidget, reason: key);
          expect(tester.widget<Icon>(icon).color, scheme.onSurface);
          // The border, the label and the cursor of the field are drawn in
          // the colour that the field gives as its error: the neutral one.
          expect(
            Theme.of(tester.element(_input(key))).colorScheme.error,
            scheme.onSurface,
            reason: key,
          );
        }
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            CustomMinimumContrastGuideline(
              finder: find.descendant(
                of: find.byType(DateFieldMessage),
                matching: find.byType(Text),
              ),
              minimumRatio: 4.5,
            ),
          ),
        );
        semantics.dispose();
      });
    }

    testWidgets('a manufacture date of the right form says which part is '
        'wrong, as the installation date does; the form only when the form '
        'is wrong (S2)', (tester) async {
      _tall(tester);
      await _openNewCell(tester);
      for (final (typed, message) in [
        ('2026-13', _en.cellDateErrorMonth),
        ('2026-00', _en.cellDateErrorMonth),
        ('2025-02-29', _en.cellDateErrorDay),
        ('2026-04-31', _en.cellDateErrorDay),
        ('0000-05', _en.cellDateErrorYear),
        ('2026-1', _en.cellManufactureErrorShape),
        ('08/2026', _en.cellManufactureErrorShape),
      ]) {
        await _typeAndLeave(tester, 'cellMade', typed);
        expect(
          find.descendant(
            of: find.byKey(const Key('cellMade')),
            matching: find.text(message),
          ),
          findsOneWidget,
          reason: typed,
        );
      }
      // The same parts on the installation date.
      for (final (typed, message) in [
        ('2026-13-01', _en.cellDateErrorMonth),
        ('2026-04-31', _en.cellDateErrorDay),
      ]) {
        await _typeAndLeave(tester, 'cellInstalled', typed);
        expect(
          find.descendant(
            of: find.byKey(const Key('cellInstalled')),
            matching: find.text(message),
          ),
          findsOneWidget,
          reason: typed,
        );
      }
    });
  });

  testWidgets('a refused manufacture date saves nothing (the parts said '
      'above refuse the text as the form did)', (tester) async {
    final units = await _openNewCell(tester);
    await tapScrolled(tester, find.byKey(const ValueKey('type:fixture.CT')));
    await typeScrolled(tester, _input('cellMade'), '2026-13');
    await tapScrolled(tester, find.byKey(const Key('saveCell')));
    expect(units.addedCells, isEmpty);
    expect(find.text(_en.cellDateErrorMonth), findsOneWidget);
  });

  testWidgets('a cell entered with a manufacture month alone keeps the words '
      'of a month, not those of a day, where the two differ (French; fault '
      'R9; decision D56 (h))', (tester) async {
    final cell = fixtureCellDetail(
      fixtureCellWith(
        id: 92,
        unitId: 7,
        position: 1,
        manufactureDate: ManufactureDate.month(2026, 8),
      ),
      unit: fixtureFullUnitDetail().today.unit,
    );
    final fr = lookupAppLocalizations(const Locale('fr'));
    // The test means something only where the two texts differ.
    expect(fr.cellMadeOn('2026-08'), isNot(fr.cellMadeOnDay('2026-08')));
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: fixtureCellUnits(cells: [cell])),
      clock: _now,
      locale: const Locale('fr'),
    );
    unawaited(
      UnitsRoutes.openCell(tester.element(find.byType(HomeScreen)), 92),
    );
    await tester.pumpAndSettle();
    expect(find.text(fr.cellMadeOn('2026-08')), findsOneWidget);
    expect(find.text(fr.cellMadeOnDay('2026-08')), findsNothing);
  });

  testWidgets('a cell entered with a calendar date as its manufacture date '
      'keeps the words of a day, not those of a month (decision D56 (h))', (
    tester,
  ) async {
    final cell = fixtureCellDetail(
      fixtureCellWith(
        id: 91,
        unitId: 7,
        position: 1,
        manufactureDate: ManufactureDate.day(CalendarDate(2026, 8, 28)),
      ),
      unit: fixtureFullUnitDetail().today.unit,
    );
    final fr = lookupAppLocalizations(const Locale('fr'));
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: fixtureUnitsData(units: fixtureCellUnits(cells: [cell])),
      clock: _now,
      locale: const Locale('fr'),
    );
    unawaited(
      UnitsRoutes.openCell(tester.element(find.byType(HomeScreen)), 91),
    );
    await tester.pumpAndSettle();
    expect(find.text(fr.cellMadeOnDay('2026-08-28')), findsOneWidget);
    expect(find.text(fr.cellMadeOn('2026-08-28')), findsNothing);
  });
}
