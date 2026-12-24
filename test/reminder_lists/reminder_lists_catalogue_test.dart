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

// What the catalogue gives of the reminder lists (task E of wave 2,
// decision D90), read from a real database file seeded with the INVENTED
// files of reminder_lists_fixtures.dart (TEST FIXTURES: no shipped list is a
// reminder list), with the real runs repository for the runs: the lists of
// the model of a unit, each with its rows as text in the order of the file;
// those shown after a completion; none after an abort or a cancel; a
// reminder list never offered to start; nothing written.
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/data/db/local_database.dart' as db;
import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/repositories/catalogue_repository.dart';
import 'package:universal_ccr_checklist/data/repositories/runs_repository.dart';

import '../data/seeding/support.dart'
    show dumpOf, mutate, rawDatabase, sealedModelJson, txt;
import 'reminder_lists_fixtures.dart';

/// REQUIREMENTS.md, line 100, the sentences these tests prove.
const String field21 =
    'FIELD-21, REQUIREMENTS.md line 100: "All the pre-entry lists (O2ptima '
    'Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown '
    'as a reminder too, not as checklists to run just before entering the '
    'water, in the first version."';
const String field51 =
    'FIELD-51, REQUIREMENTS.md line 100: "A reminder list is text only in the '
    'first version: it has no ticks and nothing is recorded for it."';
const String field52 =
    'FIELD-52, REQUIREMENTS.md line 100: "It is shown after the checklist is '
    'completed"';
const String field53 =
    'FIELD-53, REQUIREMENTS.md line 100: "and it can be shown at any time from '
    'the unit."';

/// The keys of the lists of [lists].
List<String> keysOf(List<ReminderList> lists) => [
  for (final l in lists) l.listKey,
];

/// The keys of the rows of [list], in the order given.
List<String> rowKeysOf(ReminderList list) => [
  for (final s in list.sections)
    for (final r in s.rows) r.key,
];

