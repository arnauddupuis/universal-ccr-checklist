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

// Malformed files of the checklist file format: each case changes an
// INVENTED fixture of fixtures.dart and expects one message of the decoder
// (a FormatMessage), at its path. Every message of the decoder has at least
// one case: the last test fails when a message is produced by no case.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/cross_file_check.dart';
import 'package:universal_ccr_checklist/data/format/format_error.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

import 'fixtures.dart';

typedef Decode = List<FormatError> Function(Map<String, Object?> json);

List<FormatError> model(Map<String, Object?> json) =>
    decodeModelFileAlone(json, origin: ChecklistOrigin.shipped).errors;
List<FormatError> cells(Map<String, Object?> json) =>
    decodeCellTypesFile(json).errors;
List<FormatError> texts(Map<String, Object?> json) =>
    decodeAppTextsFile(json).errors;
List<FormatError> across(Map<String, Object?> json) =>
    decodeWithFiles(json).errors;
List<FormatError> importedNotices(Map<String, Object?> json) =>
    decodeWithFiles(json, origin: ChecklistOrigin.imported).notices;
List<FormatError> modelText(String text) => decodeModelFileText(
  text,
  origin: ChecklistOrigin.shipped,
  cellTypes: cellTypesFile(),
  appTexts: appTextsFile(),
  maxLength: 1000000,
).errors;

/// One malformed file: [file] changed at [path] to [value] (or with the key
/// removed), then at each path of [more]; refused with the message [id] at
/// [errorPath]. A null [path] changes nothing.
final class Case {
  const Case(
    this.name,
    this.id,
    this.errorPath,
    this.path,
    this.value, {
    this.decode = model,
    this.file = fullModelJson,
    this.more = const [],
  });

  final String name;
  final FormatMessage id;
  final String errorPath;
  final String? path;
  final Object? value;
  final Decode decode;
  final Map<String, Object?> Function() file;
  final List<(String, Object?)> more;

  List<FormatError> run() {
    var json = file();
    if (path != null) json = mutate(json, path!, value);
    for (final (p, v) in more) {
      json = mutate(json, p, v);
    }
    return decode(json);
  }
}

const _l1 = r'$.lists[0]';
const _s1 = '$_l1.sections[0]';
const _row6 = '$_s1.rows[0]';
const _row7 = '$_s1.rows[1]';
const _row9 = '$_s1.rows[3]';
const _row11 = '$_s1.rows[5]';
const _row12 = '$_s1.rows[6]';
const _row13 = '$_s1.rows[7]';
const _row14 = '$_s1.rows[8]';
const _row15 = '$_s1.rows[9]';
const _row16 = '$_s1.rows[10]';
const _v2 = '$_row6.values[0]';
const _v5 = '$_row15.values[0]';
const _w2 = r'$.worksheets[1]';
const _h5 = '$_l1.headers[4]';
const _parts = r'$.worksheetDefinitions[0].parts';
// The forms of decision D47: the depth of the header R41, the time and the
// weight of R42, the age of the cells of R43, the limits of column C1.
const _v41 = '$_l1.headers[5].values[0]';
const _v42 = '$_l1.sections[1].rows[1].values[0]';
const _v43 = '$_l1.sections[1].rows[1].values[1]';
const _v44 = '$_l1.sections[1].rows[2].values[0]';
const _w1 = r'$.worksheets[0]';

Map<String, Object?> _bound(String unit) => {
  'level': 'info',
  'side': 'low',
  'numberRaises': false,
  'number': '1',
  'unit': unit,
  'sources': src(),
};

List<FormatError> _notAnObject(Map<String, Object?> _) =>
    decodeModelFileAlone(<Object?>[], origin: ChecklistOrigin.shipped).errors;

