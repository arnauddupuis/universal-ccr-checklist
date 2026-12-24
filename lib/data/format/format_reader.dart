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

/// The primitives of the strict decoder: objects with their keys, texts,
/// words, decimals, whole numbers, identifiers, undecided markers and the
/// errors with their paths.
///
/// No value of a file is ever written whole into a message or a path: a
/// value is described by its type, a string or a key is cut to
/// [shownCharacters] characters ([showValue], [showKey]).
///
/// Pure Dart: no Flutter import.
library;

import '../../core/numbers/exact_decimal.dart';
import 'format_error.dart';
import 'format_model.dart';
import 'format_values.dart';

/// The largest number of characters of a string of the file that a message
/// or a path repeats.
const int shownCharacters = 40;

/// [text] cut to [shownCharacters] characters, with "…" when it was cut, and
/// with each character that cannot be shown safely written as its code.
String cutText(String text) {
  var end = text.length;
  final cut = end > shownCharacters;
  if (cut) {
    end = shownCharacters;
    // Never split a surrogate pair.
    if ((text.codeUnitAt(end - 1) & 0xFC00) == 0xD800) end--;
  }
  final out = StringBuffer();
  for (var i = 0; i < end; i++) {
    final c = text.codeUnitAt(i);
    final high = (c & 0xFC00) == 0xD800;
    final low = (c & 0xFC00) == 0xDC00;
    final paired =
        (high && i + 1 < end && (text.codeUnitAt(i + 1) & 0xFC00) == 0xDC00) ||
        (low && i > 0 && (text.codeUnitAt(i - 1) & 0xFC00) == 0xD800);
    final unsafe =
        c < 0x20 ||
        (c >= 0x7F && c <= 0x9F) ||
        (c >= 0x202A && c <= 0x202E) ||
        (c >= 0x2066 && c <= 0x2069) ||
        ((high || low) && !paired);
    if (unsafe) {
      out.write('U+${c.toRadixString(16).toUpperCase().padLeft(4, '0')}');
    } else {
      out.writeCharCode(c);
    }
  }
  if (cut) out.write('…');
  return out.toString();
}

/// A value of the file as a message shows it: its type for a list or an
/// object, the scalar itself, a string between quotes; never more than about
/// [shownCharacters] characters.
String showValue(Object? value) => switch (value) {
  null => 'null',
  bool() || int() => '$value',
  double() => cutText('$value'),
  String() => '"${cutText(value)}"',
  List() => 'a list',
  Map() => 'an object',
  _ => 'a value',
};

/// A key of the file as a path shows it, cut like [cutText].
String showKey(String key) => cutText(key);

/// A JSON object being read, with its path.
final class FormatObject {
  /// The object [map] at [path].
  FormatObject(this.map, this.path);

  /// The keys and values.
  final Map<String, Object?> map;

  /// Where it is.
  final String path;

  /// Whether the object has [key].
  bool has(String key) => map.containsKey(key);

  /// The value of [key].
  Object? operator [](String key) => map[key];

  /// The path of [key].
  String at(String key) => '$path.${showKey(key)}';
}

/// The result of a read that may give a null value: null when the read
/// failed, else a record that holds the value.
typedef Read<T> = (T,)?;

/// Reads the primitives of a file and keeps its errors.
class FormatReader {
  /// A reader of the file whose identifiers start with [fileId].
  FormatReader({
    required this.fileId,
    required this.isDraft,
    required this.requireSources,
    required this.keepSources,
    required this.defaultLanguage,
  });

  /// The identifier before the point of every identifier of the file.
  String fileId;

  /// Whether the file is a draft, so that undecided values are allowed.
  bool isDraft;

  /// Whether limits, rules, durations and formulas must give their sources:
  /// true for a shipped file.
  final bool requireSources;

  /// Whether the sources are kept: true for a shipped and for a created
  /// file. In an imported file they are read and not kept, and
  /// [droppedSources] says that some were given.
  final bool keepSources;

  /// Whether a file whose sources are not kept gave sources.
  bool droppedSources = false;

  /// The language every text must hold.
  String defaultLanguage;

  /// The errors found.
  final List<FormatError> errors = [];

  /// Every identifier given, with the path where it was given.
  final Map<String, String> ids = {};

  /// [fileId] as a message shows it.
  String get shownFileId => cutText(fileId);

  /// Adds an error.
  void fail(String path, FormatMessage id, String message) =>
      errors.add(FormatError(path, id, message));

  /// Runs [read] and returns its value when it added no error.
  T? clean<T extends Object>(T? Function() read) {
    final before = errors.length;
    final value = read();
    return errors.length == before ? value : null;
  }

