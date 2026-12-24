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
  /// A text with these [entries], copied and made unmodifiable, in the order
  /// of [formatLanguages].
  ///
  /// Throws an [ArgumentError] for a text with no entry, for a language
  /// that is not one of [formatLanguages], and for an entry that a file
  /// cannot hold (see [isFormatText]): the decoder would refuse it.
  LocalizedText(Map<String, String> entries)
    : entries = Map.unmodifiable({
        for (final language in formatLanguages)
          if (entries.containsKey(language)) language: entries[language]!,
      }) {
    if (entries.isEmpty) {
      throw ArgumentError.value(entries, 'entries', 'a text with no entry');
    }
    for (final MapEntry(:key, :value) in entries.entries) {
      if (!formatLanguages.contains(key)) {
        throw ArgumentError.value(
          key,
          'entries',
          'not a language of the format',
        );
      }
      if (!isFormatText(value)) {
        throw ArgumentError.value(
          key,
          'entries',
          'an entry that shows nothing or holds a forbidden character',
        );
      }
    }
  }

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

/// The largest number of characters of a decimal string of a file. An
/// engineering bound of the format, not a domain value, and not derived
/// from the 64-bit integer: "0." and zeros and a 1 fits that integer at its
/// own scale whatever its length, so the fit alone bounds no length. This
/// bound refuses a long string before it is parsed; a longer "0.0…1" that
/// would fit is refused by the length alone.
const int maxDecimalCharacters = 40;

/// The deepest nesting of objects and lists a file may have. An engineering
/// bound of the format, not a domain value: a file of version 1 nests at
/// most thirteen levels (a source of a limit of a value of a row). A deeper
/// text is refused before it is parsed.
const int maxFormatDepth = 64;

/// Reads a decimal string of a file, or returns null when [text] does not
/// follow [canonicalDecimalPattern].
ExactDecimal? parseCanonicalDecimal(String text) {
  if (!canonicalDecimalPattern.hasMatch(text)) return null;
  return ExactDecimal.parse(text);
}

/// Whether [value] can be written in a file and read back: it has no sign,
/// its canonical string has at most [maxDecimalCharacters] characters, and
/// its digits, without the point, fit the 64-bit integer in which the
/// database stores a number with its decimals (`ExactDecimal.fitsScaledInt`).
bool isFormatDecimal(ExactDecimal value) {
  if (value.isNegative) return false;
  final text = canonicalDecimal(value);
  if (text.length > maxDecimalCharacters) return false;
  final canonical = ExactDecimal.parse(text);
  return canonical.fitsScaledInt(canonical.scale);
}

/// A character that a text of a file never holds, because it cannot be
/// shown safely.
enum ForbiddenCharacter {
  /// A control character of C0 or C1, other than the line feed.
  control,

  /// Half of a surrogate pair without its other half: no character at all.
  loneSurrogate,

  /// A character that overrides or isolates the direction of the text
  /// (U+202A to U+202E, U+2066 to U+2069): it can show a printed limit
  /// reversed.
  directionOverride,
}

/// The first character of [text] that a text of a file never holds, with its
/// code, or null when there is none. A zero-width joiner, a zero-width space
/// or a direction mark inside a text is allowed: a checklist of a user can be
/// in any language.
(ForbiddenCharacter, int)? forbiddenCharacter(String text) {
  for (var i = 0; i < text.length; i++) {
    final c = text.codeUnitAt(i);
    if (c >= 0xD800 && c <= 0xDBFF) {
      if (i + 1 < text.length && (text.codeUnitAt(i + 1) & 0xFC00) == 0xDC00) {
        i++;
        continue;
      }
      return (ForbiddenCharacter.loneSurrogate, c);
    }
    if (c >= 0xDC00 && c <= 0xDFFF) {
      return (ForbiddenCharacter.loneSurrogate, c);
    }
    if ((c < 0x20 && c != 0x0A) || (c >= 0x7F && c <= 0x9F)) {
      return (ForbiddenCharacter.control, c);
    }
    if ((c >= 0x202A && c <= 0x202E) || (c >= 0x2066 && c <= 0x2069)) {
      return (ForbiddenCharacter.directionOverride, c);
    }
  }
  return null;
}

/// Whether [text] shows nothing: it is empty, or made only of spaces and of
/// characters that have no glyph (format characters such as the zero-width
/// space, the joiners, the direction marks, the byte order mark, the soft
/// hyphen, the variation selectors and the tags).
bool showsNothing(String text) => text.runes.every(_blank);

bool _blank(int rune) =>
    String.fromCharCode(rune).trim().isEmpty ||
    rune == 0x00AD ||
    rune == 0x034F ||
    rune == 0x061C ||
    rune == 0x115F ||
    rune == 0x1160 ||
    rune == 0x17B4 ||
    rune == 0x17B5 ||
    (rune >= 0x180B && rune <= 0x180F) ||
    (rune >= 0x200B && rune <= 0x200F) ||
    (rune >= 0x2060 && rune <= 0x206F) ||
    rune == 0x3164 ||
    (rune >= 0xFE00 && rune <= 0xFE0F) ||
    rune == 0xFEFF ||
    rune == 0xFFA0 ||
    (rune >= 0x1D173 && rune <= 0x1D17A) ||
    (rune >= 0xE0000 && rune <= 0xE0FFF);

/// Whether [text] may be a text of a file: it shows something and holds no
/// [ForbiddenCharacter].
bool isFormatText(String text) =>
    forbiddenCharacter(text) == null && !showsNothing(text);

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
/// file [fileId], for one of [codes] (for example `sidewinder.R7`).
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
    'questions',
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
    'questions',
  },
  'section': {'id', 'title', 'rows', 'questions'},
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
    'questions',
  },
  'value': {
    'id',
    'type',
    'battery',
    'unit',
    'unitBySetting',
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
  'noLimit': {'none', 'printed', 'hardware', 'sources'},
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
  'cellType': {'id', 'name', 'kind', 'questions'},
  'level': {'id', 'cellType', 'quantity', 'limit', 'questions'},
  'worksheetDefinition': {'id', 'what', 'shows', 'parts', 'questions'},
  'part': {
    'id',
    'filled',
    'content',
    'holds',
    'formula',
    'shown',
    'limits',
    'questions',
  },
  'generalRule': {
    'id',
    'what',
    'value',
    'kind',
    'defaultFor',
    'sources',
    'questions',
  },
  'numberRuleValue': {'number', 'unit'},
  'levelRuleValue': {'level'},
  'appText': {'id', 'text', 'placeholders', 'questions'},
};

/// The value of the key `format` of every file.
const String formatName = 'universal-ccr-checklist';

/// The version of the format that this code reads and writes.
const int formatVersion = 1;
