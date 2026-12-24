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

/// The immutable model of the three files of the checklist file format: a
/// model file (a rebreather model and its lists), the cell types file and the
/// application texts file.
///
/// The format is specified in docs/step-7/checklist-format.md, key by key.
/// Each class here is one object of that specification. Nothing in this file
/// is a domain value: every limit, duration and text comes from a file.
///
/// Pure Dart: no Flutter import.
library;

import '../../core/numbers/exact_decimal.dart';
import 'format_values.dart';

// ------------------------------------------------------------------ enums

/// An enum whose values are written in a file as [wire].
abstract interface class WireEnum {
  /// The word written in a file.
  String get wire;
}

/// The value of [values] whose [WireEnum.wire] is [wire], or null.
T? enumByWire<T extends WireEnum>(List<T> values, String wire) {
  for (final value in values) {
    if (value.wire == wire) return value;
  }
  return null;
}

/// The three kinds of files of the format.
enum FileKind implements WireEnum {
  /// A rebreather model and its lists.
  model('model'),

  /// The cell types, their levels, the worksheet definitions, the general
  /// rules.
  cellTypes('cellTypes'),

  /// The texts the application writes itself.
  appTexts('appTexts');

  const FileKind(this.wire);
  @override
  final String wire;
}

/// Where a checklist comes from (plan, "Data model", Checklist definition:
/// "Origin (shipped, created, imported)"). It is never read from a file: the
/// caller of the decoder gives it. [wire] is the word the database stores.
enum ChecklistOrigin implements WireEnum {
  /// Installed with the application.
  shipped('shipped'),

  /// Made by the user in the application.
  created('created'),

  /// Read from a file the user imported.
  imported('imported');

  const ChecklistOrigin(this.wire);
  @override
  final String wire;
}

/// The state of the content sheet a file was generated from, as the file
/// writes it.
enum SheetState implements WireEnum {
  /// Not sealed: the file is a draft.
  draft('draft'),

  /// Sealed by Arnaud's validation.
  sealed('sealed');

  const SheetState(this.wire);
  @override
  final String wire;
}

/// The state of the sheet behind a loaded file: one of three cases, never a
/// boolean. Only [sealed] may ever count as validated by Arnaud. What the
/// application shows for each case is not decided by the format.
enum SheetStatus implements WireEnum {
  /// Generated from a sheet that Arnaud sealed.
  sealed('sealed'),

  /// Generated from a sheet that is not sealed.
  draft('draft'),

  /// Not generated from a sheet: a checklist created or imported by the user.
  none('none');

  const SheetStatus(this.wire);
  @override
  final String wire;
}

/// The kind of a list (docs/content/FORMAT.md, "Lists").
enum ListKind implements WireEnum {
  /// A checklist that is run.
  checklist('checklist'),

  /// A list shown as text only.
  reminder('reminder');

  const ListKind(this.wire);
  @override
  final String wire;
}

/// The kind of a row (docs/content/FORMAT.md, "Kinds of rows").
enum RowKind implements WireEnum {
  /// A step with a tick.
  step('step'),

  /// A line under a step, a reminder or another sub-step.
  subStep('subStep'),

  /// Text that is not a step.
  note('note'),

  /// A step shown without a tick.
  reminder('reminder'),

  /// A field of the top of the form.
  header('header'),

  /// The place where a whole worksheet is shown.
  worksheet('worksheet');

  const RowKind(this.wire);
  @override
  final String wire;
}

/// The field of a header row.
enum HeaderField implements WireEnum {
  /// The diver's name.
  diver('diver'),

  /// The date of the run.
  date('date'),

  /// The dive location.
  location('location'),

  /// The dive buddy.
  buddy('buddy'),

  /// Another field, with one value.
  other('other');

  const HeaderField(this.wire);
  @override
  final String wire;
}

/// How the tick of a row behaves (docs/content/FORMAT.md, "Step and role",
/// "Sub-steps").
enum Tick implements WireEnum {
  /// The step must be answered before the checklist is completed.
  mandatory('mandatory'),

  /// The step may be left unanswered.
  optional('optional'),

  /// A sub-step without a tick of its own.
  none('none');

  const Tick(this.wire);
  @override
  final String wire;
}

/// A role that REQUIREMENTS.md gives a behaviour of its own.
enum StepRole implements WireEnum {
  /// The negative check.
  negativeCheck('negativeCheck'),

  /// The positive check.
  positiveCheck('positiveCheck'),

  /// The pre-breathe.
  preBreathe('preBreathe');

  const StepRole(this.wire);
  @override
  final String wire;
}

/// The type of a value (docs/content/FORMAT.md, "Values and their limits").
enum ValueType implements WireEnum {
  /// A number with a unit.
  number('number'),

  /// A choice among options.
  choice('choice'),

  /// A free text.
  text('text'),

  /// A date.
  date('date'),

  /// The millivolts of each cell in air.
  cellMillivoltsInAir('cellMillivoltsInAir'),

  /// The millivolts of each cell in oxygen.
  cellMillivoltsInOxygen('cellMillivoltsInOxygen'),

  /// A value of one battery of the unit.
  battery('battery'),

  /// A duration typed in hours and minutes, with no unit of its own
  /// (decision D47). Not a number judged by limits.
  hoursAndMinutes('hoursAndMinutes'),

  /// The age of each cell from its installation date, in months or years:
  /// shown by the application, never typed, one value per cell, never
  /// required (decision D47). Not a number judged by limits: the
  /// age levels of the cell types judge the age of a cell.
  cellAgeFromInstallation('cellAgeFromInstallation');

  const ValueType(this.wire);
  @override
  final String wire;

  /// Whether a value of this type is a number, judged by limits.
  bool get isNumeric =>
      this == number ||
      this == cellMillivoltsInAir ||
      this == cellMillivoltsInOxygen ||
      this == battery;
}