  /// Reads an object of the definition [definition] of [formatObjectKeys]:
  /// refuses a key that is not in it, and asks for each of [required].
  FormatObject? object(
    Object? value,
    String path,
    String definition, {
    Set<String> required = const {},
  }) {
    if (value is! Map<String, Object?>) {
      fail(path, FormatMessage.mustBeObject, 'Must be an object {…}.');
      return null;
    }
    final allowed = formatObjectKeys[definition]!;
    var ok = true;
    for (final key in value.keys) {
      if (!allowed.contains(key)) {
        fail(
          '$path.${showKey(key)}',
          FormatMessage.unknownKey,
          'Unknown key ${showValue(key)}. The keys allowed here are: '
              '${(allowed.toList()..sort()).join(', ')}.',
        );
        ok = false;
      }
    }
    for (final key in required) {
      if (!value.containsKey(key)) {
        fail(path, FormatMessage.missingKey, 'The key "$key" is missing.');
        ok = false;
      }
    }
    return ok ? FormatObject(value, path) : null;
  }

  /// Refuses each of [keys] that [o] has, because [why], with the message
  /// [id].
  bool forbid(
    FormatObject o,
    Iterable<String> keys,
    String why,
    FormatMessage id,
  ) {
    var ok = true;
    for (final key in keys) {
      if (o.has(key)) {
        fail(o.at(key), id, 'The key "$key" is not allowed $why.');
        ok = false;
      }
    }
    return ok;
  }

  /// Asks for each of [keys] in [o], because [why], with the message [id].
  bool need(
    FormatObject o,
    Iterable<String> keys,
    String why,
    FormatMessage id,
  ) {
    var ok = true;
    for (final key in keys) {
      if (!o.has(key)) {
        fail(o.path, id, 'The key "$key" is missing: it is required $why.');
        ok = false;
      }
    }
    return ok;
  }

  /// Whether [value] is an undecided marker `{"undecided": …}`.
  static bool isMarker(Object? value) =>
      value is Map && value.containsKey('undecided');

  /// Reads the identifier of a question of an undecided marker.
  String? question(Object? value, String path) {
    if (!isDraft) {
      fail(
        path,
        FormatMessage.undecidedOutsideDraft,
        'Undecided values are allowed only in a draft file: a file '
        'generated from a sealed sheet, or made outside a sheet, decides '
        'every value.',
      );
      return null;
    }
    if (value is! String) {
      fail(path, FormatMessage.mustBeString, 'Must be a string.');
      return null;
    }
    if (!isBlockId(value, fileId, const ['Q'])) {
      fail(
        path,
        FormatMessage.notAQuestion,
        '${showValue(value)} is not a question of this file: write '
        '$shownFileId.Q and its number.',
      );
      return null;
    }
    return value;
  }

  /// Reads a value that may be undecided, with [read] for a decided one.
  Decided<T>? decided<T>(
    Object? value,
    String path,
    Read<T> Function(Object? value, String path) read,
  ) {
    if (isMarker(value)) {
      final o = object(value, path, 'undecided', required: {'undecided'});
      if (o == null) return null;
      final q = question(o['undecided'], o.at('undecided'));
      return q == null ? null : Undecided<T>(q);
    }
    final r = read(value, path);
    return r == null ? null : Known<T>(r.$1);
  }

  /// Reads [key] of [o] with [decided], or null when the key is absent.
  Decided<T>? decidedAt<T>(
    FormatObject o,
    String key,
    Read<T> Function(Object? value, String path) read,
  ) => o.has(key) ? decided(o[key], o.at(key), read) : null;

  /// Reads a string that shows something and holds no character that
  /// cannot be shown safely.
  Read<String> string(Object? value, String path) {
    if (value is! String) {
      fail(path, FormatMessage.mustBeString, 'Must be a string.');
      return null;
    }
    final bad = forbiddenCharacter(value);
    if (bad != null) {
      final (kind, code) = bad;
      final at = 'U+${code.toRadixString(16).toUpperCase().padLeft(4, '0')}';
      switch (kind) {
        case ForbiddenCharacter.control:
          fail(
            path,
            FormatMessage.controlCharacter,
            'The text holds the control character $at, which cannot be '
            'shown: remove it. A text may hold a line feed.',
          );
        case ForbiddenCharacter.loneSurrogate:
          fail(
            path,
            FormatMessage.loneSurrogate,
            'The text holds $at, half of a character without its other '
            'half: write the whole character.',
          );
        case ForbiddenCharacter.directionOverride:
          fail(
            path,
            FormatMessage.directionOverride,
            'The text holds $at, which overrides the direction of the text '
            'and can show it reversed: remove it.',
          );
      }
      return null;
    }
    if (showsNothing(value)) {
      fail(
        path,
        FormatMessage.emptyText,
        'Must not be empty: it holds no character that shows.',
      );
      return null;
    }
    return (value,);
  }

