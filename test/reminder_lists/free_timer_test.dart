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
Future<void> _open(
  WidgetTester tester,
  _Clock clock, {
  Locale? locale,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(412, 915);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await startApp(
    tester,
    storeWithDisclaimerSkipped(),
    locale: locale,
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
  // "Reset" is on the line under the place of "Stop" (decision D93, G2
  // (2)): brought into view first.
  await tester.ensureVisible(find.byKey(key));
  await tester.pump();
  await tester.tap(find.byKey(key));
  await tester.pump();
}

/// One frame of the ticker: the time drawn again.
Future<void> _frame(WidgetTester tester) => tester.pump(FreeTimer.redrawEvery);

/// Runs [body] in a zone that adds to [created] every periodic timer made
/// while it runs: those still active are the tickers that run.
Future<void> _counting(List<Timer> created, Future<void> Function() body) =>
    runZoned(
      body,
      zoneSpecification: ZoneSpecification(
        createPeriodicTimer: (self, parent, zone, period, f) {
          final timer = parent.createPeriodicTimer(zone, period, f);
          created.add(timer);
          return timer;
        },
      ),
    );

/// How many of [timers] still run.
int _running(List<Timer> timers) => timers.where((t) => t.isActive).length;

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

  // Decision D93, G2 (2) (review of wave 2, task E, "Should" 5): with
  // gloves a double touch on "Stop" stopped the timer and at once set it
  // back to 0:00, when "Reset" took the place of "Stop".
  for (final locale in AppLocalizations.supportedLocales) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$field54 ${locale.languageCode}, text at '
          '${(scale * 100).round()}%: two touches at the place of "Stop" never '
          'bring the time back to zero: after "Stop" that place holds nothing '
          'that takes a touch or is heard, and "Reset" is drawn apart from '
          'it, on the line under it', (tester) async {
        final semantics = tester.ensureSemantics();
        final texts = lookupAppLocalizations(locale);
        final clock = _Clock();
        await _open(tester, clock, locale: locale, textScale: scale);
        await _touch(tester, const Key('freeTimerStart'));
        clock.advance(const Duration(minutes: 2, seconds: 5));
        await _frame(tester);
        final stop = find.byKey(const Key('freeTimerStop'));
        await tester.ensureVisible(stop);
        await tester.pump();
        final place = tester.getRect(stop);
        // A double touch at the centre of "Stop", then one at each corner
        // of where it was.
        await tester.tapAt(place.center);
        await tester.pump(const Duration(milliseconds: 80));
        expect(find.byKey(const Key('freeTimerStop')), findsNothing);
        for (final at in [
          place.center,
          place.topLeft + const Offset(2, 2),
          place.topRight + const Offset(-2, 2),
          place.bottomLeft + const Offset(2, -2),
          place.bottomRight + const Offset(-2, -2),
        ]) {
          await tester.tapAt(at);
          await tester.pump(const Duration(milliseconds: 80));
          expect(
            _shown(tester),
            texts.reminderListTimerElapsed('2:05'),
            reason: 'touched at $at',
          );
        }
        await tester.pumpAndSettle();
        expect(_shown(tester), texts.reminderListTimerElapsed('2:05'));
        // The place of "Stop" holds nothing: same size, no button that
        // takes a touch, nothing heard.
        final empty = find.byKey(const Key('freeTimerStopPlace'));
        expect(tester.getRect(empty), place);
        for (final button in tester.widgetList<ButtonStyleButton>(
          find.descendant(of: empty, matching: find.byType(ButtonStyleButton)),
        )) {
          expect(button.onPressed, isNull);
        }
        expect(find.text(texts.reminderListTimerStop), findsNothing);
        expect(
          find.bySemanticsLabel(texts.reminderListTimerStop),
          findsNothing,
        );
        // "Reset" apart: on the line under the place, never over it.
        final reset = tester.getRect(find.byKey(const Key('freeTimerReset')));
        expect(reset.top, greaterThan(place.bottom));
        expect(reset.overlaps(place), isFalse);
        expect(reset.right, lessThanOrEqualTo(412));
        // A touch on "Reset" itself sets it back to zero.
        await _touch(tester, const Key('freeTimerReset'));
        await tester.pumpAndSettle();
        expect(_shown(tester), texts.reminderListTimerElapsed('0:00'));
        // "Start" is back at the place of "Stop", wherever the list is
        // scrolled: the same size, the same side.
        final again = tester.getRect(find.byKey(const Key('freeTimerStart')));
        expect(again.left, place.left);
        expect(again.height, place.height);
        semantics.dispose();
      });
    }
  }

  // Review of wave 2, task E, "Should" 2: the name says that no ticker runs,
  // so the test counts the periodic timers that run, not the frames drawn
  // (a paused binding draws no frame whatever a ticker does).
  testWidgets('$field54 While the application is hidden or in the background, '
      'or a page covers the timer, NO ticker runs (its periodic timer is '
      'cancelled); back in front, one runs again; stopped, none', (
    tester,
  ) async {
    final clock = _Clock();
    await _open(tester, clock);
    final created = <Timer>[];
    await _counting(created, () async {
      await _touch(tester, const Key('freeTimerStart'));
      await _frame(tester);
      expect(_running(created), 1, reason: 'running, in front');
      for (final (state, ticking) in [
        (AppLifecycleState.inactive, 1),
        (AppLifecycleState.hidden, 0),
        (AppLifecycleState.inactive, 1),
        (AppLifecycleState.resumed, 1),
        (AppLifecycleState.inactive, 1),
        (AppLifecycleState.hidden, 0),
        (AppLifecycleState.paused, 0),
        (AppLifecycleState.hidden, 0),
        (AppLifecycleState.inactive, 1),
        (AppLifecycleState.resumed, 1),
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
        clock.advance(const Duration(seconds: 1));
        await tester.pump(FreeTimer.redrawEvery * 3);
        expect(_running(created), ticking, reason: state.name);
      }
      // A page over the screen of the list.
      unawaited(
        Navigator.of(tester.element(find.byType(FreeTimer))).push<void>(
          MaterialPageRoute<void>(builder: (_) => const Text('Invented page')),
        ),
      );
      await tester.pumpAndSettle();
      expect(_running(created), 0, reason: 'covered by a page');
      Navigator.of(tester.element(find.text('Invented page'))).pop();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(_running(created), 1, reason: 'in front again');
      await _touch(tester, const Key('freeTimerStop'));
      expect(_running(created), 0, reason: 'stopped');
    });
  });
}