/// What a typed number measures when its unit follows the Metric or
/// Imperial setting of the application, in place of a unit of
/// [FormatUnit] (decision D47): the value then has no unit of its
/// own. Which unit each setting shows is the application's, not the file's.
enum UnitBySetting implements WireEnum {
  /// A depth (REQUIREMENTS.md, line 37, "Units": "In the first version
  /// every pressure is typed and shown in bar, also in Imperial: the
  /// Imperial setting only changes depths to feet and weights to pounds
  /// (lb).").
  depth('depth'),

  /// A weight (REQUIREMENTS.md, line 37, "Units": "In the first version
  /// every pressure is typed and shown in bar, also in Imperial: the
  /// Imperial setting only changes depths to feet and weights to pounds
  /// (lb).").
  weight('weight');

  const UnitBySetting(this.wire);
  @override
  final String wire;
}

/// The closed list of units (docs/content/FORMAT.md, "Values and their
/// limits").
enum FormatUnit implements WireEnum {
  /// Millivolts.
  millivolts('mV'),

  /// Volts.
  volts('V'),

  /// Bar.
  bar('bar'),

  /// Percent.
  percent('%'),

  /// Seconds.
  seconds('s'),

  /// Minutes.
  minutes('min'),

  /// Hours.
  hours('h'),

  /// Months.
  months('months'),

  /// Years.
  years('years');

  const FormatUnit(this.wire);
  @override
  final String wire;
}

/// The three warning levels of REQUIREMENTS.md ("there are three levels,
/// info (in blue for example), warning (in orange) and critical warning (in
/// red)").
enum WarningLevel implements WireEnum {
  /// Info.
  info('info'),

  /// Warning.
  warning('warning'),

  /// Critical warning.
  critical('critical');

  const WarningLevel(this.wire);
  @override
  final String wire;
}

/// The side of a bound that raises the level.
enum LimitSide implements WireEnum {
  /// Values below the number raise the level.
  low('low'),

  /// Values above the number raise the level.
  high('high');

  const LimitSide(this.wire);
  @override
  final String wire;
}

/// Where a limit, a rule or a duration comes from (the origins of
/// docs/content/FORMAT.md, "Origins").
enum SourceKind implements WireEnum {
  /// Printed in a source document.
  printed('printed'),

  /// A sentence of a manufacturer's manual.
  manual('manual'),

  /// A sentence of REQUIREMENTS.md.
  requirements('requirements'),

  /// An answer of Arnaud.
  arnaud('arnaud'),

  /// A proposal that Arnaud accepted or not, on the sheet.
  proposed('proposed'),

  /// Written or changed by the user, whatever the origin of the checklist.
  user('user');

  const SourceKind(this.wire);
  @override
  final String wire;
}

/// Whether a duration is a minimum or a maximum.
enum DurationKind implements WireEnum {
  /// The test lasts at least this long.
  minimum('minimum'),

  /// The timer stops at this value.
  maximum('maximum');

  const DurationKind(this.wire);
  @override
  final String wire;
}

/// The units of a duration.
enum DurationUnit implements WireEnum {
  /// Seconds.
  seconds('s'),

  /// Minutes.
  minutes('min');

  const DurationUnit(this.wire);
  @override
  final String wire;
}

/// Who fills a part of a worksheet.
enum FilledBy implements WireEnum {
  /// The diver types it.
  diver('diver'),

  /// The application computes it.
  application('application'),

  /// The form prints it already filled.
  printed('printed');

  const FilledBy(this.wire);
  @override
  final String wire;
}

/// What a part of a worksheet holds: a type of value, or the linearity.
enum PartType implements WireEnum {
  /// A number.
  number('number'),

  /// A text.
  text('text'),

  /// A date.
  date('date'),

  /// The millivolts of a cell in air.
  cellMillivoltsInAir('cellMillivoltsInAir'),

  /// The millivolts of a cell in oxygen.
  cellMillivoltsInOxygen('cellMillivoltsInOxygen'),

  /// The linearity, a quotient shown as a percentage.
  linearity('linearity');

  const PartType(this.wire);
  @override
  final String wire;
}

/// How a computed value is shown.
enum Rounding implements WireEnum {
  /// Cut, never rounded.
  cut('cut'),

  /// Rounded.
  rounded('rounded');

  const Rounding(this.wire);
  @override
  final String wire;
}

/// The kind of a cell type.
enum CellKind implements WireEnum {
  /// A galvanic cell.
  galvanic('galvanic'),

  /// A solid state sensor.
  solidState('solidState');

  const CellKind(this.wire);
  @override
  final String wire;
}

/// What a level of a cell type judges (docs/content/FORMAT.md, "Cell types
/// and levels").
enum Quantity implements WireEnum {
  /// The age counted from the installation.
  ageFromInstallation('ageFromInstallation'),

  /// The age counted from the manufacture.
  ageFromManufacture('ageFromManufacture'),

  /// The millivolts in air.
  millivoltsInAir('millivoltsInAir'),

  /// The millivolts in oxygen.
  millivoltsInOxygen('millivoltsInOxygen'),

  /// The linearity.
  linearity('linearity');

  const Quantity(this.wire);
  @override
  final String wire;

  /// The units a limit of this quantity may have.
  List<FormatUnit> get units => switch (this) {
    ageFromInstallation ||
    ageFromManufacture => const [FormatUnit.months, FormatUnit.years],
    millivoltsInAir || millivoltsInOxygen => const [FormatUnit.millivolts],
    linearity => const [FormatUnit.percent],
  };
}

// ------------------------------------------------------------- the files

/// The link between a file and the content sheet it was generated from.
final class SheetLink extends FormatValue {
  /// A link to [file] in [state]; [fingerprint] and [validatedOn] exactly
  /// when sealed.
  ///
  /// Throws an [ArgumentError] when a sealed link lacks one of them or a
  /// draft link has one: the encoder could not write it back.
  SheetLink({
    required this.file,
    required this.state,
    this.fingerprint,
    this.validatedOn,
  }) {
    final sealed = state == SheetState.sealed;
    if (sealed != (fingerprint != null) || sealed != (validatedOn != null)) {
      throw ArgumentError(
        'a sheet has a fingerprint and a date of validation exactly when it '
        'is sealed',
      );
    }
  }

