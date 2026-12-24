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

// A depth or a weight of a run started before the Metric or Imperial
// setting was chosen (task G of the trip build, second part; decision D65
// (f)): its field says, in plain words, to choose the setting in the
// settings, with a button that opens them; never "not decided yet
// (question ...)" for it. A unit that waits for a question of a content
// sheet keeps its own sentence. On the fake runs repository with the
// INVENTED view of run_fixtures.dart, whose depth (fixture.V1) is given the
// wait of the setting, and whose weight (fixture.V17) waits for the
// INVENTED question fixture.Q9.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';

import '../../support/app_fixtures.dart';
import 'run_fixtures.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The unit of a depth while the setting is not chosen, as the seam names
/// it.
const RunUnit _notChosen = RunUnitNotDecided(
  WaitsFor(unitsSettingNotChosenKey),
);

Finder get _sentence => find.text(_en.runUnitsSettingNotChosen);

Finder get _button => find.widgetWithText(TextButton, _en.runOpenSettings);

Future<void> _see(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a depth whose unit waits for the setting says to choose it in '
      'the settings, with a button; never "not decided yet" with the key of '
      'the setting', (tester) async {
    await pumpRunScreen(
      tester,
      fakeRunsWith(sidewinderShapedView(depthUnit: _notChosen)),
    );
    expect(_sentence, findsOneWidget);
    expect(_button, findsOneWidget);
    expect(
      find.textContaining(unitsSettingNotChosenKey, skipOffstage: false),
      findsNothing,
    );
    // The button is a target for wet hands, as the other buttons of the
    // run screen.
    await _see(tester, _button);
    final size = tester.getSize(_button);
    final other = tester.getSize(
      find.byKey(const ValueKey('runMore.fixture.R8')),
    );
    expect(size.height, greaterThanOrEqualTo(other.height));
  });

  testWidgets('a unit that waits for a question of a content sheet keeps '
      '"not decided yet" with its question, and offers no way to the '
      'settings', (tester) async {
    await pumpRunScreen(tester, fakeRunsWith(sidewinderShapedView()));
    await _see(tester, find.text(_en.runUnitNotDecided('fixture.Q9')));
    expect(find.text(_en.runUnitNotDecided('fixture.Q9')), findsOneWidget);
    expect(_sentence, findsNothing);
    expect(_button, findsNothing);
  });

  testWidgets('a closed run shows the value as typed, with no sentence and '
      'no button: nothing can be entered there', (tester) async {
    await pumpRunScreen(
      tester,
      fakeRunsWith(
        sidewinderShapedView(
          state: RunState.completed,
          depthUnit: _notChosen,
          // INVENTED: what was typed before the setting was chosen, kept as
          // a text.
          entries: {'fixture.V1': const RunEntryTyping('12')},
        ),
      ),
    );
    expect(_sentence, findsNothing);
    // Nor the sentence joined to the value in one line ("12 <sentence>"):
    // an exact text could not see it (docs/step-7/reviews/m5/
    // wave-3-review-g.md, "Should" 4, fault F9).
    expect(
      find.textContaining(_en.runUnitsSettingNotChosen, skipOffstage: false),
      findsNothing,
    );
    expect(_button, findsNothing);
    expect(
      find.textContaining(unitsSettingNotChosenKey, skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('the button opens the settings, where the setting is chosen', (
    tester,
  ) async {
    await startApp(
      tester,
      storeWithDisclaimerSkipped(),
      data: FixedApplicationData(
        runs: fakeRunsWith(sidewinderShapedView(depthUnit: _notChosen)),
      ),
      clock: () => DateTime(2026, 12, 7, 10),
    );
    unawaited(
      RunRoutes.openRun(
        tester.element(find.byType(HomeScreen, skipOffstage: false)),
        fixtureRunId,
      ),
    );
    await tester.pumpAndSettle();
    await _see(tester, _button);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text(_en.settingsMeasurementHeader), findsOneWidget);
  });
}