void main() {
  test('$field53 The reminder lists of the model of a unit, in the order of '
      'the file, each with its title, its sections and its rows in the order '
      'of the file (their kind, their text in two languages, their parent), '
      'and the lists it follows, as decided or not decided', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    final lists = (await data.catalogue.reminderListsOfUnit(unit))!;
    expect(keysOf(lists), [remAfter, remFollowsNothing, remAfterSecond]);

    final after = lists[0];
    expect(after.definitionId, await data.definitionOf(remAfter));
    expect(
      after.title,
      Known(
        LocalizedText({
          'en': 'Invented reminders after',
          'fr': 'Rappels inventés après',
        }),
      ),
    );
    expect(after.defaultLanguage, 'en');
    expect(after.showsDraftNotice, isTrue);
    expect(after.shownAfter, const Known([remChecklist]));
    expect([for (final s in after.sections) s.key], ['rem.S2', 'rem.S3']);
    expect(
      after.sections[0].title,
      Known<LocalizedText?>(
        LocalizedText({
          'en': 'Invented first section',
          'fr': 'Première section inventée',
        }),
      ),
    );
    expect(after.sections[1].title, const Known<LocalizedText?>(null));
    // The unit has not the option: the row of the option is not given, the
    // row "without the option" is, the row whose hardware is open is, with
    // its mark.
    expect(rowKeysOf(after), [
      'rem.R2',
      'rem.R3',
      'rem.R4',
      'rem.R6',
      'rem.R7',
      'rem.R8',
    ]);
    final rows = {
      for (final s in after.sections)
        for (final r in s.rows) r.key: r,
    };
    expect(rows['rem.R2']!.kind, const Known(RowKind.reminder));
    expect(rows['rem.R2']!.text, [
      Known(
        LocalizedText({
          'en': 'Invented first reminder',
          'fr': 'Premier rappel inventé',
        }),
      ),
    ]);
    expect(rows['rem.R2']!.parentKey, isNull);
    expect(rows['rem.R3']!.kind, const Known(RowKind.subStep));
    expect(rows['rem.R3']!.parentKey, 'rem.R2');
    expect(rows['rem.R4']!.kind, const Known(RowKind.note));
    // The application text it shows, as the INVENTED texts file gives it.
    expect(rows['rem.R4']!.shows, [
      Known(LocalizedText({'en': 'Invented notice.'})),
    ]);
    expect(rows['rem.R8']!.text, [const Undecided<LocalizedText>('rem.Q2')]);
    expect(rows['rem.R7']!.appliesNotDecided, isTrue);
    expect(rows['rem.R6']!.appliesNotDecided, isFalse);
    // Numbered as the run screen numbers the rows: every reminder counted,
    // the one of the option too; a note and a sub-step have no number.
    expect(rows['rem.R2']!.number, 1);
    expect(rows['rem.R3']!.number, isNull);
    expect(rows['rem.R4']!.number, isNull);
    expect(rows['rem.R6']!.number, 3);

    final nothing = lists[1];
    expect(nothing.shownAfter, const Undecided<List<String>>('rem.Q3'));
    expect(
      nothing.sections.single.title,
      const Undecided<LocalizedText?>('rem.Q4'),
    );

    // One list by its stored definition, the same as in the list.
    expect(
      await data.catalogue.reminderListOfUnit(after.definitionId, unit),
      after,
    );
  });

  test(
    '$field53 The rows follow the hardware of the unit: a unit WITH the '
    'option gets the reminder of the option and not the one "without" it',
    () async {
      final data = await ReminderData.open();
      final unit = await data.addUnit(options: {remOption});
      final after = (await data.catalogue.reminderListsOfUnit(unit))!.first;
      expect(rowKeysOf(after), [
        'rem.R2',
        'rem.R3',
        'rem.R4',
        'rem.R5',
        'rem.R7',
        'rem.R8',
      ]);
    },
  );

  test('$field53 At any time: also for an archived unit, and while a '
      'checklist is in progress on the unit; none for a unit that is gone, and '
      'none for a list that is not a reminder list of its model', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    final before = await data.catalogue.reminderListsOfUnit(unit);
    final runId = await data.start(unit, remChecklist);
    expect(await data.catalogue.reminderListsOfUnit(unit), before);
    expect(await data.runs.cancel(runId), isA<RunCancelled>());
    await data.store.archiveUnit(unit, remRunDay);
    expect(await data.catalogue.reminderListsOfUnit(unit), before);
    expect(await data.catalogue.reminderListsOfUnit(unit + 100), isNull);
    expect(
      await data.catalogue.reminderListOfUnit(
        await data.definitionOf(remChecklist),
        unit,
      ),
      isNull,
    );
    expect(
      await data.catalogue.reminderListOfUnit(
        await data.definitionOf(remAfter),
        unit + 100,
      ),
      isNull,
    );
  });

  test('$field52 After the completion of a checklist: each reminder list '
      'whose lists followed name it, and only those; a list whose lists '
      'followed are not decided follows none', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    final first = await data.complete(unit, remChecklist, 'rem.R1');
    expect(keysOf(await data.catalogue.remindersAfterCompletion(first)), [
      remAfter,
    ]);
    final second = await data.complete(unit, remSecondChecklist, 'rem.R10');
    expect(keysOf(await data.catalogue.remindersAfterCompletion(second)), [
      remAfterSecond,
    ]);
  });

  test('$field52 Nothing after an abort, nothing for a run in progress, and '
      'nothing for a cancelled run (gone)', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    final running = await data.start(unit, remChecklist);
    expect(await data.catalogue.remindersAfterCompletion(running), isEmpty);
    expect(await data.runs.abort(running), isA<RunAborted>());
    expect(await data.catalogue.remindersAfterCompletion(running), isEmpty);
    final cancelled = await data.start(unit, remChecklist);
    expect(await data.runs.cancel(cancelled), isA<RunCancelled>());
    expect(await data.catalogue.remindersAfterCompletion(cancelled), isEmpty);
  });

  test('$field21 $field51 A reminder list is never offered to start: the '
      'lists a unit can start are its checklists only '
      '(DatabaseRunsRepository.startableLists keeps the definitions of kind '
      'checklist), and a start asked on a reminder list is refused with '
      'nothing written: the database refuses it (the trigger runs_start_on_a_checklist_of_its_model of '
      'lib/data/db/schema.drift)', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    expect(
      [for (final l in await data.runs.startableLists(unit)) l.definitionId],
      [
        await data.definitionOf(remChecklist),
        await data.definitionOf(remSecondChecklist),
      ],
    );
    final before = dumpOf(rawDatabase(data.dir));
    for (final reminder in [remAfter, remFollowsNothing, remAfterSecond]) {
      final definitionId = await data.definitionOf(reminder);
      // The repository is never asked by a screen (no screen offers it);
      // asked all the same, the database refuses it.
      await expectLater(
        data.runs.start(
          unitId: unit,
          definitionId: definitionId,
          date: remRunDay,
          time: remRunTime,
        ),
        throwsA(
          isA<db.ConstraintViolationException>().having(
            (e) => '$e',
            'message',
            contains('not a checklist of the model of its unit'),
          ),
        ),
        reason: reminder,
      );
    }
    expect(dumpOf(rawDatabase(data.dir)), before);
  });

  test('$field51 Nothing is recorded for a reminder list: reading the lists '
      'of a unit, one list, and the lists after a completion writes no row '
      '(the file holds the same rows) and announces no change', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    final runId = await data.complete(unit, remChecklist, 'rem.R1');
    final before = dumpOf(rawDatabase(data.dir));
    final changes = <db.DataChange>[];
    final subscription = data.store.changes().listen(changes.add);
    addTearDown(subscription.cancel);
    for (var i = 0; i < 3; i++) {
      await data.catalogue.reminderListsOfUnit(unit);
      await data.catalogue.reminderListOfUnit(
        await data.definitionOf(remAfter),
        unit,
      );
      await data.catalogue.remindersAfterCompletion(runId);
    }
    // Let a change that a write would announce arrive.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(changes, isEmpty);
    expect(dumpOf(rawDatabase(data.dir)), before);
  });

  test('$field53 $field52 A RETIRED reminder list is kept out (decision D93, '
      'G2 (1); docs/step-7/seeding.md: "What the application no longer ships '
      'is kept, and marked retired"): after a newer version of a reminder '
      'list is seeded, the two reads of the catalogue that the screens use '
      '(the lists of a unit, the lists after a completion) give the current '
      'one only, with its new text; after the list is no longer '
      'shipped, neither gets it; after its model is no longer shipped, '
      'neither gets any', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    final older = await data.definitionOf(remAfter);

    // INVENTED: the second version of the list, with a new title, seeded
    // through the real seeding.
    final second = mutate(
      mutate(reminderModelJson(), r'$.lists[1].version', 2),
      r'$.lists[1].title',
      txt('Invented reminders after, second version'),
    );
    await data.reseed({'rem.json': second});
    final newer = await data.definitionOf(remAfter);
    expect(newer, isNot(older));
    expect(
      [
        for (final d in await data.store.definitionsOf(data.modelId))
          if (d.definitionKey == remAfter) (d.id, d.retired),
      ],
      unorderedEquals([(older, true), (newer, false)]),
      reason: 'the seeding keeps the older version, retired',
    );

    final lists = (await data.catalogue.reminderListsOfUnit(unit))!;
    expect(keysOf(lists), [remAfter, remFollowsNothing, remAfterSecond]);
    expect(lists.first.definitionId, newer);
    expect(
      lists.first.title,
      Known(LocalizedText({'en': 'Invented reminders after, second version'})),
    );
    expect(await data.catalogue.reminderListOfUnit(older, unit), isNull);
    final completed = await data.complete(unit, remChecklist, 'rem.R1');
    final after = await data.catalogue.remindersAfterCompletion(completed);
    expect([for (final l in after) l.definitionId], [newer]);

    // The list no longer shipped: retired, and given to nobody.
    final without = {
      ...second,
      'lists': [
        for (final l in second['lists']! as List<Object?>)
          if ((l! as Map<String, Object?>)['id'] != remAfter) l,
      ],
    };
    await data.reseed({'rem.json': without});
    expect(
      (await data.store.definition(newer))!.retired,
      isTrue,
      reason: 'the seeding retires a list no longer shipped',
    );
    expect(keysOf((await data.catalogue.reminderListsOfUnit(unit))!), [
      remFollowsNothing,
      remAfterSecond,
    ]);
    expect(await data.catalogue.reminderListOfUnit(newer, unit), isNull);
    final again = await data.complete(unit, remChecklist, 'rem.R1');
    expect(await data.catalogue.remindersAfterCompletion(again), isEmpty);
    expect(await data.catalogue.remindersAfterCompletion(completed), isEmpty);

    // The model no longer shipped: retired, and no reminder list at all.
    final running = await data.start(unit, remSecondChecklist);
    await data.reseed({'mini.json': sealedModelJson()});
    expect(
      (await data.store.model(data.modelId))!.retired,
      isTrue,
      reason: 'the seeding retires a model no longer shipped',
    );
    expect(await data.catalogue.reminderListsOfUnit(unit), isEmpty);
    // A run in progress on a list no longer shipped is completed as usual
    // (docs/step-7/seeding.md): no reminder list follows it.
    expect(
      await data.runs.saveStepState(running, 'rem.R10', AnswerState.passed),
      isA<Saved>(),
    );
    expect(await data.runs.complete(running), isA<RunCompleted>());
    expect(await data.catalogue.remindersAfterCompletion(running), isEmpty);
  });

  test('$field53 $field52 A RETIRED MODEL gives no reminder list, also when '
      'its reminder lists are not retired (the check of model.retired in '
      '_remindersOf, lib/data/repositories/catalogue_repository.dart; review '
      'of task G2, S5; decision D95 (d)). The seeding never leaves that '
      'state (it retires the lists of a model it retires), so it is built '
      'BY HAND: the model alone marked retired in the file', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    final completed = await data.complete(unit, remChecklist, 'rem.R1');
    expect(keysOf((await data.catalogue.reminderListsOfUnit(unit))!), [
      remAfter,
      remFollowsNothing,
      remAfterSecond,
    ]);
    expect(keysOf(await data.catalogue.remindersAfterCompletion(completed)), [
      remAfter,
    ]);
    rawDatabase(data.dir)
        .execute('UPDATE models SET retired = 1 WHERE id = ?', [data.modelId]);
    expect((await data.store.model(data.modelId))!.retired, isTrue);
    expect(
      [
        for (final d in await data.store.definitionsOf(data.modelId))
          if (d.kind == db.DefinitionKind.reminder) d.retired,
      ],
      [false, false, false],
      reason: 'the state built by hand: the model retired, its lists not',
    );
    expect(await data.catalogue.reminderListsOfUnit(unit), isEmpty);
    expect(await data.catalogue.remindersAfterCompletion(completed), isEmpty);
    expect(
      await data.catalogue.reminderListOfUnit(
        await data.definitionOf(remAfter),
        unit,
      ),
      isNull,
    );
  });

  test('$field52 $field51 A run completed under an OLDER version of a '
      'reminder list is followed by the CURRENT version: nothing is recorded '
      'for a reminder list, so the run keeps no copy of it (review of task '
      'G2, S5; decision D95 (d))', () async {
    final data = await ReminderData.open();
    final unit = await data.addUnit();
    final older = await data.definitionOf(remAfter);
    final completed = await data.complete(unit, remChecklist, 'rem.R1');
    expect(
      [
        for (final l in await data.catalogue.remindersAfterCompletion(
          completed,
        ))
          l.definitionId,
      ],
      [older],
    );
    // INVENTED: the second version of the list, with a new title, seeded
    // through the real seeding after the completion.
    await data.reseed({
      'rem.json': mutate(
        mutate(reminderModelJson(), r'$.lists[1].version', 2),
        r'$.lists[1].title',
        txt('Invented reminders after, second version'),
      ),
    });
    final newer = await data.definitionOf(remAfter);
    expect(newer, isNot(older));
    final after = await data.catalogue.remindersAfterCompletion(completed);
    expect([for (final l in after) l.definitionId], [newer]);
    expect(
      after.single.title,
      Known(LocalizedText({'en': 'Invented reminders after, second version'})),
    );
  });

  test('the check of the change signal can fail: a write is seen', () async {
    final data = await ReminderData.open();
    final changes = <db.DataChange>[];
    final subscription = data.store.changes().listen(changes.add);
    addTearDown(subscription.cancel);
    await data.addUnit();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(changes, isNotEmpty);
  });
}