  /// The name of the sheet in docs/content, for example `sidewinder.md`.
  final String file;

  /// Draft or sealed.
  final SheetState state;

  /// `sha256:` and the 64 hexadecimal digits of the seal, when sealed.
  final String? fingerprint;

  /// The date of the validation, YYYY-MM-DD, when sealed.
  final String? validatedOn;

  @override
  List<Object?> get props => [file, state, fingerprint, validatedOn];
}

/// What every file holds.
sealed class FormatFile extends FormatValue {
  /// Throws an [ArgumentError] when [defaultLanguage] is not one of
  /// [formatLanguages], or when a text of the file has no entry in it: the
  /// decoder refuses both, so the encoder must never write them. The fields
  /// of the subclass are set before this body runs, so it sees every text.
  FormatFile({required this.defaultLanguage, this.sheet}) {
    if (!formatLanguages.contains(defaultLanguage)) {
      throw ArgumentError.value(
        defaultLanguage,
        'defaultLanguage',
        'not a language of the format',
      );
    }
    _checkTexts(props);
  }

  void _checkTexts(Object? value) {
    switch (value) {
      case LocalizedText(:final entries):
        if (!entries.containsKey(defaultLanguage)) {
          throw ArgumentError.value(
            entries.keys.join(', '),
            'text',
            'a text without the default language of its file',
          );
        }
      case FormatValue(:final props):
        props.forEach(_checkTexts);
      case Iterable<Object?>():
        value.forEach(_checkTexts);
      case Map<Object?, Object?>():
        value.values.forEach(_checkTexts);
    }
  }

  /// The language every text of the file holds.
  final String defaultLanguage;

  /// The sheet the file was generated from; null for a file that no sheet
  /// gave, and always null in a file that is not shipped.
  final SheetLink? sheet;

  /// The state of the sheet behind this file. Only [SheetStatus.sealed] may
  /// ever count as validated by Arnaud.
  SheetStatus get sheetStatus => switch (sheet?.state) {
    SheetState.sealed => SheetStatus.sealed,
    SheetState.draft => SheetStatus.draft,
    null => SheetStatus.none,
  };
}

/// A model file: a rebreather model, its sources, worksheets and lists.
final class ModelFile extends FormatFile {
  /// A model file.
  ModelFile({
    required super.defaultLanguage,
    super.sheet,
    required this.model,
    required List<SourceDocument> sources,
    required List<Worksheet> worksheets,
    required List<ChecklistList> lists,
  }) : sources = List.unmodifiable(sources),
       worksheets = List.unmodifiable(worksheets),
       lists = List.unmodifiable(lists);

  /// The model.
  final ModelHead model;

  /// The source documents the lists were made from.
  final List<SourceDocument> sources;

  /// The worksheets of the model.
  final List<Worksheet> worksheets;

  /// The lists, in the order the application shows them.
  final List<ChecklistList> lists;

  @override
  List<Object?> get props => [
    defaultLanguage,
    sheet,
    model,
    sources,
    worksheets,
    lists,
  ];
}

/// A model file as the application holds it: the file and the origin that
/// the caller gave.
final class LoadedModelFile extends FormatValue {
  /// [file], of [origin]; [droppedSheet] is the state of the sheet the file
  /// named and that was not kept, because the file is not shipped.
  ///
  /// Throws an [ArgumentError] when [file] holds a sheet and [origin] is not
  /// [ChecklistOrigin.shipped]: only a file read as shipped keeps its sheet,
  /// so nothing else can ever say [SheetStatus.sealed].
  LoadedModelFile(this.file, this.origin, {this.droppedSheet}) {
    if (origin != ChecklistOrigin.shipped && file.sheet != null) {
      throw ArgumentError.value(
        origin,
        'origin',
        'only a shipped file keeps its sheet',
      );
    }
  }

  /// The file.
  final ModelFile file;

  /// Where it comes from, given by the caller, never read from the file.
  final ChecklistOrigin origin;

  /// The state that the key "sheet" of a file that is not shipped gave, and
  /// that was not kept; null when the file named no sheet. A file the user
  /// imports that says "draft" keeps this mark, so that milestone M8 can
  /// decide what such an import shows.
  final SheetState? droppedSheet;

  /// The state of the sheet behind the file: [SheetStatus.none] for a file
  /// that is not shipped.
  SheetStatus get sheetStatus => file.sheetStatus;

  @override
  List<Object?> get props => [file, origin, droppedSheet];
}

/// [questions] as an unmodifiable list. Throws an [ArgumentError] when a
/// question is named twice: the decoder refuses it (`questionTwice`).
List<String> uniqueQuestions(List<String> questions) {
  if (questions.toSet().length != questions.length) {
    throw ArgumentError.value(
      questions.join(', '),
      'questions',
      'a question named twice',
    );
  }
  return List.unmodifiable(questions);
}

/// The model of a model file.
final class ModelHead extends FormatValue {
  /// A model.
  ModelHead({
    required this.id,
    required this.name,
    required Decided<List<int>> cellsAllowed,
    required this.cellsByDefault,
    required List<NamedThing> options,
    required List<NamedThing> batteries,
    List<String> questions = const [],
  }) : cellsAllowed = frozenList(cellsAllowed),
       options = List.unmodifiable(options),
       batteries = List.unmodifiable(batteries),
       questions = uniqueQuestions(questions);

  /// The permanent identifier, never shown to the diver.
  final String id;

  /// The name of the model.
  final Decided<LocalizedText> name;

  /// The numbers of cells a unit of this model may have.
  final Decided<List<int>> cellsAllowed;

  /// The number of cells of a new unit.
  final Decided<int> cellsByDefault;

  /// The hardware options a unit has or has not.
  final List<NamedThing> options;

  /// The batteries of a unit.
  final List<NamedThing> batteries;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [
    id,
    name,
    cellsAllowed,
    cellsByDefault,
    options,
    batteries,
    questions,
  ];
}

