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

/// The readers of the objects that the three files share: the head of a
/// file, limits, rules, durations, hardware and the parts of a worksheet.
///
/// Pure Dart: no Flutter import.
library;

import 'dart:convert';

import '../../core/numbers/exact_decimal.dart';
import 'format_error.dart';
import 'format_model.dart';
import 'format_reader.dart';
import 'format_values.dart';
import 'json_duplicate_keys.dart';

/// The grammar of the name of a content sheet.
final RegExp sheetFilePattern = RegExp(r'^[a-z0-9][a-z0-9-]*\.md$');

/// The grammar of the fingerprint of a sealed sheet
/// (docs/content/FORMAT.md, "Sealing").
final RegExp fingerprintPattern = RegExp(r'^sha256:[0-9a-f]{64}$');

/// The grammar of a date.
final RegExp datePattern = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');

/// Parses [text] as JSON; adds the errors to [errors] and returns null when
/// it cannot. Before any other work it refuses a text longer than
/// [maxLength], a text that starts with a byte order mark, and a text that
/// nests deeper than [maxFormatDepth]; after parsing, a key written twice.
Object? parseFormatText(
  String text,
  List<FormatError> errors, {
  int? maxLength,
}) {
  if (maxLength != null && text.length > maxLength) {
    errors.add(
      FormatError(
        r'$',
        FormatMessage.tooLarge,
        'The file holds ${text.length} characters; at most $maxLength are '
            'accepted.',
      ),
    );
    return null;
  }
  if (text.startsWith('\uFEFF')) {
    errors.add(
      const FormatError(
        r'$',
        FormatMessage.byteOrderMark,
        'The file starts with a byte order mark (U+FEFF), which JSON does '
            'not allow: save the file without it.',
      ),
    );
    return null;
  }
  if (nestsDeeperThan(text, maxFormatDepth)) {
    errors.add(
      const FormatError(
        r'$',
        FormatMessage.tooDeep,
        'The file nests objects and lists deeper than $maxFormatDepth '
            'levels; a file of this format never does.',
      ),
    );
    return null;
  }
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException catch (e) {
    errors.add(
      FormatError(
        r'$',
        FormatMessage.notJson,
        'The file is not valid JSON: ${cutText(e.message)}'
            '${e.offset == null ? '' : ' (at character ${e.offset})'}.',
      ),
    );
    return null;
  }
  for (final path in findDuplicateKeys(text)) {
    errors.add(
      FormatError(
        path,
        FormatMessage.duplicateKey,
        'This key is written twice in its object; JSON keeps only the last '
        'one. Write it once.',
      ),
    );
  }
  return errors.isEmpty ? json : null;
}

/// Reads the head of a file of [kind]: format, version, kind and default
/// language. Returns the object of the file, or null when it cannot be read
/// further.
FormatObject? readHead(
  FormatReader r,
  Object? json,
  FileKind kind,
  String definition,
  Set<String> required,
) {
  if (json is! Map<String, Object?>) {
    r.fail(r'$', FormatMessage.fileNotObject, 'A file is a JSON object {…}.');
    return null;
  }
  if (json['format'] != formatName) {
    r.fail(
      r'$.format',
      FormatMessage.notThisFormat,
      'This is not a file of this application: its key "format" must be '
          '"$formatName".',
    );
    return null;
  }
  final version = json['formatVersion'];
  if (version is! int || version != formatVersion) {
    r.fail(
      r'$.formatVersion',
      FormatMessage.unsupportedVersion,
      'This application reads version $formatVersion of the format; this '
          'file says ${showValue(json['formatVersion'])}.',
    );
    return null;
  }
  if (json['kind'] != kind.wire) {
    r.fail(
      r'$.kind',
      FormatMessage.wrongFileKind,
      'A file of kind "${kind.wire}" is expected here; this file says '
          '${showValue(json['kind'])}.',
    );
    return null;
  }
  final o = r.object(json, r'$', definition, required: required);
  if (o == null) return null;
  final language = o['defaultLanguage'];
  if (language is! String || !formatLanguages.contains(language)) {
    r.fail(
      o.at('defaultLanguage'),
      FormatMessage.badDefaultLanguage,
      'The default language must be one of: ${formatLanguages.join(', ')}.',
    );
    return null;
  }
  r.defaultLanguage = language;
  return o;
}

