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

/// The shipped content of the installed application: the checklist files of
/// `assets/checklists/`, read and decoded with the strict decoder at every
/// start (docs/step-7/seeding.md).
///
/// Pure Dart: no Flutter import. Reading the files from the assets is
/// `asset_shipped_files.dart`.
library;

import 'dart:convert';

import '../format/cross_file_check.dart';
import '../format/format_error.dart';
import '../format/format_model.dart';
import '../format/model_decoder.dart';
import '../format/shared_decoders.dart';

/// The name of the cell types file among the shipped files: the generator
/// names each file after its sheet (docs/step-7/checklist-format.md, "The
/// generator"), and the cell types sheet is `cell-types.md`.
const String cellTypesFileName = 'cell-types.json';

/// The name of the application texts file among the shipped files.
const String appTextsFileName = 'app-texts.json';

/// How many errors of a refused file [ShippedFilesException] keeps.
const int keptErrors = 5;

/// One shipped file: its name in `assets/checklists/` and its bytes.
class ShippedFile {
  /// The file [name], holding [bytes].
  const ShippedFile(this.name, this.bytes);

  /// Its name, for example `sidewinder.json`.
  final String name;

  /// Its content, as shipped.
  final List<int> bytes;
}

/// Gives the shipped files: the assets in the application, a folder in a
/// test.
abstract interface class ShippedFileSource {
  /// Every shipped checklist file, sorted by name.
  Future<List<ShippedFile>> read();
}

/// Why the shipped files could not be used.
enum ShippedFilesProblem {
  /// No cell types file is shipped.
  noCellTypesFile,

  /// No application texts file is shipped.
  noApplicationTextsFile,

  /// A file is not UTF-8.
  notUtf8,

  /// The decoder refused a file.
  refused,

  /// Two model files hold the same model.
  sameModelTwice,
}

/// The shipped files cannot be used: nothing of them is written to the
/// database. Names the file, and keeps its first [keptErrors] errors.
final class ShippedFilesException implements Exception {
  /// A failure of [problem] in the file [fileName], with its first [errors].
  ShippedFilesException(
    this.problem, {
    this.fileName,
    List<FormatError> errors = const [],
  }) : errors = List.unmodifiable(errors.take(keptErrors));

  /// What went wrong.
  final ShippedFilesProblem problem;

  /// The file, when one file is at fault.
  final String? fileName;

  /// Its first errors, for a file that the decoder refused.
  final List<FormatError> errors;

  @override
  String toString() =>
      'ShippedFilesException(${problem.name}'
      '${fileName == null ? '' : ', $fileName'})'
      '${errors.isEmpty ? '' : ': ${errors.map((e) => '${e.path} ${e.id.name}').join('; ')}'}';
}

/// One shipped model file, decoded.
class ShippedModelFile {
  /// The file [fileName], whose text is [text], decoded as [loaded].
  const ShippedModelFile({
    required this.fileName,
    required this.text,
    required this.loaded,
  });

  /// Its name.
  final String fileName;

  /// Its text, exactly as shipped: the body of each of its lists in the
  /// database.
  final String text;

  /// The file, decoded as shipped.
  final LoadedModelFile loaded;
}

/// Everything the installed application ships, decoded.
class ShippedContent {
  /// The decoded files; the list is copied.
  ShippedContent({
    required this.cellTypes,
    required this.cellTypesText,
    required this.appTexts,
    required this.appTextsText,
    required List<ShippedModelFile> models,
  }) : models = List.unmodifiable(models);

  /// The cell types file.
  final CellTypesFile cellTypes;

  /// Its text, as shipped.
  final String cellTypesText;

  /// The application texts file.
  final AppTextsFile appTexts;

  /// Its text, as shipped.
  final String appTextsText;

  /// The model files, sorted by file name.
  final List<ShippedModelFile> models;
}

/// [file] as text: a [ShippedFilesException] when it is not UTF-8. A leading
/// byte order mark is kept, so that the decoder refuses it with its own
/// message (Dart's UTF-8 decoder would drop it without a word).
String _text(ShippedFile file) {
  final bytes = file.bytes;
  final mark =
      bytes.length >= 3 &&
      bytes[0] == 0xEF &&
      bytes[1] == 0xBB &&
      bytes[2] == 0xBF;
  try {
    final text = utf8.decode(bytes);
    return mark ? '﻿$text' : text;
  } on FormatException {
    throw ShippedFilesException(
      ShippedFilesProblem.notUtf8,
      fileName: file.name,
    );
  }
}

/// Decodes the shipped [files] with the strict decoder, as shipped: the cell
/// types file, the application texts file, what one names in the other, and
/// every other file as a model file through the one entry point
/// (`decodeModelFileText`). Throws a [ShippedFilesException] at the first
/// file that cannot be used.
ShippedContent decodeShippedFiles(List<ShippedFile> files) {
  final byName = {for (final f in files) f.name: f};
  final cellTypesFile = byName[cellTypesFileName];
  if (cellTypesFile == null) {
    throw ShippedFilesException(ShippedFilesProblem.noCellTypesFile);
  }
  final appTextsFile = byName[appTextsFileName];
  if (appTextsFile == null) {
    throw ShippedFilesException(ShippedFilesProblem.noApplicationTextsFile);
  }
  final cellTypesText = _text(cellTypesFile);
  final cellTypes = decodeCellTypesFileText(cellTypesText);
  if (cellTypes.file == null) {
    throw ShippedFilesException(
      ShippedFilesProblem.refused,
      fileName: cellTypesFileName,
      errors: cellTypes.errors,
    );
  }
  final appTextsText = _text(appTextsFile);
  final appTexts = decodeAppTextsFileText(appTextsText);
  if (appTexts.file == null) {
    throw ShippedFilesException(
      ShippedFilesProblem.refused,
      fileName: appTextsFileName,
      errors: appTexts.errors,
    );
  }
  final references = checkCellTypesReferences(
    cellTypes.file!,
    appTexts: appTexts.file!,
  );
  if (references.isNotEmpty) {
    throw ShippedFilesException(
      ShippedFilesProblem.refused,
      fileName: cellTypesFileName,
      errors: references,
    );
  }
  final models = <ShippedModelFile>[];
  final seen = <String>{};
  final names = byName.keys.toList()..sort();
  for (final name in names) {
    if (name == cellTypesFileName || name == appTextsFileName) continue;
    final text = _text(byName[name]!);
    final result = decodeModelFileText(
      text,
      origin: ChecklistOrigin.shipped,
      cellTypes: cellTypes.file!,
      appTexts: appTexts.file!,
    );
    final loaded = result.file;
    if (loaded == null) {
      throw ShippedFilesException(
        ShippedFilesProblem.refused,
        fileName: name,
        errors: result.errors,
      );
    }
    if (!seen.add(loaded.file.model.id)) {
      throw ShippedFilesException(
        ShippedFilesProblem.sameModelTwice,
        fileName: name,
      );
    }
    models.add(ShippedModelFile(fileName: name, text: text, loaded: loaded));
  }
  return ShippedContent(
    cellTypes: cellTypes.file!,
    cellTypesText: cellTypesText,
    appTexts: appTexts.file!,
    appTextsText: appTextsText,
    models: models,
  );
}