/// [d] with its list copied and made unmodifiable, so that a model never
/// shares a list with the code that built it.
Decided<List<T>> frozenList<T>(Decided<List<T>> d) =>
    d is Known<List<T>> ? Known<List<T>>(List<T>.unmodifiable(d.value)) : d;

/// A hardware option or a battery: an identifier and a name.
final class NamedThing extends FormatValue {
  /// [id], named [name].
  const NamedThing({required this.id, required this.name});

  /// The identifier.
  final String id;

  /// The name the diver reads.
  final Decided<LocalizedText> name;

  @override
  List<Object?> get props => [id, name];
}

/// A source document, as the "About" tab names it.
final class SourceDocument extends FormatValue {
  /// A source document.
  const SourceDocument({
    required this.key,
    required this.document,
    required this.revision,
  });

  /// The key, three capital letters or more.
  final String key;

  /// The name of the document.
  final Decided<LocalizedText> document;

  /// The revision; a known null means that the document prints none.
  final Decided<LocalizedText?> revision;

  @override
  List<Object?> get props => [key, document, revision];
}

/// A list of a model: a checklist or a reminder.
final class ChecklistList extends FormatValue {
  /// A list.
  ChecklistList({
    required this.id,
    required this.title,
    required this.kind,
    required this.version,
    required List<String> madeFrom,
    Decided<List<String>>? shownAfter,
    required List<ChecklistRow> headers,
    required List<Section> sections,
    List<String> questions = const [],
  }) : madeFrom = List.unmodifiable(madeFrom),
       shownAfter = shownAfter == null ? null : frozenList(shownAfter),
       headers = List.unmodifiable(headers),
       sections = List.unmodifiable(sections),
       questions = uniqueQuestions(questions);

  /// The identifier.
  final String id;

  /// The title.
  final Decided<LocalizedText> title;

  /// Checklist or reminder.
  final Decided<ListKind> kind;

  /// Our own version of the list, 1 or more.
  final int version;

  /// The keys of the source documents.
  final List<String> madeFrom;

  /// For a reminder list: the lists it follows.
  final Decided<List<String>>? shownAfter;

  /// The header rows.
  final List<ChecklistRow> headers;

  /// The sections, in order.
  final List<Section> sections;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [
    id,
    title,
    kind,
    version,
    madeFrom,
    shownAfter,
    headers,
    sections,
    questions,
  ];
}

/// A section of a list.
final class Section extends FormatValue {
  /// A section.
  Section({
    required this.id,
    required this.title,
    required List<ChecklistRow> rows,
    List<String> questions = const [],
  }) : rows = List.unmodifiable(rows),
       questions = uniqueQuestions(questions);

  /// The identifier.
  final String id;

  /// The title; a known null means no title.
  final Decided<LocalizedText?> title;

  /// The rows, in order.
  final List<ChecklistRow> rows;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [id, title, rows, questions];
}

/// The hardware a row, a value or a limit needs.
sealed class Hardware extends FormatValue {
  const Hardware();
}

/// For every unit.
final class AlwaysHardware extends Hardware {
  /// For every unit.
  const AlwaysHardware();

  @override
  List<Object?> get props => const [];
}

/// For the units that have, or do not have, an option.
final class OptionHardware extends Hardware {
  /// For the units that have [option] when [present], or lack it.
  const OptionHardware(this.option, {required this.present});

  /// The identifier of the option.
  final String option;

  /// True for "with the option", false for "without it".
  final bool present;

  @override
  List<Object?> get props => [option, present];
}

/// The columns of one worksheet that a row fills.
final class Fill extends FormatValue {
  /// [columns] of [worksheet].
  Fill({required this.worksheet, required List<String> columns})
    : columns = List.unmodifiable(columns);

  /// The identifier of the worksheet.
  final String worksheet;

  /// The identifiers of its columns.
  final List<String> columns;

  @override
  List<Object?> get props => [worksheet, columns];
}

/// A row of a list.
final class ChecklistRow extends FormatValue {
  /// A row. The keys that a kind does not allow are null or empty.
  ChecklistRow({
    required this.id,
    required this.kind,
    this.parent,
    required List<Decided<LocalizedText>> text,
    this.field,
    this.tick,
    List<Decided<StepRole>> roles = const [],
    Decided<List<RowValue>>? values,
    List<Limit> limitsWithoutValue = const [],
    List<AnswerRule> rules = const [],
    List<StepDuration> durations = const [],
    List<String> printedDurations = const [],
    this.hardware,
    List<Fill> fills = const [],
    this.worksheet,
    List<String> shows = const [],
    List<String> questions = const [],
  }) : text = List.unmodifiable(text),
       roles = List.unmodifiable(roles),
       values = values == null ? null : frozenList(values),
       limitsWithoutValue = List.unmodifiable(limitsWithoutValue),
       rules = List.unmodifiable(rules),
       durations = List.unmodifiable(durations),
       printedDurations = List.unmodifiable(printedDurations),
       fills = List.unmodifiable(fills),
       shows = List.unmodifiable(shows),
       questions = uniqueQuestions(questions);

  /// The identifier.
  final String id;

  /// The kind.
  final Decided<RowKind> kind;

  /// The row it is shown with or under.
  final String? parent;

  /// The text, one entry per printed cell; empty for a worksheet row.
  final List<Decided<LocalizedText>> text;

  /// The field of a header row.
  final HeaderField? field;

  /// The tick.
  final Decided<Tick>? tick;

  /// The roles.
  final List<Decided<StepRole>> roles;

  /// The values; null when the row has none, undecided when whether it has
  /// values is not decided.
  final Decided<List<RowValue>>? values;

  /// The decisions on printed limits that judge no typed number, and the
  /// undecided limit of a row without values.
  final List<Limit> limitsWithoutValue;

  /// The rules between two values.
  final List<AnswerRule> rules;

  /// The durations.
  final List<StepDuration> durations;

