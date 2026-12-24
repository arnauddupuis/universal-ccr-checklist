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

// The parts of milestone M6 (lib/ui/run/parts/: the timer of a timed step
// and the table of a worksheet) reach the run screen through ONE door: the
// route of a run puts them in the slot of the screen (`RunScreen.parts`),
// so that the screen and its rows know only the seam `RunRowParts`
// (docs/step-7/reviews/m5/wave-1-review-z.md, "Thursday's correction
// round": "A wall rule: only the route file imports lib/ui/run/parts/").
// Read from the sources.
//
// Two other files import one file of the parts each, for a reason of
// their own, and only that file (task K2 of the trip build found them on
// `main` at 2758760, where the brief said that only the route did):
// - lib/ui/run/run_screen.dart takes `durationWords` from part_texts.dart,
//   so that the alert of the end of a timer that the screen asks again has
//   the words the part schedules with (decision D65 (j));
// - lib/ui/history/record_screen.dart draws the rows of a record with the
//   parts, read only (task H of the trip build), as the route does for a
//   run.
// Any other import of the parts, or another file of the parts imported by
// these two, fails.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The folder of the parts.
const String _parts = 'lib/ui/run/parts/';

/// Each file of lib/ that may import a file of the parts, with the files
/// of the parts it may import.
const Map<String, Set<String>> _allowed = {
  'lib/navigation/routes/run_routes.dart': {
    'lib/ui/run/parts/m6_run_row_parts.dart',
  },
  'lib/ui/run/run_screen.dart': {'lib/ui/run/parts/part_texts.dart'},
  'lib/ui/history/record_screen.dart': {
    'lib/ui/run/parts/m6_run_row_parts.dart',
  },
};

/// Every directive of [source] (an import, an export, with the second
/// address of a conditional import), as written.
final RegExp _directive = RegExp(
  r'''^\s*(?:import|export)\s+([^;]*);''',
  multiLine: true,
);

/// Every address written in a directive.
final RegExp _address = RegExp(r'''['"]([^'"]+)['"]''');

/// The files of lib/ that [file] (a path under lib/) imports or exports,
/// as paths under lib/; addresses of other packages and of `dart:` are left
/// out.
Set<String> importsOf(String file, String source) {
  final out = <String>{};
  for (final directive in _directive.allMatches(source)) {
    for (final address in _address.allMatches(directive.group(1)!)) {
      final uri = address.group(1)!;
      const package = 'package:universal_ccr_checklist/';
      if (uri.startsWith(package)) {
        out.add('lib/${uri.substring(package.length)}');
      } else if (!uri.contains(':')) {
        out.add(_normalised('${File(file).parent.path}/$uri'));
      }
    }
  }
  return out;
}

String _normalised(String path) {
  final parts = <String>[];
  for (final part in path.split('/')) {
    if (part == '..') {
      parts.removeLast();
    } else if (part != '.' && part.isNotEmpty) {
      parts.add(part);
    }
  }
  return parts.join('/');
}

/// Each import of a file of the parts by a file of lib/ outside the parts
/// that [_allowed] does not allow, as "`<file> imports <part>`".
List<String> offendersIn(Map<String, String> sources) => [
  for (final MapEntry(key: file, value: source) in sources.entries)
    if (!file.startsWith(_parts))
      for (final imported in importsOf(file, source))
        if (imported.startsWith(_parts) &&
            !(_allowed[file]?.contains(imported) ?? false))
          '$file imports $imported',
];

void main() {
  test('only the route of a run imports the parts of M6 into the run screen '
      '(and the two files named at the head of this test, each the one file '
      'of the parts named for it)', () {
    final sources = {
      for (final file
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')))
        file.path: file.readAsStringSync(),
    };
    expect(sources, contains('lib/navigation/routes/run_routes.dart'));
    expect(offendersIn(sources), isEmpty);
    // The route does put the parts in the slot.
    expect(
      importsOf(
        'lib/navigation/routes/run_routes.dart',
        sources['lib/navigation/routes/run_routes.dart']!,
      ),
      contains('lib/ui/run/parts/m6_run_row_parts.dart'),
    );
  });

  test('the check sees an import of the parts written every way', () {
    for (final (file, directive) in [
      ('lib/ui/run/run_screen.dart', "import 'parts/m6_run_row_parts.dart';"),
      (
        'lib/ui/run/run_rows.dart',
        "import 'parts/part_texts.dart' show durationWords;",
      ),
      (
        'lib/ui/home/home_screen.dart',
        "import 'package:universal_ccr_checklist/ui/run/parts/"
            "worksheet_part.dart';",
      ),
      (
        'lib/ui/home/home_screen.dart',
        "export '../run/parts/timed_step_part.dart';",
      ),
      (
        'lib/ui/run/run_fields.dart',
        "import 'x.dart' if (dart.library.io) 'parts/linked_scrolls.dart';",
      ),
      (
        'lib/navigation/routes/run_routes.dart',
        "import '../../ui/run/parts/worksheet_part.dart';",
      ),
    ]) {
      expect(offendersIn({file: directive}), hasLength(1), reason: directive);
    }
    // What is allowed stays allowed; a file of the parts imports the parts.
    expect(
      offendersIn({
        'lib/navigation/routes/run_routes.dart':
            "import '../../ui/run/parts/m6_run_row_parts.dart';",
        'lib/ui/run/run_screen.dart':
            "import 'parts/part_texts.dart' show durationWords;",
        'lib/ui/run/parts/timed_step_part.dart': "import 'part_texts.dart';",
      }),
      isEmpty,
    );
  });
}
