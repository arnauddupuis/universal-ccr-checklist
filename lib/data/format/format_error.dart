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

/// The errors of the decoder of the checklist file format.
///
/// Pure Dart: no Flutter import.
library;

/// Why a file, or one of its parts, was refused.
///
/// Each kind has one message, given with the details of the place in
/// [FormatError.message]. The interface translates the kind later.
enum FormatErrorKind {
  /// The text is longer than the caller accepts.
  tooLarge,

  /// The text nests objects and lists deeper than the format ever does.
  tooDeep,

  /// The text is not JSON.
  notJson,

  /// An object holds the same key twice.
  duplicateKey,

  /// The file does not say that it is a file of this format.
  notThisFormat,

  /// The file is of another version of the format.
  unsupportedVersion,

  /// The file is of another kind than the one asked for.
  wrongFileKind,

  /// A key that the object does not have.
  unknownKey,

  /// A required key is absent.
  missingKey,

  /// A value of the wrong JSON type.
  wrongType,

  /// A word that is not one of the words allowed here.
  notAllowedWord,

  /// A number of the domain that is not an exact decimal string.
  notExactDecimal,

  /// A whole number that is out of its range.
  outOfRange,

  /// An identifier that does not have its form.
  badIdentifier,

  /// A name of a sheet, a fingerprint, a date or a placeholder name that
  /// does not have its form.
  badForm,

  /// A worksheet column that no row fills.
  notFilled,

  /// An identifier given to two things.
  duplicateIdentifier,

  /// A reference to something that does not exist.
  unknownReference,

  /// A text that is empty, or without the entry of the default language.
  badText,

  /// A text in an unknown language.
  unknownLanguage,

  /// The placeholders of a text are not those its rules ask for.
  badPlaceholder,

  /// A key that this kind of row, value, list or file does not allow.
  notAllowedHere,

  /// A list that holds too few or too many elements.
  wrongCount,

  /// An undecided value in a file that is not a draft.
  undecidedOutsideDraft,

  /// A maximum duration that offers "keep going".
  maximumKeepsGoing,

  /// A limit or rule in another unit than what it judges.
  unitMismatch,

  /// A default duration on a row without the role it is the default of.
  defaultWithoutRole,

  /// A pre-breathe whose tick is mandatory.
  mandatoryPreBreathe,

  /// A duration or a divisor that is zero.
  zeroNumber,

  /// A key without the sources a shipped file must give.
  missingSource,

  /// Not an error: the sheet of a file that is not shipped was read and not
  /// kept. Given in [FormatResult.notices].
  ignoredSheet,

  /// Not an error: the sources of the limits, rules, durations and formulas
  /// of an imported file were read and not kept. Given in
  /// [FormatResult.notices].
  ignoredSources,
}

/// One message of the decoder: each place that refuses a file, or gives a
/// notice, gives one of these, so that a test can prove that every message
/// has a malformed file that produces it. Each has its [kind].
enum FormatMessage {
  /// The text is longer than the caller accepts.
  tooLarge(FormatErrorKind.tooLarge),

  /// The text starts with a byte order mark.
  byteOrderMark(FormatErrorKind.notJson),

  /// The text nests deeper than maxFormatDepth.
  tooDeep(FormatErrorKind.tooDeep),

  /// The text is not JSON.
  notJson(FormatErrorKind.notJson),

  /// An object holds the same key twice.
  duplicateKey(FormatErrorKind.duplicateKey),

  /// The file is not a JSON object.
  fileNotObject(FormatErrorKind.wrongType),

  /// The key "format" is not the name of this format.
  notThisFormat(FormatErrorKind.notThisFormat),

  /// The file is of another version of the format.
  unsupportedVersion(FormatErrorKind.unsupportedVersion),

  /// The file is of another kind than the one asked for.
  wrongFileKind(FormatErrorKind.wrongFileKind),

  /// The default language is not a language of the application.
  badDefaultLanguage(FormatErrorKind.notAllowedWord),

  /// A shipped file does not name its sheet.
  sheetMissing(FormatErrorKind.missingKey),