final List<Case> cases = [
  // The text of a file.
  Case(
    'a text longer than the caller accepts',
    FormatMessage.tooLarge,
    r'$',
    null,
    null,
    decode: (json) => decodeModelFileText(
      jsonEncode(json),
      origin: ChecklistOrigin.shipped,
      cellTypes: cellTypesFile(),
      appTexts: appTextsFile(),
      maxLength: 100,
    ).errors,
  ),
  Case(
    'a text that starts with a byte order mark',
    FormatMessage.byteOrderMark,
    r'$',
    null,
    null,
    decode: (json) => modelText('\uFEFF${jsonEncode(json)}'),
  ),
  Case(
    'a text that nests deeper than the format',
    FormatMessage.tooDeep,
    r'$',
    null,
    null,
    decode: (_) => modelText('{"x":${'[' * 65}${']' * 65}}'),
  ),
  Case(
    'a text that is not JSON',
    FormatMessage.notJson,
    r'$',
    null,
    null,
    decode: (_) => modelText('{"format": '),
  ),
  Case(
    'a key written twice',
    FormatMessage.duplicateKey,
    r'$.model.name.en',
    null,
    null,
    decode: (json) => modelText(
      jsonEncode(json).replaceFirst(
        '"name":{"en":"Invented rebreather"',
        '"name":{"en":"Invented rebreather","en":"Hidden"',
      ),
    ),
  ),
  // The head of a file.
  const Case(
    'a file that is not an object',
    FormatMessage.fileNotObject,
    r'$',
    null,
    null,
    decode: _notAnObject,
  ),
  const Case(
    'not this format',
    FormatMessage.notThisFormat,
    r'$.format',
    r'$.format',
    'other',
  ),
  const Case(
    'another version',
    FormatMessage.unsupportedVersion,
    r'$.formatVersion',
    r'$.formatVersion',
    2,
  ),
  const Case(
    'a version written with a point',
    FormatMessage.unsupportedVersion,
    r'$.formatVersion',
    r'$.formatVersion',
    1.0,
  ),
  const Case(
    'a cell types file read as a model',
    FormatMessage.wrongFileKind,
    r'$.kind',
    r'$.kind',
    'cellTypes',
  ),
  const Case(
    'an unknown key at the top',
    FormatMessage.unknownKey,
    r'$.colour',
    r'$.colour',
    'blue',
  ),
  const Case(
    'a missing key at the top',
    FormatMessage.missingKey,
    r'$',
    r'$.lists',
    remove,
  ),
  const Case(
    'an unknown default language',
    FormatMessage.badDefaultLanguage,
    r'$.defaultLanguage',
    r'$.defaultLanguage',
    'it',
  ),
  const Case(
    'a shipped file without its sheet',
    FormatMessage.sheetMissing,
    r'$',
    r'$.sheet',
    remove,
    file: sealedModelJson,
  ),
  const Case(
    'a sheet with a bad name',
    FormatMessage.sheetFileForm,
    r'$.sheet.file',
    r'$.sheet.file',
    'Trial.txt',
  ),
  const Case(
    'a sheet whose name is not a string',
    FormatMessage.mustBeString,
    r'$.sheet.file',
    r'$.sheet.file',
    7,
  ),
  const Case(
    'a question that is not a string',
    FormatMessage.mustBeString,
    r'$.sources[1].document.undecided',
    r'$.sources[1].document.undecided',
    3,
  ),
  const Case(
    'printed words that are not a string',
    FormatMessage.mustBeString,
    '$_v2.limits[0].printed',
    '$_v2.limits[0].printed',
    3,
  ),
  const Case(
    'a word that is not a string',
    FormatMessage.mustBeString,
    '$_row6.kind',
    '$_row6.kind',
    3,
  ),
  const Case(
    'an identifier of another file that is not a string',
    FormatMessage.mustBeString,
    r'$.worksheets[0].definition',
    r'$.worksheets[0].definition',
    3,
  ),
  const Case(
    'a draft with a fingerprint',
    FormatMessage.draftWithSeal,
    r'$.sheet.fingerprint',
    r'$.sheet.fingerprint',
    'sha256:x',
  ),
  const Case(
    'a sealed sheet without fingerprint',
    FormatMessage.sealWithoutFingerprint,
    r'$.sheet',
    r'$.sheet.fingerprint',
    remove,
    file: sealedModelJson,
  ),
  const Case(
    'a sealed sheet with a short fingerprint',
    FormatMessage.fingerprintForm,
    r'$.sheet.fingerprint',
    r'$.sheet.fingerprint',
    'sha256:abc',
    file: sealedModelJson,
  ),
  const Case(
    'a sealed sheet with a date of another form',
    FormatMessage.dateForm,
    r'$.sheet.validatedOn',
    r'$.sheet.validatedOn',
    '20261220',
    file: sealedModelJson,
  ),
  const Case(
    'a sealed sheet with a date that is not a day',
    FormatMessage.notCalendarDate,
    r'$.sheet.validatedOn',
    r'$.sheet.validatedOn',
    '2026-02-30',
    file: sealedModelJson,
  ),
  const Case(
    'an undecided value in a sealed file',
    FormatMessage.undecidedOutsideDraft,
    r'$.sources[0].document.undecided',
    r'$.sources[0].document',
    {'undecided': 'mini.Q1'},
    file: sealedModelJson,
  ),
  const Case(
    'open questions in a sealed file',
    FormatMessage.questionsOutsideDraft,
    r'$.model.questions',
    r'$.model.questions',
    ['mini.Q1'],
    file: sealedModelJson,
  ),
  const Case(
    'an open question named twice',
    FormatMessage.questionTwice,
    r'$.model.questions',
    r'$.model.questions',
    ['trial.Q23', 'trial.Q23'],
  ),
  // The questions of the blocks of the cell types and texts sheets (check of
  // the generated files, finding 2): in a draft only, none twice.
  Case(
    'open questions on a level of a sealed cell types file',
    FormatMessage.questionsOutsideDraft,
    r'$.levels[1].questions',
    r'$.sheet',
    sealedSheet('cell-types.md'),
    decode: cells,
    file: cellTypesJson,
  ),
  // The four other places (review of the correction round, generator, "Does
  // not block the merge", 4): one case each.
  Case(
    'open questions on a cell type of a sealed cell types file',
    FormatMessage.questionsOutsideDraft,
    r'$.cellTypes[1].questions',
    r'$.sheet',
    sealedSheet('cell-types.md'),
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'open questions on a worksheet definition of a sealed cell types file',
    FormatMessage.questionsOutsideDraft,
    r'$.worksheetDefinitions[0].questions',
    r'$.sheet',
    sealedSheet('cell-types.md'),
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'open questions on a part of a sealed cell types file',
    FormatMessage.questionsOutsideDraft,
    r'$.worksheetDefinitions[0].parts[0].questions',
    r'$.sheet',
    sealedSheet('cell-types.md'),
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'open questions on a general rule of a sealed cell types file',
    FormatMessage.questionsOutsideDraft,
    r'$.generalRules[2].questions',
    r'$.sheet',
    sealedSheet('cell-types.md'),
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'open questions on an application text of a sealed file',
    FormatMessage.questionsOutsideDraft,
    r'$.texts[1].questions',
    r'$.sheet',
    sealedSheet('app-texts.md'),
    decode: texts,
    file: appTextsJson,
  ),
  const Case(
    'an open question named twice on a part',
    FormatMessage.questionTwice,
    r'$.worksheetDefinitions[0].parts[0].questions',
    r'$.worksheetDefinitions[0].parts[0].questions',
    ['cell-types.Q5', 'cell-types.Q5'],
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'an open question of another file on a general rule',
    FormatMessage.badIdentifier,
    r'$.generalRules[2].questions[0]',
    r'$.generalRules[2].questions',
    ['app-texts.Q5'],
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'no open question in the list of a cell type',
    FormatMessage.emptyList,
    r'$.cellTypes[1].questions',
    r'$.cellTypes[1].questions',
    <Object?>[],
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'no open question in a list of them',
    FormatMessage.emptyList,
    '$_row6.questions',
    '$_row6.questions',
    <Object?>[],
  ),
  const Case(
    'a question of another file',
    FormatMessage.notAQuestion,
    r'$.sources[1].document.undecided',
    r'$.sources[1].document.undecided',
    'mini.Q1',
  ),
  const Case(
    'an undecided marker with another key',
    FormatMessage.unknownKey,
    r'$.sources[1].document.why',
    r'$.sources[1].document',
    {'undecided': 'trial.Q1', 'why': 'x'},
  ),
  // The model.
  const Case(
    'a model identifier with capitals',
    FormatMessage.modelIdForm,
    r'$.model.id',
    r'$.model.id',
    'Trial',
  ),
  const Case(
    'a model named like another file',
    FormatMessage.modelIdReserved,
    r'$.model.id',
    r'$.model.id',
    'cell-types',
  ),
  const Case(
    'an object that is not an object',
    FormatMessage.mustBeObject,
    r'$.model',
    r'$.model',
    'trial',
  ),
  const Case(
    'a number of cells written with a point',
    FormatMessage.mustBeWhole,
    r'$.model.cellsByDefault',
    r'$.model.cellsByDefault',
    3.0,
  ),
  const Case(
    'zero cells',
    FormatMessage.belowMinimum,
    r'$.model.cellsAllowed[0]',
    r'$.model.cellsAllowed[0]',
    0,
  ),
  const Case(
    'no number of cells',
    FormatMessage.cellsAllowedEmpty,
    r'$.model.cellsAllowed',
    r'$.model.cellsAllowed',
    <Object?>[],
  ),
  const Case(
    'a number of cells given twice',
    FormatMessage.cellsAllowedTwice,
    r'$.model.cellsAllowed',
    r'$.model.cellsAllowed',
    [3, 3],
  ),
  const Case(
    'a default number of cells that is not allowed',
    FormatMessage.cellsByDefaultNotAllowed,
    r'$.model.cellsByDefault',
    r'$.model.cellsByDefault',
    5,
  ),
  const Case(
    'an option with the identifier of a battery',
    FormatMessage.badIdentifier,
    r'$.model.options[0].id',
    r'$.model.options[0].id',
    'trial.B9',
  ),
  const Case(
    'an identifier used twice',
    FormatMessage.identifierTwice,
    r'$.model.options[1].id',
    r'$.model.options[1].id',
    'trial.O1',
  ),
  const Case(
    'a source key in small letters',
    FormatMessage.sourceKeyForm,
    r'$.sources[0].key',
    r'$.sources[0].key',
    'keya',
  ),
  const Case(
    'the reserved source key',
    FormatMessage.sourceKeyReserved,
    r'$.sources[0].key',
    r'$.sources[0].key',
    'GENERAL',
  ),
  const Case(
    'a source key given twice',
    FormatMessage.sourceKeyTwice,
    r'$.sources[1].key',
    r'$.sources[1].key',
    'KEYA',
  ),
  // Texts.
  const Case(
    'a text without the default language',
    FormatMessage.textWithoutDefaultLanguage,
    r'$.model.name',
    r'$.model.name',
    {'fr': 'Inventé'},
  ),
  const Case(
    'an empty text',
    FormatMessage.emptyText,
    r'$.model.name.en',
    r'$.model.name.en',
    ' ',
  ),
  const Case(
    'a text made only of a zero-width space and a direction mark',
    FormatMessage.emptyText,
    r'$.model.name.en',
    r'$.model.name.en',
    '\u200B\u200F',
  ),
  const Case(
    'a text with a control character',
    FormatMessage.controlCharacter,
    r'$.model.name.en',
    r'$.model.name.en',
    'Invented\u001b[31m',
  ),
  const Case(
    'a printed limit with a control character of C1',
    FormatMessage.controlCharacter,
    '$_v2.limits[0].printed',
    '$_v2.limits[0].printed',
    '(>1.5V)\u0085',
  ),
  const Case(
    'a text with half of a character',
    FormatMessage.loneSurrogate,
    r'$.model.name.en',
    r'$.model.name.en',
    'Invented \uD800',
  ),
  const Case(
    'a printed limit that overrides the direction of the text',
    FormatMessage.directionOverride,
    '$_v2.limits[0].printed',
    '$_v2.limits[0].printed',
    '\u202E(>1.5V)',
  ),
  const Case(
    'a text that isolates the direction',
    FormatMessage.directionOverride,
    r'$.model.name.en',
    r'$.model.name.en',
    'Invented \u2066x\u2069',
  ),
  const Case(
    'a text in an unknown language',
    FormatMessage.unknownLanguage,
    r'$.model.name.it',
    r'$.model.name.it',
    'Inventato',
  ),
  const Case(
    'a text that is a string',
    FormatMessage.mustBeText,
    r'$.model.name',
    r'$.model.name',
    'Invented',
  ),
  const Case(
    'a placeholder missing in a translation',
    FormatMessage.placeholdersDiffer,
    '$_row6.text.fr',
    '$_row6.text.fr',
    'Vérifier la batterie inventée',
  ),
  const Case(
    'a placeholder in a translation of a text that has none',
    FormatMessage.placeholdersDifferNone,
    '$_row7.text.fr',
    '$_row7.text',
    {'en': 'Invented line', 'fr': 'Ligne {trial.V2}'},
  ),
  const Case(
    'a placeholder of a value of another row',
    FormatMessage.placeholderNoValue,
    '$_row6.text.en',
    '$_row6.text.en',
    'Check {trial.V5}',
  ),
  const Case(
    'a placeholder of a sub-step that names no value above it',
    FormatMessage.placeholderNoValueAbove,
    '$_row7.text.en',
    '$_row7.text.en',
    'Invented {trial.V5}',
  ),
  const Case(
    'a per cell value without its cell',
    FormatMessage.placeholderWithoutCell,
    '$_row13.text.en',
    '$_row13.text.en',
    'Invented {trial.V3}',
  ),
  const Case(
    'a cell of a value that is not per cell',
    FormatMessage.placeholderCellOfOneValue,
    '$_row6.text.en',
    '$_row6.text',
    {'en': 'Check {trial.V2.1}'},
  ),
  const Case(
    'a cell past the cells of the model',
    FormatMessage.placeholderCellBeyond,
    '$_row13.text.en',
    '$_row13.text.en',
    'Invented {trial.V3.5} {trial.C1}',
  ),
  const Case(
    'a cell whose number has more digits than a whole number holds',
    FormatMessage.placeholderCellBeyond,
    '$_row13.text.en',
    '$_row13.text.en',
    'Invented {trial.V3.99999999999999999999999} {trial.C1}',
  ),
  const Case(
    'a column the row does not fill',
    FormatMessage.placeholderColumnNotFilled,
    '$_row13.text.en',
    '$_row13.text.en',
    'Invented {trial.V3.1} {trial.C3}',
  ),
  const Case(
    'a placeholder that names nothing of the file',
    FormatMessage.placeholderForm,
    '$_row6.text.en',
    '$_row6.text',
    {'en': 'Check {battery}'},
  ),
  // Words, types, decimals.
  const Case(
    'a kind of row that does not exist',
    FormatMessage.wordNotAllowed,
    '$_row6.kind',
    '$_row6.kind',
    'question',
  ),
  const Case(
    'a boolean written as a string',
    FormatMessage.mustBeBoolean,
    '$_v2.required',
    '$_v2.required',
    'false',
  ),
  const Case(
    'a limit written as a JSON number',
    FormatMessage.decimalAsNumber,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    1.5,
  ),
  const Case(
    'a limit that is neither a string nor a number',
    FormatMessage.decimalNotString,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    true,
  ),
  const Case(
    'a limit with a trailing zero',
    FormatMessage.decimalGrammar,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    '1.50',
  ),
  const Case(
    'a limit with a comma',
    FormatMessage.decimalGrammar,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    '1,5',
  ),
  const Case(
    'a limit with a sign',
    FormatMessage.decimalGrammar,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    '-1.5',
  ),
  Case(
    'a limit longer than a decimal of the format',
    FormatMessage.decimalTooLong,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    '1${'0' * 40}',
  ),
  const Case(
    'a limit whose digits do not fit a 64-bit integer',
    FormatMessage.decimalTooLarge,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    '9223372036854775808',
  ),
  const Case(
    'a list that is not a list',
    FormatMessage.mustBeList,
    r'$.lists',
    r'$.lists',
    <String, Object?>{},
  ),
  const Case(
    'no list',
    FormatMessage.emptyList,
    r'$.lists',
    r'$.lists',
    <Object?>[],
  ),
  // Rows.
  const Case(
    'a step without its tick',
    FormatMessage.stepWithoutTick,
    _row6,
    '$_row6.tick',
    remove,
  ),
  const Case(
    'a step whose tick is none',
    FormatMessage.stepTickNone,
    '$_row6.tick',
    '$_row6.tick',
    'none',
  ),
  const Case(
    'a row without its text',
    FormatMessage.rowWithoutText,
    _row6,
    '$_row6.text',
    remove,
  ),
  const Case(
    'a step without its hardware',
    FormatMessage.tickRowWithoutValuesOrHardware,
    _row6,
    '$_row6.hardware',
    remove,
  ),
  const Case(
    'a note with a tick',
    FormatMessage.keyNotForKind,
    '$_s1.rows[4].tick',
    '$_s1.rows[4].tick',
    'mandatory',
  ),
  const Case(
    'a sub-step under a step without its tick',
    FormatMessage.subStepTickMissing,
    _row7,
    '$_row7.tick',
    remove,
  ),
  const Case(
    'a sub-step without its parent',
    FormatMessage.subStepWithoutParent,
    _row7,
    '$_row7.parent',
    remove,
  ),
  const Case(
    'a sub-step under a note with a tick',
    FormatMessage.tickNotUnderStep,
    r'$.lists[2].sections[0].rows[1].tick',
    r'$.lists[2].sections[0].rows',
    [
      {
        'id': 'trial.R27',
        'kind': 'note',
        'text': {'en': 'Invented text'},
      },
      {
        'id': 'trial.R29',
        'kind': 'subStep',
        'parent': 'trial.R27',
        'text': {'en': 'Invented line under the note'},
        'tick': 'none',
      },
    ],
  ),
  const Case(
    'a sub-step without a tick that holds a value',
    FormatMessage.tickKeyOnSubStepWithoutTick,
    '$_row7.values',
    '$_row7.values',
    <Object?>[],
  ),
  const Case(
    'a tick in a reminder list',
    FormatMessage.tickKeyInReminderList,
    r'$.lists[1].sections[0].rows[0].tick',
    r'$.lists[1].sections[0].rows[0].tick',
    'mandatory',
  ),
  const Case(
    'a parent after the row',
    FormatMessage.parentNotBefore,
    '$_row7.parent',
    '$_row7.parent',
    'trial.R8',
  ),
  const Case(
    'a header row in a section',
    FormatMessage.headerInSection,
    '$_row6.kind',
    '$_row6.kind',
    'header',
  ),
  const Case(
    'a step in the headers',
    FormatMessage.notHeaderInHeaders,
    '$_l1.headers[0].kind',
    '$_l1.headers[0].kind',
    'step',
  ),
  const Case(
    'a header row without its field',
    FormatMessage.headerWithoutField,
    '$_l1.headers[0]',
    '$_l1.headers[0].field',
    remove,
  ),
  const Case(
    'a step in a reminder list',
    FormatMessage.kindInReminderList,
    r'$.lists[1].sections[0].rows[0].kind',
    r'$.lists[1].sections[0].rows[0].kind',
    'step',
  ),
  const Case(
    'a header of field other without its value',
    FormatMessage.headerOtherWithoutValue,
    _h5,
    '$_h5.values',
    remove,
  ),
  const Case(
    'a header of field other with no value',
    FormatMessage.headerOtherOneValue,
    '$_h5.values',
    '$_h5.values',
    <Object?>[],
  ),
  const Case(
    'a value on a header that is not other',
    FormatMessage.headerValueNotOther,
    '$_l1.headers[0].values',
    '$_l1.headers[0].values',
    <Object?>[],
  ),
  const Case(
    'a label on a header value',
    FormatMessage.labelOnHeaderValue,
    '$_h5.values[0].label',
    '$_h5.values[0].label',
    null,
  ),
  // FORMAT.md, check 29 (`header`): a header row never has a Limit line.
  Case(
    'a limit on a header value',
    FormatMessage.limitsOnHeaderValue,
    '$_h5.values[0].limits',
    '$_h5.values[0].limits',
    [_bound('bar')],
    more: const [('$_h5.values[0].unit', 'bar')],
  ),
  const Case(
    'a mandatory pre-breathe',
    FormatMessage.mandatoryPreBreathe,
    '$_s1.rows[2].tick',
    '$_s1.rows[2].tick',
    'mandatory',
  ),
  const Case(
    'a role written twice',
    FormatMessage.roleTwice,
    '$_s1.rows[2].roles',
    '$_s1.rows[2].roles',
    ['preBreathe', 'preBreathe'],
  ),
  const Case(
    'a worksheet row without its worksheet',
    FormatMessage.worksheetRowWithoutWorksheet,
    '$_s1.rows[13]',
    '$_s1.rows[13].worksheet',
    remove,
  ),
  const Case(
    'a worksheet row that names no worksheet',
    FormatMessage.worksheetRowMissing,
    '$_s1.rows[13].worksheet',
    '$_s1.rows[13].worksheet',
    'trial.W9',
  ),
  const Case(
    'a text of one cell written as a list',
    FormatMessage.tooFewElements,
    '$_s1.rows[14].text',
    '$_s1.rows[14].text',
    [
      {'en': 'Invented'},
    ],
  ),
  // Values.
  const Case(
    'a battery value without its battery',
    FormatMessage.batteryValueWithoutBattery,
    _v2,
    '$_v2.battery',
    remove,
  ),
  const Case(
    'a battery on a number',
    FormatMessage.batteryOnOtherType,
    '$_v5.battery',
    '$_v5.battery',
    'trial.B1',
  ),
  const Case(
    'a battery that does not exist',
    FormatMessage.batteryMissing,
    '$_v2.battery',
    '$_v2.battery',
    'trial.B9',
  ),
  const Case(
    'a battery in millivolts',
    FormatMessage.typeUnit,
    '$_v2.unit',
    '$_v2.unit',
    'mV',
  ),
  const Case(
    'a value of a unit that is not in the list',
    FormatMessage.wordNotAllowed,
    '$_v2.unit',
    '$_v2.unit',
    'psi',
  ),
  const Case(
    'a limit whose unit is not the unit of its value',
    FormatMessage.limitUnit,
    '$_v2.limits[0].unit',
    '$_v2.limits[0].unit',
    'bar',
  ),
  const Case(
    'a limit in a unit on a number without unit',
    FormatMessage.limitUnitNone,
    '$_v5.limits[0].unit',
    '$_v5.unit',
    null,
  ),
  const Case(
    'millivolts of the cells that are not per cell',
    FormatMessage.millivoltsNotPerCell,
    '$_row13.values[0].perCell',
    '$_row13.values[0].perCell',
    false,
  ),
  const Case(
    'a battery per cell',
    FormatMessage.neverPerCell,
    '$_v2.perCell',
    '$_v2.perCell',
    true,
  ),
  const Case(
    'a choice with one option',
    FormatMessage.choiceFewOptions,
    '$_row14.values[0]',
    '$_row14.values[0].options',
    [
      {
        'id': 'trial.V4.a',
        'text': {'en': 'A'},
      },
    ],
  ),
  const Case(
    'options on a number',
    FormatMessage.optionsNotChoice,
    '$_v5.options',
    '$_v5.options',
    <Object?>[],
  ),
  const Case(
    'an option of another value',
    FormatMessage.optionIdForm,
    '$_row14.values[0].options[0].id',
    '$_row14.values[0].options[0].id',
    'trial.V5.a',
  ),
  const Case(
    'a largest number of decimals on a text',
    FormatMessage.maxDecimalsNotNumber,
    '$_row16.values[0].maxDecimals',
    '$_row16.values[0].maxDecimals',
    1,
  ),
  const Case(
    'a negative largest number of decimals',
    FormatMessage.belowMinimum,
    '$_v2.maxDecimals',
    '$_v2.maxDecimals',
    -1,
  ),
  const Case(
    'a value without its label',
    FormatMessage.valueWithoutLabel,
    _v2,
    '$_v2.label',
    remove,
  ),
  const Case(
    'a hardware option that does not exist',
    FormatMessage.hardwareOptionMissing,
    '$_v2.limits[1].hardware.option',
    '$_v2.limits[1].hardware.option',
    'trial.O9',
  ),
  const Case(
    'a hardware written as a word',
    FormatMessage.hardwareWrongType,
    '$_row6.hardware',
    '$_row6.hardware',
    'sometimes',
  ),
  // Limits.
  const Case(
    'a limit that is not an object',
    FormatMessage.limitNotObject,
    '$_v2.limits[0]',
    '$_v2.limits[0]',
    'bad',
  ),
  Case(
    'a limit on a text',
    FormatMessage.numberLimitNotAllowed,
    '$_row16.values[0].limits[0]',
    '$_row16.values[0].limits',
    [_bound('V')],
  ),
  const Case(
    'a limit without its sources in a shipped file',
    FormatMessage.missingSource,
    '$_v2.limits[0]',
    '$_v2.limits[0].sources',
    remove,
  ),
  Case(
    'a limit that judges a number without its value',
    FormatMessage.numberLimitNotAllowed,
    '$_row9.limitsWithoutValue[1]',
    '$_row9.limitsWithoutValue[1]',
    _bound('V'),
  ),
  const Case(
    'a limit without value and without printed words on a row with values',
    FormatMessage.limitWithoutValueNeedsPrinted,
    '$_row15.limitsWithoutValue[1]',
    '$_row15.limitsWithoutValue[1]',
    {'undecided': 'trial.Q9'},
  ),
  const Case(
    'no limit without its printed words',
    FormatMessage.missingKey,
    '$_row9.limitsWithoutValue[1]',
    '$_row9.limitsWithoutValue[1].printed',
    remove,
  ),
  const Case(
    'a "none" that is not true',
    FormatMessage.noneNotTrue,
    '$_row9.limitsWithoutValue[1].none',
    '$_row9.limitsWithoutValue[1].none',
    false,
  ),
  const Case(
    'a limit that names a part on a row',
    FormatMessage.partLimitNotAllowed,
    '$_v2.limits[0]',
    '$_v2.limits[0]',
    {'part': 'cell-types.WP4'},
  ),
  // A limit "none" of a value may have a hardware condition (generator
  // review M2); one that judges no value may not, as no other limit there.
  const Case(
    'a hardware condition on a limit "none" that judges no value',
    FormatMessage.limitHardwareNotAllowed,
    '$_row9.limitsWithoutValue[1].hardware',
    '$_row9.limitsWithoutValue[1].hardware',
    'always',
  ),
  const Case(
    'a hardware condition of no form on a limit "none" of a value',
    FormatMessage.hardwareWrongType,
    '$_v2.limits[3].hardware',
    '$_v2.limits[3].hardware',
    7,
  ),
  const Case(
    'a hardware condition on a limit of a column',
    FormatMessage.limitHardwareNotAllowed,
    '$_w2.columns[1].limits[0].hardware',
    '$_w2.columns[1].limits[0].hardware',
    'always',
  ),
  // Rules.
  const Case(
    'a rule that is not an object',
    FormatMessage.ruleNotObject,
    '$_row15.rules[0]',
    '$_row15.rules[0]',
    'bad',
  ),
  const Case(
    'a rule on the row of its second value',
    FormatMessage.ruleFirstNotOnRow,
    '$_row15.rules[0].first',
    '$_row15.rules[0].first',
    'trial.V2',
  ),
  const Case(
    'a rule whose second value does not exist',
    FormatMessage.ruleValueMissing,
    '$_row15.rules[0].second',
    '$_row15.rules[0].second',
    'trial.V99',
  ),
  const Case(
    'an undecided first value: the second one is still checked',
    FormatMessage.ruleValueMissing,
    '$_row15.rules[0].second',
    '$_row15.rules[0].first',
    {'undecided': 'trial.Q30'},
    more: [('$_row15.rules[0].second', 'trial.V99')],
  ),
  const Case(
    'a rule of columns on a worksheet with a definition',
    FormatMessage.rulesNotPrintedTable,
    r'$.worksheets[0].rules',
    r'$.worksheets[0].rules',
    <Object?>[],
  ),
  const Case(
    'a rule that names a column of no worksheet',
    FormatMessage.ruleColumnMissing,
    '$_w2.rules[0].second',
    '$_w2.rules[0].second',
    'trial.C1',
  ),
  // Durations.
  const Case(
    'a duration that is not an object',
    FormatMessage.durationNotObject,
    '$_row9.durations[0]',
    '$_row9.durations[0]',
    'bad',
  ),
  const Case(
    'a maximum duration that offers "keep going"',
    FormatMessage.maximumKeepsGoing,
    '$_row9.durations[0].keepGoing',
    '$_row9.durations[0].keepGoing',
    true,
  ),
  const Case(
    'a duration of zero',
    FormatMessage.zeroDuration,
    '$_row9.durations[0].number',
    '$_row9.durations[0].number',
    '0',
  ),
  const Case(
    'a duration in hours',
    FormatMessage.wordNotAllowed,
    '$_row9.durations[0].unit',
    '$_row9.durations[0].unit',
    'h',
  ),
  const Case(
    'a default that is not true',
    FormatMessage.defaultNotTrue,
    '$_row11.durations[0].default',
    '$_row11.durations[0].default',
    false,
  ),
  const Case(
    'the default duration on a row without its role',
    FormatMessage.defaultWithoutRole,
    '$_s1.rows[2].durations[0]',
    '$_s1.rows[2].durations[0]',
    {
      'default': true,
      'keepGoing': true,
      'sources': [
        {'kind': 'proposed'},
      ],
    },
  ),
  const Case(
    'two durations for one role',
    FormatMessage.severalDurationsFor,
    '$_row12.durations',
    '$_row12.durations[1].for',
    'negativeCheck',
  ),
  const Case(
    'one duration that says its role',
    FormatMessage.oneDurationWithFor,
    '$_row9.durations[0].for',
    '$_row9.durations[0].for',
    'negativeCheck',
  ),
  const Case(
    'a duration for a role the row has not',
    FormatMessage.durationForUnknownRole,
    '$_row9.durations[0].for',
    '$_row9.durations[0].for',
    'preBreathe',
  ),
  // Worksheets and fills.
  const Case(
    'a column no row fills',
    FormatMessage.columnNotFilled,
    r'$.worksheets[0].columns[3]',
    '$_s1.rows[14].fills[1].columns',
    ['trial.C1'],
  ),
  const Case(
    'a fill of a worksheet that does not exist',
    FormatMessage.fillWorksheetMissing,
    '$_row13.fills[0].worksheet',
    '$_row13.fills[0].worksheet',
    'trial.W9',
  ),
  const Case(
    'a fill of a column of another worksheet',
    FormatMessage.fillColumnMissing,
    '$_row13.fills[0].columns[1]',
    '$_row13.fills[0].columns[1]',
    'trial.C6',
  ),
  const Case(
    'two fills of one worksheet',
    FormatMessage.fillsTwice,
    '$_s1.rows[14].fills[1].worksheet',
    '$_s1.rows[14].fills[1].worksheet',
    'trial.W2',
  ),
  const Case(
    'a column with a part in a printed table',
    FormatMessage.partOnPrintedTable,
    '$_w2.columns[0].part',
    '$_w2.columns[0].part',
    'cell-types.WP1',
  ),
  const Case(
    'a column of a definition without its part',
    FormatMessage.columnWithoutPart,
    r'$.worksheets[0].columns[0]',
    r'$.worksheets[0].columns[0].part',
    remove,
  ),
  const Case(
    'a column of a definition with keys of its own',
    FormatMessage.ownKeysWithDefinition,
    r'$.worksheets[0].columns[0].filled',
    r'$.worksheets[0].columns[0].filled',
    'diver',
  ),
  const Case(
    'a printed line without its content',
    FormatMessage.printedPartWithoutContent,
    '$_w2.columns[0]',
    '$_w2.columns[0].content',
    remove,
  ),
  const Case(
    'a printed line with what it holds',
    FormatMessage.printedPartKeys,
    '$_w2.columns[0].holds',
    '$_w2.columns[0].holds',
    {'type': 'number', 'unit': 'mV'},
  ),
  const Case(
    'a typed line with a printed content',
    FormatMessage.contentNotPrinted,
    '$_w2.columns[1].content',
    '$_w2.columns[1].content',
    {'en': 'Invented'},
  ),
  const Case(
    'a typed line without what it holds',
    FormatMessage.partWithoutHolds,
    '$_w2.columns[1]',
    '$_w2.columns[1].holds',
    remove,
  ),
  const Case(
    'a typed line without "required"',
    FormatMessage.diverPartWithoutRequired,
    '$_w2.columns[1].holds',
    '$_w2.columns[1].holds.required',
    remove,
  ),
  const Case(
    'a formula that divides by zero',
    FormatMessage.zeroDivisor,
    '$_w2.columns[2].formula.divisor.number',
    '$_w2.columns[2].formula.divisor.number',
    '0',
  ),
  const Case(
    'a formula that names a column of another worksheet',
    FormatMessage.formulaColumnMissing,
    '$_w2.columns[2].formula.dividend',
    '$_w2.columns[2].formula.dividend',
    'trial.C1',
  ),
  const Case(
    'a formula divided by a column of another worksheet',
    FormatMessage.formulaColumnMissing,
    '$_w2.columns[2].formula.divisor',
    '$_w2.columns[2].formula.divisor',
    'trial.C1',
  ),
  // FORMAT.md, table "Part", Formula: "Origin: yes, unless QM"; check 17
  // (`needed`) of the sheets.
  const Case(
    'a formula without its sources in a shipped file',
    FormatMessage.missingSource,
    '$_w2.columns[2].formula',
    '$_w2.columns[2].formula.sources',
    remove,
  ),
  const Case(
    'a part limit in another unit',
    FormatMessage.partLimitUnit,
    '$_w2.columns[1].limits[0].unit',
    '$_w2.columns[1].limits[0].unit',
    'V',
  ),
  const Case(
    'a part limit in a unit on a part without unit',
    FormatMessage.partLimitUnitNone,
    '$_w2.columns[1].limits[0].unit',
    '$_w2.columns[1].holds.unit',
    null,
  ),
  const Case(
    'a definition that is not one',
    FormatMessage.badIdentifier,
    r'$.worksheets[0].definition',
    r'$.worksheets[0].definition',
    'linearity',
  ),
  // Lists.
  const Case(
    'a list made from a source that does not exist',
    FormatMessage.madeFromMissing,
    '$_l1.madeFrom[0]',
    '$_l1.madeFrom[0]',
    'NOPE',
  ),
  const Case(
    'a reminder shown after a list that does not exist',
    FormatMessage.shownAfterMissing,
    r'$.lists[1].shownAfter[0]',
    r'$.lists[1].shownAfter[0]',
    'trial.L9',
  ),
  const Case(
    'a reminder shown after a reminder',
    FormatMessage.shownAfterReminder,
    r'$.lists[1].shownAfter[0]',
    r'$.lists[1].shownAfter[0]',
    'trial.L2',
  ),
  const Case(
    'a reminder without shownAfter',
    FormatMessage.reminderWithoutShownAfter,
    r'$.lists[1]',
    r'$.lists[1].shownAfter',
    remove,
  ),
  const Case(
    'a checklist with shownAfter',
    FormatMessage.shownAfterOnChecklist,
    '$_l1.shownAfter',
    '$_l1.shownAfter',
    ['trial.L2'],
  ),
  const Case(
    'a version zero',
    FormatMessage.belowMinimum,
    '$_l1.version',
    '$_l1.version',
    0,
  ),
  const Case(
    'a section without rows',
    FormatMessage.emptyList,
    '$_s1.rows',
    '$_s1.rows',
    <Object?>[],
  ),
  // The cell types file.
  Case(
    'a level of linearity with its own limit',
    FormatMessage.linearityOwnLimit,
    r'$.levels[2].limit',
    r'$.levels[2].limit',
    _bound('%'),
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a level of millivolts that names a part',
    FormatMessage.partLimitNotAllowed,
    r'$.levels[0].limit',
    r'$.levels[0].limit',
    {'part': 'cell-types.WP4'},
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a level with printed words',
    FormatMessage.printedNotAllowed,
    r'$.levels[0].limit.printed',
    r'$.levels[0].limit.printed',
    '(invented)',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a level of age in millivolts',
    FormatMessage.levelUnit,
    r'$.levels[1].limit.unit',
    r'$.levels[1].limit.unit',
    'mV',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a level of a cell type that does not exist',
    FormatMessage.levelCellTypeMissing,
    r'$.levels[0].cellType',
    r'$.levels[0].cellType',
    'cell-types.CT9',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a level that names a part without limit',
    FormatMessage.levelPartMissing,
    r'$.levels[2].limit.part',
    r'$.levels[2].limit.part',
    'cell-types.WP1',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a limit "none" on a part of a definition',
    FormatMessage.noneNotAllowed,
    '$_parts[3].limits[0]',
    '$_parts[3].limits[0]',
    {
      'none': true,
      'printed': '(invented)',
      'sources': [
        {'kind': 'proposed'},
      ],
    },
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a default duration without its kind',
    FormatMessage.defaultRuleWithoutKind,
    r'$.generalRules[0]',
    r'$.generalRules[0].kind',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a kind on a rule that is no default',
    FormatMessage.kindNotDefaultRule,
    r'$.generalRules[2].kind',
    r'$.generalRules[2].kind',
    'minimum',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a default duration in hours',
    FormatMessage.defaultRuleUnit,
    r'$.generalRules[0].value',
    r'$.generalRules[0].value.unit',
    'h',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a default duration of zero',
    FormatMessage.zeroDuration,
    r'$.generalRules[0].value.number',
    r'$.generalRules[0].value.number',
    '0',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a default duration for the pre-breathe',
    FormatMessage.wordNotAllowed,
    r'$.generalRules[0].defaultFor',
    r'$.generalRules[0].defaultFor',
    'preBreathe',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'two defaults for one role',
    FormatMessage.defaultRuleTwice,
    r'$.generalRules[1].defaultFor',
    r'$.generalRules[1].defaultFor',
    'negativeCheck',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a general rule without sources',
    FormatMessage.missingSource,
    r'$.generalRules[2]',
    r'$.generalRules[2].sources',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a formula of a part of no definition',
    FormatMessage.formulaPartMissing,
    '$_parts[3].formula.divisor',
    '$_parts[3].formula.divisor',
    'cell-types.WP9',
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a part filled by the diver with a formula',
    FormatMessage.diverPartComputed,
    '$_parts[0].formula',
    '$_parts[0].formula',
    {'dividend': 'cell-types.WP1', 'divisor': 'cell-types.WP1'},
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a computed part with "required"',
    FormatMessage.requiredNotDiver,
    '$_parts[1].holds.required',
    '$_parts[1].holds.required',
    true,
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a computed part without how it is shown',
    FormatMessage.computedPartWithoutFormula,
    '$_parts[1]',
    '$_parts[1].shown',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a line of a printed table without its filled',
    FormatMessage.partWithoutFilled,
    '$_w2.columns[1]',
    '$_w2.columns[1].filled',
    remove,
  ),
  const Case(
    'a part without its filled',
    FormatMessage.missingKey,
    '$_parts[0]',
    '$_parts[0].filled',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  const Case(
    'a cell types file without its sheet',
    FormatMessage.sheetMissing,
    r'$',
    r'$.sheet',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  // The application texts file.
  const Case(
    'a placeholder of a text that is not declared',
    FormatMessage.appTextPlaceholdersNone,
    r'$.texts[1].text.en',
    r'$.texts[1].text.en',
    'Invented {count}.',
    decode: texts,
    file: appTextsJson,
  ),
  const Case(
    'a placeholder declared and not used',
    FormatMessage.appTextPlaceholders,
    r'$.texts[0].text.fr',
    r'$.texts[0].text.fr',
    'Alerte inventée.',
    decode: texts,
    file: appTextsJson,
  ),
  const Case(
    'a placeholder name with capitals',
    FormatMessage.placeholderNameForm,
    r'$.texts[0].placeholders.Limit',
    r'$.texts[0].placeholders',
    {'Limit': 'x'},
    decode: texts,
    file: appTextsJson,
  ),
  const Case(
    'placeholders written as a list',
    FormatMessage.placeholdersNotObject,
    r'$.texts[0].placeholders',
    r'$.texts[0].placeholders',
    ['limit'],
    decode: texts,
    file: appTextsJson,
  ),
  const Case(
    'an application text with the identifier of a row',
    FormatMessage.badIdentifier,
    r'$.texts[0].id',
    r'$.texts[0].id',
    'app-texts.R1',
    decode: texts,
    file: appTextsJson,
  ),
  // Across files: the one entry point of a model file.
  const Case(
    'a text of the application that does not exist',
    FormatMessage.textMissingAcross,
    r'$.worksheets[0].shows[0]',
    r'$.worksheets[0].shows[0]',
    'app-texts.TX9',
    decode: across,
  ),
  const Case(
    'a definition that does not exist',
    FormatMessage.definitionMissingAcross,
    r'$.worksheets[0].definition',
    r'$.worksheets[0].definition',
    'cell-types.WD7',
    decode: across,
  ),
  const Case(
    'a part that its definition does not have',
    FormatMessage.partMissingAcross,
    r'$.worksheets[0].columns[0].part',
    r'$.worksheets[0].columns[0].part',
    'cell-types.WP9',
    decode: across,
  ),
  const Case(
    'a default duration that keeps going past a maximum default',
    FormatMessage.defaultKeepsGoingAcross,
    '$_row12.durations[0].keepGoing',
    '$_row12.durations[0]',
    {
      'default': true,
      'keepGoing': true,
      'for': 'negativeCheck',
      'sources': [
        {'kind': 'proposed'},
      ],
    },
    decode: across,
  ),
  Case(
    'a default duration that the cell types file does not have',
    FormatMessage.defaultMissingAcross,
    '$_row11.durations[0]',
    null,
    null,
    decode: (json) => decodeModelFile(
      json,
      origin: ChecklistOrigin.shipped,
      cellTypes: decodeCellTypesFile(
        mutate(cellTypesJson(), r'$.generalRules', <Object?>[]),
      ).file!,
      appTexts: appTextsFile(),
    ).errors,
  ),
  Case(
    'a worksheet definition that shows a text that does not exist',
    FormatMessage.definitionTextMissingAcross,
    r'$.worksheetDefinitions[0].shows[0]',
    null,
    null,
    file: cellTypesJson,
    decode: (json) => checkCellTypesReferences(
      decodeCellTypesFile(json).file!,
      appTexts: decodeAppTextsFile(
        mutate(appTextsJson(), r'$.texts', <Object?>[]),
      ).file!,
    ),
  ),
  // The notices of an imported file.
  const Case(
    'the sheet of an imported file',
    FormatMessage.ignoredSheet,
    r'$.sheet',
    null,
    null,
    file: sealedModelJson,
    decode: importedNotices,
  ),
  const Case(
    'the sources of an imported file',
    FormatMessage.ignoredSources,
    r'$',
    null,
    null,
    file: sealedModelJson,
    decode: importedNotices,
  ),
  // Decision D47: a unit that follows the Metric or Imperial setting.
  const Case(
    'a unit by the setting on a duration in hours and minutes',
    FormatMessage.unitBySettingNotNumber,
    '$_v42.unitBySetting',
    '$_v42.unitBySetting',
    'depth',
  ),
  const Case(
    'a unit by the setting on a battery',
    FormatMessage.unitBySettingNotNumber,
    '$_v2.unitBySetting',
    '$_v2.unitBySetting',
    'weight',
  ),
  Case(
    'a unit by the setting on a value whose type is undecided',
    FormatMessage.unitBySettingNotNumber,
    '$_v41.unitBySetting',
    '$_v41.type',
    und('trial.Q30'),
  ),
  const Case(
    'a unit by the setting on a value that has a unit',
    FormatMessage.unitBySettingWithUnit,
    '$_v43.unitBySetting',
    '$_v43.unit',
    'bar',
  ),
  Case(
    'a unit by the setting on a value whose unit is undecided',
    FormatMessage.unitBySettingWithUnit,
    '$_v41.unitBySetting',
    '$_v41.unit',
    und('trial.Q30'),
  ),
  const Case(
    'a unit by the setting that is not a word of the format',
    FormatMessage.wordNotAllowed,
    '$_v43.unitBySetting',
    '$_v43.unitBySetting',
    'height',
  ),
  const Case(
    'a limit in a unit on a number whose unit follows the setting',
    FormatMessage.limitUnitNone,
    '$_v43.limits[0].unit',
    '$_v43.limits',
    [
      {
        'level': 'info',
        'side': 'low',
        'numberRaises': false,
        'number': '1',
        'unit': 'bar',
        'sources': [
          {'kind': 'proposed', 'reference': 'invented for the tests'},
        ],
      },
    ],
  ),
  // Decision D47: a duration in hours and minutes.
  const Case(
    'a duration in hours and minutes per cell',
    FormatMessage.neverPerCell,
    '$_v42.perCell',
    '$_v42.perCell',
    true,
  ),
  const Case(
    'a duration in hours and minutes with a unit',
    FormatMessage.typeUnit,
    '$_v42.unit',
    '$_v42.unit',
    'min',
  ),
  const Case(
    'a largest number of decimals on a duration in hours and minutes',
    FormatMessage.maxDecimalsNotNumber,
    '$_v42.maxDecimals',
    '$_v42.maxDecimals',
    1,
  ),
  const Case(
    'a limit with a number on a duration in hours and minutes',
    FormatMessage.numberLimitNotAllowed,
    '$_v42.limits[0]',
    '$_v42.limits',
    [
      {
        'level': 'info',
        'side': 'low',
        'numberRaises': false,
        'number': '1',
        'unit': 'h',
      },
    ],
  ),
  // Decision D47: the age of each cell, shown by the application.
  const Case(
    'the age of the cells, required',
    FormatMessage.computedValueRequired,
    '$_v44.required',
    '$_v44.required',
    true,
  ),
  Case(
    'the age of the cells, with "required" undecided',
    FormatMessage.computedValueRequired,
    '$_v44.required',
    '$_v44.required',
    und('trial.Q30'),
  ),
  const Case(
    'the age of the cells, not one value per cell',
    FormatMessage.cellAgeNotPerCell,
    '$_v44.perCell',
    '$_v44.perCell',
    remove,
  ),
  const Case(
    'the age of the cells in millivolts',
    FormatMessage.typeUnit,
    '$_v44.unit',
    '$_v44.unit',
    'mV',
  ),
  const Case(
    'the age of the cells without unit',
    FormatMessage.typeUnit,
    '$_v44.unit',
    '$_v44.unit',
    null,
  ),
  const Case(
    'a largest number of decimals on the age of the cells',
    FormatMessage.maxDecimalsNotNumber,
    '$_v44.maxDecimals',
    '$_v44.maxDecimals',
    0,
  ),
  const Case(
    'a limit with a number on the age of the cells',
    FormatMessage.numberLimitNotAllowed,
    '$_v44.limits[0]',
    '$_v44.limits',
    [
      {
        'level': 'info',
        'side': 'high',
        'numberRaises': false,
        'number': '1',
        'unit': 'months',
      },
    ],
  ),
  // Decision D47: one value shared by a header field and a step.
  const Case(
    'a placeholder of a value of a header of another list',
    FormatMessage.placeholderNoValue,
    r'$.lists[3].sections[0].rows[0].text.en',
    r'$.lists[3].sections[0].rows[0].text.en',
    'Invented step {trial.V41}',
  ),
  // Decision D47: the limits of a column of a worksheet with a definition.
  Case(
    'limits on a column whose part the application fills',
    FormatMessage.columnLimitNotDiverAcross,
    '$_w1.columns[1].limits',
    '$_w1.columns[1].limits',
    [
      {'none': true, 'printed': 'invented words', 'sources': src()},
    ],
    decode: across,
  ),
  Case(
    'limits on a column whose part is undecided',
    FormatMessage.columnLimitNotDiverAcross,
    '$_w1.columns[3].limits',
    '$_w1.columns[3].limits',
    [
      {'none': true, 'printed': 'invented words', 'sources': src()},
    ],
    decode: across,
  ),
  Case(
    'limits on a column of a worksheet whose definition is undecided',
    FormatMessage.columnLimitNotDiverAcross,
    '$_w1.columns[0].limits',
    '$_w1.definition',
    und('trial.Q30'),
    decode: across,
  ),
  const Case(
    'limits on a column whose part has "filled" undecided',
    FormatMessage.columnLimitNotDiverAcross,
    '$_w1.columns[0].limits',
    '$_w1.columns[0].part',
    'cell-types.WP5',
    decode: across,
  ),
  const Case(
    'a limit of a column in another unit than its part',
    FormatMessage.columnLimitUnitAcross,
    '$_w1.columns[0].limits[0].unit',
    '$_w1.columns[0].limits[0].unit',
    '%',
    decode: across,
  ),
  const Case(
    'a hardware condition on a limit of a column with a part',
    FormatMessage.limitHardwareNotAllowed,
    '$_w1.columns[0].limits[0].hardware',
    '$_w1.columns[0].limits[0].hardware',
    'always',
  ),
  const Case(
    'a limit that names a part on a column with a part',
    FormatMessage.partLimitNotAllowed,
    '$_w1.columns[0].limits[0]',
    '$_w1.columns[0].limits[0]',
    {'part': 'cell-types.WP4'},
  ),
  const Case(
    'a limit of a column with a part, without its source in a shipped file',
    FormatMessage.missingSource,
    '$_w1.columns[0].limits[0]',
    '$_w1.columns[0].limits[0].sources',
    remove,
  ),
];

/// The paths and messages of [errors], to compare whole lists.
Set<(String, FormatMessage)> found(List<FormatError> errors) => {
  for (final e in errors) (e.path, e.id),
};

void main() {
  test('the unmodified fixtures are accepted', () {
    expect(across(fullModelJson()), isEmpty);
    expect(across(sealedModelJson()), isEmpty);
    expect(cells(cellTypesJson()), isEmpty);
    expect(texts(appTextsJson()), isEmpty);
  });

  group('each malformed file is refused with its message', () {
    for (final c in cases) {
      test(c.name, () {
        final errors = c.run();
        expect(
          errors.where((e) => e.id == c.id && e.path == c.errorPath),
          isNotEmpty,
          reason: errors.join('\n'),
        );
        for (final e in errors) {
          expect(e.message, isNotEmpty);
          expect(e.message.trim().endsWith('.'), isTrue, reason: e.message);
          expect(e.message.length, lessThan(400), reason: e.message);
          // No internal name of the decoder, and no empty list printed.
          expect(e.message, isNot(contains('"source ')), reason: e.message);
          expect(e.message, isNot(contains(': .')), reason: e.message);
        }
      });
    }
  });

  test('a byte order mark is named in its message', () {
    final errors = modelText('\uFEFF${jsonEncode(fullModelJson())}');
    expect(errors.single.message, contains('byte order mark (U+FEFF)'));
  });

  test('every message of the decoder is produced by a malformed file', () {
    final produced = <FormatMessage>{
      for (final c in cases)
        if (c.run().any((e) => e.id == c.id && e.path == c.errorPath)) c.id,
    };
    expect(FormatMessage.values.toSet().difference(produced), isEmpty);
  });

  group('after a bad element of a list, every error points to its own '
      'element and no false error follows', () {
    test('limits', () {
      final json = mutate(
        mutate(fullModelJson(), '$_v2.limits[0]', 'bad'),
        '$_v2.limits[1].unit',
        'bar',
      );
      expect(found(model(json)), {
        ('$_v2.limits[0]', FormatMessage.limitNotObject),
        ('$_v2.limits[1].unit', FormatMessage.limitUnit),
      });
    });

    test('durations', () {
      final json = mutate(
        mutate(fullModelJson(), '$_row12.durations[0]', 'bad'),
        '$_row12.durations[1].for',
        'preBreathe',
      );
      expect(found(model(json)), {
        ('$_row12.durations[0]', FormatMessage.durationNotObject),
        ('$_row12.durations[1].for', FormatMessage.durationForUnknownRole),
        ('$_row12.durations[1]', FormatMessage.defaultWithoutRole),
      });
    });

    test('parts of a worksheet definition', () {
      final json = mutate(
        mutate(cellTypesJson(), '$_parts[0]', 'bad'),
        '$_parts[1].limits',
        [_bound('V')],
      );
      expect(found(cells(json)), {
        ('$_parts[0]', FormatMessage.mustBeObject),
        ('$_parts[1].limits[0].unit', FormatMessage.partLimitUnit),
      });
    });

    test('worksheet definitions', () {
      final definitions = [
        (cellTypesJson()['worksheetDefinitions']! as List).single,
        'bad',
        {
          'id': 'cell-types.WD3',
          'what': 'an invented second definition',
          'parts': [
            {
              'id': 'cell-types.WP9',
              'filled': 'diver',
              'holds': {'type': 'number', 'unit': 'mV', 'required': true},
              'limits': [_bound('V')],
            },
          ],
        },
      ];
      final json = mutate(
        cellTypesJson(),
        r'$.worksheetDefinitions',
        definitions,
      );
      expect(found(cells(json)), {
        (r'$.worksheetDefinitions[1]', FormatMessage.mustBeObject),
        (
          r'$.worksheetDefinitions[2].parts[0].limits[0].unit',
          FormatMessage.partLimitUnit,
        ),
      });
    });

    test('numbers of cells and options of a choice', () {
      expect(
        found(model(mutate(fullModelJson(), r'$.model.cellsAllowed', [0]))),
        {(r'$.model.cellsAllowed[0]', FormatMessage.belowMinimum)},
      );
      final json = mutate(
        fullModelJson(),
        '$_row14.values[0].options[1].id',
        'trial.V4.a',
      );
      expect(found(model(json)), {
        ('$_row14.values[0].options[1].id', FormatMessage.identifierTwice),
      });
    });
  });

  group('no value of the file is ever written whole into a message', () {
    test('a value nested 10000 levels deep, read as text, is refused '
        'before it is parsed', () {
      final text =
          '{"format":"universal-ccr-checklist","formatVersion":'
          '${'[' * 10000}${']' * 10000}}';
      final errors = modelText(text);
      expect(errors.single.id, FormatMessage.tooDeep);
    });

    test('a value nested 10000 levels deep, given already parsed, is '
        'described by its type', () {
      final json = jsonDecode(
        '{"format":"universal-ccr-checklist","formatVersion":'
        '${'[' * 10000}${']' * 10000},"kind":${'{"a":' * 10000}1${'}' * 10000}}',
      );
      final first = decodeModelFileAlone(
        json,
        origin: ChecklistOrigin.imported,
      ).errors.single;
      expect(first.id, FormatMessage.unsupportedVersion);
      expect(first.message, endsWith('this file says a list.'));
      final second = decodeModelFileAlone(
        (json as Map<String, Object?>)..['formatVersion'] = 1,
        origin: ChecklistOrigin.imported,
      ).errors.single;
      expect(second.id, FormatMessage.wrongFileKind);
      expect(second.message, endsWith('this file says an object.'));
    });

    test('a string, a key or an identifier of a million characters is cut '
        'in the message and in the path', () {
      final long = 'x' * 1000000;
      final digits = '1' * 1000000;
      for (final json in [
        mutate(fullModelJson(), r'$.kind', long),
        mutate(fullModelJson(), '\$.model.name.$long', 'Invented'),
        mutate(fullModelJson(), '$_row6.kind', long),
        mutate(
          fullModelJson(),
          r'$.model.options[0].id',
          'trial.O${'1' * 1000000}',
        ),
        mutate(fullModelJson(), r'$.model.options[0].id', long),
        mutate(fullModelJson(), '$_v2.limits[0].number', long),
        mutate(
          mutate(fullModelJson(), r'$.worksheets[1].id', 'trial.W$digits'),
          '$_w2.rules[0].second',
          'trial.C99',
        ),
        mutate(
          mutate(fullModelJson(), r'$.worksheets[0].id', 'trial.W$digits'),
          '$_row13.fills[0].columns[1]',
          'trial.C99',
        ),
        mutate(
          mutate(fullModelJson(), r'$.worksheets[1].id', 'trial.W$digits'),
          '$_w2.columns[2].formula.divisor',
          'trial.C99',
        ),
      ]) {
        final errors = model(json);
        expect(errors, isNotEmpty);
        for (final e in errors) {
          expect(e.message.length, lessThan(400), reason: e.message);
          expect(e.path.length, lessThan(200), reason: e.path);
        }
      }
    });

    test('a long identifier of another file, or a long placeholder name, is '
        'cut in the message', () {
      final digits = '1' * 1000000;
      final definitions = decodeCellTypesFile(
        mutate(
          cellTypesJson(),
          r'$.worksheetDefinitions[0].id',
          'cell-types.WD$digits',
        ),
      ).file!;
      final across = checkModelReferences(
        decodeModelFileAlone(
          mutate(
            mutate(
              fullModelJson(),
              r'$.worksheets[0].definition',
              'cell-types.WD$digits',
            ),
            r'$.worksheets[0].columns[0].part',
            'cell-types.WP99',
          ),
          origin: ChecklistOrigin.shipped,
        ).file!.file,
        cellTypes: definitions,
        appTexts: appTextsFile(),
      );
      final name = 'p${'a' * 1000000}';
      final placeholders = texts(
        mutate(appTextsJson(), r'$.texts[0].placeholders', {name: 'x'}),
      );
      final formula = cells(
        mutate(
          mutate(
            cellTypesJson(),
            r'$.worksheetDefinitions[0].id',
            'cell-types.WD$digits',
          ),
          '$_parts[3].formula.divisor',
          'cell-types.WP99',
        ),
      );
      for (final errors in [across, placeholders, formula]) {
        expect(errors, isNotEmpty);
        for (final e in errors) {
          expect(e.message.length, lessThan(400), reason: e.message);
        }
      }
    });

    test('the bound of a decimal is its length alone: "0." and zeros and a 1 '
        'is read at 40 characters and refused at 41', () {
      final fits = '0.${'0' * 37}1';
      final long = '0.${'0' * 38}1';
      expect((fits.length, long.length), (40, 41));
      expect(
        model(mutate(fullModelJson(), '$_v2.limits[0].number', fits)),
        isEmpty,
      );
      expect(
        model(mutate(fullModelJson(), '$_v2.limits[0].number', long)).single.id,
        FormatMessage.decimalTooLong,
      );
    });

    test('a decimal of a million digits is refused quickly', () {
      final watch = Stopwatch()..start();
      final errors = model(
        mutate(fullModelJson(), '$_v2.limits[0].number', '1' * 1000000),
      );
      expect(errors.single.id, FormatMessage.decimalTooLong);
      expect(watch.elapsedMilliseconds, lessThan(2000));
    });

    test('a value of the file with characters that cannot be shown is '
        'written with their codes', () {
      final errors = model(mutate(fullModelJson(), r'$.kind', 'a\u202Eb\n'));
      expect(errors.single.message, contains('"aU+202EbU+000A"'));
    });
  });

  group('the text of a file', () {
    test('of 200 KB of brackets is refused quickly, before it is '
        'parsed', () {
      final text = '{"x":${'[' * 100000}${']' * 100000}}';
      final watch = Stopwatch()..start();
      expect(modelText(text).single.id, FormatMessage.tooDeep);
      expect(watch.elapsedMilliseconds, lessThan(1000));
    });

    test('nested exactly as deep as the bound is read', () {
      final deep =
          '{"format":"universal-ccr-checklist","x":'
          '${'[' * (maxFormatDepth - 1)}${']' * (maxFormatDepth - 1)}}';
      expect(modelText(deep).single.id, FormatMessage.unsupportedVersion);
    });

    test('that is not JSON is refused, in each file', () {
      expect(modelText('{"format": ').single.id, FormatMessage.notJson);
      expect(
        decodeCellTypesFileText('[').errors.single.id,
        FormatMessage.notJson,
      );
      expect(
        decodeAppTextsFileText('nul').errors.single.id,
        FormatMessage.notJson,
      );
    });

    test('that is too long is refused before it is parsed, in each '
        'file', () {
      expect(
        decodeCellTypesFileText('{}', maxLength: 1).errors.single.id,
        FormatMessage.tooLarge,
      );
      expect(
        decodeAppTextsFileText('{}', maxLength: 1).errors.single.id,
        FormatMessage.tooLarge,
      );
    });

    test('that is not an object is refused', () {
      expect(model({}).single.id, FormatMessage.notThisFormat);
      expect(
        decodeAppTextsFile(<String, Object?>{}).errors.single.id,
        FormatMessage.notThisFormat,
      );
      expect(
        decodeCellTypesFile(null).errors.single.id,
        FormatMessage.fileNotObject,
      );
    });
  });
}