  /// Reads a string of the form [pattern], described by [form], with the
  /// message [id].
  Read<String> formed(
    Object? value,
    String path,
    RegExp pattern,
    String form,
    FormatMessage id,
  ) {
    if (value is! String) {
      fail(path, FormatMessage.mustBeString, 'Must be a string.');
      return null;
    }
    if (!pattern.hasMatch(value)) {
      fail(path, id, '${showValue(value)} is not $form.');
      return null;
    }
    return (value,);
  }

  /// Reads true or false.
  Read<bool> boolean(Object? value, String path) {
    if (value is! bool) {
      fail(path, FormatMessage.mustBeBoolean, 'Must be true or false.');
      return null;
    }
    return (value,);
  }

  /// Reads a whole number of at least [minimum]. A number written with a
  /// point is refused.
  Read<int> whole(Object? value, String path, {int minimum = 0}) {
    if (value is! int) {
      fail(
        path,
        FormatMessage.mustBeWhole,
        'Must be a whole number written without a point.',
      );
      return null;
    }
    if (value < minimum) {
      fail(
        path,
        FormatMessage.belowMinimum,
        'Must be $minimum or more; it is $value.',
      );
      return null;
    }
    return (value,);
  }

  /// Reads one of the words of [values].
  Read<T> word<T extends WireEnum>(Object? value, String path, List<T> values) {
    if (value is! String) {
      fail(path, FormatMessage.mustBeString, 'Must be a string.');
      return null;
    }
    final found = enumByWire(values, value);
    if (found == null) {
      fail(
        path,
        FormatMessage.wordNotAllowed,
        '${showValue(value)} is not allowed here. Write one of: '
        '${values.map((v) => '"${v.wire}"').join(', ')}.',
      );
      return null;
    }
    return (found,);
  }

  /// Reads a number of the domain: an exact decimal string, refused before
  /// it is parsed when it is longer than [maxDecimalCharacters], and refused
  /// when its digits do not fit the 64-bit integer of the database.
  ///
  /// The string is read with `ExactDecimal.parse` of lib/core/numbers after
  /// the grammar of [canonicalDecimalPattern]; never with a `double`.
  Read<ExactDecimal> decimal(Object? value, String path) {
    if (value is num) {
      fail(
        path,
        FormatMessage.decimalAsNumber,
        'Write the number ${showValue(value)} as a string, such as "123.456": '
        'a JSON number is read as a binary floating point number, which is '
        'not exact.',
      );
      return null;
    }
    if (value is! String) {
      fail(
        path,
        FormatMessage.decimalNotString,
        'Must be a decimal number in a string, such as "123.456".',
      );
      return null;
    }
    if (value.length > maxDecimalCharacters) {
      fail(
        path,
        FormatMessage.decimalTooLong,
        'The decimal ${showValue(value)} has ${value.length} characters; a '
        'decimal of this format has at most $maxDecimalCharacters.',
      );
      return null;
    }
    final parsed = parseCanonicalDecimal(value);
    if (parsed == null) {
      fail(
        path,
        FormatMessage.decimalGrammar,
        '${showValue(value)} is not an exact decimal of this format: digits, '
        'then optionally a point and digits that do not end with 0, with no '
        'sign and no 0 in front of a whole number ("0.3", "7", "123.456").',
      );
      return null;
    }
    if (!parsed.fitsScaledInt(parsed.scale)) {
      fail(
        path,
        FormatMessage.decimalTooLarge,
        '${showValue(value)} has too many digits: without its point, they '
        'must fit the 64-bit integer in which the application stores a '
        'number.',
      );
      return null;
    }
    return (parsed,);
  }

  /// Reads an identifier of this file of one of [codes], and remembers it
  /// when [define] is true.
  Read<String> id(
    Object? value,
    String path,
    List<String> codes, {
    bool define = false,
  }) => crossId(value, path, fileId, codes, define: define);