  /// The name of the sheet does not have its form.
  sheetFileForm(FormatErrorKind.badForm),

  /// A draft sheet has a fingerprint or a date of validation.
  draftWithSeal(FormatErrorKind.notAllowedHere),

  /// A sealed sheet lacks its fingerprint or its date.
  sealWithoutFingerprint(FormatErrorKind.missingKey),

  /// A fingerprint does not have its form.
  fingerprintForm(FormatErrorKind.badForm),

  /// A date does not have the form YYYY-MM-DD.
  dateForm(FormatErrorKind.badForm),

  /// A date is not a day of the calendar.
  notCalendarDate(FormatErrorKind.badForm),

  /// A value is not an object.
  mustBeObject(FormatErrorKind.wrongType),

  /// A key that the object does not have.
  unknownKey(FormatErrorKind.unknownKey),

  /// A required key of an object is absent.
  missingKey(FormatErrorKind.missingKey),

  /// An undecided value in a file that is not a draft.
  undecidedOutsideDraft(FormatErrorKind.undecidedOutsideDraft),

  /// Open questions named in a file that is not a draft.
  questionsOutsideDraft(FormatErrorKind.undecidedOutsideDraft),

  /// An open question named twice in one place.
  questionTwice(FormatErrorKind.wrongCount),

  /// An undecided marker that names no question of the file.
  notAQuestion(FormatErrorKind.badIdentifier),

  /// A value is not a string.
  mustBeString(FormatErrorKind.wrongType),

  /// A text holds a control character.
  controlCharacter(FormatErrorKind.badText),

  /// A text holds half of a character.
  loneSurrogate(FormatErrorKind.badText),

  /// A text holds a character that overrides its direction.
  directionOverride(FormatErrorKind.badText),

  /// A text shows nothing.
  emptyText(FormatErrorKind.badText),

  /// A value is not true or false.
  mustBeBoolean(FormatErrorKind.wrongType),

  /// A count is not a whole number.
  mustBeWhole(FormatErrorKind.wrongType),

  /// A count is below its minimum.
  belowMinimum(FormatErrorKind.outOfRange),

  /// A word that is not one of the words allowed here.
  wordNotAllowed(FormatErrorKind.notAllowedWord),

  /// A number of the domain written as a JSON number.
  decimalAsNumber(FormatErrorKind.notExactDecimal),

  /// A number of the domain that is not a string.
  decimalNotString(FormatErrorKind.wrongType),

  /// A decimal string longer than maxDecimalCharacters.
  decimalTooLong(FormatErrorKind.notExactDecimal),

  /// A decimal string that does not follow the grammar.
  decimalGrammar(FormatErrorKind.notExactDecimal),

  /// A decimal whose digits do not fit a 64-bit integer.
  decimalTooLarge(FormatErrorKind.notExactDecimal),

  /// An identifier that does not have the form of its place.
  badIdentifier(FormatErrorKind.badIdentifier),

  /// An identifier given to two things.
  identifierTwice(FormatErrorKind.duplicateIdentifier),

  /// A value is not a list.
  mustBeList(FormatErrorKind.wrongType),

  /// A list that must hold one element or more is empty.
  emptyList(FormatErrorKind.wrongCount),

  /// A list holds fewer elements than its minimum.
  tooFewElements(FormatErrorKind.wrongCount),

  /// A text is not an object of languages.
  mustBeText(FormatErrorKind.wrongType),

  /// A text in a language that is not one of the application.
  unknownLanguage(FormatErrorKind.unknownLanguage),

  /// A text without the entry of the default language.
  textWithoutDefaultLanguage(FormatErrorKind.badText),

  /// A shipped file gives no source where one is required.
  missingSource(FormatErrorKind.missingSource),

  /// A hardware condition of another form.
  hardwareWrongType(FormatErrorKind.wrongType),

  /// A limit is not an object.
  limitNotObject(FormatErrorKind.wrongType),

  /// A printed limit where none is read.
  printedNotAllowed(FormatErrorKind.notAllowedHere),

