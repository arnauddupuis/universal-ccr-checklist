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

// No file of the screens imports the timer model (decision D64 (c): "no
// file of lib/ui imports lib/rules/timer_model.dart"; docs/step-7/reviews/
// m5/wave-1-round-2-review-z.md, "FOR THE BRIEFS OF TOMORROW", "All screen
// tasks"): its types and the functions a screen may call come through
// runs_repository.dart, which hides the three that build or settle a timer
// from a row of the file. Read from the sources, until the wall test holds
// it (decision D64 (d), kept for Thursday).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A directive (import or export) that names the timer model, however its
/// path is written.
final RegExp _namesTheModel = RegExp(
  r'''^\s*(import|export)\s+['"][^'"]*timer_model\.dart['"]''',
  multiLine: true,
);

/// The functions that build or settle a timer from a row of the file.
final RegExp _buildsATimer = RegExp(
  r'\b(rowTimerOf|settleTimers|timersAtClosing)\b',
);

void main() {
  test('no file of lib/ui or lib/navigation imports the timer model or '
      'names a function that builds or settles a timer from a row', () {
    final files = [
      for (final folder in ['lib/ui', 'lib/navigation'])
        ...Directory(folder)
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart')),
    ];
    expect(files, isNotEmpty);
    final offenders = [
      for (final file in files)
        if (_namesTheModel.hasMatch(file.readAsStringSync()) ||
            _buildsATimer.hasMatch(file.readAsStringSync()))
          file.path,
    ];
    expect(offenders, isEmpty);
    // The join itself reaches the model through the repository's file.
    final join = File('lib/ui/run/run_join.dart').readAsStringSync();
    expect(join, contains('settleStepTimers('));
    expect(join, contains('stepTimersAtClosing('));
  });

  test('the check sees an import of the model written either way', () {
    for (final directive in [
      "import '../../rules/timer_model.dart';",
      "import 'package:universal_ccr_checklist/rules/timer_model.dart' "
          'show TimedRow;',
      '  export "../rules/timer_model.dart";',
    ]) {
      expect(_namesTheModel.hasMatch(directive), isTrue, reason: directive);
    }
    expect(_buildsATimer.hasMatch('final t = rowTimerOf(row, types);'), isTrue);
    expect(_buildsATimer.hasMatch('settleStepTimers(timers, now)'), isFalse);
    expect(_buildsATimer.hasMatch('stepTimersAtClosing(timers, now)'), isFalse);
  });
}
