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

// Nothing but the settings reads the setting Metric or Imperial (decision
// D44 (ae)): no screen of M4 shows a pressure or a depth, so the setting
// changes nothing else. The files of lib/ are read as text: a file that
// names the setting, its type or its field, outside the layer, the
// repositories and the settings screen, fails here. Whether this proves the
// two requirements of REQUIREMENTS.md, line 37, on the pressures and the
// depths for the gate of M4 is decided at the review of the gate (decision
// D44 (ae)): this test names no requirement.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The folders whose files may read the setting.
const List<String> _readers = [
  'lib/data/db/',
  'lib/data/repositories/',
  // Decision D65 (f): a start, while the setting is not chosen, first asks
  // for it and saves it through the settings of the diver; decision D66
  // (c): that choice is a helper of lib/ui/settings
  // (start_system_choice.dart), and the screens that start a checklist
  // never name the setting.
  'lib/ui/settings/',
];

/// What a file that reads the setting names.
final RegExp _setting = RegExp(r'MeasurementSystem|measurementSystem');

void main() {
  final files = [
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart')) f,
  ];

  test('no file of lib/ but the layer, the repositories and the settings '
      'screen names the setting Metric or Imperial', () {
    final readers = [
      for (final f in files)
        if (_setting.hasMatch(f.readAsStringSync()))
          f.path.replaceAll(r'\', '/'),
    ];
    expect(files, isNotEmpty);
    expect([
      for (final path in readers)
        if (!_readers.any(path.startsWith)) path,
    ], isEmpty);
    // The check can fail: the settings screen names it.
    expect(readers, contains('lib/ui/settings/settings_screen.dart'));
  });
}