  /// A hardware condition on a limit that may not have one.
  limitHardwareNotAllowed(FormatErrorKind.notAllowedHere),

  /// A limit "none" where it is not allowed.
  noneNotAllowed(FormatErrorKind.notAllowedHere),

  /// The key "none" is not true.
  noneNotTrue(FormatErrorKind.wrongType),

  /// A limit that names a part outside a level of linearity.
  partLimitNotAllowed(FormatErrorKind.notAllowedHere),

  /// A bound or a tolerance where only none or undecided is allowed.
  numberLimitNotAllowed(FormatErrorKind.notAllowedHere),

  /// A rule is not an object.
  ruleNotObject(FormatErrorKind.wrongType),

  /// A duration is not an object.
  durationNotObject(FormatErrorKind.wrongType),

  /// The key "default" is not true.
  defaultNotTrue(FormatErrorKind.wrongType),

  /// A duration of zero.
  zeroDuration(FormatErrorKind.zeroNumber),

  /// A maximum duration that offers "keep going".
  maximumKeepsGoing(FormatErrorKind.maximumKeepsGoing),

  /// A part without "filled".
  partWithoutFilled(FormatErrorKind.missingKey),

  /// A printed part with what only a filled part has.
  printedPartKeys(FormatErrorKind.notAllowedHere),

  /// A printed part without its content.
  printedPartWithoutContent(FormatErrorKind.missingKey),

  /// A content on a part that is not printed.
  contentNotPrinted(FormatErrorKind.notAllowedHere),

  /// A part that is not printed without "holds".
  partWithoutHolds(FormatErrorKind.missingKey),

  /// A part filled by the diver with a formula or "shown".
  diverPartComputed(FormatErrorKind.notAllowedHere),

  /// A part filled by the application without its formula or "shown".
  computedPartWithoutFormula(FormatErrorKind.missingKey),

  /// A part filled by the diver without "required".
  diverPartWithoutRequired(FormatErrorKind.missingKey),

  /// "required" or "maxDecimals" on a part the diver does not fill.
  requiredNotDiver(FormatErrorKind.notAllowedHere),

  /// A formula that divides by zero.
  zeroDivisor(FormatErrorKind.zeroNumber),

  /// A limit of a part in another unit than the part.
  partLimitUnit(FormatErrorKind.unitMismatch),

  /// A limit in a unit on a part without unit.
  partLimitUnitNone(FormatErrorKind.unitMismatch),

  /// A model identifier that does not have its form.
  modelIdForm(FormatErrorKind.badForm),

  /// A model identifier that is the identifier of another file.
  modelIdReserved(FormatErrorKind.badIdentifier),

  /// No number of cells allowed.
  cellsAllowedEmpty(FormatErrorKind.wrongCount),

  /// A number of cells given twice.
  cellsAllowedTwice(FormatErrorKind.wrongCount),

  /// A default number of cells that is not allowed.
  cellsByDefaultNotAllowed(FormatErrorKind.unknownReference),

  /// A source key that does not have its form.
  sourceKeyForm(FormatErrorKind.badIdentifier),

  /// The reserved source key GENERAL.
  sourceKeyReserved(FormatErrorKind.badIdentifier),

  /// A source key given twice.
  sourceKeyTwice(FormatErrorKind.duplicateIdentifier),

  /// Rules on a worksheet that is not a printed table.
  rulesNotPrintedTable(FormatErrorKind.notAllowedHere),

  /// A column of a worksheet with a definition with keys of its own.
  ownKeysWithDefinition(FormatErrorKind.notAllowedHere),

  /// A column of a worksheet with a definition without its part.
  columnWithoutPart(FormatErrorKind.missingKey),

  /// A column of a printed table with a part.
  partOnPrintedTable(FormatErrorKind.notAllowedHere),

  /// "shownAfter" on a checklist.
  shownAfterOnChecklist(FormatErrorKind.notAllowedHere),

  /// A reminder list without "shownAfter".
  reminderWithoutShownAfter(FormatErrorKind.missingKey),

