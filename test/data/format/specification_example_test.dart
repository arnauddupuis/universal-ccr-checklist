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

// The complete example of docs/step-7/checklist-format.md, whose values are
// INVENTED, is a valid file: it is decoded here, with the INVENTED cell
// types and application texts files of fixtures.dart. And the table of the
// words that the file and the database share is that of the code.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_encoder.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

import 'fixtures.dart';

void main() {
  test('the complete example of the specification is a valid model file', () {
    final text = File('docs/step-7/checklist-format.md').readAsStringSync();
    final blocks = RegExp(
      r'```json\n(.*?)\n```',
      dotAll: true,
    ).allMatches(text).map((m) => m.group(1)!).toList();
    expect(blocks, hasLength(1));
    final result = decodeModelFileText(
      blocks.single,
      origin: ChecklistOrigin.shipped,
      cellTypes: decodeCellTypesFile(cellTypesJson()).file!,
      appTexts: decodeAppTextsFile(appTextsJson()).file!,
    );
    expect(result.errors, isEmpty);
    final file = result.file!.file;
    expect(file.sheetStatus, SheetStatus.draft);
    // The example is written in the canonical form, key order aside.
    expect(
      deepEquals(copy(encodeModelFile(file)), jsonDecode(blocks.single)),
      isTrue,
    );
  });

  test('the table "One vocabulary with the database" gives the words of '
      'the code, in its order', () {
    final text = File('docs/step-7/checklist-format.md').readAsStringSync();
    final start = text.indexOf('## One vocabulary with the database');
    expect(start, isNot(-1));
    final next = text.indexOf('\n## ', start + 1);
    final end = next == -1 ? text.length : next;
    final rows = {
      for (final line in text.substring(start, end).split('\n'))
        if (RegExp(r'^\| `').hasMatch(line))
          line.split('|')[1].trim().replaceAll('`', ''): RegExp(r'`([^`]+)`')
              .allMatches(line.split('|')[2])
              .map((m) => m[1]!)
              .toList(),
    };
    final code = <String, List<WireEnum>>{
      'ChecklistOrigin': ChecklistOrigin.values,
      'SheetStatus': SheetStatus.values,
      'ListKind': ListKind.values,
      'WarningLevel': WarningLevel.values,
      'LimitSide': LimitSide.values,
      'CellKind': CellKind.values,
      'SourceKind': SourceKind.values,
      'FormatUnit': FormatUnit.values,
    };
    expect(rows.keys.toSet(), code.keys.toSet());
    for (final MapEntry(:key, :value) in code.entries) {
      expect(rows[key], value.map((v) => v.wire).toList(), reason: key);
    }
  });
}
