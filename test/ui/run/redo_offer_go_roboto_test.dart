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

// "Go to the positive check" brings the timer button of the positive check
// into view, ALSO AT 200% (decision D87 (2): "Go to the positive check"
// brings the whole row and its timer button into view, also at 200%";
// docs/step-7/reviews/m5/wave-1b-correction-review-b.md, "Should" 2: in the
// font of flutter_test, which draws every letter one em wide, the row at
// 200% is taller than the list and "Start timer" stays about 480 px below
// the screen, so no test proved the button in view at 200%).
//
// Here in the Roboto of the Flutter SDK, the font of the phone
// (test/ui/screens_room_test.dart, loadRoboto), in a file of its own so that
// the other tests of the offer keep their font: on the REAL shipped
// Sidewinder list as the real runs repository gives it, its row R37 ("Role:
// positive check", docs/content/sidewinder.md), on Arnaud's phone (412 x
// 915 dp, a navigation bar of 48; decision D86), in English and in German
// (the longest words of the timer), at 100% and 200%: after "Go", the
// button "Start timer" of R37 is whole in what the list shows.
//
// REQUIREMENTS.md, line 169: "We can offer to redo the positive check".
// TEST FIXTURES, INVENTED: the instant of the clock (the last change of the
// run plus twice the delay of the shipped cell types file, read by the
// rule), and what real_sidewinder_reads.dart names as invented.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/navigation/route_arguments.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/rules/general_rules.dart';
import 'package:universal_ccr_checklist/rules/redo_offer.dart';
import 'package:universal_ccr_checklist/ui/run/parts/timed_step_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../rules/support/shipped.dart';
import '../run_closing/closing_fixtures.dart';
import '../screens_room_test.dart' show loadRoboto;
import 'real_sidewinder_reads.dart';

const Size _phone = Size(412, 915);
const double _bar = 48;
const String _r37 = 'sidewinder.R37';

void main() {
  setUpAll(loadRoboto);

  for (final language in const ['en', 'de']) {
    for (final scale in const [1.0, 2.0]) {
      testWidgets('decision D87 (2), $language, text at '
          '${(scale * 100).round()}%, in Roboto: "Go to the positive check" '
          'brings the button "Start timer" of R37 whole into what the list '
          'shows; nothing is saved', (tester) async {
        tester.view.physicalSize = _phone;
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(bottom: _bar);
        tester.view.viewPadding = const FakeViewPadding(bottom: _bar);
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        tester.platformDispatcher.localesTestValue = [Locale(language)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        final reads = await realSidewinderReads(tester);
        final view = (reads[RealRunState.ready]! as RunOpened).view;
        final delay = (readRedoOfferDelay(
          shippedCellTypes(),
        ) as RuleUsable<RedoDelay>).value.length;
        final clock = view.head.lastChangedAt.add(delay * 2);
        final runs = fakeRunsWith(view);
        await startClosing(tester, runs);
        unawaited(
          Navigator.of(homeOf(tester)).push<void>(
            MaterialPageRoute<void>(
              builder: (context) => RunRoutes.runScreenOf(
                context,
                const RunRoute(fixtureRunId),
                now: () => clock,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(RunScreen), findsOneWidget);
        expect(find.byKey(const Key('redoOffer')), findsOneWidget);
        await tester.tap(find.byKey(const Key('redoGo')));
        await tester.pumpAndSettle();
        final list = tester.getRect(find.byKey(const Key('runList')));
        final shownBottom = list.bottom < _phone.height - _bar
            ? list.bottom
            : _phone.height - _bar;
        final button = tester.getRect(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w is TimedStepPart && w.part.row.key == _r37,
            ),
            matching: find.byKey(const Key('timerStart')),
          ),
        );
        expect(button.top, greaterThanOrEqualTo(list.top), reason: '$button');
        expect(
          button.bottom,
          lessThanOrEqualTo(shownBottom),
          reason: '$button, the list shows down to $shownBottom',
        );
        expect(runs.calls, isEmpty);
      });
    }
  }
}
