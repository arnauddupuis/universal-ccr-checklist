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

// Every text that the layer writes is stored exactly as it is given, or
// refused before anything is written; and a run closed by the layer always
// matches its own hash (docs/step-7/database.md, "The hash of a closed run";
// review of the hash, M1).
//
// SQLite stores UTF-8. Half of a character (a lone UTF-16 surrogate, as left
// by a text cut in the middle of an emoji) has no UTF-8 form, and would be
// stored as U+FFFD: what a diver typed would change without a word, and a
// reason of an abort hashed as given would never match the reason stored.
// A text that starts with U+FEFF is stored as given, but Dart's UTF-8 decoder
// drops that first character when the text is read back (review of the
// corrections, N1): it is refused too. The error never holds the text
// (decision D7; review of the corrections, N5).
//
// REQUIREMENTS.md, "Checklists": CHK-37 "An aborted checklist is kept in the
// history and is immutable like a completed one." and "a reason can be given
// (optional)".
//
// Every value is an invented TEST FIXTURE (support.dart).
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';

import '../immutability_test.dart' show rawOpen;
import 'run_hash_storage_test.dart' show everything;
import 'support.dart';

/// Texts that the database cannot give back as they are given, each with
/// what it is: half of a character, which SQLite would store as U+FFFD, or a
/// leading U+FEFF, which SQLite stores and Dart's UTF-8 decoder drops when
/// the text is read back (review of the corrections, N1).
final Map<String, String> halves = {
  'half of an emoji at the end': 'Invented \u{1F600}'.substring(0, 10),
  'a lone high surrogate': 'Invented \uD83D reason',
  'a lone low surrogate': 'Invented \uDE00 reason',
  'a pair in the wrong order': 'Invented \uDE00\uD83D',
  'a leading U+FEFF': '\uFEFFInvented reason',
};

/// [bad] inside the JSON text [json] (an object or an array that holds one
/// text, `%`), at the place where the database cannot keep it: a leading
/// U+FEFF before the whole JSON text, anything else inside the text.
String inJson(String bad, String json) => bad.startsWith('\uFEFF')
    ? '\uFEFF${json.replaceFirst('%', bad.substring(1))}'
    : json.replaceFirst('%', bad);

/// Texts that SQLite stores as they are, each with what it is.
const Map<String, String> whole = {
  'an emoji': 'Invented \u{1F600} reason',
  'a NUL': 'Invented \u0000 reason',
  'a line separator and a control character': 'Invented  \u0007',
  'quotes and a backslash': 'Invented "reason" \\',
  'U+FEFF inside the text': 'Invented \uFEFF reason',
  'U+FEFF at the end': 'Invented reason\uFEFF',
};

/// [text] with every ASCII letter replaced by the next one (z by a): a text
/// of the same length, with its surrogates and U+FEFF at the same places.
String twinOf(String text) => String.fromCharCodes([
  for (final c in text.codeUnits)
    if (c >= 0x61 && c <= 0x7A)
      0x61 + (c - 0x61 + 1) % 26
    else if (c >= 0x41 && c <= 0x5A)
      0x41 + (c - 0x41 + 1) % 26
    else
      c,
]);

/// The error that [write] fails with; fails the test when it succeeds.
Future<Object> _errorOf(Future<Object?> write) async {
  try {
    await write;
  } on Object catch (e) {
    return e;
  }
  fail('the write was not refused');
}

/// Refused with an [ArgumentError] about [name] that never holds the text
/// [bad], nor the visible part of it that every invented text starts with
/// (decision D7: what a diver typed stays out of errors and logs).
Matcher _refusedText(String name, String bad) => throwsA(
  isA<ArgumentError>()
      .having((e) => e.name, 'name', name)
      .having((e) => e.invalidValue, 'invalidValue', isNull)
      .having((e) => '$e', 'text', isNot(contains(bad)))
      .having((e) => '$e', 'text', isNot(contains('Invented')))
      .having((e) => '${e.message}', 'message', isNot(contains('Invented'))),
);