/// Reads the key `sheet` of [o]. When [required] (a shipped file) and the
/// key is absent, the file is refused: a file shipped with the application
/// is generated from a content sheet (plan, gate 1), and only a sealed
/// sheet may ever count as validated by Arnaud.
SheetLink? readSheet(FormatReader r, FormatObject o, {required bool required}) {
  if (!o.has('sheet')) {
    if (required) {
      r.fail(
        o.path,
        FormatMessage.sheetMissing,
        'The key "sheet" is missing: a file shipped with the application is '
        'generated from a content sheet, and says whether it is a draft or '
        'sealed.',
      );
    }
    return null;
  }
  return r.clean(() {
    final s = r.object(
      o['sheet'],
      o.at('sheet'),
      'sheet',
      required: {'file', 'state'},
    );
    if (s == null) return null;
    final file = r.formed(
      s['file'],
      s.at('file'),
      sheetFilePattern,
      'the name of a content sheet, such as "sidewinder.md"',
      FormatMessage.sheetFileForm,
    );
    final state = r.word(s['state'], s.at('state'), SheetState.values);
    if (file == null || state == null) return null;
    if (state.$1 == SheetState.draft) {
      r.forbid(
        s,
        const ['fingerprint', 'validatedOn'],
        'in a draft: a draft has no seal',
        FormatMessage.draftWithSeal,
      );
      return SheetLink(file: file.$1, state: state.$1);
    }
    if (!r.need(
      s,
      const ['fingerprint', 'validatedOn'],
      'for a sealed sheet',
      FormatMessage.sealWithoutFingerprint,
    )) {
      return null;
    }
    final fingerprint = r.formed(
      s['fingerprint'],
      s.at('fingerprint'),
      fingerprintPattern,
      '"sha256:" and 64 hexadecimal digits in small letters',
      FormatMessage.fingerprintForm,
    );
    final date = r.formed(
      s['validatedOn'],
      s.at('validatedOn'),
      datePattern,
      'a date YYYY-MM-DD',
      FormatMessage.dateForm,
    );
    if (date != null && !isRealDate(date.$1)) {
      r.fail(
        s.at('validatedOn'),
        FormatMessage.notCalendarDate,
        '"${date.$1}" is not a date of the calendar.',
      );
    }
    if (fingerprint == null || date == null) return null;
    return SheetLink(
      file: file.$1,
      state: state.$1,
      fingerprint: fingerprint.$1,
      validatedOn: date.$1,
    );
  });
}

/// Whether [text], of the form YYYY-MM-DD, is a day of the calendar.
bool isRealDate(String text) {
  final year = int.parse(text.substring(0, 4));
  final month = int.parse(text.substring(5, 7));
  final day = int.parse(text.substring(8));
  // The number of months of the calendar is Dart's constant, not a number
  // written here (test/data/format/pure_dart_test.dart).
  if (year < 1 || month < 1 || month > DateTime.monthsPerYear || day < 1) {
    return false;
  }
  final d = DateTime.utc(year, month, day);
  return d.month == month && d.day == day;
}

/// Reads a hardware condition: "always", {"option": …} or {"notOption": …}.
Decided<Hardware>? readHardware(FormatReader r, Object? value, String path) =>
    r.decided<Hardware>(value, path, (v, p) {
      if (v == 'always') return (const AlwaysHardware(),);
      if (v is Map<String, Object?> && v.containsKey('notOption')) {
        final o = r.object(v, p, 'hardwareNotOption', required: {'notOption'});
        final id = o == null
            ? null
            : r.id(o['notOption'], o.at('notOption'), const ['O']);
        return id == null ? null : (OptionHardware(id.$1, present: false),);
      }
      if (v is Map<String, Object?>) {
        final o = r.object(v, p, 'hardwareOption', required: {'option'});
        final id = o == null
            ? null
            : r.id(o['option'], o.at('option'), const ['O']);
        return id == null ? null : (OptionHardware(id.$1, present: true),);
      }
      r.fail(
        p,
        FormatMessage.hardwareWrongType,
        'Must be "always", {"option": …} or {"notOption": …}.',
      );
      return null;
    });

/// What a limit may be at the place it is read.
final class LimitPlace {
  /// The forms allowed at a place.
  const LimitPlace({
    this.none = false,
    this.printed = false,
    this.hardware = false,
    this.part = false,
    this.numbers = true,
  });

  /// `{"none": true, "printed": …}` is allowed.
  final bool none;

  /// The key `printed` is allowed.
  final bool printed;

