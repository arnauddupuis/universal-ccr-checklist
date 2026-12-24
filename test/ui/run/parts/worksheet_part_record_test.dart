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

// The table of a worksheet in a RECORD (lib/ui/run/parts/worksheet_part.dart;
// decision D65 (h); wave-2-review-p.md, "Should" 4): a record has no targets
// (nothing can be written in it: lib/data/repositories/run_view.dart,
// `RunRecord`), and the part drew no field for a slot whose target is null,
// so every millivolt typed in a past checklist would have been blank. In
// read-only mode a typed cell is drawn from its entry when its position
// holds one cell, target or not; for a run that takes input, nothing
// changes: no field where nothing can be saved.
//
// The worksheet is built as the runs repository builds it, on the shipped
// Sidewinder model and cell types (test/ui/run/parts/support/
// parts_fixtures.dart); the readings typed are INVENTED fixtures.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';
import 'package:universal_ccr_checklist/ui/run/parts/worksheet_part.dart';
import 'package:universal_ccr_checklist/ui/run/run_row_parts.dart';

import '../../../support/fake_runs_repository.dart';
import 'support/parts_fixtures.dart';

const _w1 = 'sidewinder.W1';
const _r11 = 'sidewinder.R11';
const _r42 = 'sidewinder.R42';
const _c1 = 'sidewinder.C1';
const _c3 = 'sidewinder.C3';

/// TEST FIXTURE, INVENTED: readings in air and in oxygen of three cells.
final Map<int, Map<String, ExactDecimal?>> _readings = {
  1: {_c1: ExactDecimal.parse('10.4'), _c3: ExactDecimal.parse('47.2')},
  2: {_c1: ExactDecimal.parse('11.3'), _c3: ExactDecimal.parse('50.6')},
  3: {_c1: ExactDecimal.parse('9.8'), _c3: ExactDecimal.parse('44.9')},
};

/// [sheet] as a record gives it: the same entries, positions and
/// judgements, and no target anywhere.
RunWorksheetView withoutTargets(RunWorksheetView sheet) => RunWorksheetView(
  worksheetId: sheet.worksheetId,
  title: sheet.title,
  columns: sheet.columns,
  lines: [
    for (final line in sheet.lines)
      RunWorksheetLine(
        position: line.position,
        cells: [
          for (final cell in line.cells)
            switch (cell) {
              RunWorksheetTyped(:final slot, :final atThisRow) =>
                RunWorksheetTyped(
                  RunValueSlot(
                    position: slot.position,
                    entry: slot.entry,
                    judgements: slot.judgements,
                  ),
                  atThisRow: atThisRow,
                ),
              final other => other,
            },
        ],
      ),
  ],
  shows: sheet.shows,
);

void main() {
  final shipped = Shipped.read();
  final cells = shipped.cellCount;
  late FixtureNumberField field;

  Future<void> show(
    WidgetTester tester,
    String rowId,
    RunWorksheetView sheet, {
    required bool readOnly,
  }) async {
    field = FixtureNumberField();
    final view = shipped.runView([
      shipped.rowView(rowId, worksheets: [sheet]),
    ]);
    await tester.pumpWidget(
      inApp(
        WorksheetPart(
          part: RunPartContext(
            run: view,
            row: view.rows.single,
            writes: RepositoryWrites(FakeRunsRepository()),
            numberField: field.build,
            readOnly: readOnly,
            keepGoing: RunKeepGoing(),
          ),
          sheet: sheet,
        ),
      ),
    );
    await tester.pump();
  }

  /// The requests of the number field for the column [columnId], by the
  /// position of their slot.
  Map<int, RunNumberFieldRequest> requestsOf(
    String columnId,
    RunWorksheetView sheet,
  ) {
    final i = sheet.columns.indexWhere((c) => c.columnId == columnId);
    final out = <int, RunNumberFieldRequest>{};
    for (final line in sheet.lines) {
      final slot = (line.cells[i] as RunWorksheetTyped).slot;
      for (final r in field.requests) {
        if (identical(r.slot, slot)) out[line.position.position] = r;
      }
    }
    return out;
  }

  for (final rowId in [_r11, _r42]) {
    testWidgets('$rowId of a record (no target): each reading typed in air '
        'and in oxygen is drawn at its cell from its entry, read-only, with '
        'the judgement of its slot', (tester) async {
      final sheet = withoutTargets(
        shipped.sheetView(rowId, _w1, readings: _readings),
      );
      await show(tester, rowId, sheet, readOnly: true);
      for (final column in [_c1, _c3]) {
        final asked = requestsOf(column, sheet);
        expect(asked.keys.toSet(), {for (var p = 1; p <= cells; p++) p});
        for (var p = 1; p <= cells; p++) {
          final request = asked[p]!;
          expect(request.readOnly, isTrue);
          expect(request.slot.target, isNull);
          expect(
            request.slot.entry,
            RunEntryNumber(_readings[p]![column]!),
            reason: '$column at cell $p',
          );
          expect(request.slot.position?.position, p);
        }
      }
      expect(field.requests.every((r) => r.readOnly), isTrue);
    });
  }

  testWidgets('a run that takes input: no field for a slot with no target '
      '(nothing would be saved), as before', (tester) async {
    final sheet = withoutTargets(
      shipped.sheetView(_r11, _w1, readings: _readings),
    );
    await show(tester, _r11, sheet, readOnly: false);
    expect(field.requests, isEmpty);
  });

  testWidgets('a record: a position with no cell gets no field, read-only or '
      'not', (tester) async {
    final sheet = withoutTargets(
      shipped.sheetView(_r42, _w1, readings: _readings, noCellAt: {2}),
    );
    await show(tester, _r42, sheet, readOnly: true);
    for (final r in field.requests) {
      expect(r.slot.position?.position, isNot(2));
    }
    expect(field.requests, isNotEmpty);
  });
}
