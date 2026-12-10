// The timer offered with the reminders (task E of wave 2, decision D90 (a):
// a stopwatch that counts up from zero, Start, Stop, Reset), on the screen
// of a reminder list, with a controlled clock. TEST FIXTURES, INVENTED: the
// clock and its moments, the lists of reminder_list_views.dart.
import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/theme/field_sizes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/free_timer.dart';
import 'package:universal_ccr_checklist/ui/reminder_lists/reminder_list_screen.dart';

import '../support/app_fixtures.dart';
import '../support/units_fixtures.dart' show RecordingUnits;
import 'reminder_list_views.dart';

/// FIELD-54, REQUIREMENTS.md line 100.
const String field54 =
    'FIELD-54, REQUIREMENTS.md line 100: "A timer is offered with the '
    'reminders, as a general tool: the diver can start it from the reminder '
    'screen, it is not tied to a step and nothing is recorded."';

final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// A clock that the test moves, INVENTED.
class _Clock {
  DateTime now = DateTime(2026, 12, 7, 10);
  DateTime call() => now;
  void advance(Duration by) => now = now.add(by);
}

/// INVENTED: the unit the list is shown for.
const int _unit = 7;

/// Starts the application and opens the screen of [inventedReminderList]
/// with [clock].
Future<void> _open(WidgetTester tester, _Clock clock) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    data: FixedApplicationData(
      catalogue: FixedCatalogue(
        inventedCatalogue(),
        remindersOfUnit: {
          _unit: [inventedReminderList()],
        },
      ),
      units: RecordingUnits(),
    ),
  );
  unawaited(
    Navigator.of(tester.element(find.byType(HomeScreen))).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ReminderListScreen(
          definitionId: inventedReminderDefinition,
          unitId: _unit,
          now: clock.call,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byType(FreeTimer));
  await tester.pumpAndSettle();
}

/// What the timer shows.
String _shown(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('freeTimerElapsed'))).data!;

Future<void> _touch(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pump();
}

/// One frame of the ticker: the time drawn again.
Future<void> _frame(WidgetTester tester) => tester.pump(FreeTimer.redrawEvery);

void main() {
  testWidgets('$field54 On the screen of a reminder list: Start, then the '
      'time elapsed from the CLOCK (a minute later, one frame: 1:00), the '
      'application left and brought back two minutes later (3:00), Stop (the '
      'time stays while the clock goes on), Reset (0:00, Start again)', (
    tester,
  ) async {
    final clock = _Clock();
    await _open(tester, clock);
    expect(_shown(tester), en.reminderListTimerElapsed('0:00'));
    expect(find.byKey(const Key('freeTimerStart')), findsOneWidget);
    expect(find.byKey(const Key('freeTimerStop')), findsNothing);

    await _touch(tester, const Key('freeTimerStart'));
    expect(_shown(tester), en.reminderListTimerElapsed('0:00'));
    expect(find.byKey(const Key('freeTimerStop')), findsOneWidget);

    // A minute on the clock, ONE frame drawn: a timer that counted its
    // frames would show 0:00.
    clock.advance(const Duration(minutes: 1));
    await _frame(tester);
    expect(_shown(tester), en.reminderListTimerElapsed('1:00'));

    // The application goes to the background: no frame, two minutes.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    clock.advance(const Duration(minutes: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(_shown(tester), en.reminderListTimerElapsed('3:00'));

    await _touch(tester, const Key('freeTimerStop'));
    expect(_shown(tester), en.reminderListTimerElapsed('3:00'));
    clock.advance(const Duration(minutes: 5));
    await _frame(tester);
    await tester.pumpAndSettle();
    expect(_shown(tester), en.reminderListTimerElapsed('3:00'));
    expect(find.byKey(const Key('freeTimerReset')), findsOneWidget);

    await _touch(tester, const Key('freeTimerReset'));
    await tester.pumpAndSettle();
    expect(_shown(tester), en.reminderListTimerElapsed('0:00'));
    expect(find.byKey(const Key('freeTimerStart')), findsOneWidget);
  });

  testWidgets('$field54 While the application is in the background no '
      'ticker runs (nothing is drawn), and the hour is written past one hour; '
      'a clock set back before Start shows zero', (tester) async {
    final clock = _Clock();
    await _open(tester, clock);
    await _touch(tester, const Key('freeTimerStart'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    clock.advance(const Duration(hours: 1, minutes: 2, seconds: 3));
    // In the background nothing redraws it: a second of frames later it
    // still shows the time it had when the application left.
    await tester.pump(const Duration(seconds: 1));
    expect(_shown(tester), en.reminderListTimerElapsed('0:00'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(_shown(tester), en.reminderListTimerElapsed('1:02:03'));
    clock.now = DateTime(2026, 12, 7, 9);
    await _frame(tester);
    expect(_shown(tester), en.reminderListTimerElapsed('0:00'));
    await _touch(tester, const Key('freeTimerStop'));
  });

  testWidgets('$field54 It lives in the screen only: left and opened again, '
      'it is back at zero', (tester) async {
    final clock = _Clock();
    await _open(tester, clock);
    await _touch(tester, const Key('freeTimerStart'));
    clock.advance(const Duration(seconds: 42));
    await _frame(tester);
    expect(_shown(tester), en.reminderListTimerElapsed('0:42'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(FreeTimer), findsNothing);
    unawaited(
      Navigator.of(tester.element(find.byType(HomeScreen))).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ReminderListScreen(
            definitionId: inventedReminderDefinition,
            unitId: _unit,
            now: clock.call,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_shown(tester), en.reminderListTimerElapsed('0:00'));
    expect(find.byKey(const Key('freeTimerStart')), findsOneWidget);
  });

  testWidgets('$field54 Its buttons are of the size of the touch targets of '
      'the run screen (gloves); a screen reader hears the time when it '
      'reaches it, never every second (the line is not a live region), and '
      'hears the button by its name', (tester) async {
    final semantics = tester.ensureSemantics();
    final clock = _Clock();
    await _open(tester, clock);
    final sizes = Theme.of(tester.element(find.byType(FreeTimer)))
        .extension<FieldSizes>()!;
    for (final (key, then) in [
      (const Key('freeTimerStart'), const Key('freeTimerStop')),
      (const Key('freeTimerStop'), const Key('freeTimerReset')),
      (const Key('freeTimerReset'), const Key('freeTimerStart')),
    ]) {
      final size = tester.getSize(find.byKey(key));
      expect(size.height, greaterThanOrEqualTo(sizes.runScreenTouchTarget));
      expect(size.width, greaterThanOrEqualTo(sizes.runScreenTouchTarget));
      final time = tester
          .getSemantics(find.byKey(const Key('freeTimerElapsed')))
          .getSemanticsData();
      // ignore: deprecated_member_use
      expect(time.hasFlag(SemanticsFlag.isLiveRegion), isFalse);
      await _touch(tester, key);
      clock.advance(const Duration(seconds: 1));
      await _frame(tester);
      expect(find.byKey(then), findsOneWidget);
    }
    expect(
      tester.getSemantics(find.byKey(const Key('freeTimerStart'))).label,
      en.reminderListTimerStart,
    );
    semantics.dispose();
  });
}