  /// The key `hardware` is allowed.
  final bool hardware;

  /// `{"part": …}` is allowed.
  final bool part;

  /// A bound or a tolerance is allowed.
  final bool numbers;
}

/// The open questions named on [o] (`"questions"`), allowed in a draft
/// only: `[]` when there is none, null after an error.
List<String>? readQuestions(FormatReader r, FormatObject o) {
  if (!o.has('questions')) return const [];
  if (!r.isDraft) {
    r.fail(
      o.at('questions'),
      FormatMessage.questionsOutsideDraft,
      'Open questions are named only in a draft file: a file generated '
      'from a sealed sheet, or made outside a sheet, has none.',
    );
    return null;
  }
  final questions = r.list(
    o['questions'],
    o.at('questions'),
    (v, p) => r.id(v, p, const ['Q'])?.$1,
    minimum: 1,
  );
  if (questions == null) return null;
  if (questions.toSet().length != questions.length) {
    r.fail(
      o.at('questions'),
      FormatMessage.questionTwice,
      'A question is named twice.',
    );
    return null;
  }
  return questions;
}

/// Reads a limit.
Limit? readLimit(
  FormatReader r,
  Object? value,
  String path,
  LimitPlace place,
) => r.clean(() {
  if (value is! Map<String, Object?>) {
    r.fail(path, FormatMessage.limitNotObject, 'A limit is an object {…}.');
    return null;
  }
  String? printed(FormatObject o) {
    if (!o.has('printed')) return null;
    if (!place.printed) {
      r.forbid(
        o,
        const ['printed'],
        'here: no printed limit is read here',
        FormatMessage.printedNotAllowed,
      );
      return null;
    }
    return r.string(o['printed'], o.at('printed'))?.$1;
  }

  Decided<Hardware>? hardware(FormatObject o) {
    if (!o.has('hardware')) return null;
    if (!place.hardware) {
      r.forbid(
        o,
        const ['hardware'],
        'on this limit',
        FormatMessage.limitHardwareNotAllowed,
      );
      return null;
    }
    return readHardware(r, o['hardware'], o.at('hardware'));
  }

  if (value.containsKey('undecided')) {
    final o = r.object(value, path, 'undecidedLimit');
    if (o == null) return null;
    final q = r.question(o['undecided'], o.at('undecided'));
    final p = printed(o);
    final h = hardware(o);
    return q == null ? null : UndecidedLimit(q, printed: p, hardware: h);
  }
  if (value.containsKey('none')) {
    final o = r.object(value, path, 'noLimit', required: {'none', 'printed'});
    if (o == null) return null;
    if (!place.none) {
      r.fail(
        path,
        FormatMessage.noneNotAllowed,
        '{"none": true} is allowed only after a printed limit of a row or '
        'of a worksheet column.',
      );
      return null;
    }
    if (o['none'] != true) {
      r.fail(o.at('none'), FormatMessage.noneNotTrue, 'Must be true.');
    }
    final p = printed(o);
    final h = hardware(o);
    final s = r.sources(o);
    return p == null ? null : NoLimit(printed: p, hardware: h, sources: s);
  }
  if (value.containsKey('part')) {
    final o = r.object(value, path, 'partLimit', required: {'part'});
    if (o == null) return null;
    if (!place.part) {
      r.fail(
        path,
        FormatMessage.partLimitNotAllowed,
        'A limit that names a part is allowed only on a level of quantity '
        '"linearity".',
      );
      return null;
    }
    final id = r.crossId(o['part'], o.at('part'), cellTypesFileId, const [
      'WP',
    ]);
    return id == null ? null : PartLimit(id.$1);
  }
  if (!place.numbers) {
    r.fail(
      path,
      FormatMessage.numberLimitNotAllowed,
      'A limit that judges a number belongs to the limits of the value it '
      'judges: here only {"none": true, …} or an undecided limit is allowed.',
    );
    return null;
  }
  final tolerance = value.containsKey('centre');
  final o = r.object(
    value,
    path,
    tolerance ? 'toleranceLimit' : 'boundLimit',
    required: tolerance
        ? const {'level', 'centre', 'distance', 'distanceRaises', 'unit'}
        : const {'level', 'side', 'numberRaises', 'number', 'unit'},
  );
  if (o == null) return null;
  final level = r.decided(
    o['level'],
    o.at('level'),
    (v, p) => r.word(v, p, WarningLevel.values),
  );
  final unit = r.decided(
    o['unit'],
    o.at('unit'),
    (v, p) => r.word(v, p, FormatUnit.values),
  );
  final p = printed(o);
  final h = hardware(o);
  final s = r.sources(o);
  if (tolerance) {
    final centre = r.decided(o['centre'], o.at('centre'), r.decimal);
    final distance = r.decided(o['distance'], o.at('distance'), r.decimal);
    final raises = r.decided(
      o['distanceRaises'],
      o.at('distanceRaises'),
      r.boolean,
    );
    if (level == null ||
        unit == null ||
        centre == null ||
        distance == null ||
        raises == null) {
      return null;
    }
    return ToleranceLimit(
      level: level,
      centre: centre,
      distance: distance,
      distanceRaises: raises,
      unit: unit,
      printed: p,
      hardware: h,
      sources: s,
    );
  }
  final side = r.decided(
    o['side'],
    o.at('side'),
    (v, p) => r.word(v, p, LimitSide.values),
  );
  final raises = r.decided(o['numberRaises'], o.at('numberRaises'), r.boolean);
  final number = r.decided(o['number'], o.at('number'), r.decimal);
  if (level == null ||
      unit == null ||
      side == null ||
      raises == null ||
      number == null) {
    return null;
  }
  return BoundLimit(
    level: level,
    side: side,
    numberRaises: raises,
    number: number,
    unit: unit,
    printed: p,
    hardware: h,
    sources: s,
  );
});

