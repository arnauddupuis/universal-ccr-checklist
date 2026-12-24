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

// The scheduler of the cell reminders with the REAL generated cell types
// file of assets/checklists/, decoded as shipped, over a real database and
// the fake phone. No number, level or unit of a rebreather is typed here:
// each expected day is computed from the sentences of REQUIREMENTS.md and
// the dates of the cells, with the helpers of test/cells/warning_dates_test.dart
// (the test that the gate of M4 names for the warning dates), so that the
// days of the reminders are compared with what that test holds. The cells,
// their dates and the moments are TEST FIXTURES, invented; the texts are
// invented too (test/reminders/support.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/dates/calendar_date.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as ldb;
import 'package:universal_ccr_checklist/data/db/manufacture_date.dart';
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';

import '../cells/warning_dates_test.dart'
    show
        endOfLife,
        installationLimit,
        levelWords,
        manufactureLimit,
        monthsOf,
        notification,
        plusMonths,
        quote,
        read,
        solidLimit,
        startsBefore,
        threeLimits,
        twoLevels;
import '../rules/support/shipped.dart';
import '../rules/support/trial.dart' show d;
import 'support.dart';

void main() {
  final file = shippedCellTypes();
  final galvanic = typeOfKind(file, CellKind.galvanic);
  final solid = typeOfKind(file, CellKind.solidState);

  CellLevel levelOf(String type, Quantity quantity) => file.levels.singleWhere(
    (l) => l.cellType == Known<String?>(type) && l.quantity == quantity,
  );

  /// The month before a limit, read from L179.
  int monthBefore() => monthsOf(
    read(startsBefore, r'It starts (?<n>\d+) (?<unit>month) before the limit'),
  );

  CalendarDate installationLimitOf(CalendarDate installed) => plusMonths(
    installed,
    monthsOf(
      read(
        installationLimit,
        r'The limit is (?<n>\d+) (?<unit>months) from the date of '
        r'installation',
      ),
    ),
  );

  CalendarDate manufactureLimitOf(CalendarDate made) => plusMonths(
    made,
    monthsOf(
      read(
        manufactureLimit,
        r'a second warning at (?<n>\d+) (?<unit>months) from the date of '
        r'manufacture',
      ),
    ),
  );

  CalendarDate solidLimitOf(CalendarDate installed) => plusMonths(
    installed,
    monthsOf(
      read(
        solidLimit,
        r'we start with a (?<n>\d+) (?<unit>year) limit, counted from the '
        r'date of installation',
      ),
    ),
  );

  // Fixtures: the cells of test/cells/warning_dates_test.dart.
  final galvanicInstalled = d('2024-01-31');
  final galvanicMade = d('2023-08-31');
  final solidInstalled = d('2020-02-29');
  final solidMade = d('2019-12-01');

  /// A bench judged with the shipped file at [now], with the two shipped
  /// cell types in its database, a galvanic cell at position 1 and a solid
  /// state sensor at position 2.
  Future<(Bench, int, int)> bench(DateTime now) async {
    final b = await Bench.open(now, file: file);
    final typeIds = <String, int>{};
    for (final (key, technology) in [
      (galvanic, ldb.CellTechnology.galvanic),
      (solid, ldb.CellTechnology.solidState),
    ]) {
      typeIds[key] = await b.db.addCellType(
        typeKey: key,
        technology: technology,
        levels: const [],
      );
    }
    final g = await b.db.addCell(
      ldb.NewCell(
        unitId: b.unitId,
        cellTypeId: typeIds[galvanic]!,
        position: 1,
        installationDate: galvanicInstalled,
        manufactureDate: ManufactureDate.day(galvanicMade),
      ),
    );
    final s = await b.db.addCell(
      ldb.NewCell(
        unitId: b.unitId,
        cellTypeId: typeIds[solid]!,
        position: 2,
        installationDate: solidInstalled,
        manufactureDate: ManufactureDate.day(solidMade),
      ),
    );
    return (b, g, s);
  }

  String key(String levelKey) => short(levelKey);

  test('CHK-43 $startsBefore CHK-45 $threeLimits CHK-46 $notification: one '
      'reminder for each cell and each of the three age limits, each on the '
      'first day of the month before its limit, as the sentences give it, '
      'at the time of decision D40 (l)', () async {
    final words = read(
      threeLimits,
      r'the three age limits \((?<a>installation), (?<b>manufacture), '
      r'(?<c>solid state)\)',
    );
    expect(
      [words.namedGroup('a'), words.namedGroup('b'), words.namedGroup('c')],
      ['installation', 'manufacture', 'solid state'],
    );
    final installation = plusMonths(
      installationLimitOf(galvanicInstalled),
      -monthBefore(),
    );
    final manufacture = plusMonths(
      manufactureLimitOf(galvanicMade),
      -monthBefore(),
    );
    final solidState = plusMonths(solidLimitOf(solidInstalled), -monthBefore());
    // Fixture: a moment before the three days.
    final first = [
      installation,
      manufacture,
      solidState,
    ].reduce((a, b) => a < b ? a : b);
    final (b, g, s) = await bench(at(plusDays(first, -1), 12, 0));
    final report = await b.scheduler.run();
    // The three named limits are compared, and only they: the age from
    // manufacture of a solid state sensor (LV8) is left open by the draft
    // sheet (question Q2), and the test "present behaviour, not decided
    // (Q2)" below holds what it gives today.
    final named = {
      levelOf(galvanic, Quantity.ageFromInstallation).id,
      levelOf(galvanic, Quantity.ageFromManufacture).id,
      levelOf(solid, Quantity.ageFromInstallation).id,
    };
    final rows = [
      for (final r in await b.db.cellNotifications())
        if (named.contains(r.levelKey)) r,
    ];
    expect(
      [
        for (final r in rows)
          'c${r.cellId} ${key(r.levelKey)} ${r.nearingStart} ${r.state.name}',
      ],
      [
        'c$g ${key(levelOf(galvanic, Quantity.ageFromInstallation).id)} '
            '$installation scheduled',
        'c$g ${key(levelOf(galvanic, Quantity.ageFromManufacture).id)} '
            '$manufacture scheduled',
        'c$s ${key(levelOf(solid, Quantity.ageFromInstallation).id)} '
            '$solidState scheduled',
      ],
    );
    expect(report.scheduled, (await b.remembered()).length);
    final ids = [for (final r in rows) r.id!];
    expect(
      b.pendingOnPhone(),
      containsAllInOrder(<String>[
        '${ids[0]} $installation 09:00',
        '${ids[1]} $manufacture 09:00',
        '${ids[2]} $solidState 09:00',
      ]),
    );
    // Sent once: a pass on each of the three days, after the alarms
    // fired, sends nothing more.
    for (final day in [installation, manufacture, solidState]) {
      b.now = at(day, 12, 0);
      b.phone.fire();
      final again = await b.scheduler.run();
      expect(again.shownAtOnce, 0);
    }
    expect(b.shade(), containsAllInOrder(ids));
    expect([
      for (final r in await b.db.cellNotifications())
        if (named.contains(r.levelKey)) r.state,
    ], everyElement(ldb.NotificationState.shown));
  });

  test('CHK-19 $endOfLife: as a notification (the home screen is the test '
      'of its screen, during the checklist that of the run): a galvanic '
      'cell opened inside its month before is notified at once, at the '
      'level that L179 gives that month', () async {
    read(endOfLife, r'when the (?<who>cells) are nearing');
    read(endOfLife, r'and as a (?<how>notification)\.');
    final during =
        levelWords[read(
          twoLevels,
          r'an? (?<during>info) \(blue\) during that month',
        ).namedGroup('during')]!;
    final starts = plusMonths(
      installationLimitOf(galvanicInstalled),
      -monthBefore(),
    );
    final (b, g, _) = await bench(at(plusDays(starts, 3), 12, 0));
    final texts = FixtureTexts();
    b.texts = texts;
    final report = await b.scheduler.run();
    expect(report.shownAtOnce, 1);
    final installation = levelOf(galvanic, Quantity.ageFromInstallation).id;
    final facts = texts.written.singleWhere(
      (f) => f.cellId == g && f.levelKey == installation,
    );
    expect(facts.cellId, g);
    expect(facts.day, starts);
    expect(facts.level, during);
    expect(facts.levelMayBeHigher, isEmpty);
    expect(b.shade(), hasLength(1));
  });

  test(
    'on the limit day of the age from installation, the day after and '
    'later, no notification of it '
    '(decision D40 (l): the home screen shows the warning): $twoLevels',
    () async {
      quote(twoLevels);
      final limit = installationLimitOf(galvanicInstalled);
      for (final day in [limit, plusDays(limit, 1), plusMonths(limit, 6)]) {
        final (b, g, _) = await bench(at(day, 12, 0));
        await b.scheduler.run();
        final installation = key(
          levelOf(galvanic, Quantity.ageFromInstallation).id,
        );
        expect(
          (await b.remembered()).where(
            (r) => r.startsWith('c$g $installation '),
          ),
          isEmpty,
          reason: '$day',
        );
      }
    },
  );

  test('present behaviour, not decided (Q2): the age from manufacture of a '
      'solid state sensor is left open by the draft sheet, so no reminder '
      'is scheduled for it', () async {
    final level = levelOf(solid, Quantity.ageFromManufacture);
    expect(level.limit, isA<UndecidedLimit>());
    final (b, _, s) = await bench(at(d('2019-12-02'), 12, 0));
    await b.scheduler.run();
    expect(
      (await b.remembered()).where((r) => r.contains(key(level.id))),
      isEmpty,
    );
    expect(
      (await b.remembered()).where((r) => r.startsWith('c$s ')),
      hasLength(1),
    );
  });
}
