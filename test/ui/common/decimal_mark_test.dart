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

// The one shared helper of the decimal mark (lib/ui/common/decimal_mark.dart;
// plan, default P4: "Numbers are shown with the mark of the phone's region";
// decision D44 (o)). Engineering of the presentation; no requirement of
// REQUIREMENTS.md is proven here. The regions are TEST FIXTURES.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/ui/common/decimal_mark.dart';

/// The mark that [phoneDecimalMark] gives with the phone in [phone] and the
/// application in [application].
Future<String> _markOf(
  WidgetTester tester,
  List<Locale> phone, {
  Locale application = const Locale('en'),
}) async {
  tester.platformDispatcher.localesTestValue = phone;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  late String mark;
  await tester.pumpWidget(
    Localizations(
      locale: application,
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Builder(
        builder: (context) {
          mark = phoneDecimalMark(context);
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return mark;
}

void main() {
  testWidgets('the mark of the region of the first language of the phone', (
    tester,
  ) async {
    for (final (phone, expected) in [
      (const Locale('fr', 'FR'), ','),
      (const Locale('de', 'DE'), ','),
      (const Locale('pl', 'PL'), ','),
      (const Locale('es', 'ES'), ','),
      (const Locale('en', 'US'), '.'),
      (const Locale('en', 'GB'), '.'),
      // A language with no region: the mark of the language.
      (const Locale('fr'), ','),
    ]) {
      expect(await _markOf(tester, [phone]), expected, reason: '$phone');
    }
  });

  testWidgets('the region of the phone, never the language of the '
      'application', (tester) async {
    expect(
      await _markOf(tester, [
        const Locale('fr', 'FR'),
      ], application: const Locale('en')),
      ',',
    );
    expect(
      await _markOf(tester, [
        const Locale('en', 'US'),
      ], application: const Locale('fr')),
      '.',
    );
  });

  testWidgets('only the first language of the phone counts', (tester) async {
    expect(
      await _markOf(tester, [const Locale('en', 'US'), const Locale('fr')]),
      '.',
    );
  });

  testWidgets('a region whose mark is neither a comma nor a point, or that '
      'the symbols of intl do not know, is shown with a point', (tester) async {
    // TEST FIXTURE: the Arabic of Egypt, whose mark is not a comma nor a
    // point in intl; a language that intl does not know.
    expect(await _markOf(tester, [const Locale('ar', 'EG')]), '.');
    expect(await _markOf(tester, [const Locale('xx', 'YY')]), '.');
  });
}