  /// A row that is not a header in "headers".
  notHeaderInHeaders(FormatErrorKind.notAllowedHere),

  /// A header row in a section.
  headerInSection(FormatErrorKind.notAllowedHere),

  /// A step, worksheet or header row in a reminder list.
  kindInReminderList(FormatErrorKind.notAllowedHere),

  /// A step whose tick is "none".
  stepTickNone(FormatErrorKind.notAllowedWord),

  /// A key of a tick on a sub-step without a tick.
  tickKeyOnSubStepWithoutTick(FormatErrorKind.notAllowedHere),

  /// A row with a tick without "values" or "hardware".
  tickRowWithoutValuesOrHardware(FormatErrorKind.missingKey),

  /// A role written twice.
  roleTwice(FormatErrorKind.wrongCount),

  /// A pre-breathe whose tick is mandatory.
  mandatoryPreBreathe(FormatErrorKind.mandatoryPreBreathe),

  /// A limit without value on a row with values, without its printed words.
  limitWithoutValueNeedsPrinted(FormatErrorKind.missingKey),

  /// A key that the kind of the row does not allow.
  keyNotForKind(FormatErrorKind.notAllowedHere),

  /// A key of a tick in a reminder list.
  tickKeyInReminderList(FormatErrorKind.notAllowedHere),

  /// A step without its tick.
  stepWithoutTick(FormatErrorKind.missingKey),

  /// A sub-step without its parent.
  subStepWithoutParent(FormatErrorKind.missingKey),

  /// A header row without its field.
  headerWithoutField(FormatErrorKind.missingKey),

  /// A worksheet row without its worksheet.
  worksheetRowWithoutWorksheet(FormatErrorKind.missingKey),

  /// A row without its text.
  rowWithoutText(FormatErrorKind.missingKey),

  /// Values on a header row whose field is not "other".
  headerValueNotOther(FormatErrorKind.notAllowedHere),

  /// A header row of field "other" without "values".
  headerOtherWithoutValue(FormatErrorKind.wrongCount),

  /// A header row of field "other" with another number of values than one.
  headerOtherOneValue(FormatErrorKind.wrongCount),

  /// A duration for a role the row does not have.
  durationForUnknownRole(FormatErrorKind.unknownReference),

  /// A default duration on a row without its role.
  defaultWithoutRole(FormatErrorKind.defaultWithoutRole),

  /// A row with one duration that says which role it is for.
  oneDurationWithFor(FormatErrorKind.notAllowedHere),

  /// Several durations without a different role each.
  severalDurationsFor(FormatErrorKind.wrongCount),

  /// A value of type battery without its battery.
  batteryValueWithoutBattery(FormatErrorKind.missingKey),

  /// A battery on a value of another type.
  batteryOnOtherType(FormatErrorKind.notAllowedHere),

  /// A label on the value of a header row.
  labelOnHeaderValue(FormatErrorKind.notAllowedHere),

  /// Limits on the value of a header row.
  limitsOnHeaderValue(FormatErrorKind.notAllowedHere),

  /// A value without its label.
  valueWithoutLabel(FormatErrorKind.missingKey),

  /// Options on a value that is not a choice.
  optionsNotChoice(FormatErrorKind.notAllowedHere),

  /// A choice with fewer than two options.
  choiceFewOptions(FormatErrorKind.wrongCount),

  /// "maxDecimals" on a value that is not a number.
  maxDecimalsNotNumber(FormatErrorKind.notAllowedHere),

  /// A limit in another unit than its value.
  limitUnit(FormatErrorKind.unitMismatch),

  /// A limit in a unit on a value without unit.
  limitUnitNone(FormatErrorKind.unitMismatch),

  /// A unit that the type of the value does not allow.
  typeUnit(FormatErrorKind.unitMismatch),

  /// Millivolts of the cells that are not one value per cell.
  millivoltsNotPerCell(FormatErrorKind.notAllowedHere),

  /// A value per cell of a type that never is.
  neverPerCell(FormatErrorKind.notAllowedHere),

