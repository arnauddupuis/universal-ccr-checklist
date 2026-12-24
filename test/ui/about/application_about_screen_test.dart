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

// The About screen of the application (question U11 of
// docs/step-7/questions-for-arnaud.md, Arnaud's answer of 2026-12-23: "both,
// starting 2026, yes for the Apache header"), opened from the last row of the
// settings: the name of the application, the version name of the package
// when the build gives one, the copyright notice of the file NOTICE, the
// licence and the sentence of the disclaimer; what a screen reader hears; the
// way back. The room of the screen at 100% and 200% in the five languages is
// held by test/ui/screens_room_test.dart and test/ui/screens_test.dart on
// the cases of test/ui/screen_cases/settings_cases.dart, and that it shows no
// version of a list by test/ui/about/version_only_on_about_test.dart.
import 'dart:async';
import 'dart:io';

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/app.dart' show applicationName;
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';
import 'package:universal_ccr_checklist/navigation/app_navigation.dart';
import 'package:universal_ccr_checklist/ui/about/application_about_screen.dart';
import 'package:universal_ccr_checklist/ui/home/home_screen.dart';
import 'package:universal_ccr_checklist/ui/settings/settings_screen.dart';

import '../../support/app_fixtures.dart';
import '../../support/disclaimer_text.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// PLAT-29, REQUIREMENTS.md line 34, with the part of it that U11 settles.
const String _plat29 =
    'PLAT-29, REQUIREMENTS.md line 34: "The copyright owner is Arnaud '
    'Dupuis."; U11: "both, starting 2026, yes for the Apache header".';

/// The one line of the file NOTICE that starts with "Copyright ".
String _noticeCopyrightLine() =>
    File('NOTICE')
        .readAsLinesSync()
        .singleWhere((line) => line.startsWith('Copyright '));

/// The version name of pubspec.yaml: its line "version:", before the "+".
String _pubspecVersionName() {
  final line = File('pubspec.yaml')
      .readAsLinesSync()
      .singleWhere((l) => l.startsWith('version:'));
  return line.substring('version:'.length).trim().split('+').first;
}

/// The text drawn in the line of the screen keyed [key].
Finder _line(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text));

