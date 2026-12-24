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

// The words that the database and the checklist file format share.
//
// Where the database stores a word that comes from a checklist file or from
// the cell types file, it stores the word of the file format, exactly
// (docs/step-7/database.md, "One vocabulary with the file format";
// docs/step-7/checklist-format.md, "One vocabulary with the database").
// The two were written by two tasks that did not see each other: this test
// pins them together. A word renamed on one side only would otherwise be
// stored under one name and read under another.
//
// No domain value here: these are names of kinds, not limits.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart' as fmt;

List<String> wires(List<fmt.WireEnum> values) => [
  for (final value in values) value.wire,
];

/// The rows of the table of database.md: what, and its words in order.
Map<String, List<String>> tableOfTheDatabase() {
  final text = File('docs/step-7/database.md').readAsStringSync();
  final start = text.indexOf('## One vocabulary with the file format');
  expect(start, isNot(-1), reason: 'the section of database.md');
  final next = text.indexOf('\n## ', start + 1);
  final section = text.substring(start, next == -1 ? text.length : next);
  return {
    for (final line in section.split('\n'))
      if (line.startsWith('| The '))
        line.split('|')[1].trim(): [
          for (final match in RegExp(
            r'`([^`]+)`',
          ).allMatches(line.split('|')[2]))
            match[1]!,
        ],
  };
}

void main() {
  test('the words that the database stores under a CHECK are the words of '
      'the file format, in its order', () {
    expect(
      [for (final v in db.Origin.values) v.storageName],
      wires(fmt.ChecklistOrigin.values),
      reason: 'the origin of a checklist',
    );
    expect(
      [for (final v in db.DefinitionKind.values) v.storageName],
      wires(fmt.ListKind.values),
      reason: 'the kind of a list',
    );
    expect(
      [for (final v in db.CellTechnology.values) v.storageName],
      wires(fmt.CellKind.values),
      reason: 'the kind of a cell',
    );
    expect(
      [for (final v in db.LimitSide.values) v.storageName],
      wires(fmt.LimitSide.values),
      reason: 'the side of a limit',
    );
    expect(
      [for (final v in db.WarningLevel.values) v.storageName],
      wires(fmt.WarningLevel.values),
      reason: 'the level of a limit',
    );
  });

  test('the table of database.md gives every shared word as the file format '
      'writes it, the free text columns included', () {
    final table = tableOfTheDatabase();
    final format = <String, List<String>>{
      'The level of a limit or of a warning': wires(fmt.WarningLevel.values),
      'The side of a limit': wires(fmt.LimitSide.values),
      'The kind of a list': wires(fmt.ListKind.values),
      'The origin of a checklist (and of a model)': wires(
        fmt.ChecklistOrigin.values,
      ),
      'The kind of a cell': wires(fmt.CellKind.values),
      'The kind of the source of a limit': wires(fmt.SourceKind.values),
      'The unit of a number': wires(fmt.FormatUnit.values),
    };
    expect(table.keys.toSet(), format.keys.toSet());
    for (final MapEntry(:key, :value) in format.entries) {
      expect(table[key], value, reason: key);
    }
  });
}
