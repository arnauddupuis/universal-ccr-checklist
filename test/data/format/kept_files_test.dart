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

// The kept folder of generated checklist files (decision D31 of
// docs/step-7/decisions.md: "Before the first build goes to a tester: a kept
// folder of generated files, never written again, that every later decoder
// must read"; decision D47 (15)).
//
// test/data/format/kept/ holds the three files that tools/content/generate.py
// wrote from the sheets of docs/content as they were committed at 0a5ba6d,
// copied once, byte for byte, before the growth of the format of D47. Within
// version 1 the decoder may come to accept more, never less (D31): so every
// later decoder must read them as shipped, and encode them back to the same
// bytes.
//
// They are never written again. This test holds that: the SHA-256 of each
// file is written below, and a file that changes, or a file added to or
// removed from the folder, fails it. A new kept file is a new name with its
// own line here, never a change of one of these.

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/format_encoder.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

const keptFolder = 'test/data/format/kept';

/// The SHA-256 of each kept file, as it was copied. Never changed.
const keptHashes = <String, String>{
  'app-texts.json':
      '1ffa7f8604ebe9f3c538a6dabfc4a0d93e9b2971d3d32e2e9e846fb60ebd51b2',
  'cell-types.json':
      '9eb6994cfea7bdcb77039006d89accaa98782a66bc92066ba2272b0d955da600',
  'sidewinder.json':
      'c49e712aed610e45862ff82aee56c1e1ade3e80492700b18cf70341c49aabf38',
};

String keptText(String name) =>
    File('$keptFolder/$name').readAsStringSync(encoding: utf8);

void main() {
  test('the kept folder holds exactly the kept files, unchanged', () {
    final names = [
      for (final f in Directory(keptFolder).listSync().whereType<File>())
        f.uri.pathSegments.last,
    ]..sort();
    expect(names, keptHashes.keys.toList()..sort());
    for (final e in keptHashes.entries) {
      final bytes = File('$keptFolder/${e.key}').readAsBytesSync();
      expect(sha256.convert(bytes).toString(), e.value, reason: e.key);
    }
  });

  test('every kept file decodes as shipped and encodes to the same bytes', () {
    final texts = decodeAppTextsFileText(keptText('app-texts.json'));
    expect(texts.errors, isEmpty);
    expect(
      formatJsonText(encodeAppTextsFile(texts.file!)),
      keptText('app-texts.json'),
    );
    expect(texts.file!.sheetStatus, SheetStatus.draft);

    final cells = decodeCellTypesFileText(keptText('cell-types.json'));
    expect(cells.errors, isEmpty);
    expect(
      formatJsonText(encodeCellTypesFile(cells.file!)),
      keptText('cell-types.json'),
    );
    expect(cells.file!.sheetStatus, SheetStatus.draft);

    final model = decodeModelFileText(
      keptText('sidewinder.json'),
      origin: ChecklistOrigin.shipped,
      cellTypes: cells.file!,
      appTexts: texts.file!,
    );
    expect(model.errors, isEmpty);
    expect(model.file!.origin, ChecklistOrigin.shipped);
    expect(
      formatJsonText(encodeModelFile(model.file!.file)),
      keptText('sidewinder.json'),
    );
    expect(model.file!.file.sheetStatus, SheetStatus.draft);
  });
}
