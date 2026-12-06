/// The primitives of the strict decoder: objects with their keys, texts,
/// words, decimals, whole numbers, identifiers, undecided markers and the
/// errors with their paths.
///
/// Pure Dart: no Flutter import.
library;

import '../../core/numbers/exact_decimal.dart';
import 'format_error.dart';
import 'format_model.dart';
import 'format_values.dart';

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
  String at(String key) => '$path.$key';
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
    required this.defaultLanguage,
  });

  /// The identifier before the point of every identifier of the file.
  String fileId;

  /// Whether the file is a draft, so that undecided values are allowed.
  bool isDraft;

  /// Whether limits, rules and durations must give their sources: true for
  /// a shipped file. In any other file the sources are read and not kept,
  /// and [droppedSources] says that some were given.
  final bool requireSources;

  /// Whether a file that is not shipped gave sources, which were not kept.
  bool droppedSources = false;

  /// The language every text must hold.
  String defaultLanguage;

  /// The errors found.
  final List<FormatError> errors = [];

  /// Every identifier given, with the path where it was given.
  final Map<String, String> ids = {};

  /// Adds an error.
  void fail(String path, FormatErrorKind kind, String message) =>
      errors.add(FormatError(path, kind, message));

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
      fail(path, FormatErrorKind.wrongType, 'Must be an object {…}.');
      return null;
    }
    final allowed = formatObjectKeys[definition]!;
    var ok = true;
    for (final key in value.keys) {
      if (!allowed.contains(key)) {
        fail(
          '$path.$key',
          FormatErrorKind.unknownKey,
          'Unknown key "$key". The keys allowed here are: '
              '${(allowed.toList()..sort()).join(', ')}.',
        );
        ok = false;
      }
    }
    for (final key in required) {
      if (!value.containsKey(key)) {
        fail(path, FormatErrorKind.missingKey, 'The key "$key" is missing.');
        ok = false;
      }
    }
    return ok ? FormatObject(value, path) : null;
  }

  /// Refuses each of [keys] that [o] has, because [why].
  bool forbid(FormatObject o, Iterable<String> keys, String why) {
    var ok = true;
    for (final key in keys) {
      if (o.has(key)) {
        fail(
          o.at(key),
          FormatErrorKind.notAllowedHere,
          'The key "$key" is not allowed $why.',
        );
        ok = false;
      }
    }
    return ok;
  }

  /// Asks for each of [keys] in [o], because [why].
  bool need(FormatObject o, Iterable<String> keys, String why) {
    var ok = true;
    for (final key in keys) {
      if (!o.has(key)) {
        fail(
          o.path,
          FormatErrorKind.missingKey,
          'The key "$key" is missing: it is required $why.',
        );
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
        FormatErrorKind.undecidedOutsideDraft,
        'Undecided values are allowed only in a draft file: a file '
        'generated from a sealed sheet, or made outside a sheet, decides '
        'every value.',
      );
      return null;
    }
    if (value is! String) {
      fail(path, FormatErrorKind.wrongType, 'Must be a string.');
      return null;
    }
    if (!isBlockId(value, fileId, const ['Q'])) {
      fail(
        path,
        FormatErrorKind.badIdentifier,
        '"$value" is not a question of this file: write $fileId.Q and its '
        'number.',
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

  /// Reads a string that is not empty.
  Read<String> string(Object? value, String path) {
    if (value is! String) {
      fail(path, FormatErrorKind.wrongType, 'Must be a string.');
      return null;
    }
    if (value.trim().isEmpty) {
      fail(path, FormatErrorKind.badText, 'Must not be empty.');
      return null;
    }
    return (value,);
  }

  /// Reads a string of the form [pattern], described by [form].
  Read<String> formed(Object? value, String path, RegExp pattern, String form) {
    if (value is! String) {
      fail(path, FormatErrorKind.wrongType, 'Must be a string.');
      return null;
    }
    if (!pattern.hasMatch(value)) {
      fail(path, FormatErrorKind.badForm, '"$value" is not $form.');
      return null;
    }
    return (value,);
  }

  /// Reads true or false.
  Read<bool> boolean(Object? value, String path) {
    if (value is! bool) {
      fail(path, FormatErrorKind.wrongType, 'Must be true or false.');
      return null;
    }
    return (value,);
  }

  /// Reads a whole number of at least [minimum]. A number written with a
  /// point, such as 2.0, is refused.
  Read<int> whole(Object? value, String path, {int minimum = 0}) {
    if (value is! int) {
      fail(
        path,
        FormatErrorKind.wrongType,
        'Must be a whole number written without a point, such as 3.',
      );
      return null;
    }
    if (value < minimum) {
      fail(
        path,
        FormatErrorKind.outOfRange,
        'Must be $minimum or more; it is $value.',
      );
      return null;
    }
    return (value,);
  }

  /// Reads one of the words of [values].
  Read<T> word<T extends WireEnum>(Object? value, String path, List<T> values) {
    if (value is! String) {
      fail(path, FormatErrorKind.wrongType, 'Must be a string.');
      return null;
    }
    final found = enumByWire(values, value);
    if (found == null) {
      fail(
        path,
        FormatErrorKind.notAllowedWord,
        '"$value" is not allowed here. Write one of: '
        '${values.map((v) => '"${v.wire}"').join(', ')}.',
      );
      return null;
    }
    return (found,);
  }

  /// Reads a number of the domain: an exact decimal string.
  Read<ExactDecimal> decimal(Object? value, String path) {
    if (value is num) {
      fail(
        path,
        FormatErrorKind.notExactDecimal,
        'Write the number $value as a string, such as "1.25": a JSON number '
        'is read as a binary floating point number, which is not exact.',
      );
      return null;
    }
    if (value is! String) {
      fail(
        path,
        FormatErrorKind.wrongType,
        'Must be a decimal number in a string, such as "1.25".',
      );
      return null;
    }
    final parsed = parseCanonicalDecimal(value);
    if (parsed == null) {
      fail(
        path,
        FormatErrorKind.notExactDecimal,
        '"$value" is not an exact decimal of this format: digits, then '
        'optionally a point and digits that do not end with 0, with no sign '
        'and no 0 in front of a whole number ("0.3", "7", "12.75").',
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
      fail(path, FormatErrorKind.wrongType, 'Must be a string.');
      return null;
    }
    if (!isBlockId(value, file, codes)) {
      fail(
        path,
        FormatErrorKind.badIdentifier,
        '"$value" is not an identifier of this place: write '
        '${codes.map((c) => '$file.$c').join(' or ')} and a number, '
        'such as $file.${codes.first}1.',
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
        FormatErrorKind.duplicateIdentifier,
        'The identifier "$value" is already given at $earlier.',
      );
    } else {
      ids[value] = path;
    }
  }

  /// Reads a list, each element with [read]; the elements that fail are
  /// left out, and their errors kept.
  List<T>? list<T extends Object>(
    Object? value,
    String path,
    T? Function(Object? value, String path) read, {
    int minimum = 0,
  }) {
    if (value is! List<Object?>) {
      fail(path, FormatErrorKind.wrongType, 'Must be a list […].');
      return null;
    }
    if (value.length < minimum) {
      fail(
        path,
        FormatErrorKind.wrongCount,
        'Must hold at least $minimum element${minimum == 1 ? '' : 's'}.',
      );
      return null;
    }
    final out = <T>[];
    for (var i = 0; i < value.length; i++) {
      final element = read(value[i], '$path[$i]');
      if (element != null) out.add(element);
    }
    return out;
  }

  /// Reads the optional list [key] of [o]; an absent key is an empty list.
  List<T> listAt<T extends Object>(
    FormatObject o,
    String key,
    T? Function(Object? value, String path) read, {
    int minimum = 0,
  }) {
    if (!o.has(key)) return <T>[];
    return list(o[key], o.at(key), read, minimum: minimum) ?? <T>[];
  }

  /// Reads a text: one entry per language, the default language among them.
  Read<LocalizedText> text(Object? value, String path) {
    if (value is! Map<String, Object?>) {
      fail(
        path,
        FormatErrorKind.wrongType,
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
          '$path.$key',
          FormatErrorKind.unknownLanguage,
          '"$key" is not a language of the application. Write one of: '
              '${formatLanguages.join(', ')}.',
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
        FormatErrorKind.badText,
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

  /// Reads the sources of a limit, a rule or a duration; a shipped file
  /// gives at least one.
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
    if (!requireSources) {
      if (refs.isNotEmpty) droppedSources = true;
      return const [];
    }
    if (refs.isEmpty) {
      fail(
        o.path,
        FormatErrorKind.missingSource,
        'A shipped file gives at least one source here: "sources": '
        '[{"kind": …}].',
      );
    }
    return refs;
  }
}
