/// The building blocks of the checklist file format: value equality, a
/// value that may be undecided, a text in several languages, the canonical
/// decimal strings and the identifiers.
///
/// The format is specified in docs/step-7/checklist-format.md. This file is
/// pure Dart: it imports nothing from Flutter, so that a command-line tool
/// (the generator of the shipped files) can use it too.
library;

import '../../core/numbers/exact_decimal.dart';

/// A value of the format, compared by value.
///
/// Every class of the format lists its fields in [props]; equality and
/// [hashCode] follow from them, lists and maps compared element by element.
abstract class FormatValue {
  /// A constant constructor, so that subclasses can be constant.
  const FormatValue();

  /// The fields that make this value, in a fixed order.
  List<Object?> get props;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other.runtimeType == runtimeType &&
          other is FormatValue &&
          deepEquals(props, other.props));

  @override
  int get hashCode => Object.hash(runtimeType, deepHash(props));

  @override
  String toString() => '$runtimeType$props';
}

/// Whether [a] and [b] are equal, lists and maps compared element by element.
bool deepEquals(Object? a, Object? b) {
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!deepEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !deepEquals(a[key], b[key])) return false;
    }
    return true;
  }
  return a == b;
}

/// A hash that agrees with [deepEquals].
int deepHash(Object? value) {
  if (value is List) return Object.hashAll(value.map(deepHash));
  if (value is Map) {
    // The order of a map does not count.
    return Object.hashAllUnordered(
      value.entries.map((e) => Object.hash(e.key, deepHash(e.value))),
    );
  }
  return value.hashCode;
}

/// A value that a content sheet may leave undecided, written `? (Qn)` on the
/// sheet (docs/content/FORMAT.md, "Texts, `?` and `none`").
///
/// A file never holds a guessed value: where the sheet is undecided, the file
/// holds an [Undecided] with the identifier of the question, so that the
/// application can show the row as not decided.
sealed class Decided<T> extends FormatValue {
  const Decided();

  /// The value, or null when it is undecided.
  T? get valueOrNull;

  /// Whether the value is decided.
  bool get isKnown;
}

/// A decided value.
final class Known<T> extends Decided<T> {
  /// The decided [value].
  const Known(this.value);

  /// The value.
  final T value;

  @override
  T? get valueOrNull => value;

  @override
  bool get isKnown => true;

  @override
  List<Object?> get props => [value];

  /// By value only: a `Known<int>` and a `Known<int?>` of the same value are
  /// equal, whatever type the context gave them.
  @override
  bool operator ==(Object other) =>
      other is Known && deepEquals(value, other.value);

  @override
  int get hashCode => Object.hash(Known, deepHash(value));
}

/// A value that is not decided yet: [question] names the question of the
/// sheet that decides it, for example `sidewinder.Q22`.
final class Undecided<T> extends Decided<T> {
  /// Undecided until [question] is answered.
  const Undecided(this.question);

  /// The identifier of the question.
  final String question;

  @override
  T? get valueOrNull => null;

  @override
  bool get isKnown => false;

  @override
  List<Object?> get props => [question];

  /// By question only, whatever the type argument.
  @override
  bool operator ==(Object other) =>
      other is Undecided && other.question == question;

  @override
  int get hashCode => Object.hash(Undecided, question);
}

/// The five languages of REQUIREMENTS.md ("Languages: English by default,
/// with translations for French, Spanish, German and Polish."), as language
/// codes.
const List<String> formatLanguages = ['en', 'fr', 'es', 'de', 'pl'];

/// A text that a diver reads, with one entry per language.
///
/// The keys are codes of [formatLanguages]. A text holds at least the entry
/// of the default language of its file.
final class LocalizedText extends FormatValue {
  /// A text with these [entries], copied and made unmodifiable.
  LocalizedText(Map<String, String> entries)
    : entries = Map.unmodifiable(entries);

  /// A text in English only.
  LocalizedText.english(String text) : this({'en': text});

  /// The text in each language.
  final Map<String, String> entries;

  /// The text in [language], or null when this text has none.
  String? operator [](String language) => entries[language];

  @override
  List<Object?> get props => [entries];
}

/// The grammar of a decimal string of the format: the grammar of a number of
/// a content sheet (docs/content/FORMAT.md, "Numbers"): digits, then
/// optionally a point and digits that do not end with 0; no 0 in front of a
/// whole number but 0 itself; no sign.
final RegExp canonicalDecimalPattern = RegExp(
  r'^(0|[1-9][0-9]*)(\.[0-9]*[1-9])?$',
);

/// Reads a decimal string of a file, or returns null when [text] does not
/// follow [canonicalDecimalPattern].
ExactDecimal? parseCanonicalDecimal(String text) {
  if (!canonicalDecimalPattern.hasMatch(text)) return null;
  return ExactDecimal.parse(text);
}

/// Writes [value] as a decimal string of a file: no zero at the end of the
/// decimals, no point when there is no decimal.
///
/// Throws an [ArgumentError] for a negative value: the format has no sign.
String canonicalDecimal(ExactDecimal value) {
  if (value.isNegative) {
    throw ArgumentError.value('$value', 'value', 'the format has no sign');
  }
  var text = value.toString();
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  }
  return text;
}

/// The identifier of a cell types file, before the point of its identifiers.
const String cellTypesFileId = 'cell-types';

