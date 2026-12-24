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

// Every screen of the application, in each state of its case
// (test/ui/screen_cases/), on a small phone at the NORMAL text size and at
// 200%, in the five languages: every text and every field has ROOM
// (decision D72 (c); test/ui/text_room.dart says the two widths and why).
// The worksheet of the run screen could not be used on a phone at the
// normal text size (docs/step-7/trip-device-look-200-percent.md; the
// picture docs/step-7/trip-device-run/worksheet-100-percent.png): its number
// field sat in a column 72 dp wide, the value typed was not visible in it,
// and a warning was drawn one letter per line. The tests of the screens
// (test/ui/screens_test.dart) check that nothing overflows, the contrast and
// the targets; none checked that a text has room.
//
// Why this file and not screens_test.dart: whether a word fits depends on
// the width of the letters, and the font of flutter_test draws every letter
// one em wide, about twice as wide as the Roboto that Android draws: in it,
// "manufacturer's" at 200% is wider than a whole small phone. This file
// loads the Roboto of the Flutter SDK (bin/cache/artifacts/material_fonts,
// the font of Android's Material texts) for its own process, so that a word
// is measured as the phone measures it; screens_test.dart keeps the font of
// flutter_test, wider, for its checks of overflow. The four themes do not
// change a width and are not multiplied here (decision D72 (c)).
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/l10n/app_localizations.dart';

import 'screen_cases/all_cases.dart';
import 'text_room.dart';

/// The folder of the Material fonts of the Flutter SDK that runs the tests.
Directory materialFonts() {
  final roots = [
    ?Platform.environment['FLUTTER_ROOT'],
    // flutter_tester lies in <sdk>/bin/cache/artifacts/engine/<platform>/.
    File(Platform.resolvedExecutable)
        .parent
        .parent
        .parent
        .parent
        .parent
        .parent
        .path,
  ];
  for (final root in roots) {
    final folder = Directory('$root/bin/cache/artifacts/material_fonts');
    if (File('${folder.path}/Roboto-Regular.ttf').existsSync()) return folder;
  }
  throw StateError('no Roboto in the Flutter SDK: looked in $roots');
}

/// Loads the Roboto of the Flutter SDK as the family "Roboto", the family of
/// the Material texts on Android, for the process of this test file.
Future<void> loadRoboto() async {
  final folder = materialFonts();
  final loader = FontLoader('Roboto');
  for (final weight in const [
    'Regular',
    'Italic',
    'Medium',
    'MediumItalic',
    'Bold',
    'BoldItalic',
  ]) {
    final bytes = File('${folder.path}/Roboto-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

Future<void> _frames(WidgetTester tester, {required bool settle}) async {
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Checks that every text and field has room, then scrolls every
/// scrollable of the screen to its end, one step at a time, and checks
/// again at each step; nothing overflows on the way.
Future<void> _roomToTheEnd(
  WidgetTester tester, {
  required bool settle,
  required String where,
}) async {
  expectTextsHaveRoom(tester, where: where);
  expectFieldsHaveRoom(tester, where: where);
  final scrollables = find.byType(Scrollable);
  for (var i = 0; i < scrollables.evaluate().length; i++) {
    final scrollable = scrollables.at(i);
    for (var step = 0; step < 60; step++) {
      final position = tester.state<ScrollableState>(scrollable).position;
      if (position.pixels >= position.maxScrollExtent) break;
      await tester.drag(scrollable, const Offset(0, -300));
      await _frames(tester, settle: settle);
      expect(tester.takeException(), isNull);
      expectTextsHaveRoom(tester, where: '$where, step $step');
      expectFieldsHaveRoom(tester, where: '$where, step $step');
    }
  }
}

void main() {
  setUpAll(loadRoboto);

  test('the texts are measured in Roboto, not in the font of flutter_test', () {
    // The font of flutter_test draws every letter as a square one em wide;
    // Roboto draws "i" far narrower than "W".
    double width(String text) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(fontFamily: 'Roboto', fontSize: 16),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final out = painter.width;
      painter.dispose();
      return out;
    }

    expect(width('iiii'), lessThan(width('WWWW') / 2));
  });

  for (final scale in const [1.0, 2.0]) {
    for (final locale in AppLocalizations.supportedLocales) {
      for (final screenCase in allScreenCases) {
        final size = scale == 1 ? 'the normal text size' : '200% text size';
        testWidgets('${screenCase.name}, ${locale.languageCode}: at $size on '
            'a small phone, from the top of the screen to its end, every text '
            'has room for its words and every field for a value with its '
            'unit (decision D72 (c))', (tester) async {
          smallPhoneAt(tester, scale);
          await openScreenCase(tester, screenCase, locale: locale);
          expect(tester.takeException(), isNull);
          await _roomToTheEnd(
            tester,
            settle: screenCase.settle,
            where: '${screenCase.name}, ${locale.languageCode}, $size',
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
