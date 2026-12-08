// PRE-44 and PRE-45, REQUIREMENTS.md lines 207 and 208, on the SHIPPED
// Sidewinder file (assets/checklists/sidewinder.json, generated from
// docs/content/sidewinder.md). The rows are found by what the file says of
// them (their role, the column they fill, the words of the quoted
// sentence), and their Protec places are read from the "Source:" lines of
// the sheet, never typed here. The sheet is a DRAFT, not validated: these
// tests hold what it says today.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'support/trial.dart' show expectQuoted;

const pre44 =
    'L207: "Two more steps are at their Protec place: the positive check, '
    'right after the oxygen flush, and the mouthpiece and mushroom valve '
    'check, among the assembly steps."';
const pre45 =
    'L208: "The negative and the positive check of the Sidewinder are a tick '
    'only: no field is added to record their PO2."';

final Map<String, Object?> _file =
    jsonDecode(File('assets/checklists/sidewinder.json').readAsStringSync())
        as Map<String, Object?>;
final List<String> _sheet = File(
  'docs/content/sidewinder.md',
).readAsLinesSync();

/// The rows of the one list of the file, in order.
List<Map<String, Object?>> _rows() {
  final list = (_file['lists']! as List<Object?>).single! as Map;
  return [
    for (final s in list['sections']! as List<Object?>)
      for (final r in (s! as Map)['rows']! as List<Object?>)
        (r! as Map).cast<String, Object?>(),
  ];
}

String _code(Map<String, Object?> row) => (row['id']! as String).split('.').last;

List<String> _roles(Map<String, Object?> row) =>
    [for (final r in row['roles'] as List<Object?>? ?? const []) r! as String];

/// The number n of the line "- Source: …, PROTEC S1.n" of the block of
/// [code] on the sheet; null when it has none.
int? _protecPlace(String code) {
  final at = _sheet.indexOf('#### $code');
  expect(at, isNonNegative, reason: 'no block $code');
  for (final line in _sheet.skip(at + 1).takeWhile((l) => !l.startsWith('#'))) {
    final m = RegExp(r'^- Source: [^,]+, PROTEC S1\.(\d+)$').firstMatch(line);
    if (m != null) return int.parse(m.group(1)!);
  }
  return null;
}

/// The id of the column of the worksheet whose part holds the millivolts in
/// oxygen, read from the shipped cell types file.
String _oxygenColumn() {
  final types =
      jsonDecode(File('assets/checklists/cell-types.json').readAsStringSync())
          as Map<String, Object?>;
  final parts = {
    for (final d in types['worksheetDefinitions']! as List<Object?>)
      for (final p in (d! as Map)['parts']! as List<Object?>)
        (p! as Map)['id'] as String: p as Map,
  };
  final columns = [
    for (final w in _file['worksheets']! as List<Object?>)
      for (final c in ((w! as Map)['columns']! as List<Object?>).cast<Map>())
        if (((parts[c['part']]?['holds'] as Map?)?['type']) ==
            'cellMillivoltsInOxygen')
          c['id'] as String,
  ];
  expect(columns, hasLength(1));
  return columns.single;
}

void main() {
  test('PRE-44 $pre44 (the positive check, right after the oxygen flush): '
      'the step of the positive check is the first step after the step of '
      'the oxygen flush, the step that fills the millivolts in oxygen, at '
      'the next Protec place', () {
    expectQuoted(pre44);
    final rows = _rows();
    final oxygen = _oxygenColumn();
    final flush = rows.indexWhere(
      (r) => [
        for (final f in r['fills'] as List<Object?>? ?? const [])
          ...(f! as Map)['columns']! as List<Object?>,
      ].contains(oxygen),
    );
    expect(flush, isNonNegative);
    final next = rows
        .skip(flush + 1)
        .firstWhere((r) => r['kind'] == 'step');
    expect(_roles(next), contains('positiveCheck'));
    final flushPlace = _protecPlace(_code(rows[flush]));
    expect(flushPlace, isNotNull);
    expect(_protecPlace(_code(next)), flushPlace! + 1);
  });

  test('PRE-44 $pre44 (the mouthpiece and mushroom valve check, among the '
      'assembly steps): its step stands between the Protec steps that come '
      'before and after it on the Protec sheet', () {
    expectQuoted(pre44);
    final rows = _rows();
    final steps = [
      for (final r in rows)
        if (r['kind'] == 'step') r,
    ];
    final valve = steps.indexWhere(
      (r) => ((r['text']! as Map)['en']! as String).toLowerCase().contains(
        'mushroom valve',
      ),
    );
    expect(valve, isNonNegative);
    final place = _protecPlace(_code(steps[valve]));
    expect(place, isNotNull, reason: 'a Protec step');
    expect(valve, isPositive);
    expect(valve, lessThan(steps.length - 1));
    expect(_protecPlace(_code(steps[valve - 1])), place! - 1);
    expect(_protecPlace(_code(steps[valve + 1])), place + 1);
  });

  test('PRE-45 $pre45: the negative and the positive check are steps with a '
      'tick, with no value and no column of a worksheet to fill', () {
    expectQuoted(pre45);
    final rows = _rows();
    for (final role in ['negativeCheck', 'positiveCheck']) {
      final row = rows.singleWhere((r) => _roles(r).contains(role));
      expect(row['kind'], 'step', reason: role);
      expect(row['tick'], isNotNull, reason: role);
      expect(row['tick'], isNot('none'), reason: role);
      expect(row['values'] as List<Object?>? ?? const [], isEmpty);
      expect(row['fills'] as List<Object?>? ?? const [], isEmpty);
    }
  });
}
