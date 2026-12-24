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

// Decision A of milestone M3: the rules are pure functions. No file of
// lib/rules imports Flutter, the database, a clock, a file or a screen:
// only dart:core libraries, lib/core/numbers, lib/core/dates and
// lib/data/format (docs/step-7/rules.md, 2.1).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final RegExp _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// The imports of [text] that the rules may not have.
List<String> forbiddenImports(String text) => [
  for (final m in _directive.allMatches(text))
    if (!_allowed(m.group(1)!)) m.group(1)!,
];

bool _allowed(String uri) {
  if (uri == 'dart:core' || uri == 'dart:math' || uri == 'dart:collection') {
    return true;
  }
  if (uri.startsWith('dart:') || uri.startsWith('package:')) return false;
  // A file of lib/rules itself.
  if (!uri.startsWith('../')) return true;
  return uri.startsWith('../core/numbers/') ||
      uri.startsWith('../core/dates/') ||
      uri.startsWith('../data/format/');
}

void main() {
  test('no file of lib/rules imports anything but the pure parts it may '
      'use', () {
    final files = Directory('lib/rules')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);
    for (final file in files) {
      final text = file.readAsStringSync();
      expect(forbiddenImports(text), isEmpty, reason: file.path);
      expect(text, isNot(contains('DateTime.now')), reason: file.path);
      expect(text, isNot(contains('Stopwatch')), reason: file.path);
    }
  });

  test('the check refuses what the rules may not import', () {
    for (final bad in [
      "import 'package:flutter/foundation.dart';",
      "import 'package:drift/drift.dart';",
      "import 'dart:io';",
      "import 'dart:async';",
      "import '../data/db/local_database.dart';",
      "import '../data/seeding/frozen_copies.dart';",
      "import '../ui/home/home_screen.dart';",
      "export '../startup/start_up.dart';",
    ]) {
      expect(forbiddenImports(bad), isNotEmpty, reason: bad);
    }
    for (final good in [
      "import '../core/numbers/exact_decimal.dart';",
      "import '../core/dates/calendar_date.dart';",
      "import '../data/format/format_model.dart';",
      "import 'limits.dart';",
    ]) {
      expect(forbiddenImports(good), isEmpty, reason: good);
    }
  });
}
