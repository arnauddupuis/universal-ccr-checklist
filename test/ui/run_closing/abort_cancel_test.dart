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

// The abort and the cancel of a run (task C of the trip build; map of M7,
// E.3 and E.4): the menu of the bar, the second confirmation of an abort
// (TX15 to TX19) from the bar and from the final confirmation, the
// confirmation of a cancel; what each calls and in which order (the timers
// stopped before an abort, never before a cancel; the alerts taken off
// after each); a reason not kept; a failed write; a run that cannot be
// read; a screen put on top; RunRoutes.openRun while the dialog is open. On
// the whole application with the fake runs repository and the INVENTED
// views of test/ui/run/run_fixtures.dart.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/run/run_join.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/abort_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/cancel_dialog.dart';
import 'package:universal_ccr_checklist/ui/run_closing/completed_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/confirmation_screen.dart';
import 'package:universal_ccr_checklist/ui/run_closing/run_closing_menu.dart';
import 'package:universal_ccr_checklist/ui/units/unit_screen.dart';
import 'package:provider/provider.dart';

import '../../support/fake_runs_repository.dart';
import '../run/parts/support/parts_fixtures.dart' show Shipped;
import 'closing_fixtures.dart';

const Key _menuAbort = Key('closingMenuAbort');
const Key _menuCancel = Key('closingMenuCancel');
const Key _reason = Key('closingAbortReason');
const Key _abortConfirm = Key('closingAbortConfirm');
const Key _abortBack = Key('closingAbortBack');
const Key _cancelConfirm = Key('closingCancelConfirm');
const Key _cancelBack = Key('closingCancelBack');

/// TEST FIXTURE, INVENTED: a reason typed.
const String _typed = 'Invented reason: a strap is torn';

