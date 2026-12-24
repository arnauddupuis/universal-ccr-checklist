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

// The text of the big button stays inside the shape of the button at 200%
// (decision D72 (e)): on a device, at the largest text, the text of the big
// button of the run screen spilled past the rounded ends of its pill on its
// first line (docs/step-7/trip-device-look-200-percent.md, "WHAT A DIVER WHO
// USES THE LARGEST TEXT WOULD MEET": "the text of the big button spills
// past the black pill shape at the left and right ends of its first line").
// The big button of the run screen and the one of the final confirmation,
// in the five languages, on the phone of the look and on a small phone. On
// the fake runs repository with the INVENTED views of the tests.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/routes/run_routes.dart';

import '../../support/app_fixtures.dart';
import 'closing_fixtures.dart';

/// Every corner of the box of each text of [button] is inside the shape of
/// the button, as it is drawn.
void _textInsideShape(WidgetTester tester, Finder button, String where) {
  final material = find
      .descendant(of: button, matching: find.byType(Material))
      .first;
  final shape = tester.widget<Material>(material).shape!;
  final drawn = tester.getRect(material);
  final path = shape.getOuterPath(drawn);
  final texts = find.descendant(of: button, matching: find.byType(RichText));
  expect(texts, findsWidgets);
  for (final element in texts.evaluate()) {
    final box = tester.getRect(find.byWidget(element.widget));
    for (final corner in [
      box.topLeft + const Offset(0.5, 0.5),
      box.topRight + const Offset(-0.5, 0.5),
      box.bottomLeft + const Offset(0.5, -0.5),
      box.bottomRight + const Offset(-0.5, -0.5),
    ]) {
      expect(
        path.contains(corner),
        isTrue,
        reason:
            '$where: the text box $box leaves the shape of $drawn at '
            '$corner',
      );
    }
  }
}

void main() {
  for (final size in const [Size(412, 915), Size(360, 640)]) {
    for (final locale in AppLocalizations.supportedLocales) {
      testWidgets('${locale.languageCode}, ${size.width.round()} dp wide, '
          'text at 200%: the text of the big button of the run screen and of '
          'the final confirmation is inside the shape of its button', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await startApp(
          tester,
          storeWithDisclaimerSkipped(),
          data: FixedApplicationData(runs: fakeRunsWith(completableView())),
          locale: locale,
          clock: closingNow,
          timerAlerts: FakeTimerAlerts(),
        );
        unawaited(RunRoutes.openRun(homeOf(tester), fixtureRunId));
        await tester.pumpAndSettle();
        final onRun = find.byKey(const Key('closingComplete'));
        await tester.ensureVisible(onRun);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        _textInsideShape(tester, onRun, 'run screen');
        await touchBigButton(tester);
        final confirm = find.byKey(const Key('closingCompleteConfirm'));
        await tester.ensureVisible(confirm);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        _textInsideShape(tester, confirm, 'final confirmation');
      });
    }
  }
}