/// The unit a limit is written in, when it is known.
FormatUnit? limitUnit(Limit limit) => switch (limit) {
  BoundLimit(:final unit) || ToleranceLimit(:final unit) => unit.valueOrNull,
  _ => null,
};

/// Reads a rule between two answers; [codes] are the codes of the
/// identifiers it compares (values or columns).
AnswerRule? readRule(
  FormatReader r,
  Object? value,
  String path,
  List<String> codes,
) => r.clean(() {
  if (value is! Map<String, Object?>) {
    r.fail(path, FormatMessage.ruleNotObject, 'A rule is an object {…}.');
    return null;
  }
  String? printed(FormatObject o) =>
      o.has('printed') ? r.string(o['printed'], o.at('printed'))?.$1 : null;
  if (value.containsKey('undecided')) {
    final o = r.object(value, path, 'undecidedRule');
    if (o == null) return null;
    final q = r.question(o['undecided'], o.at('undecided'));
    final p = printed(o);
    return q == null ? null : UndecidedRule(q, printed: p);
  }
  final tolerance = value.containsKey('distance');
  final o = r.object(
    value,
    path,
    tolerance ? 'toleranceRule' : 'compareRule',
    required: tolerance
        ? const {
            'level',
            'first',
            'second',
            'distance',
            'distanceRaises',
            'unit',
          }
        : const {'level', 'first', 'side', 'equalRaises', 'second'},
  );
  if (o == null) return null;
  final level = r.decided(
    o['level'],
    o.at('level'),
    (v, p) => r.word(v, p, WarningLevel.values),
  );
  final first = r.decided(
    o['first'],
    o.at('first'),
    (v, p) => r.id(v, p, codes),
  );
  final second = r.decided(
    o['second'],
    o.at('second'),
    (v, p) => r.id(v, p, codes),
  );
  final p = printed(o);
  final s = r.sources(o);
  if (tolerance) {
    final distance = r.decided(o['distance'], o.at('distance'), r.decimal);
    final raises = r.decided(
      o['distanceRaises'],
      o.at('distanceRaises'),
      r.boolean,
    );
    final unit = r.decided(
      o['unit'],
      o.at('unit'),
      (v, p) => r.word(v, p, FormatUnit.values),
    );
    if (level == null ||
        first == null ||
        second == null ||
        distance == null ||
        raises == null ||
        unit == null) {
      return null;
    }
    return ToleranceRule(
      level: level,
      first: first,
      second: second,
      distance: distance,
      distanceRaises: raises,
      unit: unit,
      printed: p,
      sources: s,
    );
  }
  final side = r.decided(
    o['side'],
    o.at('side'),
    (v, p) => r.word(v, p, LimitSide.values),
  );
  final equal = r.decided(o['equalRaises'], o.at('equalRaises'), r.boolean);
  if (level == null ||
      first == null ||
      second == null ||
      side == null ||
      equal == null) {
    return null;
  }
  return CompareRule(
    level: level,
    first: first,
    side: side,
    equalRaises: equal,
    second: second,
    printed: p,
    sources: s,
  );
});

