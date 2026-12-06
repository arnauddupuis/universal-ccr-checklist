// Malformed files of the checklist file format: each case changes one thing
// of an INVENTED fixture of fixtures.dart and expects the error, at its
// path. Every kind of error has at least one case.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/format/cross_file_check.dart';
import 'package:universal_ccr_checklist/data/format/format_error.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/model_decoder.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';

import 'fixtures.dart';

typedef Decode = List<FormatError> Function(Map<String, Object?> json);

List<FormatError> model(Map<String, Object?> json) =>
    decodeModelFile(json, origin: ChecklistOrigin.shipped).errors;
List<FormatError> cells(Map<String, Object?> json) =>
    decodeCellTypesFile(json).errors;
List<FormatError> texts(Map<String, Object?> json) =>
    decodeAppTextsFile(json).errors;

/// One malformed file: [file] changed at [path] to [value] (or with the key
/// removed), refused with [kind] at [errorPath].
final class Case {
  const Case(
    this.name,
    this.kind,
    this.errorPath,
    this.path,
    this.value, {
    this.decode = model,
    this.file = fullModelJson,
  });

  final String name;
  final FormatErrorKind kind;
  final String errorPath;
  final String path;
  final Object? value;
  final Decode decode;
  final Map<String, Object?> Function() file;
}

const _row6 = r'$.lists[0].sections[0].rows[0]';
const _v2 = '$_row6.values[0]';
const _s1 = r'$.lists[0].sections[0]';