  /// The age of the cells from their installation that is not one value
  /// per cell.
  cellAgeNotPerCell(FormatErrorKind.notAllowedHere),

  /// A value that the application fills, required or with "required"
  /// undecided.
  computedValueRequired(FormatErrorKind.notAllowedHere),

  /// "unitBySetting" on a value that is not a number.
  unitBySettingNotNumber(FormatErrorKind.notAllowedHere),

  /// "unitBySetting" on a value that has a unit, or whose unit is
  /// undecided.
  unitBySettingWithUnit(FormatErrorKind.unitMismatch),

  /// An option whose identifier is not that of its value and a letter.
  optionIdForm(FormatErrorKind.badIdentifier),

  /// "madeFrom" names no source.
  madeFromMissing(FormatErrorKind.unknownReference),

  /// "shownAfter" names no list.
  shownAfterMissing(FormatErrorKind.unknownReference),

  /// "shownAfter" names a reminder.
  shownAfterReminder(FormatErrorKind.unknownReference),

  /// A parent that is not a row before in the section.
  parentNotBefore(FormatErrorKind.unknownReference),

  /// A formula that names no column of its worksheet.
  formulaColumnMissing(FormatErrorKind.unknownReference),

  /// A rule of a worksheet that names no column of it.
  ruleColumnMissing(FormatErrorKind.unknownReference),

  /// A hardware condition that names no option.
  hardwareOptionMissing(FormatErrorKind.unknownReference),

  /// A sub-step under a step without "tick".
  subStepTickMissing(FormatErrorKind.missingKey),

  /// A tick on a sub-step that is not under a step.
  tickNotUnderStep(FormatErrorKind.notAllowedHere),

  /// A battery that the model does not have.
  batteryMissing(FormatErrorKind.unknownReference),

  /// Two fills of one worksheet on one row.
  fillsTwice(FormatErrorKind.duplicateIdentifier),

  /// A fill of a worksheet that does not exist.
  fillWorksheetMissing(FormatErrorKind.unknownReference),

  /// A fill of a column of another worksheet.
  fillColumnMissing(FormatErrorKind.unknownReference),

  /// A worksheet row that names no worksheet.
  worksheetRowMissing(FormatErrorKind.unknownReference),

  /// A rule of a row that names no value.
  ruleValueMissing(FormatErrorKind.unknownReference),

  /// A rule not on the row of its first value.
  ruleFirstNotOnRow(FormatErrorKind.unknownReference),

  /// A language whose placeholders are not those of the default language.
  placeholdersDiffer(FormatErrorKind.badPlaceholder),

  /// A language with placeholders where the default language has none.
  placeholdersDifferNone(FormatErrorKind.badPlaceholder),

  /// A placeholder that is not a value or a column.
  placeholderForm(FormatErrorKind.badPlaceholder),

  /// A placeholder of a cell past the cells of the model.
  placeholderCellBeyond(FormatErrorKind.badPlaceholder),

  /// A placeholder of a column that the row does not fill.
  placeholderColumnNotFilled(FormatErrorKind.badPlaceholder),

  /// A placeholder of no value of the row.
  placeholderNoValue(FormatErrorKind.badPlaceholder),

  /// A placeholder of no value of the sub-step or of the rows above it.
  placeholderNoValueAbove(FormatErrorKind.badPlaceholder),

  /// A placeholder of a value per cell without its cell.
  placeholderWithoutCell(FormatErrorKind.badPlaceholder),

  /// A placeholder of a cell of a value that is not per cell.
  placeholderCellOfOneValue(FormatErrorKind.badPlaceholder),

  /// A worksheet column that no row fills.
  columnNotFilled(FormatErrorKind.notFilled),

  /// The placeholders of an application text are not an object.
  placeholdersNotObject(FormatErrorKind.wrongType),

  /// A placeholder name that does not have its form.
  placeholderNameForm(FormatErrorKind.badForm),

  /// An application text whose placeholders are not those declared.
  appTextPlaceholders(FormatErrorKind.badPlaceholder),