  /// Reads an identifier of the file [file] of one of [codes].
  Read<String> crossId(
    Object? value,
    String path,
    String file,
    List<String> codes, {
    bool define = false,
  }) {
    if (value is! String) {
      fail(path, FormatMessage.mustBeString, 'Must be a string.');
      return null;
    }
    if (!isBlockId(value, file, codes)) {
      final shown = cutText(file);
      fail(
        path,
        FormatMessage.badIdentifier,
        '${showValue(value)} is not an identifier of this place: write '
        '${codes.map((c) => '$shown.$c').join(' or ')} and a number, '
        'such as $shown.${codes.first}1.',
      );
      return null;
    }
    if (define) defineId(value, path);
    return (value,);
  }

  /// Remembers that [value] is given at [path].
  void defineId(String value, String path) {
    final earlier = ids[value];
    if (earlier != null) {
      fail(
        path,
        FormatMessage.identifierTwice,
        'The identifier ${showValue(value)} is already given at $earlier.',
      );
    } else {
      ids[value] = path;
    }
  }

  /// Reads a list, each element with [read] at its own path. Returns null
  /// when the list cannot be read or when one element or more failed (their
  /// errors are kept), so that no check of the whole list runs on a list
  /// that lost elements.
  List<T>? list<T extends Object>(
    Object? value,
    String path,
    T? Function(Object? value, String path) read, {
    int minimum = 0,
  }) {
    if (value is! List<Object?>) {
      fail(path, FormatMessage.mustBeList, 'Must be a list […].');
      return null;
    }
    if (value.length < minimum) {
      fail(
        path,
        minimum == 1 ? FormatMessage.emptyList : FormatMessage.tooFewElements,
        minimum == 1
            ? 'Must hold at least one element.'
            : 'Must hold at least $minimum elements.',
      );
      return null;
    }
    final out = <T>[];
    var complete = true;
    for (var i = 0; i < value.length; i++) {
      final element = read(value[i], '$path[$i]');
      if (element == null) {
        complete = false;
      } else {
        out.add(element);
      }
    }
    return complete ? out : null;
  }

  /// Reads the optional list [key] of [o]: an absent key is an empty list,
  /// and null is returned as by [list].
  List<T>? listAt<T extends Object>(
    FormatObject o,
    String key,
    T? Function(Object? value, String path) read, {
    int minimum = 0,
  }) => o.has(key) ? list(o[key], o.at(key), read, minimum: minimum) : <T>[];

  /// Reads a text: one entry per language, the default language among them.
  Read<LocalizedText> text(Object? value, String path) {
    if (value is! Map<String, Object?>) {
      fail(
        path,
        FormatMessage.mustBeText,
        'Must be a text: an object with one entry per language, such as '
        '{"en": "…"}.',
      );
      return null;
    }
    final entries = <String, String>{};
    var ok = true;
    for (final MapEntry(:key, value: entry) in value.entries) {
      if (!formatLanguages.contains(key)) {
        fail(
          '$path.${showKey(key)}',
          FormatMessage.unknownLanguage,
          '${showValue(key)} is not a language of the application. Write one '
              'of: ${formatLanguages.join(', ')}.',
        );
        ok = false;
        continue;
      }
      final s = string(entry, '$path.$key');
      if (s == null) {
        ok = false;
      } else {
        entries[key] = s.$1;
      }
    }
    if (ok && !entries.containsKey(defaultLanguage)) {
      fail(
        path,
        FormatMessage.textWithoutDefaultLanguage,
        'The text has no entry in "$defaultLanguage", the default language '
        'of the file.',
      );
      ok = false;
    }
    return ok ? (LocalizedText(entries),) : null;
  }

  /// Reads a text, or null for "none".
  Read<LocalizedText?> textOrNone(Object? value, String path) =>
      value == null ? (null,) : text(value, path);

  /// Reads the sources of a limit, a rule, a duration or a formula. A
  /// shipped file gives at least one; an imported file's are not kept.
  List<SourceRef> sources(FormatObject o) {
    final refs = listAt(o, 'sources', (v, p) {
      final s = object(v, p, 'sourceRef', required: {'kind'});
      if (s == null) return null;
      final kind = word(s['kind'], s.at('kind'), SourceKind.values);
      final reference = s.has('reference')
          ? string(s['reference'], s.at('reference'))
          : (null,);
      if (kind == null || reference == null) return null;
      return SourceRef(kind.$1, reference.$1);
    });
    if (refs == null) return const [];
    if (!keepSources) {
      if (refs.isNotEmpty) droppedSources = true;
      return const [];
    }
    if (requireSources && refs.isEmpty) {
      fail(
        o.path,
        FormatMessage.missingSource,
        'A shipped file gives at least one source here: "sources": '
        '[{"kind": …}].',
      );
    }
    return refs;
  }
}