/// Reads a duration.
StepDuration? readDuration(
  FormatReader r,
  Object? value,
  String path,
) => r.clean(() {
  if (value is! Map<String, Object?>) {
    r.fail(
      path,
      FormatMessage.durationNotObject,
      'A duration is an object {…}.',
    );
    return null;
  }
  StepRole? forRole(FormatObject o) =>
      o.has('for') ? r.word(o['for'], o.at('for'), StepRole.values)?.$1 : null;
  if (value.containsKey('undecided')) {
    final o = r.object(value, path, 'undecidedDuration');
    if (o == null) return null;
    final q = r.question(o['undecided'], o.at('undecided'));
    final f = forRole(o);
    return q == null ? null : UndecidedDuration(q, forRole: f);
  }
  if (value.containsKey('default')) {
    final o = r.object(
      value,
      path,
      'defaultDuration',
      required: {'default', 'keepGoing'},
    );
    if (o == null) return null;
    if (o['default'] != true) {
      r.fail(o.at('default'), FormatMessage.defaultNotTrue, 'Must be true.');
    }
    final keep = r.decided(o['keepGoing'], o.at('keepGoing'), r.boolean);
    final f = forRole(o);
    final s = r.sources(o);
    return keep == null
        ? null
        : DefaultDuration(keepGoing: keep, forRole: f, sources: s);
  }
  final o = r.object(
    value,
    path,
    'timedDuration',
    required: {'number', 'unit', 'kind', 'keepGoing'},
  );
  if (o == null) return null;
  final number = r.decided(o['number'], o.at('number'), r.decimal);
  final unit = r.decided(
    o['unit'],
    o.at('unit'),
    (v, p) => r.word(v, p, DurationUnit.values),
  );
  final kind = r.decided(
    o['kind'],
    o.at('kind'),
    (v, p) => r.word(v, p, DurationKind.values),
  );
  final keep = r.decided(o['keepGoing'], o.at('keepGoing'), r.boolean);
  final f = forRole(o);
  final s = r.sources(o);
  if (number == null || unit == null || kind == null || keep == null) {
    return null;
  }
  if (number.valueOrNull?.isZero ?? false) {
    r.fail(
      o.at('number'),
      FormatMessage.zeroDuration,
      'A duration must be longer than zero.',
    );
    return null;
  }
  if (kind.valueOrNull == DurationKind.maximum && keep.valueOrNull == true) {
    r.fail(
      o.at('keepGoing'),
      FormatMessage.maximumKeepsGoing,
      'A maximum never offers "keep going" (REQUIREMENTS.md: "Where a '
      'duration is a maximum, the possibility to keep going is not '
      'offered."). Write "keepGoing": false.',
    );
    return null;
  }
  return TimedDuration(
    number: number,
    unit: unit,
    kind: kind,
    keepGoing: keep,
    forRole: f,
    sources: s,
  );
});

