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

// A closed run must decode from its own row (decision D30): the one way the
// application starts a run builds its frozen copies, which decode, and keeps
// the run only when its row decodes; an edit of a level is made only in a
// unit of its quantity and never on the limit of a part, and applies to a
// run only while it is valid for the level as shipped (review of part b of
// the second wave, seeding S1 and S3, database S2 and S6; decision D31).
//
// Every number and text here is an invented TEST FIXTURE: none is a limit, a
// level or a text of a real rebreather.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/core/numbers/exact_decimal.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart'
    as format;
import 'package:universal_ccr_checklist/data/format/format_values.dart'
    show Known;
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/data/repositories/run_starter.dart';
import 'package:universal_ccr_checklist/data/seeding/frozen_copies.dart';
import 'package:universal_ccr_checklist/data/seeding/shipped_content.dart';

import '../db/support.dart' hide seed;
import 'seeding_test.dart' show definitionsOfModel, levelOf, modelOf, seedFiles;
import 'support.dart';

/// An invented edit of LV1, a level of millivolts in air: only its number
/// changes (decision D40 (i)), its warning level, side and edge are those of
/// the invented LV1.
BoundLevel _edit({String unit = 'mV', String value = '8.25'}) => BoundLevel(
  level: WarningLevel.info,
  side: LimitSide.low,
  numberRaisesLevel: false,
  value: ExactDecimal.parse(value),
  unit: unit,
);

/// The invented cell types file with its first level, LV1, changed: its
/// [quantity] and its [limit].
Map<String, Object?> _lv1As(String quantity, Object? limit) => mutate(
  mutate(cellTypesJson(), r'$.levels[0].quantity', quantity),
  r'$.levels[0].limit',
  limit,
);

/// A database seeded with the invented files, a unit of the model `trial`
/// and its list `trial.L1`.
class _Started {
  _Started(this.db, this.content, this.unit, this.definition);
  final LocalDatabase db;
  ShippedContent content;
  final int unit;
  final int definition;

  RunStarter get starter => RunStarter(database: db, content: content);

  /// Seeds [files] over the database, and keeps what they ship.
  Future<void> reseed(List<ShippedFile> files) async {
    final (seeded, _) = await seedFiles(db, files);
    content = seeded;
  }

  /// Starts a run through the one way, then reads it from its own row, and
  /// cancels it.
  Future<FrozenRun> runAndRead() async {
    final id = await starter.start(
      unitId: unit,
      definitionId: definition,
      date: CalendarDate(2026, 1, 2),
      origin: RunOrigin.app,
    );
    final frozen = decodeFrozenRun((await db.run(id))!);
    await db.cancelRun(id);
    return frozen;
  }
}

Future<_Started> _start() async {
  final db = await openIn(testFolder());
  addTearDown(db.close);
  final (content, _) = await seedFiles(db, inventedFiles());
  final trial = await modelOf(db, 'trial');
  final unit = await db.addUnit(
    NewUnit(modelId: trial.id, name: 'Invented unit', cellCount: 2),
  );
  final definition = (await definitionsOfModel(
    db,
    'trial',
  ))[('trial.L1', '2')]!;
  return _Started(db, content, unit, definition.id);
}

/// The level [id] of [frozen], as the run froze it.
format.CellLevel _frozenLevel(FrozenRun frozen, String id) =>
    frozen.cellTypes.levels.singleWhere((l) => l.id == id);

bool _isTheUsers(format.CellLevel level) =>
    level.limit.sources.length == 1 &&
    level.limit.sources.single.kind == format.SourceKind.user;