  /// An application text with placeholders where none is declared.
  appTextPlaceholdersNone(FormatErrorKind.badPlaceholder),

  /// A level of linearity with a limit of its own.
  linearityOwnLimit(FormatErrorKind.notAllowedHere),

  /// A level whose unit is not one of its quantity.
  levelUnit(FormatErrorKind.unitMismatch),

  /// A formula that names no part of its definition.
  formulaPartMissing(FormatErrorKind.unknownReference),

  /// A default duration without its kind.
  defaultRuleWithoutKind(FormatErrorKind.missingKey),

  /// A kind on a general rule that is no default duration.
  kindNotDefaultRule(FormatErrorKind.notAllowedHere),

  /// A default duration that is not a number in s or min.
  defaultRuleUnit(FormatErrorKind.unitMismatch),

  /// A level of a cell type that does not exist.
  levelCellTypeMissing(FormatErrorKind.unknownReference),

  /// A level that names no part with a limit.
  levelPartMissing(FormatErrorKind.unknownReference),

  /// Two default durations for one role.
  defaultRuleTwice(FormatErrorKind.duplicateIdentifier),

  /// A model names an application text that does not exist.
  textMissingAcross(FormatErrorKind.unknownReference),

  /// A model names a worksheet definition that does not exist.
  definitionMissingAcross(FormatErrorKind.unknownReference),

  /// A model names a part that its definition does not have.
  partMissingAcross(FormatErrorKind.unknownReference),

  /// Limits on a column whose part is not known to be filled by the diver.
  columnLimitNotDiverAcross(FormatErrorKind.notAllowedHere),

  /// A limit of a column in another unit than the part the column shows.
  columnLimitUnitAcross(FormatErrorKind.unitMismatch),

  /// A default duration that the cell types file does not have.
  defaultMissingAcross(FormatErrorKind.defaultWithoutRole),

  /// A default duration that keeps going past a maximum default.
  defaultKeepsGoingAcross(FormatErrorKind.maximumKeepsGoing),

  /// A worksheet definition names an application text that does not exist.
  definitionTextMissingAcross(FormatErrorKind.unknownReference),

  /// Not an error: the sheet of a file that is not shipped was not kept.
  ignoredSheet(FormatErrorKind.ignoredSheet),

  /// Not an error: the sources of an imported file were not kept.
  ignoredSources(FormatErrorKind.ignoredSources);

  const FormatMessage(this.kind);

  /// The kind of error of this message.
  final FormatErrorKind kind;
}

/// One error of a file: where it is and what is wrong.
final class FormatError {
  /// The error [id] at [path], explained by [message].
  const FormatError(this.path, this.id, this.message);

  /// The place in the file, from `$` (the whole file), for example
  /// `$.lists[0].sections[1].rows[3].values[0].unit`.
  final String path;

  /// Which message of the decoder this is.
  final FormatMessage id;

  /// The kind of error.
  FormatErrorKind get kind => id.kind;

  /// What is wrong, in words a person who writes a checklist file can act
  /// on.
  final String message;

  @override
  bool operator ==(Object other) =>
      other is FormatError &&
      other.path == path &&
      other.id == id &&
      other.message == message;

  @override
  int get hashCode => Object.hash(path, id, message);

  @override
  String toString() => '$path: $message (${kind.name})';
}

/// The outcome of decoding a file: the file, or the errors, never both.
final class FormatResult<T> {
  /// A file that was accepted, with the [notices] of what was ignored.
  const FormatResult.accepted(T this.file, {this.notices = const []})
    : errors = const [];

  /// A file that was refused, with every error found.
  const FormatResult.refused(this.errors) : file = null, notices = const [];

  /// The file, or null when it was refused.
  final T? file;

  /// The errors; empty when the file was accepted.
  final List<FormatError> errors;

  /// What the decoder read and did not keep, for example the sheet of a
  /// file that is not shipped.
  final List<FormatError> notices;

  /// Whether the file was accepted.
  bool get isAccepted => file != null;
}