/// Puts the menu of the bar of the run [fixtureRunId] on a page above the
/// home screen, with [beforeClosing] as what the run screen does before an
/// abort.
Future<void> _pumpMenu(
  WidgetTester tester,
  Future<void> Function() beforeClosing,
) async {
  unawaited(
    Navigator.of(homeOf(tester)).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            actions: [
              RunClosingMenu(runId: fixtureRunId, beforeClosing: beforeClosing),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('the abort from the bar (TX14)', () {
    testWidgets('CHK-34 (the screen part), REQUIREMENTS.md line 173: "A '
        'second confirmation is a must have, to avoid aborting by mistake": '
        'TX14 opens TX15 with TX16, the reason TX17, then TX18 and TX19 on '
        'separate full-width rows 24 dp apart; a touch outside, the done key '
        'and TX19 abort nothing', (tester) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      expect(find.byType(AbortDialog), findsOneWidget);
      for (final text in [
        en.closingAbortTitle,
        en.closingAbortLine,
        en.closingAbortReason,
        en.closingAbortConfirm,
        en.closingAbortBack,
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      final confirm = tester.getRect(find.byKey(_abortConfirm));
      final back = tester.getRect(find.byKey(_abortBack));
      expect(back.top - confirm.bottom, greaterThanOrEqualTo(24));
      expect(confirm.width, back.width);
      // A touch outside.
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.byType(AbortDialog), findsOneWidget);
      // The done key of the keyboard in the reason.
      await tester.enterText(find.byKey(_reason), _typed);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(AbortDialog), findsOneWidget);
      expect(closings(runs), isEmpty);
      // Back to the checklist.
      await touch(tester, _abortBack);
      expect(find.byType(AbortDialog), findsNothing);
      expect(find.byType(RunScreen), findsOneWidget);
      expect(closings(runs), isEmpty);
      expect(alerts.calls, isNot(contains('cancelAll')));
    });

    testWidgets('the reason field is read with its name, TX17, empty and '
        'with a reason typed (review of task C, design, "Should" 1)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final runs = fakeRunsWith(completableView());
      await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      void readsItsName(String when) {
        final data = tester
            .getSemantics(find.byKey(_reason))
            .getSemanticsData();
        expect(data.label, contains(en.closingAbortReason), reason: when);
        expect(data.flagsCollection.isTextField, isTrue, reason: when);
      }

      readsItsName('empty');
      await tester.enterText(find.byKey(_reason), _typed);
      await tester.pumpAndSettle();
      readsItsName('a reason typed');
      expect(closings(runs), isEmpty);
      semantics.dispose();
    });

    testWidgets('TX18: beforeClosing first, then the abort with the reason '
        'typed, then the alerts taken off; then the screen of the unit, with '
        'no closing line (CHK-39)', (tester) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await startClosing(tester, runs);
      final order = <String>[];
      final held = Completer<void>();
      await _pumpMenu(tester, () {
        order.add('beforeClosing');
        return held.future;
      });
      await touchMenu(tester, _menuAbort);
      await tester.enterText(find.byKey(_reason), _typed);
      await touch(tester, _abortConfirm, settle: false);
      expect(order, ['beforeClosing']);
      expect(closings(runs), isEmpty, reason: 'nothing before beforeClosing');
      expect(alerts.calls, isEmpty);
      held.complete();
      await tester.pumpAndSettle();
      expect(alerts.calls, ['cancelAll']);
      expect(closings(runs), ['abort(41, $_typed)']);
      expect(find.byType(UnitScreen), findsOneWidget);
      expect(find.text(en.closingBubbleCheck), findsNothing);
      expect(find.text(en.closingKnowYourPo2), findsNothing);
      expect(find.byType(RunCompletedScreen), findsNothing);
    });

    testWidgets('with no reason typed, the abort stores none', (tester) async {
      final runs = fakeRunsWith(completableView());
      await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      await tester.enterText(find.byKey(_reason), '   ');
      await touch(tester, _abortConfirm);
      expect(closings(runs), ['abort(41, null)']);
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('a reason that could not be stored: the run IS aborted, and '
        'the dialog says both, then the way to the unit', (tester) async {
      final runs = fakeRunsWith(completableView())
        ..abortOutcome = const RunAborted(reasonKept: false);
      await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      await tester.enterText(find.byKey(_reason), _typed);
      await touch(tester, _abortConfirm);
      expect(find.text(en.closingAbortedReasonNotKept), findsOneWidget);
      expect(find.byKey(_abortConfirm), findsNothing);
      await touch(tester, const Key('closingAbortGoOn'));
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('"not kept" is said only when a reason was typed', (
      tester,
    ) async {
      final runs = fakeRunsWith(completableView())
        ..abortOutcome = const RunAborted(reasonKept: false);
      await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      await touch(tester, _abortConfirm);
      expect(find.text(en.closingAbortedReasonNotKept), findsNothing);
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('a failed write: "could not be saved" in place, the reason '
        'kept, nothing tried again by itself', (tester) async {
      final runs = fakeRunsWith(completableView());
      runs.failures[FakeRunWrite.abort] = StateError('INVENTED failure');
      final alerts = await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      await tester.enterText(find.byKey(_reason), _typed);
      await touch(tester, _abortConfirm);
      expect(find.text(en.closingNotSaved), findsOneWidget);
      // No timer ran: nothing was stopped, and no alert was taken off
      // (domain:outcome of the texts wave, item 1: "Nothing changed").
      expect(find.text(en.closingNotSavedTimersStopped), findsNothing);
      expect(alerts.calls, isNot(contains('cancelAll')));
      expect(runs.calls.where((c) => c.startsWith('saveTimer(')), isEmpty);
      expect(find.text(_typed), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      expect(closings(runs), hasLength(1));
      runs.failures.clear();
      await touch(tester, _abortConfirm);
      expect(closings(runs), hasLength(2));
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('decision D65 (c): timers not saved: nothing is aborted, no '
        'alert is taken off, said in place', (tester) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await startClosing(tester, runs);
      await _pumpMenu(
        tester,
        () async => throw RunTimersNotSaved(const ['fixture.R35']),
      );
      await touchMenu(tester, _menuAbort);
      await touch(tester, _abortConfirm);
      expect(find.text(en.closingTimersNotSaved), findsOneWidget);
      expect(closings(runs), isEmpty);
      expect(alerts.calls, isEmpty);
    });

    // The review of the texts wave, domain:outcome, item 1: before an abort
    // that then fails, the timers that ran were stopped and their alerts
    // taken off; "Could not be saved. Nothing changed." (TX607) was false.
    group('a failed abort says what changed (TX607, TX686)', () {
      testWidgets('no timer runs: the alerts are taken off only once the '
          'abort is written, as after a cancel', (tester) async {
        final runs = fakeRunsWith(completableView());
        final alerts = await startClosing(tester, runs);
        await _pumpMenu(tester, () async {});
        await touchMenu(tester, _menuAbort);
        final hold = runs.holdWrites = Completer<void>();
        await touch(tester, _abortConfirm, settle: false);
        await tester.pump();
        expect(closings(runs), ['abort(41, null)']);
        expect(alerts.calls, isEmpty, reason: 'the abort is not written yet');
        hold.complete();
        await tester.pumpAndSettle();
        expect(alerts.calls, ['cancelAll']);
        expect(find.byType(UnitScreen), findsOneWidget);
      });

      testWidgets('a timer ran: stopped, its alert taken off at once (by '
          'beforeClosing, as the run screen does), and no other before the '
          'abort is written; the abort fails: TX686 in place of TX607, also '
          'at a second failure; then written once, every alert taken '
          'off', (tester) async {
        // TEST FIXTURE, INVENTED: started five seconds ago.
        final startedAt = DateTime.now().toUtc().subtract(
          const Duration(seconds: 5),
        );
        RunView withR35(Duration? held) => sidewinderShapedView(
          r35Timer: Shipped.read().timedView(
            'sidewinder.R35',
            TimerRecord(startedAt: startedAt, held: held),
          ),
        );
        final runs = fakeRunsWith(withR35(null));
        runs.failures[FakeRunWrite.abort] = StateError('INVENTED failure');
        final alerts = await startClosing(tester, runs);
        final order = <String>[];
        final slot = withR35(null).rows
            .singleWhere((r) => r.key == 'fixture.R35')
            .number!;
        // As the run screen does, beforeClosing stops the timer and takes
        // off its alert (stopped before its end: the review of round K21b,
        // S2): the run then reads with its time held (TEST FIXTURE,
        // INVENTED: the five seconds), so a later touch reads no timer that
        // runs (the review of the corrections of the texts wave, S1).
        await _pumpMenu(tester, () async {
          order.add('beforeClosing');
          // Only the first touch finds the timer running.
          if (order.length == 1) await alerts.cancel(slot);
          runs.runs[fixtureRunId] = RunOpened(
            withR35(const Duration(seconds: 5)),
          );
        });
        await touchMenu(tester, _menuAbort);
        await touch(tester, _abortConfirm);
        expect(order, ['beforeClosing']);
        expect(closings(runs), ['abort(41, null)']);
        // The dialog takes no alert off while the abort is not written.
        expect(alerts.calls, ['cancel($slot)']);
        expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
        expect(find.text(en.closingNotSaved), findsNothing);
        // A second touch that fails says it again, although it stopped
        // nothing (and took no alert off).
        await touch(tester, _abortConfirm);
        expect(order, ['beforeClosing', 'beforeClosing']);
        expect(closings(runs), hasLength(2));
        expect(alerts.calls, ['cancel($slot)']);
        expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
        expect(find.text(en.closingNotSaved), findsNothing);
        // Written at the third touch: every alert of the timers goes.
        runs.failures.clear();
        await touch(tester, _abortConfirm);
        expect(closings(runs), hasLength(3));
        expect(find.byType(UnitScreen), findsOneWidget);
        expect(alerts.calls, ['cancel($slot)', 'cancelAll']);
      });

      testWidgets('a timer started but not yet saved when the abort is '
          'confirmed (the review of the corrections, M1): read as stopped '
          'once beforeClosing returned; the dialog takes no alert off before '
          'the abort is written (beforeClosing does, for a timer it stopped '
          'before its end: the review of round K21b, S2); TX686', (
        tester,
      ) async {
        final runs = fakeRunsWith(sidewinderShapedView());
        runs.failures[FakeRunWrite.abort] = StateError('INVENTED failure');
        final alerts = await startClosing(tester, runs);
        final order = <String>[];
        // As the run screen does with a start still in its queue: the
        // start lands, then the timer is stopped (TEST FIXTURE, INVENTED:
        // started five seconds ago, two seconds held).
        await _pumpMenu(tester, () async {
          order.add('beforeClosing:${alerts.calls}');
          runs.runs[fixtureRunId] = RunOpened(
            sidewinderShapedView(
              r35Timer: Shipped.read().timedView(
                'sidewinder.R35',
                TimerRecord(
                  startedAt: DateTime.now().toUtc().subtract(
                    const Duration(seconds: 5),
                  ),
                  held: const Duration(seconds: 2),
                ),
              ),
            ),
          );
        });
        await touchMenu(tester, _menuAbort);
        await touch(tester, _abortConfirm);
        expect(order, ['beforeClosing:[]']);
        expect(closings(runs), ['abort(41, null)']);
        expect(
          alerts.calls,
          isEmpty,
          reason:
              'the dialog takes no alert off before the abort is written '
              '(the review of round K21b, S2)',
        );
        expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
        expect(find.text(en.closingNotSaved), findsNothing);
      });

      testWidgets('the run cannot be read once beforeClosing returned: '
          'counted as a timer stopped (TX686; no alert taken off before the '
          'abort is written)', (tester) async {
        final runs = fakeRunsWith(completableView());
        runs.failures[FakeRunWrite.abort] = StateError('INVENTED failure');
        final alerts = await startClosing(tester, runs);
        await _pumpMenu(tester, () async {
          runs.readFailure = StateError('INVENTED read failure');
        });
        await touchMenu(tester, _menuAbort);
        await touch(tester, _abortConfirm);
        expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
        expect(find.text(en.closingNotSaved), findsNothing);
        expect(
          alerts.calls,
          isEmpty,
          reason:
              'the dialog takes no alert off before the abort is written '
              '(the review of round K21b, S2)',
        );
      });

      testWidgets('the run cannot be read before the stop: counted as a '
          'timer that ran (TX686, never "Nothing changed")', (tester) async {
        final runs = fakeRunsWith(completableView());
        runs.failures[FakeRunWrite.abort] = StateError('INVENTED failure');
        final alerts = await startClosing(tester, runs);
        await _pumpMenu(tester, () async {});
        await touchMenu(tester, _menuAbort);
        runs.readFailure = StateError('INVENTED read failure');
        await touch(tester, _abortConfirm);
        expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
        expect(find.text(en.closingNotSaved), findsNothing);
        expect(
          alerts.calls,
          isEmpty,
          reason:
              'the dialog takes no alert off before the abort is written '
              '(the review of round K21b, S2)',
        );
      });

      // The review of the corrections of the texts wave continued, S-b: the
      // two conditions of `_stopped` that each hid the other in the one test
      // above whose later read fails, each tested ALONE here.
      testWidgets('the run read UNREADABLE before the stop, and its read '
          'FAILING once beforeClosing returned (the failure of the later read '
          'alone): TX686; no alert taken off before the abort is written', (
        tester,
      ) async {
        final runs = fakeRunsWith(completableView());
        runs.failures[FakeRunWrite.abort] = StateError('INVENTED failure');
        final alerts = await startClosing(tester, runs);
        await _pumpMenu(tester, () async {
          runs.readFailure = StateError('INVENTED read failure');
        });
        await touchMenu(tester, _menuAbort);
        runs.runs[fixtureRunId] = RunUnreadable(fixtureHead());
        await touch(tester, _abortConfirm);
        expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
        expect(find.text(en.closingNotSaved), findsNothing);
        expect(
          alerts.calls,
          isEmpty,
          reason:
              'the dialog takes no alert off before the abort is written '
              '(the review of round K21b, S2)',
        );
      });

      testWidgets('the run read OPENED with no timer running before the stop, '
          'and GONE once beforeClosing returned (a run read before that the '
          'later read no longer reads, alone): TX686; no alert taken off '
          'before the abort is written', (tester) async {
        final runs = fakeRunsWith(completableView());
        runs.failures[FakeRunWrite.abort] = StateError('INVENTED failure');
        final alerts = await startClosing(tester, runs);
        await _pumpMenu(tester, () async {
          runs.runs.remove(fixtureRunId);
        });
        await touchMenu(tester, _menuAbort);
        await touch(tester, _abortConfirm);
        expect(find.text(en.closingNotSavedTimersStopped), findsOneWidget);
        expect(find.text(en.closingNotSaved), findsNothing);
        expect(
          alerts.calls,
          isEmpty,
          reason:
              'the dialog takes no alert off before the abort is written '
              '(the review of round K21b, S2)',
        );
      });

      testWidgets('beforeClosing fails for another reason than the save of '
          'the timers: nothing was stopped, TX607', (tester) async {
        final runs = fakeRunsWith(completableView());
        final alerts = await startClosing(tester, runs);
        await _pumpMenu(
          tester,
          () async => throw StateError('INVENTED failure'),
        );
        await touchMenu(tester, _menuAbort);
        await touch(tester, _abortConfirm);
        expect(find.text(en.closingNotSaved), findsOneWidget);
        expect(find.text(en.closingNotSavedTimersStopped), findsNothing);
        expect(closings(runs), isEmpty);
        expect(alerts.calls, isEmpty);
      });
    });

    testWidgets('closed or gone meanwhile: said, with the way on', (
      tester,
    ) async {
      final runs = fakeRunsWith(completableView())
        ..abortOutcome = const RunAlreadyClosed(RunState.completed);
      await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      await touch(tester, _abortConfirm);
      expect(
        find.text(en.closingAlreadyClosed(en.closingCompletedOutcome)),
        findsOneWidget,
      );
      runs.abortOutcome = const RunGone();
      await touch(tester, const Key('closingAbortGoOn'));
      expect(find.byType(UnitScreen), findsOneWidget);
    });

    testWidgets('decision D61 (g): an abort leaves the steps not answered as '
        'they are: the dialog asks nothing about them, and the abort is '
        'never refused for what is missing', (tester) async {
      final view = withBlockers(sidewinderShapedView(), const [
        RunBlocker(kind: RunBlockerKind.stepNotAnswered, stepKey: 'fixture.R8'),
      ]);
      final runs = fakeRunsWith(view);
      await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      expect(find.text(en.closingBlockerNotAnswered), findsNothing);
      await touch(tester, _abortConfirm);
      expect(closings(runs), ['abort(41, null)']);
      expect(runs.calls.where((c) => c.startsWith('saveStepState')), isEmpty);
    });
  });

  group('present behaviour, not decided (Q26): TX7 of the final '
      'confirmation opens the SAME second confirmation', () {
    testWidgets('CHK-34 (the screen part): from the confirmation, TX7 opens '
        'TX15 with its reason; TX18 aborts with the reason; no closing line', (
      tester,
    ) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await startOnRun(tester, runs);
      await touchBigButton(tester);
      alerts.calls.clear();
      await touch(tester, const Key('closingAbortOpen'));
      expect(find.byType(AbortDialog), findsOneWidget);
      expect(find.text(en.closingAbortTitle), findsOneWidget);
      expect(find.text(en.closingAbortLine), findsOneWidget);
      await tester.enterText(find.byKey(_reason), _typed);
      await touch(tester, _abortConfirm);
      expect(alerts.calls, ['cancelAll']);
      expect(closings(runs), ['abort(41, $_typed)']);
      expect(find.byType(UnitScreen), findsOneWidget);
      expect(find.text(en.closingBubbleCheck), findsNothing);
    });
  });

  group('the cancel (REQUIREMENTS.md, line 168)', () {
    testWidgets('CHK-24 (the screen part), "Cancelling asks for a '
        'confirmation": its title, its line, its two buttons on separate '
        'rows; back to the checklist cancels nothing', (tester) async {
      final runs = fakeRunsWith(completableView());
      await startOnRun(tester, runs);
      await touchMenu(tester, _menuCancel);
      expect(find.byType(CancelDialog), findsOneWidget);
      expect(find.text(en.closingCancelTitle), findsOneWidget);
      expect(find.text(en.closingCancelLine), findsOneWidget);
      final confirm = tester.getRect(find.byKey(_cancelConfirm));
      final back = tester.getRect(find.byKey(_cancelBack));
      expect(back.top - confirm.bottom, greaterThanOrEqualTo(24));
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.byType(CancelDialog), findsOneWidget);
      await touch(tester, _cancelBack);
      expect(find.byType(CancelDialog), findsNothing);
      expect(closings(runs), isEmpty);
    });

    testWidgets('it calls no beforeClosing; once cancelled, the alerts are '
        'taken off, then the home screen, the run gone', (tester) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await startClosing(tester, runs);
      var asked = 0;
      await _pumpMenu(tester, () async => asked++);
      await touchMenu(tester, _menuCancel);
      await touch(tester, _cancelConfirm);
      expect(asked, 0);
      expect(closings(runs), ['cancel(41)']);
      expect(alerts.calls, ['cancelAll']);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(runs.runs[fixtureRunId], isNull);
    });

    testWidgets('a failed write: said in place; a run closed meanwhile: '
        'said, with the way to the unit', (tester) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await startOnRun(tester, runs);
      runs.failures[FakeRunWrite.cancel] = StateError('INVENTED failure');
      await touchMenu(tester, _menuCancel);
      await touch(tester, _cancelConfirm);
      expect(find.text(en.closingNotSaved), findsOneWidget);
      expect(alerts.calls, isNot(contains('cancelAll')));
      runs.failures.clear();
      runs.cancelOutcome = const RunAlreadyClosed(RunState.aborted);
      await touch(tester, _cancelConfirm);
      expect(
        find.text(en.closingAlreadyClosed(en.closingAbortedOutcome)),
        findsOneWidget,
      );
      await touch(tester, const Key('closingCancelGoOn'));
      expect(find.byType(UnitScreen), findsOneWidget);
    });
  });

  group('the menu offers only what the run allows', () {
    testWidgets('decision D65 (b) and his answer "b" to FU10 of '
        'docs/step-7/questions-for-arnaud.md, line 93: a run in progress '
        'that cannot be read offers the abort AND the cancel', (tester) async {
      final runs = FakeRunsRepository()
        ..runs[fixtureRunId] = RunUnreadable(fixtureHead());
      await startOnRun(tester, runs);
      await tester.tap(find.byKey(const Key('closingMenu')));
      await tester.pumpAndSettle();
      expect(find.byKey(_menuAbort), findsOneWidget);
      expect(find.byKey(_menuCancel), findsOneWidget);
      expect(find.text(en.closingQuestion), findsNothing);
    });

    testWidgets('a closed run that cannot be read is offered nothing: the '
        'touch says it is closed', (tester) async {
      final runs = FakeRunsRepository()
        ..runs[fixtureRunId] = RunUnreadable(fixtureHead());
      await startClosing(tester, runs);
      await _pumpMenu(tester, () async {});
      runs.runs[fixtureRunId] = RunUnreadable(
        fixtureHead(state: RunState.aborted),
      );
      await tester.tap(find.byKey(const Key('closingMenu')));
      await tester.pumpAndSettle();
      expect(find.byKey(_menuAbort), findsNothing);
      expect(find.byKey(_menuCancel), findsNothing);
      expect(
        find.text(en.closingAlreadyClosed(en.closingAbortedOutcome)),
        findsOneWidget,
      );
    });

    testWidgets('a run gone is offered nothing', (tester) async {
      final runs = fakeRunsWith(completableView());
      await startClosing(tester, runs);
      await _pumpMenu(tester, () async {});
      runs.runs.remove(fixtureRunId);
      await tester.tap(find.byKey(const Key('closingMenu')));
      await tester.pumpAndSettle();
      expect(find.byKey(_menuAbort), findsNothing);
      expect(find.text(en.closingGone), findsOneWidget);
    });

    testWidgets('the menu button and its items are targets of the run '
        'screen, its two items the space of two opposed actions apart', (
      tester,
    ) async {
      await startOnRun(tester, fakeRunsWith(completableView()));
      final button = tester.getSize(find.byKey(const Key('closingMenu')));
      expect(button.width, greaterThanOrEqualTo(64));
      expect(button.height, greaterThanOrEqualTo(64));
      await tester.tap(find.byKey(const Key('closingMenu')));
      await tester.pumpAndSettle();
      final abort = tester.getRect(find.byKey(_menuAbort));
      final cancel = tester.getRect(find.byKey(_menuCancel));
      expect(abort.height, greaterThanOrEqualTo(64));
      expect(cancel.height, greaterThanOrEqualTo(64));
      expect(cancel.top - abort.bottom, greaterThanOrEqualTo(24));
    });
  });

  group('a screen on top, and openRun, while a dialog is open', () {
    testWidgets('decision D62 (e): a screen put on top by a touch on a '
        'notification leaves the dialog, the reason typed and the outcome of '
        'the abort that runs as they are', (tester) async {
      final runs = fakeRunsWith(completableView());
      await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      await tester.enterText(find.byKey(_reason), _typed);
      runs.holdWrites = Completer<void>();
      await touch(tester, _abortConfirm, settle: false);
      // The screen of a unit put on top, as a touch on a cell reminder does.
      final opened = homeOf(tester)
          .read<AppNavigator>()
          .openUnitFromNotification(3);
      expect(opened, isTrue);
      await tester.pumpAndSettle();
      expect(find.byType(UnitScreen), findsOneWidget);
      runs.holdWrites!.complete();
      runs.holdWrites = null;
      await tester.pumpAndSettle();
      expect(closings(runs), ['abort(41, $_typed)']);
      // Back from the screen on top: the dialog says the outcome.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(AbortDialog), findsOneWidget);
      expect(find.text(en.closingAborted), findsOneWidget);
    });

    testWidgets('decision D66 (b): openRun for the run removes the dialog of '
        'the abort with a reason typed: the run is still in progress, '
        'nothing was written', (tester) async {
      final runs = fakeRunsWith(completableView());
      final alerts = await startOnRun(tester, runs);
      await touchMenu(tester, _menuAbort);
      await tester.enterText(find.byKey(_reason), _typed);
      unawaited(
        RunRoutes.openRun(
          tester.element(find.byType(AbortDialog)),
          fixtureRunId,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AbortDialog), findsNothing);
      expect(find.byType(RunScreen), findsOneWidget);
      expect(closings(runs), isEmpty);
      expect(runs.calls, isEmpty);
      expect(alerts.calls, isNot(contains('cancelAll')));
      expect(
        (runs.runs[fixtureRunId]! as RunOpened).view.head.state,
        RunState.inProgress,
      );
    });

    testWidgets('openRun from the final confirmation removes it, nothing '
        'written', (tester) async {
      final runs = fakeRunsWith(completableView());
      await startOnRun(tester, runs);
      await touchBigButton(tester);
      unawaited(
        RunRoutes.openRun(
          tester.element(find.byType(RunConfirmationScreen)),
          fixtureRunId,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RunConfirmationScreen), findsNothing);
      expect(closings(runs), isEmpty);
    });
  });
}
