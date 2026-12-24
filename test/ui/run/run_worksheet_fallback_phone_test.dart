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

// The worksheet drawn by the run screen when no part draws it (the
// fallback, RunWorksheetFallback) on a phone (decision D72 (b): the same
// treatment as the part): each field takes the whole width of the list,
// named ABOVE it, never by a label inside it, and every text and field has
// room. On the fake runs repository with the INVENTED view of
// run_fixtures.dart (its worksheet has typed and computed columns, and a
// warning of each level on a cell: judgedSidewinderShapedView of the screen
// cases is not used here, the view below carries one reading).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/run/run_fields.dart';
import 'package:universal_ccr_checklist/ui/run/run_rows.dart';

import '../text_room.dart';
import 'run_fixtures.dart';

void main() {
  for (final size in const [Size(360, 640), Size(412, 915)]) {
    for (final scale in const [1.0, 2.0]) {
      for (final locale in AppLocalizations.supportedLocales) {
        testWidgets('${locale.languageCode}, ${size.width.round()} dp wide, '
            'text at ${(scale * 100).round()}%: every field of the fallback '
            'of the worksheet is named above it, never inside it, and every '
            'text and field has room down the whole list', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpRunScreen(
            tester,
            fakeRunsWith(
              sidewinderShapedView(
                // TEST FIXTURE, INVENTED: a reading of the first cell.
                entries: {
                  'fixture.C3.1': RunEntryNumber(ExactDecimal.parse('10.35')),
                },
              ),
            ),
            locale: locale,
          );
          final list = find.byKey(const Key('runList'));
          var seen = 0;
          for (var step = 0; step < 80; step++) {
            expect(tester.takeException(), isNull);
            expectTextsHaveRoom(tester, where: 'step $step');
            expectFieldsHaveRoom(tester, where: 'step $step');
            final fields = find.descendant(
              of: find.byType(RunWorksheetFallback),
              matching: find.byType(RunNumberField),
            );
            for (final element in fields.evaluate()) {
              final field = element.widget as RunNumberField;
              if (field.readOnly) continue;
              seen++;
              final input = find.descendant(
                of: find.byWidget(field),
                matching: find.byType(TextField),
              );
              final decoration = tester.widget<TextField>(input).decoration!;
              expect(decoration.label, isNull);
              expect(decoration.labelText, isNull);
              final label = find.descendant(
                of: find.byWidget(field),
                matching: find.text(field.label),
              );
              expect(label, findsOneWidget);
              expect(
                tester.getBottomLeft(label).dy,
                lessThanOrEqualTo(tester.getTopLeft(input).dy),
              );
            }
            final position = tester
                .state<ScrollableState>(
                  find
                      .descendant(of: list, matching: find.byType(Scrollable))
                      .first,
                )
                .position;
            if (position.pixels >= position.maxScrollExtent) break;
            await tester.drag(list, const Offset(0, -300));
            await tester.pumpAndSettle();
          }
          expect(seen, greaterThan(0));
        });
      }
    }
  }
}