/// Reads the body of a worksheet part or of a column of a printed table.
/// [codes] are the codes of the identifiers a formula names; [place] says
/// which limits are allowed.
PartBody? readPartBody(
  FormatReader r,
  FormatObject o,
  String file,
  List<String> codes,
  LimitPlace place,
) => r.clean(() {
  if (!r.need(o, const ['filled'], 'here', FormatMessage.partWithoutFilled)) {
    return null;
  }
  final filled = r.decided(
    o['filled'],
    o.at('filled'),
    (v, p) => r.word(v, p, FilledBy.values),
  );
  if (filled == null) return null;
  final by = filled.valueOrNull;
  if (by == FilledBy.printed) {
    r.forbid(
      o,
      const ['holds', 'formula', 'shown'],
      'on a line that the form prints already filled',
      FormatMessage.printedPartKeys,
    );
    r.need(
      o,
      const ['content'],
      'on a line that the form prints',
      FormatMessage.printedPartWithoutContent,
    );
  } else {
    r.forbid(
      o,
      const ['content'],
      'unless "filled" is "printed"',
      FormatMessage.contentNotPrinted,
    );
    if (by != null) {
      r.need(
        o,
        const ['holds'],
        'unless "filled" is "printed"',
        FormatMessage.partWithoutHolds,
      );
    }
  }
  if (by == FilledBy.diver) {
    r.forbid(
      o,
      const ['formula', 'shown'],
      'on a part filled by the diver',
      FormatMessage.diverPartComputed,
    );
  }
  if (by == FilledBy.application) {
    r.need(
      o,
      const ['formula', 'shown'],
      'on a part filled by the application',
      FormatMessage.computedPartWithoutFormula,
    );
  }
  final content = r.decidedAt(o, 'content', r.text);
  final holds = r.decidedAt(o, 'holds', (v, p) {
    final h = r.object(v, p, 'holds', required: {'type', 'unit'});
    if (h == null) return null;
    final type = r.decided(
      h['type'],
      h.at('type'),
      (v, p) => r.word(v, p, PartType.values),
    );
    final unit = r.decided(
      h['unit'],
      h.at('unit'),
      (v, p) => v == null ? (null,) : r.word(v, p, FormatUnit.values),
    );
    if (by == FilledBy.diver) {
      r.need(
        h,
        const ['required'],
        'on a part filled by the diver',
        FormatMessage.diverPartWithoutRequired,
      );
    } else if (by != null) {
      r.forbid(
        h,
        const ['required', 'maxDecimals'],
        'unless the diver fills the part',
        FormatMessage.requiredNotDiver,
      );
    }
    final required = r.decidedAt(h, 'required', r.boolean);
    final max = h.has('maxDecimals')
        ? r.whole(h['maxDecimals'], h.at('maxDecimals'))
        : (null,);
    if (type == null || unit == null || max == null) return null;
    return (
      Holds(type: type, unit: unit, required: required, maxDecimals: max.$1),
    );
  });
  final formula = r.decidedAt(o, 'formula', (v, p) {
    final f = r.object(v, p, 'formula', required: {'dividend', 'divisor'});
    if (f == null) return null;
    final dividend = r.crossId(f['dividend'], f.at('dividend'), file, codes);
    final divisor = f['divisor'];
    String? part;
    ExactDecimal? number;
    if (divisor is Map<String, Object?>) {
      final d = r.object(
        divisor,
        f.at('divisor'),
        'divisorNumber',
        required: {'number'},
      );
      final n = d == null ? null : r.decimal(d['number'], d.at('number'));
      if (n == null) return null;
      if (n.$1.isZero) {
        r.fail(
          d!.at('number'),
          FormatMessage.zeroDivisor,
          'A formula never divides by zero.',
        );
        return null;
      }
      number = n.$1;
    } else {
      part = r.crossId(divisor, f.at('divisor'), file, codes)?.$1;
      if (part == null) return null;
    }
    // A formula has an origin, unless it is undecided: FORMAT.md, table
    // "Part", Formula "Origin: yes, unless QM", checked by check 17
    // (`needed`) of the sheets.
    final s = r.sources(f);
    if (dividend == null) return null;
    return (
      Formula(
        dividend: dividend.$1,
        divisorPart: part,
        divisorNumber: number,
        sources: s,
      ),
    );
  });
  final shown = r.decidedAt(o, 'shown', (v, p) {
    final s = r.object(v, p, 'shown', required: {'decimals', 'rounding'});
    if (s == null) return null;
    final decimals = r.decided(s['decimals'], s.at('decimals'), r.whole);
    final rounding = r.decided(
      s['rounding'],
      s.at('rounding'),
      (v, p) => r.word(v, p, Rounding.values),
    );
    if (decimals == null || rounding == null) return null;
    return (Shown(decimals: decimals, rounding: rounding),);
  });
  final unitKnown = holds?.valueOrNull?.unit.isKnown ?? false;
  final unit = holds?.valueOrNull?.unit.valueOrNull;
  final limits = r.listAt(o, 'limits', (v, p) {
    final limit = readLimit(r, v, p, place);
    final lu = limit == null ? null : limitUnit(limit);
    if (lu != null && unitKnown && lu != unit) {
      r.fail(
        '$p.unit',
        unit == null
            ? FormatMessage.partLimitUnitNone
            : FormatMessage.partLimitUnit,
        unit == null
            ? 'The limit is in ${lu.wire}, but the part holds a number '
                  'without unit: a limit judges a number in its own unit.'
            : 'The limit is in ${lu.wire}, but the part holds ${unit.wire}: '
                  'write the limit in the unit of what it judges.',
      );
      return null;
    }
    return limit;
  });
  if (limits == null) return null;
  return PartBody(
    filled: filled,
    content: content,
    holds: holds,
    formula: formula,
    shown: shown,
    limits: limits,
  );
});