  /// The durations as the form prints them.
  final List<String> printedDurations;

  /// The hardware it needs; null when it follows its parent or is always.
  final Decided<Hardware>? hardware;

  /// The worksheet columns filled at this row.
  final List<Fill> fills;

  /// The worksheet a worksheet row shows.
  final String? worksheet;

  /// The application texts shown with the row.
  final List<String> shows;

  /// The open questions of the sheet that are not in a value, in a draft:
  /// whether the row exists, its place, how it stands for its source.
  final List<String> questions;

  @override
  List<Object?> get props => [
    id,
    kind,
    parent,
    text,
    field,
    tick,
    roles,
    values,
    limitsWithoutValue,
    rules,
    durations,
    printedDurations,
    hardware,
    fills,
    worksheet,
    shows,
    questions,
  ];
}

/// An option of a choice.
final class ChoiceOption extends FormatValue {
  /// An option.
  const ChoiceOption({required this.id, required this.text});

  /// The identifier, the value's and a letter: `sidewinder.V3.a`.
  final String id;

  /// What the diver reads.
  final Decided<LocalizedText> text;

  @override
  List<Object?> get props => [id, text];
}

/// A value the diver types or chooses.
final class RowValue extends FormatValue {
  /// A value.
  RowValue({
    required this.id,
    required this.type,
    this.battery,
    required this.unit,
    this.unitBySetting,
    required this.required,
    this.perCell = false,
    this.label,
    List<ChoiceOption> options = const [],
    this.maxDecimals,
    this.hardware,
    List<Limit> limits = const [],
  }) : options = List.unmodifiable(options),
       limits = List.unmodifiable(limits) {
    if (unitBySetting != null && unit != const Known<FormatUnit?>(null)) {
      throw ArgumentError(
        'a value whose unit follows the setting has no unit of its own',
      );
    }
  }

  /// The identifier.
  final String id;

  /// The type.
  final Decided<ValueType> type;

  /// The battery, for a value of type battery.
  final String? battery;

  /// The unit; a known null means none.
  final Decided<FormatUnit?> unit;

  /// What the number measures when its unit follows the Metric or Imperial
  /// setting; [unit] is then a known null. Null when the file gives none.
  final UnitBySetting? unitBySetting;

  /// Whether the value must be filled (REQUIREMENTS.md, "Mandatory").
  final Decided<bool> required;

  /// One value per cell of the unit.
  final bool perCell;

  /// The label beside the field; a known null means none; null on a header
  /// row, whose text is the label.
  final Decided<LocalizedText?>? label;

  /// The options of a choice.
  final List<ChoiceOption> options;

  /// The largest number of decimals the value accepts; null when the file
  /// gives none (decision D21: the application then applies its own rule).
  final int? maxDecimals;

  /// The hardware the value needs.
  final Decided<Hardware>? hardware;

  /// The limits of this checklist on the value.
  final List<Limit> limits;

  @override
  List<Object?> get props => [
    id,
    type,
    battery,
    unit,
    unitBySetting,
    required,
    perCell,
    label,
    options,
    maxDecimals,
    hardware,
    limits,
  ];
}

/// Where a limit, a rule or a duration comes from.
final class SourceRef extends FormatValue {
  /// A source of [kind], with an optional [reference].
  const SourceRef(this.kind, [this.reference]);

  /// The kind of source.
  final SourceKind kind;

  /// Free text: the address, quote or answer it stands for.
  final String? reference;

  @override
  List<Object?> get props => [kind, reference];
}

/// A limit: what raises a warning level on a value, a column, a part or a
/// level of a cell type.
sealed class Limit extends FormatValue {
  const Limit({this.printed, this.hardware, this.sources = const []});

  /// The printed words this limit decides, as the form prints them.
  final String? printed;

  /// The hardware the limit applies to.
  final Decided<Hardware>? hardware;

  /// Where it comes from.
  final List<SourceRef> sources;
}

/// A bound: the level is raised on one [side] of [number].
final class BoundLimit extends Limit {
  /// A bound.
  BoundLimit({
    required this.level,
    required this.side,
    required this.numberRaises,
    required Decided<ExactDecimal> number,
    required this.unit,
    super.printed,
    super.hardware,
    List<SourceRef> sources = const [],
  }) : number = checkedDecimal(number, 'number'),
       super(sources: List.unmodifiable(sources));

  /// The level raised.
  final Decided<WarningLevel> level;

  /// The side that raises it.
  final Decided<LimitSide> side;

  /// Whether a value equal to [number] raises it.
  final Decided<bool> numberRaises;

  /// The number.
  final Decided<ExactDecimal> number;

  /// The unit, the unit of the value it judges.
  final Decided<FormatUnit> unit;

  @override
  List<Object?> get props => [
    level,
    side,
    numberRaises,
    number,
    unit,
    printed,
    hardware,
    sources,
  ];
}

/// A centre and a tolerance: the level is raised when the value is too far
/// from [centre].
final class ToleranceLimit extends Limit {
  /// A tolerance.
  ToleranceLimit({
    required this.level,
    required Decided<ExactDecimal> centre,
    required Decided<ExactDecimal> distance,
    required this.distanceRaises,
    required this.unit,
    super.printed,
    super.hardware,
    List<SourceRef> sources = const [],
  }) : centre = checkedDecimal(centre, 'centre'),
       distance = checkedDecimal(distance, 'distance'),
       super(sources: List.unmodifiable(sources));

  /// The level raised.
  final Decided<WarningLevel> level;

  /// The centre.
  final Decided<ExactDecimal> centre;

  /// The tolerance.
  final Decided<ExactDecimal> distance;

  /// Whether a value exactly [distance] away raises the level.
  final Decided<bool> distanceRaises;

  /// The unit of the centre and of the tolerance.
  final Decided<FormatUnit> unit;

  @override
  List<Object?> get props => [
    level,
    centre,
    distance,
    distanceRaises,
    unit,
    printed,
    hardware,
    sources,
  ];
}