/// Opens the settings above the home screen, then the About screen by the
/// last row of the settings.
Future<void> _openFromSettings(WidgetTester tester) async {
  unawaited(
    AppNavigation.openSettings(tester.element(find.byType(HomeScreen))),
  );
  await tester.pumpAndSettle();
  final row = find.byKey(const Key('openApplicationAbout'));
  await tester.scrollUntilVisible(
    row,
    200,
    maxScrolls: 200,
    scrollable: find
        .descendant(
          of: find.byType(SettingsScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(row);
  await tester.pumpAndSettle();
}

/// Every node of the views of the test.
List<SemanticsNode> _nodes(WidgetTester tester) {
  final out = <SemanticsNode>[];
  bool visit(SemanticsNode node) {
    out.add(node);
    node.visitChildren(visit);
    return true;
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    if (root != null) visit(root);
  }
  return out;
}

void main() {
  test('$_plat29 The copyright line of the application is ONE constant, the '
      'copyright line of NOTICE, with the year of his answer', () {
    expect(copyrightNotice, _noticeCopyrightLine());
    expect(copyrightNotice, 'Copyright 2026 Arnaud Dupuis');
  });

  test('the version name that the build gives the code is the version of '
      'pubspec.yaml before its "+" (flutter test passes it as the build '
      'commands do)', () {
    expect(packageVersionName, isNotEmpty);
    expect(packageVersionName, _pubspecVersionName());
  });

  testWidgets('$_plat29 The last row of the settings opens the About screen: '
      'the name of the application, the version name of the package, the '
      'copyright notice, the licence and the sentence of the disclaimer, in '
      'that order; back comes back to the settings', (tester) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    await _openFromSettings(tester);
    expect(find.byType(ApplicationAboutScreen), findsOneWidget);
    expect(find.text(_en.aboutApplicationTitle), findsOneWidget);
    final lines = [
      ('aboutApplicationName', applicationName),
      (
        'aboutApplicationVersion',
        _en.aboutApplicationVersion(_pubspecVersionName()),
      ),
      ('aboutApplicationCopyright', 'Copyright 2026 Arnaud Dupuis'),
      (
        'aboutApplicationLicence',
        'Licensed under the Apache License, Version 2.0',
      ),
      // The text of the disclaimer, the text of TX1 of
      // docs/content/app-texts.md, which begins with the sentence of
      // REQUIREMENTS.md, line 11: "The application does not replace the
      // manufacturer's procedures or proper rebreather training."
      ('aboutApplicationDisclaimer', disclaimerTextOfTx1()),
    ];
    expect(
      disclaimerTextOfTx1(),
      startsWith(
        "The application does not replace the manufacturer's procedures or "
        'proper rebreather training.',
      ),
    );
    var above = double.negativeInfinity;
    for (final (key, text) in lines) {
      final finder = key == 'aboutApplicationName'
          ? find.byKey(Key(key))
          : _line(key);
      expect(tester.widget<Text>(finder).data, text, reason: key);
      final top = tester.getTopLeft(finder).dy;
      expect(top, greaterThan(above), reason: key);
      above = top;
    }
    // Nothing on the screen can be changed.
    expect(find.byType(EditableText), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('a build that gives no version name: its line is left out, '
      'never guessed; the other lines stay', (tester) async {
    await startApp(tester, storeWithDisclaimerSkipped());
    unawaited(
      Navigator.of(tester.element(find.byType(HomeScreen))).push(
        MaterialPageRoute<void>(
          builder: (_) => const ApplicationAboutScreen(versionName: ''),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('aboutApplicationVersion')), findsNothing);
    expect(find.text(copyrightNotice), findsOneWidget);
    expect(find.text(_en.aboutApplicationLicence), findsOneWidget);
    expect(find.text(_en.disclaimerText), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('${locale.languageCode}: the name of the application, the '
        'copyright notice and the name of the licence are not translated; '
        'the sentence of the disclaimer is the one of the disclaimer', (
      tester,
    ) async {
      final texts = lookupAppLocalizations(locale);
      await startApp(tester, storeWithDisclaimerSkipped(), locale: locale);
      await _openFromSettings(tester);
      expect(
        tester.widget<Text>(find.byKey(const Key('aboutApplicationName'))).data,
        applicationName,
      );
      expect(
        tester.widget<Text>(_line('aboutApplicationCopyright')).data,
        copyrightNotice,
      );
      expect(
        tester.widget<Text>(_line('aboutApplicationLicence')).data,
        endsWith('Apache License, Version 2.0'),
      );
      expect(
        tester.widget<Text>(_line('aboutApplicationDisclaimer')).data,
        texts.disclaimerText,
      );
      expect(find.text(texts.aboutApplicationTitle), findsOneWidget);
    });
  }

  testWidgets('What a screen reader hears: the title of the screen and the '
      'name of the application as headings, then each line once, as a node '
      'of its own', (tester) async {
    final semantics = tester.ensureSemantics();
    await startApp(tester, storeWithDisclaimerSkipped());
    await _openFromSettings(tester);
    expect(
      tester.getSemantics(find.byKey(const Key('aboutApplicationTitle'))),
      isSemantics(label: _en.aboutApplicationTitle, isHeader: true),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('aboutApplicationName'))),
      isSemantics(label: applicationName, isHeader: true),
    );
    final lines = [
      _en.aboutApplicationVersion(_pubspecVersionName()),
      copyrightNotice,
      _en.aboutApplicationLicence,
      _en.disclaimerText,
    ];
    for (final (index, key) in [
      'aboutApplicationVersion',
      'aboutApplicationCopyright',
      'aboutApplicationLicence',
      'aboutApplicationDisclaimer',
    ].indexed) {
      expect(
        tester.getSemantics(_line(key)),
        isSemantics(label: lines[index]),
        reason: key,
      );
    }
    final labels = [for (final node in _nodes(tester)) node.label];
    for (final line in [applicationName, ...lines]) {
      expect(labels.where((l) => l == line), hasLength(1), reason: line);
    }
    semantics.dispose();
  });
}