/// The identifier of an application texts file, before the point of its
/// identifiers.
const String appTextsFileId = 'app-texts';

/// The grammar of the identifier of a model (docs/content/FORMAT.md, "Model":
/// "small ASCII letters, digits and hyphens, starting with a letter").
final RegExp modelIdPattern = RegExp(r'^[a-z][a-z0-9-]*$');

/// Whether [text] is the identifier `<file>.<code><number>` of a block of the
/// file [fileId], for one of [codes] (for example `sidewinder.R12`).
bool isBlockId(String text, String fileId, List<String> codes) {
  final prefix = '$fileId.';
  if (!text.startsWith(prefix)) return false;
  final rest = text.substring(prefix.length);
  for (final code in codes) {
    if (RegExp('^$code[1-9][0-9]*\$').hasMatch(rest)) return true;
  }
  return false;
}

// ------------------------------------------------------- keys of objects

/// The keys of each object, by the name of its definition in the schema.
///
/// The decoder refuses any other key, and the JSON Schema of the format
/// (assets/format/universal-ccr-checklist-1.schema.json) has one definition
/// per entry, with exactly these properties: a test compares the two.
const Map<String, Set<String>> formatObjectKeys = {
  'modelFile': {
    'format',
    'formatVersion',
    'kind',
    'defaultLanguage',
    'sheet',
    'model',
    'sources',
    'worksheets',
    'lists',
  },
  'cellTypesFile': {
    'format',
    'formatVersion',
    'kind',
    'defaultLanguage',
    'sheet',
    'version',
    'cellTypes',
    'levels',
    'worksheetDefinitions',
    'generalRules',
  },
  'appTextsFile': {
    'format',
    'formatVersion',
    'kind',
    'defaultLanguage',
    'sheet',
    'version',
    'texts',
  },
  'sheet': {'file', 'state', 'fingerprint', 'validatedOn'},
  'undecided': {'undecided'},
  'model': {
    'id',
    'name',
    'cellsAllowed',
    'cellsByDefault',
    'options',
    'batteries',
  },
  'namedThing': {'id', 'name'},
  'source': {'key', 'document', 'revision'},
  'worksheet': {'id', 'title', 'definition', 'shows', 'columns', 'rules'},
  'column': {
    'id',
    'label',
    'part',
    'filled',
    'content',
    'holds',
    'formula',
    'shown',
    'limits',
  },
  'list': {
    'id',
    'title',
    'kind',
    'version',
    'madeFrom',
    'shownAfter',
    'headers',
    'sections',
  },
  'section': {'id', 'title', 'rows'},
  'row': {
    'id',
    'kind',
    'parent',
    'text',
    'field',
    'tick',
    'roles',
    'values',
    'limitsWithoutValue',
    'rules',
    'durations',
    'printedDurations',
    'hardware',
    'fills',
    'worksheet',
    'shows',
  },
  'value': {
    'id',
    'type',
    'battery',
    'unit',
    'required',
    'perCell',
    'label',
    'options',
    'maxDecimals',
    'hardware',
    'limits',
  },
  'option': {'id', 'text'},
  'fill': {'worksheet', 'columns'},
  'hardwareOption': {'option'},
  'hardwareNotOption': {'notOption'},
  'sourceRef': {'kind', 'reference'},
  'boundLimit': {
    'level',
    'side',
    'numberRaises',
    'number',
    'unit',
    'printed',
    'hardware',
    'sources',
  },
  'toleranceLimit': {
    'level',
    'centre',
    'distance',
    'distanceRaises',
    'unit',
    'printed',
    'hardware',
    'sources',
  },
  'noLimit': {'none', 'printed', 'sources'},
  'undecidedLimit': {'undecided', 'printed', 'hardware'},
  'partLimit': {'part'},
  'compareRule': {
    'level',
    'first',
    'side',
    'equalRaises',
    'second',
    'printed',
    'sources',
  },
  'toleranceRule': {
    'level',
    'first',
    'second',
    'distance',
    'distanceRaises',
    'unit',
    'printed',
    'sources',
  },
  'undecidedRule': {'undecided', 'printed'},
  'timedDuration': {'number', 'unit', 'kind', 'keepGoing', 'for', 'sources'},
  'defaultDuration': {'default', 'keepGoing', 'for', 'sources'},
  'undecidedDuration': {'undecided', 'for'},
  'holds': {'type', 'unit', 'required', 'maxDecimals'},
  'formula': {'dividend', 'divisor', 'sources'},
  'divisorNumber': {'number'},
  'shown': {'decimals', 'rounding'},
  'cellType': {'id', 'name', 'kind'},
  'level': {'id', 'cellType', 'quantity', 'limit'},
  'worksheetDefinition': {'id', 'what', 'shows', 'parts'},
  'part': {'id', 'filled', 'content', 'holds', 'formula', 'shown', 'limits'},
  'generalRule': {'id', 'what', 'value', 'kind', 'defaultFor', 'sources'},
  'numberRuleValue': {'number', 'unit'},
  'levelRuleValue': {'level'},
  'appText': {'id', 'text', 'placeholders'},
};

/// The value of the key `format` of every file.
const String formatName = 'universal-ccr-checklist';

/// The version of the format that this code reads and writes.
const int formatVersion = 1;