/// A printed limit that the application does not apply.
final class NoLimit extends Limit {
  /// No limit for the [printed] words, on the [hardware] given, if any: a
  /// value's limit may have a hardware condition, and a sheet can write one
  /// under a `Limit V<n>: none` that decides a printed limit.
  NoLimit({
    required String super.printed,
    super.hardware,
    List<SourceRef> sources = const [],
  }) : super(sources: List.unmodifiable(sources));

  @override
  List<Object?> get props => [printed, hardware, sources];
}

/// A limit that is not decided.
final class UndecidedLimit extends Limit {
  /// Undecided until [question] is answered.
  const UndecidedLimit(this.question, {super.printed, super.hardware});

  /// The question.
  final String question;

  @override
  List<Object?> get props => [question, printed, hardware];
}

/// The limit of a level of quantity linearity, written once in a part of
/// the worksheet definition.
final class PartLimit extends Limit {
  /// The limit of [part].
  const PartLimit(this.part);

  /// The identifier of the part.
  final String part;

  @override
  List<Object?> get props => [part];
}

/// A rule between two answers of the same run.
sealed class AnswerRule extends FormatValue {
  const AnswerRule({this.printed, this.sources = const []});

  /// The printed words this rule decides.
  final String? printed;

  /// Where it comes from.
  final List<SourceRef> sources;
}

/// [first] compared with [second].
final class CompareRule extends AnswerRule {
  /// A comparison.
  CompareRule({
    required this.level,
    required this.first,
    required this.side,
    required this.equalRaises,
    required this.second,
    super.printed,
    List<SourceRef> sources = const [],
  }) : super(sources: List.unmodifiable(sources));

  /// The level raised.
  final Decided<WarningLevel> level;

  /// The value or column compared.
  final Decided<String> first;

  /// Low: raised when [first] is below [second]; high: above.
  final Decided<LimitSide> side;

  /// Whether two equal answers raise it.
  final Decided<bool> equalRaises;

  /// The value or column it is compared with.
  final Decided<String> second;

  @override
  List<Object?> get props => [
    level,
    first,
    side,
    equalRaises,
    second,
    printed,
    sources,
  ];
}

/// [first] and [second] differ by more than a tolerance.
final class ToleranceRule extends AnswerRule {
  /// A tolerance between two answers.
  ToleranceRule({
    required this.level,
    required this.first,
    required this.second,
    required Decided<ExactDecimal> distance,
    required this.distanceRaises,
    required this.unit,
    super.printed,
    List<SourceRef> sources = const [],
  }) : distance = checkedDecimal(distance, 'distance'),
       super(sources: List.unmodifiable(sources));

  /// The level raised.
  final Decided<WarningLevel> level;

  /// The first value or column.
  final Decided<String> first;

  /// The second value or column.
  final Decided<String> second;

  /// The tolerance.
  final Decided<ExactDecimal> distance;

  /// Whether a difference of exactly [distance] raises the level.
  final Decided<bool> distanceRaises;

  /// The unit of the tolerance.
  final Decided<FormatUnit> unit;

  @override
  List<Object?> get props => [
    level,
    first,
    second,
    distance,
    distanceRaises,
    unit,
    printed,
    sources,
  ];
}

/// A rule that is not decided.
final class UndecidedRule extends AnswerRule {
  /// Undecided until [question] is answered.
  const UndecidedRule(this.question, {super.printed});

  /// The question.
  final String question;

  @override
  List<Object?> get props => [question, printed];
}

/// A duration of a timed step.
sealed class StepDuration extends FormatValue {
  const StepDuration({this.forRole, this.sources = const []});

  /// The role it is for, on a row with several roles.
  final StepRole? forRole;

  /// Where it comes from.
  final List<SourceRef> sources;
}

/// A duration with its number.
final class TimedDuration extends StepDuration {
  /// A duration.
  ///
  /// Throws an [ArgumentError] for a number of zero, which the decoder
  /// refuses.
  TimedDuration({
    required Decided<ExactDecimal> number,
    required this.unit,
    required this.kind,
    required this.keepGoing,
    super.forRole,
    List<SourceRef> sources = const [],
  }) : number = checkedDecimal(number, 'number', zero: false),
       super(sources: List.unmodifiable(sources));

  /// The number, above zero.
  final Decided<ExactDecimal> number;

  /// Seconds or minutes.
  final Decided<DurationUnit> unit;

  /// Minimum or maximum.
  final Decided<DurationKind> kind;

  /// Whether the diver may let the timer run on.
  final Decided<bool> keepGoing;

  @override
  List<Object?> get props => [number, unit, kind, keepGoing, forRole, sources];
}

/// The general default duration of the role of the row, written once in
/// the cell types file.
final class DefaultDuration extends StepDuration {
  /// The default.
  DefaultDuration({
    required this.keepGoing,
    super.forRole,
    List<SourceRef> sources = const [],
  }) : super(sources: List.unmodifiable(sources));

  /// Whether the diver may let the timer run on.
  final Decided<bool> keepGoing;

  @override
  List<Object?> get props => [keepGoing, forRole, sources];
}

/// A duration that is not decided.
final class UndecidedDuration extends StepDuration {
  /// Undecided until [question] is answered.
  const UndecidedDuration(this.question, {super.forRole});

  /// The question.
  final String question;

  @override
  List<Object?> get props => [question, forRole];
}

/// [d], checked: a known number must be one the format can write
/// ([isFormatDecimal]), and not zero unless [zero].
///
/// Throws an [ArgumentError] otherwise, so that the classes never hold a
/// model that the encoder cannot write or that the decoder would not read
/// back.
Decided<ExactDecimal> checkedDecimal(
  Decided<ExactDecimal> d,
  String name, {
  bool zero = true,
}) {
  final v = d.valueOrNull;
  if (v != null && !isFormatDecimal(v)) {
    throw ArgumentError.value(
      '$v',
      name,
      'not a decimal of the format: no sign, at most $maxDecimalCharacters '
          'characters, digits that fit a 64-bit integer',
    );
  }
  if (v != null && !zero && v.isZero) {
    throw ArgumentError.value('$v', name, 'must not be zero');
  }
  return d;
}