void main() {
  test('every text that the layer writes is refused, before anything is '
      'written, when it holds half of a character or starts with U+FEFF, '
      'with an error that does not hold the text', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    final run = await startInventedRun(db, s);
    final value = await db.saveValue(
      run,
      'invented.R1',
      'mv-air',
      subject: CellSubject(s.cellId),
      number: ExactDecimal.parse('9.50'),
    );
    final answer = (await db.answersOf(run)).single.id;
    final level = (await db.levelsOf(s.cellTypeId)).single.id!;
    for (final MapEntry(key: what, value: bad) in halves.entries) {
      Map<String, Future<Object?> Function()> writesOf(String bad) => {
        'modelKey': () => db.addModel(
          NewModel(
            modelKey: bad,
            name: 'n',
            origin: Origin.created,
            cellCounts: {3},
          ),
        ),
        'name': () => db.addModel(
          NewModel(
            modelKey: 'invented-k',
            name: bad,
            origin: Origin.created,
            cellCounts: {3},
          ),
        ),
        'hardwareOptions': () => db.addModel(
          NewModel(
            modelKey: 'invented-k',
            name: 'n',
            origin: Origin.created,
            cellCounts: {3},
            hardwareOptions: {bad},
          ),
        ),
        'unit name': () =>
            db.addUnit(NewUnit(modelId: s.modelId, name: bad, cellCount: 3)),
        'unit hardwareOptions': () => db.addUnit(
          NewUnit(
            modelId: s.modelId,
            name: 'u',
            cellCount: 3,
            hardwareOptions: {bad},
          ),
        ),
        'typeKey': () => db.addCellType(
          typeKey: bad,
          technology: CellTechnology.galvanic,
          levels: const [],
        ),
        for (final field in ['levelKey', 'quantity', 'unit'])
          field: () => db.addCellType(
            typeKey: 'invented-t',
            technology: CellTechnology.galvanic,
            levels: [
              CellTypeLevel(
                levelKey: field == 'levelKey' ? bad : 'l',
                scope: LevelScope.type,
                quantity: field == 'quantity' ? bad : 'q',
                limit: BoundLevel(
                  level: WarningLevel.info,
                  side: LimitSide.low,
                  numberRaisesLevel: false,
                  value: ExactDecimal.parse('1'),
                  unit: field == 'unit' ? bad : 'mV',
                ),
              ),
            ],
          ),
        'partKey': () => db.addCellType(
          typeKey: 'invented-t',
          technology: CellTechnology.galvanic,
          levels: [
            CellTypeLevel(
              levelKey: 'l',
              scope: LevelScope.type,
              quantity: 'q',
              limit: PartLevel(bad),
            ),
          ],
        ),
        for (final field in ['definitionKey', 'version', 'bodyJson'])
          field: () => db.addDefinition(
            NewDefinition(
              modelId: s.modelId,
              definitionKey: field == 'definitionKey' ? bad : 'invented-d',
              version: field == 'version' ? bad : '1',
              kind: DefinitionKind.checklist,
              origin: Origin.created,
              bodyJson: field == 'bodyJson' ? inJson(bad, '{"t": "%"}') : '{}',
            ),
          ),
        for (final field in ['diverName', 'cellTypesJson', 'appTextsJson'])
          'run $field': () => db.startRun(
            NewRun(
              unitId: s.unitId,
              definitionId: s.definitionId,
              date: CalendarDate(2026, 1, 2),
              origin: RunOrigin.app,
              diverName: field == 'diverName' ? bad : null,
              cellTypesJson: field == 'cellTypesJson'
                  ? inJson(bad, '["%"]')
                  : '[]',
              appTextsJson: field == 'appTextsJson'
                  ? inJson(bad, '["%"]')
                  : '[]',
            ),
          ),
        for (final field in RunTextField.values)
          field.name: () => db.saveRunText(run, field, bad),
        'stepKey': () => db.saveStepState(run, bad, StepState.passed),
        'timer stepKey': () => db.saveStepTimer(
          run,
          bad,
          startedAt: null,
          held: const Duration(seconds: 1),
        ),
        'value stepKey': () => db.saveValue(run, bad, 'v', text: 't'),
        'valueKey': () => db.saveValue(run, 'invented.R1', bad, text: 't'),
        'subject': () => db.saveValue(
          run,
          'invented.R2',
          'voltage',
          subject: BatterySubject(bad),
        ),
        'text': () => db.saveValue(run, 'invented.R1', 'mv-air', text: bad),
        for (final field in ['cause', 'limitKey', 'limit unit', 'source'])
          field: () => db.recordWarning(
            NewWarning(
              runId: run,
              level: WarningLevel.info,
              cause: field == 'cause' ? bad : 'invented-cause',
              answerId: answer,
              answerValueId: value,
              limit: AppliedLimit(
                limitKey: field == 'limitKey' ? bad : null,
                unit: field == 'limit unit' ? bad : null,
                source: field == 'source' ? bad : null,
              ),
            ),
          ),
        'reason': () => db.abortRun(run, reason: bad),
        'edit unit': () async => db.editLevel(
          level,
          BoundLevel(
            level: WarningLevel.info,
            side: LimitSide.low,
            numberRaisesLevel: false,
            value: ExactDecimal.parse('1'),
            unit: bad,
          ),
          shipped: await shippedAsStored(db, level),
        ),
        // The texts of the shipped rows that the seeding writes.
        for (final field in [
          'modelKey',
          'name',
          'hardwareOptions',
          'definitionKey',
          'version',
          'bodyJson',
          'typeKey',
          'cellTypeKey',
          'levelKey',
          'quantity',
          'unit',
          'partKey',
        ])
          'shipped $field': () => db.writeShippedContent(
            ShippedContentRows(
              models: [
                ShippedModelRow(
                  modelKey: field == 'modelKey' ? bad : 'invented-shipped',
                  name: field == 'name' ? bad : 'n',
                  cellCounts: {3},
                  hardwareOptions: {field == 'hardwareOptions' ? bad : 'o'},
                ),
              ],
              definitions: [
                ShippedDefinitionRow(
                  modelKey: field == 'modelKey' ? bad : 'invented-shipped',
                  definitionKey: field == 'definitionKey' ? bad : 'd',
                  version: field == 'version' ? bad : '1',
                  kind: DefinitionKind.checklist,
                  bodyJson: field == 'bodyJson'
                      ? inJson(bad, '{"t": "%"}')
                      : '{}',
                ),
              ],
              cellTypes: [
                ShippedCellTypeRow(
                  typeKey: field == 'typeKey' ? bad : 't',
                  technology: CellTechnology.galvanic,
                ),
              ],
              levels: [
                ShippedLevelRow(
                  levelKey: field == 'levelKey' ? bad : 'l',
                  scope: LevelScope.type,
                  cellTypeKey: field == 'cellTypeKey' ? bad : 't',
                  quantity: field == 'quantity' ? bad : 'q',
                  limit: BoundLevel(
                    level: WarningLevel.info,
                    side: LimitSide.low,
                    numberRaisesLevel: false,
                    value: ExactDecimal.parse('1'),
                    unit: field == 'unit' ? bad : 'mV',
                  ),
                ),
                ShippedLevelRow(
                  levelKey: 'l2',
                  scope: LevelScope.all,
                  cellTypeKey: null,
                  quantity: 'q',
                  limit: PartLevel(field == 'partKey' ? bad : 'p'),
                ),
              ],
            ),
          ),
      };
      final names = {
        'unit name': 'name',
        'unit hardwareOptions': 'hardwareOptions',
        'timer stepKey': 'stepKey',
        'value stepKey': 'stepKey',
        'limit unit': 'unit',
        'run diverName': 'diverName',
        'run cellTypesJson': 'cellTypesJson',
        'edit unit': 'unit',
        for (final field in [
          'modelKey',
          'name',
          'hardwareOptions',
          'definitionKey',
          'version',
          'bodyJson',
          'typeKey',
          'cellTypeKey',
          'levelKey',
          'quantity',
          'unit',
          'partKey',
        ])
          'shipped $field': field,
        'run appTextsJson': 'appTextsJson',
      };
      final before = everything(rawOpen(dir));
      final twins = writesOf(twinOf(bad));
      for (final MapEntry(key: field, value: write) in writesOf(bad).entries) {
        await expectLater(
          write(),
          _refusedText(names[field] ?? field, bad),
          reason: '$field, $what',
        );
        // The same refusal for a text that differs in every letter: the
        // error holds no part of the text (review of the corrections, N5).
        expect(
          '${await _errorOf(twins[field]!())}',
          '${await _errorOf(write())}',
          reason: '$field, $what',
        );
      }
      expect(everything(rawOpen(dir)), before, reason: what);
    }
    expect((await db.run(run))!.status, RunStatus.inProgress);
    await db.close();
  });

  test('CHK-37 an abort whose reason holds half of a character or starts '
      'with U+FEFF is refused, and the run stays in progress; a reason that SQLite can store is '
      'kept exactly, and the aborted run matches its hash', () async {
    final db = await openIn(testFolder());
    final s = await seed(db);
    final run = await startInventedRun(db, s);
    for (final MapEntry(key: what, value: bad) in halves.entries) {
      await expectLater(
        db.abortRun(run, reason: bad),
        _refusedText('reason', bad),
        reason: what,
      );
      final row = (await db.run(run))!;
      expect(row.status, RunStatus.inProgress, reason: what);
      expect(row.contentHash, isNull, reason: what);
    }
    await db.cancelRun(run);
    for (final MapEntry(key: what, value: good) in whole.entries) {
      final id = await startInventedRun(db, s);
      await db.saveRunText(id, RunTextField.notes, good);
      await db.saveValue(id, 'invented.R1', 'note', text: good);
      await db.abortRun(id, reason: good);
      final row = (await db.run(id))!;
      expect(row.abortReason, good, reason: what);
      expect(row.notes, good, reason: what);
      expect((await db.valuesOf(id)).single.text, good, reason: what);
      expect(await db.verifyRunHash(id), isNull, reason: what);
    }
    await db.close();
  });

  test('a run whose content the database changes while it is closed is not '
      'closed: the hash is checked against the run read back in the closing '
      'transaction, and a difference rolls the closing back', () async {
    final dir = testFolder();
    final db = await openIn(dir);
    final s = await seed(db);
    final run = await startInventedRun(db, s);
    await db.saveRunText(run, RunTextField.notes, 'Invented notes');
    // A tool goes behind the rules: in place of the one update that closes
    // a run, a trigger writes another reason and other notes.
    rawOpen(dir)
      ..execute('DROP TRIGGER runs_closed_no_update')
      ..execute(
        'CREATE TRIGGER invented_rewrite AFTER UPDATE OF status ON runs '
        "WHEN NEW.status <> 'in_progress' AND NEW.notes IS NOT 'rewritten' "
        "BEGIN UPDATE runs SET notes = 'rewritten', abort_reason = CASE WHEN "
        "NEW.status = 'aborted' THEN 'rewritten' END WHERE id = NEW.id; END",
      );
    final before = everything(rawOpen(dir));
    for (final close in <Future<void> Function()>[
      () => db.completeRun(run),
      () => db.abortRun(run, reason: 'Invented reason'),
    ]) {
      await expectLater(close(), throwsStateError);
      final row = (await db.run(run))!;
      expect(row.status, RunStatus.inProgress);
      expect(row.notes, 'Invented notes');
      expect(row.contentHash, isNull);
    }
    expect(everything(rawOpen(dir)), before);
    await db.close();
  });
}
