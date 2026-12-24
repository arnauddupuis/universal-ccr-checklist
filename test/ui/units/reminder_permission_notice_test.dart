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

// The notice of the permission of the notifications on the screen of a unit
// (lib/ui/units/unit_screen.dart, ReminderPermissionNotice; decision
// D78 (a), (b)), on INVENTED units held in memory and the reminders played
// by the test (FakeCellReminders): when it shows, what its two buttons do,
// where "Not now" and an ask that left the notifications not allowed are
// kept (ReminderPermissionAsks, in the frame), and what a screen reader
// hears. Through a started application: test/startup/reminder_permission_
// test.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/theme/app_theme.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';
import 'package:universal_ccr_checklist/ui/common/cell_reminders.dart';
import 'package:universal_ccr_checklist/ui/common/notice_box.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/units_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// D78 (a), from REQUIREMENTS.md, line 179 (CHK-19, the part "as a
/// notification": the application asks for the permission it needs).
const String _line179 =
    'REQUIREMENTS.md, line 179: "The warning is shown on the home screen, '
    'during the checklist and as a notification."';

/// TEST FIXTURE: the moment of the clock, an invented day.
DateTime _now() => DateTime(2026, 12, 7, 10);

/// TEST FIXTURES: statuses of the reminders.
const ReminderStatus _waiting = ReminderStatus(
  permission: ReminderPermission.notPermitted,
  waiting: 2,
);
const ReminderStatus _noneWaiting = ReminderStatus(
  permission: ReminderPermission.notPermitted,
  waiting: 0,
);
const ReminderStatus _permitted = ReminderStatus(
  permission: ReminderPermission.permitted,
  waiting: 0,
);

/// TEST FIXTURE: two invented units, 3 and 4, and the archived unit 8.
RecordingUnits _units() => RecordingUnits()
  ..units = {
    for (final d in [
      fixtureUnitDetail(fixtureUnitWith(id: 3, name: 'Fixture unit three')),
      fixtureUnitDetail(fixtureUnitWith(id: 4, name: 'Fixture unit four')),
      fixtureArchivedUnitDetail(),
    ])
      d.today.unit.id: d,
  };

/// Starts the application with [reminders] on a tall view (the whole screen
/// of a unit is built).
Future<void> _start(WidgetTester tester, FakeCellReminders reminders) async {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: fixtureUnitsData(units: _units()),
    clock: _now,
    reminders: reminders,
  );
}

/// Opens the screen of the unit [unitId] on top of the home screen.
Future<void> _openUnit(WidgetTester tester, int unitId) async {
  unawaited(
    AppNavigation.openUnit(tester.element(find.byType(HomeScreen)), unitId),
  );
  await tester.pumpAndSettle();
  expect(find.byType(UnitScreen), findsOneWidget);
}

/// Leaves the screen shown, back to the one under it.
Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

final Finder _notice = find.byKey(const Key('reminderPermissionNotice'));
final Finder _allow = find.byKey(const Key('reminderPermissionAllow'));
final Finder _notNow = find.byKey(const Key('reminderPermissionNotNow'));

TextButton _button(WidgetTester tester, Finder finder) =>
    tester.widget<TextButton>(finder);