// ------------------------------------------------------------ worksheets

/// A worksheet of a model.
final class Worksheet extends FormatValue {
  /// A worksheet.
  Worksheet({
    required this.id,
    required this.title,
    required this.definition,
    List<String> shows = const [],
    required List<WorksheetColumn> columns,
    List<AnswerRule> rules = const [],
  }) : shows = List.unmodifiable(shows),
       columns = List.unmodifiable(columns),
       rules = List.unmodifiable(rules);

  /// The identifier.
  final String id;

  /// The title; a known null means none.
  final Decided<LocalizedText?> title;

  /// The worksheet definition of the cell types file; a known null means a
  /// printed table that only this model has.
  final Decided<String?> definition;

  /// The application texts shown with the worksheet.
  final List<String> shows;

  /// The columns, or lines: the direction that is not the cells.
  final List<WorksheetColumn> columns;

  /// The rules between two columns, for a printed table.
  final List<AnswerRule> rules;

  @override
  List<Object?> get props => [id, title, definition, shows, columns, rules];
}

/// A column of a worksheet.
final class WorksheetColumn extends FormatValue {
  /// A column: [part] with a definition, [own] for a printed table.
  /// [limits] are the column's own limits on the part it shows (decision
  /// D47); a column of a printed table has its limits in [own].
  ///
  /// Throws an [ArgumentError] unless exactly one of [part] and [own] is
  /// given, and for [limits] on a column of a printed table.
  WorksheetColumn({
    required this.id,
    required this.label,
    this.part,
    this.own,
    List<Limit> limits = const [],
  }) : limits = List.unmodifiable(limits) {
    if ((part == null) == (own == null)) {
      throw ArgumentError('a column has a part or its own keys, never both');
    }
    if (own != null && limits.isNotEmpty) {
      throw ArgumentError(
        'the limits of a column of a printed table are those of its own keys',
      );
    }
  }

  /// The identifier.
  final String id;

  /// The label; a known null means none.
  final Decided<LocalizedText?> label;

  /// The part of the definition the column shows.
  final Decided<String>? part;

  /// What the column holds, for a printed table.
  final PartBody? own;

  /// The limits of this checklist on the part the column shows, beside the
  /// limits of the part itself; only on a column with a [part].
  final List<Limit> limits;

  @override
  List<Object?> get props => [id, label, part, own, limits];
}

/// What a part of a worksheet definition, or a column of a printed table,
/// holds.
final class PartBody extends FormatValue {
  /// A part.
  PartBody({
    required this.filled,
    this.content,
    this.holds,
    this.formula,
    this.shown,
    List<Limit> limits = const [],
  }) : limits = List.unmodifiable(limits);

  /// Who fills it.
  final Decided<FilledBy> filled;

  /// The printed text of a part filled `printed`.
  final Decided<LocalizedText>? content;

  /// What it holds, unless printed.
  final Decided<Holds>? holds;

  /// How the application computes it.
  final Decided<Formula>? formula;

  /// How the application shows it.
  final Decided<Shown>? shown;

  /// Its limits.
  final List<Limit> limits;

  @override
  List<Object?> get props => [filled, content, holds, formula, shown, limits];
}

/// A part of a worksheet definition.
final class WorksheetPart extends FormatValue {
  /// A part.
  ///
  /// Throws an [ArgumentError] when a question is named twice.
  WorksheetPart({
    required this.id,
    required this.body,
    List<String> questions = const [],
  }) : questions = uniqueQuestions(questions);

  /// The identifier.
  final String id;

  /// What it holds.
  final PartBody body;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [id, body, questions];
}

/// What a part holds.
final class Holds extends FormatValue {
  /// A type, a unit, and whether the diver must fill it.
  const Holds({
    required this.type,
    required this.unit,
    this.required,
    this.maxDecimals,
  });

  /// The type.
  final Decided<PartType> type;

  /// The unit; a known null means none.
  final Decided<FormatUnit?> unit;

  /// Whether it must be filled, for a part filled by the diver.
  final Decided<bool>? required;

  /// The largest number of decimals the diver may type; null when none is
  /// given.
  final int? maxDecimals;

  @override
  List<Object?> get props => [type, unit, required, maxDecimals];
}

/// A division: no other operation exists (REQUIREMENTS.md: "A general
/// formula editor is not wanted for now").
final class Formula extends FormatValue {
  /// [dividend] divided by a part [divisorPart] or by a [divisorNumber].
  ///
  /// Throws an [ArgumentError] unless exactly one divisor is given, and for
  /// a [divisorNumber] that is zero or that the format cannot write.
  Formula({
    required this.dividend,
    this.divisorPart,
    ExactDecimal? divisorNumber,
    List<SourceRef> sources = const [],
  }) : divisorNumber = divisorNumber == null
           ? null
           : checkedDecimal(
               Known(divisorNumber),
               'divisorNumber',
               zero: false,
             ).valueOrNull,
       sources = List.unmodifiable(sources) {
    if ((divisorPart == null) == (divisorNumber == null)) {
      throw ArgumentError('a formula has exactly one divisor');
    }
  }

  /// The part divided.
  final String dividend;

  /// The part it is divided by.
  final String? divisorPart;

  /// The number it is divided by, never zero.
  final ExactDecimal? divisorNumber;

  /// Where it comes from.
  final List<SourceRef> sources;

  @override
  List<Object?> get props => [dividend, divisorPart, divisorNumber, sources];
}

/// How a computed value is shown.
final class Shown extends FormatValue {
  /// [decimals] decimals, [rounding].
  const Shown({required this.decimals, required this.rounding});

  /// The number of decimals.
  final Decided<int> decimals;

  /// Cut or rounded.
  final Decided<Rounding> rounding;

  @override
  List<Object?> get props => [decimals, rounding];
}

// ------------------------------------------------------------ cell types

