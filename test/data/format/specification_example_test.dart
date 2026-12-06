// The complete example of docs/step-7/checklist-format.md, whose values are
// INVENTED, is a valid file: it is decoded here, with the INVENTED cell
// types and application texts files of fixtures.dart.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/cross_file_check.dart';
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
    );
    expect(result.errors, isEmpty);
    final file = result.file!.file;
    expect(file.isDraft, isTrue);
    expect(
      checkModelReferences(
        file,
        cellTypes: decodeCellTypesFile(cellTypesJson()).file!,
        appTexts: decodeAppTextsFile(appTextsJson()).file!,
      ),
      isEmpty,
    );
    // The example is written in the canonical form, key order aside.
    expect(
      deepEquals(copy(encodeModelFile(file)), jsonDecode(blocks.single)),
      isTrue,
    );
  });
}