void main() {
  group('when the notice shows', () {
    for (final (status, shown, what) in [
      (ReminderStatus.unknown, false, 'not known yet (no pass has ended)'),
      (_permitted, false, 'permitted'),
      (_noneWaiting, false, 'not permitted, no reminder waiting'),
      (_waiting, true, 'not permitted, reminders waiting'),
    ]) {
      testWidgets('CHK-19 $_line179 The status $what: the notice '
          '${shown ? 'shows' : 'does not show'} (decisions D40 (l), D59 '
          '(f), D78 (a))', (tester) async {
        final reminders = FakeCellReminders(initial: status);
        await _start(tester, reminders);
        await _openUnit(tester, 3);
        expect(_notice, shown ? findsOneWidget : findsNothing);
        if (shown) {
          final box = tester.widget<NoticeBox>(_notice);
          expect(box.text, _en.reminderPermissionText);
          // The information style (decision D78 (a)).
          expect(
            box.style,
            AppThemes.light.extension<WarningLevelColours>()!.info,
          );
          expect(find.text(_en.reminderPermissionAllow), findsOneWidget);
          expect(find.text(_en.reminderPermissionNotNow), findsOneWidget);
        }
        expect(reminders.calls.where((c) => c == 'askPermission'), isEmpty);
      });
    }

    testWidgets('it sits above the heading of the cells; it follows the '
        'status: it goes by itself once the status says "permitted" (for '
        'instance allowed from a timed step) (decision D78 (b))', (
      tester,
    ) async {
      final reminders = FakeCellReminders(initial: _waiting);
      await _start(tester, reminders);
      await _openUnit(tester, 3);
      expect(_notice, findsOneWidget);
      final heading = find.text(_en.unitCellsHeader);
      expect(
        tester.getTopLeft(_notice).dy,
        lessThan(tester.getTopLeft(heading).dy),
      );
      reminders.statusNotifier.value = _permitted;
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(reminders.calls.where((c) => c == 'askPermission'), isEmpty);
    });

    testWidgets('not on an archived unit (decision D78 (a))', (tester) async {
      final reminders = FakeCellReminders(initial: _waiting);
      await _start(tester, reminders);
      await _openUnit(tester, 8);
      expect(find.byKey(const Key('archivedNotice')), findsOneWidget);
      expect(_notice, findsNothing);
    });

    testWidgets('a new start shows it again (nothing is stored)', (
      tester,
    ) async {
      final reminders = FakeCellReminders(initial: _waiting);
      await _start(tester, reminders);
      await _openUnit(tester, 3);
      await tester.tap(_notNow);
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);
      await _start(tester, reminders);
      await _openUnit(tester, 3);
      expect(_notice, findsOneWidget);
    });
  });

  group('"Not now" (decisions D59 (f), D62 (d), D78 (a), (b))', () {
    testWidgets('asks nothing of the phone, and hides the notice of this '
        'unit and of every other until the next start, also once the screen '
        'is left and opened again', (tester) async {
      final reminders = FakeCellReminders(initial: _waiting);
      await _start(tester, reminders);
      await _openUnit(tester, 3);
      await tester.tap(_notNow);
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(reminders.calls.where((c) => c == 'askPermission'), isEmpty);

      await _back(tester);
      await _openUnit(tester, 4);
      expect(_notice, findsNothing);
      await _back(tester);
      await _openUnit(tester, 3);
      expect(_notice, findsNothing);
      expect(reminders.calls.where((c) => c == 'askPermission'), isEmpty);
    });

    testWidgets('the settings keep their button "Allow notifications": the '
        'diver came to ask (decision D78 (c))', (tester) async {
      final reminders = FakeCellReminders(initial: _waiting);
      await _start(tester, reminders);
      await _openUnit(tester, 3);
      await tester.tap(_notNow);
      await tester.pumpAndSettle();
      await _back(tester);
      await tester.tap(find.byKey(const Key('openSettings')));
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byKey(const Key('remindersAllow')), findsOneWidget);
    });
  });

  group('"Allow notifications" (decisions D59 (f), D62 (d), D78 (a))', () {
    testWidgets('two touches ask once; from the touch until the call '
        'completes, both buttons are disabled and the first says that it '
        'runs; once the status says "permitted", the notice goes', (
      tester,
    ) async {
      final reminders = FakeCellReminders(initial: _waiting);
      final answer = Completer<void>();
      reminders.onAskPermission = () async {
        await answer.future;
        reminders.statusNotifier.value = _permitted;
      };
      await _start(tester, reminders);
      await _openUnit(tester, 3);
      await tester.tap(_allow);
      await tester.pump();
      expect(_button(tester, _allow).onPressed, isNull);
      expect(_button(tester, _notNow).onPressed, isNull);
      expect(
        find.descendant(
          of: _allow,
          matching: find.text(_en.reminderPermissionAsking),
        ),
        findsOneWidget,
      );
      await tester.tap(_allow, warnIfMissed: false);
      await tester.pump();
      expect(reminders.calls.where((c) => c == 'askPermission'), hasLength(1));

      answer.complete();
      await tester.pumpAndSettle();
      expect(_notice, findsNothing);
      expect(reminders.calls.where((c) => c == 'askPermission'), hasLength(1));
    });

    testWidgets('after an ask that left the notifications not allowed (a '
        'refusal, or Android showed nothing), the notice of every unit is '
        'hidden until the next start, and the settings say that they are '
        'still not allowed and that they are turned on in the settings of '
        'Android: the same condition, though no status was told (decision '
        'D81)', (tester) async {
      final reminders = FakeCellReminders(initial: _waiting);
      // The phone answers nothing: the status stays "not permitted".
      await _start(tester, reminders);
      await _openUnit(tester, 3);
      await tester.tap(_allow);
      await tester.pumpAndSettle();
      expect(reminders.calls.where((c) => c == 'askPermission'), hasLength(1));
      expect(_notice, findsNothing);
      await _back(tester);
      await _openUnit(tester, 4);
      expect(_notice, findsNothing);
      await _back(tester);
      await tester.tap(find.byKey(const Key('openSettings')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('remindersRefused')), findsOneWidget);
      expect(find.text(_en.settingsRemindersRefused), findsOneWidget);
      expect(find.byKey(const Key('remindersAllow')), findsOneWidget);
      expect(reminders.calls.where((c) => c == 'askPermission'), hasLength(1));
    });
  });

  testWidgets('what a screen reader hears: the notice is read before the '
      'heading of the cells, its sentence, then "Allow notifications", then '
      '"Not now", each a node of its own (decisions D56 (a), D78)', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final reminders = FakeCellReminders(initial: _waiting);
    await _start(tester, reminders);
    await _openUnit(tester, 3);
    expect(find.bySemanticsLabel(_en.reminderPermissionText), findsOneWidget);
    expect(find.bySemanticsLabel(_en.reminderPermissionAllow), findsOneWidget);
    expect(find.bySemanticsLabel(_en.reminderPermissionNotNow), findsOneWidget);
    final labels = readLabels(tester, find.byType(UnitScreen));
    final sentence = labels.indexOf(_en.reminderPermissionText);
    final allow = labels.indexOf(_en.reminderPermissionAllow);
    final notNow = labels.indexOf(_en.reminderPermissionNotNow);
    final cells = labels.indexOf(_en.unitCellsHeader);
    expect(sentence, greaterThanOrEqualTo(0));
    expect(
      [sentence, allow, notNow, cells],
      [sentence, sentence + 1, sentence + 2, sentence + 3],
    );
    expect(
      nodeLabelled(
        tester,
        find.byType(UnitScreen),
        _en.reminderPermissionAllow,
      ).getSemanticsData().flagsCollection.isButton,
      isTrue,
    );
    handle.dispose();
  });
}
