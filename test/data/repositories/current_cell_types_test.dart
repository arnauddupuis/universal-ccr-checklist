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

// The cell types file as it judges now, outside any run (milestone M4
// judges the age of the cells on the home screen with it): the levels of
// the installed application with the user's edits, exactly what a run
// started now freezes.
//
// TEST FIXTURES, INVENTED: the files of docs/step-7/rules.md, section 3, and
// every number and date here are made up; none is a limit of a real cell.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    show CellTypesFile;
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/data/repositories/current_cell_types.dart';
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/seeding.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';
import 'package:universal_ccr_checklist/rules/cell_age.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import '../../rules/support/trial.dart' as trial;
import '../db/support.dart' show openIn, testFolder;
import 'support.dart';
import '../db/support.dart' show shippedAsStored;

void main() {
  late LocalDatabase db;
  late ShippedContent content;
  late CurrentCellTypes current;

  setUp(() async {
    db = await openIn(testFolder());
    addTearDown(db.close);
    content = decodeShippedFiles(trialFiles());
    await seedShippedContent(db, content);
    current = DatabaseCurrentCellTypes(database: db, content: content);
  });

  Future<int> levelId(String key) async =>
      (await db.currentLevels()).singleWhere((l) => l.levelKey == key).id!;

  /// The file that a run started now freezes, read from its own row.
  Future<CellTypesFile> frozenByARunNow() async {
    final model = (await db.models()).singleWhere((m) => m.modelKey == 'trial');
    final unit = await db.addUnit(
      NewUnit(modelId: model.id, name: 'Invented unit', cellCount: 2),
    );
    final list = (await db.definitionsOf(model.id))
        .singleWhere((d) => d.definitionKey == 'trial.L1');
    final run = await RunStarter(database: db, content: content).start(
      unitId: unit,
      definitionId: list.id,
      date: CalendarDate(2024, 6, 15),
      origin: RunOrigin.app,
    );
    final frozen = decodeFrozenRun((await db.run(run))!).cellTypes;
    await db.cancelRun(run);
    return frozen;
  }

  test('without an edit: the shipped file, and what a run started now '
      'freezes', () async {
    final now = await current.asTheyApplyNow();
    expect(now, content.cellTypes);
    expect(now, await frozenByARunNow());
  });

  test('an edit of a level moves the judgement of the age of a cell, and the '
      'file is what a run started now freezes', () async {
    // An invented cell of the galvanic type CT21, installed 4 months before
    // the date judged. The invented level LV21 of CT21 is 7 months.
    final cell = RunCell(
      cellId: 1,
      position: 1,
      installationDate: CalendarDate(2024, 2, 15),
      manufacture: const MonthDate(2024, 1, 3),
    );
    final date = CalendarDate(2024, 6, 15);
    List<String> judged(CellTypesFile file) => [
      for (final w in judgeCellAge(
        cell,
        'cell-types.CT21',
        file,
        date,
      ).warnings)
        '${trial.summary(w)} ${w.limit.source?.wire} ${w.limit.editedByUser}',
    ];
    expect(judged(await current.asTheyApplyNow()), isEmpty);

    await db.editLevel(
      await levelId('cell-types.LV21'),
      BoundLevel(
        level: WarningLevel.critical,
        side: LimitSide.high,
        numberRaisesLevel: true,
        value: ExactDecimal.parse('4'),
        unit: 'months',
      ),
      shipped: await shippedAsStored(db, await levelId('cell-types.LV21')),
    );
    final edited = await current.asTheyApplyNow();
    expect(judged(edited), [
      'critical/cellAge/cell-types.LV21 @- c1 user true',
    ]);
    expect(edited, await frozenByARunNow());
    expect(edited, isNot(content.cellTypes));
    expect(
      edited,
      decodeCellTypesFileText(
        frozenCopiesOf(
          content,
          await db.currentLevels(),
          await db.cellTypes(),
        ).cellTypesJson,
      ).file,
    );
  });
}
