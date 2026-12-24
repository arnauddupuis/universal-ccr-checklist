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

// Helpers of the tests of the repositories. TEST FIXTURES, INVENTED: the
// files are the invented cell types file "F" and model file "trial" of
// docs/step-7/rules.md, section 3 (test/rules/support/trial.dart); none is
// a limit, level or text of a real rebreather.
import 'dart:convert';

import 'package:universal_ccr_checklist/data/format/format_encoder.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../../rules/support/trial.dart' as trial;
import '../format/fixtures.dart' show appTextsJson, draftSheet, src;

/// The invented shipped files: "F", "trial" (as [given] builds them, the
/// files of rules.md by default), and the invented texts file, as the
/// decoder of a shipped file accepts them.
List<ShippedFile> trialFiles([trial.Trial? given]) {
  final t = given ?? trial.Trial();
  String text(Map<String, Object?> json) => formatJsonText(json);
  // The files of the decision tables are built in memory; a shipped file
  // also names its draft sheet and gives a source to each formula.
  Map<String, Object?> mutable(Map<String, Object?> json) =>
      jsonDecode(jsonEncode(json)) as Map<String, Object?>;
  final cellTypes = mutable(encodeCellTypesFile(t.cellTypes()))
    ..['sheet'] = draftSheet('cell-types.md');
  for (final d in cellTypes['worksheetDefinitions']! as List<Object?>) {
    for (final p in (d! as Map<String, Object?>)['parts']! as List<Object?>) {
      final formula = (p! as Map<String, Object?>)['formula'];
      if (formula is Map<String, Object?>) formula['sources'] = src();
    }
  }
  final model = mutable(encodeModelFile(t.model()))
    ..['sheet'] = draftSheet('trial.md');
  // A shipped file says whether a typed column is required, and the
  // hardware of each row with a tick.
  for (final w in model['worksheets']! as List<Object?>) {
    for (final c in (w! as Map<String, Object?>)['columns']! as List<Object?>) {
      final holds = (c! as Map<String, Object?>)['holds'];
      if (holds is Map<String, Object?>) holds['required'] ??= true;
    }
  }
  for (final l in model['lists']! as List<Object?>) {
    for (final s
        in (l! as Map<String, Object?>)['sections']! as List<Object?>) {
      for (final r in (s! as Map<String, Object?>)['rows']! as List<Object?>) {
        final row = r! as Map<String, Object?>;
        if (!row.containsKey('tick')) continue;
        row['hardware'] ??= 'always';
        row['values'] ??= <Object?>[];
        // Each computed column of W1 is shown at the row that fills its
        // last input.
        final extra = {'trial.R8': 'trial.C2', 'trial.R9': 'trial.C4'};
        if (extra[row['id']] case final column?) {
          final fill = (row['fills']! as List<Object?>).first!;
          ((fill as Map<String, Object?>)['columns']! as List<Object?>).add(
            column,
          );
        }
        for (final duration in (row['durations'] as List<Object?>?) ?? []) {
          (duration! as Map<String, Object?>)['sources'] ??= src();
        }
      }
    }
  }
  return [
    ShippedFile(cellTypesFileName, utf8.encode(text(cellTypes))),
    ShippedFile(
      appTextsFileName,
      utf8.encode(
        '${const JsonEncoder.withIndent('  ').convert(appTextsJson())}\n',
      ),
    ),
    ShippedFile('trial.json', utf8.encode(text(model))),
  ];
}
