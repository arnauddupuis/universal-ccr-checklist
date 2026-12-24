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

// No identifier of a question of a sheet is drawn on the run screen of the
// shipped Sidewinder list (decision D73 (e)): a device showed the diver
// "Column / .21: how it is shown is not decided yet (question
// cell-types.Q3)." under each worksheet, a note for the developers
// (docs/step-7/trip-device-pictures.md, "WHAT LOOKS WRONG", point 7). Since
// Arnaud's answer F19 (docs/step-7/questions-for-arnaud.md, line 372: "same
// => 2 decimals cut") that column shows its values, and the line that said
// this version of the application does not show them (decision D61 (i)) is
// no longer drawn.
//
// On the REAL shipped Sidewinder list as the real runs repository gives it
// (test/ui/run/real_sidewinder_reads.dart), in each of its states (nothing
// typed; the readings typed, which bring the values of the column), with the
// real routes and the parts of M6, on a phone of 412 x 915 dp, in the five
// languages. TEST FIXTURES, INVENTED: what real_sidewinder_reads.dart names
// as invented.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/core/time/clock.dart' show systemNow;
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_screen.dart';

import '../../support/app_fixtures.dart';
import '../run_closing/closing_fixtures.dart';
import 'real_sidewinder_reads.dart';

/// Every text drawn in the list of the run, the whole list (not only what
/// is in view: the list is not lazy).
List<String> _drawnTexts(WidgetTester tester) => [
  for (final element
      in find
          .descendant(
            of: find.byKey(const Key('runList')),
            matching: find.byType(RichText, skipOffstage: false),
            skipOffstage: false,
          )
          .evaluate())
    (element.widget as RichText).text.toPlainText(),
];

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    for (final state in RealRunState.values) {
      testWidgets('decision D73 (e), ${locale.languageCode}, ${state.name}: '
          'no text drawn on the run screen of the shipped Sidewinder list '
          'contains "cell-types." or "(question"', (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final reads = await realSidewinderReads(tester);
        final view = changedAt(reads[state]!, systemNow());
        await startApp(
          tester,
          storeWithDisclaimerSkipped(),
          data: FixedApplicationData(runs: fakeRunsWith(view)),
          clock: closingNow,
          locale: locale,
        );
        await openTheRun(tester);
        expect(find.byType(RunScreen), findsOneWidget);
        expect(find.byType(WorksheetPart), findsWidgets);
        final texts = _drawnTexts(tester);
        expect(texts, isNotEmpty);
        // With readings typed, the second column shows its values (answer
        // F19), and no line under the worksheet says it is not shown yet.
        final line = lookupAppLocalizations(locale)
            .worksheetColumnNotDecided('/ .21');
        expect(texts.where((t) => t == line), isEmpty, reason: line);
        for (final text in texts) {
          expect(text, isNot(contains('cell-types.')));
          expect(text, isNot(contains('(question')));
        }
      });
    }
  }
}
