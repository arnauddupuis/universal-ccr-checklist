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

// The body of a screen that reads the diver's data, in the state "gone" of
// a view model of one row (lib/ui/common/reading_body.dart; decisions D48
// (d), D51 (h)). Engineering of the frame; no requirement of
// REQUIREMENTS.md is proven here. Every text is a TEST FIXTURE.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/ui/common/reading_body.dart';
import 'package:universal_ccr_checklist/ui/common/reading_view_model.dart';

Future<void> _pump(WidgetTester tester, {String? gone}) => tester.pumpWidget(
  MaterialApp(
    localizationsDelegates: applicationLocalizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ReadingBody<String>(
        state: const ScreenGone(),
        loading: 'fixture: loading',
        readFailed: 'fixture: could not be read',
        onRetry: () {},
        ready: (context, data) => Text(data),
        gone: gone,
      ),
    ),
  ),
);

void main() {
  testWidgets('a row that is gone: the screen says so, and offers nothing '
      'to try again (the view model reads it no more)', (tester) async {
    await _pump(tester, gone: 'fixture: gone');
    expect(find.byType(GoneView), findsOneWidget);
    expect(find.text('fixture: gone'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.text('fixture: could not be read'), findsNothing);
  });

  testWidgets('a screen that gives no text for "gone" says that the read '
      'failed, with no button', (tester) async {
    await _pump(tester);
    expect(find.text('fixture: could not be read'), findsOneWidget);
    expect(find.byType(FilledButton), findsNothing);
  });
}