final List<Case> cases = [
  // The head of a file.
  const Case(
    'not this format',
    FormatErrorKind.notThisFormat,
    r'$.format',
    r'$.format',
    'other',
  ),
  const Case(
    'another version',
    FormatErrorKind.unsupportedVersion,
    r'$.formatVersion',
    r'$.formatVersion',
    2,
  ),
  const Case(
    'a cell types file read as a model',
    FormatErrorKind.wrongFileKind,
    r'$.kind',
    r'$.kind',
    'cellTypes',
  ),
  const Case(
    'an unknown key at the top',
    FormatErrorKind.unknownKey,
    r'$.colour',
    r'$.colour',
    'blue',
  ),
  const Case(
    'a missing key at the top',
    FormatErrorKind.missingKey,
    r'$',
    r'$.lists',
    remove,
  ),
  const Case(
    'an unknown default language',
    FormatErrorKind.notAllowedWord,
    r'$.defaultLanguage',
    r'$.defaultLanguage',
    'it',
  ),
  const Case(
    'a sheet with a bad name',
    FormatErrorKind.badForm,
    r'$.sheet.file',
    r'$.sheet.file',
    'Trial.txt',
  ),
  const Case(
    'a sealed sheet with a date that is not a day',
    FormatErrorKind.badForm,
    r'$.sheet.validatedOn',
    r'$.sheet.validatedOn',
    '2026-02-30',
    file: sealedModelJson,
  ),
  const Case(
    'a sealed sheet with a short fingerprint',
    FormatErrorKind.badForm,
    r'$.sheet.fingerprint',
    r'$.sheet.fingerprint',
    'sha256:abc',
    file: sealedModelJson,
  ),
  const Case(
    'a sealed sheet without fingerprint',
    FormatErrorKind.missingKey,
    r'$.sheet',
    r'$.sheet.fingerprint',
    remove,
    file: sealedModelJson,
  ),
  const Case(
    'a draft with a fingerprint',
    FormatErrorKind.notAllowedHere,
    r'$.sheet.fingerprint',
    r'$.sheet.fingerprint',
    'sha256:x',
  ),
  const Case(
    'an undecided value in a sealed file',
    FormatErrorKind.undecidedOutsideDraft,
    r'$.sources[0].document.undecided',
    r'$.sources[0].document',
    {'undecided': 'mini.Q1'},
    file: sealedModelJson,
  ),
  const Case(
    'a version written with a point',
    FormatErrorKind.unsupportedVersion,
    r'$.formatVersion',
    r'$.formatVersion',
    1.0,
  ),
  // The model.
  const Case(
    'a model identifier with capitals',
    FormatErrorKind.badForm,
    r'$.model.id',
    r'$.model.id',
    'Trial',
  ),
  const Case(
    'a model named like another file',
    FormatErrorKind.badIdentifier,
    r'$.model.id',
    r'$.model.id',
    'cell-types',
  ),
  const Case(
    'a number of cells written with a point',
    FormatErrorKind.wrongType,
    r'$.model.cellsByDefault',
    r'$.model.cellsByDefault',
    3.0,
  ),
  const Case(
    'zero cells',
    FormatErrorKind.outOfRange,
    r'$.model.cellsAllowed[0]',
    r'$.model.cellsAllowed[0]',
    0,
  ),
  const Case(
    'a number of cells given twice',
    FormatErrorKind.wrongCount,
    r'$.model.cellsAllowed',
    r'$.model.cellsAllowed',
    [3, 3],
  ),
  const Case(
    'a default number of cells that is not allowed',
    FormatErrorKind.unknownReference,
    r'$.model.cellsByDefault',
    r'$.model.cellsByDefault',
    5,
  ),
  const Case(
    'an option with the identifier of a battery',
    FormatErrorKind.badIdentifier,
    r'$.model.options[0].id',
    r'$.model.options[0].id',
    'trial.B9',
  ),
  const Case(
    'an identifier used twice',
    FormatErrorKind.duplicateIdentifier,
    r'$.model.options[1].id',
    r'$.model.options[1].id',
    'trial.O1',
  ),
  const Case(
    'a source key in small letters',
    FormatErrorKind.badIdentifier,
    r'$.sources[0].key',
    r'$.sources[0].key',
    'keya',
  ),
  const Case(
    'the reserved source key',
    FormatErrorKind.badIdentifier,
    r'$.sources[0].key',
    r'$.sources[0].key',
    'GENERAL',
  ),
  // Texts.
  const Case(
    'a text without the default language',
    FormatErrorKind.badText,
    r'$.model.name',
    r'$.model.name',
    {'fr': 'Inventé'},
  ),
  const Case(
    'an empty text',
    FormatErrorKind.badText,
    r'$.model.name.en',
    r'$.model.name.en',
    ' ',
  ),
  const Case(
    'a text in an unknown language',
    FormatErrorKind.unknownLanguage,
    r'$.model.name.it',
    r'$.model.name.it',
    'Inventato',
  ),
  const Case(
    'a text that is a string',
    FormatErrorKind.wrongType,
    r'$.model.name',
    r'$.model.name',
    'Invented',
  ),
  const Case(
    'a placeholder missing in a translation',
    FormatErrorKind.badPlaceholder,
    '$_row6.text.fr',
    '$_row6.text.fr',
    'Vérifier la batterie inventée',
  ),
  const Case(
    'a placeholder of a value of another row',
    FormatErrorKind.badPlaceholder,
    '$_row6.text.en',
    '$_row6.text.en',
    'Check {trial.V5}',
  ),
  const Case(
    'a per cell value without its cell',
    FormatErrorKind.badPlaceholder,
    r'$.lists[0].sections[0].rows[7].text.en',
    r'$.lists[0].sections[0].rows[7].text.en',
    'Invented {trial.V3}',
  ),
  const Case(
    'a cell past the cells of the model',
    FormatErrorKind.badPlaceholder,
    r'$.lists[0].sections[0].rows[7].text.en',
    r'$.lists[0].sections[0].rows[7].text.en',
    'Invented {trial.V3.5} {trial.C1}',
  ),
  const Case(
    'a column the row does not fill',
    FormatErrorKind.badPlaceholder,
    r'$.lists[0].sections[0].rows[7].text.en',
    r'$.lists[0].sections[0].rows[7].text.en',
    'Invented {trial.V3.1} {trial.C3}',
  ),
  const Case(
    'a placeholder that names nothing of the file',
    FormatErrorKind.badPlaceholder,
    '$_row6.text.en',
    '$_row6.text',
    {'en': 'Check {battery}'},
  ),
  // Words, types, decimals.
  const Case(
    'a kind of row that does not exist',
    FormatErrorKind.notAllowedWord,
    '$_row6.kind',
    '$_row6.kind',
    'question',
  ),
  const Case(
    'a boolean written as a string',
    FormatErrorKind.wrongType,
    '$_v2.required',
    '$_v2.required',
    'false',
  ),
  const Case(
    'a limit written as a JSON number',
    FormatErrorKind.notExactDecimal,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    1.5,
  ),
  const Case(
    'a limit with a trailing zero',
    FormatErrorKind.notExactDecimal,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    '1.50',
  ),
  const Case(
    'a limit with a comma',
    FormatErrorKind.notExactDecimal,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    '1,5',
  ),
  const Case(
    'a limit with a sign',
    FormatErrorKind.notExactDecimal,
    '$_v2.limits[0].number',
    '$_v2.limits[0].number',
    '-1.5',
  ),
  const Case(
    'a list that is not a list',
    FormatErrorKind.wrongType,
    r'$.lists',
    r'$.lists',
    {},
  ),
  const Case(
    'an object that is not an object',
    FormatErrorKind.wrongType,
    r'$.model',
    r'$.model',
    'trial',
  ),
  const Case('no list', FormatErrorKind.wrongCount, r'$.lists', r'$.lists', []),
  // Rows.
  const Case(
    'a step without its tick',
    FormatErrorKind.missingKey,
    _row6,
    '$_row6.tick',
    remove,
  ),
  const Case(
    'a step whose tick is none',
    FormatErrorKind.notAllowedWord,
    '$_row6.tick',
    '$_row6.tick',
    'none',
  ),
  const Case(
    'a note with a tick',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].sections[0].rows[4].tick',
    r'$.lists[0].sections[0].rows[4].tick',
    'mandatory',
  ),
  const Case(
    'a sub-step under a step without its tick',
    FormatErrorKind.missingKey,
    r'$.lists[0].sections[0].rows[1]',
    r'$.lists[0].sections[0].rows[1].tick',
    remove,
  ),
  const Case(
    'a sub-step under a reminder with a tick',
    FormatErrorKind.notAllowedHere,
    r'$.lists[1].sections[0].rows[1].tick',
    r'$.lists[1].sections[0].rows[1].tick',
    'none',
  ),
  const Case(
    'a sub-step without a tick that holds a value',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].sections[0].rows[1].values',
    r'$.lists[0].sections[0].rows[1].values',
    [],
  ),
  const Case(
    'a parent after the row',
    FormatErrorKind.unknownReference,
    r'$.lists[0].sections[0].rows[1].parent',
    r'$.lists[0].sections[0].rows[1].parent',
    'trial.R8',
  ),
  const Case(
    'a header row in a section',
    FormatErrorKind.notAllowedHere,
    '$_row6.kind',
    '$_row6.kind',
    'header',
  ),
  const Case(
    'a step in the headers',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].headers[0].kind',
    r'$.lists[0].headers[0].kind',
    'step',
  ),
  const Case(
    'a step in a reminder list',
    FormatErrorKind.notAllowedHere,
    r'$.lists[1].sections[0].rows[0].kind',
    r'$.lists[1].sections[0].rows[0].kind',
    'step',
  ),
  const Case(
    'a header of field other without its value',
    FormatErrorKind.wrongCount,
    r'$.lists[0].headers[4]',
    r'$.lists[0].headers[4].values',
    remove,
  ),
  const Case(
    'a value on a header that is not other',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].headers[0].values',
    r'$.lists[0].headers[0].values',
    [],
  ),
  const Case(
    'a label on a header value',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].headers[4].values[0].label',
    r'$.lists[0].headers[4].values[0].label',
    null,
  ),
  const Case(
    'a mandatory pre-breathe',
    FormatErrorKind.mandatoryPreBreathe,
    r'$.lists[0].sections[0].rows[2].tick',
    r'$.lists[0].sections[0].rows[2].tick',
    'mandatory',
  ),
  const Case(
    'a role written twice',
    FormatErrorKind.wrongCount,
    r'$.lists[0].sections[0].rows[2].roles',
    r'$.lists[0].sections[0].rows[2].roles',
    ['preBreathe', 'preBreathe'],
  ),
  const Case(
    'a worksheet row without its worksheet',
    FormatErrorKind.missingKey,
    r'$.lists[0].sections[0].rows[13]',
    r'$.lists[0].sections[0].rows[13].worksheet',
    remove,
  ),
  const Case(
    'a worksheet row that names no worksheet',
    FormatErrorKind.unknownReference,
    r'$.lists[0].sections[0].rows[13].worksheet',
    r'$.lists[0].sections[0].rows[13].worksheet',
    'trial.W9',
  ),
  const Case(
    'a text of one cell written as a list',
    FormatErrorKind.wrongCount,
    r'$.lists[0].sections[0].rows[14].text',
    r'$.lists[0].sections[0].rows[14].text',
    [
      {'en': 'Invented'},
    ],
  ),
  // Values.
  const Case(
    'a battery value without its battery',
    FormatErrorKind.missingKey,
    _v2,
    '$_v2.battery',
    remove,
  ),
  const Case(
    'a battery that does not exist',
    FormatErrorKind.unknownReference,
    '$_v2.battery',
    '$_v2.battery',
    'trial.B9',
  ),
  const Case(
    'a battery in millivolts',
    FormatErrorKind.unitMismatch,
    '$_v2.unit',
    '$_v2.unit',
    'mV',
  ),
  const Case(
    'a value of a unit that is not in the list',
    FormatErrorKind.notAllowedWord,
    '$_v2.unit',
    '$_v2.unit',
    'psi',
  ),
  const Case(
    'a limit whose unit is not the unit of its value',
    FormatErrorKind.unitMismatch,
    '$_v2.limits[0].unit',
    '$_v2.limits[0].unit',
    'bar',
  ),
  const Case(
    'millivolts of the cells that are not per cell',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].sections[0].rows[7].values[0].perCell',
    r'$.lists[0].sections[0].rows[7].values[0].perCell',
    false,
  ),
  const Case(
    'a choice with one option',
    FormatErrorKind.wrongCount,
    r'$.lists[0].sections[0].rows[8].values[0]',
    r'$.lists[0].sections[0].rows[8].values[0].options',
    [
      {
        'id': 'trial.V4.a',
        'text': {'en': 'A'},
      },
    ],
  ),
  const Case(
    'an option of another value',
    FormatErrorKind.badIdentifier,
    r'$.lists[0].sections[0].rows[8].values[0].options[0].id',
    r'$.lists[0].sections[0].rows[8].values[0].options[0].id',
    'trial.V5.a',
  ),
  const Case(
    'a largest number of decimals on a text',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].sections[0].rows[10].values[0].maxDecimals',
    r'$.lists[0].sections[0].rows[10].values[0].maxDecimals',
    1,
  ),
  const Case(
    'a negative largest number of decimals',
    FormatErrorKind.outOfRange,
    '$_v2.maxDecimals',
    '$_v2.maxDecimals',
    -1,
  ),
  const Case(
    'a value without its label',
    FormatErrorKind.missingKey,
    _v2,
    '$_v2.label',
    remove,
  ),
  const Case(
    'a hardware option that does not exist',
    FormatErrorKind.unknownReference,
    '$_v2.limits[1].hardware.option',
    '$_v2.limits[1].hardware.option',
    'trial.O9',
  ),
  const Case(
    'a hardware written as a word',
    FormatErrorKind.wrongType,
    '$_row6.hardware',
    '$_row6.hardware',
    'sometimes',
  ),
  const Case(
    'a limit on a text',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].sections[0].rows[10].values[0].limits[0]',
    r'$.lists[0].sections[0].rows[10].values[0].limits',
    [
      {
        'level': 'info',
        'side': 'low',
        'numberRaises': false,
        'number': '1',
        'unit': 'V',
      },
    ],
  ),
  const Case(
    'a limit without its sources in a shipped file',
    FormatErrorKind.missingSource,
    '$_v2.limits[0]',
    '$_v2.limits[0].sources',
    remove,
  ),
  const Case(
    'a limit that judges a number without its value',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].sections[0].rows[3].limitsWithoutValue[1]',
    r'$.lists[0].sections[0].rows[3].limitsWithoutValue[1]',
    {
      'level': 'info',
      'side': 'low',
      'numberRaises': false,
      'number': '1',
      'unit': 'V',
    },
  ),
  const Case(
    'a limit without value and without printed words on a row with values',
    FormatErrorKind.missingKey,
    r'$.lists[0].sections[0].rows[9].limitsWithoutValue[1]',
    r'$.lists[0].sections[0].rows[9].limitsWithoutValue[1]',
    {'undecided': 'trial.Q9'},
  ),
  const Case(
    'no limit without its printed words',
    FormatErrorKind.missingKey,
    r'$.lists[0].sections[0].rows[3].limitsWithoutValue[1]',
    r'$.lists[0].sections[0].rows[3].limitsWithoutValue[1].printed',
    remove,
  ),
  const Case(
    'a limit that names a part on a row',
    FormatErrorKind.notAllowedHere,
    '$_v2.limits[0]',
    '$_v2.limits[0]',
    {'part': 'cell-types.WP4'},
  ),
  // Rules.
  const Case(
    'a rule on the row of its second value',
    FormatErrorKind.unknownReference,
    r'$.lists[0].sections[0].rows[9].rules[0].first',
    r'$.lists[0].sections[0].rows[9].rules[0].first',
    'trial.V2',
  ),
  const Case(
    'a rule whose second value does not exist',
    FormatErrorKind.unknownReference,
    r'$.lists[0].sections[0].rows[9].rules[0].second',
    r'$.lists[0].sections[0].rows[9].rules[0].second',
    'trial.V99',
  ),
  const Case(
    'a rule between two units',
    FormatErrorKind.unitMismatch,
    r'$.lists[0].sections[0].rows[9].rules[0]',
    r'$.lists[0].sections[0].rows[9].rules[0].second',
    'trial.V2',
  ),
  const Case(
    'a tolerance in another unit than its values',
    FormatErrorKind.unitMismatch,
    r'$.lists[0].sections[0].rows[9].rules[1].unit',
    r'$.lists[0].sections[0].rows[9].rules[1].unit',
    'V',
  ),
  const Case(
    'a rule of columns on a worksheet with a definition',
    FormatErrorKind.notAllowedHere,
    r'$.worksheets[0].rules',
    r'$.worksheets[0].rules',
    [],
  ),
  const Case(
    'a rule that names a column of no worksheet',
    FormatErrorKind.unknownReference,
    r'$.worksheets[1].rules[0].second',
    r'$.worksheets[1].rules[0].second',
    'trial.C1',
  ),
  // Durations.
  const Case(
    'a maximum duration that offers "keep going"',
    FormatErrorKind.maximumKeepsGoing,
    r'$.lists[0].sections[0].rows[3].durations[0].keepGoing',
    r'$.lists[0].sections[0].rows[3].durations[0].keepGoing',
    true,
  ),
  const Case(
    'a duration of zero',
    FormatErrorKind.zeroNumber,
    r'$.lists[0].sections[0].rows[3].durations[0].number',
    r'$.lists[0].sections[0].rows[3].durations[0].number',
    '0',
  ),
  const Case(
    'a duration in hours',
    FormatErrorKind.notAllowedWord,
    r'$.lists[0].sections[0].rows[3].durations[0].unit',
    r'$.lists[0].sections[0].rows[3].durations[0].unit',
    'h',
  ),
  const Case(
    'the default duration on a row without its role',
    FormatErrorKind.defaultWithoutRole,
    r'$.lists[0].sections[0].rows[2].durations[0]',
    r'$.lists[0].sections[0].rows[2].durations[0]',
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
    FormatErrorKind.wrongCount,
    r'$.lists[0].sections[0].rows[6].durations',
    r'$.lists[0].sections[0].rows[6].durations[1].for',
    'negativeCheck',
  ),
  const Case(
    'a duration for a role the row has not',
    FormatErrorKind.unknownReference,
    r'$.lists[0].sections[0].rows[3].durations[0].for',
    r'$.lists[0].sections[0].rows[3].durations[0].for',
    'preBreathe',
  ),
  // Worksheets and fills.
  const Case(
    'a column no row fills',
    FormatErrorKind.notFilled,
    r'$.worksheets[0].columns[3]',
    r'$.lists[0].sections[0].rows[14].fills[1].columns',
    ['trial.C1'],
  ),
  const Case(
    'a fill of a worksheet that does not exist',
    FormatErrorKind.unknownReference,
    r'$.lists[0].sections[0].rows[7].fills[0].worksheet',
    r'$.lists[0].sections[0].rows[7].fills[0].worksheet',
    'trial.W9',
  ),
  const Case(
    'a fill of a column of another worksheet',
    FormatErrorKind.unknownReference,
    r'$.lists[0].sections[0].rows[7].fills[0].columns[1]',
    r'$.lists[0].sections[0].rows[7].fills[0].columns[1]',
    'trial.C6',
  ),
  const Case(
    'two fills of one worksheet',
    FormatErrorKind.duplicateIdentifier,
    r'$.lists[0].sections[0].rows[14].fills[1].worksheet',
    r'$.lists[0].sections[0].rows[14].fills[1].worksheet',
    'trial.W2',
  ),
  const Case(
    'a column with a part in a printed table',
    FormatErrorKind.notAllowedHere,
    r'$.worksheets[1].columns[0].part',
    r'$.worksheets[1].columns[0].part',
    'cell-types.WP1',
  ),
  const Case(
    'a column of a definition without its part',
    FormatErrorKind.missingKey,
    r'$.worksheets[0].columns[0]',
    r'$.worksheets[0].columns[0].part',
    remove,
  ),
  const Case(
    'a printed line without its content',
    FormatErrorKind.missingKey,
    r'$.worksheets[1].columns[0]',
    r'$.worksheets[1].columns[0].content',
    remove,
  ),
  const Case(
    'a formula that divides by zero',
    FormatErrorKind.zeroNumber,
    r'$.worksheets[1].columns[2].formula.divisor.number',
    r'$.worksheets[1].columns[2].formula.divisor.number',
    '0',
  ),
  const Case(
    'a formula that names a column of another worksheet',
    FormatErrorKind.unknownReference,
    r'$.worksheets[1].columns[2].formula.dividend',
    r'$.worksheets[1].columns[2].formula.dividend',
    'trial.C1',
  ),
  const Case(
    'a part limit in another unit',
    FormatErrorKind.unitMismatch,
    r'$.worksheets[1].columns[1].limits[0].unit',
    r'$.worksheets[1].columns[1].limits[0].unit',
    'V',
  ),
  const Case(
    'a definition that is not one',
    FormatErrorKind.badIdentifier,
    r'$.worksheets[0].definition',
    r'$.worksheets[0].definition',
    'linearity',
  ),
  // Lists.
  const Case(
    'a list made from a source that does not exist',
    FormatErrorKind.unknownReference,
    r'$.lists[0].madeFrom[0]',
    r'$.lists[0].madeFrom[0]',
    'NOPE',
  ),
  const Case(
    'a reminder shown after a list that does not exist',
    FormatErrorKind.unknownReference,
    r'$.lists[1].shownAfter[0]',
    r'$.lists[1].shownAfter[0]',
    'trial.L9',
  ),
  const Case(
    'a reminder shown after a reminder',
    FormatErrorKind.unknownReference,
    r'$.lists[1].shownAfter[0]',
    r'$.lists[1].shownAfter[0]',
    'trial.L2',
  ),
  const Case(
    'a reminder without shownAfter',
    FormatErrorKind.missingKey,
    r'$.lists[1]',
    r'$.lists[1].shownAfter',
    remove,
  ),
  const Case(
    'a checklist with shownAfter',
    FormatErrorKind.notAllowedHere,
    r'$.lists[0].shownAfter',
    r'$.lists[0].shownAfter',
    ['trial.L2'],
  ),
  const Case(
    'a version zero',
    FormatErrorKind.outOfRange,
    r'$.lists[0].version',
    r'$.lists[0].version',
    0,
  ),
  const Case(
    'a section without rows',
    FormatErrorKind.wrongCount,
    '$_s1.rows',
    '$_s1.rows',
    [],
  ),
  const Case(
    'a question of another file',
    FormatErrorKind.badIdentifier,
    r'$.sources[1].document.undecided',
    r'$.sources[1].document.undecided',
    'mini.Q1',
  ),
  const Case(
    'an undecided marker with another key',
    FormatErrorKind.unknownKey,
    r'$.sources[1].document.why',
    r'$.sources[1].document',
    {'undecided': 'trial.Q1', 'why': 'x'},
  ),
  // The cell types file.
  Case(
    'a level of linearity with its own limit',
    FormatErrorKind.notAllowedHere,
    r'$.levels[2].limit',
    r'$.levels[2].limit',
    const {
      'level': 'info',
      'side': 'low',
      'numberRaises': false,
      'number': '1',
      'unit': '%',
    },
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a level of millivolts that names a part',
    FormatErrorKind.notAllowedHere,
    r'$.levels[0].limit',
    r'$.levels[0].limit',
    const {'part': 'cell-types.WP4'},
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a level of age in millivolts',
    FormatErrorKind.unitMismatch,
    r'$.levels[1].limit.unit',
    r'$.levels[1].limit.unit',
    'mV',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a level of a cell type that does not exist',
    FormatErrorKind.unknownReference,
    r'$.levels[0].cellType',
    r'$.levels[0].cellType',
    'cell-types.CT9',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a level that names a part without limit',
    FormatErrorKind.unknownReference,
    r'$.levels[2].limit.part',
    r'$.levels[2].limit.part',
    'cell-types.WP1',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a default duration without its kind',
    FormatErrorKind.missingKey,
    r'$.generalRules[0]',
    r'$.generalRules[0].kind',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a kind on a rule that is no default',
    FormatErrorKind.notAllowedHere,
    r'$.generalRules[2].kind',
    r'$.generalRules[2].kind',
    'minimum',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a default duration in hours',
    FormatErrorKind.unitMismatch,
    r'$.generalRules[0].value',
    r'$.generalRules[0].value.unit',
    'h',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a default duration of zero',
    FormatErrorKind.zeroNumber,
    r'$.generalRules[0].value.number',
    r'$.generalRules[0].value.number',
    '0',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a default duration for the pre-breathe',
    FormatErrorKind.notAllowedWord,
    r'$.generalRules[0].defaultFor',
    r'$.generalRules[0].defaultFor',
    'preBreathe',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'two defaults for one role',
    FormatErrorKind.duplicateIdentifier,
    r'$.generalRules[1].defaultFor',
    r'$.generalRules[1].defaultFor',
    'negativeCheck',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a general rule without sources',
    FormatErrorKind.missingSource,
    r'$.generalRules[2]',
    r'$.generalRules[2].sources',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a formula of a part of no definition',
    FormatErrorKind.unknownReference,
    r'$.worksheetDefinitions[0].parts[3].formula.divisor',
    r'$.worksheetDefinitions[0].parts[3].formula.divisor',
    'cell-types.WP9',
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a part filled by the diver with a formula',
    FormatErrorKind.notAllowedHere,
    r'$.worksheetDefinitions[0].parts[0].formula',
    r'$.worksheetDefinitions[0].parts[0].formula',
    const {'dividend': 'cell-types.WP1', 'divisor': 'cell-types.WP1'},
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a computed part with "required"',
    FormatErrorKind.notAllowedHere,
    r'$.worksheetDefinitions[0].parts[1].holds.required',
    r'$.worksheetDefinitions[0].parts[1].holds.required',
    true,
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a computed part without how it is shown',
    FormatErrorKind.missingKey,
    r'$.worksheetDefinitions[0].parts[1]',
    r'$.worksheetDefinitions[0].parts[1].shown',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  Case(
    'a part without its filled',
    FormatErrorKind.missingKey,
    r'$.worksheetDefinitions[0].parts[0]',
    r'$.worksheetDefinitions[0].parts[0].filled',
    remove,
    decode: cells,
    file: cellTypesJson,
  ),
  // The application texts file.
  Case(
    'a placeholder of a text that is not declared',
    FormatErrorKind.badPlaceholder,
    r'$.texts[1].text.en',
    r'$.texts[1].text.en',
    'Invented {count}.',
    decode: texts,
    file: appTextsJson,
  ),
  Case(
    'a placeholder declared and not used',
    FormatErrorKind.badPlaceholder,
    r'$.texts[0].text.fr',
    r'$.texts[0].text.fr',
    'Alerte inventée.',
    decode: texts,
    file: appTextsJson,
  ),
  Case(
    'a placeholder name with capitals',
    FormatErrorKind.badForm,
    r'$.texts[0].placeholders.Limit',
    r'$.texts[0].placeholders',
    const {'Limit': 'x'},
    decode: texts,
    file: appTextsJson,
  ),
  Case(
    'placeholders written as a list',
    FormatErrorKind.wrongType,
    r'$.texts[0].placeholders',
    r'$.texts[0].placeholders',
    const ['limit'],
    decode: texts,
    file: appTextsJson,
  ),
  Case(
    'an application text with the identifier of a row',
    FormatErrorKind.badIdentifier,
    r'$.texts[0].id',
    r'$.texts[0].id',
    'app-texts.R1',
    decode: texts,
    file: appTextsJson,
  ),
];

