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

// LIN-22, REQUIREMENTS.md line 127: how a printed limit is read, on the
// SHIPPED files of assets/checklists (generated from the content sheets)
// and on the INVENTED trial file of docs/step-7/rules.md, section 3.
//
// The rules read the edge of a bound from the file (`numberRaises`, rules.md
// R1): the sheet writes it from the printed text, and lib/rules applies it
// exactly. This test holds both halves: every limit of a shipped file that
// carries the text it was printed with has the edge that line 127 gives for
// that text, and the rules raise at the number itself exactly when the edge
// says so. Every number is read from the files; the values judged are the
// numbers of the limits themselves.
//
// The trial file is an INVENTED fixture: its limit V1 "(30.55 to 52.6 mV)"
// is checked here; its limit V3 "(>6.35V)" is written with the number kept
// inside, which line 127 would not give for a printed ">", and is left out
// (it is no shipped value; the tables of rules.md, R5, are built on it).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/rules/limits.dart' show boundRaises;

import 'support/trial.dart' as trial;

const lin22 =
    'L127: "A printed limit is read as it is written: ">" or "<" leaves the '
    'number itself outside the limit, and "between", "min", "max" or "x to '
    'y" keep it inside."';

/// What line 127 gives for the printed text [printed]: true when the number
/// itself is outside the limit (it raises), false when it is kept inside,
/// null when the text holds none of the words of the line.
bool? _numberOutside(String printed) {
  final text = printed.toLowerCase();
  final strict = text.contains('>') || text.contains('<');
  final inclusive =
      text.contains('between') ||
      text.contains('min') ||
      text.contains('max') ||
      RegExp(r'\d\s+to\s+\d').hasMatch(text);
  expect(strict && inclusive, isFalse, reason: 'both readings: "$printed"');
  if (strict) return true;
  if (inclusive) return false;
  return null;
}

/// Every map of [json] that is a bound limit with a printed text.
Iterable<Map<String, Object?>> _printedBounds(Object? json) sync* {
  if (json is Map<String, Object?>) {
    if (json['printed'] is String &&
        json['number'] is String &&
        json['numberRaises'] is bool &&
        json['side'] is String) {
      yield json;
    }
    for (final v in json.values) {
      yield* _printedBounds(v);
    }
  } else if (json is List<Object?>) {
    for (final v in json) {
      yield* _printedBounds(v);
    }
  }
}

LimitSide _side(String wire) =>
    LimitSide.values.singleWhere((s) => s.name == wire);

void main() {
  // The title names only what this test proves (review of wave 4, task K1,
  // "Should" 2; decision D69 (d)): it holds the words that a shipped bound
  // prints, and no other. On 2026-12-10 the shipped files print ONE bound
  // with a word of the line, "(>1.25V)" (assets/checklists/sidewinder.json):
  // ">" is proven here; "x to y" is proven on the invented trial file, in
  // the next test; "<", "between", "min" and "max" are printed by no
  // shipped bound, so this test proves nothing of them until one is.
  test('LIN-22 $lin22: on the shipped files, every bound printed with a word '
      'of the line has the edge that the line gives for that word, and the '
      'rules raise at its number itself exactly when that edge says so; this '
      'proves only the words that a shipped bound prints', () {
    trial.expectQuoted(lin22);
    final files = Directory('assets/checklists')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    expect(files, isNotEmpty, reason: 'tools/check.sh generates them');
    var read = 0;
    for (final file in files) {
      for (final limit in _printedBounds(jsonDecode(file.readAsStringSync()))) {
        final printed = limit['printed']! as String;
        final outside = _numberOutside(printed);
        if (outside == null) continue;
        read++;
        final raises = limit['numberRaises']! as bool;
        expect(raises, outside, reason: '${file.path}: "$printed"');
        final number = ExactDecimal.parse(limit['number']! as String);
        expect(
          boundRaises(number, _side(limit['side']! as String), number, raises),
          outside,
          reason: '${file.path}: "$printed", the number itself',
        );
      }
    }
    expect(read, isPositive, reason: 'a shipped file prints such a limit');
  });

  test('LIN-22 $lin22 (the part "x to y" keep it inside): on the invented '
      'trial file, both ends of V1 "(30.55 to 52.6 mV)" raise nothing at '
      'their number, and the rules raise just past it', () {
    trial.expectQuoted(lin22);
    final limits = trial.Trial().v1Limits.cast<BoundLimit>();
    expect(limits, hasLength(2));
    for (final limit in limits) {
      final printed = limit.printed!;
      expect(_numberOutside(printed), isFalse, reason: printed);
      final number = limit.number.valueOrNull!;
      final side = limit.side.valueOrNull!;
      final raises = limit.numberRaises.valueOrNull!;
      expect(raises, isFalse, reason: printed);
      expect(boundRaises(number, side, number, raises), isFalse);
      // TEST FIXTURE, INVENTED: a step past the number.
      final step = ExactDecimal.parse('0.01');
      final past = side == LimitSide.low ? number - step : number + step;
      expect(boundRaises(past, side, number, raises), isTrue);
    }
  });
}