void main() {
  group('an edit of a level', () {
    test('is refused in a unit that its quantity does not allow (years or '
        'volts on millivolts), and on the limit of a part (the linearity '
        'level): nothing is written', () async {
      final s = await _start();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      final lv3 = await levelOf(s.db, 'cell-types.LV3');
      final before = await s.db.levels();
      await expectLater(
        s.db.editLevel(
          lv1.id!,
          _edit(unit: 'years'),
          shipped: await shippedAsStored(s.db, lv1.id!),
        ),
        throwsArgumentError,
      );
      await expectLater(
        s.db.editLevel(
          lv1.id!,
          _edit(unit: 'V'),
          shipped: await shippedAsStored(s.db, lv1.id!),
        ),
        throwsArgumentError,
      );
      await expectLater(
        s.db.editLevel(
          lv3.id!,
          _edit(unit: '%'),
          shipped: await shippedAsStored(s.db, lv3.id!),
        ),
        throwsArgumentError,
      );
      expect(await s.db.levels(), before);
      expect(
        _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV1')),
        isFalse,
      );
    });

    test('whose shipped quantity changes is kept in its row, as an edit, and '
        'applies to a run only while it is valid for the level as shipped; '
        'back to its quantity, it applies again', () async {
      final s = await _start();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      await s.db.editLevel(
        lv1.id!,
        _edit(),
        shipped: await shippedAsStored(s.db, lv1.id!),
      );
      expect(
        _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV1')),
        isTrue,
      );
      final shippedLimit =
          (cellTypesJson()['levels']! as List).first as Map<String, Object?>;
      await s.reseed(
        inventedFiles(
          cellTypes: _lv1As(
            'ageFromInstallation',
            mutate(
              shippedLimit['limit']! as Map<String, Object?>,
              r'$.unit',
              'months',
            ),
          ),
        ),
      );
      final kept = await levelOf(s.db, 'cell-types.LV1');
      expect(kept.edited, isTrue);
      expect(kept.limit, _edit());
      // The row keeps the quantity the edit was made for (review of the
      // correction round of part b, database B2).
      expect(kept.quantity, 'millivoltsInAir');
      final frozen = _frozenLevel(await s.runAndRead(), 'cell-types.LV1');
      expect(_isTheUsers(frozen), isFalse);
      expect(frozen, s.content.cellTypes.levels.first);
      await s.reseed(inventedFiles());
      expect(
        _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV1')),
        isTrue,
      );
    });

    test('whose level is now shipped as the limit of a part is kept in its '
        'row and does not apply', () async {
      final s = await _start();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      await s.db.editLevel(
        lv1.id!,
        _edit(),
        shipped: await shippedAsStored(s.db, lv1.id!),
      );
      await s.reseed(
        inventedFiles(
          cellTypes: _lv1As('linearity', {'part': 'cell-types.WP4'}),
        ),
      );
      expect((await levelOf(s.db, 'cell-types.LV1')).edited, isTrue);
      final frozen = _frozenLevel(await s.runAndRead(), 'cell-types.LV1');
      expect(frozen.limit, isA<format.PartLimit>());
      expect(frozen, s.content.cellTypes.levels.first);
    });

    test('whose shipped value became undecided is set aside: the run freezes '
        'the shipped level, undecided, and the edit stays in its row '
        '(decision D41 (d), which replaces the rule of review R4 of part b, '
        '"keeps the user\'s number")', () async {
      final s = await _start();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      await s.db.editLevel(
        lv1.id!,
        _edit(),
        shipped: await shippedAsStored(s.db, lv1.id!),
      );
      await s.reseed(
        inventedFiles(
          cellTypes: _lv1As('millivoltsInAir', und('cell-types.Q2')),
        ),
      );
      final stored = await levelOf(s.db, 'cell-types.LV1');
      expect(stored.edited, isTrue);
      expect(stored.limit, _edit());
      final frozen = _frozenLevel(await s.runAndRead(), 'cell-types.LV1');
      expect(_isTheUsers(frozen), isFalse);
      expect(frozen.limit, isA<format.UndecidedLimit>());
    });
  });

  group('an edit of a level belongs to the place it was made for (review of '
      'the correction round of part b, database B2)', () {
    final shippedLv1 =
        (cellTypesJson()['levels']! as List).first as Map<String, Object?>;

    /// The invented file with LV1 shipped for [cellType] and [quantity],
    /// with its shipped limit.
    List<ShippedFile> lv1For(Object? cellType, String quantity) =>
        inventedFiles(
          cellTypes: mutate(
            mutate(cellTypesJson(), r'$.levels[0].cellType', cellType),
            r'$.levels[0].quantity',
            quantity,
          ),
        );

    for (final (what, cellType, quantity) in [
      ('in millivolts in oxygen', shippedLv1['cellType'], 'millivoltsInOxygen'),
      ('for another cell type', 'cell-types.CT2', 'millivoltsInAir'),
      ('for all cell types', 'all', 'millivoltsInAir'),
    ]) {
      test('a level edited in millivolts in air for its cell type, then '
          'shipped $what: the row keeps the place of the edit, the run takes '
          'the shipped level; shipped back at the place of the edit, the '
          'edit applies again', () async {
        final s = await _start();
        final lv1 = await levelOf(s.db, 'cell-types.LV1');
        expect(lv1.quantity, 'millivoltsInAir');
        expect(lv1.scope, LevelScope.type);
        await s.db.editLevel(
          lv1.id!,
          _edit(),
          shipped: await shippedAsStored(s.db, lv1.id!),
        );
        final edited = await levelOf(s.db, 'cell-types.LV1');
        expect(
          _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV1')),
          isTrue,
        );
        await s.reseed(lv1For(cellType, quantity));
        // Only the place of the shipped level moved: the edit keeps its row
        // and its place.
        expect(await levelOf(s.db, 'cell-types.LV1'), edited);
        final frozen = _frozenLevel(await s.runAndRead(), 'cell-types.LV1');
        expect(_isTheUsers(frozen), isFalse);
        expect(frozen, s.content.cellTypes.levels.first);
        expect(frozen.quantity.wire, quantity);
        // A second start with the same files writes nothing.
        final (_, report) = await seedFiles(s.db, lv1For(cellType, quantity));
        expect(report.isEmpty, isTrue);
        await s.reseed(inventedFiles());
        expect(await levelOf(s.db, 'cell-types.LV1'), edited);
        final back = _frozenLevel(await s.runAndRead(), 'cell-types.LV1');
        expect(_isTheUsers(back), isTrue);
        expect(
          (back.limit as format.BoundLimit).number,
          Known(ExactDecimal.parse('8.25')),
        );
      });
    }

    test('a level whose cell type the sheet leaves undecided is not edited, '
        'also when its limit is decided: the layer refuses the edit, nothing '
        'is written, and a run freezes the shipped level; shipped later for a '
        'cell type, its number is edited there and applies (decisions D45 '
        '(h), D44 (l))', () async {
      final s = await _start();
      // LV4 with an invented decided bound: a level whose limit the sheet
      // leaves undecided is not edited (decision D40 (i)); its cell type
      // stays undecided.
      final decided = mutate(cellTypesJson(), r'$.levels[3].limit', {
        'level': 'info',
        'side': 'low',
        'numberRaises': false,
        'number': '30',
        'unit': 'mV',
        'sources': src(),
      });
      await s.reseed(inventedFiles(cellTypes: decided));
      final lv4 = await levelOf(s.db, 'cell-types.LV4');
      expect(lv4.scope, LevelScope.undecided);
      final before = await s.db.levels();
      await expectLater(
        s.db.editLevel(
          lv4.id!,
          _edit(),
          shipped: await shippedAsStored(s.db, lv4.id!),
        ),
        throwsA(
          isA<RefusalException>().having(
            (e) => e.refusal,
            'refusal',
            Refusal.levelNotDecided,
          ),
        ),
      );
      expect(await s.db.levels(), before);
      expect(
        _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV4')),
        isFalse,
      );
      await s.reseed(
        inventedFiles(
          cellTypes: mutate(decided, r'$.levels[3].cellType', 'cell-types.CT1'),
        ),
      );
      await s.db.editLevel(
        lv4.id!,
        _edit(),
        shipped: await shippedAsStored(s.db, lv4.id!),
      );
      expect(
        _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV4')),
        isTrue,
      );
    });

    test(
      'a level edited for its cell type, and one edited for all cell '
      'types, then shipped with its cell type undecided: each edit is left '
      'aside and the run takes the shipped level (review of the second '
      'correction round of part b, seeding and start-up, finding 5)',
      () async {
        // How the invented file writes a cell type that the sheet leaves
        // undecided: as it ships LV4.
        final undecided =
            ((cellTypesJson()['levels']! as List)[3]
                as Map<String, Object?>)['cellType'];
        for (final (cellType, scope) in [
          (shippedLv1['cellType'], LevelScope.type),
          ('all', LevelScope.all),
        ]) {
          final s = await _start();
          expect(
            (await levelOf(s.db, 'cell-types.LV4')).scope,
            LevelScope.undecided,
          );
          await s.reseed(lv1For(cellType, 'millivoltsInAir'));
          final lv1 = await levelOf(s.db, 'cell-types.LV1');
          expect(lv1.scope, scope);
          expect(lv1.quantity, 'millivoltsInAir');
          await s.db.editLevel(
            lv1.id!,
            _edit(),
            shipped: await shippedAsStored(s.db, lv1.id!),
          );
          expect(
            _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV1')),
            isTrue,
          );
          final edited = await levelOf(s.db, 'cell-types.LV1');
          // Only the cell type moves; the quantity stays.
          await s.reseed(lv1For(undecided, 'millivoltsInAir'));
          expect(await levelOf(s.db, 'cell-types.LV1'), edited);
          final frozen = _frozenLevel(await s.runAndRead(), 'cell-types.LV1');
          expect(_isTheUsers(frozen), isFalse, reason: '$scope');
          expect(frozen, s.content.cellTypes.levels.first);
        }
      },
    );

    test('an edit retired with its level, then shipped again at its place, '
        'is no longer retired and applies again', () async {
      final s = await _start();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      await s.db.editLevel(
        lv1.id!,
        _edit(),
        shipped: await shippedAsStored(s.db, lv1.id!),
      );
      await s.reseed(
        inventedFiles(
          cellTypes: mutate(
            cellTypesJson(),
            r'$.levels',
            (cellTypesJson()['levels']! as List).skip(1).toList(),
          ),
        ),
      );
      expect((await levelOf(s.db, 'cell-types.LV1')).retired, isTrue);
      await s.reseed(inventedFiles());
      final again = await levelOf(s.db, 'cell-types.LV1');
      expect(again.retired, isFalse);
      expect(again.edited, isTrue);
      expect(
        _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV1')),
        isTrue,
      );
    });
  });

  group('an edit that the checklist file format cannot write (review of the '
      'correction round of part b, database B1)', () {
    test('is refused by editLevel before anything is stored, with an error '
        'that does not hold the number: a bound with a sign, a tolerance '
        'whose distance or centre has a sign, and numbers with more '
        'characters than the format allows; a run still starts', () async {
      final s = await _start();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      final before = await s.db.levels();
      ToleranceLevel tolerance({
        String centre = '9.00',
        String distance = '1',
      }) => ToleranceLevel(
        level: WarningLevel.critical,
        centre: ExactDecimal.parse(centre),
        distance: ExactDecimal.parse(distance),
        distanceRaisesLevel: true,
        unit: 'mV',
      );
      // A scale that the database stores but that the format cannot write:
      // 42 characters.
      final tooLong = '0.${'0' * 39}1';
      for (final limit in <LevelLimit>[
        _edit(value: '-5'),
        tolerance(distance: '-1'),
        tolerance(centre: '-9'),
        _edit(value: tooLong),
        tolerance(distance: tooLong),
      ]) {
        await expectLater(
          s.db.editLevel(
            lv1.id!,
            limit,
            shipped: await shippedAsStored(s.db, lv1.id!),
          ),
          throwsA(
            isA<ArgumentError>().having(
              (e) => '$e',
              'text',
              isNot(contains(RegExp(r'-\d|0{39}'))),
            ),
          ),
          reason: '$limit',
        );
      }
      expect(await s.db.levels(), before);
      expect(
        _isTheUsers(_frozenLevel(await s.runAndRead(), 'cell-types.LV1')),
        isFalse,
      );
    });

    test('a stored edit that the format cannot write is reported by '
        'frozenCopiesOf as a FrozenCopiesException, never a raw error, and '
        'no run starts', () async {
      final s = await _start();
      final lv1 = await levelOf(s.db, 'cell-types.LV1');
      final cellTypes = await s.db.cellTypes();
      // An edit applies only where the shipped level has its form (decision
      // D41 (d)): the bound against the invented LV1, a bound; the tolerance
      // against LV1 shipped as an invented tolerance.
      final other = await openIn(testFolder());
      addTearDown(other.close);
      final asTolerance = await seedFiles(
        other,
        inventedFiles(
          cellTypes: _lv1As('millivoltsInAir', {
            'level': 'critical',
            'centre': '9.5',
            'distance': '1',
            'distanceRaises': true,
            'unit': 'mV',
            'sources': src(),
          }),
        ),
      );
      for (final (content, limit) in <(ShippedContent, LevelLimit)>[
        (s.content, _edit(value: '-5')),
        (
          asTolerance.$1,
          ToleranceLevel(
            level: WarningLevel.critical,
            centre: ExactDecimal.parse('9.00'),
            distance: ExactDecimal.parse('-1'),
            distanceRaisesLevel: true,
            unit: 'mV',
          ),
        ),
      ]) {
        // As another tool or an older version could have stored it.
        final stored = CellTypeLevel(
          id: lv1.id,
          levelKey: lv1.levelKey,
          scope: lv1.scope,
          cellTypeId: lv1.cellTypeId,
          quantity: lv1.quantity,
          limit: limit,
          edited: true,
        );
        expect(
          () => frozenCopiesOf(content, [stored], cellTypes),
          throwsA(
            isA<FrozenCopiesException>()
                .having((e) => e.notWritten, 'notWritten', isNotNull)
                .having((e) => e.errors, 'errors', isEmpty)
                .having(
                  (e) => '$e',
                  'text',
                  isNot(contains(RegExp(r'-\d|0{39}'))),
                ),
          ),
          reason: '$limit',
        );
      }
      expect(await s.db.runInProgress(), isNull);
    });
  });

  test('a tolerance edited by the user, and an edit over a sealed cell types '
      'file, are frozen in a run that decodes', () async {
    final s = await _start();
    // LV1 shipped as an invented tolerance: an edit changes its numbers only
    // (decision D40 (i)), so a tolerance is edited where one is shipped.
    await s.reseed(
      inventedFiles(
        cellTypes: _lv1As('millivoltsInAir', {
          'level': 'critical',
          'centre': '9.5',
          'distance': '1',
          'distanceRaises': true,
          'unit': 'mV',
          'sources': src(),
        }),
      ),
    );
    final lv1 = await levelOf(s.db, 'cell-types.LV1');
    final tolerance = ToleranceLevel(
      level: WarningLevel.critical,
      centre: ExactDecimal.parse('9.00'),
      distance: ExactDecimal.parse('0.75'),
      distanceRaisesLevel: true,
      unit: 'mV',
    );
    await s.db.editLevel(
      lv1.id!,
      tolerance,
      shipped: await shippedAsStored(s.db, lv1.id!),
    );
    final frozen = _frozenLevel(await s.runAndRead(), 'cell-types.LV1');
    expect(_isTheUsers(frozen), isTrue);
    expect(frozen.limit, isA<format.ToleranceLimit>());
    expect(
      (frozen.limit as format.ToleranceLimit).distance,
      Known(ExactDecimal.parse('0.75')),
    );
    // A sealed cell types file with nothing undecided, INVENTED, whose one
    // level the user edits: the copy with the user's level still decodes.
    final sealed = {
      ...head('cellTypes', sheet: sealedSheet('cell-types.md')),
      'version': 1,
      'cellTypes': [
        {
          'id': 'cell-types.CT1',
          'name': txt('Invented galvanic type'),
          'kind': 'galvanic',
        },
      ],
      'levels': [
        mutate(
          (cellTypesJson()['levels']! as List).first as Map<String, Object?>,
          r'$.limit.sources',
          src('printed'),
        ),
      ],
      'worksheetDefinitions': <Object?>[],
      'generalRules': <Object?>[],
    };
    final texts = {
      ...head('appTexts', sheet: sealedSheet('app-texts.md')),
      'version': 1,
      'texts': [
        {'id': 'app-texts.TX1', 'text': txt('Invented notice.')},
      ],
    };
    final db = await openIn(testFolder());
    addTearDown(db.close);
    final (content, _) = await seedFiles(
      db,
      inventedFiles(
        cellTypes: sealed,
        appTexts: texts,
        models: {'mini.json': sealedModelJson()},
      ),
    );
    expect(content.cellTypes.sheetStatus, format.SheetStatus.sealed);
    final level = await levelOf(db, 'cell-types.LV1');
    await db.editLevel(
      level.id!,
      _edit(),
      shipped: await shippedAsStored(db, level.id!),
    );
    final mini = await modelOf(db, 'mini');
    final unit = await db.addUnit(
      NewUnit(
        modelId: mini.id,
        name: 'Invented unit',
        cellCount: mini.cellCounts.first,
      ),
    );
    final list = (await db.definitionsOf(mini.id))
        .firstWhere((d) => d.kind == DefinitionKind.checklist);
    final id = await RunStarter(database: db, content: content).start(
      unitId: unit,
      definitionId: list.id,
      date: CalendarDate(2026, 1, 2),
      origin: RunOrigin.app,
    );
    final read = decodeFrozenRun((await db.run(id))!);
    expect(read.cellTypes.sheetStatus, format.SheetStatus.sealed);
    expect(_isTheUsers(_frozenLevel(read, 'cell-types.LV1')), isTrue);
  });

  test('the levels that apply now leave the retired ones out; levels() '
      'keeps them, with their edits', () async {
    final s = await _start();
    final lv5 = await levelOf(s.db, 'cell-types.LV5');
    await s.db.editLevel(
      lv5.id!,
      BoundLevel(
        level: WarningLevel.info,
        side: LimitSide.high,
        numberRaisesLevel: true,
        value: ExactDecimal.parse('1'),
        unit: 'years',
      ),
      shipped: await shippedAsStored(s.db, lv5.id!),
    );
    await s.reseed(
      inventedFiles(
        cellTypes: mutate(
          cellTypesJson(),
          r'$.levels',
          (cellTypesJson()['levels']! as List).take(4).toList(),
        ),
      ),
    );
    final all = await s.db.levels();
    final current = await s.db.currentLevels();
    expect(
      all.singleWhere((l) => l.levelKey == 'cell-types.LV5').retired,
      isTrue,
    );
    expect(current.map((l) => l.levelKey), isNot(contains('cell-types.LV5')));
    expect(current, [
      for (final l in all)
        if (!l.retired) l,
    ]);
    expect(current.map((l) => l.levelKey), [
      for (final l in s.content.cellTypes.levels) l.id,
    ]);
  });

  test('the copies that do not decode are refused before a run starts: '
      'FrozenCopiesException, nothing written', () async {
    final s = await _start();
    final broken = ShippedContent(
      cellTypes: s.content.cellTypes,
      cellTypesText: s.content.cellTypesText,
      appTexts: s.content.appTexts,
      appTextsText: '{"invented": "not a texts file"}',
      models: s.content.models,
    );
    expect(
      () => frozenCopiesOf(broken, const [], const []),
      throwsA(isA<FrozenCopiesException>()),
    );
    await expectLater(
      RunStarter(database: s.db, content: broken).start(
        unitId: s.unit,
        definitionId: s.definition,
        date: CalendarDate(2026, 1, 2),
        origin: RunOrigin.app,
      ),
      throwsA(isA<FrozenCopiesException>()),
    );
    expect(await s.db.runInProgress(), isNull);
    expect('${FrozenCopiesException(const [])}', 'FrozenCopiesException()');
  });

  test(
    'a run whose row does not decode is not kept: FrozenRunException, '
    'nothing written; a run on a retired list is refused as retired',
    () async {
      final s = await _start();
      final trial = await modelOf(s.db, 'trial');
      final created = await s.db.addDefinition(
        NewDefinition(
          modelId: trial.id,
          definitionKey: 'trial.L1',
          version: '1',
          kind: DefinitionKind.checklist,
          origin: Origin.created,
          bodyJson: '{"invented": "not a model file"}',
        ),
      );
      await expectLater(
        s.starter.start(
          unitId: s.unit,
          definitionId: created,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
        ),
        throwsA(isA<FrozenRunException>()),
      );
      expect(await s.db.runInProgress(), isNull);
      expect(await s.db.runsOf(s.unit), isEmpty);
      // The older version of a shipped list, retired by the seeding.
      await s.reseed(
        inventedFiles(
          models: {
            'trial.json': mutate(fullModelJson(), r'$.lists[0].version', 3),
            'mini.json': sealedModelJson(),
          },
        ),
      );
      await expectLater(
        s.starter.start(
          unitId: s.unit,
          definitionId: s.definition,
          date: CalendarDate(2026, 1, 2),
          origin: RunOrigin.app,
        ),
        throwsA(
          isA<ConstraintViolationException>().having(
            (e) => e.kind,
            'kind',
            ConstraintKind.retired,
          ),
        ),
      );
      expect(await s.db.runInProgress(), isNull);
    },
  );

  test('a run is decoded by the reader of the format version written in its '
      'own copies: a copy of a version this application has no reader for is '
      'a FrozenRunException, never a crash (decision D31)', () async {
    final s = await _start();
    final id = await s.starter.start(
      unitId: s.unit,
      definitionId: s.definition,
      date: CalendarDate(2026, 1, 2),
      origin: RunOrigin.app,
    );
    final row = (await s.db.run(id))!;
    expect(decodeFrozenRun(row).list.id, 'trial.L1');
    String later(String text) {
      expect(text, contains('"formatVersion": 1'));
      return text.replaceFirst('"formatVersion": 1', '"formatVersion": 2');
    }

    RunRow withCopies({String? definition, String? cellTypes, String? texts}) =>
        RunRow(
          id: row.id,
          unitId: row.unitId,
          definitionId: row.definitionId,
          definitionKey: row.definitionKey,
          status: row.status,
          abortReason: row.abortReason,
          date: row.date,
          time: row.time,
          diverName: row.diverName,
          origin: row.origin,
          notes: row.notes,
          location: row.location,
          buddy: row.buddy,
          definitionJson: definition ?? row.definitionJson,
          cellTypesJson: cellTypes ?? row.cellTypesJson,
          appTextsJson: texts ?? row.appTextsJson,
          altered: row.altered,
          definitionOrigin: row.definitionOrigin,
          unitCellCount: row.unitCellCount,
          unitHardwareOptions: row.unitHardwareOptions,
          contentHash: row.contentHash,
          contentHashForm: row.contentHashForm,
          startedAt: row.startedAt,
          lastChangedAt: row.lastChangedAt,
        );
    for (final copy in [
      withCopies(definition: later(row.definitionJson)),
      withCopies(cellTypes: later(row.cellTypesJson)),
      withCopies(texts: later(row.appTextsJson)),
    ]) {
      expect(
        () => decodeFrozenRun(copy),
        throwsA(
          isA<FrozenRunException>()
              .having(
                (e) => e.problem,
                'problem',
                FrozenRunProblem.unknownFormatVersion,
              )
              .having((e) => '$e', 'text', contains('unknownFormatVersion')),
        ),
      );
    }
    // A copy that does not say its version is read by the reader of version
    // 1, which says what is wrong.
    expect(
      () => decodeFrozenRun(withCopies(texts: '[]')),
      throwsA(
        isA<FrozenRunException>().having(
          (e) => e.problem,
          'problem',
          FrozenRunProblem.refused,
        ),
      ),
    );
    expect(
      () => decodeFrozenRun(withCopies(definition: '[' * 200)),
      throwsA(isA<FrozenRunException>()),
    );
    // A list that its copy does not hold.
    final other = RunRow(
      id: row.id,
      unitId: row.unitId,
      definitionId: row.definitionId,
      definitionKey: 'trial.L99',
      status: row.status,
      abortReason: row.abortReason,
      date: row.date,
      time: row.time,
      diverName: row.diverName,
      origin: row.origin,
      notes: row.notes,
      location: row.location,
      buddy: row.buddy,
      definitionJson: row.definitionJson,
      cellTypesJson: row.cellTypesJson,
      appTextsJson: row.appTextsJson,
      altered: row.altered,
      definitionOrigin: row.definitionOrigin,
      unitCellCount: row.unitCellCount,
      unitHardwareOptions: row.unitHardwareOptions,
      contentHash: row.contentHash,
      contentHashForm: row.contentHashForm,
      startedAt: row.startedAt,
      lastChangedAt: row.lastChangedAt,
    );
    expect(
      () => decodeFrozenRun(other),
      throwsA(
        isA<FrozenRunException>().having(
          (e) => e.problem,
          'problem',
          FrozenRunProblem.listMissing,
        ),
      ),
    );
    expect(decodeCellTypesFileText(row.cellTypesJson).file, isNotNull);
  });

  test('no code of the application starts a run but RunStarter: the copies '
      'of every run are built and checked the one way', () {
    final callers = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            !f.path.startsWith('lib/data/db/') &&
            f.readAsStringSync().contains(RegExp(r'\.startRun\s*\(')))
          f.path,
    ];
    expect(callers, ['lib/data/repositories/run_starter.dart']);
  });
}