/// The cell types file.
final class CellTypesFile extends FormatFile {
  /// The cell types file.
  CellTypesFile({
    required super.defaultLanguage,
    super.sheet,
    required this.version,
    required List<CellType> cellTypes,
    required List<CellLevel> levels,
    required List<WorksheetDefinition> definitions,
    required List<GeneralRule> generalRules,
  }) : cellTypes = List.unmodifiable(cellTypes),
       levels = List.unmodifiable(levels),
       definitions = List.unmodifiable(definitions),
       generalRules = List.unmodifiable(generalRules);

  /// Our version of the file.
  final int version;

  /// The cell types.
  final List<CellType> cellTypes;

  /// Their levels.
  final List<CellLevel> levels;

  /// The worksheet definitions.
  final List<WorksheetDefinition> definitions;

  /// The general rules.
  final List<GeneralRule> generalRules;

  @override
  List<Object?> get props => [
    defaultLanguage,
    sheet,
    version,
    cellTypes,
    levels,
    definitions,
    generalRules,
  ];
}

/// A cell type.
final class CellType extends FormatValue {
  /// A cell type.
  ///
  /// Throws an [ArgumentError] when a question is named twice.
  CellType({
    required this.id,
    required this.name,
    required this.kind,
    List<String> questions = const [],
  }) : questions = uniqueQuestions(questions);

  /// The identifier.
  final String id;

  /// Its name.
  final Decided<LocalizedText> name;

  /// Galvanic or solid state.
  final Decided<CellKind> kind;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [id, name, kind, questions];
}

/// A level of a cell type.
final class CellLevel extends FormatValue {
  /// A level.
  ///
  /// Throws an [ArgumentError] when a question is named twice.
  CellLevel({
    required this.id,
    required this.cellType,
    required this.quantity,
    required this.limit,
    List<String> questions = const [],
  }) : questions = uniqueQuestions(questions);

  /// The identifier.
  final String id;

  /// The cell type; a known null means all cell types.
  final Decided<String?> cellType;

  /// What it judges.
  final Quantity quantity;

  /// The limit.
  final Limit limit;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [id, cellType, quantity, limit, questions];
}

/// A worksheet definition.
final class WorksheetDefinition extends FormatValue {
  /// A definition.
  ///
  /// Throws an [ArgumentError] when a question is named twice.
  WorksheetDefinition({
    required this.id,
    required this.what,
    List<String> shows = const [],
    required List<WorksheetPart> parts,
    List<String> questions = const [],
  }) : shows = List.unmodifiable(shows),
       parts = List.unmodifiable(parts),
       questions = uniqueQuestions(questions);

  /// The identifier.
  final String id;

  /// What it is, in plain words; never shown to the diver.
  final String what;

  /// The application texts shown with every worksheet of the definition.
  final List<String> shows;

  /// The parts, one per thing noted or computed for each sensor.
  final List<WorksheetPart> parts;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [id, what, shows, parts, questions];
}

/// The value of a general rule.
sealed class RuleValue extends FormatValue {
  const RuleValue();
}

/// A number, with or without a unit.
final class NumberRuleValue extends RuleValue {
  /// [number] [unit].
  ///
  /// Throws an [ArgumentError] for a number the format cannot write.
  NumberRuleValue(ExactDecimal number, [this.unit])
    : number = checkedDecimal(Known(number), 'number').valueOrNull!;

  /// The number.
  final ExactDecimal number;

  /// The unit, if any.
  final FormatUnit? unit;

  @override
  List<Object?> get props => [number, unit];
}

/// A warning level.
final class LevelRuleValue extends RuleValue {
  /// [level].
  const LevelRuleValue(this.level);

  /// The level.
  final WarningLevel level;

  @override
  List<Object?> get props => [level];
}

/// A general rule: a value that belongs to no unit and no cell type.
final class GeneralRule extends FormatValue {
  /// A general rule.
  ///
  /// Throws an [ArgumentError] when a question is named twice.
  GeneralRule({
    required this.id,
    required this.what,
    required this.value,
    this.kind,
    this.defaultFor,
    List<SourceRef> sources = const [],
    List<String> questions = const [],
  }) : sources = List.unmodifiable(sources),
       questions = uniqueQuestions(questions);

  /// The identifier, which the code names.
  final String id;

  /// What it is, in plain words; never shown to the diver.
  final String what;

  /// The value.
  final Decided<RuleValue> value;

  /// Minimum or maximum, on a default duration only.
  final Decided<DurationKind>? kind;

  /// The role whose default duration this is.
  final StepRole? defaultFor;

  /// Where it comes from: the origins of its value and of its kind.
  final List<SourceRef> sources;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [
    id,
    what,
    value,
    kind,
    defaultFor,
    sources,
    questions,
  ];
}

// ------------------------------------------------------------- app texts

/// The application texts file.
final class AppTextsFile extends FormatFile {
  /// The application texts file.
  AppTextsFile({
    required super.defaultLanguage,
    super.sheet,
    required this.version,
    required List<AppText> texts,
  }) : texts = List.unmodifiable(texts);

  /// Our version of the file.
  final int version;

  /// The texts.
  final List<AppText> texts;

  @override
  List<Object?> get props => [defaultLanguage, sheet, version, texts];
}

/// A text the application writes itself.
final class AppText extends FormatValue {
  /// A text.
  ///
  /// Throws an [ArgumentError] when a question is named twice.
  AppText({
    required this.id,
    required this.text,
    Map<String, String> placeholders = const {},
    List<String> questions = const [],
  }) : placeholders = Map.unmodifiable(placeholders),
       questions = uniqueQuestions(questions);

  /// The identifier, which the code names.
  final String id;

  /// The text.
  final Decided<LocalizedText> text;

  /// Each placeholder of the text, by name, with what the application puts
  /// there.
  final Map<String, String> placeholders;

  /// The open questions of the sheet that are not in a value, in a draft.
  final List<String> questions;

  @override
  List<Object?> get props => [id, text, placeholders, questions];
}