void main() {
  test('the unmodified fixtures are accepted', () {
    expect(model(fullModelJson()), isEmpty);
    expect(model(sealedModelJson()), isEmpty);
    expect(cells(cellTypesJson()), isEmpty);
    expect(texts(appTextsJson()), isEmpty);
  });

  group('each malformed file is refused with its error', () {
    for (final c in cases) {
      test(c.name, () {
        final errors = c.decode(mutate(c.file(), c.path, c.value));
        expect(
          errors.where((e) => e.kind == c.kind && e.path == c.errorPath),
          isNotEmpty,
          reason: errors.join('\n'),
        );
        for (final e in errors) {
          expect(e.message, isNotEmpty);
          expect(e.message.trim().endsWith('.'), isTrue, reason: e.message);
        }
      });
    }
  });

  group('the text of a file', () {
    test('that is not JSON is refused', () {
      final r = decodeModelFileText(
        '{"format": ',
        origin: ChecklistOrigin.imported,
      );
      expect(r.errors.single.kind, FormatErrorKind.notJson);
      expect(
        decodeCellTypesFileText('[').errors.single.kind,
        FormatErrorKind.notJson,
      );
      expect(
        decodeAppTextsFileText('nul').errors.single.kind,
        FormatErrorKind.notJson,
      );
    });

    test('that is too long is refused before it is parsed', () {
      final r = decodeModelFileText(
        jsonEncode(fullModelJson()),
        origin: ChecklistOrigin.shipped,
        maxLength: 100,
      );
      expect(r.errors.single.kind, FormatErrorKind.tooLarge);
      expect(
        decodeCellTypesFileText('{}', maxLength: 1).errors.single.kind,
        FormatErrorKind.tooLarge,
      );
      expect(
        decodeAppTextsFileText('{}', maxLength: 1).errors.single.kind,
        FormatErrorKind.tooLarge,
      );
    });

    test('with a key written twice is refused at that key', () {
      final text = jsonEncode(fullModelJson()).replaceFirst(
        '"name":{"en":"Invented rebreather"',
        '"name":{"en":"Invented rebreather","en":"Hidden"',
      );
      final r = decodeModelFileText(text, origin: ChecklistOrigin.shipped);
      expect(r.errors.single.kind, FormatErrorKind.duplicateKey);
      expect(r.errors.single.path, r'$.model.name.en');
    });

    test('that is not an object is refused', () {
      expect(model({}).single.kind, FormatErrorKind.notThisFormat);
      expect(
        decodeModelFile([], origin: ChecklistOrigin.shipped).errors.single.kind,
        FormatErrorKind.wrongType,
      );
      expect(
        decodeCellTypesFile(null).errors.single.kind,
        FormatErrorKind.wrongType,
      );
    });
  });

  group('across files', () {
    final cellTypes = decodeCellTypesFile(cellTypesJson()).file!;
    final appTexts = decodeAppTextsFile(appTextsJson()).file!;

    List<FormatError> across(
      Map<String, Object?> json, {
      CellTypesFile? c,
      AppTextsFile? t,
    }) => checkModelReferences(
      decodeModelFile(json, origin: ChecklistOrigin.shipped).file!.file,
      cellTypes: c ?? cellTypes,
      appTexts: t ?? appTexts,
    );

    test('a text of the application that does not exist', () {
      final errors = across(
        mutate(fullModelJson(), r'$.worksheets[0].shows[0]', 'app-texts.TX9'),
      );
      expect(errors.single.kind, FormatErrorKind.unknownReference);
      expect(errors.single.path, r'$.worksheets[0].shows[0]');
    });

    test('a definition or a part that does not exist', () {
      expect(
        across(
          mutate(
            fullModelJson(),
            r'$.worksheets[0].definition',
            'cell-types.WD7',
          ),
        ).single.path,
        r'$.worksheets[0].definition',
      );
      expect(
        across(
          mutate(
            fullModelJson(),
            r'$.worksheets[0].columns[0].part',
            'cell-types.WP9',
          ),
        ).single.path,
        r'$.worksheets[0].columns[0].part',
      );
    });

    test('a default duration that keeps going past a maximum default', () {
      final json = mutate(
        fullModelJson(),
        r'$.lists[0].sections[0].rows[6].durations[0]',
        {
          'default': true,
          'keepGoing': true,
          'for': 'negativeCheck',
          'sources': [
            {'kind': 'proposed'},
          ],
        },
      );
      final errors = across(json);
      expect(errors.single.kind, FormatErrorKind.maximumKeepsGoing);
      expect(
        errors.single.path,
        r'$.lists[0].sections[0].rows[6].durations[0].keepGoing',
      );
    });

    test('a default duration that the cell types file does not have', () {
      final c = decodeCellTypesFile(
        mutate(cellTypesJson(), r'$.generalRules', <Object?>[]),
      ).file!;
      final errors = across(fullModelJson(), c: c);
      expect(errors.map((e) => e.kind).toSet(), {
        FormatErrorKind.defaultWithoutRole,
      });
    });

    test('a worksheet definition that shows a text that does not exist', () {
      final t = decodeAppTextsFile(
        mutate(appTextsJson(), r'$.texts', <Object?>[]),
      ).file!;
      final errors = checkCellTypesReferences(cellTypes, appTexts: t);
      expect(errors.single.path, r'$.worksheetDefinitions[0].shows[0]');
    });
  });

  test('every kind of error has a malformed file', () {
    final seen = {
      for (final c in cases) c.kind,
      FormatErrorKind.notJson,
      FormatErrorKind.tooLarge,
      FormatErrorKind.duplicateKey,
      // The two notices, tested in format_decoder_test.dart.
      FormatErrorKind.ignoredSheet,
      FormatErrorKind.ignoredSources,
    };
    expect(FormatErrorKind.values.toSet().difference(seen), isEmpty);
  });
}
