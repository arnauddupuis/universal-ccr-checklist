// A write of the screens of the units that runs (decision D56 (e); the
// review wave-3-review-hi-a11y.md, "Wave 4: show that a save runs"): while
// it runs, the button that sent it is disabled and says so, a second touch
// and the done key of the keyboard write nothing more, back waits; once it
// ends, it was written once. Each write of the fake is held until the test
// lets it go (RecordingUnits.holdWrites). INVENTED units and models held in
// memory (test/support/units_fixtures.dart).
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/units_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/units/new_unit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_edit_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// Starts the application on [units], each write held.
Future<RecordingUnits> _start(WidgetTester tester, RecordingUnits units) async {
  units.holdWrites = Completer<void>();
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: units),
    clock: _now,
  );
  return units;
}

Future<void> _openFromHome(
  WidgetTester tester,
  Future<void> Function(BuildContext context) open,
) async {
  unawaited(open(tester.element(find.byType(HomeScreen))));
  await tester.pumpAndSettle();
}

RecordingUnits _with(List<UnitDetail> details) =>
    RecordingUnits()..units = {for (final d in details) d.today.unit.id: d};

/// Lets the held write go.
Future<void> _release(WidgetTester tester, RecordingUnits units) async {
  units.holdWrites!.complete();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the creation of a unit: one unit, never two, however often '
      '"Create the unit" or the done key is pressed while it is written', (
    tester,
  ) async {
    final units = await _start(tester, RecordingUnits());
    await _openFromHome(tester, AppNavigation.openNewUnit);
    await tapScrolled(
      tester,
      find.byKey(const ValueKey('newUnitModel:fixture-three')),
    );
    await typeScrolled(tester, find.byKey(const Key('unitName')), 'Fixture');
    await tapScrolled(tester, find.byKey(const Key('createUnit')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('createUnit'),
      running: _en.unitSaving,
      screen: NewUnitScreen,
      field: find.byKey(const Key('unitName')),
    );
    await _release(tester, units);
    expect(units.added, hasLength(1));
    expect(units.writesAsked, 1);
    // Created: its screen takes the place of the form.
    expect(find.byType(NewUnitScreen), findsNothing);
    expect(find.byType(UnitScreen), findsOneWidget);
  });

  testWidgets('the correction of a unit: one write; back waits, then the '
      'form closes once the correction is kept', (tester) async {
    final units = await _start(tester, _with([fixtureArchivedUnitDetail()]));
    await _openFromHome(tester, (c) => AppNavigation.openUnit(c, 8));
    await tapScrolled(tester, find.byKey(const Key('correctUnit')));
    await typeScrolled(tester, find.byKey(const Key('unitName')), 'Renamed');
    await tapScrolled(tester, find.byKey(const Key('saveUnit')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('saveUnit'),
      running: _en.unitSaving,
      screen: UnitEditScreen,
      field: find.byKey(const Key('unitName')),
    );
    await _release(tester, units);
    expect(units.corrections, hasLength(1));
    expect(find.byType(UnitEditScreen), findsNothing);
    expect(find.byType(UnitScreen), findsOneWidget);
  });

  testWidgets('the archive of a unit: one write, and no other write of the '
      'screen is offered while it runs', (tester) async {
    final units = await _start(
      tester,
      _with([fixtureUnitDetail(fixtureUnitWith(id: 3))]),
    );
    await _openFromHome(tester, (c) => AppNavigation.openUnit(c, 3));
    await tapScrolled(tester, find.byKey(const Key('archiveUnit')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('archiveUnit'),
      running: _en.unitSaving,
      screen: UnitScreen,
    );
    // "Delete the unit" waits too.
    final delete = find.descendant(
      of: find.byKey(const Key('deleteUnit')),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(tester.widget<ButtonStyleButton>(delete).onPressed, isNull);
    await _release(tester, units);
    expect(units.calls, ['archiveUnit(3, 2026-12-07)']);
    expect(units.writesAsked, 1);
  });

  testWidgets('the deletion of a unit, confirmed: one write; back waits, '
      'then the screen of the unit closes and the home screen stays', (
    tester,
  ) async {
    final units = await _start(tester, _with([fixtureArchivedUnitDetail()]));
    await _openFromHome(tester, (c) => AppNavigation.openUnit(c, 8));
    await tapScrolled(tester, find.byKey(const Key('deleteUnit')));
    await tapScrolled(tester, find.byKey(const Key('confirmDeleteUnit')));
    await expectWriteHeld(
      tester,
      units,
      button: const Key('deleteUnit'),
      running: _en.unitDeleting,
      screen: UnitScreen,
    );
    await _release(tester, units);
    expect(units.calls, ['deleteUnit(8)']);
    expect(units.writesAsked, 1);
    expect(find.byType(UnitScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
